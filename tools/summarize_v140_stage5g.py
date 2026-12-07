"""0192a: hard resource-pressure results; normal is explicitly reused, not rerun."""
import argparse
import json
from pathlib import Path
from statistics import mean

SEEDS = (130401, 130402, 130403)


def attempts(row):
    return [row] + ([row['retry']] if 'retry' in row else []) + row.get('extra_retries', [])


def summarize_campaign(rows, normal_rows):
    normal = {int(r['day']): r for r in normal_rows}
    daily = []
    wins = []
    hungriest_streak = streak = retries = 0
    walls, timeouts, deployment_shortfalls, retry_resource_errors, missing_observations = [], [], [], [], []
    for row in rows:
        day = int(row['day'])
        trial = attempts(row)
        last = trial[-1]
        for previous, retry in zip(trial, trial[1:]):
            if retry.get('wallet_before') != previous.get('wallet_after'):
                retry_resource_errors.append(dict(day=day, reason='retry entry wallet changed'))
            if retry.get('settlement',{}).get('food_ledger') != previous.get('settlement',{}).get('food_ledger'):
                retry_resource_errors.append(dict(day=day, reason='daily food settled again'))
        preparation = bool(row.get('preparation_only'))
        ledger = last.get('settlement', {}).get('food_ledger', {})
        hungry = ledger.get('hungry', [])
        if not preparation:
            streak = streak + 1 if hungry else 0
            hungriest_streak = max(hungriest_streak, streak)
            retries += len(trial) - 1
            if not last.get('win'): walls.append(day)
            if any(a.get('timeout') or a.get('error') for a in trial): timeouts.append(day)
            if last.get('win'): wins.append(100 * last['hp'] / last['max_hp'])
        count = min(len(a.get('assignments', {})) for a in trial) if not preparation else None
        normal_count = len(normal.get(day, {}).get('assignments', {})) if not preparation else None
        ratio = count / normal_count if normal_count else None
        if day >= 20 and ratio is not None and ratio < .75:
            deployment_shortfalls.append(day)
        buildings = row.get('entry', {}).get('layout', {}).get('buildings', [])
        # Result screens intentionally have no map. Never read buildings there.
        wallet = row.get('day_end', {}).get('wallet', last.get('post_battle', {}).get('wallet'))
        if not isinstance(wallet, dict) or not all(key in wallet for key in ('gold','mana','food')):
            missing_observations.append(dict(day=day, field='wallet'))
        if not preparation and (not normal_count or not all(key in ledger for key in ('income','due','after','hungry'))):
            missing_observations.append(dict(day=day, field='food ledger / normal deployment'))
        for a in trial if not preparation else []:
            if not isinstance(a.get('wallet_before'), dict) or not isinstance(a.get('wallet_after'), dict):
                missing_observations.append(dict(day=day, field='attempt wallet'))
        daily.append(dict(day=day, preparation=preparation, first_win=row.get('win') if not preparation else None,
                          win=last.get('win') if not preparation else None, retries=len(trial)-1,
                          throne_pct=100*last['hp']/last['max_hp'] if last.get('win') else None,
                          deployed=count, normal_deployed=normal_count, deployed_ratio=ratio,
                          hungry=hungry if not preparation else None, wallet=wallet,
                          food_ledger=ledger if not preparation else None,
                          facilities=[dict(id=b['id'], kind=b['kind'], level=b['level']) for b in buildings if not b.get('fixed')],
                          retry_wallets=[a.get('wallet_before') for a in trial]))
    combat = [r for r in daily if not r['preparation']]
    reached = {r['day'] for r in combat}
    complete = reached == (set(range(1, 31)) - {29}) and not walls and not timeouts
    return dict(complete=complete, first_win_pct=100*sum(bool(r['first_win']) for r in combat)/len(combat) if combat else None,
                win_throne_pct=mean(wins) if wins else None, retries=retries,
                hungry_days=sum(bool(r['hungry']) for r in combat), max_hungry_streak=hungriest_streak,
                walls=walls, timeouts=timeouts, deployment_shortfalls=deployment_shortfalls, retry_resource_errors=retry_resource_errors,
                missing_observations=missing_observations,
                daily=daily)


def reference_metrics(rows):
    combat = [r for r in rows if not r.get('preparation_only')]
    winners = [attempts(r)[-1] for r in combat if attempts(r)[-1].get('win')]
    return dict(first_win_pct=100*sum(bool(r.get('win')) for r in combat)/len(combat),
                win_throne_pct=mean(100*r['hp']/r['max_hp'] for r in winners))


def ordered_difficulties(easy, normal, hard):
    return all(easy[k]+1e-8 >= normal[k] and normal[k]+1e-8 >= hard[k]
               for k in ['first_win_pct', 'win_throne_pct'])


def summarize(root, baseline):
    campaigns = {}
    for seed in SEEDS:
        rows = json.loads((root/f'hard_{seed}/days.json').read_text(encoding='utf-8'))
        reference = json.loads((baseline/f'normal_{seed}/days.json').read_text(encoding='utf-8'))
        campaigns[str(seed)] = summarize_campaign(rows, reference)
    mandatory = all(c['complete'] and c['max_hungry_streak'] <= 3 and not c['deployment_shortfalls'] and not c['retry_resource_errors'] and not c['missing_observations']
                    for c in campaigns.values())
    complete = all(c['complete'] for c in campaigns.values())
    result = dict(campaigns=campaigns, mandatory_pass=mandatory,
                  normal_reference=str(baseline), normal_remeasured=False,
                  all_complete=complete, first_win_pct=mean(c['first_win_pct'] for c in campaigns.values()),
                  win_throne_pct=mean(c['win_throne_pct'] for c in campaigns.values()))
    references = {}
    for mode in ['easy', 'normal']:
        values = [reference_metrics(json.loads((baseline/f'{mode}_{seed}/days.json').read_text(encoding='utf-8'))) for seed in SEEDS]
        references[mode] = {key:mean(v[key] for v in values) for key in values[0]}
    result['reference_metrics'] = references
    result['order_pass'] = ordered_difficulties(references['easy'], references['normal'], result)
    mandatory = mandatory and result['order_pass']
    result['mandatory_pass'] = mandatory
    result['target_pass'] = mandatory and 50 <= result['first_win_pct'] <= 65 and all(12 <= c['retries'] <= 25 for c in campaigns.values())
    return result


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('root', type=Path)
    parser.add_argument('--baseline', type=Path, default=Path('tmp/v140_stage5e/final2'))
    args = parser.parse_args()
    result = summarize(args.root, args.baseline)
    (args.root/'resource_summary.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps({k:v for k,v in result.items() if k!='campaigns'}, ensure_ascii=False))
