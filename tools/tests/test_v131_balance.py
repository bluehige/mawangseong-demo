"""Regression cases for daily-vs-carried HP and settlement upgrades."""
import sys
from pathlib import Path
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from run_v131_balance import hp_metrics, CURVE_DAYS


class HPMetricsTest(unittest.TestCase):
    def row(self, **changes):
        value = dict(hp_start=1404, combat_end_hp=1404, combat_max_hp=1500,
                     max_hp_start=1500, settled_hp=1404, settled_max_hp=1500)
        value.update(changes)
        return value

    def test_repeated_remaining_hp_is_not_repeated_daily_damage(self):
        result = hp_metrics(self.row())
        self.assertEqual(result['remaining_pct'], 93.6)
        self.assertEqual(result['daily_damage_pct'], 0)
        self.assertEqual(result['daily_equivalent_pct'], 100)

    def test_only_actual_daily_damage_is_counted(self):
        result = hp_metrics(self.row(combat_end_hp=1254))
        self.assertEqual(result['damage'], 150)
        self.assertEqual(result['daily_damage_pct'], 10)
        self.assertEqual(result['remaining_pct'], 83.6)

    def test_post_battle_upgrade_does_not_rewrite_combat_hp(self):
        result = hp_metrics(self.row(settled_hp=1704, settled_max_hp=1800))
        self.assertEqual(result['end_hp'], 1404)
        self.assertEqual(result['remaining_pct'], 93.6)
        self.assertEqual(result['damage'], 0)

    def test_loss_is_zero_remaining_and_actual_remaining_damage(self):
        result = hp_metrics(self.row(combat_end_hp=0, settled_hp=0))
        self.assertEqual(result['remaining_pct'], 0)
        self.assertEqual(result['damage'], 1404)

    def test_unexplained_mid_battle_upgrade_is_rejected(self):
        with self.assertRaises(AssertionError):
            hp_metrics(self.row(combat_max_hp=1800))

    def test_reference_dates_are_exactly_the_previous_27_failures(self):
        self.assertEqual(len(set(CURVE_DAYS)), 27)
        self.assertNotIn(29, CURVE_DAYS)
        self.assertNotIn(3, CURVE_DAYS)
        self.assertNotIn(4, CURVE_DAYS)


if __name__ == '__main__':
    unittest.main()
