"""Exercise prerequisite failures and unsigned staging without starting Godot/Java."""
from pathlib import Path
import json
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch
import zipfile

TOOLS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOLS))
import android_aab


class AndroidAabTest(unittest.TestCase):
    def fixture(self, directory, ndk=False):
        sdk = directory / 'sdk'
        for name in ['platforms/android-36/android.jar', 'build-tools/36.1.0/aapt2.exe',
                     'licenses/android-sdk-license']:
            path = sdk / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.touch()
        if ndk:
            path = sdk / 'ndk/29.0.14206865/source.properties'
            path.parent.mkdir(parents=True)
            path.touch()
        template = directory / 'template.zip'
        with zipfile.ZipFile(template, 'w') as archive:
            archive.writestr('config.gradle', "compileSdk: 36, buildTools: '36.1.0', ndkVersion: '29.0.14206865'")
            archive.writestr('build.gradle', "ndkVersion versions.ndkVersion\nassetPacks = [':assetPackInstallTime']")
            archive.writestr('assetPackInstallTime/build.gradle', "deliveryType = 'install-time'")
        return sdk, template

    def test_missing_ndk_stops_before_export(self):
        with tempfile.TemporaryDirectory() as temporary:
            result = android_aab.preflight(*self.fixture(Path(temporary)))
            self.assertEqual(result['exit_code'], 3)
            self.assertEqual(result['missing'], ['ndk;29.0.14206865'])
            self.assertFalse(result['sdk_auto_download'])

    def test_installed_required_packages_pass(self):
        with tempfile.TemporaryDirectory() as temporary:
            result = android_aab.preflight(*self.fixture(Path(temporary), ndk=True))
            self.assertEqual(result['exit_code'], 0)
            self.assertEqual(result['delivery'], 'install-time')
            self.assertFalse(result['cmake_required'])

    def test_missing_sdk_license_is_reported(self):
        with tempfile.TemporaryDirectory() as temporary:
            sdk, template = self.fixture(Path(temporary), ndk=True)
            (sdk / 'licenses/android-sdk-license').unlink()
            result = android_aab.preflight(sdk, template)
            self.assertEqual(result['exit_code'], 3)
            self.assertFalse(result['license_file_present'])

    def test_unsigned_stage_removes_identity_and_disables_adb_polling(self):
        original = (TOOLS.parent / 'export_presets.cfg').read_text(encoding='utf-8')
        staged = android_aab.unsigned_presets(original)
        self.assertNotIn('keystore/release=', staged)
        self.assertNotIn('runnable=true', staged)
        self.assertIn('package/signed=false', staged)
        self.assertIn('gradle_build/export_format=1', staged)
        for line in original.splitlines():
            if line.startswith(('version/name=', 'version/code=')):
                self.assertIn(line, staged)
        # PC export options are preserved apart from device polling metadata.
        pc_before = original[original.index('[preset.1.options]'):original.index('[preset.5]')]
        pc_after = staged[staged.index('[preset.1.options]'):staged.index('[preset.5]')]
        self.assertEqual(pc_before, pc_after)

    def measured_fixture(self, temporary, base_size):
        directory = Path(temporary)
        aab = directory / 'trial.aab'
        with zipfile.ZipFile(aab, 'w') as archive:
            archive.writestr('base/manifest/AndroidManifest.xml', b'fixture')
        args = SimpleNamespace(jdk='unused-jdk', bundletool='unused.jar', aab=str(aab),
                               keystore='unused-keystore', alias='fixture', kind='debug')
        def fake_bundle(command, **kwargs):
            if 'build-apks' in command:
                self.assertIn(str(android_aab.ROOT / 'tools/BundletoolEnv.java'), command)
                self.assertIn('--password-env=GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD', command)
                self.assertFalse(any(x.startswith(('--ks-pass=', '--key-pass=')) for x in command))
                output = next(x.removeprefix('--output=') for x in command if x.startswith('--output='))
                with zipfile.ZipFile(output, 'w') as archive:
                    archive.writestr('splits/base-master.apk', b'apk')
                    archive.writestr('asset-slices/assetPackInstallTime-master.apk', b'assets')
            if 'get-size' in command:
                size = base_size if '--modules=base' in command else 470_000_000
                return 'MIN,MAX\n' + str(size) + ',' + str(size) + '\n'
            return 'fixture validation\n'
        with patch.object(android_aab, 'WORK', directory), patch.object(android_aab.subprocess, 'check_output', side_effect=fake_bundle):
            android_aab.measure(args)
        return json.loads((directory / 'sizes.json').read_text())

    def test_download_bytes_and_apk_file_sizes_are_distinct(self):
        with tempfile.TemporaryDirectory() as temporary:
            result = self.measured_fixture(temporary, 26_000_000)
            self.assertEqual(result['split_apk_total_bytes'], 9)
            self.assertEqual(result['base_download_bytes']['max'], 26_000_000)
            self.assertEqual(result['estimated_download_bytes']['max'], 470_000_000)
            self.assertEqual(result['asset_pack_download_bytes']['max'], 444_000_000)
            self.assertEqual(result['asset_pack_with_base_download_bytes']['max'], 470_000_000)
            self.assertEqual(result['base_module_zip_compressed_bytes'], 7)
            self.assertTrue(result['base_below_500MB'])

    def test_500MB_boundary_fails(self):
        with tempfile.TemporaryDirectory() as temporary:
            with self.assertRaisesRegex(ValueError, 'size limit exceeded'):
                self.measured_fixture(temporary, 500_000_000)


if __name__ == '__main__':
    unittest.main()
