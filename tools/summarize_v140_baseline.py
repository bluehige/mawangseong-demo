"""Normalize 0182b raw observations and generate checkpoint comparison tables."""
import argparse
import csv
import json
import math
from pathlib import Path
import statistics

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v140_baseline'
DAYS = [5, 10, 15, 20, 25, 30]


def read(path):
    return json.loads(path.read_text(encoding='utf-8'))


def lifetime(monster):
    n = int(monster.get('level', 1)) - 1
    return n * 50 + 15 * n * (n - 1) + int(monster.get('exp', 0))


def mean(values):
    return statistics.mean(values) if values else None


def killed(attempt):
    if 'killed_observed' in attempt: return attempt['killed_observed']
    # Escaping thieves are also marked down=true/hp=0 in the product.
    dead = sum(u['faction'] == 'enemy' and (u['down'] or u['hp'] <= 0) for u in attempt.get('units_after', []))
    return dead-int(attempt.get('settlement',{}).get('metrics',{}).get('thieves_escaped',0))


def static_expectations():
    """Unmodified schedules only; NOT actual campaign earnings or activity EXP."""
    waves = read(ROOT/'data/waves.json')
    waves.update(read(ROOT/'data/v122/dual_front_day01_05_waves.json'))
    enemies = read(ROOT/'data/enemies.json')
    catalog = read(ROOT/'data/difficulty.json')['levels']
    result = {}
    for level in ['easy','normal','hard']:
        count_scale = catalog[level]['scales']['count']
        count = exp = 0
        checkpoints = []
        for day in range(1,31):
            for entry in waves.get(f'day_{day}', []):
                base = entry.get('count', 1)
                n = max(1,math.floor(base*count_scale+.5)) if base>0 else 0
                reward = max(0,math.floor(enemies[entry['enemy_id']].get('exp',0)*entry.get('reward_scale',1)+entry.get('exp_bonus',0)+.5))
                count += n
                exp += n*max(5,int(reward/3))
            if day in DAYS:
                daily_income = math.floor(32*catalog[level]['scales']['income']+.5)*(day-1)
                checkpoints.append(dict(day=day,enemies=count,shared_exp_one_monster=exp,
                                        kill_gold=count*60,daily_income=daily_income,
                                        kill_plus_daily_gold=count*60+daily_income))
        result[level] = checkpoints
    return dict(assumption='No campaign modifiers, all enemies killed, one eligible monster receives all shared EXP; excludes activity/focus/training/retry/story rewards.',levels=result)


EVENT_KEYS = ['levelups','specializations','promotions','joins','bond_ranks','memories']


def growth_events(raw):
    """Persistent day-to-day state, not reused preparation-day growth summaries."""
    result = {}
    previous = raw[0]['day_start']['roster']
    for r in raw:
        end = r.get('day_end',r['post_battle'])['roster']
        counts = dict.fromkeys(EVENT_KEYS,0)
        counts['joins'] = len(set(end)-set(previous))
        for mid, monster in end.items():
            old = previous.get(mid,r['day_start']['roster'].get(mid,r['entry']['roster'].get(mid,{})))
            counts['levelups'] += max(0,int(monster.get('level',1))-int(old.get('level',1)))
            counts['bond_ranks'] += max(0,int(monster.get('bond_rank',int(monster.get('bond',0))//25))-int(old.get('bond_rank',int(old.get('bond',0))//25)))
            for key,field in [('specializations','specialization_id'),('promotions','promotion_id')]:
                counts[key] += bool(monster.get(field)) and not bool(old.get(field))
            counts['memories'] += len(set(monster.get('unlocked_memory_ids',[]))-set(old.get('unlocked_memory_ids',[])))
        counts['total'] = sum(counts.values())
        result[r['day']] = counts
        previous = end
    return result


def normalize(folder):
    raw = read(folder / 'days.json')
    events = read(folder / 'resource_events.json')
    rolled_back_events = set()
    for r in raw:
        if r.get('preparation_only'): continue
        for attempt in [r] + ([r['retry']] if 'retry' in r else []):
            if not attempt.get('win'):
                assert 'resource_event_start' in attempt, 'A failed attempt needs its rollback boundary'
                rolled_back_events.update(range(attempt['resource_event_start'], attempt['resource_event_end']))
    rows = []
    events_by_day = growth_events(raw)
    previous_roster = raw[0]['day_start']['roster']
    for r in raw:
        day = r['day']
        prep = bool(r.get('preparation_only'))
        attempts = [] if prep else [r] + ([r['retry']] if 'retry' in r else [])
        final = attempts[-1] if attempts else r
        won = bool(final.get('win'))
        end = r.get('day_end', final['post_battle'])
        assert end['day'] == day
        roster = end['roster']
        growth = {g['monster_id']: g for g in r.get('growth_final', [])} if won else {}
        deployed = set(final.get('assignments', {}))
        # Assignment IDs can differ from species IDs. The battle's live units
        # expose their species, while assignment IDs match the placement members.
        deployed.update(u['id'] for u in final.get('units_after', []) if u['faction'] == 'monster')
        monsters = []
        for mid, m in roster.items():
            old = r['day_start']['roster'].get(mid)
            g = growth.get(mid, {})
            shared = int(g.get('shared_exp', 0))
            activity = int(g.get('activity_exp', 0))
            focus = int(g.get('choice_bonus_exp', 0))
            delta = lifetime(m) - lifetime(old) if old else 0
            # The inherited bot never trains. Retain an explicit zero and audit
            # the roster's per-day training count rather than invent a grant.
            training_count = int(m.get('training_count_today', 0)) if m.get('training_day') == day else 0
            assert training_count == 0, 'Bot policy changed: training needs explicit attribution'
            monsters.append(dict(id=mid, level=m.get('level', 1), exp_remaining=m.get('exp', 0),
                                 cumulative_exp=lifetime(m), bond=m.get('bond', 0),
                                 deployed=mid in deployed, joined_today=mid not in previous_roster,
                                 shared_exp=shared, activity_exp=activity, focus_exp=focus, training_exp=0,
                                 daily_exp=delta, unattributed_exp=delta-shared-activity-focus,
                                 bond_gain=int(m.get('bond', 0))-int((old or m).get('bond', 0))))
        # Result closes management. Construction is fixed throughout combat;
        # take its post-purchase pre-battle snapshot, not the closed result view.
        layout = r['entry']['layout']
        buildings = [dict(id=b['id'], kind=b.get('kind', b['id']), level=b.get('level', 1)) for b in layout.get('buildings', [])]
        rewards = final.get('settlement', {}).get('rewards', final.get('rewards_pending_after', {})) if won else {}
        hp = 100 * final['combat_end_hp'] / final['combat_max_hp'] if won else None
        income = sum(max(0, e['delta']['gold']) for i,e in enumerate(events)
                     if i not in rolled_back_events and e['day'] <= day
                     and e['screen'] not in ['title','menu','prologue','naming','difficulty'])
        rows.append(dict(seed=r['seed'], difficulty=raw[0]['difficulty'], day=day,
                         battle=not prep, first_win=r.get('win') if not prep else None,
                         retries=max(0,len(attempts)-1), final_win=won if not prep else None,
                         winning_hp_pct=hp, duration=final.get('duration') if not prep else None,
                         attempts=[dict(win=a.get('win'), duration=a.get('duration'), spawned=a.get('spawned'),
                                        killed=killed(a),
                                        hp=a.get('combat_end_hp'), max_hp=a.get('combat_max_hp'),
                                        rewards=a.get('rewards_pending_after', {})) for a in attempts],
                         spawned=final.get('spawned', 0) if not prep else 0,
                         killed=killed(final) if not prep else 0,
                         escaped=int(final.get('settlement',{}).get('metrics',{}).get('thieves_escaped',0)) if not prep else 0,
                         rewards={k:int(rewards.get(k, 0)) for k in ['gold', 'mana', 'infamy']},
                         wallet=end['wallet'], building_count=len(buildings), buildings=buildings,
                         trap_count=len(layout.get('traps', [])),
                         specializations=sum(bool(m.get('specialization_id')) for m in roster.values()),
                         promotions=sum(bool(m.get('promotion_id')) for m in roster.values()),
                         monsters=monsters, cumulative_gold_income=income,
                         growth_events=events_by_day[day],
                         cumulative_exp=sum(lifetime(m) for m in roster.values()),
                         facility_before=r['entry']['facility_stats'], facility_after=end['facility_stats']))
        previous_roster = roster
    return rows


def summarize(rows):
    table = []
    for level in ['easy', 'normal', 'hard']:
        for day in DAYS:
            cohort = [r for r in rows if r['difficulty'] == level and r['day'] == day]
            history = [r for r in rows if r['difficulty'] == level and r['day'] <= day and r['battle']]
            if not cohort: history = []  # Never carry partial DAY9 metrics into an unmeasured DAY30.
            table.append(dict(difficulty=level, day=day, reached=len(cohort),
                              mean_level=mean([mean([m['level'] for m in r['monsters']]) for r in cohort]),
                              max_level=max([m['level'] for r in cohort for m in r['monsters']], default=None),
                              mean_bond=mean([mean([m['bond'] for m in r['monsters']]) for r in cohort]),
                              cumulative_exp=mean([r['cumulative_exp'] for r in cohort]),
                              cumulative_gold_income=mean([r['cumulative_gold_income'] for r in cohort]),
                              first_win_pct=100*mean([int(r['first_win']) for r in history]) if history else None,
                              winning_hp_pct=mean([r['winning_hp_pct'] for r in history if r['winning_hp_pct'] is not None]),
                              duration=mean([r['duration'] for r in history if r['duration'] is not None]),
                              battle_count=len(history)))
    normal = {r['day']: r for r in table if r['difficulty'] == 'normal'}
    for r in table:
        r['vs_normal_pct'] = {k:100*(r[k]/normal[r['day']][k]-1) if r[k] is not None and normal[r['day']][k] else None
                              for k in ['mean_level','max_level','mean_bond','cumulative_exp','cumulative_gold_income','first_win_pct','winning_hp_pct','duration']}
    return table


def comparison_tables(rows):
    index = {}
    for r in rows:
        history = [x for x in rows if x['difficulty']==r['difficulty'] and x['seed']==r['seed'] and x['day']<=r['day'] and x.get('battle',True)]
        index[r['difficulty'],r['seed'],r['day']] = dict(r,checkpoint_first_win_pct=100*mean([int(x['first_win']) for x in history]) if history else None,checkpoint_retries=sum(x['retries'] for x in history))
    seeds = sorted({r['seed'] for r in rows})
    paired = []
    lines = ['| 시드 | DAY | 쉬움: 초 / 피해% / 누적 첫승% / 누적 재도전 | 보통 | 어려움 | 어려움의 시간 차이% |',
             '|---:|---:|---|---|---|---:|']
    for seed in seeds:
        for day in [10,20,30]:
            values = []
            for level in ['easy','normal','hard']:
                r = index.get((level,seed,day))
                values.append('미도달' if not r else f"{r['duration']:.2f} / "+('승리 없음' if r['winning_hp_pct'] is None else f"{100-r['winning_hp_pct']:.2f}")+f" / {r['checkpoint_first_win_pct']:.2f} / {r['checkpoint_retries']}")
            n,h = index.get(('normal',seed,day)),index.get(('hard',seed,day))
            delta = 100*(h['duration']/n['duration']-1) if n and h and n['duration'] else None
            if n and h: paired.append((n,h))
            lines.append('| '+' | '.join([str(seed),str(day)]+values+['—' if delta is None else f'{delta:+.2f}'])+' |')
    conclusion = {}
    for label,fn in [('duration',lambda r:r['duration']),('throne_damage',lambda r:None if r['winning_hp_pct'] is None else 100-r['winning_hp_pct']),('first_win',lambda r:r['checkpoint_first_win_pct']),('retries',lambda r:r['checkpoint_retries'])]:
        valid = [(fn(n),fn(h)) for n,h in paired if fn(n) is not None and fn(h) is not None]
        n,h = mean([x[0] for x in valid]),mean([x[1] for x in valid])
        conclusion[label] = dict(pairs=len(valid),normal=n,hard=h,difference=None if n is None else h-n,percent=100*(h/n-1) if n else None)
    lines += ['','| DAY | 보통 도달 | 레벨업 | 특화 | 승급 | 합류 | 유대 단계 | 추억 | 사건 합계 |',
              '|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
    growth_table = []
    for day in range(1,31):
        cohort = [r for r in rows if r['difficulty']=='normal' and r['day']==day]
        entry = dict(day=day,reached=len(cohort),**{k:mean([r['growth_events'][k] for r in cohort]) for k in EVENT_KEYS+['total']})
        growth_table.append(entry)
        lines.append('| '+' | '.join([str(day),str(len(cohort))]+['미도달' if entry[k] is None else f'{entry[k]:.2f}' for k in EVENT_KEYS+['total']])+' |')
    gaps = []
    for seed in seeds:
        zero_days = sorted(r['day'] for r in rows if r['difficulty']=='normal' and r['seed']==seed and r['growth_events']['total']==0)
        streaks = []
        for day in zero_days:
            if streaks and streaks[-1][-1]+1==day: streaks[-1].append(day)
            else: streaks.append([day])
        longest = max(map(len,streaks),default=0)
        gaps.append(dict(seed=seed,zero_days=zero_days,longest=longest,longest_intervals=[s for s in streaks if len(s)==longest]))
    return '\n'.join(lines)+'\n',dict(difficulty_pairs=conclusion,normal_growth=growth_table,gaps=gaps)


def markdown(table):
    cols = ['mean_level','max_level','mean_bond','cumulative_exp','cumulative_gold_income','first_win_pct','winning_hp_pct','duration']
    lines = ['| 난이도 | DAY | 도달 | 평균 Lv | 최고 Lv | 평균 유대 | 누적 EXP | 누적 금화 수입 | 첫 승률 % | 승리 HP % | 전투 초 |',
             '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
    for r in table:
        values = ['미측정' if r[k] is None else f'{r[k]:.2f}' for k in cols]
        lines.append('| ' + ' | '.join([r['difficulty'],str(r['day']),str(r['reached'])]+values)+' |')
    lines += ['', '| 난이도 / 보통 대비 % | DAY | 평균 Lv | 최고 Lv | 유대 | EXP | 금화 | 첫 승률 | HP | 시간 |',
              '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
    for r in table:
        if r['difficulty'] == 'normal': continue
        values = ['—' if r['vs_normal_pct'][k] is None else f"{r['vs_normal_pct'][k]:+.2f}" for k in cols]
        lines.append('| '+' | '.join([r['difficulty'],str(r['day'])]+values)+' |')
    return '\n'.join(lines)+'\n'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--allow-incomplete', action='store_true')
    parser.add_argument('--interrupted', help='Explicit partial evidence folder; never counts as a completed campaign')
    args = parser.parse_args()
    rows, runs = [], []
    seeds = read(OUT/'suite_plan.json')['seeds'] if (OUT/'suite_plan.json').exists() else [130401,130402,130403]
    for level in ['easy','normal','hard']:
        for seed in seeds:
            folder = OUT / f'{level}_{seed}'
            if not (folder / 'run.json').exists():
                assert args.allow_incomplete, str(folder)
                continue
            run = read(folder / 'run.json')
            checks = read(folder / 'checks.json')
            if args.allow_incomplete and run['exit_code'] != 0:
                continue
            assert run['exit_code'] == 0 and run['product_unchanged'] and not run.get('owned_godot_after',run['godot_after']) and not run['stderr'].strip()
            assert not checks['failures']
            cohort = normalize(folder)
            assert [r['day'] for r in cohort] == list(range(1,len(cohort)+1))
            assert len(cohort) == 30 or cohort[-1]['final_win'] is False
            rows += cohort
            runs.append(dict(difficulty=level,seed=seed,days=len(cohort),seconds=run['seconds'],checks=checks['checks']))
    if args.interrupted:
        assert args.allow_incomplete
        folder = (OUT / args.interrupted).resolve()
        assert folder.parent == OUT.resolve()
        run, checks = read(folder/'run.json'), read(folder/'checks.json')
        assert run['exit_code'] != 0 and run['peak_godot'] > 1 and run['product_unchanged']
        assert not run['stderr'].strip() and not checks['failures']
        cohort = normalize(folder)
        assert [r['day'] for r in cohort] == list(range(1,len(cohort)+1))
        rows += cohort
        runs.append(dict(difficulty=cohort[0]['difficulty'],seed=cohort[0]['seed'],days=len(cohort),
                         seconds=run['seconds'],checks=checks['checks'],complete=False,interrupted=True))
    assert len({(r['difficulty'],r['seed'],r['day']) for r in rows}) == len(rows)
    table = summarize(rows)
    (OUT/'static_expectations.json').write_text(json.dumps(static_expectations(),indent=2),encoding='utf-8')
    (OUT/'daily.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    (OUT/'summary.json').write_text(json.dumps(table,ensure_ascii=False,indent=2),encoding='utf-8')
    (OUT/'tables.md').write_text(markdown(table),encoding='utf-8')
    extra,extra_json = comparison_tables(rows)
    (OUT/'comparison_tables.md').write_text(extra,encoding='utf-8')
    (OUT/'comparison.json').write_text(json.dumps(extra_json,indent=2),encoding='utf-8')
    with (OUT/'monsters.csv').open('w',newline='',encoding='utf-8-sig') as f:
        writer = csv.DictWriter(f, fieldnames=['difficulty','seed','day']+list(rows[0]['monsters'][0]))
        writer.writeheader()
        for r in rows:
            for m in r['monsters']: writer.writerow(dict(difficulty=r['difficulty'],seed=r['seed'],day=r['day'],**m))
    audit = dict(runs=runs,days=len(rows),monsters=sum(len(r['monsters']) for r in rows),
                 unattributed=[(r['difficulty'],r['seed'],r['day'],m['id'],m['unattributed_exp']) for r in rows for m in r['monsters'] if m['unattributed_exp']])
    (OUT/'audit.json').write_text(json.dumps(audit,indent=2),encoding='utf-8')
    print(json.dumps(audit,indent=2))
    return int(bool(audit['unattributed']))


if __name__ == '__main__':
    raise SystemExit(main())
