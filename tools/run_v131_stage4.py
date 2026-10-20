"""Serial stage4 checks, paired simulation clocks and isolated release EXE evidence."""
from pathlib import Path
import argparse
import json
import re
import shutil
import subprocess
import run_v131_combat_feel as common
from run_v131_stage1 import junction

ROOT = common.ROOT
OUT = ROOT / 'tmp/v131_feel/stage4'
common.OUT = OUT
BASE = '2d46f32d83b0cb89345bcd9b9bec6ca83ad4d7c3'
CHANGED = ['scripts/game/ApprovedBattleController.gd', 'scripts/combat/V130RMonsterSkills.gd']


def sync_after(project):
    for rel in CHANGED + ['scripts/combat/V131SkillPresentation.gd', 'data/v131_skill_presentation.json']:
        shutil.copy2(ROOT / rel, project / rel)


def prepare(label):
    common.idle()
    project = OUT / ('project-' + label)
    if project.exists():
        raise RuntimeError('Preserve evidence: project already exists')
    for folder in ('scripts', 'scenes', 'data', 'addons'):
        shutil.copytree(ROOT / folder, project / folder)
    for name in ('project.godot', 'export_presets.cfg'):
        shutil.copy2(ROOT / name, project / name)
    for folder in ('assets', '.godot/imported'):
        junction(project / folder, ROOT / folder)
    for name in ('global_script_class_cache.cfg', 'uid_cache.bin'):
        shutil.copy2(ROOT / '.godot' / name, project / '.godot' / name)
    if label == 'before':
        for rel in CHANGED:
            (project / rel).write_bytes(subprocess.check_output(['git', 'show', BASE + ':' + rel], cwd=ROOT))
    shutil.copy2(ROOT / 'tmp/v130r_b04/v13_final/checkpoints/130401_30.json', project / 'data/v131_stage1_qa_entry.json')
    for name in ('V130RB04Stacking', 'V130RB04Campaign', 'V130RB04RandomState', 'V131CombatFeelStage2Probe', 'V131CombatFeelStage4Probe'):
        target = project / ('scripts/qa/' + name + '.gd')
        target.parent.mkdir(exist_ok=True)
        target.write_text((ROOT / ('tools/tests/' + name + '.gd')).read_text(encoding='utf-8').replace('res://tools/tests/', 'res://scripts/qa/'), encoding='utf-8')
    (project / 'scenes/qa_empty.tscn').write_text('[gd_scene format=3]\n[node name="QA" type="Node"]\n', encoding='utf-8')
    path = project / 'project.godot'
    content = re.sub(r'run/main_scene=.*', 'run/main_scene="res://scenes/qa_empty.tscn"', path.read_text(encoding='utf-8-sig'))
    path.write_text(content.replace('[debug]', 'Stage4Probe="*res://scripts/qa/V131CombatFeelStage4Probe.gd"\n\n[debug]', 1), encoding='utf-8')
    # Paired headless duration test keeps the exact archived snapshots and product AI.
    junction(project / 'tmp/v130r_b04', ROOT / 'tmp/v130r_b04')
    shutil.copytree(ROOT / 'tools/tests', project / 'tools/tests')
    timing = project / 'tools/tests/V131CombatFeelDuration.gd'
    timing.write_text(timing.read_text(encoding='utf-8').replace('await frames(5); await drain(); await frames(2)', 'await get_tree().create_timer(.45).timeout; await frames(5); await drain(); await frames(2)'), encoding='utf-8')
    print('FEEL_STAGE4_PREPARED', label)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('mode', choices=['import', 'test', 'related', 'prepare', 'export', 'launch', 'timing', 'report'])
    parser.add_argument('--label', default='after', choices=['before', 'after'])
    parser.add_argument('--auto', action='store_true')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    project = OUT / ('project-' + args.label)
    target = OUT / ('exe-' + args.label) / 'MawangFeel.exe'
    if args.mode == 'prepare':
        prepare(args.label)
    elif args.mode == 'import':
        common.run([common.engine(), '--headless', '--path', str(ROOT), '--editor', '--import'], 'import')
    elif args.mode == 'export':
        if args.label == 'after':
            sync_after(project)
        for name in ('V131CombatFeelStage4Probe',):
            (project / ('scripts/qa/' + name + '.gd')).write_text((ROOT / ('tools/tests/' + name + '.gd')).read_text(encoding='utf-8').replace('res://tools/tests/', 'res://scripts/qa/'), encoding='utf-8')
        target.parent.mkdir(parents=True, exist_ok=True)
        common.run([common.engine(), '--headless', '--path', str(project), '--export-release', 'Windows Desktop', str(target)], 'export-' + args.label, project)
    elif args.mode == 'launch':
        command = [str(target), '--', '--feel-' + args.label]
        if not args.auto: command.append('--feel-manual')
        common.run(command, 'exe-' + args.label, target.parent, timeout=600)
    elif args.mode == 'timing':
        if args.label == 'after': sync_after(project)
        probe = ROOT / 'tools/tests/V131CombatFeelStage4Probe.gd'
        (project / 'scripts/qa/V131CombatFeelStage4Probe.gd').write_text(probe.read_text(encoding='utf-8').replace('res://tools/tests/','res://scripts/qa/'), encoding='utf-8')
        common.run([common.engine(), '--headless', '--path', str(project), 'res://tools/tests/V131CombatFeelDuration.tscn', '--', 'count=1', '--stage4-timing'], 'timing-' + args.label, project)
    elif args.mode in ('test', 'related'):
        names = ['V131SkillPresentationTest'] if args.mode == 'test' else ['V131CombatFeelTest', 'V131CombatEffectsTest', 'V131UnitScaleTest', 'ContactFeedbackSyncTest', 'CombatAudioProfileTest', 'V130REngagementTest', 'V130RCommandsTest']
        for name in names:
            if not (ROOT / ('tools/tests/' + name + '.tscn')).exists():
                raise RuntimeError('Missing regression: ' + name)
            command = [common.engine(), '--headless', '--path', str(ROOT), 'res://tools/tests/' + name + '.tscn']
            if name == 'V130RCommandsTest':
                (ROOT / 'tmp/v130r_commands/stage4').mkdir(parents=True, exist_ok=True)
                command += ['--', 'unit=true', 'label=stage4']
            if name == 'V130REngagementTest': (ROOT / 'tmp/v130r_engage/unit').mkdir(parents=True,exist_ok=True)
            label = {'V131UnitScaleTest':'v131_scale-stage4', 'V130RCommandsTest':'v130r_commands-stage4', 'V130REngagementTest':'v130r_engage-stage4'}.get(name,name)
            common.run(command, label, timeout=600)
    else:
        from PIL import Image
        results = {}
        for label in ('before', 'after'):
            folder = next((OUT / 'profiles' / ('exe-' + label)).rglob('exe-result.json')).parent
            result = json.loads((folder / 'exe-result.json').read_text(encoding='utf-8'))
            results[label] = result
            for prefix in ('frame_', 'showcase_'):
                paths = sorted(folder.glob(prefix + '*.png'))
                if not paths: continue
                images = [Image.open(path).convert('RGB') for path in paths]
                duration = 50
                if prefix == 'frame_':
                    captures = result['captures']
                    duration = [max(10, round((b['wall_ms']-a['wall_ms'])/10)*10) for a,b in zip(captures,captures[1:])] + [50]
                images[0].save(OUT / (label + ('-showcase' if prefix=='showcase_' else '-day30') + '.gif'), save_all=True, append_images=images[1:], duration=duration, loop=0)
            for path in folder.glob('stage4-*.json'): shutil.copy2(path, OUT / (label + '-' + path.name))
        (OUT / 'fps-comparison.json').write_text(json.dumps(results,indent=2),encoding='utf-8')
        clocks = {}
        for label in ('before','after'):
            clocks[label] = json.loads(next((OUT / 'profiles' / ('timing-' + label)).rglob('durations.json')).read_text(encoding='utf-8'))
        summary = [{'day':a['day'],'before':a['duration'],'after':b['duration'],'delta':b['duration']-a['duration'],'same_hp':a['hp']==b['hp'],'same_win':a['win']==b['win']} for a,b in zip(clocks['before'],clocks['after'])]
        (OUT / 'timing-comparison.json').write_text(json.dumps(summary,indent=2),encoding='utf-8')
        print('FEEL_TIMING',json.dumps(summary))
        print('FEEL_FPS',json.dumps({k:{f:v[f] for f in ('fps','p95_ms','peak_enemies','frames')} for k,v in results.items()}))
        if any(r['delta']!=0 or not r['same_hp'] or not r['same_win'] for r in summary): raise SystemExit(1)


if __name__ == '__main__':
    main()
