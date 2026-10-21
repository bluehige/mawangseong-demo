"""Serial, local-only normal-balance trials; never reports incomplete work as PASS."""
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

from run_v130r_b04 import engines

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v131_balance'
TRIALS = ROOT / 'tmp/v130r_b04'
SEEDS = list(range(130401, 130411))
BASE = '50062f9e278796ceb22ac98e6f4115252d6e827b'
# The 27 previously failed dates in the user's 0125b evidence. Also report all 29.
CURVE_DAYS = [1, 2] + list(range(5, 29)) + [30]
POST_TUTORIAL_DAYS = list(range(3, 29)) + [30]


def read(path):
    return json.loads(path.read_text(encoding='utf-8'))


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')


def hp_metrics(row):
    """Separate carry-over HP from this battle's damage and later settlement."""
    start, end, maximum = row['hp_start'], row['combat_end_hp'], row['combat_max_hp']
    assert maximum == row['max_hp_start'] > 0, 'Maximum HP changed during combat'
    assert 0 <= end <= maximum and 0 <= start <= maximum
    damage = start - end
    assert damage >= 0, 'Unexpected throne healing must be investigated'
    return dict(start_hp=start, end_hp=end, max_hp=maximum, damage=damage,
                remaining_pct=100 * end / maximum,
                daily_damage_pct=100 * damage / maximum,
                daily_equivalent_pct=100 * (maximum - damage) / maximum,
                settled_hp=row['settled_hp'], settled_max_hp=row['settled_max_hp'])


def target(day):
    if day <= 4: return 100, 100, 85, 95
    if day <= 14: return 90, 100, 60, 85
    if day <= 23: return 80, 95, 45, 75
    if day <= 26: return 80, 95, 45 if day == 26 else 50, 65 if day == 26 else 75
    # The user's next-patch plan supersedes the historical DAY30 70-90 range.
    return 60 if day == 30 else 70, 80 if day == 30 else 90, 35 if day == 30 else 40, 55 if day == 30 else 65


def report(label, pairs=None):
    folder = TRIALS / label
    rows, checks, run = (read(folder / name) for name in ('days.json', 'checks.json', 'run.json'))
    assert not checks['failures'] and run['exit_code'] == 0 and run['inputs_unchanged']
    assert not run['godot_after'] and run['peak_godot'] <= 1
    assert not run['stderr'].strip(), 'Engine diagnostics are not silently ignored'
    lookup = {(r['seed'], r['day']): r for r in rows}
    assert len(lookup) == len(rows)
    assert {r['seed'] for r in rows} == set(SEEDS), 'All ten new-game seeds required'
    for seed in SEEDS:
        entry = read(folder / 'checkpoints' / f'{seed}_1.json')['payload']
        assert entry['game_state']['day'] == 1 and entry['game_state']['demon_lord_hp'] == 1500
        roster = entry['world']['monster_roster']
        assert len(roster) == 3 and all(v['level'] == 1 and v['exp'] == 0 for v in roster.values())
    for row in rows:
        if row.get('preparation_only'): continue
        for attempt in [row] + ([row['retry']] if 'retry' in row else []):
            assert attempt['directive'] == 'defense'
    metrics = []
    daily = {}
    first_loss = {s: min((r['day'] for r in rows if r['seed'] == s and not r.get('win')
                         and not r.get('preparation_only')), default=31) for s in SEEDS}
    for day in range(1, 31):
        reached = [lookup[s, day] for s in SEEDS if (s, day) in lookup]
        if day == 29:
            assert all(r.get('preparation_only') and r['advanced'] for r in reached)
            daily[day] = dict(reached=len(reached), preparation_only=True)
            continue
        for row in reached:
            assert not row.get('timeout') and 'error' not in row
            m = hp_metrics(row)
            metrics.append(dict(seed=row['seed'], day=day, **m))
        values = [hp_metrics(r) for r in reached]
        first_life = [r for r in reached if day <= first_loss[r['seed']]]
        n = len(values)
        rate = 100 * sum(bool(r['win']) for r in reached) / n if n else None
        mean = sum(v['remaining_pct'] for v in values) / n if n else None
        lo, hi, hlo, hhi = target(day)
        win_ok = n > 0 and lo-1e-9 <= rate <= hi+1e-9
        hp_ok = n > 0 and hlo-1e-9 <= mean <= hhi+1e-9
        daily[day] = dict(reached=n, first_win_pct=rate, remaining_pct=mean,
                          target_win_pct=[lo, hi], target_hp_pct=[hlo, hhi],
                          win_passed=win_ok, hp_passed=hp_ok,
                          daily_damage_pct=sum(v['daily_damage_pct'] for v in values) / n if n else None,
                          no_retry_reached=len(first_life),
                          no_retry_cohort_win_pct=10 * sum(bool(r['win']) for r in first_life),
                          no_retry_cohort_hp=sum(hp_metrics(r)['remaining_pct'] for r in first_life) / 10,
                          passed=win_ok and hp_ok)
    completed = [s for s in SEEDS if (folder / f'ending_{s}.json').exists()
                 and read(folder / f'ending_{s}.json')['completed']]
    no_retry_completed = [s for s in completed if not any('retry' in r for r in rows if r['seed'] == s)]
    comparison = {}
    if pairs:
        pair_folder = TRIALS / pairs
        pair_checks, pair_run = read(pair_folder / 'checks.json'), read(pair_folder / 'run.json')
        assert not pair_checks['failures'] and pair_run['exit_code'] == 0 and pair_run['inputs_unchanged']
        assert not pair_run['stderr'].strip() and not pair_run['godot_after'] and pair_run['peak_godot'] <= 1
        reached_seeds = {s for s in SEEDS if (s, 30) in lookup}
        grouped = {}
        for r in read(pair_folder / 'days.json'):
            assert r['rng_source'] == 'checkpoint', 'Layout comparisons must share the actual recorded pre-battle RNG'
            entry = folder / 'checkpoints' / f"{r['seed']}_30.json"
            assert r['entry_file_sha256'] == hashlib.sha256(entry.read_bytes()).hexdigest()
            grouped.setdefault(r['layout'], []).append(r)
        for mode, cases in grouped.items():
            assert len(cases) == len(reached_seeds) and {r['seed'] for r in cases} == reached_seeds
            assert all(r['day'] == 30 and not r.get('timeout') for r in cases)
            comparison[mode] = dict(wins=sum(bool(r['win']) for r in cases),
                                    reached=len(cases), hp=sum(hp_metrics(r)['remaining_pct'] for r in cases) / len(cases))
    recommended = comparison.get('recommended', {})
    pair_pass = (set(comparison) == {'recommended', 'anchor_cluster', 'final_line', 'first_line'}
                 and all(recommended['wins'] >= v['wins'] and recommended['hp'] + .001 >= v['hp']
                         for v in comparison.values()))
    passed = sum(daily[d]['passed'] for d in CURVE_DAYS)
    result = dict(label=label, seeds=SEEDS, completed=completed, no_retry_completed=no_retry_completed, curve_days=CURVE_DAYS,
                  curve_pass=passed, all_29_pass=sum(v.get('passed', False) for v in daily.values()),
                  hp_curve_pass=sum(daily[d]['hp_passed'] for d in CURVE_DAYS),
                  win_curve_pass=sum(daily[d]['win_passed'] for d in CURVE_DAYS),
                  post_tutorial_27_pass=sum(daily[d]['passed'] for d in POST_TUTORIAL_DAYS),
                  daily=daily, day30_layouts=comparison, recommended_pass=pair_pass,
                  passed=passed >= 24 and len(completed) >= 7 and pair_pass,
                  hp_definition='Absolute pre-settlement remaining HP; daily damage reported separately',
                  retry_definition='Primary daily curve includes prior legal retries; no-retry cohort uses an absorbing zero after first defeat, without inventing battle rows',
                  checks=checks['checks'])
    write(OUT / (label + '_metrics.json'), metrics)
    write(OUT / (label + '_report.json'), result)
    print(json.dumps({k: result[k] for k in ('label', 'curve_pass', 'post_tutorial_27_pass', 'all_29_pass', 'completed', 'no_retry_completed', 'recommended_pass', 'passed')}))
    return int(not result['passed'])


def trial(label, source=None):
    assert label.replace('_', '').isalnum()
    assert not (TRIALS / label).exists(), 'Preserve prior trial evidence; use a new label'
    inputs = [p for root in ('scripts', 'data') for p in (ROOT / root).rglob('*')
              if p.is_file() and p.suffix in ('.gd', '.json', '.tscn', '.gdshader')]
    hashes = {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in inputs}
    write(OUT / (label + '_source_hashes.json'), hashes)
    command = [sys.executable, str(ROOT / 'tools/run_v130r_b04.py'), '--label', label,
               '--seeds', ','.join(map(str, SEEDS)), '--retries', '1', '--record-rng']
    if source:
        command += ['--stack-source', source, '--stack-days', '30', '--replay-rng']
    env = os.environ.copy()
    env.update(MAWANG_BALANCE_CURRENT='1', MAWANG_DISABLE_STEAM='1')
    OUT.mkdir(parents=True, exist_ok=True)
    with (OUT / (label + '_wrapper.log')).open('w', encoding='utf-8') as log:
        proc = subprocess.run(command, cwd=ROOT, env=env, stdout=log, stderr=subprocess.STDOUT)
    info = read(TRIALS / label / 'run.json')
    unchanged = all(hashlib.sha256((ROOT / p).read_bytes()).hexdigest() == h for p, h in hashes.items())
    write(OUT / (label + '_source_check.json'), dict(unchanged=unchanged, files=len(hashes),
                                                    baseline=BASE, current_effects=True))
    print(json.dumps(dict(label=label, exit=proc.returncode, seconds=info['seconds'],
                          peak=info['peak_godot'], inputs_unchanged=info['inputs_unchanged'],
                          diagnostics=len(info['stderr'].splitlines()))))
    return int(proc.returncode != 0 or not unchanged)


def scene(label, name, arguments):
    """Small isolated scene runner; logs stay on disk, failures keep exit 1."""
    assert not engines(), 'Another engine in this worktree is active'
    folder = OUT / label
    folder.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    for key in ('APPDATA', 'LOCALAPPDATA'):
        env[key] = str(folder / key)
        Path(env[key]).mkdir(parents=True, exist_ok=True)
    env.update(MAWANG_BALANCE_CURRENT='1', MAWANG_DISABLE_STEAM='1', MAWANG_TEST_ENGAGEMENT='1')
    wrapper = Path(shutil.which('godot-gui.cmd'))
    engine = re.search(r'"([^"\r\n]+\.exe)"', wrapper.read_text()).group(1)
    command = [engine, '--path', str(ROOT), '--headless', '--audio-driver', 'Dummy',
               '--scene', 'res://' + name, '--'] + arguments
    start = time.monotonic()
    peak = 0
    with (folder / 'stdout.log').open('w', encoding='utf-8') as out, (folder / 'stderr.log').open('w', encoding='utf-8') as err:
        proc = subprocess.Popen(command, cwd=ROOT, env=env, stdout=out, stderr=err,
                                creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            while proc.poll() is None:
                peak = max(peak, len(engines()))
                text = (folder / 'stderr.log').read_text(encoding='utf-8', errors='replace')
                if time.monotonic() - start > 1800 or 'SCRIPT ERROR' in text or peak > 1:
                    proc.kill()
                    break
                time.sleep(.25)
        finally:
            if proc.poll() is None: proc.kill()
            proc.wait()
    errors = (folder / 'stderr.log').read_text(encoding='utf-8', errors='replace')
    result = dict(label=label, exit=proc.returncode, seconds=round(time.monotonic()-start, 2),
                  peak_godot=peak, godot_after=engines(), diagnostics=len(errors.splitlines()))
    write(folder / 'run.json', result)
    print(json.dumps(result))
    return int(proc.returncode != 0 or bool(errors.strip()) or bool(engines()))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('mode', choices=['campaign', 'pairs', 'report', 'scene'])
    parser.add_argument('--label', required=True)
    parser.add_argument('--source')
    parser.add_argument('--scene')
    args, remaining = parser.parse_known_args()
    if args.mode == 'scene':
        assert args.scene
        return scene(args.label, args.scene, [a for a in remaining if a != '--'])
    assert not remaining
    if args.mode == 'report': return report(args.label, args.source)
    if args.mode == 'pairs': assert args.source
    return trial(args.label, args.source)


if __name__ == '__main__':
    raise SystemExit(main())
