"""At most two serial tuning rounds, using ten genuine new games per level."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v131_difficulty'
SEEDS = list(range(130401, 130411))


def report(label, level):
    folder = ROOT / 'tmp/v130r_b04' / label
    rows, checks, run = [json.loads((folder / (p + '.json')).read_text(encoding='utf-8')) for p in ['days', 'checks', 'run']]
    assert run['exit_code'] == 0 and run['inputs_unchanged'] and not run['godot_after']
    assert not checks['failures'] and not run['stderr'].strip()
    first, retry, finals, minimums, day29 = [], [], [], [], []
    for seed in SEEDS:
        cohort = [r for r in rows if r['seed'] == seed]
        battles = [r for r in cohort if not r.get('preparation_only')]
        assert all(r['difficulty'] == level and not r.get('timeout') and not r.get('error') for r in battles)
        ending = next((r for r in battles if r['day'] == 30), {})
        completed = bool(ending.get('win') or ending.get('retry', {}).get('win'))
        if completed:
            retry.append(seed)
            final = ending if ending.get('win') else ending['retry']
            finals.append(100 * final['combat_end_hp'] / final['combat_max_hp'])
        if completed and all(r.get('win') for r in battles): first.append(seed)
        minimums += [100*r['combat_end_hp']/r['combat_max_hp'] for r in battles if r.get('win')]
        for r in cohort:
            if r['day'] == 29:
                assert r.get('preparation_only') and r['advanced']
                day29.append(seed)
    assert {r['seed'] for r in rows} == set(SEEDS)
    margin = min(finals, default=0)
    passed = (len(first) == 10 and margin >= 60 and min(minimums, default=0) >= 30) if level == 'easy' else (2 <= len(first) <= 5 and len(retry) >= 6)
    result = dict(label=label, difficulty=level, first_pass=len(first), with_one_retry=len(retry), first_pass_seeds=first,
                  completion_seeds=retry, final_hp_min_pct=margin, final_hp_mean_pct=sum(finals)/len(finals) if finals else 0,
                  winning_battle_hp_min_pct=min(minimums, default=0), day29_preparation_only=len(day29),
                  pass_target=passed, checks=checks['checks'], seconds=run['seconds'])
    (OUT / (label+'_summary.json')).write_text(json.dumps(result, indent=2), encoding='utf-8')
    print(json.dumps(result), flush=True)
    return passed


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--round', required=True, type=int, choices=[1, 2])
    parser.add_argument('--levels', nargs='+', choices=['easy','hard'], default=['easy','hard'])
    parser.add_argument('--report-only', action='store_true')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    passed = True
    table = (ROOT / 'data/difficulty.json').read_bytes()
    for level in args.levels:
        label = f'difficulty_r{args.round}_{level}'
        if not args.report_only:
            assert not (OUT / (label+'_table.json')).exists(), 'A tuning round cannot silently be repeated'
            (OUT / (label+'_table.json')).write_bytes(table)
            command = [sys.executable, 'tools/run_v130r_b04.py', '--label', label, '--difficulty', level,
                       '--seeds', ','.join(map(str,SEEDS)), '--retries', '1', '--record-rng', '--timeout', '21600']
            with (OUT / (label+'_runner.log')).open('w', encoding='utf-8') as log:
                env = os.environ.copy(); env["MAWANG_BALANCE_CURRENT"] = "1"
                completed = subprocess.run(command, cwd=ROOT, env=env, stdout=log, stderr=subprocess.STDOUT)
            if completed.returncode:
                print(json.dumps({'label':label,'execution_error':completed.returncode}), flush=True)
                return 1
        assert hashlib.sha256(table).digest() == hashlib.sha256((ROOT / 'data/difficulty.json').read_bytes()).digest()
        passed = report(label, level) and passed
    return 0 if passed else 1


if __name__ == '__main__':
    raise SystemExit(main())
