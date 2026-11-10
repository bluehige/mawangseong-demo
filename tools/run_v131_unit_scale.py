"""Serial, save-isolated unit-scale tests and disposable Windows EXE evidence."""
from pathlib import Path
import argparse
import json
import re
import shutil
import subprocess
import time

import psutil
import run_v131_combat_feel as harness

ROOT = harness.ROOT
OUT = ROOT / 'tmp/v131_scale'
harness.OUT = OUT


def idle():
    # Some Windows process records linger briefly after the owned child exits.
    for attempt in range(10):
        live = [p.info['name'] for p in psutil.process_iter(['name'])
                if (p.info['name'] or '').lower().startswith(('godot', 'mawang'))]
        if not live:
            break
        time.sleep(.1)
    if live:
        raise RuntimeError('Another engine/game is running: ' + ', '.join(live))


harness.idle = idle


def prepare(label):
    harness.prepare(label)
    project = OUT / ('project-' + label)
    cache = OUT / 'project-130/.godot/editor/filesystem_cache10'
    if label != '130' and cache.exists():
        (project / '.godot/editor').mkdir(parents=True, exist_ok=True)
        shutil.copy2(cache, project / '.godot/editor/filesystem_cache10')
    for name in ('V131UnitScaleProbe', 'V131UnitScaleTest'):
        source = (ROOT / ('tools/tests/' + name + '.gd')).read_text(encoding='utf-8')
        source = source.replace('res://tools/tests/V131UnitScaleProbe.gd', 'res://scripts/V131UnitScaleProbe.gd')
        (project / ('scripts/' + name + '.gd')).write_text(source, encoding='utf-8')
    setting = project / 'project.godot'
    source = setting.read_text(encoding='utf-8').replace(
        'V131CombatFeelProbe="*res://scripts/V131CombatFeelProbe.gd"',
        'V131UnitScaleProbe="*res://scripts/V131UnitScaleProbe.gd"')
    setting.write_text(source, encoding='utf-8')
    presentation = project / 'scripts/map_builder/ApprovedActorPresentation.gd'
    scale = {'baseline': '1.0', '130': '1.3', '150': '1.5', '140': '1.4'}[label]
    source = re.sub(r'const BATTLE_DISPLAY_SCALE := [\d.]+',
                    'const BATTLE_DISPLAY_SCALE := ' + scale, presentation.read_text(encoding='utf-8'))
    presentation.write_text(source, encoding='utf-8')
    print('SCALE_PREPARED', label, scale)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('stage', choices=['test', 'related', 'prepare', 'export', 'launch', 'collect'])
    parser.add_argument('--label', default='140', choices=['baseline', '130', '140', '150'])
    parser.add_argument('--day', type=int, default=1, choices=[1, 27])
    parser.add_argument('--manual', action='store_true')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    if args.stage == 'test':
        harness.run([harness.engine(), '--headless', '--path', str(ROOT),
                     'res://tools/tests/V131UnitScaleTest.tscn'], 'scale-test')
    elif args.stage == 'related':
        for name in ('V131CombatFeelTest', 'ContactFeedbackSyncTest', 'CombatAudioProfileTest', 'CombatAudioDirectorRoutingTest'):
            # The existing feel test requires this substring in its isolated profile.
            harness.run([harness.engine(), '--headless', '--path', str(ROOT),
                         'res://tools/tests/' + name + '.tscn'], 'v131_feel-' + name)
    elif args.stage == 'prepare':
        prepare(args.label)
    elif args.stage == 'export':
        project = OUT / ('project-' + args.label)
        target = OUT / ('exe-' + args.label) / 'MawangScale.exe'
        target.parent.mkdir(parents=True, exist_ok=True)
        harness.run([harness.engine(), '--headless', '--path', str(project), '--export-release',
                     'Windows Desktop', str(target)], 'export-' + args.label, project)
    elif args.stage == 'launch':
        target = OUT / ('exe-' + args.label) / 'MawangScale.exe'
        cmd = [str(target), '--', '--scale-label=' + args.label, '--scale-day=' + str(args.day)]
        if args.manual:
            cmd.append('--scale-manual')
        harness.run(cmd, f'exe-{args.label}-day{args.day}', target.parent, timeout=600)
    else:
        for label in ('baseline', '130', '140', '150'):
            for day in (1, 27):
                profile = OUT / 'profiles' / f'exe-{label}-day{day}'
                for source in profile.rglob('scale-*'):
                    if source.is_file():
                        shutil.copy2(source, OUT / f'{label}-day{day}-{source.name}')
        samples = {}
        for path in OUT.glob('*-scale-natural.json'):
            data = json.loads(path.read_text(encoding='utf-8'))
            samples[path.name.split('-scale-')[0]] = data
        comparison = {'samples': {name: {key: row[key] for key in
                      ('scale', 'combat_time', 'frames', 'fps', 'mean_ms', 'p95_ms', 'max_ms', 'peak_enemies')}
                      for name, row in samples.items()}}
        comparison['simulation_snapshots_equal'] = {}
        keys = ('id', 'hp', 'max_hp', 'atk', 'def', 'interval', 'position')
        for day in (1, 27):
            rows = [row for name, row in samples.items() if name.endswith('-day' + str(day))]
            states = [[{key: actor[key] for key in keys} for actor in row['actors']] for row in rows]
            comparison['simulation_snapshots_equal'][str(day)] = bool(states) and all(state == states[0] for state in states)
        (OUT / 'comparison.json').write_text(json.dumps(comparison, ensure_ascii=False, indent=2), encoding='utf-8')
        review = ['# V131 전투 유닛 크기 비교', '',
                  '기본값 1.4배. 1.3배·1.5배는 같은 시드와 실제 DAY1/DAY27 전투의 EXE 캡처입니다.',
                  '공통 시작 줌 0.86, 창 900×506 / 논리 화면 1920×1080, 캡처 960×540.', '',
                  '| 배율 | DAY1 · 10.5초 | DAY27 · 20초 / 최대 적 9명 |', '|---|---|---|']
        for label, caption in [('130', '1.3배'), ('150', '1.5배'), ('140', '기본 1.4배')]:
            review.append(f'| {caption} | [캡처]({label}-day1-scale-scene.png) | [캡처]({label}-day27-scale-scene.png) |')
        review += ['', 'FPS·동일 시점 시뮬레이션 대조: [comparison.json](comparison.json).',
                   'baseline은 같은 카메라/표시 배치에서 몸 크기만 기존 1.0배로 둔 성능 대조군입니다.',
                   '자연 전투 캡처와 별도로 1.4배 문·다리 가림은 정지한 QA 배치로 확인합니다.',
                   '', '사용자 확인 대기.']
        (OUT / 'REVIEW.md').write_text('\n'.join(review) + '\n', encoding='utf-8')
        print('SCALE_COLLECTED', len(samples), 'samples')


if __name__ == '__main__':
    main()
