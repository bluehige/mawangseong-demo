"""Local-only serial EXE, readability and timing evidence for combat-feel stage 5."""
from pathlib import Path
import argparse
import json
import shutil
import subprocess
import tarfile
import time
import run_v131_combat_feel as common
from run_v131_stage1 import junction

ROOT = common.ROOT
OUT = ROOT / 'tmp/v131_feel/final'
common.OUT = OUT
BASE = common.BASE


def prepare(label):
    common.idle()
    project = OUT / ('project-' + label)
    if project.exists():
        raise RuntimeError('Preserve existing project evidence')
    project.mkdir(parents=True)
    if label == 'baseline':
        # Exact 1.3.0 runtime assets and scripts; no shared current-art junction.
        proc = subprocess.Popen(['git', 'archive', BASE, 'project.godot', 'export_presets.cfg',
                                 'scripts', 'scenes', 'data', 'assets', 'addons'], cwd=ROOT, stdout=subprocess.PIPE)
        with tarfile.open(fileobj=proc.stdout, mode='r|') as archive:
            for member in archive:
                if member.name.startswith('assets/source/'):
                    continue
                target = (project / member.name).resolve()
                if not target.is_relative_to(project.resolve()):
                    raise RuntimeError('Unsafe archive path')
                archive.extract(member, project)
        if proc.wait():
            raise RuntimeError('git archive failed')
    else:
        for folder in ('scripts', 'scenes', 'data', 'addons'):
            shutil.copytree(ROOT / folder, project / folder)
        for name in ('project.godot', 'export_presets.cfg'):
            shutil.copy2(ROOT / name, project / name)
        junction(project / 'assets', ROOT / 'assets')
        junction(project / '.godot/imported', ROOT / '.godot/imported')
        for name in ('global_script_class_cache.cfg', 'uid_cache.bin'):
            shutil.copy2(ROOT / '.godot' / name, project / '.godot' / name)
        if label=='pretune':
            for rel in ['scripts/combat/V131CombatEffects.gd','scripts/combat/V131CombatFeel.gd','scripts/combat/V131SkillPresentation.gd','scripts/core/UISettings.gd','scripts/game/ApprovedBattleController.gd','scripts/game/GameRoot.gd','scripts/ui/SettingsWorkspaceUI.gd']:
                (project/rel).write_bytes(subprocess.check_output(['git','show','7d84e820:'+rel],cwd=ROOT))
    sync_probe(project)
    for day in (20, 30):
        shutil.copy2(ROOT / f'tmp/v130r_b04/v13_final/checkpoints/130401_{day}.json',
                     project / f'data/v131_final_entry_{day}.json')
    (project / 'scenes/qa_final.tscn').write_text('[gd_scene format=3]\n[node name="QA" type="Node"]\n', encoding='utf-8')
    import re
    path = project / 'project.godot'
    s = re.sub(r'run/main_scene=.*', 'run/main_scene="res://scenes/qa_final.tscn"', path.read_text(encoding='utf-8-sig'))
    s = s.replace('[debug]', 'FinalProbe="*res://scripts/qa/V131CombatFeelFinalProbe.gd"\n\n[debug]', 1)
    path.write_text(s, encoding='utf-8')
    # Headless paired traces use the same QA campaign entries and production AI.
    junction(project / 'tmp/v130r_b04', ROOT / 'tmp/v130r_b04')
    print('FEEL_FINAL_PREPARED', label, flush=True)


def sync_probe(project):
    for name in ('V130RB04Stacking', 'V130RB04Campaign', 'V130RB04RandomState', 'V131CombatFeelFinalProbe'):
        path = project / f'scripts/qa/{name}.gd'
        path.parent.mkdir(exist_ok=True)
        path.write_text((ROOT / f'tools/tests/{name}.gd').read_text(encoding='utf-8').replace('res://tools/tests/', 'res://scripts/qa/'), encoding='utf-8')
    (project / 'scripts/qa/FinalFastUnit.gd').write_text((ROOT / 'tools/tests/V130RB04FastUnit.gd').read_text(encoding='utf-8'),encoding='utf-8')
    (project / 'scripts/qa/FinalTimingController.gd').write_text('''extends "res://scripts/game/ApprovedBattleController.gd"
func make_unit(id: String, stats: Dictionary, faction: String, room_id: String) -> Node:
	var unit = preload("res://scripts/qa/FinalFastUnit.gd").new()
	unit.battle_map=map; unit.battle_runtime=self
	actors.add_child(unit); unit.setup(id,stats,faction,room_id)
	unit.attach_map_visuals(visuals)
	if has_method("_configure_combat_feel"): call("_configure_combat_feel",unit)
	root._connect_combat_unit(unit)
	return unit
''',encoding='utf-8')


def main():
    p = argparse.ArgumentParser()
    p.add_argument('mode', choices=['prepare', 'import', 'export', 'launch', 'trace', 'test', 'related', 'report'])
    p.add_argument('--label', default='current', choices=['baseline', 'current','pretune'])
    p.add_argument('--case', default='30C')
    p.add_argument('--auto', action='store_true')
    p.add_argument('--warm', type=float, default=24)
    p.add_argument('--renderer', default='gl_compatibility', choices=['gl_compatibility','forward_plus'])
    p.add_argument('--tag', default='')
    p.add_argument('--normal-only', action='store_true')
    p.add_argument('--uncapped', action='store_true')
    args = p.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    project = OUT / ('project-' + args.label)
    exe = OUT / ('exe-' + args.label) / 'MawangFeelFinal.exe'
    if args.mode == 'prepare': prepare(args.label)
    elif args.mode == 'import':
        common.run([common.engine(), '--headless', '--path', str(project), '--editor', '--import'], 'import-' + args.label, project)
    elif args.mode == 'export':
        sync_probe(project)
        if args.label=='current':
            for folder in ('scripts', 'data'):
                shutil.copytree(ROOT / folder, project / folder, dirs_exist_ok=True)
        exe.parent.mkdir(exist_ok=True)
        common.run([common.engine(), '--headless', '--path', str(project), '--export-release', 'Windows Desktop', str(exe)], 'export-' + args.label, project)
    elif args.mode in ('launch','trace'):
        sync_probe(project)
        command=([str(exe),'--rendering-method',args.renderer] if args.mode=='launch' else [common.engine(),'--headless','--path',str(project)])+['--', 'case='+args.case, 'label='+args.label,'warm='+str(args.warm)]
        if not args.auto: command.append('--manual')
        if args.normal_only: command.append('--normal-only')
        if args.uncapped: command.append('--uncapped')
        common.run(command, ('exe' if args.mode=='launch' else 'trace')+'-'+args.label+'-'+args.case+args.tag, project, timeout=900)
    elif args.mode in ('test','related'):
        names = ['V131CombatFeelFinalTest'] if args.mode=='test' else ['V131CombatFeelTest','V131CombatEffectsTest','ContactFeedbackSyncTest','CombatAudioProfileTest','V131SkillPresentationTest','V131UnitScaleTest']
        for name in names:
            label = 'v131_scale' if name=='V131UnitScaleTest' else name
            common.run([common.engine(),'--headless','--path',str(ROOT),'res://tools/tests/'+name+'.tscn'], label+'-'+str(time.time_ns()), timeout=600)
    else:
        from PIL import Image, ImageDraw
        results={}
        for label in ('baseline','current'):
            result_path=next((OUT/'profiles'/('exe-'+label+'-30C')).rglob('final-result.json'))
            results[label]=json.loads(result_path.read_text(encoding='utf-8'))
        for scene in ('normal','mass'):
            frames=[]
            for i in range(60):
                canvas=Image.new('RGB',(960,300),'#201824')
                draw=ImageDraw.Draw(canvas)
                for j,label in enumerate(('baseline','current')):
                    if scene=='normal':
                        folder=next((OUT/'profiles'/('exe-'+label+'-30C-normalfix')).rglob('normal_00.png')).parent
                    else:
                        folder=next((OUT/'profiles'/('exe-'+label+'-30C')).rglob('final-result.json')).parent
                    image=Image.open(folder/f'{scene}_{i:02d}.png').convert('RGB')
                    image.thumbnail((480,270))
                    canvas.paste(image,(j*480,30))
                    draw.text((j*480+12,9),'1.3.0 f048a2b2' if j==0 else '1.3.1 current',fill='white')
                frames.append(canvas)
            frames[0].save(OUT/(scene+'-before-after.gif'),save_all=True,append_images=frames[1:],duration=50,loop=0)
        (OUT/'comparison.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf-8')
        print('FEEL_FINAL_REPORT',json.dumps({k:v.get('performance') for k,v in results.items()}))
        if any(v.get('failures') for v in results.values()): raise SystemExit(1)


if __name__ == '__main__': main()
