"""Serial renderer checks in an isolated profile; owns only its exact child PID."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'tmp/v133_0179'

def engine():
    shim=Path(shutil.which('godot-gui.cmd'))
    return re.search(r'"([^"\r\n]+\.exe)"',shim.read_text())[1]

def run(label, args, project=ROOT, timeout=180, editor_settings=False):
    OUT.mkdir(parents=True,exist_ok=True)
    env=os.environ.copy()
    if not editor_settings:
        for key in ('APPDATA','LOCALAPPDATA'):
            env[key]=str(OUT/'profiles'/label/key); Path(env[key]).mkdir(parents=True,exist_ok=True)
    env['MAWANG_DISABLE_STEAM']='1'
    log=OUT/(label+'.log'); start=time.monotonic()
    with log.open('w',encoding='utf-8') as stream:
        process=subprocess.Popen([engine(),'--path',str(project),*args],env=env,stdout=stream,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            while process.poll() is None:
                time.sleep(.3)
                content=log.read_text(encoding='utf-8',errors='replace')
                if 'SCRIPT ERROR:' in content or time.monotonic()-start>timeout:
                    process.terminate(); process.wait(); break
        finally:
            if process.poll() is None: process.terminate(); process.wait()
    content=log.read_text(encoding='utf-8',errors='replace')
    errors=re.findall(r'^(?:SCRIPT ERROR:|ERROR:).*$',content,re.M)
    summary=dict(label=label,exit=process.returncode,errors=errors[:12],seconds=round(time.monotonic()-start,1),pid=process.pid,remaining=process.poll() is None)
    (OUT/(label+'_summary.json')).write_text(json.dumps(summary,ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps(summary,ensure_ascii=False),flush=True)
    return int(bool(process.returncode or errors))

def main():
    p=argparse.ArgumentParser(); p.add_argument('--resolution',default='1920x1080'); p.add_argument('--headless',action='store_true'); p.add_argument('--mobile',action='store_true'); p.add_argument('--capture',action='store_true'); p.add_argument('--fullscreen',action='store_true'); args=p.parse_args()
    label=args.resolution+('-mobile' if args.mobile else '')+('-headless' if args.headless else '')+('-fullscreen' if args.fullscreen else '')
    output=OUT/label; output.mkdir(parents=True,exist_ok=True)
    command=['--resolution',args.resolution,'--audio-driver','Dummy','--rendering-method','gl_compatibility']
    if args.headless: command+=['--headless']
    command+=['res://tools/tests/V133TextPopup0179Test.tscn','--','out='+str(output),'size='+args.resolution]
    if args.mobile: command+=['--mobile-touch-ui']
    if args.capture: command+=['--capture']
    if args.fullscreen: command+=['--fullscreen']
    return run(label,command)

if __name__=='__main__': raise SystemExit(main())
