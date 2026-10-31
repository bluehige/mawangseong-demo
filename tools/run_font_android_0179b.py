"""Dedicated 19.5:9 Android emulator only. Never addresses a physical device."""
import argparse
from io import BytesIO
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time
import run_text_popup_0179 as runner
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT / 'tmp/v133_0179b'
SDK = Path(os.environ['LOCALAPPDATA']) / 'Android/Sdk'
ADB = SDK / 'platform-tools/adb.exe'
PORT, SERIAL, PACKAGE = '5051', 'emulator-5586', 'com.dklee.mawangcastle.fontqa'

def adb(*args, timeout=30):
    assert SERIAL == 'emulator-5586' and PORT == '5051'
    return subprocess.run([str(ADB), '-P', PORT, '-s', SERIAL, *map(str,args)], capture_output=True, timeout=timeout, creationflags=subprocess.CREATE_NO_WINDOW)

def stage():
    old = ROOT / 'tmp/v133_0179/android_stage'
    target = WORK / 'android_stage'
    target.mkdir(parents=True, exist_ok=True)
    for folder in ('assets','.godot'):
        if not (target/folder).exists(): shutil.copytree(old/folder,target/folder)
    for folder in ('scripts','scenes','data'):
        shutil.copytree(ROOT/folder,target/folder,dirs_exist_ok=True)
    for path in (target/'scripts').rglob('*.gd'):
        source = path.read_text(encoding='utf-8-sig')
        if 'user://' in source: path.write_text(source.replace('user://','user://0179b_sandbox/'),encoding='utf-8')
    qa = target/'scripts/qa'; qa.mkdir(exist_ok=True)
    shutil.copy2(ROOT/'tools/tests/V133Font0179bTest.gd',qa/'V133Font0179bTest.gd')
    scene = target/'scenes/qa/V133Font0179bTest.tscn'; scene.parent.mkdir(exist_ok=True)
    scene.write_text((ROOT/'tools/tests/V133Font0179bTest.tscn').read_text().replace('res://tools/tests/','res://scripts/qa/'),encoding='utf-8')
    source = (ROOT/'project.godot').read_text(encoding='utf-8-sig')
    source = re.sub(r'run/main_scene="[^"]+"','run/main_scene="res://scenes/qa/V133Font0179bTest.tscn"',source)
    source = re.sub(r'config/custom_user_dir_name="[^"]+"','config/custom_user_dir_name="Mawang0179bQA"',source)
    source = source.replace('enabled=PackedStringArray("res://addons/steam_release_export_filter/plugin.cfg")','enabled=PackedStringArray()')
    source = source.replace('[rendering]','[rendering]\ntextures/vram_compression/import_etc2_astc=true')
    (target/'project.godot').write_text(source,encoding='utf-8')
    preset = (old/'export_presets.cfg').read_text(encoding='utf-8-sig')
    preset = re.sub(r'package/unique_name="[^"]+"','package/unique_name="'+PACKAGE+'"',preset)
    (target/'export_presets.cfg').write_text(preset,encoding='utf-8')
    print('0179b isolated Android source staged',flush=True)

def build():
    runner.OUT = WORK
    os.environ['ANDROID_ADB_SERVER_PORT']=PORT
    return runner.run('android_export',['--headless','--export-debug','Android',str(WORK/'qa0179b.apk')],WORK/'android_stage',timeout=600,editor_settings=True)

def start():
    name = 'MawangFont0179b'; home = WORK/'avd'; avd = home/(name+'.avd'); avd.mkdir(parents=True,exist_ok=True)
    old = ROOT/'tmp/v133_0179/avd/Mawang0179.avd/config.ini'
    config = dict(line.split('=',1) for line in old.read_text().splitlines() if '=' in line)
    config.update({'avd.id':name,'avd.name':name,'hw.lcd.width':'1080','hw.lcd.height':'2340','hw.initialOrientation':'landscape','showDeviceFrame':'no','image.sysdir.1':str(SDK/'system-images/android-36/google_apis/x86_64')})
    (avd/'config.ini').write_text('\n'.join(k+'='+v for k,v in config.items())+'\n',encoding='utf-8')
    (home/(name+'.ini')).write_text('avd.ini.encoding=UTF-8\npath='+str(avd)+'\ntarget=android-36\n',encoding='utf-8')
    env=os.environ.copy(); env['ANDROID_AVD_HOME']=str(home); env['ANDROID_ADB_SERVER_PORT']=PORT
    subprocess.run([str(ADB),'-P',PORT,'start-server'],env=env,capture_output=True,check=True,creationflags=subprocess.CREATE_NO_WINDOW)
    command=[str(SDK/'emulator/emulator.exe'),'-avd',name,'-ports','5586,5587','-no-window','-no-snapshot','-no-audio','-gpu','host','-no-boot-anim','-memory','4096','-cores','4']
    with (WORK/'emulator.log').open('w') as stream:
        process=subprocess.Popen(command,env=env,stdout=stream,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NO_WINDOW)
    (WORK/'emulator_owned.json').write_text(json.dumps({'pid':process.pid,'command':command}))
    print('Dedicated 0179b AVD PID',process.pid,flush=True)

def check():
    for i in range(100):
        if adb('shell','getprop','sys.boot_completed',timeout=8).stdout.strip()==b'1': break
        time.sleep(1)
    else: raise RuntimeError('AVD boot timeout')
    path=Path(os.environ['LOCALAPPDATA'])/'Codex/Mawang0179b/qa.apk'; path.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy2(WORK/'qa0179b.apk',path)
    result=adb('install','-r',path,timeout=180)
    if result.returncode: raise RuntimeError(result.stdout+result.stderr)
    adb('shell','run-as',PACKAGE,'mkdir','-p','files/0179b_sandbox')
    adb('shell','run-as',PACKAGE,'rm','-f','files/0179b/result.json','files/0179b/capture_ready.json','files/0179b/capture_done')
    activity=adb('shell','cmd','package','resolve-activity','--brief',PACKAGE).stdout.decode().strip().splitlines()[-1]
    adb('shell','settings','put','secure','immersive_mode_confirmations','confirmed')
    adb('logcat','-c')
    adb('shell','am','start','-n',activity)
    print('0179b Android runtime started',flush=True)
    start=time.monotonic()
    captured=False
    while time.monotonic()-start<500:
        if not captured:
            ready=adb('exec-out','run-as',PACKAGE,'cat','files/0179b/capture_ready.json').stdout
            if ready.strip().startswith(b'{'):
                windows=adb('shell','dumpsys','window','windows').stdout.decode('utf-8',errors='replace')
                focus=re.search(r'mCurrentFocus=.*',windows)
                if focus is not None and PACKAGE not in focus[0]: raise RuntimeError('Native screenshot blocked: '+focus[0])
                picture=Image.open(BytesIO(adb('exec-out','screencap','-p').stdout))
                physical=picture.size
                picture.thumbnail((960,960),Image.Resampling.LANCZOS)
                picture.save(WORK/'android_largest.png')
                (WORK/'android_capture.json').write_text(json.dumps({'physical':physical,'saved':picture.size}))
                adb('shell','run-as',PACKAGE,'touch','files/0179b/capture_done')
                captured=True
        value=adb('exec-out','run-as',PACKAGE,'cat','files/0179b/result.json').stdout
        try: result=json.loads(value); break
        except ValueError: time.sleep(1)
    else: raise RuntimeError('Android result timeout')
    (WORK/'android_result.json').write_text(json.dumps(result,ensure_ascii=False),encoding='utf-8')
    logs=adb('logcat','-d','-s','godot').stdout
    (WORK/'android_runtime.log').write_bytes(logs)
    errors=[line for line in logs.decode('utf-8',errors='replace').splitlines() if 'SCRIPT ERROR:' in line or 'ERROR:' in line]
    cases=set((row['locale'],row['scale']) for row in result['rows'])
    summary={'runtime_errors':errors[:8],'conditions':len(cases),'resolution':result['resolution'],'native_capture':captured}
    (WORK/'android_summary.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps({k:v for k,v in result.items() if k not in ['rows','failures']}),'failures',len(result['failures']),flush=True)
    time.sleep(3)
    return int(bool(result['failures'] or errors or len(cases)!=9 or result['os']!='Android' or result['resolution']!='(2340, 1080)' or not captured))

def stop():
    print(adb('emu','kill',timeout=15).stdout.decode(errors='replace').strip())
    subprocess.run([str(ADB),'-P',PORT,'kill-server'],capture_output=True,timeout=15,creationflags=subprocess.CREATE_NO_WINDOW)

if __name__=='__main__':
    parser=argparse.ArgumentParser(); parser.add_argument('phase',choices=['stage','build','start','check','stop'])
    raise SystemExit(globals()[parser.parse_args().phase]() or 0)
