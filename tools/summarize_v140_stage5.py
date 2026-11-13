"""Same 0182 metric definitions, with a separate hard three-retry view."""
import argparse
import json
import hashlib
import subprocess
import os
from pathlib import Path
from statistics import mean

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/os.environ.get('MAWANG_QA_OUTPUT','tmp/v140_stage5')
LEVELS=['easy','normal','hard']
SEEDS=[130401,130402,130403]

def read(path): return json.loads(Path(path).read_text(encoding='utf-8'))
def average(values): return mean(values) if values else None

def verify_label_parent_widening(before, after):
    """Accept only a type annotation widening; never a function body change."""
    old=b'func label(parent: Control, content: String'
    new=b'func label(parent: Node, content: String'
    assert before.count(old)==1 and after==before.replace(old,new,1), 'Not a label-parent-only correction'
    return hashlib.sha256(before).hexdigest(),hashlib.sha256(after).hexdigest()

def input_equivalence(folder):
    path=folder/'input_equivalence.json'
    if not path.exists(): return None
    proof=read(path)
    assert proof['kind']=='label_parent_widening'
    target='scripts/ui/StartFlow.gd'
    before=subprocess.check_output(['git','show',proof['before_commit']+':'+target],cwd=ROOT)
    after=subprocess.check_output(['git','show',proof['after_commit']+':'+target],cwd=ROOT)
    verify_label_parent_widening(before,after)
    assert proof['working_line_endings']=='CRLF' and b'\r' not in before+after
    old,new=[hashlib.sha256(data.replace(b'\n',b'\r\n')).hexdigest() for data in [before,after]]
    assert proof['before_sha256']==old and proof['after_sha256']==new
    assert set(proof['old_labels'])=={folder.name+'/easy_130401',folder.name+'/normal_130401'}
    return dict(proof,path=target)

def comparable_inputs(item, inputs, proof):
    if proof is None: return inputs
    result=inputs.copy(); value=result[proof['path']]
    expected=proof['before_sha256'] if item['label'] in proof['old_labels'] else proof['after_sha256']
    assert value==expected, 'Unexpected UI source version'
    if item['label'] in proof['old_labels']: assert item['difficulty'] in ['easy','normal']
    result[proof['path']]=proof['after_sha256']
    return result

def attempts(row):
    if row.get('preparation_only'): return []
    return [row]+([row['retry']] if 'retry' in row else [])+row.get('extra_retries',[])

def project(raw, cap):
    """Censor at the first lost day, never borrow a later extended-run roster."""
    result=[]
    for row in raw:
        actual=attempts(row)
        selected=actual[:cap+1]
        final=selected[-1] if selected else row
        censored=len(selected)<len(actual)
        end=final['post_battle'] if censored else row.get('day_end',final['post_battle'])
        roster=end['roster']
        won=bool(final.get('win')) if actual else None
        result.append(dict(day=int(row['day']),seed=int(row['seed']),difficulty=raw[0]['difficulty'],
                           battle=bool(actual),first_win=bool(row.get('win')) if actual else None,
                           final_win=won,retries=max(0,len(selected)-1),duration=final.get('duration') if actual else None,
                           winning_hp_pct=100*final['combat_end_hp']/final['combat_max_hp'] if won else None,
                           mean_level=average([int(m['level']) for m in roster.values()]),roster=roster,
                           contributions=final.get('contributions',{}),
                           attempts=[{k:a.get(k) for k in ['win','duration','combat_end_hp','combat_max_hp','timeout','error']} for a in selected]))
        if actual and not won: break
    return result

def aggregate(runs):
    rows=[r for run in runs for r in run]
    battles=[r for r in rows if r['battle']]
    completed=[run for run in runs if run[-1]['day']==30 and run[-1]['final_win']]
    checkpoints={}
    for day in [10,20,30]:
        cohort=[r for r in rows if r['day']==day]
        history=[r for r in battles if r['day']<=day]
        checkpoints[day]=dict(reached=len(cohort),mean_level=average([r['mean_level'] for r in cohort]),
                              duration=average([r['duration'] for r in history]) if cohort else None)
    return dict(first_win_pct=100*average([int(r['first_win']) for r in battles]) if battles else None,
                winning_hp_pct=average([r['winning_hp_pct'] for r in battles if r['final_win']]),
                completed=len(completed),no_retry_completed=sum(all(r['first_win'] for r in run if r['battle']) for run in completed),
                battle_count=len(battles),retries=sum(r['retries'] for r in battles),
                checkpoints=checkpoints,wall_days=[{'seed':r['seed'],'day':r['day'],'attempts':len(r['attempts'])} for r in battles if not r['final_win']])

def adjacent(runs):
    index={(r['difficulty'],r['seed'],r['day']):r for run in runs for r in run}
    rows=[]
    for seed in SEEDS:
        for day in [10,20,30]:
            for easier,harder in [('easy','normal'),('normal','hard')]:
                a,b=index.get((easier,seed,day)),index.get((harder,seed,day))
                row=dict(seed=seed,day=day,pair=easier+'→'+harder)
                if not a or not b or not a['final_win'] or not b['final_win']:
                    row.update(time_pct=None,damage_pct=None,passed=False,reason='not reached or no victory')
                else:
                    # Same baseline normalization: easy and hard relative to normal.
                    n=b if easier=='easy' else a
                    time=100*((b['duration']-a['duration'])/n['duration']) if n['duration'] else None
                    damage_a=100-a['winning_hp_pct']; damage_b=100-b['winning_hp_pct']
                    normal_damage=100-n['winning_hp_pct']
                    damage=100*(damage_b-damage_a)/normal_damage if normal_damage else None
                    row.update(time_pct=time,damage_pct=damage,passed=time is not None and abs(time)>=20 and damage is not None and abs(damage)>=20,
                               easier_seconds=a['duration'],harder_seconds=b['duration'],easier_damage=damage_a,harder_damage=damage_b,
                               reason='zero normal damage denominator' if normal_damage==0 else '')
                rows.append(row)
    return rows

def hard_daily(runs):
    rows=[r for run in runs if run[0]['difficulty']=='hard' for r in run if r['battle']]
    return [dict(day=day,reached=sum(r['day']==day for r in rows),
                 won=sum(r['day']==day and r['final_win'] for r in rows),
                 passed=sum(r['day']==day and r['final_win'] for r in rows)==3)
            for day in range(1,31) if day!=29]

def judge(levels,pairs,daily):
    unmet=[]
    def require(ok,name,value):
        if not ok: unmet.append(dict(criterion=name,actual=value))
    e,n,h=[levels[x] for x in LEVELS]
    require(e['first_win_pct']==100,'easy first wins 100%',e['first_win_pct'])
    require(e['winning_hp_pct'] is not None and e['winning_hp_pct']>=90,'easy winning HP >=90%',e['winning_hp_pct'])
    require(e['no_retry_completed']==3,'easy no-retry clears 3/3',e['no_retry_completed'])
    require(e['checkpoints'][30]['mean_level'] is not None and e['checkpoints'][30]['mean_level']>=11,'easy DAY30 Lv >=11',e['checkpoints'][30]['mean_level'])
    require(n['first_win_pct'] is not None and 90<=n['first_win_pct']<=95,'normal first wins 90..95%',n['first_win_pct'])
    require(n['winning_hp_pct'] is not None and 60<=n['winning_hp_pct']<=80,'normal winning HP 60..80%',n['winning_hp_pct'])
    require(n['completed']==3,'normal clears 3/3',n['completed'])
    require(n['checkpoints'][30]['mean_level'] is not None and n['checkpoints'][30]['mean_level']>=9.6,'normal DAY30 Lv >=9.6',n['checkpoints'][30]['mean_level'])
    require(h['first_win_pct'] is not None and 60<=h['first_win_pct']<=75,'hard first wins 60..75%',h['first_win_pct'])
    require(h['winning_hp_pct'] is not None and 30<=h['winning_hp_pct']<=50,'hard winning HP 30..50%',h['winning_hp_pct'])
    require(h['no_retry_completed']<=1,'hard no-retry clears 0..1/3',h['no_retry_completed'])
    require(h['completed']>=2,'hard with-three-retry clears >=2/3',h['completed'])
    require(all(r['passed'] for r in daily),'hard every combat day clears within three retries in >=70% of three seeds (3/3)',[r for r in daily if not r['passed']])
    nl=n['checkpoints'][30]['mean_level']; hl=h['checkpoints'][30]['mean_level']
    require(nl is not None and hl is not None and abs(nl-hl)<=1,'hard Lv within one of normal',dict(normal=nl,hard=hl))
    failed=[r for r in pairs if not r['passed']]
    require(not failed,'all 18 adjacent checkpoints: time and damage >=20%',failed)
    return unmet

def summarize(label):
    folder=OUT/label
    equivalence=input_equivalence(folder)
    suite=read(folder/'suite.json')
    assert len(suite)==9 and {(r['difficulty'],r['seed']) for r in suite}=={(d,s) for d in LEVELS for s in SEEDS}
    cap1=[]; full=[]; audit=[]; frozen_inputs=None
    for item in suite:
        source=OUT/item['label']; raw=read(source/'days.json'); run=read(source/'run.json'); checks=read(source/'checks.json')
        assert run['exit_code']==0 and run['inputs_unchanged'] and not run['owned_after'] and not run['stderr'] and not checks['failures']
        assert run['peak_godot']<=3 and not run.get('capacity_overflow',False), 'Exclude campaigns that exceeded PC Godot capacity'
        inputs=comparable_inputs(item,run['inputs'],equivalence)
        if frozen_inputs is None: frozen_inputs=inputs
        assert inputs==frozen_inputs, 'All nine campaigns must use the same code and data except a proven label-parent annotation widening'
        assert [r['day'] for r in raw]==list(range(1,raw[-1]['day']+1))
        assert all(not a.get('error') and not a.get('timeout') for r in raw for a in attempts(r))
        one=project(raw,1); extended=project(raw,3)
        assert raw[-1]['day']==30 or (not extended[-1]['final_win'] and len(attempts(raw[-1]))==(4 if item['difficulty']=='hard' else 2))
        cap1.append(one); full.append(extended)
        audit.append(dict(**item,days=len(raw),checks=checks['checks'],seconds=run['seconds'],last_day=raw[-1]['day']))
    bylevel={d:aggregate([r for r in full if r[0]['difficulty']==d]) for d in LEVELS}
    capped={d:aggregate([r for r in cap1 if r[0]['difficulty']==d]) for d in LEVELS}
    pairs=adjacent(full)
    daily=hard_daily(full)
    result=dict(levels=bylevel,baseline_rule_levels=capped,adjacent=pairs,hard_daily=daily,input_equivalence=equivalence,
                unmet=judge(bylevel,pairs,daily),runs=audit,
                easy_minus_normal_level=(bylevel['easy']['checkpoints'][30]['mean_level']-bylevel['normal']['checkpoints'][30]['mean_level'])
                if bylevel['easy']['checkpoints'][30]['mean_level'] is not None and bylevel['normal']['checkpoints'][30]['mean_level'] is not None else None)
    (folder/'summary.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
    (folder/'daily.json').write_text(json.dumps([r for run in full for r in run],ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps(result,ensure_ascii=True),flush=True)
    return result

if __name__=='__main__':
    parser=argparse.ArgumentParser(); parser.add_argument('label'); options=parser.parse_args()
    summarize(options.label)
