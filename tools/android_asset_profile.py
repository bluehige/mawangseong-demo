"""Android-only import profile. Apply strictly to a disposable project copy."""
from pathlib import Path
import re


def apply_android_asset_profile(stage: Path, source: Path) -> list[dict]:
    stage, source = stage.resolve(), source.resolve()
    if stage == source or not stage.is_relative_to(source / "tmp"):
        raise ValueError("Android asset overrides require a copy under source/tmp")
    rows = []
    for imported in sorted((stage / "assets").rglob("*.png.import")):
        relative = imported.relative_to(stage)
        if relative.parts[1] == "source":
            continue
        image = imported.with_suffix("")
        if image.stat().st_size < 128 * 1024:
            continue
        text = imported.read_text(encoding="utf-8")
        # Atlas coordinates are authored in source pixels: never resize map sheets.
        vram = relative.parts[1] == "maps" and image.stat().st_size >= 1024 * 1024
        mode = 2 if vram else 1
        size = 1280 if any(p in relative.parts for p in ("portraits", "endings", "backgrounds", "regions", "onboarding", "v1213")) else 0
        if relative.parts[1] == "maps":
            size = 0
        for key, value in [("compress/mode", mode), ("compress/lossy_quality", 0.9), ("process/size_limit", size)]:
            text, count = re.subn(r"(?m)^" + re.escape(key) + r"=.*$", f"{key}={value}", text)
            if count != 1:
                raise ValueError(f"Missing/duplicate {key}: {relative}")
        imported.write_text(text, encoding="utf-8", newline="\n")
        rows.append(dict(path=image.relative_to(stage).as_posix(), mode=mode, size_limit=size, quality=0.9))
    return rows
