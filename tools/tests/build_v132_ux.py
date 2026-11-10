"""Local UX0176 exports. Serial engine child, isolated staging and save profiles."""
from pathlib import Path
import argparse
import json
import re
import shutil
import subprocess
import sys

import run_android_0171 as runner

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / "tmp/v132_ux"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("target", choices=["windows", "android"])
    parser.add_argument("--qa", action="store_true")
    parser.add_argument("--prepare-only", action="store_true")
    parser.add_argument("--ux-b", action="store_true", help="Build UX0176b into its own artifact directory")
    parser.add_argument("--ux-c", action="store_true", help="Build UX0176c with a separate save sandbox")
    args = parser.parse_args()
    global WORK
    if args.ux_c:
        WORK = ROOT / "tmp/v132_ux_c"
    elif args.ux_b:
        WORK = ROOT / "tmp/v132_ux_b"
    WORK.mkdir(parents=True, exist_ok=True)
    if subprocess.check_output(["git", "branch", "--show-current"], cwd=ROOT, text=True).strip() != "codex/v132-ux":
        raise RuntimeError("UX0176 only runs on codex/v132-ux")
    stage = WORK / (args.target + "_stage")
    if not stage.exists():
        cache = ROOT / ("tmp/android_0172h/stage" if args.target == "android" else "tmp/android_0171/pc_stage")
        if cache.exists():
            shutil.copytree(cache, stage)
        else:
            sys.path.insert(0, str(ROOT / "tools"))
            import android_export
            from build_android_0171 import stage_copy
            if args.target == "android":
                android_export.prepare_stage(ROOT, stage)
            else:
                stage_copy(stage, False)
    for directory in ["scripts", "scenes", "data"]:
        for source in (ROOT / directory).rglob("*"):
            if source.is_file():
                destination = stage / source.relative_to(ROOT)
                destination.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(source, destination)
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    project = re.sub(r'\[editor_plugins\]\s+enabled=.*', '[editor_plugins]\n\nenabled=PackedStringArray()', project)
    if args.target == "android":
        project = project.replace("[rendering]", "[rendering]\ntextures/vram_compression/import_etc2_astc=true")
    # All gameplay storage, including startup autoloads, stays inside this sandbox.
    # The packaged test build is usable without touching a previous installation's saves.
    for source in (stage / "scripts").rglob("*.gd"):
        text = source.read_text(encoding="utf-8-sig")
        sandbox = "0176c_sandbox" if args.ux_c else "0176_sandbox"
        text = re.sub(r'user://(?:0172b_sandbox/|0176_sandbox/|0176c_sandbox/)?', 'user://' + sandbox + '/', text)
        source.write_text(text, encoding="utf-8")
    qa = stage / "scripts/qa"
    qa.mkdir(exist_ok=True)
    for directory in [qa, stage / "scenes/qa"]:
        if directory.exists():
            for path in directory.iterdir():
                if path.is_file():
                    path.unlink()
    dependencies = ["tools/tests/V132UX0176Test.gd", "tools/tests/V130RBattleButtonHotfixTest.gd", "tools/tests/V130RFixB01Test.gd", "_mockup/release_audit_v130/Audit.gd"]
    if args.ux_b or args.ux_c:
        dependencies.insert(0, "tools/tests/V132UX0176bTest.gd")
    if args.ux_c:
        dependencies.insert(0, "tools/tests/V132UX0176cTest.gd")
    if args.qa:
        for relative in dependencies:
            source = (ROOT / relative).read_text(encoding="utf-8")
            if args.ux_c:
                source = source.replace('user://0176b/', 'user://0176c/')
                if args.target == "android" and relative.endswith("V132UX0176bTest.gd"):
                    # Keep this owned activity in front until the host restores the normal APK.
                    source = source.replace('\tget_tree().quit(0 if failures.is_empty() else 1)', '\tawait get_tree().create_timer(120).timeout\n\tget_tree().quit(0 if failures.is_empty() else 1)')
            for old in dependencies:
                source = source.replace("res://" + old, "res://scripts/qa/" + Path(old).name)
            (qa / Path(relative).name).write_text(source, encoding="utf-8")
        test_name = "V132UX0176cTest" if args.ux_c else "V132UX0176bTest" if args.ux_b else "V132UX0176Test"
        scene = stage / ("scenes/qa/" + test_name + ".tscn")
        scene.parent.mkdir(exist_ok=True)
        scene.write_text((ROOT / ("tools/tests/" + test_name + ".tscn")).read_text(encoding="utf-8").replace("res://tools/tests/", "res://scripts/qa/"), encoding="utf-8")
        project = re.sub(r'run/main_scene="[^"]+"', 'run/main_scene="res://scenes/qa/' + test_name + '.tscn"', project)
    else:
        # Remove historical probe scripts only in this task's own staging copy.
        for path in qa.iterdir():
            if path.is_file():
                path.unlink()
    sandbox = "0176c_sandbox" if args.ux_c else "0176_sandbox"
    (qa / "UX0176Sandbox.gd").write_text('extends Node\nfunc _enter_tree() -> void:\n\tDirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://' + sandbox + '/"))\n', encoding="utf-8")
    project = project.replace("[autoload]", '[autoload]\nUX0176Sandbox="*res://scripts/qa/UX0176Sandbox.gd"')
    (stage / "project.godot").write_text(project, encoding="utf-8")
    presets = (ROOT / "export_presets.cfg").read_text(encoding="utf-8")
    if args.target == "android":
        presets = presets.replace("architectures/x86_64=false", "architectures/x86_64=true")
        # The base branch now targets a signed AAB; this task needs a debug APK.
        presets = presets.replace("gradle_build/use_gradle_build=true", "gradle_build/use_gradle_build=false")
        presets = presets.replace("gradle_build/export_format=1", "gradle_build/export_format=0")
        # SDK overrides are Gradle-only; the installed APK template supplies them.
        presets = re.sub(r'gradle_build/(min_sdk|target_sdk)="[^"]*"', r'gradle_build/\1=""', presets)
    (stage / "export_presets.cfg").write_text(presets, encoding="utf-8")
    if args.prepare_only:
        print(json.dumps({"stage":str(stage), "prepared":True}), flush=True)
        return 0
    runner.WORK = WORK
    label = args.target + ("_qa" if args.qa else "_debug")
    code = runner.run(label + "_import", stage, ["--headless", "--editor", "--import"], isolated=False, timeout=900)
    if code:
        return code
    output = WORK / ("MawangCastle-UX0176" + ("c" if args.ux_c else "b" if args.ux_b else "") + ("-qa" if args.qa else "") + (".apk" if args.target == "android" else ".exe"))
    code = runner.run(label + "_export", stage, ["--headless", "--export-debug" if args.target == "android" else "--export-release", "Android" if args.target == "android" else "Windows Desktop", str(output)], isolated=False, timeout=900)
    print(json.dumps({"path":str(output), "bytes":output.stat().st_size if output.exists() else 0, "exit_code":code}), flush=True)
    return code


if __name__ == "__main__":
    WORK.mkdir(parents=True, exist_ok=True)
    raise SystemExit(main())
