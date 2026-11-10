"""Accounting checks: level-up EXP remains cumulative; retry rollback is not income."""
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from summarize_v140_baseline import OUT, killed, lifetime, normalize, summarize


class BaselineAccountingTest(unittest.TestCase):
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
