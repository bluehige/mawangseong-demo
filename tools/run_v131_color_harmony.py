"""Save-isolated, serial A/B/C EXE comparison; candidates never enter assets/."""
from pathlib import Path
import argparse
import json
import os
import shutil

import run_v131_unit_scale as scale

harness = scale.harness
ROOT = harness.ROOT
OUT = ROOT / 'tmp/v131_color'
harness.OUT = OUT
IDS = ('goblin', 'slime', 'imp', 'explorer', 'thief', 'selen_trainee_paladin')


def prepare():
    harness.prepare('color')
    project = OUT / 'project-color'
    for name in ('V131UnitScaleProbe', 'V131ColorHarmonyProbe'):
        text = (ROOT / f'tools/tests/{name}.gd').read_text(encoding='utf-8')
        text = text.replace('res://tools/tests/V131UnitScaleProbe.gd', 'res://scripts/V131UnitScaleProbe.gd')
        (project / f'scripts/{name}.gd').write_text(text, encoding='utf-8')
    setting = project / 'project.godot'
    text = setting.read_text(encoding='utf-8').replace(
        'V131CombatFeelProbe="*res://scripts/V131CombatFeelProbe.gd"',
        'V131ColorHarmonyProbe="*res://scripts/V131ColorHarmonyProbe.gd"')
    setting.write_text(text, encoding='utf-8')
    print('COLOR_PREPARED')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('stage', choices=['import', 'prepare', 'test', 'timing', 'related', 'export', 'launch', 'collect'])
    parser.add_argument('--manual', action='store_true')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    os.environ['V131_COLOR_CANDIDATES'] = str(OUT)
    if args.stage == 'prepare':
        prepare()
    elif args.stage == 'import':
        harness.run([harness.engine(), '--headless', '--path', str(ROOT), '--editor', '--import'], 'import')
    elif args.stage == 'test':
        harness.run([harness.engine(), '--headless', '--path', str(ROOT),
                     'res://tools/tests/V131ColorHarmonyTest.tscn'], 'v131_scale-color-test')
    elif args.stage == 'timing':
        for label in ('original', 'A'):
            harness.run([harness.engine(), '--headless', '--path', str(ROOT),
                         'res://tools/tests/V131ColorHarmonyTiming.tscn', '--'] +
                        (['--color-A'] if label == 'A' else []), 'v131_scale-timing-' + label)
    elif args.stage == 'related':
        for name in ('V131UnitScaleTest', 'V131CombatFeelTest'):
            harness.run([harness.engine(), '--headless', '--path', str(ROOT),
                         f'res://tools/tests/{name}.tscn'], 'v131_scale-v131_feel-' + name)
    elif args.stage == 'export':
        project = OUT / 'project-color'
        target = OUT / 'exe/MawangColor.exe'
        target.parent.mkdir(parents=True, exist_ok=True)
        harness.run([harness.engine(), '--headless', '--path', str(project), '--export-release',
                     'Windows Desktop', str(target)], 'export', project)
    elif args.stage == 'launch':
        target = OUT / 'exe/MawangColor.exe'
        harness.run([str(target), '--'] + (['--color-manual'] if args.manual else []),
                    'v131_scale-color-exe', target.parent, timeout=600)
    else:
        for path in (OUT / 'profiles/v131_scale-color-exe').rglob('color-*'):
            if path.is_file():
                shutil.copy2(path, OUT / path.name)
        data = json.loads((OUT / 'color-result.json').read_text(encoding='utf-8'))
        print('COLOR_COLLECTED', data['checks'], 'checks;', len(data['failures']), 'failures')


if __name__ == '__main__':
    main()
