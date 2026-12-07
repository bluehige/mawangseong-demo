import sys,unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from summarize_v140_stage5 import project
from summarize_v140_stage5_round3 import evaluate


def fixture():
    runs=[]
    for difficulty,hp in [('easy',100),('normal',80),('hard',40)]:
        for seed in [130401,130402,130403]:
            rows=[]
            for day in range(1,31):
                row=dict(day=day,seed=seed,difficulty=difficulty,win=True,duration=100,
                    combat_end_hp=hp,combat_max_hp=100,post_battle={'roster':{'slime':{'level':12}}})
                if day==29:row['preparation_only']=True
                rows.append(row)
            runs.append(project(rows,3))
    return runs


class RoundThreeTest(unittest.TestCase):
    def test_advisory_ranges_do_not_reject_mandatory_pass(self):
        result=evaluate(fixture())
        self.assertTrue(result['mandatory_pass'])
        self.assertTrue(any(not r['in_range'] for r in result['targets']))
        self.assertNotIn('adjacent',str([r['id'] for r in result['mandatory']]))

    def test_time_boundaries_are_inclusive(self):
        runs=fixture()
        for run in runs:
            if run[0]['difficulty']=='normal':
                for row in run:
                    row['duration']=120;row['attempts']=[dict(win=False,duration=150),dict(win=True,duration=120)] if row['battle'] else []
        self.assertTrue(evaluate(runs)['mandatory_pass'])
        runs[3][0]['attempts'][0]['duration']=150.01
        self.assertFalse(evaluate(runs)['mandatory_pass'])

    def test_mean_over120_fails_even_when_every_attempt_below150(self):
        runs=fixture();runs[3][0]['duration']=140;runs[4][0]['duration']=140
        self.assertFalse(evaluate(runs)['mandatory_pass'])

    def test_missing_normal_seed_is_not_filled(self):
        runs=fixture();runs[3]=runs[3][:-1]
        result=evaluate(runs)
        self.assertFalse(result['mandatory_pass'])
        self.assertFalse(result['normal_days'][-1]['passed'])

    def test_hard_two_of_three_day_wins_are_not_enough(self):
        runs=fixture();runs[-1][-1]['final_win']=False
        self.assertFalse(evaluate(runs)['mandatory_pass'])

    def test_failed_wall_is_not_a_successful_multiple_retry_day(self):
        runs=fixture();runs[6]=runs[6][:1]
        runs[6][0].update(first_win=False,final_win=False,retries=3,
            attempts=[dict(win=False,duration=100) for _ in range(4)])
        runs[7][1].update(first_win=False,retries=2,
            attempts=[dict(win=False,duration=100),dict(win=False,duration=100),dict(win=True,duration=100)])
        result=evaluate(runs)
        hard={r['seed']:r for r in result['campaigns'] if r['difficulty']=='hard'}
        self.assertEqual(hard[130401]['multiple_retry_days'],[])
        self.assertEqual(hard[130402]['multiple_retry_days'],[2])
        self.assertFalse(result['mandatory_pass'])

    def test_unfinished_and_hp_order_are_mandatory(self):
        runs=fixture();runs[-1][0]['attempts'][0]['timeout']=True
        self.assertFalse(evaluate(runs)['mandatory_pass'])
        runs=fixture()
        for run in runs:
            if run[0]['difficulty']=='hard':
                for row in run:row['winning_hp_pct']=90
        self.assertFalse(evaluate(runs)['mandatory_pass'])

if __name__=='__main__':unittest.main()
