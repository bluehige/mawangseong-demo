import importlib.util
import json
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import dialogue_full as f


class FullDialogueTests(unittest.TestCase):
    def test_inline_identity_follows_inventory_last_call_on_same_line(self):
        raw='loc("1", "2", "3") if flag else loc("4", "5", "6")'
        a,b=f.loc_span(raw,{'pointer':'line:1','locale':'ko'})
        self.assertEqual(json.loads(raw[a:b]),'4')

    def test_legacy_narrative_arrays_are_selected_but_metadata_stays_fixed(self):
        row={'source':'data/ending_rules.json','pointer':'/x/lines/0','kind':'runtime_candidate','key':'lines'}
        self.assertTrue(f.is_target(row))
        self.assertFalse(f.is_target({**row,'kind':'metadata'}))
        self.assertFalse(f.is_target({**row,'source':'data/skills.json','pointer':'/x/description','key':'description'}))

    def test_pointer_spans_disambiguate_identical_values_and_escaped_keys(self):
        value={'a/b':['111','111'],'~':['111']}
        raw=json.dumps(value,ensure_ascii=False,indent=2)
        locations=f.spans(raw)
        self.assertEqual(set(locations),{'/a~1b/0','/a~1b/1','/~0/0'})
        self.assertNotEqual(locations['/a~1b/0'][:2],locations['/a~1b/1'][:2])
        for a,b,text in locations.values():self.assertEqual(json.loads(raw[a:b]),text)

    def test_exact_response_hash_detects_single_character_mutation(self):
        call=f.d.read(f.PILOT)['calls'][0]
        self.assertEqual(f.sha(call['raw_response_utf8']),call['raw_response_sha256'])
        self.assertNotEqual(f.sha(call['raw_response_utf8']+' '),call['raw_response_sha256'])
        result,_=f.extract(call)
        selected=f.d.read(f.PILOT)['selected'][0]
        self.assertEqual(result[selected['key']],selected['text'])

    def test_editorial_nested_examples_do_not_reject_natural_changed_output(self):
        pilot=f.d.read(f.PILOT)
        selected=next(r for r in pilot['selected'] if r['text']!=r['original'])
        row={'text':selected['original'],'locale':selected['locale']}
        self.assertEqual(f.errors(row,selected['text'],pilot['calls'] and f.frozen_template()[0]['glossary']),[])

    def test_shorter_output_still_rejects_wider_font(self):
        with patch.object(f,'widths',side_effect=[{18:1},{18:2}]):
            issues=f.errors({'text':'iiii','locale':'en'},'WW',{'immutable_terms':{'en':[]}})
        self.assertTrue(any('font width' in x for x in issues))

    def test_invisible_or_unbundled_glyphs_cannot_bypass_width_guard(self):
        glossary={'immutable_terms':{'en':[]}}
        with patch.object(f,'widths',return_value={18:1}):
            invisible=f.errors({'text':'a b','locale':'en'},'a\u200bb',glossary)
            unsupported=f.errors({'text':'iiii','locale':'en'},'\U0010ffff',glossary)
        self.assertTrue(any('invisible' in x for x in invisible))
        self.assertTrue(any('unsupported bundled glyph' in x for x in unsupported))


if __name__=='__main__':unittest.main()
