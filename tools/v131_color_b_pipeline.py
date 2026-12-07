"""Strict native-alpha art gate and lossless tile assembly; never paints pixels.

Generate with the built-in image_gen separately, then place attempts beside SOURCE.md.
No resize, registration, masking, alpha cleanup, color transforms, or API fallback.
"""
import argparse
import csv
import hashlib
import json
import shutil
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'assets/source/imagegen/v131_color_b_pilot'
OUT = ROOT / 'tmp/v131_color_b'
IDS = ('goblin', 'slime', 'imp', 'explorer', 'thief', 'selen_trainee_paladin')
ANIMATIONS = {'idle': [0, 1], 'down': [2, 3], 'move': [4, 5, 6, 7],
              'attack': [8, 9, 10, 11], 'skill': [12, 13, 14, 15]}


def sheets():
    result = []
    for actor in IDS:
        for direction in (('SE', 'NE') if actor in IDS[:3] else ('SE',)):
            suffix = '_ne' if direction == 'NE' else ''
            runtime = (f'assets/sprites/v130r/quarter_final/{actor}/{actor}_sheet{suffix}.png'
                       if actor in IDS[:3] else f'assets/sprites/uiux3d/{actor}_sheet.png')
            key = f'{actor}-{direction}'
            result.append(dict(actor=actor, direction=direction, key=key, runtime=runtime,
                               original=f'assets/source/imagegen/v131_color_b_pilot/{key}-original.png'))
    return result


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def cells(row, size):
    # Same existing catalog boundaries for irregular enemy rows; quarter sheets
    # use the shipped 4x4 grid. No detection/recentering of candidate silhouettes.
    catalog = json.loads((ROOT / 'data/uiux_actor_art.json').read_text(encoding='utf-8-sig'))
    info = catalog[row['actor']] if row['actor'] not in IDS[:3] else {}
    ys = info.get('rows', [round(size[1] * y / 4) for y in range(5)])
    xs = info.get('columns', [[round(size[0] * x / 4) for x in range(5)]] * 4)
    return [(xs[y][x], ys[y], xs[y][x + 1], ys[y + 1]) for y in range(4) for x in range(4)]


def bbox(mask):
    y, x = np.where(mask)
    return [int(x.min()), int(y.min()), int(x.max()) + 1, int(y.max()) + 1] if len(y) else None


def inspect_frame(original, candidate):
    """Absolute coordinates, no best-fit overlap that would conceal size drift."""
    if original.size != candidate.size or candidate.mode != 'RGBA':
        return {'passed': False, 'reasons': ['frame_size_or_native_rgba']}
    a, b = np.asarray(original)[..., 3], np.asarray(candidate)[..., 3]
    core_a, core_b = a >= 128, b >= 128
    ba, bb = bbox(core_a), bbox(core_b)
    if not ba or not bb:
        return {'passed': False, 'reasons': ['empty_frame']}
    union = int((core_a | core_b).sum())
    iou = float((core_a & core_b).sum() / max(1, union))
    height = ba[3] - ba[1]
    h_error = abs((bb[3] - bb[1]) - height) / height
    foot_error = abs(bb[3] - ba[3]) / height
    # Low alpha >2px outside BOTH the candidate body and original support is
    # new outer noise. Preserve the original intentional translucent effects;
    # counting all low-alpha fire/jelly as noise would reject the reference too.
    support = core_b | (a > 0)
    near = np.asarray(Image.fromarray(support.astype('uint8') * 255).filter(ImageFilter.MaxFilter(5))) > 0
    noise = int(((b > 0) & (b < 32) & ~near).sum())
    noise_limit = max(8, round(int(core_a.sum()) * .001))
    support_a, support_b = bbox(a > 0), bbox(b > 0)
    # Production derives scale and foot/head anchors from alpha>0; matching
    # only alpha>=128 can still move the HP bar. Require its used rect too.
    anchor_match = support_a == support_b
    reasons = []
    for ok, reason in [(iou >= .92, 'silhouette_iou'), (h_error <= .03, 'height'),
                       (foot_error <= .03, 'foot_baseline'), (noise <= noise_limit, 'outer_alpha_noise'),
                       (anchor_match, 'used_rect_anchor')]:
        if not ok:
            reasons.append(reason)
    return dict(passed=not reasons, reasons=reasons, iou=iou, height_error=h_error,
                foot_error=foot_error, low_alpha_noise=noise, noise_limit=noise_limit,
                original_core_bbox=ba, candidate_core_bbox=bb, original_used_rect=support_a,
                candidate_used_rect=support_b, anchor_match=anchor_match)


def prepare():
    SOURCE.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    for row in sheets():
        original, runtime = ROOT / row['original'], ROOT / row['runtime']
        if not original.exists():
            shutil.copy2(runtime, original)
        baseline_import = SOURCE / (row['key'] + '-original.import.txt')
        if not baseline_import.exists():
            shutil.copy2(Path(str(runtime) + '.import'), baseline_import)
    (SOURCE / '.gdignore').write_text('', encoding='utf-8')


def analyze(apply=False):
    result = dict(schema=1, max_attempts=3, thresholds=dict(iou=.92, height_error=.03,
                  foot_error=.03, outer_noise='alpha 1..31 beyond 2px of original support AND candidate core; max(8, round(original_core_pixels * .001))',
                  anchor='alpha>0 used rect exact; actual EXE anchors checked separately'),
                  enemy_directions='Original direction-shared sheet; no fabricated NE art',
                  hit='Existing runtime effect over the current frame; no separate hit sheet', sheets=[])
    for row in sheets():
        original = Image.open(ROOT / row['original']).convert('RGBA')
        boxes = cells(row, original.size)
        output = original.copy()
        attempts = []
        chosen = {}
        for attempt in range(1, 4):
            path = SOURCE / (row['key'] + f'-attempt{attempt}.png')
            if not path.exists():
                continue
            candidate = Image.open(path)
            valid_sheet = candidate.mode == 'RGBA' and candidate.size == original.size
            metrics = [inspect_frame(original.crop(box), candidate.crop(box)) if valid_sheet else
                       {'passed': False, 'reasons': ['sheet_dimensions_or_native_rgba']} for box in boxes]
            for index, metric in enumerate(metrics):
                if index not in chosen and metric['passed']:
                    chosen[index] = attempt
                    output.paste(candidate.crop(boxes[index]), boxes[index][:2])
            attempts.append(dict(attempt=attempt, path=path.relative_to(ROOT).as_posix(),
                                 sha256=sha(path), size=list(candidate.size), mode=candidate.mode,
                                 passed=sum(m['passed'] for m in metrics), frames=metrics))
        fallback = [index for index in range(16) if index not in chosen]
        row = dict(row, size=list(original.size), boxes=boxes, selected=chosen, fallback=fallback,
                   attempts=attempts, original_sha256=sha(ROOT / row['original']),
                   import_unchanged=sha(str(ROOT / row['runtime']) + '.import') ==
                   sha(SOURCE / (row['key'] + '-original.import.txt')))
        if apply:
            # Whole original-coordinate tiles copied byte-for-pixel. Rejected
            # frames keep original RGBA, including existing source alpha.
            if chosen:
                output.save(ROOT / row['runtime'], optimize=True)
            else:
                shutil.copy2(ROOT / row['original'], ROOT / row['runtime'])
        row['runtime_sha256'] = sha(ROOT / row['runtime'])
        result['sheets'].append(row)
    result['accepted_frames'] = sum(len(r['selected']) for r in result['sheets'])
    result['fallback_frames'] = sum(len(r['fallback']) for r in result['sheets'])
    (OUT / 'gate-report.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps({k: result[k] for k in ('accepted_frames', 'fallback_frames')}))
    for row in result['sheets']:
        print(row['key'], 'attempt passes', [a['passed'] for a in row['attempts']], 'selected', len(row['selected']))
    return result


def provenance():
    lines = ['# V131 B pilot: exact original-coordinate native-alpha recolor', '',
             '- Generation model: GPT internal image generation', '- Generated date: 2026-10-20',
             '- Target version: v1.3.1', '']
    for path in sorted(SOURCE.glob('*.png')):
        lines.append('- Source image path: ' + path.relative_to(ROOT).as_posix())
    for row in sheets():
        lines.append('- Runtime image path: ' + row['runtime'])
    lines += ['', '## Roles and processing', '',
              '`*-original.png` are byte-identical copies of the pre-pilot game sheets, not new generations.',
              '`*-attemptN.png` are unmodified built-in image_gen outputs with native transparency.',
              'Each attempt has its exact adjacent `*.txt` prompt. Original import settings are preserved in `*-original.import.txt`.',
              'Only passing whole tiles may replace original tiles, at identical coordinates and dimensions.',
              'No recoloring, alpha cleanup, mask replacement, resampling, registration or silhouette warping in code.',
              'Failed frames remain original. See `gate-report.json` and the dated handoff for actual adoption.',
              'Original enemy sheets serve both existing facing directions; hit is the existing current-frame effect.',
              'Neither direction nor a new hit pose is fabricated. Gameplay, frame mapping and import settings are unchanged.', '']
    (SOURCE / 'SOURCE.md').write_text('\n'.join(lines), encoding='utf-8')


def prompts(attempt, keys=None):
    """Measured original coordinates for the built-in image_gen retry, not an API runner."""
    jobs = []
    palette = {'goblin': 'muted olive skin, brown leather and subdued red scarf',
               'slime': 'muted blue-teal jelly and bronze shield',
               'imp': 'muted brick red skin, charcoal horns, aubergine cloth, restrained orange fire',
               'explorer': 'brown hair and leather, desaturated moss cape, steel sword and bronze shield',
               'thief': 'Nia: orange-brown hair, charcoal hood and armor, muted purple scarf and effects',
               'selen_trainee_paladin': 'Selen: cream steel armor, muted antique gold trim and dark blue tabard/shield'}
    report_path = OUT / 'gate-report.json'
    previous = json.loads(report_path.read_text(encoding='utf-8')) if report_path.exists() else None
    for row in sheets():
        if keys and row['key'] not in keys:
            continue
        original = Image.open(ROOT / row['original']).convert('RGBA')
        descriptions = []
        for index, box in enumerate(cells(row, original.size)):
            tile = np.asarray(original.crop(box))[..., 3]
            descriptions.append(f'cell r{index//4+1}c{index%4+1}: origin {box[:2]}, cell size '
                                f'{box[2]-box[0]}x{box[3]-box[1]}, solid alpha>=128 bbox (x0,y0,x1,y1) '
                                f'{bbox(tile>=128)}, ALL alpha>0 bbox {bbox(tile>0)}')
        feedback = ''
        if previous:
            prior = next(r for r in previous['sheets'] if r['key'] == row['key'])
            if prior['attempts']:
                frames = prior['attempts'][-1]['frames']
                reasons = sorted({reason for f in frames for reason in f['reasons']})
                feedback = f'The preceding attempt failed {reasons}. Correct these errors from the ORIGINAL, not from the failed generation. '
        prompt = (f'Use case: identity-preserve. Strict pixel-aligned color-only edit of image 1, the ORIGINAL '
                  f'{original.width}x{original.height} RGBA game animation sheet for {row["actor"]} '
                  f'{row["direction"]} ({"BACK/rear three-quarter" if row["direction"]=="NE" else "front three-quarter"}). '
                  f'Retry {attempt} of maximum 3. {feedback}'
                  'Do not redesign or render a different character. Keep original canvas, pixel coordinates, '
                  'all 16 exact silhouettes and poses, body proportions, head scale, hands, equipment, foot baselines, '
                  'transparent margins and ALL alpha channel geometry untouched. Do not rescale, center or move anything. '
                  'Every effect silhouette stays exactly where it was. Only repaint RGB inside existing shapes. '
                  '4x4 grid: row1 idle1 idle2 down1 down2; row2 walk1-4; row3 attack1-4; row4 skill1-4. '
                  'Hit uses the current frame as a runtime effect, so add no extra pose. '
                  f'Retain recognizable palette: {palette[row["actor"]]}. Lower saturation moderately and unify cave '
                  'lighting: stone #39323A/#555A5E, very subtle cool teal water #023B4B ambient and restrained warm torch #9D7C5B. '
                  'Do not brighten outlines or add a glow. Native genuinely transparent RGBA: all background alpha EXACTLY ZERO, '
                  'no haze, speckles, floor, shadow or barely-visible alpha. Outer antialias limited to original contours. '
                  'Silhouette IoU must exceed .92 and body height/foot error be <=3%; used alpha rectangle and HP/name anchors must be identical. '
                  'Coordinates below are local to each ORIGINAL cell; keep each bbox, never fit the art into a new grid. '
                  'Return only the recolored sheet with identical dimensions and layout.\n' + '\n'.join(descriptions))
        path = SOURCE / (row['key'] + f'-attempt{attempt}.txt')
        path.write_text(prompt, encoding='utf-8')
        jobs.append(dict(key=row['key'], reference=str(ROOT / row['original']), prompt=prompt,
                         output=str(SOURCE / (row['key'] + f'-attempt{attempt}.png'))))
    (OUT / f'generation-jobs-{attempt}.json').write_text(json.dumps(jobs, ensure_ascii=False), encoding='utf-8')
    print('Retry prompts prepared:', len(jobs), 'attempt', attempt)


def contact():
    # QA artifact only: fit all 9x16 existing/runtime frames in one <=960px image.
    image = Image.new('RGB', (960, 792), (31, 34, 40))
    draw = ImageDraw.Draw(image)
    for y, row in enumerate(sheets()):
        sheet = Image.open(ROOT / row['runtime']).convert('RGBA')
        draw.text((4, y * 88 + 1), row['key'] + '   idle1-2 down1-2 | move1-4 | attack1-4 | skill1-4; hit=current-frame effect', fill='white')
        for x, box in enumerate(cells(row, sheet.size)):
            tile = sheet.crop(box)
            used = tile.getbbox()
            if used:
                tile = tile.crop(used)
            tile.thumbnail((55, 65))
            image.paste(tile, (x * 60 + (60 - tile.width) // 2, y * 88 + 19), tile)
    image.save(OUT / 'all-animations-contact.png')


def finalize():
    result = analyze()
    for row in result['sheets']:
        if len(row['attempts']) != 3 and row['fallback']:
            raise RuntimeError('Finish up to 3 attempts before finalizing: ' + row['key'])
        if not row['import_unchanged']:
            raise RuntimeError('Unexpected import settings change: ' + row['key'])
    result = analyze(apply=True)
    for row in result['sheets']:
        runtime = Image.open(ROOT / row['runtime']).convert('RGBA')
        original = Image.open(ROOT / row['original']).convert('RGBA')
        for index, box in enumerate(row['boxes']):
            attempt = row['selected'].get(index)
            expected = Image.open(SOURCE / (row['key'] + f'-attempt{attempt}.png')) if attempt else original
            if not np.array_equal(np.asarray(runtime.crop(box)), np.asarray(expected.crop(box))):
                raise RuntimeError('Assembly changed pixels: ' + row['key'] + '/' + str(index))
    shutil.copy2(OUT / 'gate-report.json', SOURCE / 'gate-report.json')
    with (SOURCE / 'fallback-frames.csv').open('w', encoding='utf-8', newline='') as file:
        writer = csv.writer(file, lineterminator='\n')
        writer.writerow(['actor', 'direction', 'frame', 'animation', 'attempts', 'reasons_last_attempt'])
        for row in result['sheets']:
            for index in row['fallback']:
                animation = next(name for name, indices in ANIMATIONS.items() if index in indices)
                reasons = row['attempts'][-1]['frames'][index]['reasons']
                writer.writerow([row['actor'], row['direction'], index, animation, len(row['attempts']), '|'.join(reasons)])
    provenance()
    contact()
    print('FINALIZED: exact tile pixels and all 9 import hashes verified; accepted', result['accepted_frames'])


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('stage', choices=['prepare', 'analyze', 'apply', 'provenance', 'contact', 'prompts', 'finalize'])
    parser.add_argument('--attempt', type=int, choices=[2, 3])
    parser.add_argument('--keys', nargs='+', help='Prepare only these sheet keys; never overwrite active prompts')
    args = parser.parse_args()
    if args.stage == 'prepare':
        prepare()
    elif args.stage in ('analyze', 'apply'):
        analyze(args.stage == 'apply')
    elif args.stage == 'provenance':
        provenance()
    elif args.stage == 'finalize':
        finalize()
    elif args.stage == 'prompts':
        if args.attempt is None:
            parser.error('prompts requires --attempt 2 or 3')
        prompts(args.attempt, args.keys)
    else:
        contact()
