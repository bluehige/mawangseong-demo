"""Serial save-isolated real EXE and engine verification of B pilot art."""
import argparse
import json
import os
import shutil

import v131_color_b_pipeline as art
import run_v131_unit_scale as scale

harness = scale.harness
ROOT = harness.ROOT
OUT = ROOT / 'tmp/v131_color_b'
harness.OUT = OUT
PROJECT = OUT / 'project-pilot'
EXE = OUT / 'exe/MawangColorBPilot.exe'


def prepare():
    harness.prepare('pilot')
    for name in ('V131UnitScaleProbe', 'V131ColorBPilotProbe'):
        text = (ROOT / f'tools/tests/{name}.gd').read_text(encoding='utf-8')
        text = text.replace('res://tools/tests/V131UnitScaleProbe.gd', 'res://scripts/V131UnitScaleProbe.gd')
        (PROJECT / f'scripts/{name}.gd').write_text(text, encoding='utf-8')
    setting = PROJECT / 'project.godot'
    setting.write_text(setting.read_text(encoding='utf-8').replace(
        'V131CombatFeelProbe="*res://scripts/V131CombatFeelProbe.gd"',
        'V131ColorBPilotProbe="*res://scripts/V131ColorBPilotProbe.gd"'), encoding='utf-8')
    print('COLOR_B_PREPARED')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('stage', choices=['prepare', 'import', 'test', 'related', 'export', 'launch', 'collect'])
    parser.add_argument('--manual', action='store_true')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    os.environ['V131_COLOR_B_ORIGINALS'] = str(art.SOURCE)
    if args.stage == 'prepare':
        prepare()
    elif args.stage == 'import':
        harness.run([harness.engine(), '--headless', '--path', str(ROOT), '--editor', '--import'], 'import')
    elif args.stage == 'test':
        harness.run([harness.engine(), '--headless', '--path', str(ROOT),
                     'res://tools/tests/V131ColorBPilotTest.tscn'], 'v131_scale-pilot-test')
    elif args.stage == 'related':
        for name in ('V131UnitScaleTest', 'V131CombatFeelTest'):
            harness.run([harness.engine(), '--headless', '--path', str(ROOT),
                         f'res://tools/tests/{name}.tscn'], 'v131_scale-v131_feel-pilot-' + name)
    elif args.stage == 'export':
        EXE.parent.mkdir(parents=True, exist_ok=True)
        harness.run([harness.engine(), '--headless', '--path', str(PROJECT), '--export-release',
                     'Windows Desktop', str(EXE)], 'export', PROJECT)
    elif args.stage == 'launch':
        harness.run([str(EXE), '--'] + (['--pilot-manual'] if args.manual else []),
                    'v131_scale-pilot-exe', EXE.parent, timeout=600)
    else:
        for path in (OUT / 'profiles/v131_scale-pilot-exe').rglob('pilot-*'):
            if path.is_file():
                shutil.copy2(path, OUT / path.name)
        data = json.loads((OUT / 'pilot-result.json').read_text(encoding='utf-8'))
        print('COLOR_B_COLLECTED', data['checks'], 'checks;', len(data['failures']), 'failures')


if __name__ == '__main__':
    main()
