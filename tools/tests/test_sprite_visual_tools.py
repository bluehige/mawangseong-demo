"""Synthetic arrays test measurements, never shipped as game artwork."""
import copy
import json
from pathlib import Path
import sys
import subprocess
import tempfile
import unittest
import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import sprite_sheet_qa as qa
import write_imagegen_source as source


class SpriteQATest(unittest.TestCase):
    def setUp(self):
        self.array = np.zeros((32, 64, 4), dtype=np.uint8)
        self.array[8:24, 8:24] = [32, 64, 96, 255]
        self.array[8:24, 40:56] = [32, 64, 96, 255]
        self.profile = dict(grid=dict(columns=2, rows=1, cell_size=[32, 32]), pivot=[16, 24],
                            palette=[[32, 64, 96]], animations=dict(attack=dict(frames=[0, 1], fps=10, loop=False, strike_frame=1)))

    def test_measurements(self):
        report = qa.inspect(Image.fromarray(self.array), self.profile)
        self.assertTrue(report['native_alpha']); self.assertTrue(report['has_strike_frame'])
        for row in report['frames']:
            self.assertEqual(row['height'], 16); self.assertEqual(row['foot_delta'], 0)
            self.assertEqual(row['height_spread_percent'], 0)
            self.assertEqual(row['edge_pixels'], 0); self.assertEqual(row['palette_distance'], 0)
        self.assertTrue(report['frames'][1]['strike_frame'])

    def test_noise_cleanup_only_changes_low_alpha(self):
        self.array[0, 0] = [22, 45, 81, 4]
        self.array[0, 1] = [22, 45, 81, 33]
        image = Image.fromarray(self.array)
        report = qa.inspect(image, self.profile)
        self.assertEqual(report['frames'][0]['border_noise_pixels'], 1)
        self.assertEqual(report['frames'][0]['overflow'], 'UNKNOWN')
        cleaned, count = qa.clean_alpha(image, 8); pixels = np.array(cleaned)
        self.assertEqual(count, 1); self.assertEqual(pixels[0, 0, 3], 0)
        np.testing.assert_array_equal(pixels[:, :, :3], self.array[:, :, :3])
        np.testing.assert_array_equal(pixels[:, :, 3][self.array[:, :, 3] > 8], self.array[:, :, 3][self.array[:, :, 3] > 8])
        self.assertEqual(self.array[0, 0, 3], 4)
        with self.assertRaises(ValueError): qa.clean_alpha(image, 100)

    def test_empty_missing_hit_and_invalid_grid(self):
        self.array[:, 32:] = 0; self.profile['animations']['attack'].pop('strike_frame')
        report = qa.inspect(Image.fromarray(self.array), self.profile)
        self.assertFalse(report['has_strike_frame']); self.assertTrue(report['frames'][1]['empty'])
        self.profile['grid']['columns'] = 3
        with self.assertRaises(ValueError): qa.inspect(Image.fromarray(self.array), self.profile)

    def test_invalid_event(self):
        self.profile['animations']['attack']['strike_frame'] = 2
        with self.assertRaises(ValueError): qa.inspect(Image.fromarray(self.array), self.profile)

    def test_height_and_foot_change(self):
        self.array[4:24, 40:56] = [32, 64, 96, 255]
        report = qa.inspect(Image.fromarray(self.array), self.profile)
        self.assertEqual(report['frames'][0]['height_spread_percent'], 20)
        self.array[24:27, 40:56] = [32, 64, 96, 255]
        report = qa.inspect(Image.fromarray(self.array), self.profile)
        self.assertEqual(report['frames'][1]['foot_delta'], 3)


class SourceTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='visual-source-input-')
        self.root = Path(self.temp.name)
        self.src = 'assets/source/imagegen/qa/original.png'
        self.prompt = 'assets/source/imagegen/qa/PROMPT.txt'
        self.runtime = 'assets/sprites/qa.png'
        for path in (self.src, self.prompt, self.runtime):
            target = self.root/path; target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(b'Exact prompt' if path.endswith('.txt') else b'fixture only')
        for path in ('AGENTS.md', 'docs/GIT_VERSIONING_WORKFLOW.md', 'docs/handoff/CURRENT.md', 'docs/handoff/HANDOFF_TEMPLATE.md', 'tools/ci/ValidateRepositoryPolicy.ps1'):
            target = self.root/path; target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes((source.ROOT/path).read_bytes())
        self.args = ([self.src], [self.prompt], [self.runtime], 'assets/source/imagegen/qa/SOURCE.md', 'v1.3.1', '2026-10-20', 'No changes.')

    def tearDown(self):
        self.temp.cleanup()

    def test_real_policy_and_reject_missing_runtime(self):
        destination, content, paths = source.render(*self.args, root=self.root)
        self.assertIn('- Generation model: GPT internal image generation', content)
        self.assertIn('REPOSITORY_POLICY: PASS', source.validate_policy(content, destination, paths, root=self.root))
        with self.assertRaises(ValueError):
            source.validate_policy(content.replace('- Runtime image path:', '- Missing path:'), destination, paths, root=self.root)

    def test_reject_escapes_duplicates_and_version(self):
        with self.assertRaises(ValueError): source.relative('../outside.png', self.root)
        args = list(self.args); args[4] = 'v1.3.1 (draft)'
        with self.assertRaises(ValueError): source.render(*args, root=self.root)
        args = list(self.args); args[0] = [self.src, self.src]; args[1] = [self.prompt, self.prompt]
        with self.assertRaises(ValueError): source.render(*args, root=self.root)
        other = self.root/'assets/source/imagegen/other/SOURCE.md'; other.parent.mkdir(parents=True)
        other.write_text('- Runtime image path: '+self.runtime, encoding='utf-8')
        with self.assertRaises(ValueError): source.render(*self.args, root=self.root)

    def test_cli_preview_then_write(self):
        script = self.root/'tools/write_imagegen_source.py'
        script.write_bytes(Path(source.__file__).read_bytes())
        command = [sys.executable, str(script), '--source', self.src, '--prompt', self.prompt,
                   '--runtime', self.runtime, '--output', self.args[3], '--version', 'v1.3.1', '--date', '2026-10-20']
        result = subprocess.run(command, cwd=self.root, capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse((self.root/self.args[3]).exists())
        result = subprocess.run(command+['--write'], cwd=self.root, capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue((self.root/self.args[3]).exists())
        result = subprocess.run(command+['--write'], cwd=self.root, capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)

    def test_source_only_never_claims_runtime_or_policy_pass(self):
        args = list(self.args); args[2] = []; args[4] = '1.4.0'
        destination, content, paths = source.render(*args, root=self.root, source_only=True)
        self.assertIn('- Runtime image path: N/A', content)
        self.assertIn('- Runtime connection: false', content)
        self.assertNotIn(self.runtime, content)
        self.assertNotIn(self.runtime, paths)
        args[2] = [self.runtime]
        with self.assertRaises(ValueError): source.render(*args, root=self.root, source_only=True)
        args[2] = []
        with self.assertRaises(ValueError): source.render(*args, root=self.root)


if __name__ == '__main__':
    unittest.main()
