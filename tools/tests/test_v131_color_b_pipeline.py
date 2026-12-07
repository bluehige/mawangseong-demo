"""Adversarial gate checks: reject drift/noise and preserve fallback pixels."""
import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v131_color_b_pipeline import inspect_frame


class ArtGateTest(unittest.TestCase):
    def setUp(self):
        pixels = np.zeros((100, 100, 4), dtype=np.uint8)
        pixels[20:80, 30:70] = [120, 80, 40, 255]
        self.original = Image.fromarray(pixels)

    def test_native_color_only_edit_passes(self):
        pixels = np.array(self.original)
        pixels[20:80, 30:70, :3] = [75, 82, 68]
        self.assertTrue(inspect_frame(self.original, Image.fromarray(pixels))['passed'])

    def test_existing_translucent_effect_is_not_new_outer_noise(self):
        pixels = np.array(self.original)
        pixels[1:6, 1:6] = [80, 80, 80, 10]
        reference = Image.fromarray(pixels)
        self.assertTrue(inspect_frame(reference, reference)['passed'])

    def test_foot_shift_rejected_without_registration(self):
        shifted = Image.new('RGBA', (100, 100))
        shifted.paste(self.original, (0, 4))
        result = inspect_frame(self.original, shifted)
        self.assertFalse(result['passed'])
        self.assertIn('foot_baseline', result['reasons'])

    def test_nonzero_stray_alpha_cannot_move_anchors(self):
        pixels = np.array(self.original)
        pixels[1:6, 1:6] = [80, 80, 80, 1]
        result = inspect_frame(self.original, Image.fromarray(pixels))
        self.assertEqual(result['iou'], 1)
        self.assertIn('used_rect_anchor', result['reasons'])
        self.assertIn('outer_alpha_noise', result['reasons'])

    def test_enlarged_body_rejected(self):
        pixels = np.array(self.original)
        pixels[15:80, 25:75] = [80, 80, 80, 255]
        result = inspect_frame(self.original, Image.fromarray(pixels))
        self.assertIn('height', result['reasons'])
        self.assertIn('silhouette_iou', result['reasons'])

    def test_opaque_background_rejected(self):
        candidate = self.original.convert('RGB').convert('RGBA')
        self.assertFalse(inspect_frame(self.original, candidate)['passed'])

    def test_wrong_size_or_missing_alpha_rejected(self):
        self.assertFalse(inspect_frame(self.original, self.original.resize((99, 100)))['passed'])
        self.assertFalse(inspect_frame(self.original, self.original.convert('RGB'))['passed'])


if __name__ == '__main__':
    unittest.main()
