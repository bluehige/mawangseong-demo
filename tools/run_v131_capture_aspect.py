"""Serial aspect measurements on QA and ordinary Windows exports, isolated saves."""
from pathlib import Path
import argparse
import hashlib
import json
import time

import run_v131_redraw_verify as redraw

ROOT = redraw.ROOT
OUT = redraw.OUT / 'aspect'
redraw.common.OUT = OUT


def prepare(kind):
    label = 'aspect-' + kind
    redraw.prepare(label)
    project = redraw.OUT / ('project-' + label)
    for name in ('V131CombatFeelProbe', 'V131RedrawPilotProbe',
                 'V131CaptureAspectProbe', 'V131CaptureNormalObserver'):
        source = (ROOT / 'tools/tests' / (name + '.gd')).read_text(encoding='utf-8')
        (project / 'scripts/qa' / (name + '.gd')).write_text(
            source.replace('res://tools/tests/', 'res://scripts/qa/'), encoding='utf-8')
    config = project / 'project.godot'
    if kind == 'normal':
        config.write_bytes((ROOT / 'project.godot').read_bytes())
        assert config.read_bytes() == (ROOT / 'project.godot').read_bytes()
        scene = project / 'scenes/main/Main.tscn'
        scene.write_text(scene.read_text(encoding='utf-8').replace('load_steps=2', 'load_steps=3').replace(
            '[node name="Main"', '[ext_resource type="Script" path="res://scripts/qa/V131CaptureNormalObserver.gd" id="2_aspect"]\n\n[node name="Main"') +
            '\n[node name="CaptureObserver" type="Node" parent="."]\nscript = ExtResource("2_aspect")\n', encoding='utf-8')
    else:
        config.write_text(config.read_text(encoding='utf-8').replace(
            'V131RedrawPilotProbe.gd', 'V131CaptureAspectProbe.gd'), encoding='utf-8')
    paths = ['scripts/units/Unit.gd', 'scripts/units/ApprovedBattleUnit.gd',
             'scripts/units/UnitVisualProfiles.gd', 'scripts/combat/V131CombatFeel.gd',
             'scripts/combat/v131_color_harmony.gdshader',
             'scripts/map_builder/ApprovedPlacementView.gd', 'data/unit_visual_profiles.json']
    integrity = {p: hashlib.sha256((project / p).read_bytes()).hexdigest() for p in paths}
    assert all(integrity[p] == hashlib.sha256((ROOT / p).read_bytes()).hexdigest() for p in paths)
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / (kind + '-integrity.json')).write_text(json.dumps(integrity, indent=2))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('mode', choices=['prepare', 'export', 'launch'])
    parser.add_argument('--kind', choices=['qa', 'normal'], default='qa')
    parser.add_argument('--case', default='fixed-after')
    parser.add_argument('--original', action='store_true')
    parser.add_argument('--legacy', action='store_true')
    parser.add_argument('--fullscreen', action='store_true')
    parser.add_argument('--hold', action='store_true')
    args = parser.parse_args()
    project = redraw.OUT / ('project-aspect-' + args.kind)
    target = OUT / ('exe-' + args.kind) / 'MawangFeelAspect.exe'
    if args.mode == 'prepare':
        prepare(args.kind)
    elif args.mode == 'export':
        target.parent.mkdir(parents=True, exist_ok=True)
        redraw.common.run([redraw.common.engine(), '--headless', '--path', str(project),
                           '--export-release', 'Windows Desktop', str(target)],
                          'export-' + args.kind, project)
    else:
        label = 'v131_feel-' + args.case
        profile = OUT / 'profiles' / label
        if profile.exists():
            archive = OUT / 'attempts' / (label + '-' + str(time.time_ns()))
            assert profile.resolve().is_relative_to(OUT.resolve())
            assert archive.resolve().is_relative_to(OUT.resolve())
            archive.mkdir(parents=True)
            profile.rename(archive / 'profile')
            for suffix in ('.json', '.log'):
                path = OUT / (label + suffix)
                if path.exists(): path.rename(archive / path.name)
        command = [str(target)]
        command += ['--', '--feel-' + ('before' if args.original else 'after')]
        if args.kind == 'normal':
            command += ['--aspect-measure', '--aspect-product-clock']
        for flag, enabled in [('original', args.original), ('legacy-capture', args.legacy),
                              ('fullscreen', args.fullscreen), ('hold', args.hold)]:
            if enabled:
                command.append('--aspect-' + flag)
        redraw.common.run(command, label, target.parent, timeout=180)
        results = list(profile.rglob('aspect.json'))
        if len(results) != 1 or len(json.loads(results[0].read_text())) != 48:
            raise RuntimeError('The measurement observer did not complete 48 captures')


if __name__ == '__main__':
    main()
