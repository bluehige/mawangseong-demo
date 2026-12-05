import sys
import os
from pathlib import Path
import unittest
import time
import json
from contextlib import ExitStack
from unittest.mock import patch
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

class CapacityTest(unittest.TestCase):
    """No real engine/process is started or stopped in these ownership checks."""
    def fixture(self):
        folder=ROOT/os.environ.get('MAWANG_QA_OUTPUT','tmp/v140_stage5c')/'capacity_unit'/str(time.time_ns())
        (folder/'data').mkdir(parents=True)
        (folder/'tmp').mkdir()
        (folder/'data/difficulty.json').write_text('{}',encoding='utf-8')
        (folder/'tools/tests').mkdir(parents=True)
        for name in ['V130RB04Campaign','V140Baseline','V140Stage5Campaign',
                     'V130RB04FastController','V130RB04FastUnit','V140Stage5Probe',
                     'V140Stage45BBattleProbe','V140Stage4BattleProbe','V140Stage1BattleProbe']:
            (folder/'tools/tests'/f'{name}.gd').write_text('# mock input',encoding='utf-8')
        wrapper=folder/'godot.cmd'
        wrapper.write_text('"C:/mock/Godot.exe"',encoding='utf-8')
        return folder,wrapper

    def drivers(self):
        import run_v140_stage1
        import run_v140_stage5
        return [run_v140_stage1,run_v140_stage5]

    def test_capacity_rise_stops_only_the_owned_process(self):
        class OwnProcess:
            returncode=None
            kills=0
            polls=0
            def poll(self):
                self.polls+=1
                if self.polls>2 and self.returncode is None: self.returncode=0
                return self.returncode
            # A child that finishes during the capacity check can still exit zero.
            def kill(self): self.kills+=1; self.returncode=0
            def wait(self,timeout=None): return self.returncode
        for driver in self.drivers():
            with self.subTest(driver=driver.__name__):
                folder,wrapper=self.fixture(); process=OwnProcess(); calls=[0]
                before=2 if driver.__name__=='run_v140_stage1' else 1
                def engines():
                    calls[0]+=1
                    return [None]*(2 if calls[0]<=before else 4)
                with ExitStack() as stack:
                    stack.enter_context(patch.object(driver,'ROOT',folder))
                    stack.enter_context(patch.object(driver,'OUT',folder/'out'))
                    stack.enter_context(patch.object(driver,'owned',return_value=[]))
                    stack.enter_context(patch.object(driver,'engines',side_effect=engines))
                    stack.enter_context(patch.object(driver.shutil,'which',return_value=str(wrapper)))
                    stack.enter_context(patch.object(driver.subprocess,'check_output',return_value=b'data/difficulty.json\0'))
                    stack.enter_context(patch.object(driver.subprocess,'Popen',return_value=process))
                    code=driver.run('V140Stage1Test') if before==2 else driver.run('V140Stage5Campaign','mock',[])
                result=json.loads(next((folder/'out').rglob('run.json')).read_text(encoding='utf-8'))
                self.assertEqual((code,process.kills,result['capacity_overflow'],result['owned_after']),(1,1,True,0))

    def test_full_capacity_times_out_without_launching(self):
        for driver in self.drivers():
            with self.subTest(driver=driver.__name__):
                folder,wrapper=self.fixture()
                with ExitStack() as stack:
                    stack.enter_context(patch.object(driver,'ROOT',folder))
                    stack.enter_context(patch.object(driver,'OUT',folder/'out'))
                    stack.enter_context(patch.object(driver,'owned',return_value=[]))
                    stack.enter_context(patch.object(driver,'engines',return_value=[None]*3))
                    stack.enter_context(patch.object(driver.shutil,'which',return_value=str(wrapper)))
                    stack.enter_context(patch.object(driver.subprocess,'check_output',return_value=b'data/difficulty.json\0'))
                    launch=stack.enter_context(patch.object(driver.subprocess,'Popen'))
                    stack.enter_context(patch.object(driver.time,'monotonic',side_effect=[0,3601]))
                    with self.assertRaises(TimeoutError):
                        driver.run('V140Stage1Test') if driver.__name__=='run_v140_stage1' else driver.run('V140Stage5Campaign','mock',[])
                    launch.assert_not_called()

    def test_extended_capacity_wait_keeps_sixty_second_interval(self):
        for driver in self.drivers():
            with self.subTest(driver=driver.__name__):
                folder,wrapper=self.fixture()
                with ExitStack() as stack:
                    stack.enter_context(patch.object(driver,'ROOT',folder))
                    stack.enter_context(patch.object(driver,'OUT',folder/'out'))
                    stack.enter_context(patch.object(driver,'owned',return_value=[]))
                    stack.enter_context(patch.object(driver,'engines',return_value=[None]*3))
                    stack.enter_context(patch.object(driver.shutil,'which',return_value=str(wrapper)))
                    stack.enter_context(patch.object(driver.subprocess,'check_output',return_value=b'data/difficulty.json\0'))
                    stack.enter_context(patch.object(driver.time,'monotonic',side_effect=[0,3601,10801]))
                    sleep=stack.enter_context(patch.object(driver.time,'sleep'))
                    launch=stack.enter_context(patch.object(driver.subprocess,'Popen'))
                    with self.assertRaisesRegex(TimeoutError,'180 minutes'):
                        if driver.__name__=='run_v140_stage1':driver.run('V140Stage1Test',wait_minutes=180)
                        else:driver.run('V140Stage5Campaign','extended',[],wait_minutes=180)
                    sleep.assert_called_once_with(60)
                    launch.assert_not_called()

    def test_prelaunch_capacity_wait_is_not_execution_time(self):
        import run_v140_stage1 as driver
        class OwnProcess:
            returncode=0
            kills=0
            polls=0
            def poll(self):
                self.polls+=1
                return None if self.polls==1 else 0
            def kill(self):self.kills+=1
            def wait(self,timeout=None):return 0
        folder,wrapper=self.fixture();process=OwnProcess()
        with ExitStack() as stack:
            stack.enter_context(patch.object(driver,'ROOT',folder))
            stack.enter_context(patch.object(driver,'OUT',folder/'out'))
            stack.enter_context(patch.object(driver,'owned',return_value=[]))
            stack.enter_context(patch.object(driver,'engines',side_effect=[[],[None]*3,[],[None]]))
            stack.enter_context(patch.object(driver.shutil,'which',return_value=str(wrapper)))
            stack.enter_context(patch.object(driver.subprocess,'Popen',return_value=process))
            stack.enter_context(patch.object(driver.time,'monotonic',side_effect=[0,10,3610,3670,3671,3672]))
            stack.enter_context(patch.object(driver.time,'sleep'))
            code=driver.run('V140Stage1Test',wait_minutes=180)
        result=json.loads(next((folder/'out').rglob('run.json')).read_text(encoding='utf-8'))
        self.assertEqual((code,process.kills,result['seconds']),(0,0,2))

if __name__=='__main__': unittest.main()
