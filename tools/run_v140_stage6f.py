"""Targeted input and real-rendering regressions; isolated profiles and one Godot.

input: headless real GUI mouse/touch/keyboard/pad events, all locales/text sizes.
render: brief windowed Forward+ run, DAY1 and promoted DAY12, 600 drawn frames each.
Pass draw_shots=true to retain three consecutive native frames per battle.
No exports, player app data, balance changes or historical worktree changes.
"""
import argparse
import os
import sys

os.environ.setdefault("MAWANG_QA_OUTPUT", "tmp/v140_stage6f")
import run_v140_stage1 as runner


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("mode", choices=["input", "render"])
    parser.add_argument("args", nargs="*")
    options = parser.parse_args()
    runner.OUT.mkdir(parents=True, exist_ok=True)
    if options.mode == "input":
        return runner.run("V140Stage6FTest", options.args)
    original = runner.subprocess.Popen

    def graphical(arguments, *args, **kwargs):
        arguments = list(arguments)
        arguments.remove("--headless")
        index = arguments.index("--rendering-method")
        del arguments[index:index+2]  # Keep the project's PC Forward+ renderer.
        arguments[1:1] = ["--position", "20,20", "--max-fps", "60"]
        return original(arguments, *args, **kwargs)

    runner.subprocess.Popen = graphical
    try:
        return runner.run("V140Stage6FRenderTest", options.args)
    finally:
        runner.subprocess.Popen = original


if __name__ == "__main__":
    sys.exit(main())
