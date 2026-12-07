"""Serial, isolated stage1 regressions, paired clocks and release EXE evidence."""
from pathlib import Path
import argparse
import json
import re
import shutil
import subprocess
import time
import run_v131_combat_feel as common

ROOT = common.ROOT
OUT = ROOT / 'tmp/v131_feel/stage1'
common.OUT = OUT


def junction(target, source):
    target.parent.mkdir(parents=True, exist_ok=True)
    if not target.exists():
        subprocess.run(['cmd.exe', '/c', 'mklink', '/J', str(target), str(source)],
                       check=True, capture_output=True)


def prepare(label):
    common.idle()
    project = OUT / ('project-' + label)
    source = OUT / 'baseline' if label == 'before' else ROOT
    for folder in ('scripts', 'scenes', 'data', 'addons'):
        shutil.copytree(source / folder, project / folder, dirs_exist_ok=True)
    for name in ('project.godot', 'export_presets.cfg'):
        shutil.copy2(source / name, project / name)
    shutil.copytree(ROOT / 'tools/tests', project / 'tools/tests', dirs_exist_ok=True)
    for folder in ('assets', '.godot/imported', 'tmp/v130r_b04'):
        junction(project / folder, ROOT / folder)
    for name in ('global_script_class_cache.cfg', 'uid_cache.bin'):
        shutil.copy2(ROOT / '.godot' / name, project / '.godot' / name)
    fixture = ROOT / 'tmp/v130r_b04/v13_final/checkpoints/130401_30.json'
    shutil.copy2(fixture, project / 'data/v131_stage1_qa_entry.json')
    for name in ('V130RB04Stacking', 'V130RB04Campaign', 'V130RB04RandomState', 'V131CombatFeelStage1Probe'):
        target = project / ('scripts/qa/' + name + '.gd')
        target.parent.mkdir(exist_ok=True)
        text = (ROOT / ('tools/tests/' + name + '.gd')).read_text(encoding='utf-8')
        target.write_text(text.replace('res://tools/tests/', 'res://scripts/qa/'), encoding='utf-8')
    empty = project / 'scenes/qa_empty.tscn'
    empty.write_text('[gd_scene format=3]\n[node name="QA" type="Node"]\n', encoding='utf-8')
    p = project / 'project.godot'
    text = p.read_text(encoding='utf-8-sig')
    text = re.sub(r'run/main_scene=.*', 'run/main_scene="res://scenes/qa_empty.tscn"', text)
    p.write_text(text, encoding='utf-8')
    print('FEEL_STAGE1_PREPARED', label, flush=True)


def execute_scene(name, label, args=(), project=ROOT):
    common.idle()
    # Repeated new-game fixtures require an empty test profile. Preserve old evidence.
    profile = OUT / 'profiles' / label
    if profile.exists():
        archive = OUT / 'profiles' / 'archive' / (label + '-' + str(time.time_ns()))
        assert profile.resolve().is_relative_to(OUT.resolve())
        assert archive.resolve().is_relative_to(OUT.resolve())
        archive.parent.mkdir(exist_ok=True)
        profile.rename(archive)
    if (OUT / (label + '.json')).exists():
        archive = OUT / 'attempts' / (label + '-' + str(time.time_ns()))
        archive.mkdir(parents=True)
        for suffix in ('.log', '.json'):
            source = OUT / (label + suffix)
            if source.exists(): shutil.copy2(source, archive / source.name)
    command = [common.engine(), '--headless', '--path', str(project),
               'res://tools/tests/' + name + '.tscn', '--', *args]
    common.run(command, label, project, timeout=3600)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('mode', choices=['prepare', 'duration', 'regression', 'export', 'launch', 'report'])
    parser.add_argument('--label', choices=['before', 'after'], default='after')
    parser.add_argument('--count', type=int, default=10)
    parser.add_argument('--check', default='')
    parser.add_argument('--full-raster', action='store_true')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    project = OUT / ('project-' + args.label)
    if args.mode == 'prepare':
        prepare(args.label)
    elif args.mode == 'duration':
        execute_scene('V131CombatFeelDuration', args.label + '-duration' + ('-full' if args.full_raster else ''),
                      ['count=' + str(args.count)] + (['raster=full'] if args.full_raster else []), project)
    elif args.mode == 'regression':
        for name, label, extra in [
            ('V131CombatFeelTest', 'direct', []),
            ('V130REngagementTest', 'v130r_engage', []),
            ('V130RReleaseBlockersTest', 'v130r_release_blockers', []),
            ('V130RReleaseLegacyTest', 'v130r_release_blockers-legacy', []),
            ('V130RFixB01Test', 'v130r_b01-unit', ['case=unit', 'out=res://tmp/v131_feel/stage1/b01-unit']),
            ('V130RFixB01Test', 'v130r_b01-replay', ['case=replay', 'out=res://tmp/v131_feel/stage1/b01-replay']),
            ('V130RCommandsTest', 'v130r_commands', ['unit=true', 'label=stage1']),
            ('ContactFeedbackSyncTest', 'contact', []),
            ('CombatAudioProfileTest', 'audio', []),
            ('CombatAudioDirectorRoutingTest', 'routing', []),
        ]:
            if args.check and label not in args.check.split(','):
                continue
            for folder in ('tmp/v130r_engage/unit', 'tmp/v130r_release_blockers', 'tmp/v130r_commands/stage1'):
                (ROOT / folder).mkdir(parents=True, exist_ok=True)
            execute_scene(name, label, extra)
    elif args.mode == 'export':
        p = project / 'project.godot'
        text = p.read_text(encoding='utf-8')
        if 'Stage1Probe="' not in text:
            text = text.replace('[debug]', 'Stage1Probe="*res://scripts/qa/V131CombatFeelStage1Probe.gd"\n\n[debug]', 1)
            p.write_text(text, encoding='utf-8')
        target = OUT / ('exe-' + args.label) / 'MawangFeel.exe'
        target.parent.mkdir(parents=True, exist_ok=True)
        common.run([common.engine(), '--headless', '--path', str(project), '--export-release',
                    'Windows Desktop', str(target)], 'export-' + args.label, project)
    elif args.mode == 'launch':
        target = OUT / ('exe-' + args.label) / 'MawangFeel.exe'
        common.run([str(target), '--', '--feel-' + args.label, '--feel-manual'],
                   'exe-' + args.label, target.parent, timeout=600)
    else:
        from PIL import Image
        for label in ('before', 'after'):
            folder = OUT / 'profiles' / ('exe-' + label)
            result = next(folder.rglob('exe-result.json'))
            shutil.copy2(result, OUT / (label + '-exe-result.json'))
            files = sorted(result.parent.glob('frame_*.png'))
            images = [Image.open(p).convert('RGB') for p in files]
            captures = json.loads(result.read_text(encoding='utf-8'))['captures']
            durations = [max(10, round((b['wall_ms'] - a['wall_ms']) / 10) * 10)
                         for a, b in zip(captures, captures[1:])] + [50]
            images[0].save(OUT / (label + '.gif'), save_all=True, append_images=images[1:], duration=durations, loop=0)
        for label in ('before', 'after'):
            result = next((OUT / 'profiles' / (label + '-duration')).rglob('durations.json'))
            shutil.copy2(result, OUT / (label + '-durations.json'))
        print('FEEL_STAGE1_REPORT_COLLECTED')


if __name__ == '__main__':
    main()
