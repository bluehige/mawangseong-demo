import importlib.util
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location('stage5g', Path(__file__).resolve().parents[1]/'summarize_v140_stage5g.py')
metrics = importlib.util.module_from_spec(spec)
spec.loader.exec_module(metrics)


def row(day, deployed=10, hungry=False):
    return dict(day=day, win=True, hp=50, max_hp=100,
                assignments={str(i):{} for i in range(deployed)},
                settlement={'food_ledger':{'hungry':['slime'] if hungry else [],'income':15,'due':deployed,'after':5}},
                wallet_before={'gold':100,'mana':80,'food':5},wallet_after={'gold':100,'mana':80,'food':5},
                entry={'layout':{'buildings':[{'id':'barracks','kind':'barracks','level':2,'fixed':False}]}},
                day_end={'wallet':{'gold':100,'mana':80,'food':5}})


class MetricsTest(unittest.TestCase):
    def test_incomplete_is_not_a_pass(self):
        r=metrics.summarize_campaign([row(1)], [row(1)])
        self.assertFalse(r['complete'])

    def test_hunger_streak_and_ratio(self):
        rows=[row(i,7,True) for i in range(20,24)]
        r=metrics.summarize_campaign(rows, [row(i) for i in range(20,24)])
        self.assertEqual(r['max_hungry_streak'],4)
        self.assertEqual(r['deployment_shortfalls'],[20,21,22,23])

    def test_seventy_five_percent_is_allowed(self):
        r=metrics.summarize_campaign([row(20,9)], [row(20,12)])
        self.assertEqual(r['deployment_shortfalls'],[])

    def test_preparation_is_not_a_thirtieth_combat(self):
        rows=[row(i) if i!=29 else {'day':29,'preparation_only':True} for i in range(1,31)]
        r=metrics.summarize_campaign(rows,rows)
        self.assertTrue(r['complete'])
        self.assertIsNone(r['daily'][28]['deployed'])

    def test_retry_and_entry_facility_sources(self):
        a=row(20);a['win']=False;a['hp']=0;a['retry']=row(20)
        a['post_battle']={'layout':{}}
        r=metrics.summarize_campaign([a],[row(20)])
        self.assertEqual(r['retries'],1)
        self.assertEqual(r['first_win_pct'],0)
        self.assertEqual(r['win_throne_pct'],50)
        self.assertEqual(r['daily'][0]['facilities'][0]['level'],2)

    def test_timeout_cannot_be_counted_as_completion(self):
        rows=[row(i) for i in range(1,31) if i!=29]
        rows[5]['timeout']=True
        self.assertFalse(metrics.summarize_campaign(rows,rows)['complete'])

    def test_difficulty_order_uses_both_metrics(self):
        easy={'first_win_pct':100,'win_throne_pct':100}
        normal={'first_win_pct':100,'win_throne_pct':92}
        self.assertTrue(metrics.ordered_difficulties(easy,normal,{'first_win_pct':60,'win_throne_pct':60}))
        self.assertFalse(metrics.ordered_difficulties(easy,normal,{'first_win_pct':60,'win_throne_pct':95}))

    def test_missing_resource_evidence_is_reported(self):
        a=row(20);a.pop('wallet_after');a.pop('settlement')
        r=metrics.summarize_campaign([a],[row(20)])
        self.assertEqual({x['field'] for x in r['missing_observations']},{'attempt wallet','food ledger / normal deployment'})


if __name__=='__main__':unittest.main()
