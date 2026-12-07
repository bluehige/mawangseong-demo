#!/usr/bin/env python3
"""Validate v1.5.2 Steam & Google Play store text, artwork, and trilingual screenshots."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
import re
import sys

from PIL import Image, ImageStat

REPO_ROOT = Path(__file__).resolve().parents[2]
WORKSPACE_ROOT = REPO_ROOT.parent
STORE_DIR = REPO_ROOT / "docs" / "store" / "v1.5.2"
MARKETING_DIR = WORKSPACE_ROOT / "marketing" / "v1.5.2"

SHOT_NAMES = [
    "01_demon_powers_battle.png",
    "02_telegraph_counter.png",
    "03_road_traps_synergy.png",
    "04_castle_life_decorations.png",
    "05_endings_archive_e18.png",
    "06_cycle_hearts_extension.png",
]


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def validate() -> dict:
    errors: list[str] = []
    manifest_rows: list[dict] = []
    metrics: dict = {"steam": {}, "google_play": {}, "release_notes": {}, "screenshots": {}, "steam_artwork": {}}

    def require(cond: bool, msg: str) -> None:
        if not cond:
            errors.append(msg)

    def record_file(path: Path, rel_label: str) -> None:
        require(path.is_file(), f"Missing file: {rel_label}")
        if path.is_file():
            manifest_rows.append({"path": rel_label, "bytes": path.stat().st_size, "sha256": sha256_file(path)})

    # 1. Required docs & checklists
    for rel in [
        "START_HERE_KO.md",
        "steam/STORE_PAGE_COPY_V152.md",
        "steam/ANNOUNCEMENT_V152_KO.txt",
        "steam/ANNOUNCEMENT_V152_EN.txt",
        "steam/ANNOUNCEMENT_V152_ZH_CN.txt",
        "google_play/GOOGLE_PLAY_PRODUCTION_CHECKLIST_KO.md",
    ]:
        p = STORE_DIR / rel
        record_file(p, f"docs/store/v1.5.2/{rel}")
        if p.is_file():
            require(len(p.read_text(encoding="utf-8").strip()) > 0, f"Empty file: {rel}")

    # 2. Steam store copy
    steam_json_path = STORE_DIR / "steam/store_copy_trilingual.json"
    record_file(steam_json_path, "docs/store/v1.5.2/steam/store_copy_trilingual.json")
    if steam_json_path.is_file():
        steam_data = json.loads(steam_json_path.read_text(encoding="utf-8"))
        for loc in ["ko", "en", "zh_CN"]:
            block = steam_data.get(loc, {})
            short_len = len(block.get("short_description", ""))
            body_len = len(block.get("about_this_game_bbcode", ""))
            metrics["steam"][loc] = {"short_len": short_len, "body_len": body_len}
            require(0 < short_len <= 300, f"steam/{loc} short_description length {short_len} out of 1..300")
            require(body_len > 200, f"steam/{loc} about_this_game_bbcode too short")

    # 3. Google Play listing + txt parity + forbidden PC/Steam leakage
    gp_json_path = STORE_DIR / "google_play/listing.json"
    record_file(gp_json_path, "docs/store/v1.5.2/google_play/listing.json")
    if gp_json_path.is_file():
        gp_data = json.loads(gp_json_path.read_text(encoding="utf-8"))
        require(set(gp_data.keys()) == {"ko-KR", "en-US", "zh-CN"}, "google_play listing must have ko-KR, en-US, zh-CN")
        for loc in ["ko-KR", "en-US", "zh-CN"]:
            fields = gp_data.get(loc, {})
            metrics["google_play"][loc] = {}
            for field, limit in [("title", 30), ("short_description", 80), ("full_description", 4000)]:
                val = fields.get(field, "")
                metrics["google_play"][loc][field] = len(val)
                require(0 < len(val) <= limit, f"google_play/{loc}/{field} len={len(val)} exceeds {limit}")
                for forbidden in ["[h2]", "[img]", "[list]", "[*]", "STEAM_APP_IMAGE", "Windows PC", "ESC", "[1]~[4]"]:
                    require(forbidden not in val, f"google_play/{loc}/{field} contains PC/Steam markup: {forbidden}")
                txt_path = STORE_DIR / "google_play" / loc / f"{field}.txt"
                record_file(txt_path, f"docs/store/v1.5.2/google_play/{loc}/{field}.txt")
                if txt_path.is_file():
                    require(txt_path.read_text(encoding="utf-8") == val, f"google_play/{loc}/{field}.txt mismatch with listing.json")

    # 4. Google Play release notes (<= 500 chars each)
    rn_path = STORE_DIR / "google_play/release_notes_ko-en-zh-CN.txt"
    record_file(rn_path, "docs/store/v1.5.2/google_play/release_notes_ko-en-zh-CN.txt")
    if rn_path.is_file():
        rn_text = rn_path.read_text(encoding="utf-8")
        for tag in ["ko-KR", "en-US", "zh-CN"]:
            m = re.search(rf"<{tag}>\s*(.*?)\s*</{tag}>", rn_text, re.DOTALL)
            require(m is not None, f"release_notes missing <{tag}> block")
            if m:
                inner = m.group(1).strip()
                metrics["release_notes"][tag] = len(inner)
                require(0 < len(inner) <= 500, f"release_notes <{tag}> len={len(inner)} exceeds 500")

    # 5. Screenshots (36 = 2 platforms x 3 locales x 6 scenes)
    for platform in ["pc", "mobile"]:
        for loc in ["ko", "en", "zh_CN"]:
            for name in SHOT_NAMES:
                p = MARKETING_DIR / "screenshots" / platform / loc / name
                rel_label = f"marketing/v1.5.2/screenshots/{platform}/{loc}/{name}"
                record_file(p, rel_label)
                if p.is_file():
                    im = Image.open(p)
                    im.load()
                    require(im.format == "PNG", f"{rel_label}: expected PNG")
                    require(im.mode == "RGB", f"{rel_label}: expected RGB mode, got {im.mode}")
                    require(im.size == (1920, 1080), f"{rel_label}: expected 1920x1080, got {im.size}")
                    stddev = sum(ImageStat.Stat(im).stddev) / 3.0
                    require(stddev > 10.0, f"{rel_label}: image appears blank (stddev={stddev:.2f})")
                    metrics["screenshots"][f"{platform}/{loc}/{name}"] = {"size": list(im.size), "stddev": round(stddev, 2)}

    # 6. Steam announcement artwork (6 = 3 locales x cover/header)
    for loc in ["ko", "en", "zh_CN"]:
        for kind, expected_size in [("cover", (800, 450)), ("header", (1920, 622))]:
            fname = f"steam_v152_{kind}_{loc}_{expected_size[0]}x{expected_size[1]}.png"
            p = MARKETING_DIR / "steam_artwork" / fname
            rel_label = f"marketing/v1.5.2/steam_artwork/{fname}"
            record_file(p, rel_label)
            if p.is_file():
                im = Image.open(p)
                im.load()
                require(im.format == "PNG" and im.mode == "RGB", f"{rel_label}: expected RGB PNG")
                require(im.size == expected_size, f"{rel_label}: expected {expected_size}, got {im.size}")
                metrics["steam_artwork"][fname] = list(im.size)

    # 7. Contact sheets (7)
    for sheet_name in ["PC_KO.png", "PC_EN.png", "PC_ZH_CN.png", "MOBILE_KO.png", "MOBILE_EN.png", "MOBILE_ZH_CN.png", "STEAM_ARTWORK_OVERVIEW.png"]:
        p = MARKETING_DIR / "contact_sheets" / sheet_name
        record_file(p, f"marketing/v1.5.2/contact_sheets/{sheet_name}")

    result = {
        "result": "PASS" if not errors else "FAIL",
        "version": "1.5.2",
        "screenshot_count": len(metrics["screenshots"]),
        "steam_artwork_count": len(metrics["steam_artwork"]),
        "metrics": metrics,
        "errors": errors,
    }
    (STORE_DIR / "asset_manifest.json").write_text(
        json.dumps({"version": "1.5.2", "files": manifest_rows}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    (STORE_DIR / "validation.json").write_text(
        json.dumps(result, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    return result


if __name__ == "__main__":
    res = validate()
    print(json.dumps({k: res[k] for k in ["result", "version", "screenshot_count", "steam_artwork_count", "errors"]}, ensure_ascii=False))
    raise SystemExit(0 if res["result"] == "PASS" else 1)
