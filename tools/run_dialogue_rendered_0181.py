"""Serial render audit in isolated desktop profiles and a dedicated Android AVD."""
import argparse
from io import BytesIO
import json
import os
from pathlib import Path
import shutil
import subprocess
import time
from PIL import Image
import run_text_popup_0179 as runner
from run_dialogue_overflow import prepare

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT / 'tmp/v133_0181'
SDK = Path(os.environ['LOCALAPPDATA']) / 'Android/Sdk'
ADB = SDK / 'platform-tools/adb.exe'
PORT, SERIAL, PACKAGE = '5055', 'emulator-5594', 'com.dklee.mawangcastle.qa0181'

def adb(*args, timeout=30):
    assert SERIAL == 'emulator-5594' and PORT == '5055'
    return subprocess.run([str(ADB), '-P', PORT, '-s', SERIAL, *map(str,args)], capture_output=True, timeout=timeout, creationflags=subprocess.CREATE_NO_WINDOW)

def stage(args):
    prepare()
    target=WORK/'android_stage'; old=ROOT/'tmp/0180/android_qa'
    target.mkdir(parents=True,exist_ok=True)
    for folder in ('assets','.godot'):
        if not (target/folder).exists(): shutil.copytree(old/folder,target/folder)
    for folder in ('scripts','scenes','data'):
        shutil.copytree(ROOT/folder,target/folder,dirs_exist_ok=True)
    qa=target/'scripts/qa'; qa.mkdir(exist_ok=True)
    for suffix in ('.gd','.tscn'):
        source=ROOT/('tools/tests/V133DialogueRendered0181'+suffix)
        (qa/source.name).write_text(source.read_text(encoding='utf-8').replace('res://tools/tests/','res://scripts/qa/'),encoding='utf-8')
    shutil.copy2(ROOT/'tmp/dialogue_overflow/corpus.json',qa/'corpus.json')
    import re
    source=(old/'project.godot').read_text(encoding='utf-8')
    source=re.sub(r'run/main_scene="[^"]+"','run/main_scene="res://scripts/qa/V133DialogueRendered0181.tscn"',source)
    source=re.sub(r'config/custom_user_dir_name="[^"]+"','config/custom_user_dir_name="Mawang0181QA"',source)
    source=source.replace('[debug]','[debug]\n0181_phase="'+args.phase+'"')
    (target/'project.godot').write_text(source,encoding='utf-8')
    (target/'export_presets.cfg').write_text((old/'export_presets.cfg').read_text(encoding='utf-8').replace('com.dklee.mawangcastle.qa0180',PACKAGE),encoding='utf-8')
    print('0181 Android isolated source staged:',args.phase,flush=True)

def build(args):
    runner.OUT=WORK; os.environ['ANDROID_ADB_SERVER_PORT']=PORT
    target=WORK/'android_stage'
    if runner.run('import-'+args.phase,['--headless','--editor','--import'],target,timeout=600,editor_settings=True): return 1
    return runner.run('export-'+args.phase,['--headless','--export-debug','Android',str(WORK/('qa0181-'+args.phase+'.apk'))],target,timeout=600,editor_settings=True)

def start(args):
    name='Mawang0181'; home=WORK/'avd'; avd=home/(name+'.avd'); avd.mkdir(parents=True,exist_ok=True)
    old=ROOT/'tmp/v133_0179/avd/Mawang0179.avd/config.ini'
    config=dict(line.split('=',1) for line in old.read_text().splitlines() if '=' in line)
    config.update({'avd.id':name,'avd.name':name,'hw.lcd.width':'1080','hw.lcd.height':'2316','hw.lcd.density':'450','hw.initialOrientation':'landscape','showDeviceFrame':'no','image.sysdir.1':str(SDK/'system-images/android-36/google_apis/x86_64')})
    (avd/'config.ini').write_text('\n'.join(k+'='+v for k,v in config.items())+'\n',encoding='utf-8')
    (home/(name+'.ini')).write_text('avd.ini.encoding=UTF-8\npath='+str(avd)+'\ntarget=android-36\n',encoding='utf-8')
    env=os.environ.copy(); env['ANDROID_AVD_HOME']=str(home); env['ANDROID_ADB_SERVER_PORT']=PORT
    subprocess.run([str(ADB),'-P',PORT,'start-server'],env=env,capture_output=True,check=True,creationflags=subprocess.CREATE_NO_WINDOW)
    command=[str(SDK/'emulator/emulator.exe'),'-avd',name,'-ports','5594,5595','-no-window','-no-snapshot','-no-audio','-gpu','host','-feature','-Vulkan','-no-boot-anim','-memory','4096','-cores','4']
    with (WORK/'emulator.log').open('w') as stream:
        process=subprocess.Popen(command,env=env,stdout=stream,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NO_WINDOW)
    (WORK/'emulator_owned.json').write_text(json.dumps({'pid':process.pid,'command':command}))
    print('0181 dedicated AVD started:',process.pid,flush=True)
    # Keep the owner alive until stop, so the command host retains its children.
    try:
        process.wait()
    finally:
        if process.poll() is None: process.terminate(); process.wait()

def check(args):
    for i in range(120):
        if adb('shell','getprop','sys.boot_completed',timeout=8).stdout.strip()==b'1': break
        time.sleep(1)
    else: raise RuntimeError('AVD boot timeout')
    adb('shell','am','force-stop',PACKAGE)
    width,height=map(int,args.resolution.split('x'))
    adb('shell','wm','size',str(height)+'x'+str(width))
    adb('shell','wm','density',args.density)
    adb('shell','settings','put','system','accelerometer_rotation','0')
    adb('shell','settings','put','system','user_rotation','1')
    adb('shell','settings','put','secure','immersive_mode_confirmations','confirmed')
    path=Path(os.environ['LOCALAPPDATA'])/'Codex/Mawang0181/qa.apk';path.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy2(WORK/('qa0181-'+args.phase+'.apk'),path)
    result=adb('install','-r',path,timeout=180)
    if result.returncode: raise RuntimeError(result.stdout+result.stderr)
    # This package is solely ours. User packages and physical devices are never addressed.
    adb('shell','run-as',PACKAGE,'rm','-rf','files/0181')
    adb('shell','run-as',PACKAGE,'mv','files/shader_cache','files/shader_cache_previous_'+str(int(time.time())))
    activity=adb('shell','cmd','package','resolve-activity','--brief',PACKAGE).stdout.decode().strip().splitlines()[-1]
    adb('logcat','-c'); adb('shell','am','start','-n',activity)
    label=args.phase+'-android-'+args.resolution+'-'+args.density; dest=WORK/label; dest.mkdir(exist_ok=True)
    start_time=time.monotonic(); captured=False
    while time.monotonic()-start_time<900:
        ready=adb('exec-out','run-as',PACKAGE,'cat','files/0181/capture_ready.json').stdout
        if not captured and ready.strip().startswith(b'{'):
            ident=json.loads(ready)['id']
            raw=adb('exec-out','screencap','-p').stdout
            picture=Image.open(BytesIO(raw)); physical=picture.size
            picture.thumbnail((960,960),Image.Resampling.LANCZOS); picture.save(dest/(ident+'.png'))
            (dest/'capture.json').write_text(json.dumps({'physical':physical,'saved':picture.size,'density':args.density}))
            adb('shell','run-as',PACKAGE,'touch','files/0181/capture_done_'+ident); captured=True
        value=adb('exec-out','run-as',PACKAGE,'cat','files/0181/result.json').stdout
        try: result=json.loads(value); break
        except ValueError: time.sleep(1)
    else: raise RuntimeError('0181 Android result timeout')
    (dest/'result.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
    logs=adb('logcat','-d','-s','godot').stdout
    (dest/'runtime.log').write_bytes(logs)
    errors=[line for line in logs.decode(errors='replace').splitlines() if 'SCRIPT ERROR:' in line or 'ERROR:' in line]
    print(json.dumps({'label':label,'checks':result['checks'],'failures':len(result['failures']),'errors':errors[:3],'window':result['window'],'dpi':result['dpi'],'captured':captured}),flush=True)
    return int(bool(result['failures'] or errors or not captured))

def stop(args):
    adb('shell','am','force-stop',PACKAGE)
    print(adb('emu','kill',timeout=15).stdout.decode(errors='replace').strip())
    subprocess.run([str(ADB),'-P',PORT,'kill-server'],capture_output=True,timeout=15,creationflags=subprocess.CREATE_NO_WINDOW)

def pc(args):
    prepare(); runner.OUT=WORK
    label=args.phase+'-pc-'+args.resolution+('-natural' if args.natural else '')+('-capture' if args.capture_only else '')
    command=['--audio-driver','Dummy','--rendering-method','gl_compatibility','res://tools/tests/V133DialogueRendered0181.tscn','--','phase='+args.phase,'size='+args.resolution,'out='+str(WORK/label)]
    if args.capture_only: command+=['capture-only']
    if args.natural: command+=['natural']
    return runner.run(label,command,timeout=900)

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('action',choices=['pc','stage','build','start','check','stop'])
    parser.add_argument('--phase',default='after',choices=['before','after'])
    parser.add_argument('--resolution',default='2316x1080')
    parser.add_argument('--density',default='450')
    parser.add_argument('--capture-only',action='store_true')
    parser.add_argument('--natural',action='store_true')
    args=parser.parse_args()
    raise SystemExit(globals()[args.action](args) or 0)
