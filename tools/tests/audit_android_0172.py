"""Package-size, unchanged-PC and measurement evidence audit; nonzero if incomplete."""
from pathlib import Path
import hashlib
import json
import re
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / "tmp/android_0172"


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def normalize(path):
    return path.replace(".etc2.ctex", ".ctex").replace(".astc.ctex", ".ctex")


def main():
    original = ROOT / "tmp/android_0171/mawangcastle-1.3.1-0171-android_debug.apk"
    final = WORK / "mawangcastle-1.3.1-0172-after_debug.apk"
    protected = json.loads((WORK / "protected_before.json").read_text(encoding="utf-8"))
    changed = [path for path, expected in protected["files"].items() if not (ROOT / path).is_file() or sha256(ROOT / path) != expected]
    refs = {ref: subprocess.check_output(["git", "rev-parse", ref], cwd=ROOT, text=True).strip() for ref in ["main", "origin/main", "codex/v131"]}
    refs_changed = [ref for ref, value in refs.items() if protected["refs"][ref] != value]
    source_by_import = {}
    for path in (ROOT / "assets").rglob("*.png.import"):
        if "source" in path.relative_to(ROOT / "assets").parts: continue
        text = path.read_text(encoding="utf-8")
        for name in re.findall(r'res://(\.godot/imported/[^"\n]+)', text):
            source_by_import["assets/" + normalize(name)] = path.with_suffix("").relative_to(ROOT).as_posix()
    with zipfile.ZipFile(original) as before, zipfile.ZipFile(final) as after:
        crc_error = after.testzip()
        a = {normalize(i.filename): i for i in before.infolist()}
        b = {normalize(i.filename): i for i in after.infolist()}
        rows = []
        for name in sorted(a, key=lambda n: a[n].compress_size, reverse=True)[:20]:
            rows.append(dict(path=source_by_import.get(name, name), before_bytes=a[name].compress_size,
                             after_bytes=b[name].compress_size if name in b else None))
        textures = [dict(path=source_by_import.get(name, name), before_bytes=a[name].compress_size,
                         after_bytes=b[name].compress_size if name in b else None)
                    for name in sorted((n for n in a if n.endswith(".ctex")), key=lambda n: a[n].compress_size, reverse=True)[:20]]
        missing_textures = [n for n in a if n.endswith(".ctex") and n not in b]
        excluded = [n for n in after.namelist() if any(p in n for p in ["assets/source/", "assets/tools/", "Android0172Perf", "android_asset_profile.json"]) or n.endswith((".dll", ".exe", ".keystore", ".jks"))]
        inherited_qa = [n for n in after.namelist() if n.startswith("assets/scripts/qa/") and n in before.namelist()]
        script_paths = [n for n in before.namelist() if n.startswith(("assets/scripts/", "assets/data/", "assets/scenes/"))]
        game_differences = [n for n in script_paths if n not in after.namelist() or before.read(n) != after.read(n)]
        counts = dict(before_textures=sum(n.endswith(".ctex") for n in a), after_textures=sum(n.endswith(".ctex") for n in b))
    measurements = {}
    measurement_ok = True
    for label in ["before", "after"]:
        path = WORK / "measure" / label / "measurement.json"
        if not path.exists():
            measurement_ok = False
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        measurements[label] = data
        if data["errors"] or data["report"]["failures"]: measurement_ok = False
        if [r["id"] for r in data["report"]["samples"]] != ["day1", "day27"]: measurement_ok = False
        for name in ["map", "combat", "portrait", "title"]:
            if not (path.parent / (name + ".png")).exists(): measurement_ok = False
    result = dict(before_apk_bytes=original.stat().st_size, after_apk_bytes=final.stat().st_size,
        reduction_percent=100 * (1 - final.stat().st_size / original.stat().st_size), apk_sha256=sha256(final),
        target_bytes=500_000_000, protected_files=len(protected["files"]), changed_protected=changed,
        changed_refs=refs_changed, crc_error=crc_error, forbidden_entries=excluded, missing_textures=missing_textures,
        game_files_compared=len(script_paths), game_differences=game_differences, inherited_qa=inherited_qa, **counts,
        measurements_complete=measurement_ok, real_device="NOT_TESTED", top20=rows, texture_top20=textures)
    result["success"] = not any([changed, refs_changed, crc_error, excluded, missing_textures, game_differences]) and measurement_ok and final.stat().st_size <= result["target_bytes"]
    (WORK / "final_checks.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    lines = ["| 자산 (APK 압축 크기 기준 상위20) | 이전 bytes | 이후 bytes |", "|---|---:|---:|"]
    lines += [f'| `{r["path"]}` | {r["before_bytes"]:,} | {r["after_bytes"]:,} |' for r in rows]
    (WORK / "top20.md").write_text("\n".join(lines), encoding="utf-8")
    lines = ["| 텍스처 (APK 압축 크기 기준 상위20) | 이전 bytes | 이후 bytes |", "|---|---:|---:|"]
    lines += [f'| `{r["path"]}` | {r["before_bytes"]:,} | {r["after_bytes"]:,} |' for r in textures]
    (WORK / "texture_top20.md").write_text("\n".join(lines), encoding="utf-8")
    print(json.dumps({k:v for k,v in result.items() if k not in ["top20", "texture_top20"]}, ensure_ascii=False), flush=True)
    return 0 if result["success"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
