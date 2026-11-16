"""0192b confirmation gates. Reuses the 0192a observations, never bot choices."""
import argparse
import hashlib
import json
from pathlib import Path

from summarize_v140_stage5g import SEEDS, attempts, summarize


def effective(level, day):
    result = dict(level['scales'])
    for period in level.get('date_ranges', []):
        if period['from_day'] <= day <= period['to_day']:
            result.update(period.get('scales', {}))
    return result


def definition_errors(candidate, reference):
    errors = []
    for mode in ['easy', 'normal']:
        if candidate['levels'][mode] != reference['levels'][mode]:
            errors.append(f'{mode} definition changed')
    hard, old = candidate['levels']['hard'], reference['levels']['hard']
    resources = hard.get('resources', {})
    if not .72 <= resources.get('food_income', 1) <= .78:
        errors.append('food income outside .72–.78')
    if not 1 <= resources.get('facility_cost', 1) <= 1.3:
        errors.append('facility cost outside 1–1.3')
    for day in range(1, 31):
        current, previous = effective(hard, day), effective(old, day)
        for key in ['hp', 'attack', 'count']:
            if current.get(key, 1) > previous.get(key, 1) + 1e-9:
                errors.append(f'DAY{day} {key} exceeds 0190e')
        for key in ['interval', 'timeline']:
            if current.get(key, 1) + 1e-9 < previous.get(key, 1):
                errors.append(f'DAY{day} {key} faster than 0190e')
    for key in ['combat_rules', 'defeat', 'growth', 'count_mode']:
        if hard.get(key) != old.get(key):
            errors.append(f'hard {key} changed')
    if hard['scales']['income'] != .9 or resources.get('kill_gold') != old['resources'].get('kill_gold'):
        errors.append('existing resource axes changed')
    if {k:v for k,v in resources.items() if k not in ['food_income', 'facility_cost']} != {k:v for k,v in old['resources'].items() if k not in ['food_income', 'facility_cost']}:
        errors.append('resource axes other than food/cost changed')
    return errors


def observation_errors(rows):
    errors = []
    if [int(row['day']) for row in rows] != list(range(1, 31)):
        errors.append('fresh campaign must contain DAY1–30 exactly once')
    for row in rows:
        if len(attempts(row)) > 4:
            errors.append(f'DAY{row["day"]} exceeded 3 retries')
        if not row.get('preparation_only') and any(a.get('wallet_before', {}).get('mana') is None for a in attempts(row)):
            errors.append(f'DAY{row["day"]} missing entry mana')
        buildings = row.get('entry', {}).get('layout', {}).get('buildings')
        if not isinstance(buildings, list) or not buildings:
            errors.append(f'DAY{row["day"]} missing facility observation')
    return errors


def target_pass(first_win_pct, retry_counts):
    return 60 <= first_win_pct <= 80 and all(5 <= n <= 25 for n in retry_counts)


def summarize_confirmation(root, baseline):
    result = summarize(root, baseline)
    candidate_bytes = (root/'effective_candidate.json').read_bytes()
    candidate = json.loads(candidate_bytes)
    reference = json.loads((baseline/'hard_130401/difficulty.json').read_text(encoding='utf-8'))
    errors = definition_errors(candidate, reference)
    for seed in SEEDS:
        folder = root/f'hard_{seed}'
        run = json.loads((folder/'run.json').read_text(encoding='utf-8'))
        ending_path = folder/f'ending_{seed}.json'
        if not ending_path.exists() or not json.loads(ending_path.read_text(encoding='utf-8')).get('completed'):
            errors.append(f'{seed} actual campaign ending absent')
        if run['exit_code'] or run['stderr'] or run['capacity_overflow'] or run['owned_after'] or not run['inputs_unchanged']:
            errors.append(f'{seed} invalid runner evidence')
        args = run['args']
        if any(arg.startswith(('checkpoint=', 'day=')) for arg in args):
            errors.append(f'{seed} confirmation used checkpoint')
        config = [arg[7:] for arg in args if arg.startswith('config=')]
        if len(config) != 1 or run['inputs'].get(config[0].replace('res://', '')) != hashlib.sha256(candidate_bytes).hexdigest():
            errors.append(f'{seed} candidate hash mismatch')
        rows = json.loads((folder/'days.json').read_text(encoding='utf-8'))
        errors.extend(f'{seed} {error}' for error in observation_errors(rows))
        for row, daily in zip(rows, result['campaigns'][str(seed)]['daily']):
            daily['entry_mana'] = [a.get('wallet_before', {}).get('mana') for a in attempts(row)]
    result['confirmation_errors'] = errors
    result['mandatory_pass'] = result['mandatory_pass'] and not errors
    retry_counts = [c['retries'] for c in result['campaigns'].values()]
    result['target_pass'] = result['mandatory_pass'] and target_pass(result['first_win_pct'], retry_counts)
    result['too_easy'] = result['first_win_pct'] > 82 or sum(retry_counts) < 15
    result['difficulty_sha256'] = hashlib.sha256(candidate_bytes).hexdigest()
    return result


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('root', type=Path)
    parser.add_argument('--baseline', type=Path, default=Path('tmp/v140_stage5e/final2'))
    args = parser.parse_args()
    result = summarize_confirmation(args.root, args.baseline)
    (args.root/'resource_summary.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps({k:v for k,v in result.items() if k!='campaigns'}, ensure_ascii=False))
