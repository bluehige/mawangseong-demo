"""0182c load policy checks. All engines are mocked; never starts Godot."""
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import MagicMock, patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import run_v140_baseline as runner


class LoadPolicyTest(unittest.TestCase):
    def test_two_outside_processes_allow_start(self):
        with patch.object(runner,'workspace_engines',return_value=[]), patch.object(runner,'engines',return_value=[{},{}]), patch.object(runner.time,'sleep') as sleep:
            self.assertTrue(runner.wait_for_capacity())
            sleep.assert_not_called()

    def test_three_processes_wait_in_sixty_second_steps(self):
        clock=[0]
        with patch.object(runner,'workspace_engines',return_value=[]), patch.object(runner,'engines',side_effect=[[{}]*3,[{}]*3,[{}]*2]), patch.object(runner.time,'monotonic',side_effect=lambda:clock[0]), patch.object(runner.time,'sleep',side_effect=lambda seconds:clock.__setitem__(0,clock[0]+seconds)) as sleep:
            self.assertTrue(runner.wait_for_capacity())
            self.assertEqual([c.args[0] for c in sleep.call_args_list],[60,60])

    def test_capacity_timeout_returns_partial_without_launch(self):
        clock=[0]
        with patch.object(runner,'workspace_engines',return_value=[]), patch.object(runner,'engines',return_value=[{}]*3), patch.object(runner.time,'monotonic',side_effect=lambda:clock[0]), patch.object(runner.time,'sleep',side_effect=lambda seconds:clock.__setitem__(0,clock[0]+seconds)):
            self.assertFalse(runner.wait_for_capacity(timeout=120))
            self.assertEqual(clock[0],120)

    def test_external_growth_does_not_kill_active_campaign(self):
        runner.OUT.mkdir(parents=True,exist_ok=True)
        with tempfile.TemporaryDirectory(dir=runner.OUT) as temp:
            root=Path(temp)
            (root/'tmp').mkdir(); (root/'tmp/.gdignore').touch()
            wrapper=root/'godot.cmd'; wrapper.write_text('"C:/fake/godot.exe" %*')
            proc=MagicMock(returncode=0)
            proc.poll.side_effect=[None,0,0]
            with patch.object(runner,'ROOT',root), patch.object(runner,'OUT',root/'evidence'), patch.object(runner,'workspace_engines',return_value=[]), patch.object(runner,'engines',return_value=[{}]*5), patch.object(runner,'product_hashes',return_value={}), patch.object(runner,'wait_for_capacity',return_value=True), patch.object(runner.shutil,'which',return_value=str(wrapper)), patch.object(runner.subprocess,'Popen',return_value=proc), patch.object(runner.time,'sleep'):
                self.assertEqual(runner.run('campaign','normal',130401,30),0)
                proc.kill.assert_not_called()


if __name__=='__main__': unittest.main()
