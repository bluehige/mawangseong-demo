"""Local 0171 runner. Owns only its exact child; never terminates other projects."""
from pathlib import Path
import argparse
import json
import os
import re
import subprocess
import time

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / "tmp/android_0171"

def engine():
    shim = subprocess.check_output(["where.exe", "godot-gui.cmd"], text=True).splitlines()[0]
    match = re.search(r'^"([^"\r\n]+\.exe)"', Path(shim).read_text(), re.M)
    if not match or not Path(match[1]).is_file():
        raise RuntimeError("Installed GUI engine shim could not be resolved")
    return match[1]

def run(label, project, args, isolated=True, timeout=600, binary=None, profile_name="profile"):
    WORK.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    if isolated:
        env["APPDATA"] = str(WORK / profile_name)
        Path(env["APPDATA"]).mkdir(exist_ok=True)
    start = time.monotonic()
    with (WORK / f"{label}.log").open("w", encoding="utf-8") as log:
        command = [str(binary), *args] if binary else [engine(), "--path", str(project), *args]
        process = subprocess.Popen(command, env=env, stdout=log, stderr=subprocess.STDOUT, creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            while process.poll() is None:
                time.sleep(0.5)
                diagnostic = (WORK / f"{label}.log").read_text(encoding="utf-8",errors="replace")
                if time.monotonic()-start>timeout or "SCRIPT ERROR: Parse Error:" in diagnostic:
                    process.kill(); process.wait(); break
            code = process.returncode
        finally:
            if process.poll() is None:
                process.kill()
                process.wait()
    data = (WORK / f"{label}.log").read_text(encoding="utf-8", errors="replace")
    errors = re.findall(r"^(?:SCRIPT ERROR:|ERROR:).*$", data, re.M)
    result = dict(label=label, exit_code=code, errors=errors[:8], seconds=round(time.monotonic()-start,1), owned_pid=process.pid, owned_remaining=process.poll() is None)
    (WORK / f"{label}_result.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False), flush=True)
    return code if code else int(bool(errors))

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("label")
    parser.add_argument("--project", type=Path, default=ROOT)
    parser.add_argument("--binary", type=Path)
    parser.add_argument("--build", action="store_true", help="Use existing editor SDK settings for export, without launching gameplay")
    options, args = parser.parse_known_args()
    raise SystemExit(run(options.label, options.project, args, isolated=not options.build, binary=options.binary))
