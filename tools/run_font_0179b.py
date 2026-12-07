"""Isolated font census and serial renderer checks, reusing the 0179 PID guard."""
import argparse
import io
from pathlib import Path
import re
import shutil
import subprocess
import tarfile
import run_text_popup_0179 as runner

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v133_0179b'

def baseline_project():
    target=OUT/'baseline_stage'
    target.mkdir(parents=True,exist_ok=True)
    old=ROOT/'tmp/v133_0179/android_stage'
    for folder in ['assets','.godot']:
        if not (target/folder).exists(): shutil.copytree(old/folder,target/folder)
    source=subprocess.check_output(['git','archive','a20fc6bf','scripts','scenes','data','project.godot','assets/ui/kit/StyleB.tres'],cwd=ROOT)
    with tarfile.open(fileobj=io.BytesIO(source)) as tar: tar.extractall(target,filter='data')
    (target/'tools/tests').mkdir(parents=True,exist_ok=True)
    for name in ['V133Font0179bTest.gd','V133Font0179bTest.tscn']:
        shutil.copy2(ROOT/'tools/tests'/name,target/'tools/tests'/name)
    path=target/'project.godot'
    value=re.sub(r'enabled=PackedStringArray\([^\n]*\)','enabled=PackedStringArray()',path.read_text(encoding='utf-8'))
    path.write_text(value,encoding='utf-8')
    return target

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--phase', default='after', choices=['before', 'after'])
    parser.add_argument('--resolution', default='1920x1080')
    parser.add_argument('--headless', action='store_true')
    parser.add_argument('--capture', action='store_true')
    parser.add_argument('--mobile', action='store_true')
    parser.add_argument('--language')
    parser.add_argument('--scale', type=float)
    args = parser.parse_args()
    runner.OUT = OUT
    label = args.phase + '-' + args.resolution + ('-mobile' if args.mobile else '')
    output = OUT / label
    output.mkdir(parents=True, exist_ok=True)
    command = ['--resolution', args.resolution, '--audio-driver', 'Dummy', '--rendering-method', 'gl_compatibility']
    if args.headless: command += ['--headless']
    command += ['res://tools/tests/V133Font0179bTest.tscn', '--', 'out='+str(output), 'phase='+args.phase, 'size='+args.resolution]
    if args.capture: command += ['--capture']
    if args.mobile: command += ['--mobile-touch-ui']
    if args.language: command += ['language='+args.language]
    if args.scale: command += ['scale='+str(args.scale)]
    return runner.run(label, command, project=baseline_project() if args.phase=='before' else ROOT, timeout=500)

if __name__ == '__main__': raise SystemExit(main())
