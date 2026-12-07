"""0172 serial debug exports; no release signing, Gradle or remote operations."""
from pathlib import Path
import argparse
import json
import msvcrt
import re
import shutil
import sys
import run_android_0171 as runner

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / "tmp/android_0172"
sys.path.insert(0, str(ROOT / "tools"))
import android_export


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("profile", choices=["before", "after"])
    parser.add_argument("--probe", action="store_true")
    parser.add_argument("--reuse", action="store_true")
    args = parser.parse_args()
    WORK.mkdir(parents=True, exist_ok=True)
    runner.WORK = WORK
    stage = WORK / (args.profile + "_stage")
    if not args.reuse:
        if stage.exists():
            raise ValueError("Existing stage preserved; pass --reuse")
        count = android_export.prepare_stage(ROOT, stage, optimize_assets=args.profile == "after")
        print(json.dumps(dict(profile=args.profile, illustrations=count)), flush=True)
    text = (stage / "project.godot").read_text(encoding="utf-8")
    # Migrate the initial local candidate's diagnostic out of exportable resources.
    diagnostic = stage / "android_asset_profile.json"
    if diagnostic.exists():
        shutil.move(str(diagnostic), str(stage / ".godot/android_asset_profile.json"))
    scene = "res://scenes/main/Main.tscn"
    if args.probe:
        target = stage / "scripts/qa/Android0172PerfTest.gd"
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ROOT / "tools/tests/Android0172PerfTest.gd", target)
        shutil.copy2(ROOT / "tools/tests/Android0172PerfTest.gd.uid", target.with_suffix(".gd.uid"))
        scene = "res://scenes/qa/Android0172PerfTest.tscn"
        path = stage / scene.removeprefix("res://")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text('[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://scripts/qa/Android0172PerfTest.gd" id="1"]\n[node name="Android0172PerfTest" type="Node"]\nscript = ExtResource("1")\n', encoding="utf-8")
    else:
        for relative in ["scripts/qa/Android0172PerfTest.gd", "scripts/qa/Android0172PerfTest.gd.uid", "scenes/qa/Android0172PerfTest.tscn"]:
            (stage / relative).unlink(missing_ok=True)
    text = re.sub(r'run/main_scene="[^"]+"', f'run/main_scene="{scene}"', text)
    (stage / "project.godot").write_text(text, encoding="utf-8")
    presets = stage / "export_presets.cfg"
    presets.write_text(presets.read_text(encoding="utf-8").replace("architectures/x86_64=false", "architectures/x86_64=true"), encoding="utf-8")
    label = args.profile + ("_probe" if args.probe else "_debug")
    code = runner.run(label + "_import", stage, ["--headless", "--editor", "--import"], isolated=False, timeout=1200)
    if code:
        return code
    apk = WORK / ("mawangcastle-1.3.1-0172-" + label + ".apk")
    code = runner.run(label + "_export", stage, ["--headless", "--export-debug", "Android", str(apk)], isolated=False, timeout=1200)
    if code:
        return code
    print(json.dumps(dict(apk=apk.name, bytes=apk.stat().st_size)), flush=True)
    return 0


if __name__ == "__main__":
    WORK.mkdir(parents=True, exist_ok=True)
    with (WORK / "build.lock").open("a+b") as lock:
        lock.seek(0); lock.write(b"0"); lock.flush(); lock.seek(0)
        msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
        raise SystemExit(main())
