"""Numerical sanity checks for new art QA, using in-memory test fixtures only."""
import unittest
import numpy as np
from PIL import Image
from run_v140_promotion_pilot2 import consistency,assert_island_ownership

def strip(colors,areas=None):
 result=Image.new('RGBA',(256*len(colors),256))
 for i,color in enumerate(colors):
  a=np.zeros((256,256,4),dtype=np.uint8);width=80 if areas is None else areas[i]
  a[100:220,128-width//2:128+(width-width//2)]=[*color,255]
  result.paste(Image.fromarray(a),(i*256,0))
 return result

class ConsistencyMathTest(unittest.TestCase):
 def test_connected_ornament_cannot_be_split_between_frames(self):
  visible=np.zeros((6,10),dtype=bool);visible[2:4,2:8]=True
  owners=np.ones((6,10),dtype=np.uint8);owners[:,5:]=2
  with self.assertRaisesRegex(ValueError,'straddles'):assert_island_ownership(visible,owners)

 def test_separated_islands_with_single_owners_are_valid(self):
  visible=np.zeros((6,10),dtype=bool);visible[2:4,1:3]=True;visible[2:4,7:9]=True
  owners=np.ones((6,10),dtype=np.uint8);owners[:,5:]=2
  self.assertEqual(assert_island_ownership(visible,owners),2)

 def test_identical_frames_have_zero_variation(self):
  c=consistency(strip([(180,80,40)]*2),'spore_healer_rescue_lantern','hit')
  self.assertEqual(c['area_cv'],0);self.assertEqual(c['area_spread_fraction'],0)
  self.assertEqual(c['max_pairwise_mean_rgb_distance'],0)

 def test_area_change_is_distinct_from_color_change(self):
  c=consistency(strip([(180,80,40)]*2,[80,40]),'spore_healer_rescue_lantern','hit')
  self.assertAlmostEqual(c['area_spread_fraction'],2/3)
  self.assertEqual(c['max_pairwise_mean_rgb_distance'],0)
  self.assertTrue(any('area spread' in s for s in c['failures']))

 def test_equal_area_different_material_color_fails(self):
  c=consistency(strip([(200,100,50),(50,100,200)]),'spore_healer_rescue_lantern','hit')
  self.assertEqual(c['area_spread_fraction'],0)
  self.assertAlmostEqual(c['max_pairwise_mean_rgb_distance'],150*2**.5)
  self.assertTrue(any('color mean delta' in s for s in c['failures']))

 def test_intentional_death_collapse_keeps_measurements(self):
  c=consistency(strip([(180,80,40)]*4,[80,60,40,20]),'spore_healer_rescue_lantern','death')
  self.assertGreater(c['area_spread_fraction'],1)
  self.assertIsNone(c['limits']['area_spread'])
  self.assertFalse(any('area spread' in s for s in c['failures']))

if __name__=='__main__':unittest.main()
