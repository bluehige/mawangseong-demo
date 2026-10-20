"""Serial stage3 evidence. Never uses the player's profile or changes refs."""
from pathlib import Path
import argparse
import json
import shutil
import subprocess
import run_v131_combat_feel as common
from run_v131_stage1 import junction

ROOT = common.ROOT
OUT = ROOT / 'tmp/v131_feel/stage3'
common.OUT = OUT
BASE = '3119da15e8c7cc090bb246ada1ffd775368f9ba1'


def prepare(label, inventory_only=False):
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
        for rel in ('scripts/units/Unit.gd', 'scripts/units/ApprovedBattleUnit.gd',
                    'scripts/combat/V131CombatFeel.gd', 'scripts/combat/V131CombatEffects.gd', 'scripts/ui/PortraitHealthBar.gd'):
            (project / rel).write_bytes(subprocess.check_output(['git', 'show', BASE + ':' + rel], cwd=ROOT))
    if inventory_only:
        return
    shutil.copy2(ROOT / 'tmp/v130r_b04/v13_final/checkpoints/130401_30.json', project / 'data/v131_stage1_qa_entry.json')
    for name in ('V130RB04Stacking', 'V130RB04Campaign', 'V130RB04RandomState',
                 'V131CombatFeelStage2Probe', 'V131VisualProfileExeProbe'):
        target = project / ('scripts/qa/' + name + '.gd')
        target.parent.mkdir(exist_ok=True)
        target.write_text((ROOT / ('tools/tests/' + name + '.gd')).read_text(encoding='utf-8')
                          .replace('res://tools/tests/', 'res://scripts/qa/'), encoding='utf-8')
    (project / 'scenes/qa_empty.tscn').write_text('[gd_scene format=3]\n[node name="QA" type="Node"]\n', encoding='utf-8')
    path = project / 'project.godot'
    content = path.read_text(encoding='utf-8-sig').replace('res://scenes/main/Main.tscn', 'res://scenes/qa_empty.tscn')
    path.write_text(content.replace('[debug]', 'Stage3Probe="*res://scripts/qa/V131VisualProfileExeProbe.gd"\n\n[debug]', 1), encoding='utf-8')
    print('FEEL_STAGE3_PREPARED', label)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('mode', choices=['inventory', 'migrate', 'prepare', 'export', 'launch', 'test', 'related', 'report'])
    parser.add_argument('--label', default='after', choices=['before', 'after'])
    parser.add_argument('--check', default='')
    parser.add_argument('--pixel-tolerance', type=int, default=0, choices=range(0, 3), help='Per-channel 8-bit capture tolerance; raw difference always reported')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    project = OUT / ('project-' + args.label)
    target = OUT / ('exe-' + args.label) / 'MawangFeel.exe'
    if args.mode == 'inventory':
        baseline = OUT/'project-before'
        if not baseline.exists(): prepare('before', inventory_only=True)
        (baseline/'tools/tests').mkdir(parents=True, exist_ok=True)
        (baseline/'tmp/v131_feel/stage3').mkdir(parents=True, exist_ok=True)
        for name in ('V131VisualProfileInventory.gd','V131VisualProfileInventory.tscn'):
            shutil.copy2(ROOT/'tools/tests'/name, baseline/'tools/tests'/name)
        common.run([common.engine(), '--headless', '--path', str(baseline), 'res://tools/tests/V131VisualProfileInventory.tscn'], 'inventory-baseline', baseline)
        shutil.copy2(baseline/'tmp/v131_feel/stage3/legacy-inventory.json', OUT/'legacy-inventory.json')
    elif args.mode == 'migrate':
        data = json.loads((OUT/'legacy-inventory.json').read_text(encoding='utf-8'))
        units = data['units']
        for profile in units.values(): profile['display_height'] = float(profile.pop('display_height_exact'))
        def encode(value, depth=0):
            if not isinstance(value, dict) or depth >= 6:
                return json.dumps(value, ensure_ascii=False, separators=(',', ':'))
            return '{\n'+',\n'.join('  '*(depth+1)+json.dumps(k, ensure_ascii=False)+': '+encode(v,depth+1) for k,v in value.items())+'\n'+'  '*depth+'}'
        (ROOT/'data/unit_visual_profiles.json').write_text(encode({'schema':1,'frame_index_base':0,'units':units})+'\n', encoding='utf-8')
        print('FEEL_MIGRATE',len(units),'species; binary64 height precision retained')
    elif args.mode == 'prepare':
        prepare(args.label)
    elif args.mode == 'export':
        if args.label == 'after':
            for rel in ('scripts/units/Unit.gd', 'scripts/units/ApprovedBattleUnit.gd', 'scripts/units/UnitVisualProfiles.gd',
                        'scripts/combat/V131CombatFeel.gd', 'scripts/combat/V131CombatEffects.gd',
                        'scripts/ui/PortraitHealthBar.gd', 'data/unit_visual_profiles.json'):
                shutil.copy2(ROOT/rel, project/rel)
        target.parent.mkdir(parents=True, exist_ok=True)
        common.run([common.engine(), '--headless', '--path', str(project), '--export-release',
                    'Windows Desktop', str(target)], 'export-' + args.label, project)
    elif args.mode == 'launch':
        common.run([str(target), '--', '--feel-manual'], 'exe-' + args.label, target.parent, timeout=300)
    elif args.mode in ('test', 'related'):
        names = ['V131VisualProfilesTest'] if args.mode == 'test' else [
            'V130REngagementTest', 'V130SavePlotTest', 'V130RFixB01Test', 'V130RCommandsTest',
            'V131CombatFeelTest', 'V131UnitScaleTest', 'V131CombatEffectsTest']
        for name in names:
            if args.check and name not in args.check.split(','):
                continue
            output_folders = {'V130RCommandsTest':'tmp/v130r_commands/stage3',
                              'V130REngagementTest':'tmp/v130r_engage/unit',
                              'V130RFixB01Test':'tmp/v130r_b01',
                              'V130SavePlotTest':'tmp/v130_m6', 'V131UnitScaleTest':'tmp/v131_scale'}
            if name in output_folders: (ROOT/output_folders[name]).mkdir(parents=True, exist_ok=True)
            prefix = {'V130RCommandsTest':'v130r_commands-','V130REngagementTest':'v130r_engage-','V130RFixB01Test':'v130r_b01-','V130SavePlotTest':'v130_m6-'}
            label = prefix.get(name,'v131_scale-') + name
            command = [common.engine(), '--headless', '--path', str(ROOT), 'res://tools/tests/' + name + '.tscn']
            if name=='V130RCommandsTest': command += ['--', 'unit=true', 'label=stage3']
            common.run(command, label, timeout=600)
    else:
        from PIL import Image
        import numpy as np
        result = {}
        records = []
        for label in ('before', 'after'):
            profile = next((OUT / 'profiles' / ('exe-' + label)).rglob('scene.png')).parent
            shutil.copy2(profile / 'scene.png', OUT / (label + '.png'))
            records.append(json.loads((profile / 'anchors.json').read_text(encoding='utf-8')))
            result[label] = json.loads((profile / 'fps.json').read_text(encoding='utf-8'))
        a, b = [np.array(Image.open(OUT / (label + '.png'))) for label in ('before', 'after')]
        result.update(different_pixels=int(np.any(a != b, axis=2).sum()), max_channel_delta=int(np.abs(a.astype(int)-b).max()),
                      pixel_tolerance=args.pixel_tolerance,
                      pixels_over_tolerance=int(np.any(np.abs(a.astype(int)-b.astype(int)) > args.pixel_tolerance, axis=2).sum()),
                      anchors_equal=records[0] == records[1], anchor_count=len(records[0]))
        (OUT / 'comparison.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
        print(json.dumps(result))
        if result['pixels_over_tolerance'] or not result['anchors_equal']:
            raise SystemExit(1)


if __name__ == '__main__':
    main()
