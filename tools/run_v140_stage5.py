"""0190b: serial probes and one fixed nine-campaign matrix, isolated headless."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
import psutil

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / os.environ.get('MAWANG_QA_OUTPUT', 'tmp/v140_stage5')

def engines():
    return [p.info for p in psutil.process_iter(['pid','name','cmdline'])
            if 'godot' in (p.info['name'] or '').lower()]

def owned():
    return [p for p in engines() if str(ROOT).lower() in ' '.join(p['cmdline'] or []).lower()]

def run(scene, label, args, wait_minutes=60):
    assert wait_minutes > 0, 'Capacity wait must be positive'
    folder = OUT / label
    folder.mkdir(parents=True, exist_ok=True)
    assert not (folder/'run.json').exists(), 'Preserve prior evidence; use a new label'
    assert not owned(), 'Only one owned Godot process is allowed'
    exe = re.search(r'"([^"\r\n]+\.exe)"', Path(shutil.which('godot.cmd')).read_text()).group(1).replace('_console.exe','.exe')
    env = os.environ.copy()
    profile = folder/'v130r_b04_profile'
    env.update(APPDATA=str(profile/'appdata'), LOCALAPPDATA=str(profile/'localappdata'),
               MAWANG_DISABLE_STEAM='1', MAWANG_BALANCE_CURRENT='1',
               MAWANG_QA_OUTPUT=str(OUT.relative_to(ROOT)).replace('\\','/'))
    for key in ['APPDATA','LOCALAPPDATA']: Path(env[key]).mkdir(parents=True,exist_ok=True)
    command=[exe,'--path',str(ROOT),'--headless','--audio-driver','Dummy','--rendering-method','gl_compatibility',
             '--scene','res://tools/tests/'+scene+'.tscn','--','label='+label,*args]
    paths=subprocess.check_output(['git','ls-files','-z','scripts','data','scenes','project.godot'],cwd=ROOT).decode().split('\0')
    paths += ['tools/tests/V130RB04Campaign.gd','tools/tests/V140Baseline.gd','tools/tests/V140Stage5Campaign.gd',
              'tools/tests/V130RB04FastController.gd','tools/tests/V130RB04FastUnit.gd',
              'tools/tests/V140Stage5Probe.gd','tools/tests/V140Stage45BBattleProbe.gd',
              'tools/tests/V140Stage4BattleProbe.gd','tools/tests/V140Stage1BattleProbe.gd']
    paths += [arg.split('=',1)[1].replace('res://','') for arg in args
              if arg.startswith(('config=res://','reference=res://'))]
    inputs={p:hashlib.sha256((ROOT/p).read_bytes()).hexdigest() for p in paths if p}
    (folder/'difficulty.json').write_bytes((ROOT/'data/difficulty.json').read_bytes())
    waited=time.monotonic()
    while len(engines())>=3:
        if time.monotonic()-waited>=wait_minutes*60: raise TimeoutError(f'Godot capacity wait exceeded {wait_minutes} minutes')
        print('Waiting 60 seconds: PC Godot capacity full',flush=True); time.sleep(60)
    started=time.monotonic(); peak=0; capacity_overflow=False
    with (folder/'stdout.log').open('w',encoding='utf-8') as stdout, (folder/'stderr.log').open('w',encoding='utf-8') as stderr:
        proc=subprocess.Popen(command,cwd=ROOT,env=env,stdout=stdout,stderr=stderr,creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            while proc.poll() is None:
                total=len(engines()); peak=max(peak,total)
                if total>3:
                    capacity_overflow=True
                    proc.kill()  # Only this invocation's Godot; external projects are untouched.
                    break
                if 'SCRIPT ERROR' in (folder/'stderr.log').read_text(encoding='utf-8') or time.monotonic()-started>7200:
                    proc.kill(); break
                time.sleep(.3)
            proc.wait(timeout=10)
        finally:
            if proc.poll() is None: proc.kill(); proc.wait()
    unchanged=all(hashlib.sha256((ROOT/p).read_bytes()).hexdigest()==h for p,h in inputs.items())
    result=dict(scene=scene,label=label,args=args,exit_code=proc.returncode,seconds=round(time.monotonic()-started,2),
                peak_godot=peak,capacity_overflow=capacity_overflow,owned_after=len(owned()),inputs=inputs,inputs_unchanged=unchanged,
                stderr=(folder/'stderr.log').read_text(encoding='utf-8'))
    (folder/'run.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
    print(json.dumps({k:v for k,v in result.items() if k!='inputs'}),flush=True)
    return int(result['exit_code']!=0 or capacity_overflow or result['owned_after'] or not unchanged or bool(result['stderr'].strip()))

def suite(label, wait_minutes=60):
    destination=OUT/label
    destination.mkdir(parents=True,exist_ok=True)
    manifest=destination/'suite.json'
    assert not manifest.exists(), 'Do not repeat or overwrite a final suite'
    (destination/'difficulty.json').write_bytes((ROOT/'data/difficulty.json').read_bytes())
    (destination/'policy.json').write_text(json.dumps(dict(seeds=[130401,130402,130403],
        traits='sorted species, ascending milestones, first free choice',
        placement='unchanged recommendation',build='unchanged authored-site bot',
        care=0,training=0,extra_promotions=0,retries=dict(easy=1,normal=1,hard=3),
        baseline_comparison='censor at first day failing both initial and first retry'),indent=2),encoding='utf-8')
    results=[]
    for seed in [130401,130402,130403]:
        for level in ['easy','normal','hard']:
            name=f'{label}/{level}_{seed}'
            code=run('V140Stage5Campaign',name,[f'seeds={seed}',f'difficulty={level}','last_day=30','retries='+('3' if level=='hard' else '1')],wait_minutes=wait_minutes)
            results.append(dict(label=name,difficulty=level,seed=seed,runner_status=code))
            manifest.write_text(json.dumps(results,indent=2),encoding='utf-8')
            if code: return code
    return 0

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('mode',choices=['probe','campaign','suite'])
    parser.add_argument('--label',required=True)
    parser.add_argument('--wait-minutes',type=int,default=60)
    parser.add_argument('args',nargs='*')
    options,extra=parser.parse_known_args()
    raise SystemExit(suite(options.label,options.wait_minutes) if options.mode=='suite' else
                     run('V140Stage5Probe' if options.mode=='probe' else 'V140Stage5Campaign',options.label,options.args+extra,wait_minutes=options.wait_minutes))
