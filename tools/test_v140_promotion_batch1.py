import unittest
import tempfile
import io,contextlib
from pathlib import Path
from unittest.mock import patch
import numpy as np
import run_v140_promotion_batch1 as b

class BatchOwnershipTest(unittest.TestCase):
 def test_three_rats_per_bay_remain_one_unit(self):
  labels=np.zeros((100,400),dtype=int)
  for bay in range(2):
   for rat in range(3):labels[30:65,bay*200+30+rat*45:bay*200+50+rat*45]=bay*3+rat+1
  main=b.p.body_components(labels,2,True)
  self.assertEqual([x[2] for x in main],[[1,2,3],[4,5,6]])
  self.assertEqual([x[1] for x in main],[2100,2100])
 def test_missing_group_is_rejected(self):
  labels=np.zeros((100,400),dtype=int);labels[20:80,30:70]=1
  with self.assertRaisesRegex(ValueError,'Missing full-body group'):b.p.body_components(labels,2,True)
 def test_small_lower_effect_does_not_redefine_body_foot(self):
  labels=np.zeros((100,200),dtype=int);labels[20:70,50:100]=1;labels[80:85,70:85]=2
  group=b.p.body_components(labels,1,True)[0]
  self.assertEqual(group[2],[1]);self.assertEqual(group[0][0].stop,70)
 def test_small_companions_are_not_dropped_from_group(self):
  labels=np.zeros((100,400),dtype=int)
  for bay in range(2):
   for rat in range(3):labels[30:50,bay*200+30+rat*45:bay*200+45+rat*45]=bay*3+rat+1
  main=b.p.body_components(labels,2,True)
  self.assertEqual([x[2] for x in main],[[1,2,3],[4,5,6]])
 def test_dark_coat_shadow_is_not_lost_to_nearest_black(self):
  rgb=np.full((256,256,3),[35,40,49],dtype=np.uint8)
  self.assertTrue(b.masks(rgb,'kobold_scout_expedition_captain')['coat'].all())
 def test_no_recolor_in_mask_measurement(self):
  rgb=np.full((256,256,3),[90,60,110],dtype=np.uint8);before=rgb.copy()
  b.masks(rgb,'kobold_scout_thousand_tracks');np.testing.assert_array_equal(rgb,before)

class BatchRecoveryTest(unittest.TestCase):
 def test_recovery_diagnostics_do_not_corrupt_next_json_output(self):
  b.OUT.mkdir(parents=True,exist_ok=True)
  with tempfile.TemporaryDirectory(dir=b.OUT) as tmp:
   source=Path(tmp);j=dict(job_path=str(source/'job.json'),destination=str(source/'asset/attempt1.png'))
   b.dump(source/'receipts/pending.json',dict(status='RETURNED_PENDING_QA',job=j,generated_path='generated.png'))
   with patch.object(b,'SOURCE',source),patch.object(b,'accept',side_effect=lambda *args:print('internal recovery diagnostic')) as called:
    output=io.StringIO()
    with contextlib.redirect_stdout(output):b.recover_receipts()
   self.assertEqual(output.getvalue(),'');called.assert_called_once()
 def test_existing_qa_repairs_missing_indices_without_duplicate_call(self):
  b.OUT.mkdir(parents=True,exist_ok=True)
  with tempfile.TemporaryDirectory(dir=b.OUT) as tmp:
   source=Path(tmp);asset='kobold_scout_expedition_captain';raw=source/asset/'bible/attempt1.png';raw.parent.mkdir(parents=True);raw.write_bytes(b'byte-preserved fixture')
   job=source/'job.json';j=dict(asset=asset,kind='bible',direction='SE',slot='idle',destination=str(raw),prompt='exact prompt with a trailing space ')
   b.dump(job,j);b.dump(raw.with_name('attempt1-qa.json'),dict(source=raw.relative_to(b.ROOT).as_posix(),sha256=b.sha(raw)))
   with patch.object(b,'SOURCE',source),patch.object(b.p,'accept',side_effect=AssertionError('Existing QA must not reprocess pixels')):
    b.accept(str(job),str(raw));b.accept(str(job),str(raw))
   calls=b.load(source/'generation-calls.json');self.assertEqual(len(calls),1)
   self.assertEqual(b.load(source/asset/'exact-prompts.json')['bible/attempt1.png'],j['prompt'])
   self.assertEqual(raw.read_bytes(),b'byte-preserved fixture')
 def test_missing_or_wrong_visual_sha_stays_pending(self):
  b.OUT.mkdir(parents=True,exist_ok=True)
  with tempfile.TemporaryDirectory(dir=b.OUT) as tmp:
   source=Path(tmp);asset='kobold_scout_expedition_captain';record=dict(source='fixture.png',sha256='actual',kind='bible')
   def selected(a,kind,*args,**kwargs):return record if kind=='bible' else None
   with patch.object(b,'SOURCE',source),patch.object(b,'UNITS',{asset:b.UNITS[asset]}),patch.object(b.p,'selected',side_effect=selected):
    first=b.summarize();self.assertIn('visual_review/bible/SE/idle',first['units'][asset]['missing'])
    history=[dict(stage='bible',status='TARGETED_VISUAL_PASS_USER_CONFIRMATION_PENDING',sources=[dict(source='fixture.png',sha256='wrong')])];b.dump(source/'visual-review.json',history)
    self.assertIn('visual_review/bible/SE/idle',b.summarize()['units'][asset]['missing'])
    history[0]['sources'][0]['sha256']='actual';b.dump(source/'visual-review.json',history)
    self.assertNotIn('visual_review/bible/SE/idle',b.summarize()['units'][asset]['missing'])

if __name__=='__main__':unittest.main()
