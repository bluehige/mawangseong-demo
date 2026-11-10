import unittest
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

if __name__=='__main__':unittest.main()
