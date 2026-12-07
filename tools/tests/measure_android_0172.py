"""Private API36 emulator, owned PIDs and ADB server; no shared UI or device saves."""
from pathlib import Path
import argparse
import json
import os
import re
import shutil
import socket
import subprocess
import time
from io import BytesIO

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / "tmp/android_0172"
HOME = Path(os.environ["LOCALAPPDATA"]) / "Codex/Mawang0172"
SDK = Path(os.environ["LOCALAPPDATA"]) / "Android/Sdk"
ADB = SDK / "platform-tools/adb.exe"
PORT = "5042"
SERIAL = "127.0.0.1:5583"
AVD = "Mawang0172_API36"
PACKAGE = "com.dklee.mawangcastle"


def command(args, timeout=180, check=True, **kwargs):
    result = subprocess.run([str(x) for x in args], capture_output=True, timeout=timeout,
                            creationflags=subprocess.CREATE_NO_WINDOW, **kwargs)
    if check and result.returncode:
        raise RuntimeError(f"Command failed ({result.returncode}): {args[:5]}: {result.stderr.decode('utf-8', errors='replace')[:500]}")
    return result


def adb(*args, timeout=180, check=True):
    for attempt in range(3):
        try:
            result = command([ADB, "-P", PORT, "-s", SERIAL, *args], timeout=timeout, check=False)
        except subprocess.TimeoutExpired:
            if attempt == 2: raise
            continue
        if result.returncode == 0 or not any(s in result.stderr.lower() for s in [b"offline", b"closed", b"not found"]):
            break
        time.sleep(1)
    if check and result.returncode:
        raise RuntimeError(f"Private ADB failed: {args[:3]}: {result.stderr.decode('utf-8',errors='replace')[:300]}")
    return result


def private_device():
    name = adb("shell", "getprop", "ro.boot.qemu.avd_name").stdout.decode().strip()
    if name != AVD or adb("shell", "getprop", "ro.build.version.sdk").stdout.strip() != b"36":
        raise RuntimeError(f"Refusing to modify device {name}")


def start():
    # Refuse occupied task ports rather than disturbing another emulator/server.
    for port in [5042, 5582, 5583]:
        with socket.socket() as connection:
            if connection.connect_ex(("127.0.0.1", port)) == 0:
                raise RuntimeError(f"Task port already in use: {port}")
    avd_home = HOME / "avd"
    data = avd_home / (AVD + ".avd")
    data.mkdir(parents=True, exist_ok=True)
    config = (ROOT / "tmp/android_0171/avd/Mawang0171_API36.avd/config.ini").read_text(encoding="utf-8")
    config = re.sub(r"(?m)^avd.name=.*$", f"avd.name={AVD}", config)
    config = re.sub(r"(?m)^avd.id=.*$", f"avd.id={AVD}", config)
    config = re.sub(r"(?m)^hw.gpu.enabled=.*$", "hw.gpu.enabled=yes", config)
    config = re.sub(r"(?m)^hw.gpu.mode=.*$", "hw.gpu.mode=host", config)
    (data / "config.ini").write_text(config, encoding="utf-8")
    (avd_home / (AVD + ".ini")).write_text(f"avd.ini.encoding=UTF-8\npath={data}\ntarget=android-36\n", encoding="utf-8")
    env = os.environ.copy()
    env.update(ANDROID_AVD_HOME=str(avd_home), ANDROID_ADB_SERVER_PORT=PORT)
    with (WORK / "emulator.log").open("w", encoding="utf-8") as log:
        process = subprocess.Popen([str(SDK / "emulator/emulator.exe"), "-avd", AVD,
            "-port", "5582", "-no-window", "-no-audio", "-gpu", "host", "-no-snapshot",
            "-no-boot-anim", "-camera-back", "none", "-camera-front", "none"],
            env=env, stdout=log, stderr=subprocess.STDOUT, creationflags=subprocess.CREATE_NO_WINDOW)
    owner = dict(pid=process.pid, avd=AVD, home=str(HOME), port=PORT, serial=SERIAL)
    (WORK / "emulator_owner.json").write_text(json.dumps(owner, indent=2), encoding="utf-8")
    command([ADB, "-P", PORT, "start-server"])
    for _ in range(150):
        if process.poll() is not None:
            raise RuntimeError("Private emulator exited; see emulator.log")
        try:
            command([ADB, "-P", PORT, "connect", SERIAL], check=False, timeout=10)
        except subprocess.TimeoutExpired:
            continue
        boot = adb("shell", "getprop", "sys.boot_completed", check=False, timeout=10)
        if boot.returncode == 0 and boot.stdout.strip() == b"1":
            configure()
            print(json.dumps(dict(started=True, **owner)), flush=True)
            return 0
        time.sleep(1)
    raise RuntimeError("Private emulator boot timed out")


def configure():
    private_device()
    adb("shell", "wm", "size", "1080x2340")
    adb("shell", "wm", "density", "420")
    adb("shell", "settings", "put", "system", "accelerometer_rotation", "0")
    adb("shell", "settings", "put", "system", "user_rotation", "1")
    adb("shell", "settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
    print(json.dumps(dict(configured=AVD)), flush=True)
    return 0


def memory():
    data = adb("shell", "dumpsys", "meminfo", PACKAGE).stdout.decode("utf-8", errors="replace")
    values = {}
    for label, pattern in [("total_pss_kb", r"TOTAL PSS:\s*(\d+)"), ("total_rss_kb", r"TOTAL RSS:\s*(\d+)"),
                           ("native_heap_pss_kb", r"Native Heap:\s*(\d+)"), ("graphics_pss_kb", r"Graphics:\s*(\d+)")]:
        match = re.search(pattern, data)
        values[label] = int(match[1]) if match else None
    return values, data


def measure(profile):
    private_device()
    folder = WORK / "measure" / profile
    folder.mkdir(parents=True, exist_ok=True)
    apk = WORK / ("mawangcastle-1.3.1-0172-" + profile + "_probe.apk")
    install = HOME / (profile + ".apk")
    shutil.copy2(apk, install)
    adb("shell", "am", "force-stop", PACKAGE)
    adb("install", "-r", "--no-streaming", str(install), timeout=300)
    # This emulator is created solely by 0172. No physical/shared-device storage.
    adb("shell", "pm", "clear", PACKAGE)
    adb("logcat", "-c")
    activity = adb("shell", "cmd", "package", "resolve-activity", "--brief", PACKAGE).stdout.decode().strip().splitlines()[-1]
    start_time = time.monotonic()
    launch = adb("shell", "am", "start", "-W", "-n", activity).stdout.decode()
    phases = []
    previous = ""
    deadline = time.monotonic() + 300
    while time.monotonic() < deadline:
        data = adb("exec-out", "run-as", PACKAGE, "cat", "files/0172/phase.json", check=False)
        try:
            phase = json.loads(data.stdout) if data.returncode == 0 else {}
        except json.JSONDecodeError:
            phase = {}
        id = phase.get("id")
        if id and id != previous:
            previous = id
            phase["launch_to_observed_seconds"] = round(time.monotonic() - start_time, 3)
            if id == "background":
                adb("shell", "input", "keyevent", "KEYCODE_HOME")
                time.sleep(3)
                phase["background_meminfo"], raw = memory()
                (folder / "background_meminfo.txt").write_text(raw, encoding="utf-8")
                adb("shell", "am", "start", "-W", "-n", activity)
                time.sleep(2)
            phase["meminfo"], raw = memory()
            (folder / (id + "_meminfo.txt")).write_text(raw, encoding="utf-8")
            phases.append(phase)
            adb("shell", "run-as", PACKAGE, "touch", "files/0172/continue_" + id)
            print(json.dumps(dict(profile=profile, **phase)), flush=True)
        result = adb("exec-out", "run-as", PACKAGE, "cat", "files/0172/result.json", check=False)
        if result.returncode == 0:
            try:
                report = json.loads(result.stdout)
            except json.JSONDecodeError:
                report = None
            if isinstance(report, dict): break
        time.sleep(.25)
    else:
        raise RuntimeError("Probe timed out; see private logcat")
    for name in ["map.png", "combat.png", "portrait.png", "title.png", "title.json", "samples.json", "result.json"]:
        data = adb("exec-out", "run-as", PACKAGE, "cat", "files/0172/" + name)
        (folder / name).write_bytes(data.stdout)
    log = adb("logcat", "-d", "-s", "godot").stdout.decode("utf-8", errors="replace")
    (folder / "logcat.log").write_text(log, encoding="utf-8")
    errors = re.findall(r"(?:SCRIPT ERROR:|ERROR:).*", log)
    result = dict(profile=profile, phases=phases, launch=launch, report=report, errors=errors[:8])
    (folder / "measurement.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    adb("shell", "am", "force-stop", PACKAGE)
    print(json.dumps(dict(profile=profile, failures=report["failures"], errors=errors[:4], samples=report["samples"])), flush=True)
    return int(bool(report["failures"] or errors))


def stop():
    private_device()
    adb("shell", "am", "force-stop", PACKAGE)
    # Emulator console commands require its console serial, not TCP ADB serial.
    serial = "emulator-5582"
    alias = command([ADB, "-P", PORT, "-s", serial, "shell", "getprop", "ro.boot.qemu.avd_name"])
    if alias.stdout.decode().strip() != AVD:
        raise RuntimeError("Console serial does not belong to this task")
    command([ADB, "-P", PORT, "-s", serial, "emu", "kill"])
    command([ADB, "-P", PORT, "kill-server"])
    print(json.dumps(dict(stopped=AVD)), flush=True)
    return 0


def smoke():
    from PIL import Image
    private_device()
    apk = WORK / "mawangcastle-1.3.1-0172-after_debug.apk"
    install = HOME / "normal.apk"
    shutil.copy2(apk, install)
    adb("install", "-r", "--no-streaming", str(install), timeout=300)
    adb("shell", "pm", "clear", PACKAGE)
    adb("logcat", "-c")
    activity = adb("shell", "cmd", "package", "resolve-activity", "--brief", PACKAGE).stdout.decode().strip().splitlines()[-1]
    launch = adb("shell", "am", "start", "-W", "-n", activity).stdout.decode()
    time.sleep(12)
    image = Image.open(BytesIO(adb("exec-out", "screencap", "-p").stdout))
    image.thumbnail((960, 960), Image.Resampling.LANCZOS)
    image.save(WORK / "normal_title.png")
    log = adb("logcat", "-d", "-s", "godot").stdout.decode("utf-8", errors="replace")
    (WORK / "normal_logcat.log").write_text(log, encoding="utf-8")
    errors = re.findall(r"(?:SCRIPT ERROR:|ERROR:).*", log)
    pid = adb("shell", "pidof", PACKAGE, check=False).stdout.decode().strip()
    result = dict(launch=launch, errors=errors, running_pid=pid, capture="normal_title.png", capture_size=list(image.size))
    (WORK / "normal_smoke.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    adb("shell", "am", "force-stop", PACKAGE)
    print(json.dumps(result), flush=True)
    return int(bool(errors) or not pid)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=["start", "ready", "before", "after", "normal", "stop"])
    args = parser.parse_args()
    WORK.mkdir(parents=True, exist_ok=True)
    raise SystemExit(start() if args.action == "start" else configure() if args.action == "ready" else stop() if args.action == "stop" else smoke() if args.action == "normal" else measure(args.action))
