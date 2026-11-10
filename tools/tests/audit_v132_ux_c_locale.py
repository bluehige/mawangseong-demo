"""Audit the complete UX0176b copy, including dynamically composed speed labels."""
from pathlib import Path
import json
import re

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / "tmp/v132_ux_c"
LANGUAGES = ["ko", "en", "zh_CN"]
MIXED = {"ko": re.compile(r"[\u3400-\u9fff]"), "en": re.compile(r"[\u3400-\u9fff\uac00-\ud7a3]"), "zh_CN": re.compile(r"[\uac00-\ud7a3]")}


def strings(value):
    if isinstance(value, str):
        yield value
    elif isinstance(value, dict):
        for child in value.values():
            yield from strings(child)
    elif isinstance(value, list):
        for child in value:
            yield from strings(child)


def main():
    rows, failures = [], []

    def inspect(source, language, values):
        values = list(values)
        for value in values:
            if MIXED[language].search(value):
                failures.append({"source": source, "locale": language, "text": value})
        rows.append({"source": source, "locale": language, "strings": len(values)})

    source = (ROOT / "scripts/ui/ApprovedBattleUI.gd").read_text(encoding="utf-8")
    literal = r'("(?:[^"\\]|\\.)*")'
    triples = list(dict.fromkeys(re.findall(r'words\(\s*' + literal + r'\s*,\s*' + literal + r'\s*,\s*' + literal + r'\s*\)', source)))
    assert len(triples) == 16, "Update audit coverage when command copy changes"
    for index, language in enumerate(LANGUAGES):
        inspect("command literals", language, [json.loads(triple[index]) for triple in triples])
        suffix = {"ko": "\ubc30", "en": "\u00d7", "zh_CN": "\u500d"}[language]
        inspect("composed speed labels", language, [str(i) + suffix for i in range(1, 4)])
    catalog = json.loads((ROOT / "data/localization/v130r_map_ui.json").read_text(encoding="utf-8"))["locales"]
    keys = ["map.command_notice_" + id for id in ["rally", "focus_attack", "hold_ground", "emergency_retreat"]]
    for language in LANGUAGES:
        assert all(catalog[language].get(key) for key in keys)
        inspect("four notice keys", language, [catalog[language][key] for key in keys])
    flow = json.loads((ROOT / "data/v130r/start_flow.json").read_text(encoding="utf-8"))
    assert all(flow[language].keys() == flow["ko"].keys() for language in LANGUAGES)
    listing = json.loads((ROOT / "docs/store/android_1.3.1/listing.json").read_text(encoding="utf-8"))
    for language, store_language in zip(LANGUAGES, ["ko-KR", "en-US", "zh-CN"]):
        inspect("complete start flow", language, strings(flow[language]))
        inspect("complete Android listing", language, strings(listing[store_language]))
    WORK.mkdir(parents=True, exist_ok=True)
    report = {"rows": rows, "strings": sum(row["strings"] for row in rows), "failures": failures}
    (WORK / "locale_audit.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False))
    return bool(failures)


if __name__ == "__main__":
    raise SystemExit(main())
