#!/usr/bin/env python3
"""Generate v1.5.2 trilingual PC/Mobile store screenshots, Steam artwork, and QA contact sheets."""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

import psutil
from PIL import Image, ImageDraw, ImageFont

REPO_ROOT = Path(__file__).resolve().parents[2]
WORKSPACE_ROOT = REPO_ROOT.parent
MARKETING_DIR = WORKSPACE_ROOT / "marketing" / "v1.5.2"
CAPTURE_TMP = REPO_ROOT / "tmp" / "v152_stage5_capture"
KEYART_PATH = REPO_ROOT / "assets" / "ui" / "v1213" / "title_monster_court.png"
FONT_KO_EN = REPO_ROOT / "assets" / "fonts" / "NEXON_Maplestory_Bold.otf"
FONT_ZH = Path("C:/Windows/Fonts/msyhbd.ttc")
FONT_ZH_FALLBACK = REPO_ROOT / "assets" / "fonts" / "NotoSansCJKkr-Regular.otf"
FONT_CAPTION = Path("C:/Windows/Fonts/malgun.ttf")

SHOT_NAMES = [
    "01_demon_powers_battle.png",
    "02_telegraph_counter.png",
    "03_road_traps_synergy.png",
    "04_castle_life_decorations.png",
    "05_endings_archive_e18.png",
    "06_cycle_hearts_extension.png",
]


def godot_engines():
    return [
        p for p in psutil.process_iter(["pid", "name", "cmdline"])
        if "godot" in (p.info["name"] or "").lower()
    ]


def godot_exe() -> str:
    wrapper = shutil.which("godot.cmd")
    if wrapper:
        match = re.search(r'"([^"\r\n]+\.exe)"', Path(wrapper).read_text(encoding="utf-8", errors="replace"))
        if match:
            return match.group(1).replace("_console.exe", ".exe")
    fallback = r"D:\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64.exe"
    if Path(fallback).is_file():
        return fallback
    raise FileNotFoundError("Could not locate Godot 4.6.3 executable")


def run_capture(locale: str, platform: str) -> list[str]:
    out_dir = MARKETING_DIR / "screenshots" / platform / locale
    out_dir.mkdir(parents=True, exist_ok=True)
    exe = godot_exe()
    began = time.monotonic()

    while True:
        while len(godot_engines()) >= 3:
            if time.monotonic() - began > 3600:
                raise TimeoutError("Godot capacity wait exceeded 60 minutes")
            print("[CAPACITY] 3+ Godot processes active; waiting 60s...", flush=True)
            time.sleep(60)

        profile = CAPTURE_TMP / f"profile_{platform}_{locale}"
        env = os.environ.copy()
        env.update(
            APPDATA=str(profile / "appdata"),
            LOCALAPPDATA=str(profile / "localappdata"),
            MAWANG_DISABLE_STEAM="1",
            MAWANG_BALANCE_CURRENT="1",
        )
        (profile / "appdata").mkdir(parents=True, exist_ok=True)
        (profile / "localappdata").mkdir(parents=True, exist_ok=True)

        user_args = [
            f"locale={locale}",
            f"platform={platform}",
            f"out_dir={out_dir.as_posix()}",
        ]
        if platform == "mobile":
            user_args.append("--mobile-touch-ui")

        cmd = [
            exe,
            "--path", str(REPO_ROOT),
            "--borderless",
            "--position", "0,0",
            "--resolution", "1920x1080",
            "--audio-driver", "Dummy",
            "--scene", "res://tools/tests/V152Stage5StoreCapture.tscn",
            "--",
            *user_args,
        ]

        log_dir = CAPTURE_TMP / "logs"
        log_dir.mkdir(parents=True, exist_ok=True)
        stdout_path = log_dir / f"{platform}_{locale}_stdout.log"
        stderr_path = log_dir / f"{platform}_{locale}_stderr.log"

        overflow = False
        with stdout_path.open("w", encoding="utf-8") as stdout_f, stderr_path.open("w", encoding="utf-8") as stderr_f:
            proc = subprocess.Popen(cmd, cwd=REPO_ROOT, env=env, stdout=stdout_f, stderr=stderr_f)
            run_started = time.monotonic()
            try:
                while proc.poll() is None:
                    if len(godot_engines()) > 3:
                        overflow = True
                        proc.kill()
                        break
                    diag = stderr_path.read_text(encoding="utf-8", errors="replace")
                    if "SCRIPT ERROR" in diag or (time.monotonic() - run_started > 180):
                        proc.kill()
                        break
                    time.sleep(0.25)
                proc.wait(timeout=10)
            finally:
                if proc.poll() is None:
                    proc.kill()
                    proc.wait()

        if overflow:
            print(f"[CAPACITY_RETRY] {platform}/{locale} overflowed; sleeping 60s", flush=True)
            time.sleep(60)
            continue

        stderr_text = stderr_path.read_text(encoding="utf-8", errors="replace").strip()
        stdout_text = stdout_path.read_text(encoding="utf-8", errors="replace")
        if proc.returncode != 0 or "SCRIPT ERROR" in stderr_text:
            raise RuntimeError(
                f"Capture failed for {platform}/{locale} (exit={proc.returncode}):\n{stderr_text}\n{stdout_text[-1000:]}"
            )
        print(f"[CAPTURE_OK] {platform}/{locale} -> {out_dir}", flush=True)
        break

    results = []
    for name in SHOT_NAMES:
        p = out_dir / name
        if not p.is_file():
            raise FileNotFoundError(f"Missing captured screenshot: {p}")
        im = Image.open(p).convert("RGB")
        if im.size != (1920, 1080):
            im = im.resize((1920, 1080), Image.Resampling.LANCZOS)
        im.save(p, format="PNG")
        results.append(str(p))
    return results


def cover_crop(image: Image.Image, target_size: tuple[int, int], center: tuple[float, float] = (0.5, 0.44)) -> Image.Image:
    w, h = target_size
    scale = max(w / image.width, h / image.height)
    resized = image.resize((round(image.width * scale), round(image.height * scale)), Image.Resampling.LANCZOS)
    cx = round(center[0] * resized.width)
    cy = round(center[1] * resized.height)
    left = min(max(cx - w // 2, 0), resized.width - w)
    top = min(max(cy - h // 2, 0), resized.height - h)
    return resized.crop((left, top, left + w, top + h))


def draw_title_block(canvas: Image.Image, locale: str, is_header: bool) -> Image.Image:
    out = canvas.convert("RGBA")
    draw = ImageDraw.Draw(out)
    w, h = out.size

    if locale == "ko":
        lines = ["마왕님,", "마왕성은 누가 지켜요?"]
        font_path = str(FONT_KO_EN)
        sizes = (66, 56) if not is_header else (106, 92)
        ys = (44, 122) if not is_header else (78, 200)
        stroke = 7 if not is_header else 11
    elif locale == "en":
        lines = ["Who Guards", "the Demon Castle?"]
        font_path = str(FONT_KO_EN)
        sizes = (64, 58) if not is_header else (104, 94)
        ys = (44, 120) if not is_header else (78, 198)
        stroke = 7 if not is_header else 11
    else:
        lines = ["谁来守护", "魔王城？"] if not is_header else ["谁来守护魔王城？"]
        font_path = str(FONT_ZH if FONT_ZH.is_file() else FONT_ZH_FALLBACK)
        sizes = (64, 68) if not is_header else (112,)
        ys = (42, 118) if not is_header else (130,)
        stroke = 7 if not is_header else 11

    fills = ["#fff2c4", "#f4c864"] if len(lines) == 2 else ["#fff2c4"]
    for idx, line in enumerate(lines):
        font = ImageFont.truetype(font_path, sizes[idx])
        box = draw.textbbox((0, 0), line, font=font, stroke_width=stroke)
        x = (w - (box[2] - box[0])) // 2
        y = ys[idx]
        draw.text(
            (x + (4 if not is_header else 6), y + (6 if not is_header else 10)),
            line,
            font=font,
            fill=(0, 0, 0, 175),
            stroke_width=stroke + 2,
            stroke_fill=(18, 6, 30, 170),
        )
        draw.text(
            (x, y),
            line,
            font=font,
            fill=fills[idx],
            stroke_width=stroke,
            stroke_fill="#2f1244",
        )
    return out.convert("RGB")


def generate_steam_artwork() -> list[str]:
    art_dir = MARKETING_DIR / "steam_artwork"
    art_dir.mkdir(parents=True, exist_ok=True)
    base = Image.open(KEYART_PATH).convert("RGB")
    generated = []
    for locale in ["ko", "en", "zh_CN"]:
        cover_img = draw_title_block(cover_crop(base, (800, 450), (0.5, 0.45)), locale, is_header=False)
        cover_path = art_dir / f"steam_v152_cover_{locale}_800x450.png"
        cover_img.save(cover_path, format="PNG")
        generated.append(str(cover_path))

        header_img = draw_title_block(cover_crop(base, (1920, 622), (0.5, 0.41)), locale, is_header=True)
        header_path = art_dir / f"steam_v152_header_{locale}_1920x622.png"
        header_img.save(header_path, format="PNG")
        generated.append(str(header_path))
    print(f"[STEAM_ART_OK] generated {len(generated)} artworks in {art_dir}", flush=True)
    return generated


def build_contact_sheets() -> list[str]:
    sheets_dir = MARKETING_DIR / "contact_sheets"
    sheets_dir.mkdir(parents=True, exist_ok=True)
    font = ImageFont.truetype(str(FONT_CAPTION if FONT_CAPTION.is_file() else FONT_KO_EN), 22)
    created = []

    for platform in ["pc", "mobile"]:
        for locale in ["ko", "en", "zh_CN"]:
            folder = MARKETING_DIR / "screenshots" / platform / locale
            thumb_w, thumb_h = 600, 338
            pad = 16
            header_h = 54
            label_h = 34
            cols, rows = 3, 2
            sheet = Image.new(
                "RGB",
                (cols * thumb_w + (cols + 1) * pad, header_h + rows * (thumb_h + label_h) + pad),
                (18, 16, 26),
            )
            draw = ImageDraw.Draw(sheet)
            draw.text((pad, 14), f"v1.5.2 Store Captures - {platform.upper()} / {locale} (1920x1080)", fill="#ffe5a3", font=font)
            for idx, name in enumerate(SHOT_NAMES):
                im = Image.open(folder / name).convert("RGB")
                im.thumbnail((thumb_w, thumb_h), Image.Resampling.LANCZOS)
                x = pad + (idx % cols) * (thumb_w + pad)
                y = header_h + (idx // cols) * (thumb_h + label_h)
                sheet.paste(im, (x, y))
                draw.text((x, y + thumb_h + 4), name, fill="#e6e0ec", font=font)
            out_path = sheets_dir / f"{platform.upper()}_{locale.upper()}.png"
            sheet.save(out_path, format="PNG")
            created.append(str(out_path))

    # Steam artwork overview sheet
    art_dir = MARKETING_DIR / "steam_artwork"
    sheet = Image.new("RGB", (1840, 1080), (18, 16, 26))
    draw = ImageDraw.Draw(sheet)
    draw.text((20, 14), "v1.5.2 Steam Announcement Artwork (Covers 800x450 & Headers 1920x622)", fill="#ffe5a3", font=font)
    for row_idx, locale in enumerate(["ko", "en", "zh_CN"]):
        y = 60 + row_idx * 335
        cov = Image.open(art_dir / f"steam_v152_cover_{locale}_800x450.png").convert("RGB")
        cov.thumbnail((520, 293), Image.Resampling.LANCZOS)
        hdr = Image.open(art_dir / f"steam_v152_header_{locale}_1920x622.png").convert("RGB")
        hdr.thumbnail((1220, 293), Image.Resampling.LANCZOS)
        sheet.paste(cov, (20, y))
        sheet.paste(hdr, (580, y))
        draw.text((20, y + 298), f"{locale} cover (800x450) & header (1920x622)", fill="#e6e0ec", font=font)
    art_sheet = sheets_dir / "STEAM_ARTWORK_OVERVIEW.png"
    sheet.save(art_sheet, format="PNG")
    created.append(str(art_sheet))
    print(f"[SHEETS_OK] generated {len(created)} contact sheets in {sheets_dir}", flush=True)
    return created


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--artwork-only", action="store_true")
    parser.add_argument("--captures-only", action="store_true")
    args = parser.parse_args()

    if not args.artwork_only:
        for platform in ["pc", "mobile"]:
            for locale in ["ko", "en", "zh_CN"]:
                run_capture(locale, platform)
    if not args.captures_only:
        generate_steam_artwork()
    build_contact_sheets()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
