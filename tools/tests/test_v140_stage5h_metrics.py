import copy
import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from summarize_v140_stage5h import definition_errors, observation_errors, target_pass


class ConfirmationGatesTest(unittest.TestCase):
    def setUp(self):
        self.reference = json.loads((Path(__file__).resolve().parents[2]/'data/difficulty.json').read_text(encoding='utf-8'))
        self.candidate = copy.deepcopy(self.reference)
        self.candidate['levels']['hard']['resources'].update(food_income=.75, facility_cost=1.3)

    def test_optional_resource_pressure_keeps_easy_normal(self):
        self.assertEqual(definition_errors(self.candidate, self.reference), [])
        self.candidate['levels']['normal']['scales']['hp'] += .01
        self.assertIn('normal definition changed', definition_errors(self.candidate, self.reference))

    def test_later_date_override_cannot_exceed_reference(self):
        self.candidate['levels']['hard']['date_ranges'].append({'from_day':17,'to_day':17,'scales':{'hp':99}})
        self.assertIn('DAY17 hp exceeds 0190e', definition_errors(self.candidate, self.reference))

    def test_shorter_interval_cannot_hide_behind_lower_hp(self):
        self.candidate['levels']['hard']['date_ranges'].append({'from_day':20,'to_day':20,'scales':{'hp':.1,'interval':.01}})
        self.assertIn('DAY20 interval faster than 0190e', definition_errors(self.candidate, self.reference))

    def test_resource_bounds(self):
        self.candidate['levels']['hard']['resources'].update(food_income=.71, facility_cost=1.31)
        self.assertEqual(len(definition_errors(self.candidate, self.reference)), 2)

    def test_fourth_retry_is_rejected_even_if_it_wins(self):
        row = {'day':1,'wallet_before':{'mana':5},'entry':{'layout':{'buildings':[{}]}},
               'retry':{'wallet_before':{'mana':5}},
               'extra_retries':[{'wallet_before':{'mana':5}} for _ in range(3)]}
        self.assertIn('DAY1 exceeded 3 retries', observation_errors([row]))

    def test_missing_observation_and_duplicate_day_are_rejected(self):
        errors = observation_errors([{'day':1}, {'day':1}])
        self.assertTrue(any('exactly once' in error for error in errors))
        self.assertTrue(any('entry mana' in error for error in errors))
        self.assertTrue(any('facility observation' in error for error in errors))

    def test_broadened_target_boundaries(self):
        self.assertTrue(target_pass(60, [5, 25, 10]))
        self.assertTrue(target_pass(80, [5, 25, 10]))
        self.assertFalse(target_pass(80.01, [5, 25, 10]))
        self.assertFalse(target_pass(75, [4, 25, 10]))


if __name__ == '__main__':
    unittest.main()
