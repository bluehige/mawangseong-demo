"""0172h serial local exports, reusing the 0172 import cache without editing it."""
from pathlib import Path
import argparse
import hashlib
import json
import msvcrt
import re
import shutil
import sys
import run_android_0171 as runner

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / 'tmp/android_0172h'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('kind', choices=['baseline', 'probe', 'debug', 'windows'])
    args = parser.parse_args()
    stage = WORK / ('baseline_stage' if args.kind == 'baseline' else 'stage')
    if not stage.exists():
        shutil.copytree(ROOT / 'tmp/android_0172/after_stage', stage)
    # Copy code only: retain Android-specific import settings and original assets.
    for directory in ['scripts', 'data', 'scenes']:
        for path in (ROOT / directory).rglob('*'):
            if not path.is_file():
                continue
            target = stage / path.relative_to(ROOT)
            target.parent.mkdir(parents=True, exist_ok=True)
            if args.kind == 'baseline' and directory == 'scripts':
                import subprocess
                target.write_bytes(subprocess.check_output(['git', 'show', 'e1afb446:' + path.relative_to(ROOT).as_posix()], cwd=ROOT))
            else:
                shutil.copy2(path, target)
    sandbox = args.kind != 'debug'
    if sandbox:
        for path in (stage / 'scripts').rglob('*.gd'):
            source = path.read_text(encoding='utf-8')
            if 'user://' in source:
                path.write_text(source.replace('user://', 'user://0172b_sandbox/'), encoding='utf-8')
    qa = stage / 'scripts/qa'
    qa.mkdir(parents=True, exist_ok=True)
    (qa / 'Android0172Base.gd').write_text((ROOT / 'tools/tests/Android0172PerfTest.gd').read_text(encoding='utf-8').replace('user://', 'user://0172b_sandbox/'), encoding='utf-8')
    shutil.copy2(ROOT / 'tools/tests/Android0172hTest.gd', qa / 'Android0172hTest.gd')
    scene = stage / 'scenes/qa/Android0172hTest.tscn'
    scene.parent.mkdir(parents=True, exist_ok=True)
    scene.write_text('[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://scripts/qa/Android0172hTest.gd" id="1"]\n[node name="Android0172hTest" type="Node"]\nscript = ExtResource("1")\n', encoding='utf-8')
    project = stage / 'project.godot'
    source = project.read_text(encoding='utf-8')
    source = re.sub(r'run/main_scene="[^"]+"', 'run/main_scene="res://scenes/main/Main.tscn"' if args.kind == 'debug' else 'run/main_scene="res://scenes/qa/Android0172hTest.tscn"', source)
    source = re.sub(r'\nAndroid0172hSandbox=.*', '', source)
    if sandbox:
        (qa / 'Android0172hSandbox.gd').write_text('extends Node\nfunc _enter_tree() -> void:\n\tDirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://0172b_sandbox/"))\n', encoding='utf-8')
        source = source.replace('[autoload]', '[autoload]\nAndroid0172hSandbox="*res://scripts/qa/Android0172hSandbox.gd"')
    else:
        for name in ['Android0172hTest.gd','Android0172hTest.gd.uid','Android0172hSandbox.gd','Android0172hSandbox.gd.uid','Android0172Base.gd','Android0172Base.gd.uid']:
            (qa / name).unlink(missing_ok=True)
        scene.unlink(missing_ok=True)
    source = source.replace('[application]', '[application]\nconfig/0172h_baseline=' + str(args.kind == 'baseline').lower()) if 'config/0172h_baseline=' not in source else re.sub(r'config/0172h_baseline=\w+', 'config/0172h_baseline=' + str(args.kind == 'baseline').lower(), source)
    source = re.sub(r'\nconfig/0172h_ui_only=\w+', '', source)
    project.write_text(source, encoding='utf-8')
    changed = {}
    for path in (ROOT / 'scripts').rglob('*'):
        if path.is_file() and path.suffix in ['.gd','.gdshader']:
            relative = path.relative_to(ROOT)
            staged = (stage / relative).read_text(encoding='utf-8').replace('user://0172b_sandbox/','user://')
            original = path.read_text(encoding='utf-8')
            if staged != original:
                changed[relative.as_posix()] = 'baseline' if args.kind=='baseline' else 'MISMATCH'
    (WORK / (args.kind+'_source_comparison.json')).write_text(json.dumps(changed,indent=2),encoding='utf-8')
    if args.kind!='baseline' and changed:
        raise RuntimeError('Staged product code differs from the working tree')
    digest = hashlib.sha256()
    for path in sorted((stage/'scripts').rglob('*')):
        if path.is_file() and path.suffix in ['.gd','.gdshader'] and '/qa/' not in path.as_posix():
            digest.update(path.relative_to(stage).as_posix().encode())
            digest.update(path.read_text(encoding='utf-8').replace('user://0172b_sandbox/','user://').encode())
    (WORK/(args.kind+'_product_digest.txt')).write_text(digest.hexdigest(),encoding='utf-8')
    runner.WORK = WORK
    code = runner.run(args.kind + '_import', stage, ['--headless', '--editor', '--import'], isolated=False, timeout=1200)
    if code:
        return code
    if args.kind == 'windows':
        target = WORK / 'windows/MawangCastle-0172h.exe'
        target.parent.mkdir(parents=True, exist_ok=True)
        preset = 'Windows Desktop'
    else:
        target = WORK / ('mawangcastle-1.3.1-0172h-' + args.kind + '.apk')
        preset = 'Android'
    code = runner.run(args.kind + '_export', stage, ['--headless', '--export-release' if args.kind == 'windows' else '--export-debug', preset, str(target)], isolated=False, timeout=1200)
    print(json.dumps(dict(kind=args.kind, path=str(target), bytes=target.stat().st_size if target.exists() else None, exit_code=code)), flush=True)
    return code


if __name__ == '__main__':
    WORK.mkdir(parents=True, exist_ok=True)
    with (WORK / 'build.lock').open('a+b') as lock:
        lock.write(b'0'); lock.flush(); lock.seek(0)
        msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
        sys.exit(main())
