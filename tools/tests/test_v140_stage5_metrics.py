import sys
from pathlib import Path
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from summarize_v140_stage5 import project,aggregate,adjacent,hard_daily,read,ROOT,verify_label_parent_widening

def attempt(win,level=3):
    return dict(win=win,duration=10,combat_end_hp=100,combat_max_hp=200,
                post_battle={'roster':{'slime':{'level':level}}})

class MetricsTest(unittest.TestCase):
    def test_only_label_parent_type_widening_is_equivalent(self):
        before=b'func label(parent: Control, content: String) -> void:\n\tparent.add_child(Label.new())\n'
        after=before.replace(b'parent: Control',b'parent: Node')
        old,new=verify_label_parent_widening(before,after)
        self.assertNotEqual(old,new)

    def test_label_body_changes_or_other_type_changes_are_rejected(self):
        before=b'func label(parent: Control, content: String) -> void:\n\tparent.add_child(Label.new())\n'
        after=before.replace(b'parent: Control',b'parent: Node')
        for invalid in [after+b'# unrelated change\n',after.replace(b'Label.new()',b'Button.new()'),before.replace(b'parent: Control',b'parent: CanvasLayer')]:
            with self.assertRaises(AssertionError): verify_label_parent_widening(before,invalid)

    def test_daily_wall_does_not_round_two_of_three_up_to_seventy_percent(self):
        runs=[]
        for seed,win in [(130401,True),(130402,True),(130403,False)]:
            row=dict(attempt(win),day=1,seed=seed,difficulty='hard')
            runs.append(project([row],3))
        self.assertEqual(hard_daily(runs)[0],dict(day=1,reached=3,won=2,passed=False))

    def test_recorded_baseline_metrics_are_identical(self):
        folder=ROOT/'tmp/v140_baseline'
        if not (folder/'summary.json').exists(): self.skipTest('Local original baseline evidence required')
        old=read(folder/'summary.json')
        for level in ['easy','normal','hard']:
            runs=[project(read(folder/f'{level}_{seed}/days.json'),1) for seed in [130401,130402,130403]]
            actual=aggregate(runs)
            for day in [10,20,30]:
                expected=next(r for r in old if r['difficulty']==level and r['day']==day)
                self.assertAlmostEqual(actual['checkpoints'][day]['mean_level'],expected['mean_level'])
                self.assertAlmostEqual(actual['checkpoints'][day]['duration'],expected['duration'])
            end=next(r for r in old if r['difficulty']==level and r['day']==30)
            self.assertAlmostEqual(actual['first_win_pct'],end['first_win_pct'])
            self.assertAlmostEqual(actual['winning_hp_pct'],end['winning_hp_pct'])

    def test_censored_failure_does_not_borrow_tail_growth(self):
        row=dict(attempt(False),day=1,seed=130401,difficulty='hard',retry=attempt(False),
                 extra_retries=[attempt(True,8)],day_end={'roster':{'slime':{'level':9}}})
        later=dict(attempt(True,9),day=2,seed=130401,difficulty='hard')
        one=project([row,later],1); full=project([row,later],3)
        self.assertEqual((len(one),one[0]['mean_level'],one[0]['final_win']),(1,3,False))
        self.assertEqual((len(full),full[0]['mean_level'],full[0]['retries']),(2,9,2))

    def test_preparation_not_a_battle_and_missing_day_not_filled(self):
        row=dict(attempt(True),day=1,seed=130401,difficulty='easy')
        prep=dict(day=29,seed=130401,difficulty='easy',preparation_only=True,
                  post_battle={'roster':{'slime':{'level':7}}})
        result=aggregate([project([row,prep],1)])
        self.assertEqual(result['battle_count'],1)
        self.assertEqual(result['winning_hp_pct'],50)
        self.assertIsNone(result['checkpoints'][30]['mean_level'])
        self.assertEqual(result['checkpoints'][30]['reached'],0)

    def test_hp_and_last_attempt_duration_use_victory_not_settlement(self):
        row=dict(attempt(False),day=30,seed=130401,difficulty='normal',retry=attempt(True))
        row['retry']['duration']=25; row['retry']['combat_end_hp']=80
        row['settled_hp']=200
        result=aggregate([project([row],1)])
        self.assertEqual(result['first_win_pct'],0)
        self.assertEqual(result['winning_hp_pct'],40)
        self.assertEqual(result['checkpoints'][30]['duration'],25)
        self.assertEqual(result['completed'],1)

    def test_zero_damage_denominator_is_not_a_fake_pass(self):
        runs=[]
        for difficulty in ['easy','normal','hard']:
            row=dict(attempt(True),day=10,seed=130401,difficulty=difficulty)
            row['combat_end_hp']=200
            runs.append(project([row],1))
        pairs=adjacent(runs)
        self.assertIsNone(pairs[0]['damage_pct'])
        self.assertFalse(pairs[0]['passed'])

    def test_difference_keeps_direction_but_uses_magnitude(self):
        runs=[]
        for difficulty,seconds,hp in [('easy',6,180),('normal',10,100),('hard',7,50)]:
            row=dict(attempt(True),day=10,seed=130401,difficulty=difficulty)
            row.update(duration=seconds,combat_end_hp=hp)
            runs.append(project([row],1))
        pair=next(p for p in adjacent(runs) if p['pair']=='normal→hard' and p['day']==10)
        self.assertEqual(pair['time_pct'],-30)
        self.assertEqual(pair['damage_pct'],50)
        self.assertTrue(pair['passed'])

if __name__=='__main__': unittest.main()
