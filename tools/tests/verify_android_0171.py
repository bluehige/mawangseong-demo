"""Run the 0171 diagnostic APK only on this task's isolated API36 emulator."""
from pathlib import Path
import json
import os
import re
import shutil
import subprocess
import time
from io import BytesIO
from PIL import Image

from run_android_0171 import WORK

ADB = Path(os.environ["LOCALAPPDATA"]) / "Android/Sdk/platform-tools/adb.exe"
SERIAL = "127.0.0.1:5581"
SERVER_PORT = "5039"
PACKAGE = "com.dklee.mawangcastle"

def adb(*args, check=True, timeout=180):
    for attempt in range(4):
        result = subprocess.run([str(ADB), "-P", SERVER_PORT, "-s", SERIAL, *args], stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout, creationflags=subprocess.CREATE_NO_WINDOW)
        if result.returncode==0 or not any(value in result.stderr.lower() for value in [b"offline",b"not found",b"daemon",b"closed",b"protocol"]): break
        time.sleep(1)
    if check and result.returncode:
        raise RuntimeError(f"adb {args[:3]} failed: {result.stderr.decode('utf-8',errors='replace').strip()}")
    return result

def main():
    subprocess.run([str(ADB),"-P",SERVER_PORT,"connect",SERIAL],check=True,stdout=subprocess.PIPE,stderr=subprocess.PIPE,creationflags=subprocess.CREATE_NO_WINDOW)
    adb("wait-for-device",timeout=45)
    if adb("shell", "getprop", "ro.boot.qemu.avd_name").stdout.decode().strip() != "Mawang0171_API36":
        raise RuntimeError("Refusing to install on a different device/AVD")
    if adb("shell", "getprop", "ro.build.version.sdk").stdout.decode().strip() != "36":
        raise RuntimeError("API36 emulator required")
    adb("shell","cmd","overlay","enable","--user","0","com.android.internal.display.cutout.emulation.hole")
    adb("shell","settings","put","secure","immersive_mode_confirmations","confirmed")
    overlays = adb("shell","cmd","overlay","list").stdout.decode("utf-8",errors="replace")
    (WORK/"emulator_insets.txt").write_text("\n".join(line for line in overlays.splitlines() if "cutout" in line or "navbar" in line),encoding="utf-8")
    apk = WORK / "mawangcastle-1.3.1-0171-android_probe.apk"
    install_path = Path(os.environ["LOCALAPPDATA"])/"Codex/Mawang0171/probe.apk"
    install_path.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy2(apk,install_path)
    installed = adb("install", "-r", "--no-streaming", str(install_path), timeout=300)
    print(json.dumps({"install": installed.stdout.decode().strip()}), flush=True)
    activity = adb("shell", "cmd", "package", "resolve-activity", "--brief", PACKAGE).stdout.decode().strip().splitlines()[-1]
    cases = [("phone195",2340,1080,420),("phone20",2400,1080,420),("tablet1610",2560,1600,320),("tablet43",2048,1536,320)]
    results = []
    for name, width, height, density in cases:
        case = WORK / "emulator" / name
        case.mkdir(parents=True, exist_ok=True)
        adb("shell", "am", "force-stop", PACKAGE)
        # This private storage belongs to the task's emulator, never a physical device.
        adb("shell", "run-as", PACKAGE, "rm", "-f", "files/0171/result.json", "files/0171/03_day1.png")
        adb("shell", "wm", "size", f"{height}x{width}")
        adb("shell", "wm", "density", str(density))
        adb("shell", "settings", "put", "system", "accelerometer_rotation", "0")
        adb("shell", "settings", "put", "system", "user_rotation", "1")
        adb("logcat", "-c")
        adb("shell", "am", "start", "-W", "-n", activity)
        deadline = time.monotonic()+180
        result = None
        physical_capture = False
        while time.monotonic()<deadline:
            if not physical_capture and adb("shell","run-as",PACKAGE,"test","-f","files/0171/03_day1.png",check=False).returncode==0:
                pixels = adb("exec-out","screencap","-p").stdout
                image = Image.open(BytesIO(pixels))
                image.thumbnail((960,960),Image.Resampling.LANCZOS)
                image.save(case/"physical_day1.png")
                physical_capture = True
            data = adb("exec-out", "run-as", PACKAGE, "cat", "files/0171/result.json", check=False)
            if data.returncode == 0:
                try:
                    result = json.loads(data.stdout)
                    break
                except json.JSONDecodeError:
                    pass
            time.sleep(1)
        log = adb("logcat", "-d", "-s", "godot").stdout.decode("utf-8", errors="replace")
        (case/"logcat.log").write_text(log,encoding="utf-8")
        if result is None:
            results.append(dict(case=name,success=False,error="No fresh result within 180 seconds"))
        else:
            (case/"result.json").write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding="utf-8")
            for filename in ["01_title.png","02_hold.png","03_day1.png","04_placement.png","05_combat.png","06_return.png"]:
                image = adb("exec-out", "run-as", PACKAGE, "cat", "files/0171/"+filename,check=False)
                if image.returncode == 0 and image.stdout.startswith(b"\x89PNG"):
                    (case/filename).write_bytes(image.stdout)
            errors = re.findall(r"(?:SCRIPT ERROR:|ERROR:).*",log)
            success = not result["failures"] and not errors
            results.append(dict(case=name,checks=result["checks"],failures=result["failures"],errors=errors[:6],window=result["window"],safe_area=result["safe_area"],physical_capture=physical_capture,success=success))
        print(json.dumps(results[-1],ensure_ascii=False),flush=True)
        adb("shell", "am", "force-stop", PACKAGE)
    (WORK/"emulator_results.json").write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding="utf-8")
    return 0 if all(row["success"] for row in results) else 1

if __name__ == "__main__":
    raise SystemExit(main())
