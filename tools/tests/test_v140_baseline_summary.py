"""Accounting checks: level-up EXP remains cumulative; retry rollback is not income."""
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from summarize_v140_baseline import OUT, EVENT_KEYS, comparison_tables, growth_events, killed, lifetime, normalize, summarize


class BaselineAccountingTest(unittest.TestCase):
    def test_same_seed_comparison_uses_checkpoint_and_percentage_points(self):
        base=dict(seed=130401,day=10,retries=0,first_win=True,growth_events=dict.fromkeys(EVENT_KEYS+['total'],0))
        rows=[dict(base,difficulty='easy',duration=70,winning_hp_pct=100),
              dict(base,difficulty='normal',duration=100,winning_hp_pct=80),
              dict(base,difficulty='hard',duration=110,winning_hp_pct=78),
              dict(base,difficulty='normal',day=5,duration=90,winning_hp_pct=80),
              dict(base,difficulty='hard',day=5,duration=100,winning_hp_pct=78,first_win=False,retries=1)]
        text,report=comparison_tables(rows)
        self.assertIn('110.00 / 22.00 / 50.00 / 1',text)
        self.assertAlmostEqual(report['difficulty_pairs']['duration']['percent'],10)
        self.assertAlmostEqual(report['difficulty_pairs']['throne_damage']['percent'],10)
        self.assertEqual(report['difficulty_pairs']['first_win']['difference'],-50)
        self.assertEqual(report['gaps'][0]['zero_days'],[5,10])

    def test_growth_events_include_entry_join_and_ignore_stale_preparation(self):
        old={'slime':dict(level=1,bond=0,bond_rank=0,unlocked_memory_ids=[])}
        joined=dict(level=1,bond=8,bond_rank=0,unlocked_memory_ids=[])
        entry=dict(old,kobold=joined)
        final={'slime':dict(level=3,bond=50,bond_rank=2,unlocked_memory_ids=['m1','m2'],specialization_id='guard',promotion_id='tank'),'kobold':joined}
        raw=[dict(day=1,day_start={'roster':old},entry={'roster':old},post_battle={'roster':old}),
             dict(day=2,day_start={'roster':entry},entry={'roster':entry},post_battle={'roster':final}),
             dict(day=3,preparation_only=True,day_start={'roster':final},entry={'roster':final},post_battle={'roster':final},growth_final=[{'levels_gained':99}])]
        events=growth_events(raw)
        self.assertEqual(events[1]['total'],0)
        self.assertEqual(events[2],dict(levelups=2,specializations=1,promotions=1,joins=1,bond_ranks=2,memories=2,total=9))
        self.assertEqual(events[3]['total'],0)

    def test_escaped_thief_is_not_a_kill(self):
        units = [dict(faction='enemy',down=True,hp=0)]*2
        self.assertEqual(killed(dict(units_after=units,settlement={'metrics':{'thieves_escaped':1}})),1)

    def test_unreached_checkpoint_is_not_extrapolated(self):
        table = summarize([dict(difficulty='easy', day=1, battle=True, first_win=True,
                                winning_hp_pct=100, duration=3)])
        self.assertEqual(len(table),18)
        self.assertTrue(all(r['first_win_pct'] is None and r['duration'] is None for r in table))

    def test_exp_spent_on_levelup_is_retained(self):
        self.assertEqual(lifetime({'level': 1, 'exp': 50}), lifetime({'level': 2, 'exp': 0}))
        self.assertEqual(lifetime({'level': 3, 'exp': 7}), 137)

    def test_retry_discards_failed_growth_and_wallet_rollback(self):
        monster = {'level': 1, 'exp': 17, 'bond': 3}
        start = {'day': 1, 'roster': {'slime': {'level': 1, 'exp': 0, 'bond': 0}},
                 'facility_stats': {}, 'layout': {'buildings': [], 'traps': []}}
        end = dict(start, roster={'slime': monster}, wallet={'gold': 103})
        success = dict(win=True, combat_end_hp=90, combat_max_hp=100, duration=12,
                       post_battle=end, assignments={'slime': {}}, units_after=[
                           {'id': 'slime', 'faction': 'monster', 'down': False, 'hp': 10},
                           {'id': 'explorer', 'faction': 'enemy', 'down': True, 'hp': 0}],
                       spawned=1, rewards_pending_after={'gold': 66},
                       resource_event_start=3, resource_event_end=4)
        failed = dict(success, seed=130401, difficulty='normal', day=1, win=False, retry=success,
                      day_start=start, entry=start, day_end=end,
                      resource_event_start=1, resource_event_end=3,
                      growth_final=[{'monster_id': 'slime', 'shared_exp': 6,
                                     'activity_exp': 3, 'choice_bonus_exp': 8}])
        events = [dict(day=1, screen=screen, delta={'gold': amount}) for screen,amount in
                  [('title',249),('combat',20),('combat',40),('combat',66),('result',37)]]
        OUT.mkdir(parents=True,exist_ok=True)
        with tempfile.TemporaryDirectory(dir=OUT) as tmp:
            folder = Path(tmp) / 'normal_130401'
            folder.mkdir()
            (folder/'days.json').write_text(json.dumps([failed]),encoding='utf-8')
            (folder/'resource_events.json').write_text(json.dumps(events),encoding='utf-8')
            row = normalize(folder)[0]
        self.assertEqual(row['cumulative_gold_income'], 103)
        self.assertEqual((row['first_win'],row['final_win'],row['retries']), (False,True,1))
        self.assertEqual(row['winning_hp_pct'], 90)
        self.assertEqual(row['killed'],1)
        self.assertEqual(row['monsters'][0]['unattributed_exp'],0)
        self.assertTrue(row['monsters'][0]['deployed'])


if __name__ == '__main__':
    unittest.main()
