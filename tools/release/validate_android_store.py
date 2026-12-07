"""Validate the local 0174 store package; never uploads or changes game data."""
from pathlib import Path
import argparse
import hashlib
import json
import sys

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parents[2]
DEFAULT = ROOT.parents[1] / "release/Android-1.3.1-Store"


def validate(package):
    errors, lengths, images = [], {}, []

    def require(condition, message):
        if not condition:
            errors.append(message)

    listing = json.loads((package / "Listing/listing.json").read_text(encoding="utf-8"))
    require(set(listing) == {"ko-KR", "en-US", "zh-CN"}, "Three locales required")
    for locale, values in listing.items():
        lengths[locale] = {}
        for field, maximum in [("title", 30), ("short_description", 80), ("full_description", 4000)]:
            value = values[field]
            lengths[locale][field] = len(value)
            require(0 < len(value) <= maximum, f"{locale}/{field}: length")
            require(not any(s in value for s in ["[h2]", "[img]", "STEAM_APP_IMAGE", "Windows PC"]), f"{locale}/{field}: stale platform markup")
            require((package / "Listing" / locale / (field + ".txt")).read_text("utf-8").rstrip("\n") == value, f"{locale}/{field}: TXT mismatch")
    for file in ["START_HERE_KO.md", "Forms/DATA_SAFETY_KO.md", "Forms/IARC_AND_AUDIENCE_KO.md", "Privacy/PRIVACY_KO.md", "Privacy/PRIVACY_EN.md", "Evidence/SOURCES_KO.md", "Sources/imagegen/SOURCE.md"]:
        require((package / file).is_file(), "Missing " + file)
    for locale in ["ko", "en"]:
        require(len(list((package / "Graphics/phone" / locale).glob("*.png"))) == 6, f"{locale}: six phone screenshots")
    require(len(list((package / "Graphics/tablet/ko").glob("*.png"))) == 2, "Two tablet screenshots")
    for name in ["app_icon.png", "feature_graphic.png"]:
        require((package / "Graphics/common" / name).is_file(), "Missing common graphic " + name)
    require(len(list((package / "Graphics").rglob("*.png"))) == 16, "16 upload graphics required")
    for file in sorted((package / "Graphics").rglob("*.png")):
        im = Image.open(file)
        im.load()
        relative = file.relative_to(package).as_posix()
        require(im.format == "PNG", relative + ": PNG")
        if file.name == "app_icon.png":
            require(im.size == (512, 512) and im.mode == "RGBA", relative + ": icon dimensions/mode")
            require(file.stat().st_size <= 1024 * 1024, relative + ": icon file size")
            require(im.getchannel("A").getextrema() == (255, 255), relative + ": icon must be opaque")
        elif file.name == "feature_graphic.png":
            require(im.size == (1024, 500) and im.mode == "RGB", relative + ": feature dimensions/mode")
        else:
            require(im.mode == "RGB" and 320 <= min(im.size) and max(im.size) <= 3840 and max(im.size) <= 2 * min(im.size), relative + ": Play screenshot specification")
            source = package / "Sources/screenshots" / file.relative_to(package / "Graphics")
            original = Image.open(source).convert("RGB")
            if "/phone/" in relative:
                require(original.size == (2340, 1080) and im.size == (1920, 1080), relative + ": phone source dimensions")
                expected = original.crop((210, 0, 2130, 1080))
            else:
                require(original.size == (2560, 1600) and im.size == original.size, relative + ": tablet dimensions")
                expected = original
            require(im.size == expected.size and ImageChops.difference(im, expected).getbbox() is None, relative + ": pixels differ from documented crop")
        images.append({"path": relative, "size": im.size, "mode": im.mode, "bytes": file.stat().st_size})
    manifest = json.loads((package / "asset_manifest.json").read_text("utf-8"))
    for row in manifest["files"]:
        file = package / row["path"]
        require(file.is_file(), row["path"] + ": missing manifest file")
        if file.is_file():
            require(hashlib.sha256(file.read_bytes()).hexdigest() == row["sha256"], row["path"] + ": checksum")
    result = {"result": "PASS" if not errors else "FAIL", "scope": "Store materials only; not AAB, IARC submission, or Play approval", "lengths": lengths, "images": images, "manifest_files": len(manifest["files"]), "errors": errors}
    (package / "Evidence").mkdir(exist_ok=True)
    (package / "Evidence/validation.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--package", type=Path, default=DEFAULT)
    args = parser.parse_args()
    try:
        result = validate(args.package.resolve())
    except (OSError, ValueError, KeyError) as error:
        print("FAIL: " + str(error))
        sys.exit(1)
    print(json.dumps({k: result[k] for k in ["result", "lengths", "manifest_files", "errors"]}, ensure_ascii=False))
    sys.exit(0 if result["result"] == "PASS" else 1)
