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
    manifest = OUT / (label + '_segments.json')
    if manifest.exists():
        segments = json.loads(manifest.read_text(encoding='utf-8'))
        rows, checks, seconds = [], 0, 0
        for part in segments:
            source = ROOT / 'tmp/v130r_b04' / part['label']
            entries = json.loads((source / 'days.json').read_text(encoding='utf-8'))
            if part.get('recovered_prefix'):
                # Preserve completed evidence from the interrupted process; never
                # relabel its resource failure as a clean engine exit.
                assert part['last_seed'] == 130405 and part['last_day'] == 22
                entries = [r for r in entries if r['seed'] < 130405 or (r['seed'] == 130405 and r['day'] <= 22)]
                for seed in SEEDS[:4]:
                    assert json.loads((source / f'ending_{seed}.json').read_text())['completed']
            elif part.get('interrupted_seed'):
                assert part['seed'] in SEEDS
                assert max((r['seed'], r['day']) for r in entries) == (part['seed'], part['last_day'])
                assert not any(r.get('error') or r.get('timeout') for r in entries)
                assert not json.loads((source / 'checks.json').read_text(encoding='utf-8'))['failures']
                assert (source / f"checkpoints/{part['seed']}_{part['last_day'] + 1}.json").exists()
            else:
                run = json.loads((source / 'run.json').read_text(encoding='utf-8'))
                test = json.loads((source / 'checks.json').read_text(encoding='utf-8'))
                assert run['exit_code'] == 0 and run['inputs_unchanged'] and not run['godot_after']
                assert not test['failures'] and not run['stderr'].strip()
                checks += test['checks']; seconds += run['seconds']
            rows.extend(entries)
        assert len({(r['seed'],r['day']) for r in rows}) == len(rows)
    else:
        rows, test, run = [json.loads((folder / (p + '.json')).read_text(encoding='utf-8')) for p in ['days', 'checks', 'run']]
        assert run['exit_code'] == 0 and run['inputs_unchanged'] and not run['godot_after']
        assert not test['failures'] and not run['stderr'].strip()
        checks, seconds = test['checks'], run['seconds']
    first, retry, finals, minimums, day29 = [], [], [], [], []
    for seed in SEEDS:
        cohort = [r for r in rows if r['seed'] == seed]
        battles = [r for r in cohort if not r.get('preparation_only')]
        assert all(r['difficulty'] == level and not r.get('timeout') and not r.get('error') for r in battles)
        ending = next((r for r in battles if r['day'] == 30), {})
        completed = bool(ending.get('win') or ending.get('retry', {}).get('win'))
        last = max(cohort, key=lambda r: r['day'])
        assert last['day'] == 30 or (not last.get('win') and not last.get('retry',{}).get('win')), 'Incomplete seed'
        assert sorted(r['day'] for r in cohort) == list(range(1,last['day']+1)), 'Missing campaign days'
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
                  pass_target=passed, checks=checks, seconds=seconds, segmented=manifest.exists())
    (OUT / (label+'_summary.json')).write_text(json.dumps(result, indent=2), encoding='utf-8')
    print(json.dumps(result), flush=True)
    return passed


def run_serial(label, level, table, resume):
    """One engine per seed; persist finished segments before starting another."""
    table_path = OUT / (label + '_table.json')
    manifest = OUT / (label + '_segments.json')
    if table_path.exists():
        assert resume and table_path.read_bytes() == table, 'Existing round requires explicit resume of unchanged table'
    else:
        table_path.write_bytes(table)
    segments = json.loads(manifest.read_text(encoding='utf-8')) if manifest.exists() else []
    original = ROOT / 'tmp/v130r_b04' / label
    if resume and not segments and (original / 'days.json').exists():
        assert label == 'difficulty_r1_easy', 'Only the recorded reboot boundary may be recovered'
        rows = json.loads((original / 'days.json').read_text(encoding='utf-8'))
        assert max((r['seed'],r['day']) for r in rows) == (130405,22)
        assert not any(r.get('error') or r.get('timeout') for r in rows)
        assert not any('B04 ' in line for line in (original/'stderr.log').read_text(encoding='utf-8').splitlines() if 'ERROR:' in line)
        assert (original / 'checkpoints/130405_23.json').exists()
        segments.append(dict(label=label,recovered_prefix=True,last_seed=130405,last_day=22,
                             limitation='Interrupted process has no final checks count; original resource errors retained.'))
        manifest.write_text(json.dumps(segments,indent=2),encoding='utf-8')
    done = set(SEEDS[:4]) if any(s.get('recovered_prefix') for s in segments) else set()
    done.update(s['seed'] for s in segments if 'seed' in s and not s.get('interrupted_seed'))
    for seed in SEEDS:
        if seed in done: continue
        segment_label = f'{label}_seed{seed}'
        segment_folder = ROOT / 'tmp/v130r_b04' / segment_label
        interrupted = next((s for s in segments if s.get('interrupted_seed') and s['seed'] == seed), None)
        if interrupted is None and resume and (segment_folder / 'days.json').exists() and not (segment_folder / 'run.json').exists():
            entries = json.loads((segment_folder / 'days.json').read_text(encoding='utf-8'))
            tests = json.loads((segment_folder / 'checks.json').read_text(encoding='utf-8'))
            last_day = max(r['day'] for r in entries)
            assert last_day < 30 and {r['seed'] for r in entries} == {seed}
            assert not tests['failures'] and not any(r.get('error') or r.get('timeout') for r in entries)
            assert not (segment_folder / 'stderr.log').read_text(encoding='utf-8').strip()
            assert (segment_folder / f'checkpoints/{seed}_{last_day + 1}.json').exists()
            hashes = json.loads((segment_folder / 'input_hashes.json').read_text(encoding='utf-8'))
            assert all(hashlib.sha256((ROOT / p).read_bytes()).hexdigest() == digest for p, digest in hashes.items())
            interrupted = dict(label=segment_label, seed=seed, last_day=last_day, interrupted_seed=True,
                               limitation='Session lost; completed days retained, no clean exit or total timing claimed.')
            segments.append(interrupted)
            manifest.write_text(json.dumps(segments, indent=2), encoding='utf-8')
        if interrupted is not None:
            segment_label += f"_resume{interrupted['last_day'] + 1}"
            segment_folder = ROOT / 'tmp/v130r_b04' / segment_label
        prior = segment_folder / 'run.json'
        if prior.exists():
            result = json.loads(prior.read_text(encoding='utf-8'))
            tests = json.loads((segment_folder/'checks.json').read_text(encoding='utf-8'))
            assert resume and result['exit_code']==0 and result['inputs_unchanged'] and not result['stderr'].strip() and not tests['failures'], 'Existing segment requires inspection rather than overwrite'
            segments.append(dict(label=segment_label,seed=seed))
            manifest.write_text(json.dumps(segments,indent=2),encoding='utf-8')
            continue
        command = [sys.executable,'tools/run_v130r_b04.py','--label',segment_label,'--difficulty',level,
                   '--seeds',str(seed),'--retries','1','--record-rng','--timeout','7200']
        if seed == 130405 and any(s.get('recovered_prefix') for s in segments):
            command += ['--checkpoint',label,'--day','23','--replay-rng']
        if interrupted is not None:
            command += ['--checkpoint',interrupted['label'],'--day',str(interrupted['last_day'] + 1),'--replay-rng']
        env = os.environ.copy(); env['MAWANG_BALANCE_CURRENT'] = '1'
        env['PYTHONIOENCODING'] = 'utf-8'
        print(json.dumps(dict(phase='seed_start',label=segment_label,resumed_day=int(command[command.index('--day')+1]) if '--checkpoint' in command else 1)),flush=True)
        with (OUT / (segment_label+'_runner.log')).open('w',encoding='utf-8') as log:
            child = subprocess.run(command,cwd=ROOT,env=env,stdout=log,stderr=subprocess.STDOUT)
        if child.returncode:
            print(json.dumps(dict(label=segment_label,execution_error=child.returncode)),flush=True)
            return False
        result = json.loads((segment_folder/'run.json').read_text(encoding='utf-8'))
        tests = json.loads((segment_folder/'checks.json').read_text(encoding='utf-8'))
        if result['stderr'].strip() or tests['failures']:
            print(json.dumps(dict(label=segment_label,diagnostics=len(result['stderr'].splitlines()),failures=tests['failures'])),flush=True)
            return False
        segments.append(dict(label=segment_label,seed=seed))
        manifest.write_text(json.dumps(segments,indent=2),encoding='utf-8')
        print(json.dumps(dict(phase='seed_finished',label=segment_label)),flush=True)
    return True


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--round', required=True, type=int, choices=[1, 2])
    parser.add_argument('--levels', nargs='+', choices=['easy','hard'], default=['easy','hard'])
    parser.add_argument('--report-only', action='store_true')
    parser.add_argument('--resume', action='store_true', help='Continue recorded segments without replaying finished seeds')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    passed = True
    table = (ROOT / 'data/difficulty.json').read_bytes()
    for level in args.levels:
        label = f'difficulty_r{args.round}_{level}'
        if not args.report_only:
            if not run_serial(label, level, table, args.resume):
                return 1
        assert hashlib.sha256(table).digest() == hashlib.sha256((ROOT / 'data/difficulty.json').read_bytes()).digest()
        passed = report(label, level) and passed
    return 0 if passed else 1


if __name__ == '__main__':
    raise SystemExit(main())
