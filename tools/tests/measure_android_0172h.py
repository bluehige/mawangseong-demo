"""S23-only local host; sandbox probes, guarded input, replacement installs only."""
from pathlib import Path
from io import BytesIO
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import time
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / 'tmp/android_0172h'
ADB = Path(os.environ['LOCALAPPDATA']) / 'Android/Sdk/platform-tools/adb.exe'
PACKAGE = 'com.dklee.mawangcastle'
FILES = 'files/0172b_sandbox/0172h/'


def adb(*args, check=True, timeout=30):
    result = subprocess.run([str(ADB), '-P', '5039', '-s', 'R3CW10TRNGK', *map(str,args)], capture_output=True, timeout=timeout, creationflags=subprocess.CREATE_NO_WINDOW)
    if check and result.returncode:
        raise RuntimeError('ADB failed: '+str(args[:3])+': '+result.stderr.decode('utf-8',errors='replace')[-240:])
    return result


def text(*args, **kw):
    return adb(*args, **kw).stdout.decode('utf-8',errors='replace').strip()


def save(path, value):
    path.write_text(json.dumps(value,ensure_ascii=False,indent=2),encoding='utf-8')


def foreground():
    raw = text('shell','dumpsys','window')
    lines = [line for line in raw.splitlines() if 'mCurrentFocus=' in line or 'mFocusedApp=' in line]
    return bool(lines) and all(PACKAGE in line for line in lines)


def guard():
    if not foreground():
        raise RuntimeError('Foreground changed; app capture/input stopped')


def app_json(name):
    raw = adb('exec-out','run-as',PACKAGE,'cat',FILES+name,check=False)
    try:
        return json.loads(raw.stdout)
    except (ValueError, UnicodeError):
        return None


def install(apk):
    result = adb('install','-r',apk,check=False,timeout=300)
    output = (result.stdout+result.stderr).decode('utf-8',errors='replace')
    if result.returncode or 'Success' not in output:
        raise RuntimeError('Replacement install failed; existing data retained: '+output[-300:])


def protected_files():
    # Only application-owned game data. Do not read any other package or media.
    names = text('shell','run-as',PACKAGE,'find','files','-maxdepth','2','-type','f').splitlines()
    hashes = {}
    for name in names:
        if '/0172b_sandbox/' in name:
            continue
        base = Path(name).name
        if base.startswith('campaign_save_') or base in ['settings.cfg','start_map_layout.json'] or 'achievement' in base.lower():
            hashes[name] = hashlib.sha256(adb('exec-out','run-as',PACKAGE,'cat',name).stdout).hexdigest()
    return hashes


def environment(folder, label):
    thermal = text('shell','dumpsys','thermalservice')
    (folder/(label+'_thermal.txt')).write_text(thermal,encoding='utf-8')
    battery = text('shell','dumpsys','battery')
    memory = text('shell','dumpsys','meminfo',PACKAGE)
    (folder/(label+'_meminfo.txt')).write_text(memory,encoding='utf-8')
    return dict(thermal_status=re.findall(r'Thermal Status:\s*(\d+)',thermal), battery=dict(re.findall(r'^\s*(temperature|level|USB powered):\s*(.+)$',battery,re.M)), memory={k: int(m.group(1)) if (m:=re.search(pattern,memory)) else None for k,pattern in [('pss_kb',r'TOTAL PSS:\s*(\d+)'),('rss_kb',r'TOTAL RSS:\s*(\d+)')]})


def capture(folder, name):
    guard()
    pixels = adb('exec-out','screencap','-p').stdout
    guard()
    image = Image.open(BytesIO(pixels))
    image.thumbnail((960,960),Image.Resampling.LANCZOS)
    image.save(folder/(name+'.png'))


def native_input(folder, command):
    guard()
    # Logical coordinates are transformed by the actual landscape viewport.
    size = re.findall(r'(\d+)x(\d+)', text('shell','wm','size'))[-1]
    width,height = sorted(map(int,size),reverse=True)
    scale = min(width/1920,height/1080)
    x,y = command['point']
    x = round((width-1920*scale)/2+x*scale)
    y = round((height-1080*scale)/2+y*scale)
    kind = command['kind']
    if kind=='tap':
        adb('shell','input','tap',x,y)
    else:
        adb('shell','input','swipe',x,y,x+(180 if kind=='drag' else 0),y,650)
    time.sleep(.35)
    guard()
    save(folder/(command['id']+'_input.json'),command)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('kind',choices=['baseline','probe'])
    options = parser.parse_args()
    folder = WORK/options.kind
    folder.mkdir(exist_ok=True)
    result = dict(kind=options.kind, phases=[], failures=[])
    touched = False
    recorder = None
    try:
        wait = json.loads((WORK/'phone_wait.json').read_text(encoding='utf-8'))
        if not wait['wait_complete']:
            raise RuntimeError('Required phone wait still pending')
        if text('get-state')!='device' or text('shell','getprop','ro.product.model')!='SM-S918N':
            raise RuntimeError('Expected S23 Ultra unavailable')
        if not foreground() and not wait['elapsed']>=1800:
            raise RuntimeError('Phone in use before wait deadline')
        result['protected_before'] = protected_files()
        save(WORK/'protected_before.json',result['protected_before'])
        install(WORK/('mawangcastle-1.3.1-0172h-'+options.kind+'.apk'))
        touched = True
        # Exact sandbox result files only. Never remove campaign/settings/achievements.
        stale = ['phase.json','result.json','input.json','cycles.json','samples.json','flicker.json','dialogue_checks.json','coverage.json','longest.json']
        stale += ['continue_'+s for s in ['title','record','record_end','dialogue_ko','dialogue_en','dialogue_zh_CN','dialogue_long','tap_reveal','tap_next','tap_hold','tap_drag','tap_auto','tap_log','tap_menu','tap_choice','tap_nextbutton','tap_skip','thermal_start','thermal_end']]
        adb('shell','run-as',PACKAGE,'rm','-f',*[FILES+s for s in stale])
        act = text('shell','cmd','package','resolve-activity','--brief',PACKAGE).splitlines()[-1]
        if not act.startswith(PACKAGE+'/'):
            raise RuntimeError('Unexpected activity')
        adb('shell','am','start','-W','-n',act)
        deadline = time.monotonic()+2400
        start = time.monotonic()
        seen = set()
        heartbeat = 0
        while time.monotonic()<deadline:
            phase = app_json('phase.json') or {}
            name = phase.get('id')
            if name and name not in seen:
                guard(); seen.add(name)
                failed_checks=[r for r in (app_json('dialogue_checks.json') or []) if not r['ok']]
                if failed_checks:
                    raise RuntimeError('Direct check failed: '+failed_checks[0]['id'])
                observation = dict(id=name,seconds=round(time.monotonic()-start,2))
                if name in ['title','thermal_start','thermal_end','record_end']:
                    observation.update(environment(folder,name))
                if name.startswith('dialogue_'):
                    capture(folder,name)
                if name.startswith('tap_'):
                    command = app_json('input.json')
                    if not command or command['id']!=name:
                        raise RuntimeError('Missing input request '+name)
                    native_input(folder,command)
                if name=='record':
                    remote = '/data/local/tmp/mawangcastle-0172h-'+options.kind+'.mp4'
                    command = [str(ADB),'-P','5039','-s','R3CW10TRNGK','shell','screenrecord','--size','960x448','--bit-rate','2000000','--time-limit','20',remote]
                    recorder = subprocess.Popen(command,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,creationflags=subprocess.CREATE_NO_WINDOW)
                    time.sleep(.5)
                if name=='record_end' and recorder:
                    recorder.wait(timeout=30); recorder=None; guard()
                    adb('pull',remote,folder/'combat-20s.mp4',timeout=60)
                    adb('shell','rm','-f',remote)
                result['phases'].append(observation)
                adb('shell','run-as',PACKAGE,'touch',FILES+'continue_'+name)
                save(folder/'measurement.json',result)
                print(json.dumps(observation),flush=True)
            report = app_json('result.json')
            if report:
                result['report'] = report
                result['failures'].extend(report['failures'])
                for file in ['samples.json','cycles.json','flicker.json','dialogue_checks.json','coverage.json','longest.json']:
                    save(folder/file,app_json(file))
                if options.kind=='probe':
                    for sample_id,minimum in [('thermal_10min',600),('day27_after_10min',30)]:
                        sample=next((s for s in report['samples'] if s['id']==sample_id),{})
                        if sample.get('seconds',0)<minimum or sample.get('fps',0)<50:
                            result['failures'].append(sample_id+' below 50 FPS or required duration')
                    for counter in ['hidden','alpha_zero','missing_frames','uv_mismatch','white_flash']:
                        if report['flicker'][counter]: result['failures'].append('Flicker counter: '+counter)
                    clean=[r for r in (app_json('cycles.json') or []) if r['id'].startswith('thermal_10min_clean_')]
                    if len(clean)<30:
                        result['failures'].append('Insufficient cleanup observations')
                    elif any(r['effects'] or r['simulation_roots'] or r['tweens'] for r in clean):
                        result['failures'].append('Battle-owned resources survived cleanup')
                    if clean and len({r['classes'].get('CanvasLayer',0) for r in clean})!=1:
                        result['failures'].append('Cutin canvas count grew across battles')
                break
            if time.monotonic()-heartbeat>=30:
                heartbeat=time.monotonic(); guard()
                print(json.dumps(dict(phase=name,elapsed=round(time.monotonic()-start))),flush=True)
            if recorder:
                guard()
            time.sleep(.6)
        else:
            raise RuntimeError('Device probe timeout')
    except Exception as error:
        result['failures'].append(str(error))
    finally:
        if recorder and recorder.poll() is None:
            recorder.wait(timeout=30)
        if touched:
            adb('shell','am','force-stop',PACKAGE,check=False)
            normal = WORK/'mawangcastle-1.3.1-0172h-debug.apk'
            if not normal.exists():
                normal=ROOT/'tmp/android_0172/mawangcastle-1.3.1-0172-after_debug.apk'
            try:
                install(normal)
                result['restored_apk']=normal.name
                result['protected_after']=protected_files()
                if result['protected_after']!=result['protected_before']:
                    result['failures'].append('Protected application files changed')
                result['app_stopped']=not text('shell','pidof',PACKAGE,check=False)
            except Exception as error:
                result['failures'].append('Restore: '+str(error))
        save(folder/'measurement.json',result)
    print(json.dumps(dict(kind=options.kind,failures=result['failures'],restored=result.get('restored_apk'),app_stopped=result.get('app_stopped'))),flush=True)
    return int(bool(result['failures']))


if __name__=='__main__':
    sys.exit(main())
