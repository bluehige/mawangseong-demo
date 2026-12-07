import json
from pathlib import Path
import unittest
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]


class PromotionLinkTest(unittest.TestCase):
    def test_all_approved_pixels_profiles_and_unique_provenance(self):
        live = json.loads((ROOT/'data/unit_visual_profiles.json').read_text(encoding='utf-8'))['units']
        manifest = json.loads((ROOT/'data/v140/promotion_asset_manifest.json').read_text(encoding='utf-8'))
        self.assertEqual(len(manifest), 32)
        runtime_owners = {}
        source_owners = {}
        for doc in (ROOT/'assets/source/imagegen').rglob('SOURCE.md'):
            for line in doc.read_text(encoding='utf-8').splitlines():
                for label, owners in [('Runtime image path:',runtime_owners),('Source image path:',source_owners)]:
                    if label in line:
                        key=line.split(label,1)[1].strip().strip('`')
                        owners.setdefault(key,[]).append(str(doc))
        forms = set()
        for batch in ('pilot2','batch1','batch2'):
            draft=json.loads((ROOT/f'data/v140/unit_visual_profiles_{batch}.draft.json').read_text(encoding='utf-8'))['profiles']
            for form, spec in draft.items():
                self.assertNotIn(form,forms); forms.add(form)
                profile=live[form]
                self.assertTrue(profile['enabled'])
                self.assertEqual(profile['monster_id'],spec['monster_id'])
                self.assertGreater(profile['display_height'],spec['display_height'])
                pairs=[]
                for direction, entry in spec['directions'].items():
                    target=profile['directions'][direction]
                    self.assertEqual(target['grid'],entry['grid'])
                    self.assertEqual(target['pivot'],[128,232])
                    self.assertEqual(len(target['frame_geometry']),28)
                    pairs.append((entry['sheet'],target['sheet']))
                pairs.extend((source,profile['portraits'][emotion]) for emotion,source in spec['portraits'].items())
                for source, runtime in pairs:
                    path=runtime.removeprefix('res://')
                    self.assertEqual(len(runtime_owners.get(path,[])),1,path)
                    self.assertEqual(len(source_owners.get(source,[])),1,source)

                    self.assertEqual((ROOT/source).read_bytes(),(ROOT/path).read_bytes())
                    with Image.open(ROOT/source) as original, Image.open(ROOT/path) as copied:
                        self.assertEqual(original.size,copied.size)
                        self.assertEqual(original.convert('RGBA').tobytes(),copied.convert('RGBA').tobytes())
                        self.assertEqual(copied.getchannel('A').getextrema()[0],0)
        self.assertEqual(forms,{row['form'] for row in manifest})

    def test_design_values_and_locales_unchanged(self):
        live=json.loads((ROOT/'data/evolution_rules.json').read_text(encoding='utf-8'))
        draft=json.loads((ROOT/'data/v140/evolution_rules_new.draft.json').read_text(encoding='utf-8'))
        self.assertEqual(len(draft),32)
        for form,spec in draft.items():
            actual=live[form]
            for key in ('cost','stat_multipliers','required_level','unlock_day','required_flags','nominal_join_day_draft'):
                self.assertEqual(actual[key],spec[key],form+key)
            for key in ('display_name','display_name_en','display_name_zh_CN','role_summary','role_summary_en','role_summary_zh_CN'):
                self.assertTrue(actual[key],form+key)
            for key in ('portrait','combat_sprite'):
                self.assertTrue((ROOT/actual[key].removeprefix('res://')).is_file())
            self.assertNotIn('NEW_PROMOTION_RULES_REQUIRED',actual['ai_behavior'])


if __name__ == '__main__': unittest.main()
