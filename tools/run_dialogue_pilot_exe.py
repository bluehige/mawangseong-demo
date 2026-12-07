"""Build a local, isolated QA export and capture three real dialogue screens."""
import argparse
from pathlib import Path
import csv
import json
import os
import shutil
import subprocess

from run_v131_ui_feedback import engine

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'tmp/v131_text'
PROJECT=OUT/'export-project'
EXE=OUT/'pilot/MawangTextPilot.exe'


def environment(label):
    env=os.environ.copy()
    for key in ('APPDATA','LOCALAPPDATA'):
        env[key]=str(OUT/'profiles'/label/key)
        Path(env[key]).mkdir(parents=True,exist_ok=True)
    env['MAWANG_DISABLE_STEAM']='1'
    env['V131_TEXT_CAPTURE_DIR']=str(OUT/'pilot')
    return env


def run(command,label):
    tasks=csv.reader(subprocess.check_output(['tasklist.exe','/fo','csv','/nh'],text=True).splitlines())
    # Capture reads this EXE's framebuffer without focus, input or FPS timing.
    # An unrelated worktree's Godot need not be closed for isolated captures.
    live=[r[0] for r in tasks if r and (r[0].lower()=='mawangtextpilot.exe' or (label!='capture' and r[0].lower().startswith('godot')))]
    if live:raise SystemExit('Wait for existing engine/game: '+','.join(live))
    log=OUT/(label+'.log')
    with log.open('w',encoding='utf-8') as stream:
        result=subprocess.run(command,cwd=ROOT,env=environment(label),stdout=stream,stderr=subprocess.STDOUT,timeout=1200)
    lines=log.read_text(encoding='utf-8',errors='replace').splitlines()
    errors=[s for s in lines if any(k in s for k in ('SCRIPT ERROR','Parse Error','ERROR:','crashed'))]
    print(json.dumps({'phase':label,'exit':result.returncode,'errors':errors[:5],'tail':lines[-3:]},ensure_ascii=False))
    if errors or result.returncode:raise SystemExit(1)


def export():
    for folder in ('scripts','scenes','data','addons'):
        shutil.copytree(ROOT/folder,PROJECT/folder,dirs_exist_ok=True)
    for name in ('project.godot','export_presets.cfg'):
        shutil.copy2(ROOT/name,PROJECT/name)
    for folder in ('assets','.godot/imported'):
        target=PROJECT/folder;target.parent.mkdir(parents=True,exist_ok=True)
        if not target.exists():
            subprocess.run(['cmd.exe','/c','mklink','/J',str(target),str(ROOT/folder)],check=True,capture_output=True)
    for name in ('global_script_class_cache.cfg','uid_cache.bin'):
        shutil.copy2(ROOT/'.godot'/name,PROJECT/'.godot'/name)
    shutil.copy2(ROOT/'tools/tests/DialoguePilotExeProbe.gd',PROJECT/'scripts/DialoguePilotExeProbe.gd')
    settings=PROJECT/'project.godot'
    settings.write_text(settings.read_text(encoding='utf-8-sig').replace('[debug]','DialoguePilotExeProbe="*res://scripts/DialoguePilotExeProbe.gd"\n\n[debug]',1),encoding='utf-8')
    env=environment('export')
    templates=Path(env['APPDATA'])/'Godot/export_templates';templates.parent.mkdir(parents=True,exist_ok=True)
    if not templates.exists():
        subprocess.run(['cmd.exe','/c','mklink','/J',str(templates),str(Path(os.environ['APPDATA'])/'Godot/export_templates')],check=True,capture_output=True)
    EXE.parent.mkdir(parents=True,exist_ok=True)
    originals={p:p.read_bytes() for p in (ROOT/'assets').rglob('*.import')}
    try:run([engine(),'--path',str(PROJECT),'--headless','--export-release','Windows Desktop',str(EXE)],'export')
    finally:
        for p,content in originals.items():
            if p.read_bytes()!=content:p.write_bytes(content)


def main():
    parser=argparse.ArgumentParser();parser.add_argument('phase',choices=['export','capture']);args=parser.parse_args()
    if args.phase=='export':export()
    else:run([str(EXE),'--resolution','960x540','--position','60,60','--audio-driver','Dummy','--','--dialogue-pilot'],'capture')


if __name__=='__main__':main()
