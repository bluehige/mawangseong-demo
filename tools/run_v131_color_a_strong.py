"""Serial, isolated targeted tests and Windows EXE evidence for stronger A."""
from pathlib import Path
import argparse
import json
import os
import shutil

import run_v131_color_harmony as color

harness = color.harness
ROOT = harness.ROOT
OUT = ROOT / 'tmp/v131_color_a2'
harness.OUT = OUT


def prepare():
    harness.prepare('strong')
    project = OUT / 'project-strong'
    for name in ('V131UnitScaleProbe', 'V131ColorHarmonyProbe', 'V131ColorAStrongProbe'):
        source = (ROOT / f'tools/tests/{name}.gd').read_text(encoding='utf-8')
        for base in ('V131UnitScaleProbe', 'V131ColorHarmonyProbe'):
            source = source.replace(f'res://tools/tests/{base}.gd', f'res://scripts/{base}.gd')
        (project / f'scripts/{name}.gd').write_text(source, encoding='utf-8')
    setting = project / 'project.godot'
    setting.write_text(setting.read_text(encoding='utf-8').replace(
        'V131CombatFeelProbe="*res://scripts/V131CombatFeelProbe.gd"',
        'V131ColorAStrongProbe="*res://scripts/V131ColorAStrongProbe.gd"'), encoding='utf-8')
    print('STRONG_PREPARED')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('stage', choices=['import', 'test', 'related', 'timing', 'prepare', 'export', 'launch', 'collect'])
    parser.add_argument('--manual', action='store_true')
    parser.add_argument('--day', type=int, default=1, choices=[1, 27])
    parser.add_argument('--original', action='store_true')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    os.environ['V131_COLOR_CANDIDATES'] = str(ROOT / 'tmp/v131_color')
    if args.stage == 'prepare':
        prepare()
    elif args.stage == 'import':
        harness.run([harness.engine(), '--headless', '--path', str(ROOT), '--editor', '--import'], 'import')
    elif args.stage in ('test', 'related', 'timing'):
        scenes = [('V131ColorAStrongTest', [])] if args.stage == 'test' else (
            [('V131UnitScaleTest', []), ('V131CombatFeelTest', [])] if args.stage == 'related' else
            [('V131ColorHarmonyTiming', []), ('V131ColorHarmonyTiming', ['--', '--color-A'])])
        for index, (name, extra) in enumerate(scenes):
            harness.run([harness.engine(), '--headless', '--path', str(ROOT),
                         f'res://tools/tests/{name}.tscn'] + extra, f'v131_scale-v131_feel-{args.stage}-{index}')
    elif args.stage == 'export':
        target = OUT / 'exe/MawangStrong.exe'
        target.parent.mkdir(parents=True, exist_ok=True)
        project = OUT / 'project-strong'
        harness.run([harness.engine(), '--headless', '--path', str(project), '--export-release',
                     'Windows Desktop', str(target)], 'export', project)
    elif args.stage == 'launch':
        target = OUT / 'exe/MawangStrong.exe'
        extra = ['--color-manual'] if args.manual else []
        if args.day == 27:
            extra.append('--strong-day27')
        if args.original:
            extra.append('--color-original')
        label = f'v131_scale-exe-day{args.day}-' + ('original' if args.original else 'strong')
        harness.run([str(target), '--'] + extra, label, target.parent, timeout=600)
    else:
        for label in ('v131_scale-exe-day1-strong', 'v131_scale-exe-day27-strong', 'v131_scale-exe-day27-original'):
            destination = OUT if 'day1' in label else OUT / ('day27-original' if label.endswith('original') else 'day27-strong')
            destination.mkdir(parents=True, exist_ok=True)
            profile = OUT / 'profiles' / label
            for pattern in ('color-*', 'atlas-*', 'scale-*'):
                for source in profile.rglob(pattern):
                    if source.is_file():
                        shutil.copy2(source, destination / source.name)
        result = json.loads((OUT / 'color-result.json').read_text(encoding='utf-8'))
        print('STRONG_COLLECTED', result['checks'], 'checks;', len(result['failures']), 'failures')


if __name__ == '__main__':
    main()
