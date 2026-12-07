"""0170 staging procedure, extended with isolated Android/Windows touch probes.

Only debug APKs and local Windows probes. No key creation, AAB or remote actions.
"""
from pathlib import Path
import argparse
import json
import re
import shutil
import subprocess
import sys

from run_android_0171 import ROOT, WORK, run

sys.path.insert(0, str(ROOT / "tools"))
import android_export
from mobile_web_export import _copy_ignore, discover_mobile_imports

def stage_copy(stage: Path, mobile: bool):
    if stage.exists():
        raise RuntimeError(f"Preserve existing stage; use --reuse or a new --stage: {stage}")
    if mobile:
        # 0170 used the actual count in memory; the legacy 173-contract is 0172.
        android_export.EXPECTED_IMPORT_COUNT = len(discover_mobile_imports(ROOT))
        count = android_export.prepare_stage(ROOT, stage)
        print(json.dumps(dict(staged_illustrations=count, legacy_expected=173)), flush=True)
    else:
        ignore_assets = _copy_ignore(ROOT)
        def ignore(directory, names):
            ignored = ignore_assets(directory, names)
            if Path(directory) == ROOT:
                ignored.update(set(names) - {"assets", "data", "scenes", "scripts", "project.godot", "export_presets.cfg"})
            return ignored
        shutil.copytree(ROOT, stage, ignore=ignore)
        path = stage / "project.godot"
        text = re.sub(r'\[editor_plugins\]\s+enabled=.*', '[editor_plugins]\n\nenabled=PackedStringArray()', path.read_text(encoding="utf-8"))
        path.write_text(text, encoding="utf-8")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("target", choices=["android", "windows"])
    parser.add_argument("--probe", action="store_true")
    parser.add_argument("--emulator", action="store_true", help="Include x86_64 alongside arm64 in the normal debug APK")
    parser.add_argument("--stage", type=Path, required=True)
    parser.add_argument("--reuse", action="store_true")
    args = parser.parse_args()
    if subprocess.check_output(["git", "branch", "--show-current"], cwd=ROOT, text=True).strip() != "codex/v131-android2":
        raise RuntimeError("0171 must stay on codex/v131-android2")
    stage = args.stage.resolve()
    if not stage.is_relative_to(ROOT / "tmp") or stage == ROOT / "tmp":
        raise ValueError("Stage must be strictly inside this worktree's tmp directory")
    if not args.reuse:
        stage_copy(stage, args.target == "android")
    else:
        for path in (ROOT / "scripts").rglob("*.gd"):
            destination = stage / path.relative_to(ROOT)
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(path, destination)
    project = stage / "project.godot"
    text = project.read_text(encoding="utf-8")
    main_scene = "res://scenes/main/Main.tscn"
    if args.probe:
        script = stage / "scripts/qa/Android0171TouchTest.gd"
        script.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ROOT / "tools/tests/Android0171TouchTest.gd", script)
        scene = stage / "scenes/qa/Android0171TouchTest.tscn"
        scene.parent.mkdir(parents=True, exist_ok=True)
        scene.write_text((ROOT / "tools/tests/Android0171TouchTest.tscn").read_text().replace("res://tools/tests/", "res://scripts/qa/"), encoding="utf-8")
        main_scene = "res://scenes/qa/Android0171TouchTest.tscn"
    else:
        for relative in ["scripts/qa/Android0171TouchTest.gd", "scripts/qa/Android0171TouchTest.gd.uid", "scenes/qa/Android0171TouchTest.tscn"]:
            (stage / relative).unlink(missing_ok=True)
    text = re.sub(r'run/main_scene="[^"]+"', f'run/main_scene="{main_scene}"', text)
    project.write_text(text, encoding="utf-8")
    if args.target == "android":
        presets = stage / "export_presets.cfg"
        text = presets.read_text(encoding="utf-8")
        text = text.replace("architectures/x86_64=false", "architectures/x86_64=true") if args.probe or args.emulator else text.replace("architectures/x86_64=true", "architectures/x86_64=false")
        presets.write_text(text, encoding="utf-8")
    label = args.target + ("_probe" if args.probe else "_debug")
    code = run(label+"_import", stage, ["--headless", "--editor", "--import"], isolated=False)
    if code: return code
    extension = ".apk" if args.target == "android" else ".exe"
    output = WORK / ("mawangcastle-1.3.1-0171-"+label+extension)
    export_flag = "--export-debug" if args.target=="android" else "--export-release"
    code = run(label+"_export", stage, ["--headless", export_flag, "Android" if args.target=="android" else "Windows Desktop", str(output)], isolated=False)
    if code: return code
    print(json.dumps(dict(output=str(output), bytes=output.stat().st_size, probe=args.probe)), flush=True)
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
