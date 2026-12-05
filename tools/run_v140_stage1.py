"""Serial headless stage-1 checks; never opens the player's user-data directory."""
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

sys.dont_write_bytecode = True

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / os.environ.get("MAWANG_QA_OUTPUT", "tmp/v140_stage1")


def engines():
    return [p for p in psutil.process_iter(["pid", "name", "cmdline"])
            if "godot" in (p.info["name"] or "").lower()]


def owned():
    return [p for p in engines() if str(ROOT).lower() in
            " ".join(p.info["cmdline"] or []).lower()]


def run(scene, args=(), wait_minutes=60):
    assert wait_minutes > 0, "Capacity wait must be positive"
    assert not owned(), "This worktree already owns Godot"
    started = time.monotonic()
    while len(engines()) >= 3:
        if time.monotonic() - started >= wait_minutes*60:
            raise TimeoutError(f"Godot capacity wait exceeded {wait_minutes} minutes")
        print("Waiting 60 seconds: PC Godot capacity is full", flush=True)
        time.sleep(60)
    folder = OUT / scene / str(time.time_ns())
    folder.mkdir(parents=True, exist_ok=True)
    project_root = ROOT
    if scene == "V140Stage5ATest" and "gui_profiles=true" in args:
        from prepare_v140_day12_snapshot import copy_gui_profiles
        copy_gui_profiles()
    if scene == "V140Stage5ADay12Historical":
        from prepare_v140_day12_snapshot import prepare_snapshot
        revision = next((arg.split('=',1)[1] for arg in args if arg.startswith('snapshot=')), '29990e4c')
        project_root = prepare_snapshot(revision)
    wrapper = Path(shutil.which("godot.cmd"))
    exe = re.search(r'"([^"\r\n]+\.exe)"', wrapper.read_text()).group(1)
    exe = exe.replace("_console.exe", ".exe")
    env = os.environ.copy()
    # Existing tests assert their own isolation marker; keep all markers here.
    profile = folder / "skill_action_review_v131_difficulty_v132_ux_release_v130r_b04_profile"
    env.update(APPDATA=str(profile / "appdata"), LOCALAPPDATA=str(profile / "localappdata"),
               MAWANG_DISABLE_STEAM="1", MAWANG_BALANCE_CURRENT="1")
    for key in ["APPDATA", "LOCALAPPDATA"]:
        Path(env[key]).mkdir(parents=True, exist_ok=True)
    for name in ["v131_difficulty", "v130_m6"]:
        (ROOT / "tmp" / name).mkdir(exist_ok=True)
    cmd = [exe, "--path", str(project_root), "--headless", "--audio-driver", "Dummy",
           "--rendering-method", "gl_compatibility", "--scene",
           f"res://tools/tests/{scene}.tscn", "--", *args]
    if "engine_verbose=true" in args:
        cmd.insert(1, "--verbose")
    if scene == "V140PromotionImport":
        # Required preprocessing for newly copied textures; same ownership,
        # capacity, isolation and error checks as every headless test.
        cmd = [exe, "--path", str(ROOT), "--headless", "--editor", "--import"]
    peak = 0
    capacity_overflow = False
    # Historical preparation can take time: recheck immediately before launch.
    capacity_started = time.monotonic()
    while len(engines()) >= 3:
        if time.monotonic()-capacity_started >= wait_minutes*60: raise TimeoutError(f"Godot capacity wait exceeded {wait_minutes} minutes")
        print("Waiting 60 seconds: PC Godot capacity is full", flush=True)
        time.sleep(60)
    assert not owned(), "This worktree already owns Godot"
    started = time.monotonic()
    with (folder / "stdout.log").open("w", encoding="utf-8") as stdout, \
         (folder / "stderr.log").open("w", encoding="utf-8") as stderr:
        proc = subprocess.Popen(cmd, cwd=project_root, env=env, stdout=stdout, stderr=stderr,
                                creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            while proc.poll() is None:
                total = len(engines())
                peak = max(peak, total)
                if total > 3:
                    capacity_overflow = True
                    proc.kill()  # Only the Godot launched by this invocation.
                    break
                diagnostic = (folder / "stderr.log").read_text(encoding="utf-8", errors="replace")
                if "SCRIPT ERROR" in diagnostic or time.monotonic() - started > 1200:
                    proc.kill()  # Only the process launched by this invocation.
                    break
                time.sleep(.25)
            proc.wait(timeout=10)
        finally:
            if proc.poll() is None:
                proc.kill()
                proc.wait()
    diagnostic = (folder / "stderr.log").read_text(encoding="utf-8", errors="replace")
    unexpected = diagnostic
    if scene == "V122SaveProgressionTest":
        # The existing corruption/recovery test deliberately inspects {broken
        # three times. Preserve its engine messages, rejecting every other error.
        unexpected = re.sub(
            r"ERROR: Parse JSON failed\. Error at line 0: Expected key\n(?:[ \t].*\n)*",
            "", diagnostic)
    result = dict(scene=scene, exit_code=proc.returncode, seconds=round(time.monotonic()-started, 2),
                  peak_pc_godot=peak, capacity_overflow=capacity_overflow, owned_after=len(owned()), stderr=diagnostic,
                  unexpected_stderr=unexpected, args=list(args))
    (folder / "run.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    (OUT / scene / "latest.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    summary = dict(result)
    summary["stderr_bytes"] = len(diagnostic.encode("utf-8"))
    # Full diagnostics remain in run.json and stderr.log, without flooding a
    # coordinator's console when one engine error repeats through UI callbacks.
    for key in ("stderr", "unexpected_stderr"):
        if len(summary[key]) > 3000:
            summary[key] = "[See stderr.log for full diagnostics]\n" + summary[key][-3000:]
    print(json.dumps(summary), flush=True)
    print((folder / "stdout.log").read_text(encoding="utf-8", errors="replace")[-1800:], flush=True)
    return int(proc.returncode != 0 or capacity_overflow or bool(unexpected.strip()) or bool(owned()))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("scene", nargs="?", default="V140Stage1Test")
    parser.add_argument("--wait-minutes", type=int, default=60)
    parser.add_argument("args", nargs="*")
    options = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    if options.scene == "V140Stage5GTest":
        # Differential oracle: the unchanged pre-resource-pressure ration service.
        (OUT / "LegacyFoodBeforeG.gd").write_bytes(subprocess.check_output(
            ["git", "show", "875a8784:scripts/systems/MonsterFoodService.gd"], cwd=ROOT))
    original = subprocess.check_output(["git", "show", "0303ffb9:scripts/combat/WaveManager.gd"], cwd=ROOT)
    (OUT / "LegacyWaveManager.gd").write_bytes(original.replace(b"class_name WaveManager", b""))
    if options.scene == "V140Stage4BattleProbe":
        legacy = subprocess.check_output(
            ["git", "show", "b043c320:scripts/game/ApprovedBattleController.gd"], cwd=ROOT)
        (OUT / "Stage4LegacyController.gd").write_bytes(legacy)
        fast = (ROOT / "tools/tests/V130RB04FastController.gd").read_text(encoding="utf-8")
        (OUT / "Stage4LegacyFastController.gd").write_text(fast.replace(
            'extends "res://scripts/game/ApprovedBattleController.gd"',
            'extends "res://tmp/v140_stage1/Stage4LegacyController.gd"'), encoding="utf-8")
    raise SystemExit(run(options.scene, options.args, wait_minutes=options.wait_minutes))
