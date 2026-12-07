"""Regression: overlapping x-bounds must never introduce a neighbor fragment."""
import sys,tempfile,unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from PIL import Image,ImageDraw
import run_v131_redraw_pilot as pilot
import numpy as np
class ComponentAssemblyTest(unittest.TestCase):
 def fixture(self):
  im=Image.new('RGBA',(1100,420));d=ImageDraw.Draw(im)
  for i in range(4):
   x=80+i*240
   d.rectangle((x,140,x+90,320),fill='#87904F')
   d.rectangle((x+80,80,x+90,150),fill='#87904F')
   d.rectangle((x+80,80,x+270,95),fill='#87904F')
  return im
 def assemble(self,im):
  pilot.OUT.mkdir(parents=True,exist_ok=True)
  with tempfile.TemporaryDirectory(dir=pilot.OUT) as td:
   path=Path(td)/'synthetic.png';im.save(path)
   before=path.read_bytes();result=pilot.assemble(path,'goblin','idle')
   self.assertEqual(path.read_bytes(),before)
   return result
 def test_overlapping_boxes_are_isolated_by_alpha_component(self):
  strip,profile,report=self.assemble(self.fixture())
  self.assertTrue(report['pass_all'],report['failures'])
  self.assertEqual(report['neighbor_solid_pixels'],0)
  self.assertEqual(report['unassigned_visible_pixels'],0)
  self.assertEqual(len(report['transforms']),4)
  masks=[np.array(strip.crop((i*256,0,(i+1)*256,256)))[:,:,3]>=128 for i in range(4)]
  self.assertTrue(all(np.array_equal(masks[0],m) for m in masks[1:]))
 def test_edge_clipped_source_is_rejected(self):
  im=self.fixture();ImageDraw.Draw(im).rectangle((0,140,90,320),fill='#87904F')
  with self.assertRaises(ValueError):self.assemble(im)
 def test_only_fine_alpha_is_removed(self):
  im=self.fixture();im.putpixel((20,20),(77,88,99,3))
  strip,profile,report=self.assemble(im)
  self.assertEqual(report['alpha_cleanup']['before_resize'],1)
  self.assertTrue(report['pass_all'])
 def test_connected_neighbor_is_rejected(self):
  im=self.fixture();ImageDraw.Draw(im).line((100,200,900,200),fill='#87904F',width=8)
  with self.assertRaises(ValueError):self.assemble(im)
if __name__=='__main__':unittest.main()
