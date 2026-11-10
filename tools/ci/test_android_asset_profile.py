from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from android_asset_profile import apply_android_asset_profile


class AndroidAssetProfileTest(unittest.TestCase):
    def test_copy_only_and_atlas_coordinates_preserved(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory)
            stage = source / "tmp/stage"
            original = "compress/mode=0\ncompress/lossy_quality=0.7\nprocess/size_limit=0\n"
            for relative in ["assets/maps/floor_cells.png", "assets/ui/v1213/title.png"]:
                for root in [source, stage]:
                    image = root / relative
                    image.parent.mkdir(parents=True, exist_ok=True)
                    image.write_bytes(b"0" * 1048576)
                    image.with_suffix(".png.import").write_text(original, encoding="utf-8")
            audio = stage / "assets/sound.ogg"
            audio.write_bytes(b"untouched audio")
            rows = apply_android_asset_profile(stage, source)
            self.assertEqual(len(rows), 2)
            atlas = (stage / "assets/maps/floor_cells.png.import").read_text(encoding="utf-8")
            self.assertIn("compress/mode=2", atlas)
            self.assertIn("process/size_limit=0", atlas)
            self.assertIn("process/size_limit=1280", (stage / "assets/ui/v1213/title.png.import").read_text(encoding="utf-8"))
            self.assertEqual((source / "assets/maps/floor_cells.png.import").read_text(encoding="utf-8"), original)
            self.assertEqual(audio.read_bytes(), b"untouched audio")
            with self.assertRaises(ValueError):
                apply_android_asset_profile(source, source)
            with self.assertRaises(ValueError):
                apply_android_asset_profile(source / "other", source)


if __name__ == "__main__":
    unittest.main()
