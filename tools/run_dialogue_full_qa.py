"""Serial isolated 0121b, story-flow, ownership and actual EXE capture checks."""
import argparse
import csv
import json
import os
from pathlib import Path
import shutil
import subprocess
import dialogue_full as f
from run_v131_ui_feedback import engine

ROOT=f.ROOT
OUT=f.OUT
PROJECT=OUT/'export-project'
EXE=OUT/'exe/MawangTextFull.exe'


def environment(label):
    env=os.environ.copy()
    for key in ('APPDATA','LOCALAPPDATA'):
        env[key]=str(OUT/'profiles'/('v130r_b01-v130r_b04-'+label)/key)
        Path(env[key]).mkdir(parents=True,exist_ok=True)
    env['MAWANG_DISABLE_STEAM']='1';env['V131_TEXT_CAPTURE_DIR']=str(OUT)
    env['PYTHONIOENCODING']='utf-8'
    return env


def run(command,label,env=None):
    tasks=csv.reader(subprocess.check_output(['tasklist.exe','/fo','csv','/nh'],text=True).splitlines())
    live=[r[0] for r in tasks if r and (r[0].lower().startswith('godot') or r[0].lower()=='mawangtextfull.exe')]
    if live:raise RuntimeError('Existing engine/game must finish: '+','.join(live))
    with (OUT/(label+'.log')).open('w',encoding='utf-8') as stream:
        result=subprocess.run(command,cwd=ROOT,env=env or environment(label),stdout=stream,stderr=subprocess.STDOUT,timeout=3600)
    lines=(OUT/(label+'.log')).read_text(encoding='utf-8',errors='replace').splitlines()
    errors=[s for s in lines if any(k in s for k in ('SCRIPT ERROR','Parse Error','ERROR:','crashed'))]
    record={'exit':result.returncode,'errors':errors[:10],'error_count':len(errors),'tail':lines[-4:]}
    f.save(OUT/('qa-'+label+'-summary.json'),record)
    print(json.dumps({'phase':label,**record},ensure_ascii=False),flush=True)
    if errors or result.returncode:raise SystemExit(1)


def export(probe_name='DialogueFullExeProbe.gd', capture_plan=None):
    for folder in ('scripts','scenes','data','addons','tools/tests'):
        shutil.copytree(ROOT/folder,PROJECT/folder,dirs_exist_ok=True)
    for name in ('project.godot','export_presets.cfg'):shutil.copy2(ROOT/name,PROJECT/name)
    for folder in ('assets','.godot/imported'):
        target=PROJECT/folder;target.parent.mkdir(parents=True,exist_ok=True)
        if not target.exists():subprocess.run(['cmd.exe','/c','mklink','/J',str(target),str(ROOT/folder)],check=True,capture_output=True)
    for name in ('global_script_class_cache.cfg','uid_cache.bin'):shutil.copy2(ROOT/'.godot'/name,PROJECT/'.godot'/name)
    # Autoload uses the inherited capture helper; both scripts are packaged only
    # in the isolated QA copy, never registered in the product project settings.
    for name in (probe_name,'DialoguePilotExeProbe.gd'):shutil.copy2(ROOT/'tools/tests'/name,PROJECT/'scripts'/name)
    if capture_plan is not None:shutil.copy2(capture_plan,PROJECT/'scripts/DialogueClaudeCapturePlan.json')
    probe=PROJECT/'scripts'/probe_name
    probe.write_text(probe.read_text(encoding='utf-8').replace('res://tools/tests/DialoguePilotExeProbe.gd','res://scripts/DialoguePilotExeProbe.gd'),encoding='utf-8')
    settings=PROJECT/'project.godot'
    settings.write_text(settings.read_text(encoding='utf-8-sig').replace('[debug]','DialogueFullExeProbe="*res://scripts/'+probe_name+'"\n\n[debug]',1),encoding='utf-8')
    env=environment('export');templates=Path(env['APPDATA'])/'Godot/export_templates';templates.parent.mkdir(parents=True,exist_ok=True)
    if not templates.exists():subprocess.run(['cmd.exe','/c','mklink','/J',str(templates),str(Path(os.environ['APPDATA'])/'Godot/export_templates')],check=True,capture_output=True)
    EXE.parent.mkdir(parents=True,exist_ok=True)
    originals={p:p.read_bytes() for p in (ROOT/'assets').rglob('*.import')}
    original_uids={p:p.read_bytes() for p in (ROOT/'assets').rglob('*.uid')}
    try:run([engine(),'--path',str(PROJECT),'--headless','--export-release','Windows Desktop',str(EXE)],'export',env)
    finally:
        for p,content in {**originals,**original_uids}.items():
            if p.read_bytes()!=content:p.write_bytes(content)
        removed=[]
        for p in set((ROOT/'assets').rglob('*.uid'))-set(original_uids):
            assert p.resolve().is_relative_to((ROOT/'assets').resolve()),'Generated UID escaped asset workspace'
            p.unlink();removed.append(p.relative_to(ROOT).as_posix())
        f.save(OUT/'export-preservation.json',{'imports':len(originals),'existing_uids':len(original_uids),'new_generated_uids_removed':removed})


def main():
    p=argparse.ArgumentParser();p.add_argument('phase',choices=['layout','layout-partial','flow','campaign','ownership','integration','export','capture']);args=p.parse_args()
    if args.phase=='export':export();return
    if args.phase=='capture':run([str(EXE),'--resolution','960x540','--position','60,60','--audio-driver','Dummy','--','--dialogue-full'],'capture');return
    if args.phase in ('layout','layout-partial'):
        evidence=f.d.read(f.EVIDENCE);manifest=f.d.read(OUT/'manifest.json');selected={r['key']:r['text'] for r in evidence['selected']}
        if args.phase=='layout':assert len(selected)==len(manifest),'Full rewrite still has pending scenes'
        else:
            documents={s:f.d.read(ROOT/s) for s in {r['source'] for r in manifest} if not s.endswith('.gd')}
            scripts={s:(ROOT/s).read_bytes().decode('utf-8-sig') for s in {r['source'] for r in manifest} if s.endswith('.gd')}
            selected={}
            for row in manifest:
                if row['source'].endswith('.gd'):
                    raw=scripts[row['source']];a,b=f.loc_span(raw,row);value=json.loads(raw[a:b])
                else:value=f.d.pointer_get(documents[row['source']],row['pointer'])
                selected[row['output_key']]=value
        f.save(OUT/'qa_selected.json',selected)
    scenes={'layout':'DialogueFullMeasure','layout-partial':'DialogueFullMeasure','flow':'DialogueFullFlow','campaign':'DialogueFullCampaign','ownership':'V130RFixB01Test','integration':'V122StoryRuntimeIntegrationTest'}
    scene=scenes[args.phase]
    # B01 scene filename differs from its script in some historical worktrees.
    if not (ROOT/'tools/tests'/(scene+'.tscn')).exists():
        candidate=next((x for x in (ROOT/'tools/tests').glob('*.tscn') if scene+'.gd' in x.read_text(encoding='utf-8-sig')),None)
        assert candidate is not None,scene
        scene=candidate.stem
    command=[engine(),'--headless','--path',str(ROOT),'--audio-driver','Dummy','res://tools/tests/'+scene+'.tscn']
    if args.phase=='ownership':command+=['--','case=unit','out=res://tmp/v131_text/full/ownership']
    if args.phase=='campaign':command+=['--','seeds=130401','retries=1']
    run(command,args.phase)
    if args.phase=='flow':
        run([engine(),'--headless','--path',str(ROOT),'--audio-driver','Dummy','res://tools/tests/DialogueFullCampaign.tscn','--','seeds=130401','retries=1'],'campaign')


if __name__=='__main__':main()
