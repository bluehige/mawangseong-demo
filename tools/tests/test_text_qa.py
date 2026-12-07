"""Mechanical linter fixtures: detect regression without rewriting authored prose."""
import sys
from pathlib import Path
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import text_qa as qa

class TextQATest(unittest.TestCase):
    def lint(self,text,lang='ko'):
        return qa.checks([dict(file='fixture',key='text',locale=lang,text=text)])
    def test_wrong_equation(self):
        self.assertTrue(any(r['status']=='오류' for r in self.lint('식량 30 + 수입 15 − 유지비 3 = 30')))
    def test_correct_equations(self):
        for text in ['30 + 15 − 3 = 42','评分22 = 成长20 + 装饰2（上限10）','2 + 3 = 5']:
            self.assertFalse(any(r['status']=='오류' for r in self.lint(text)))
    def test_wrong_sum_and_reverse_sum(self):
        for text in ['2 + 3 = 9','22 = growth 20 + decor 1']:
            self.assertTrue(any(r['status']=='오류' for r in self.lint(text,'en')))
    def test_translated_text_residue(self):
        for locale in ('en','zh_CN'):
            self.assertTrue(any(r['status']=='오류' for r in self.lint('Food 식량 30',locale)))
    def test_valid_tokens_are_not_residue(self):
        self.assertEqual(self.lint('Food %d / %s · {{player_name}} · {{heart_name}}','en'),[])
    def test_unknown_token_requires_review(self):
        self.assertTrue(any(r['kind']=='플레이스홀더 확인' for r in self.lint('{unresolved}')))
    def test_empty_parentheses_and_particle(self):
        for text in ['식량 ()','“금”를 확인한다.','“보석”는 확인한다.']:
            self.assertTrue(any(r['status']=='오류' for r in self.lint(text)))
    def test_authored_voice_and_punctuation_are_review_only(self):
        for text in ['싫어!!','오늘 오늘 갈게.','안되요.']:
            findings=self.lint(text)
            self.assertTrue(findings)
            self.assertTrue(all(r['status']=='사용자 판단' for r in findings))
    def test_surviving_valid_suffix_is_not_spacing_error(self):
        self.assertEqual(self.lint('급할수록 천천히.'),[])

if __name__=='__main__': unittest.main()
