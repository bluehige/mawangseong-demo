"""0182b: serial, read-only product baseline; evidence stays in tmp/v140_baseline."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time

import psutil
from run_v130r_b04 import engines as workspace_engines

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v140_baseline'


def engines():
    return [p.info for p in psutil.process_iter(['pid', 'name'])
            if 'godot' in (p.info['name'] or '').lower()]


def product_hashes():
    paths = subprocess.check_output(['git', 'ls-files', '-z', 'scripts', 'data', 'assets', 'scenes', 'project.godot'], cwd=ROOT).decode().split('\0')
    return {p: hashlib.sha256((ROOT / p).read_bytes()).hexdigest() for p in paths if p}


def wait_for_capacity(timeout=3600, interval=60):
    """0182c: start with <3 PC processes; outside work never interrupts a run."""
    assert not workspace_engines(), 'This worktree already owns a Godot process'
    started = time.monotonic()
    while True:
        count = len(engines())
        if count < 3: return True
        elapsed = time.monotonic()-started
        if elapsed >= timeout:
            print(json.dumps(dict(capacity_timeout=True,wait_seconds=round(elapsed,2))),flush=True)
            return False
        print(json.dumps(dict(waiting_for_capacity=True,pc_godot=count,wait_seconds=round(elapsed,2))),flush=True)
        time.sleep(min(interval,timeout-elapsed))


def run(phase, difficulty, seed, last_day):
    assert not workspace_engines(), 'Only one owned Godot process is allowed'
    assert (ROOT / 'tmp/.gdignore').exists()
    folder = OUT / ('import' if phase == 'import' else f'{difficulty}_{seed}')
    folder.mkdir(parents=True, exist_ok=True)
    assert not (folder / 'run.json').exists(), 'Keep previous evidence; choose another output or inspect it'
    before = product_hashes()
    wrapper = Path(shutil.which('godot.cmd'))
    exe = re.search(r'"([^"\r\n]+\.exe)"', wrapper.read_text()).group(1).replace('_console.exe', '.exe')
    env = os.environ.copy()
    # Keep the legacy test's isolation assertion as well as this task's single output root.
    profile = folder / 'v130r_b04_profile'
    env.update(APPDATA=str(profile / 'appdata'), LOCALAPPDATA=str(profile / 'localappdata'),
               MAWANG_DISABLE_STEAM='1', MAWANG_BALANCE_CURRENT='1')
    for key in ['APPDATA', 'LOCALAPPDATA']:
        Path(env[key]).mkdir(parents=True, exist_ok=True)
    cmd = [exe, '--path', str(ROOT), '--headless', '--audio-driver', 'Dummy', '--rendering-method', 'gl_compatibility']
    if phase == 'import':
        cmd += ['--editor', '--quit']
    else:
        cmd += ['--scene', 'res://tools/tests/V140Baseline.tscn', '--',
                f'label={difficulty}_{seed}', f'seeds={seed}', f'difficulty={difficulty}',
                f'last_day={last_day}', 'retries=1']
    started = time.monotonic()
    peak = 0
    if not wait_for_capacity():
        (folder/'capacity_wait.json').write_text(json.dumps(dict(timeout=True,max_wait_seconds=3600)),encoding='utf-8')
        return 2
    started = time.monotonic()
    with (folder / 'stdout.log').open('w', encoding='utf-8') as stdout, (folder / 'stderr.log').open('w', encoding='utf-8') as stderr:
        proc = subprocess.Popen(cmd, cwd=ROOT, env=env, stdout=stdout, stderr=stderr, creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            while proc.poll() is None:
                peak = max(peak, len(engines()))
                diagnostic = (folder / 'stderr.log').read_text(encoding='utf-8', errors='replace')
                # Outside processes may raise PC load after launch. Finish this
                # campaign; capacity is checked again only before the next one.
                if 'SCRIPT ERROR' in diagnostic or time.monotonic() - started > 7200:
                    proc.kill()
                    break
                time.sleep(.3)
            proc.wait(timeout=10)
        finally:
            if proc.poll() is None:
                proc.kill()
                proc.wait()
    result = dict(command=cmd, exit_code=proc.returncode, seconds=round(time.monotonic()-started, 2),
                  peak_godot=peak, godot_after=engines(), owned_godot_after=workspace_engines(),
                  process_rule='owned<=1; start_pc<3; external_growth_does_not_abort',
                  product_unchanged=before == product_hashes(),
                  product_file_count=len(before), stderr=(folder / 'stderr.log').read_text(encoding='utf-8', errors='replace'))
    (folder / 'product_hashes.json').write_text(json.dumps(before, indent=2), encoding='utf-8')
    (folder / 'run.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps({k:v for k,v in result.items() if k != 'command'}, ensure_ascii=True), flush=True)
    return int(proc.returncode != 0 or not result['product_unchanged'] or bool(result['owned_godot_after']) or 'ERROR:' in result['stderr'])


def restore_import_newlines():
    """Undo only the editor import's generated LF conversion, not product edits."""
    assert not workspace_engines()
    before = json.loads((OUT / 'import/product_hashes.json').read_text(encoding='utf-8'))
    now = product_hashes()
    if (OUT/'import/restore.json').exists():
        assert before == now, 'Product changed after import restoration'
        return
    changed = [p for p in before if before[p] != now[p]]
    assert all(p.endswith('.import') for p in changed), changed
    # Every tracked import file was initially clean. Git's checkout filter
    # restores the original CRLF bytes; no user changes existed at entry.
    paths = subprocess.check_output(['git', 'ls-files', '-z', '*.import'], cwd=ROOT)
    pathspec = OUT / 'import/restore_import_paths.txt'
    pathspec.write_bytes(paths)
    subprocess.run(['git','restore','--worktree','--pathspec-from-file='+str(pathspec),'--pathspec-file-nul'],cwd=ROOT,check=True)
    after = product_hashes()
    audit = dict(changed_import_files=len(changed), restored_exactly=before == after,
                 non_import_changes=[p for p in before if before[p] != after[p] and not p.endswith('.import')])
    (OUT/'import/restore.json').write_text(json.dumps(audit,indent=2),encoding='utf-8')
    assert before == after, audit
    print(json.dumps(audit),flush=True)


def suite():
    assert not workspace_engines(), 'Finish the owned Godot process first'
    restore_import_newlines()
    plan_path = OUT/'suite_plan.json'
    plan = json.loads(plan_path.read_text(encoding='utf-8')) if plan_path.exists() else dict(seeds=[130401,130402,130403],reduced=False)
    plan_path.write_text(json.dumps(plan,indent=2),encoding='utf-8')
    results = []
    for seed in plan['seeds']:
        for level in ['easy','normal','hard']:
            prior = OUT / f'{level}_{seed}/run.json'
            if prior.exists():
                result = json.loads(prior.read_text(encoding='utf-8'))
                if result['exit_code'] != 0:
                    assert result['peak_godot'] > 1 and result['product_unchanged'] and not result['stderr'].strip(), 'Inspect unexplained failures'
                    old = prior.parent
                    old.rename(OUT / f'interrupted_{level}_{seed}_{time.time_ns()}')
            if not prior.exists():
                print(json.dumps(dict(start=level,seed=seed)),flush=True)
                if run('campaign',level,seed,30): return 1
                result = json.loads(prior.read_text(encoding='utf-8'))
            assert result['exit_code'] == 0 and result['product_unchanged'] and not result['stderr'].strip()
            days = json.loads((prior.parent/'days.json').read_text(encoding='utf-8'))
            last = days[-1]
            assert last['day'] == 30 or (last.get('win') is False and last.get('retry',{}).get('win') is False), 'A short probe is not a full campaign'
            results.append(dict(difficulty=level,seed=seed,seconds=result['seconds']))
            (OUT/'suite.json').write_text(json.dumps(results,indent=2),encoding='utf-8')
            # The authorized fallback is based on measured total runtime.
            estimated_minutes = sum(r['seconds'] for r in results)/len(results)*9/60
            if seed == 130402 and level == 'hard' and estimated_minutes > 600:
                plan.update(seeds=[130401,130402],reduced=True,estimated_full_minutes=estimated_minutes)
                plan_path.write_text(json.dumps(plan,indent=2),encoding='utf-8')
                print(json.dumps(dict(reduced_to_two_seeds=True,estimated_minutes=estimated_minutes)),flush=True)
                return 0
    return 0


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('phase', choices=['import', 'campaign', 'suite'])
    parser.add_argument('--difficulty', choices=['easy', 'normal', 'hard'], default='normal')
    parser.add_argument('--seed', type=int, default=130401)
    parser.add_argument('--last-day', type=int, default=30)
    args = parser.parse_args()
    raise SystemExit(suite() if args.phase == 'suite' else run(args.phase, args.difficulty, args.seed, args.last_day))
