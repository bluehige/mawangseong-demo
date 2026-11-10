"""Local, serial combat-feel evidence. All engine profiles live under tmp/v131_feel."""
from pathlib import Path
import argparse
import json
import os
import re
import shutil
import subprocess
import time

import psutil

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v131_feel'
BASE = 'f048a2b2c870b30c878d56ffab7061e1bb0cd9e5'


def engine():
    wrapper = Path(shutil.which('godot-gui.cmd'))
    return re.search(r'"([^"]+\.exe)"', wrapper.read_text()).group(1)


def idle():
    live = [p.info['name'] for p in psutil.process_iter(['name'])
            if (p.info['name'] or '').lower().startswith(('godot', 'mawangfeel'))]
    if live:
        raise RuntimeError('Another engine/game is running: ' + ', '.join(live))


def environment(label):
    env = os.environ.copy()
    for key in ('APPDATA', 'LOCALAPPDATA'):
        env[key] = str(OUT / 'profiles' / label / key)
        Path(env[key]).mkdir(parents=True, exist_ok=True)
    env['MAWANG_DISABLE_STEAM'] = '1'
    return env


def run(command, label, cwd=ROOT, timeout=1200):
    idle()
    OUT.mkdir(parents=True, exist_ok=True)
    env = environment(label)
    templates = Path(env['APPDATA']) / 'Godot/export_templates/4.6.3.stable'
    templates.mkdir(parents=True, exist_ok=True)
    source = Path(os.environ['APPDATA']) / 'Godot/export_templates/4.6.3.stable'
    target = templates / 'windows_release_x86_64.exe'
    if not target.exists():
        shutil.copy2(source / target.name, target)
    started = time.monotonic()
    log = OUT / (label + '.log')
    with log.open('w', encoding='utf-8') as stream:
        proc = subprocess.Popen(command, cwd=cwd, env=env, stdout=stream, stderr=subprocess.STDOUT)
        (OUT / 'active.json').write_text(json.dumps(dict(pid=proc.pid, label=label)), encoding='utf-8')
        print('OWNED_PID', proc.pid, flush=True)
        try:
            while proc.poll() is None:
                if 'SCRIPT ERROR:' in log.read_text(encoding='utf-8', errors='replace'):
                    proc.terminate()
                    break
                if time.monotonic() - started > timeout:
                    raise TimeoutError(label)
                time.sleep(.2)
        finally:
            if proc.poll() is None:
                proc.terminate()
            proc.wait()
    lines = log.read_text(encoding='utf-8', errors='replace').splitlines()
    errors = [x for x in lines if any(t in x for t in ('SCRIPT ERROR', 'Parse Error', 'ERROR:', 'crashed'))]
    result = dict(label=label, exit=proc.returncode, seconds=round(time.monotonic()-started, 2),
                  errors=errors[:6], error_count=len(errors), warnings=sum('WARNING:' in x for x in lines),
                  summary=[x for x in lines if x.startswith(('FEEL_', 'PASS', 'FAIL'))][-8:])
    (OUT / (label + '.json')).write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps(result, ensure_ascii=False), flush=True)
    idle()
    if proc.returncode or errors:
        raise SystemExit(1)


def prepare(label):
    idle()
    project = OUT / ('project-' + label)
    project.mkdir(parents=True, exist_ok=True)
    for folder in ('scripts', 'scenes', 'data', 'addons'):
        shutil.copytree(ROOT / folder, project / folder, dirs_exist_ok=True)
    for name in ('project.godot', 'export_presets.cfg'):
        shutil.copy2(ROOT / name, project / name)
    for folder in ('assets', '.godot/imported'):
        target = project / folder
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists():
            subprocess.run(['cmd.exe', '/c', 'mklink', '/J', str(target), str(ROOT / folder)],
                           check=True, capture_output=True)
    for name in ('global_script_class_cache.cfg', 'uid_cache.bin'):
        shutil.copy2(ROOT / '.godot' / name, project / '.godot' / name)
    if label == 'before':
        for rel in ('scripts/units/ApprovedBattleUnit.gd', 'scripts/game/ApprovedBattleController.gd',
                    'scripts/game/CombatSceneController.gd'):
            (project / rel).write_bytes(subprocess.check_output(['git', 'show', BASE + ':' + rel], cwd=ROOT))
    shutil.copy2(ROOT / 'tools/tests/V131CombatFeelProbe.gd', project / 'scripts/V131CombatFeelProbe.gd')
    p = project / 'project.godot'
    p.write_text(p.read_text(encoding='utf-8-sig').replace('[debug]',
                 'V131CombatFeelProbe="*res://scripts/V131CombatFeelProbe.gd"\n\n[debug]', 1), encoding='utf-8')
    print('FEEL_PREPARED', label)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('stage', choices=['import', 'audit', 'test', 'related', 'prepare', 'export', 'launch'])
    parser.add_argument('--label', default='after', choices=['before', 'after'])
    parser.add_argument('--manual', action='store_true')
    parser.add_argument('--auto-close', action='store_true')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    (ROOT / 'tmp/.gdignore').write_text('', encoding='utf-8')
    if args.stage == 'import':
        run([engine(), '--headless', '--path', str(ROOT), '--editor', '--import'], 'import')
    elif args.stage == 'audit':
        run([engine(), '--headless', '--path', str(ROOT), 'res://tools/tests/V131CombatFeelAudit.tscn'], 'audit')
    elif args.stage == 'test':
        run([engine(), '--headless', '--path', str(ROOT), 'res://tools/tests/V131CombatFeelTest.tscn'], 'test')
    elif args.stage == 'related':
        for name in ('ContactFeedbackSyncTest', 'CombatAudioProfileTest', 'CombatAudioDirectorRoutingTest'):
            run([engine(), '--headless', '--path', str(ROOT), 'res://tools/tests/' + name + '.tscn'], name)
    elif args.stage == 'prepare':
        prepare(args.label)
    elif args.stage == 'export':
        project = OUT / ('project-' + args.label)
        if not (project / 'scripts/V131CombatFeelProbe.gd').exists():
            raise RuntimeError('Prepare the QA copy successfully before exporting')
        target = OUT / ('exe-' + args.label) / 'MawangFeel.exe'
        target.parent.mkdir(parents=True, exist_ok=True)
        run([engine(), '--headless', '--path', str(project), '--export-release', 'Windows Desktop', str(target)],
            'export-' + args.label, project)
    else:
        target = OUT / ('exe-' + args.label) / 'MawangFeel.exe'
        cmd = [str(target), '--', '--feel-' + args.label]
        if args.manual:
            cmd.append('--feel-manual')
        if args.auto_close:
            cmd.append('--feel-auto-close')
        run(cmd, 'exe-' + args.label, target.parent, timeout=600)


if __name__ == '__main__':
    main()
