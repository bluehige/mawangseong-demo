"""Local unsigned Gradle export and bundletool measurements. Never installs SDKs."""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import zipfile

from android_export import prepare_stage, run, _sha256

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT / 'tmp/android_0173'
TEMPLATE = Path(os.environ['APPDATA']) / 'Godot/export_templates/4.6.3.stable/android_source.zip'


def preflight(sdk: Path, template: Path) -> dict:
    with zipfile.ZipFile(template) as archive:
        config = archive.read('config.gradle').decode('utf-8')
        build = archive.read('build.gradle').decode('utf-8')
        pack = archive.read('assetPackInstallTime/build.gradle').decode('utf-8')
    versions = {}
    for name in ('compileSdk', 'buildTools', 'ndkVersion'):
        match = re.search(r'\b' + name + r"\s*:\s*'?([\d.]+)", config)
        if not match:
            raise ValueError('Template version missing: ' + name)
        versions[name] = match[1]
    paths = {
        'platforms;android-' + versions['compileSdk']: sdk / 'platforms' / ('android-' + versions['compileSdk']) / 'android.jar',
        'build-tools;' + versions['buildTools']: sdk / 'build-tools' / versions['buildTools'] / 'aapt2.exe',
    }
    # The stock template declares ndkVersion and strips native libraries with it.
    if 'ndkVersion versions.ndkVersion' in build:
        paths['ndk;' + versions['ndkVersion']] = sdk / 'ndk' / versions['ndkVersion'] / 'source.properties'
    if 'externalNativeBuild' in build:
        raise ValueError('Custom native build detected: review its CMake/NDK prerequisites first')
    missing = [package for package, path in paths.items() if not path.is_file()]
    license_present = (sdk / 'licenses/android-sdk-license').is_file()
    if not license_present:
        missing.append('licenses/android-sdk-license (user acceptance required)')
    if 'install-time' not in pack or ':assetPackInstallTime' not in build:
        raise ValueError('Expected install-time asset pack missing from installed template')
    return dict(versions=versions, sdk=str(sdk), missing=missing,
                license_file_present=license_present,
                license_note='File presence is not acceptance of all SDK licenses.',
                asset_pack='assetPackInstallTime', delivery='install-time',
                sdk_auto_download=False, cmake_required=False,
                exit_code=3 if missing else 0)


def unsigned_presets(text: str) -> str:
    start = text.index('[preset.5]')
    end = text.find('\n[preset.', text.index('[preset.5.options]') + 1)
    if end < 0:
        end = len(text)
    section = text[start:end].replace('package/signed=true', 'package/signed=false')
    # The stage must never read a release identity or a stored export password.
    section = re.sub(r'(?m)^keystore/[^\n]*\n?', '', section)
    text = text[:start] + section + text[end:]
    # Prevent editor device polling and shutdown_adb_on_exit in this isolated copy.
    return text.replace('runnable=true', 'runnable=false')


def export_unsigned(kind: str, godot: str) -> None:
    stage = WORK / 'stage'
    count = prepare_stage(ROOT, stage)
    presets = stage / 'export_presets.cfg'
    presets.write_text(unsigned_presets(presets.read_text(encoding='utf-8')), encoding='utf-8')
    build = stage / 'android/build'
    build.mkdir(parents=True)
    with zipfile.ZipFile(TEMPLATE) as archive:
        archive.extractall(build)
    (stage / 'android/.gdignore').touch()
    (stage / 'android/.build_version').write_text('4.6.3.stable', encoding='utf-8')
    properties = build / 'gradle.properties'
    text = re.sub(r'org.gradle.jvmargs=.*', 'org.gradle.jvmargs=-Xmx1536m', properties.read_text())
    text += '\norg.gradle.workers.max=2\norg.gradle.daemon=false\nandroid.builder.sdkDownload=false\n'
    properties.write_text(text, encoding='utf-8')
    for name in list(os.environ):
        if name.startswith('GODOT_ANDROID_KEYSTORE_'):
            del os.environ[name]
    run(godot, stage, WORK / 'import.log', '--editor', '--import')
    aab = WORK / ('mawangcastle-1.3.1-' + kind + '-unsigned.aab')
    run(godot, stage, WORK / 'export.log', '--export-' + kind, 'Android', str(aab))
    with zipfile.ZipFile(aab) as archive:
        if archive.testzip():
            raise ValueError('AAB CRC check failed')
        if not any(n.startswith('assetPackInstallTime/assets/') for n in archive.namelist()):
            raise ValueError('Game assets missing from install-time pack')
    (WORK / 'export_result.json').write_text(json.dumps(dict(
        kind=kind, optimized_illustrations=count, path=str(aab), bytes=aab.stat().st_size,
        sha256=_sha256(aab), signed=False,
    ), indent=2), encoding='utf-8')


def measure(args) -> None:
    """No device access: Android 16/arm64, 420dpi (nearest xxhdpi), ko/en/zh."""
    device = WORK / 's23-ultra.json'
    device.write_text(json.dumps(dict(supportedAbis=['arm64-v8a'], supportedLocales=['ko-KR', 'en-US', 'zh-CN'],
                                      screenDensity=420, sdkVersion=36), indent=2), encoding='utf-8')
    def bundle(label, *arguments):
        java = str(Path(args.jdk) / 'bin/java.exe')
        if arguments[0] == 'build-apks':
            # The official CLI rejects env:. Its API accepts a Password supplier;
            # the small source launcher reads only the inherited PS1 environment.
            command = [java, '-cp', args.bundletool, str(ROOT / 'tools/BundletoolEnv.java'), *arguments]
        else:
            command = [java, '-jar', args.bundletool, *arguments]
        output = subprocess.check_output(command, stderr=subprocess.STDOUT, text=True, encoding='utf-8')
        for name in ('GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD', 'GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD'):
            if os.environ.get(name):
                output = output.replace(os.environ[name], '[REDACTED]')
        # Tool failures propagate without dumping their output or environment.
        (WORK / (label + '.txt')).write_text(output, encoding='utf-8')
        return output
    bundle('bundle_validation', 'validate', '--bundle=' + args.aab)
    apks = WORK / (Path(args.aab).stem + '-s23.apks')
    env_name = 'GODOT_ANDROID_KEYSTORE_' + args.kind.upper() + '_PASSWORD'
    bundle('split_build', 'build-apks', '--bundle=' + args.aab, '--output=' + str(apks),
           '--device-spec=' + str(device), '--ks=' + args.keystore, '--ks-key-alias=' + args.alias,
           '--password-env=' + env_name, '--overwrite')
    totals = bundle('download_total', 'get-size', 'total', '--apks=' + str(apks), '--device-spec=' + str(device))
    base = bundle('download_base', 'get-size', 'total', '--apks=' + str(apks),
                  '--device-spec=' + str(device), '--modules=base')
    pack = bundle('download_asset_pack', 'get-size', 'total', '--apks=' + str(apks),
                  '--device-spec=' + str(device), '--modules=assetPackInstallTime')
    def limits(csv):
        lines = csv.strip().splitlines()
        if lines[0].strip() != 'MIN,MAX':
            raise ValueError('Unexpected bundletool size output')
        low, high = map(int, lines[1].split(','))
        return dict(min=low, max=high)
    total_size, base_size, pack_size = limits(totals), limits(base), limits(pack)
    # get-size --modules includes the required base module. Subtract its bounds
    # to report pack-only estimates instead of mislabelling the full download.
    pack_only = dict(min=max(0, pack_size['min'] - base_size['max']),
                     max=max(0, pack_size['max'] - base_size['min']))
    with zipfile.ZipFile(args.aab) as archive:
        base_zip_bytes = sum(entry.compress_size for entry in archive.infolist()
                             if entry.filename.startswith('base/'))
    splits = []
    with zipfile.ZipFile(apks) as archive:
        for entry in archive.infolist():
            if not entry.filename.endswith('.apk'):
                continue
            target = WORK / 'splits' / Path(entry.filename).name
            target.parent.mkdir(exist_ok=True)
            target.write_bytes(archive.read(entry))
            splits.append(dict(name=entry.filename, bytes=entry.file_size, path=str(target)))
    result = dict(device='SM-S918N representative / Android 16 / arm64 / ko-KR,en-US,zh-CN; 420dpi assumed (nearest xxhdpi), no device query',
                  aab_bytes=Path(args.aab).stat().st_size, splits=splits,
                  split_apk_total_bytes=sum(row['bytes'] for row in splits),
                  estimated_download_bytes=total_size, base_download_bytes=base_size,
                  base_module_zip_compressed_bytes=base_zip_bytes,
                  asset_pack_with_base_download_bytes=pack_size,
                  asset_pack_download_bytes=pack_only,
                  base_below_500MB=base_size['max'] < 500_000_000 and base_zip_bytes < 500_000_000,
                  asset_pack_below_1_5GB=pack_only['max'] < 1_500_000_000,
                  install_time_total_below_4GB=total_size['max'] < 4_000_000_000,
                  note='bundletool estimate; Play Console is authoritative. Pack-only bounds subtract the required base from --modules output. APK bytes are not installed disk usage.')
    (WORK / 'sizes.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    if not all(result[name] for name in ('base_below_500MB', 'asset_pack_below_1_5GB', 'install_time_total_below_4GB')):
        raise ValueError('Play size limit exceeded')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['preflight', 'export', 'measure'])
    parser.add_argument('--sdk', default=str(Path(os.environ['LOCALAPPDATA']) / 'Android/Sdk'))
    parser.add_argument('--kind', choices=['debug', 'release'], default='release')
    for name in ('godot', 'jdk', 'bundletool', 'aab', 'keystore', 'alias'):
        parser.add_argument('--' + name)
    args = parser.parse_args()
    WORK.mkdir(parents=True, exist_ok=True)
    if args.action == 'measure':
        measure(args)
        return 0
    result = preflight(Path(args.sdk), TEMPLATE)
    (WORK / 'preflight.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    if args.action == 'preflight' or result['exit_code']:
        print(json.dumps(result, indent=2))
        return result['exit_code']
    export_unsigned(args.kind, args.godot)
    return 0


if __name__ == '__main__':
    try:
        raise SystemExit(main())
    except Exception as error:
        # No command lines, child output or secrets in exception diagnostics.
        print('Android AAB step failed (' + type(error).__name__ + '). See local non-secret step logs.')
        raise SystemExit(1)
