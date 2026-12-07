"""Serial stage2 checks and isolated release EXE evidence; never reads player saves."""
from pathlib import Path
import argparse
import json
import re
import shutil
import subprocess
import run_v131_combat_feel as common
from run_v131_stage1 import junction

ROOT = common.ROOT
OUT = ROOT / 'tmp/v131_feel/stage2'
common.OUT = OUT


def prepare(label):
    common.idle()
    project = OUT / ('project-' + label)
    if project.exists():
        raise RuntimeError('Preserve existing evidence; use a fresh project label')
    for folder in ('scripts', 'scenes', 'data', 'addons'):
        shutil.copytree(ROOT / folder, project / folder)
    if label=='before':
        relative = 'scripts/game/ApprovedBattleController.gd'
        (project / relative).write_bytes(subprocess.check_output(['git','show','5e3906d9e6ae8701ff81d4e4de2436eb837d788b:'+relative],cwd=ROOT))
    for name in ('project.godot', 'export_presets.cfg'):
        shutil.copy2(ROOT / name, project / name)
    for folder in ('assets', '.godot/imported'):
        junction(project / folder, ROOT / folder)
    for name in ('global_script_class_cache.cfg', 'uid_cache.bin'):
        shutil.copy2(ROOT / '.godot' / name, project / '.godot' / name)
    shutil.copy2(ROOT / 'tmp/v130r_b04/v13_final/checkpoints/130401_30.json',
                 project / 'data/v131_stage1_qa_entry.json')
    for name in ('V130RB04Stacking', 'V130RB04Campaign', 'V130RB04RandomState', 'V131CombatFeelStage2Probe'):
        target = project / ('scripts/qa/' + name + '.gd')
        target.parent.mkdir(exist_ok=True)
        target.write_text((ROOT / ('tools/tests/' + name + '.gd')).read_text(encoding='utf-8')
                          .replace('res://tools/tests/', 'res://scripts/qa/'), encoding='utf-8')
    (project / 'scenes/qa_empty.tscn').write_text('[gd_scene format=3]\n[node name="QA" type="Node"]\n', encoding='utf-8')
    p = project / 'project.godot'
    content = re.sub(r'run/main_scene=.*', 'run/main_scene="res://scenes/qa_empty.tscn"', p.read_text(encoding='utf-8-sig'))
    content = content.replace('[debug]', 'Stage2Probe="*res://scripts/qa/V131CombatFeelStage2Probe.gd"\n\n[debug]', 1)
    p.write_text(content, encoding='utf-8')
    print('FEEL_STAGE2_PREPARED', label)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('mode', choices=['prepare', 'export', 'launch', 'test', 'related', 'report', 'import'])
    parser.add_argument('--label', default='after', choices=['before', 'after', 'reduce'])
    parser.add_argument('--check', default='')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    project = OUT / ('project-' + args.label)
    if args.mode == 'prepare':
        prepare(args.label)
    elif args.mode == 'export':
        probe = 'V131CombatFeelStage2Probe.gd'
        (project / 'scripts/qa' / probe).write_text((ROOT / 'tools/tests' / probe).read_text(encoding='utf-8')
                                                   .replace('res://tools/tests/','res://scripts/qa/'),encoding='utf-8')
        target = OUT / ('exe-' + args.label) / 'MawangFeel.exe'
        target.parent.mkdir(parents=True, exist_ok=True)
        common.run([common.engine(), '--headless', '--path', str(project), '--export-release',
                    'Windows Desktop', str(target)], 'export-' + args.label, project)
    elif args.mode == 'launch':
        target = OUT / ('exe-' + args.label) / 'MawangFeel.exe'
        common.run([str(target), '--', '--feel-' + args.label, '--feel-manual'],
                   'exe-' + args.label, target.parent, timeout=600)
    elif args.mode == 'import':
        common.run([common.engine(), '--headless', '--path', str(ROOT), '--editor', '--import'], 'import')
    elif args.mode in ('test', 'related'):
        names = ['V131CombatEffectsTest'] if args.mode == 'test' else ['V131CombatFeelTest', 'V131UnitScaleTest', 'ContactFeedbackSyncTest', 'CombatAudioProfileTest']
        for name in names:
            if args.check and name not in args.check.split(','):
                continue
            common.run([common.engine(), '--headless', '--path', str(ROOT), 'res://tools/tests/' + name + '.tscn'],
                       'v131_scale-related' if name=='V131UnitScaleTest' else name)
    else:
        from PIL import Image
        for label in ('before', 'after'):
            result = next((OUT / 'profiles' / ('exe-' + label)).rglob('exe-result.json'))
            shutil.copy2(result, OUT / (label + '-exe-result.json'))
            data = json.loads(result.read_text(encoding='utf-8'))
            images = [Image.open(p).convert('RGB') for p in sorted(result.parent.glob('frame_*.png'))]
            durations = [max(10, round((b['wall_ms']-a['wall_ms'])/10)*10) for a,b in zip(data['captures'],data['captures'][1:])] + [50]
            images[0].save(OUT / (label + '.gif'), save_all=True, append_images=images[1:], duration=durations, loop=0)
        print('FEEL_STAGE2_REPORT_COLLECTED')


if __name__ == '__main__':
    main()
