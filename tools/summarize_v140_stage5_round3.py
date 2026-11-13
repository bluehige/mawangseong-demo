"""0190e user criteria, separate mandatory gates from advisory target ranges."""
import argparse
import json
from statistics import mean
from summarize_v140_stage5 import (ROOT,OUT,LEVELS,SEEDS,read,attempts,project,aggregate,adjacent,hard_daily)


def evaluate(runs):
    levels={d:aggregate([r for r in runs if r[0]['difficulty']==d]) for d in LEVELS}
    gates=[]
    def require(id,passed,actual):
        gates.append(dict(id=id,passed=bool(passed),actual=actual))
    unfinished=[dict(seed=r['seed'],day=r['day'],difficulty=r['difficulty'])
                for rows in runs for r in rows for a in r['attempts']
                if a.get('timeout') or a.get('error') or a.get('duration') is None]
    require('no_unfinished_battles',not unfinished,unfinished)
    for d in LEVELS:
        require(d+'_three_clears',levels[d]['completed']==3,levels[d]['completed'])
    require('easy_three_no_retry_clears',levels['easy']['no_retry_completed']==3,levels['easy']['no_retry_completed'])
    daily=hard_daily(runs)
    require('hard_every_day_within_three_retries',all(r['passed'] for r in daily),[r for r in daily if not r['passed']])
    normal_days=[]
    for day in range(1,31):
        if day==29:continue
        rows=[r for run in runs for r in run if r['difficulty']=='normal' and r['day']==day and r['battle']]
        values=[r['duration'] for r in rows if r['duration'] is not None]
        all_attempts=[a['duration'] for r in rows for a in r['attempts'] if a.get('duration') is not None]
        value=dict(day=day,reached=len(rows),mean_last_attempt=mean(values) if values else None,
                   mean_all_attempts=mean(all_attempts) if all_attempts else None,
                   max_all_attempts=max(all_attempts) if all_attempts else None,
                   times=[dict(seed=r['seed'],duration=r['duration'],attempts=[a.get('duration') for a in r['attempts']]) for r in rows])
        value['passed']=len(values)==3 and value['mean_last_attempt']<=120+1e-7 and value['max_all_attempts']<=150+1e-7
        normal_days.append(value)
    require('normal_every_day_mean120_max150',all(r['passed'] for r in normal_days),[r for r in normal_days if not r['passed']])
    for key in ['first_win_pct','winning_hp_pct']:
        values=[levels[d][key] for d in LEVELS]
        require('ordered_'+key,all(v is not None for v in values) and all(a>=b for a,b in zip(values,values[1:])),dict(zip(LEVELS,values)))
    targets=[]
    def target(id,value,lower=None,upper=None):
        distance=None if value is None else max(0,lower-value if lower is not None else 0,value-upper if upper is not None else 0)
        targets.append(dict(id=id,actual=value,lower=lower,upper=upper,distance=distance,in_range=distance==0))
    target('easy_first_win_pct',levels['easy']['first_win_pct'],100,100)
    target('easy_day30_level',levels['easy']['checkpoints'][30]['mean_level'],11)
    target('normal_first_win_pct',levels['normal']['first_win_pct'],85,95)
    target('hard_first_win_pct',levels['hard']['first_win_pct'],50,65)
    target('hard_winning_hp_pct',levels['hard']['winning_hp_pct'],upper=50)
    campaign_rows=[]
    for run in runs:
        d=run[0]['difficulty'];seed=run[0]['seed']
        retry_count=sum(r['retries'] for r in run)
        multi=[r['day'] for r in run if r['final_win'] and r['retries']>=2]
        campaign_rows.append(dict(difficulty=d,seed=seed,retries=retry_count,multiple_retry_days=multi,last_day=run[-1]['day'],complete=run[-1]['day']==30 and run[-1]['final_win']))
        if d in ['normal','hard']:
            target(d+'_'+str(seed)+'_retries',retry_count,1 if d=='normal' else 12,4 if d=='normal' else 25)
        if d=='hard':target('hard_'+str(seed)+'_multiple_retry_days',len(multi),2)
    return dict(criteria='0190e_2026-11-13',mandatory_pass=all(r['passed'] for r in gates),mandatory=gates,targets=targets,
                target_note='Distances are exact, advisory ranges do not become mandatory gates; multiple means at least two days.',
                levels=levels,normal_days=normal_days,campaigns=campaign_rows,hard_daily=daily)


def summarize(label):
    folder=OUT/label;suite=read(folder/'suite.json')
    assert len(suite)==9 and {(r['difficulty'],r['seed']) for r in suite}=={(d,s) for d in LEVELS for s in SEEDS}
    full=[];cap1=[];frozen=None;audit=[]
    for item in suite:
        source=OUT/item['label'];raw=read(source/'days.json');run=read(source/'run.json');checks=read(source/'checks.json')
        assert run['exit_code']==0 and run['inputs_unchanged'] and not run['owned_after'] and not run['stderr'] and not checks['failures']
        assert run['peak_godot']<=3 and not run.get('capacity_overflow',False)
        if frozen is None:frozen=run['inputs']
        assert frozen==run['inputs'],'All final inputs must be identical'
        assert [r['day'] for r in raw]==list(range(1,raw[-1]['day']+1))
        assert all(r['seed']==item['seed'] and (r.get('preparation_only') or r['difficulty']==item['difficulty']) for r in raw)
        assert all(not a.get('error') and not a.get('timeout') and a.get('duration') is not None for r in raw for a in attempts(r))
        extended=project(raw,3);one=project(raw,1)
        assert raw[-1]['day']==30 or (not extended[-1]['final_win'] and len(attempts(raw[-1]))==(4 if item['difficulty']=='hard' else 2))
        full.append(extended);cap1.append(one)
        audit.append(dict(**item,last_day=raw[-1]['day'],checks=checks['checks'],seconds=run['seconds']))
    result=evaluate(full)
    result.update(baseline_rule_levels={d:aggregate([r for r in cap1 if r[0]['difficulty']==d]) for d in LEVELS},
                  adjacent_reference=adjacent(full),runs=audit)
    (folder/'round3_summary.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
    (folder/'round3_daily.json').write_text(json.dumps([r for run in full for r in run],ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps(dict(mandatory_pass=result['mandatory_pass'],failed_gates=[r for r in result['mandatory'] if not r['passed']],targets=result['targets']),ensure_ascii=True))
    return result

if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('label');options=parser.parse_args()
    summarize(options.label)
