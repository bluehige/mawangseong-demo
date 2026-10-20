"""Guard against rewriting game syntax or silently dropping facts to meet a limit."""
import importlib.util
from pathlib import Path
import unittest
from unittest.mock import patch
import io
import json
import tempfile
from urllib.error import HTTPError

SPEC = importlib.util.spec_from_file_location("dialogue_rewrite", Path(__file__).parents[1] / "dialogue_rewrite.py")
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class DialogueRewriteGuards(unittest.TestCase):
    def setUp(self):
        self.glossary = {"immutable_terms": {"ko": ["바티", "왕좌"]}}

    def issues(self, old, new):
        return MODULE.static_errors({"text": old, "locale": "ko"}, new, self.glossary)

    def test_shorter_natural_copy_is_allowed(self):
        self.assertEqual(self.issues("바티, 왕좌를 지켜 주세요!", "바티, 왕좌를 지켜요!"), [])

    def test_every_game_token_survives(self):
        old = "[b]{name}[/b], {{player_name}}! %02d개 %s <i>확인</i>"
        self.assertEqual(self.issues(old, old), [])
        for token in MODULE.TOKENS.findall(old):
            self.assertTrue(self.issues(old, old.replace(token, "", 1)), token)

    def test_tag_order_must_survive(self):
        self.assertTrue(self.issues("[b]안녕[/b]", "[/b]안녕[b]"))

    def test_counts_names_and_newlines_are_facts(self):
        self.assertTrue(self.issues("37개입니다.", "7개예요."))
        self.assertTrue(self.issues("바티, 왕좌!", "바보, 왕좌!"))
        self.assertTrue(self.issues("바티\n왕좌", "바티 왕좌"))
        self.assertTrue(self.issues("바티", "바티 왕좌"))

    def test_longer_but_shorter_bytes_is_rejected(self):
        self.assertTrue(self.issues("가나", "abc"))

    def test_json_pointer_escaping_and_arrays(self):
        data = {"a/b": [{"x~y": "before"}]}
        pointer = "/a~1b/0/x~0y"
        self.assertEqual(MODULE.pointer_get(data, pointer), "before")
        MODULE.pointer_set(data, pointer, "after")
        self.assertEqual(MODULE.pointer_get(data, pointer), "after")

    def test_literal_edits_keep_compact_layout_and_reject_ambiguity(self):
        raw='{ "a": "before", "b": ["other"] }\n'
        self.assertEqual(MODULE.replace_json_strings(raw,[("before","after")]),'{ "a": "after", "b": ["other"] }\n')
        with self.assertRaises(AssertionError):MODULE.replace_json_strings('["same","same"]',[("same","new")])

    def test_http_error_logs_only_redacted_error_fields(self):
        secret="AIzaTEST_SECRET_NOT_A_REAL_KEY"
        body=json.dumps({"error":{"message":"Bad schema "+secret,"status":"INVALID_ARGUMENT"},"headers":{"Authorization":"never-log-this"}}).encode()
        error=HTTPError("https://example.invalid",400,"Bad Request",{"secret":"never-log-this"},io.BytesIO(body))
        with tempfile.TemporaryDirectory() as folder, patch.object(MODULE,"OUT",Path(folder)), patch.dict(MODULE.os.environ,{"GEMINI_API_KEY":secret}), patch.object(MODULE.urllib.request,"urlopen",side_effect=error):
            with self.assertRaises(SystemExit) as caught:MODULE.api("models/test:generateContent",{})
            logged=(Path(folder)/"api_errors.json").read_text(encoding="utf-8")
            self.assertNotIn(secret,logged+str(caught.exception))
            self.assertNotIn("never-log-this",logged)
            self.assertNotIn("키 재등록",str(caught.exception))
            record=json.loads(logged)[0]
            self.assertEqual(set(record),{"http_status","status","message"})
            self.assertEqual(record["status"],"INVALID_ARGUMENT")

    def test_only_auth_http_status_requests_key_registration(self):
        for status in (401,403,429,500):
            with self.subTest(status=status), tempfile.TemporaryDirectory() as folder, patch.object(MODULE,"OUT",Path(folder)), patch.dict(MODULE.os.environ,{"GEMINI_API_KEY":"test"}), patch.object(MODULE.urllib.request,"urlopen",side_effect=HTTPError("https://example.invalid",status,"failure",{},io.BytesIO(b'{}'))):
                with self.assertRaises(SystemExit) as caught:MODULE.api("models/test:generateContent",{})
                self.assertEqual("키 재등록 필요" in str(caught.exception),status in (401,403))

    def test_gag_rejects_unchanged_and_identical_alternatives(self):
        row = {"text": "바티, 왕좌를 지켜 주세요!", "first_pass": "바티, 왕좌를 지켜요!", "locale": "ko"}
        entry = {"A": row["first_pass"], "B": row["first_pass"], "beat_A": "반전", "beat_B": "반전"}
        with patch.object(MODULE, "gag_widths", return_value={40: 100}):
            issues = MODULE.gag_issues(row, entry, self.glossary)
        self.assertTrue(any("unchanged" in str(issue) for issue in issues))
        self.assertTrue(any("A/B must differ" in str(issue) for issue in issues))

    def test_gag_shorter_string_can_still_fail_font_width(self):
        row = {"text": "iiii", "first_pass": "iiii", "locale": "en"}
        with patch.object(MODULE, "gag_widths", side_effect=[{40: 20}, {40: 40}]):
            issues = MODULE.gag_issues(row, {"B": "WW", "beat_B": "반전"}, {"immutable_terms": {"en": []}})
        self.assertTrue(any("font width" in str(issue) for issue in issues))

    def test_gag_missing_glyph_cannot_pass_as_narrow_replacement(self):
        row = {"text": "wide", "first_pass": "wide", "locale": "en"}
        with patch.object(MODULE, "gag_widths", return_value={40: 20}):
            issues = MODULE.gag_issues(row, {"B": "\U0010ffff", "beat_B": "반전"}, {"immutable_terms": {"en": []}})
        self.assertTrue(any("unsupported glyph" in str(issue) for issue in issues))

    def test_gag_check_does_not_launch_engine_or_apply_game_data(self):
        row = {"output_key": "fixture::en", "text": "A long line", "first_pass": "A long line", "locale": "en"}
        entry = dict(row, B="A joke", beat_B="반전")
        def offline_width(text, locale):
            return {size: len(text)*size for size in range(18, 47)}
        with tempfile.TemporaryDirectory() as folder, \
                patch.object(MODULE, "gag_rows", return_value=[row]), \
                patch.object(MODULE, "GAG_PATH", Path(folder)/"candidates.json"), \
                patch.object(MODULE, "GAG_CHECKS", Path(folder)/"checks.json"), \
                patch.object(MODULE, "GLOSSARY", Path(folder)/"glossary.json"), \
                patch.object(MODULE, "gag_widths", side_effect=offline_width), \
                patch.object(MODULE, "measure", side_effect=AssertionError("engine prohibited")), \
                patch.object(MODULE, "apply", side_effect=AssertionError("game apply prohibited")), \
                patch.object(MODULE.subprocess, "run", side_effect=AssertionError("engine prohibited")), \
                patch("sys.stdout", new_callable=io.StringIO):
            MODULE.write(MODULE.GAG_PATH, {"model": MODULE.MODEL, "lines": [entry]})
            MODULE.write(MODULE.GLOSSARY, {"immutable_terms": {"en": []}})
            MODULE.gag_check()
            result = MODULE.read(MODULE.GAG_CHECKS)
            self.assertEqual(result["errors"], [])
            self.assertEqual(result["font_width_comparisons"], 29)


if __name__ == "__main__":
    unittest.main()
