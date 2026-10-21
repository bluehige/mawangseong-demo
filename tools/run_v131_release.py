"""Serial offline release checks. Never starts Steam or writes player profiles."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

from run_v130r_b04 import engines

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v131_release'
READY = ROOT.parents[1] / 'release/Steam-1.3.1-Ready'


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding='utf-8')


def environment(name):
    folder = OUT / 'profiles' / ('v130r_release_blockers_v130r_b01_v130r_commands_v131_difficulty_v131_balance_v131_feel_v131_scale_continuity_review_' + name)
    env = os.environ.copy()
    for key, sub in [('APPDATA', 'appdata'), ('LOCALAPPDATA', 'localappdata')]:
        (folder / sub).mkdir(parents=True, exist_ok=True)
        env[key] = str(folder / sub)
    env.update(MAWANG_DISABLE_STEAM='1', PYTHONIOENCODING='utf-8')
    return folder, env


def engine():
    wrapper = Path(shutil.which('godot.cmd'))
    return re.search(r'"([^"\r\n]+\.exe)"', wrapper.read_text())[1].replace('_console.exe', '.exe')


def run(name, args, gui=False, timeout=1200, profile=None, executable=None):
    assert not engines(), 'This workspace already owns a Godot process'
    for folder in ['v131_ui','v131_feel','v131_scale','v130r_release_blockers','v130r_b01',
                   'v130r_commands/v131_release','v131_text/full']:
        (ROOT/'tmp'/folder).mkdir(parents=True, exist_ok=True)
    original_name = name
    attempt = 1
    while (OUT/'logs'/(name+'.out.log')).exists():
        name = original_name + '_retry' + str(attempt)
        attempt += 1
    folder, env = environment(profile or name)
    if '--export-release' in args:
        templates = Path(env['APPDATA']) / 'Godot/export_templates'
        templates.parent.mkdir(parents=True, exist_ok=True)
        if not templates.exists():
            subprocess.run(['cmd', '/c', 'mklink', '/J', str(templates), str(Path(os.environ['APPDATA'])/'Godot/export_templates')], check=True, capture_output=True)
    command = [str(executable or engine())]
    if not executable:
        command += ['--path', str(ROOT)]
    command += ['--windowed', '--resolution', '900x506', '--audio-driver', 'Dummy']
    if not gui:
        command += ['--headless']
    command += args
    logs = OUT / 'logs'
    logs.mkdir(parents=True, exist_ok=True)
    started = time.monotonic()
    with (logs/(name+'.out.log')).open('wb') as stdout, (logs/(name+'.err.log')).open('wb') as stderr:
        proc = subprocess.Popen(command, cwd=Path(executable).parent if executable else ROOT, env=env, stdout=stdout, stderr=stderr, creationflags=subprocess.CREATE_NO_WINDOW)
        write(OUT/'active.json', dict(name=name, pid=proc.pid, profile=str(folder), command=command))
        timed_out = False
        while proc.poll() is None:
            diagnostic = (logs/(name+'.err.log')).read_text(encoding='utf-8', errors='replace')
            if 'SCRIPT ERROR' in diagnostic or time.monotonic()-started > timeout:
                timed_out = time.monotonic()-started > timeout
                proc.kill()
                break
            time.sleep(.3)
        proc.wait()
    text = ''.join((logs/(name+suffix)).read_text(encoding='utf-8', errors='replace') for suffix in ('.out.log', '.err.log'))
    result = dict(name=name, exit=proc.returncode, timeout=timed_out, seconds=round(time.monotonic()-started, 2),
                  errors=len(re.findall(r'(?m)^(?:SCRIPT )?ERROR:', text)), warnings=len(re.findall(r'(?m)^WARNING:', text)),
                  summaries=[line[:200] for line in text.splitlines() if re.search(r'checks|failures|OVERFLOW|PASSED|PASS', line, re.I)][-8:],
                  profile=str(folder), command=command, own_engines_after=engines())
    write(OUT/'runs'/(name+'.json'), result)
    print(json.dumps({k:result[k] for k in ('name','exit','seconds','errors','warnings','summaries')}, ensure_ascii=True), flush=True)
    return not (proc.returncode or timed_out or result['errors'] or engines())


def campaign_scene(level):
    text = (ROOT/'tools/tests/V130RReleaseCampaign.gd').read_text(encoding='utf-8')
    dest = 'res://tmp/v131_release/campaigns/' + level + '/'
    text = text.replace('res://tmp/v130r_release_blockers/', dest)
    text = text.replace('started=Time.get_ticks_msec(); retries=1; fast=true',
                        'started=Time.get_ticks_msec(); retries=1; fast=true; difficulty_id="'+level+'"')
    folder = OUT/'harness'
    folder.mkdir(exist_ok=True)
    (OUT/'campaigns'/level).mkdir(parents=True, exist_ok=True)
    script = folder/('Campaign_'+level+'.gd')
    script.write_text(text, encoding='utf-8')
    wrapper = folder/('Context_'+level+'.gd')
    wrapper.write_text('extends "res://'+script.relative_to(ROOT).as_posix()+'"\nfunc _enter_tree() -> void:\n\tscene_file_path="res://tools/tests/V130RReleaseCampaign.tscn"\n', encoding='utf-8')
    scene = script.with_suffix('.tscn')
    scene.write_text('[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://'+wrapper.relative_to(ROOT).as_posix()+'" id="1"]\n[node name="ReleaseCampaign" type="Node"]\nscript=ExtResource("1")\n', encoding='utf-8')
    return 'res://'+scene.relative_to(ROOT).as_posix()


def suite():
    from run_dialogue_overflow import prepare
    prepare()
    for folder in ['v131_ui','v131_feel','v131_scale','v130r_release_blockers','v130r_b01']:
        (ROOT/'tmp'/folder).mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, '-X', 'utf8', 'tools/audit_portrait_alpha.py'], cwd=ROOT, check=True, capture_output=True)
    # Existing scenes own their fixtures; all user:// writes are redirected above.
    names = ['V130SavePlotTest','V130RReleaseLegacyTest','V130RFixB01Test',
             'V130RCommandsTest','V130RReleaseBlockersTest','V131UIFeedbackTest','V131TutorialFlowTest',
             'V131PortraitAlphaTest','V131DialogueReuseTest','V131DifficultyTest','V131DifficultyAchievements',
             'V131BalanceWaveTest','V131BalanceRecommendationTest','V131UnitScaleTest','V131CombatFeelFinalTest',
             'V131CaptureAspectTest','V131RedrawPilotTest','DialogueFullFlow']
    passed = True
    for scene in names:
        path = ROOT/'tools/tests'/(scene+'.tscn')
        if not path.exists():
            raise FileNotFoundError(path)
        prior = sorted((OUT/'runs').glob(scene+'*.json'))
        if any(not any(json.loads(p.read_text())[k] for k in ('exit','timeout','errors')) for p in prior):
            print(scene+': existing clean result retained', flush=True)
            continue
        extra = ['--','unit=true','label=v131_release'] if scene == 'V130RCommandsTest' else []
        passed = run(scene, ['--scene','res://tools/tests/'+scene+'.tscn']+extra) and passed
    for phase in ['after','behavior']:
        passed = run('dialogue_'+phase, ['--scene','res://tools/tests/DialogueOverflowTest.tscn','--','--dialogue-phase='+phase], timeout=1800) and passed
    return passed


def campaigns():
    passed = True
    for level in ['easy','normal','hard']:
        scene = campaign_scene(level)
        ok = run('campaign_'+level, ['--scene',scene,'--','seed=130401'], timeout=7200, profile='campaign_'+level)
        passed = ok and passed
        if ok:
            passed = run('restart_'+level, ['--scene',scene,'--','seed=130401','resume=true'], profile='campaign_'+level) and passed
    return passed


def static():
    jobs = [
        ['tools/content/validate_v130r_monsters.py','--json'],
        ['tools/content/validate_v130r_story.py','--json'],
        ['-m','unittest','discover','-s','tools/content','-p','test_validate_v130r_story.py'],
        ['tools/release/steam_ready/check_preparation.py'],
        ['-m','unittest','discover','-s','tools/ci','-p','test_validate_steam_release.py'],
    ]
    passed = True
    for i, args in enumerate(jobs):
        result = subprocess.run([sys.executable,'-X','utf8']+args,cwd=ROOT,capture_output=True)
        (OUT/'logs').mkdir(exist_ok=True)
        (OUT/'logs'/('static_'+str(i)+'.log')).write_bytes(result.stdout+result.stderr)
        write(OUT/'runs'/('static_'+str(i)+'.json'),dict(command=args,exit=result.returncode))
        print('static_'+str(i)+': exit '+str(result.returncode),flush=True)
        passed = result.returncode == 0 and passed
    return passed


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('phase',choices=['suite','campaigns','static','layout','export','launch','scene'])
    parser.add_argument('--scene')
    parser.add_argument('--name')
    parser.add_argument('--args', nargs='*', default=[])
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    if args.phase == 'scene':
        assert re.fullmatch(r'[A-Za-z0-9_]+', args.scene or '')
        extra = ['--'] + args.args if args.args else []
        return 0 if run(args.name or args.scene, ['--scene','res://tools/tests/'+args.scene+'.tscn']+extra) else 1
    if args.phase in ['suite','campaigns','static']:
        return 0 if globals()[args.phase]() else 1
    if args.phase == 'layout':
        return 0 if run('layout',['--scene','res://tools/tests/V130RReleaseLayoutTest.tscn'],gui=True) else 1
    if args.phase == 'export':
        assert not READY.exists(), 'Preserve an existing ready folder; inspect before rebuilding'
        (READY/'Content').mkdir(parents=True)
        metadata = {p:p.read_bytes() for folder in ['assets','addons','scripts','scenes','tools']
                    for p in (ROOT/folder).rglob('*') if p.is_file() and p.suffix in ('.import','.uid')}
        try:
            ok = run('steam_export',['--export-release','Windows Steam',str(READY/'Content/MawangCastle.exe')],timeout=1800)
        finally:
            restored, generated = [], []
            for p, data in metadata.items():
                if p.read_bytes() != data:
                    p.write_bytes(data)
                    restored.append(p.relative_to(ROOT).as_posix())
            for folder in ['assets','addons','scripts','scenes','tools']:
                for p in (ROOT/folder).rglob('*'):
                    if p.is_file() and p.suffix in ('.import','.uid') and p not in metadata:
                        assert p.resolve().is_relative_to((ROOT/folder).resolve())
                        generated.append(p.relative_to(ROOT).as_posix())
                        p.unlink()
            write(OUT/'export-metadata-preservation.json',dict(existing=len(metadata),restored=restored,generated_removed=generated))
        return 0 if ok else 1
    return 0 if run('content_exe', ['--rendering-method','gl_compatibility'],gui=True,timeout=3600,executable=READY/'Content/MawangCastle.exe',profile='computer_use') else 1


if __name__ == '__main__':
    raise SystemExit(main())
