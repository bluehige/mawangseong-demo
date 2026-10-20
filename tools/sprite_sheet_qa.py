"""Sprite QA; reports measurements, never invents missing pixels beyond a cell.

Usage: python tools/sprite_sheet_qa.py sheet.png --profile profile.json --output tmp/qa
Profile is one direction object, with grid, pivot, animations and optional palette.
Frame/event indices are zero based. Edge contact is a clipping risk, not proof.
Only --clean-alpha changes an image, writing a separate file plus an audit record.
"""
from pathlib import Path
import argparse
import hashlib
import json
import numpy as np
from PIL import Image, ImageDraw


def clean_alpha(image, threshold):
    if not 1 <= threshold <= 32:
        raise ValueError('Fine-alpha cleanup threshold must be between 1 and 32')
    pixels = np.array(image.convert('RGBA'))
    mask = (pixels[:, :, 3] > 0) & (pixels[:, :, 3] <= threshold)
    pixels[:, :, 3][mask] = 0  # RGB is byte-for-byte preserved, no color/filter step.
    return Image.fromarray(pixels), int(mask.sum())


def inspect(image, profile):
    pixels = np.array(image.convert('RGBA'))
    grid = profile['grid']
    w, h = map(int, grid['cell_size'])
    columns, rows = int(grid['columns']), int(grid['rows'])
    if min(w, h, columns, rows) <= 0 or image.size != (w*columns, h*rows):
        raise ValueError('Sheet dimensions must exactly match the declared grid')
    pivot = profile.get('pivot', [w/2, h-24])
    palette = np.asarray(profile.get('palette', []), dtype=float)
    if palette.size and (palette.ndim != 2 or palette.shape[1] != 3 or np.any((palette < 0) | (palette > 255))):
        raise ValueError('palette must contain RGB triplets in 0..255')
    records = []
    noise_threshold = int(profile.get('noise_alpha_threshold', 8))
    for slot, spec in profile['animations'].items():
        if not spec['frames'] or float(spec['fps']) <= 0:
            raise ValueError('Animations need frames and positive fps')
        for key in ('strike_frame', 'projectile_frame'):
            event = spec.get(key)
            if event is not None and (not isinstance(event, int) or not 0 <= event < len(spec['frames'])):
                raise ValueError(key + ' is outside the animation')
        local = []
        for ordinal, index in enumerate(spec['frames']):
            if not isinstance(index, int) or not 0 <= index < columns*rows:
                raise ValueError('Frame index is outside the grid')
            x, y = index % columns*w, index//columns*h
            cell = pixels[y:y+h, x:x+w]
            alpha = cell[:, :, 3]
            solid = alpha >= 128
            ys, xs = np.nonzero(solid)
            height = int(ys.max()-ys.min()+1) if len(ys) else 0
            foot = int(ys.max()+1) if len(ys) else None
            border = np.zeros_like(solid); border[[0, -1], :] = True; border[:, [0, -1]] = True
            edge_count = int(((alpha > 0) & border).sum())
            noise = int(((alpha > 0) & (alpha <= noise_threshold) & border).sum())
            padded = np.pad(solid, 1)
            near_body = np.zeros_like(solid)
            for dy in range(3):
                for dx in range(3): near_body |= padded[dy:dy+h, dx:dx+w]
            fringe_noise = int(((alpha > 0) & (alpha <= noise_threshold) & ~near_body).sum())
            distance = None
            if palette.size and np.any(alpha > 0):
                colors, weights = cell[:, :, :3][alpha > 0].astype(float), alpha[alpha > 0].astype(float)
                nearest = np.full(len(colors), np.inf)
                for color in palette:
                    nearest = np.minimum(nearest, np.linalg.norm(colors-color, axis=1))
                distance = float(np.average(nearest, weights=weights))
            row = dict(slot=slot, frame=ordinal, cell=index, height=height, foot_y=foot,
                       foot_delta=None if foot is None else foot-float(pivot[1]),
                       foot_exempt=ordinal in spec.get('foot_exempt_frames', []),
                       edge_pixels=edge_count, overflow='UNKNOWN' if edge_count else 'NO_EDGE_CONTACT',
                       border_noise_pixels=noise, fringe_noise_pixels=fringe_noise, palette_distance=distance,
                       strike_frame=ordinal == spec.get('strike_frame'), empty=not bool(np.any(alpha > 0)))
            records.append(row); local.append(row)
        heights = [r['height'] for r in local if r['height']]
        spread = 100*(max(heights)-min(heights))/max(heights) if heights else None
        for row in local:
            row['height_spread_percent'] = spread
            row['height_limit_percent'] = 12 if slot == 'attack' else 4 if slot in ('idle', 'move') else None
            row['height_check'] = 'N/A' if row['height_limit_percent'] is None or spread is None else 'PASS' if spread <= row['height_limit_percent'] else 'REVIEW'
            row['foot_check'] = 'EXEMPT' if row['foot_exempt'] else 'REVIEW' if row['foot_delta'] is None or abs(row['foot_delta']) > 3 else 'PASS'
    attack = profile['animations'].get('attack', {})
    return dict(frames=records, has_strike_frame=attack.get('strike_frame') is not None,
                native_alpha=bool(np.any(pixels[:, :, 3] == 0) and np.any(pixels[:, :, 3] > 0)),
                palette_metric='alpha-weighted nearest RGB Euclidean distance (0..441.67)',
                overflow_note='Already clipped pixels cannot be recovered; edge contact is a review warning.')


def contact_sheet(image, profile, output):
    w, h = map(int, profile['grid']['cell_size']); columns = int(profile['grid']['columns'])
    animations = profile['animations']
    max_frames = max(len(spec['frames']) for spec in animations.values())
    tile = min(128, 960//max_frames, 900//len(animations))
    if tile < 24:
        raise ValueError('Too many frames for one contact sheet')
    result = Image.new('RGB', (tile*max_frames, (tile+20)*len(animations)), '#222a2c')
    if result.height > 960:
        result = Image.new('RGB', (tile*max_frames, 960), '#222a2c')
        tile = 960//len(animations)-20
    draw = ImageDraw.Draw(result)
    for row, (slot, spec) in enumerate(animations.items()):
        for n, index in enumerate(spec['frames']):
            x, y = index % columns*w, index//columns*h
            frame = image.crop((x, y, x+w, y+h)).convert('RGBA')
            frame.thumbnail((tile, tile))
            pos = (n*tile, row*(tile+20))
            result.paste(frame, pos, frame)
            draw.text((pos[0]+2, pos[1]+tile), f'{slot} {n}'+(' HIT' if n == spec.get('strike_frame') else ''), fill='white')
    result.save(output)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('sheet', type=Path)
    parser.add_argument('--profile', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--clean-alpha', type=int, metavar='1..32')
    args = parser.parse_args()
    profile = json.loads(args.profile.read_text(encoding='utf-8'))
    image = Image.open(args.sheet).convert('RGBA')
    report = inspect(image, profile)
    args.output.mkdir(parents=True, exist_ok=True)
    contact_sheet(image, profile, args.output/'contact-sheet.png')
    if args.clean_alpha is not None:
        target = args.output/'alpha-cleaned.png'
        if target.resolve() == args.sheet.resolve() or target.exists():
            raise ValueError('Cleanup must write a new file')
        cleaned, changed = clean_alpha(image, args.clean_alpha)
        cleaned.save(target)
        report['cleanup'] = dict(threshold=args.clean_alpha, changed_pixels=changed,
                                 source_sha256=hashlib.sha256(args.sheet.read_bytes()).hexdigest(),
                                 output_sha256=hashlib.sha256(target.read_bytes()).hexdigest(),
                                 operation='Only alpha 1..threshold set to zero; RGB preserved',
                                 after=inspect(cleaned, profile))
    (args.output/'report.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
    keys = ('slot','frame','height','height_spread_percent','height_check','foot_delta','foot_check','edge_pixels','overflow','border_noise_pixels','fringe_noise_pixels','palette_distance','strike_frame')
    lines = ['| '+' | '.join(keys)+' |', '| '+' | '.join(['---']*len(keys))+' |']
    lines += ['| '+' | '.join(str(row[key]) for key in keys)+' |' for row in report['frames']]
    (args.output/'report.md').write_text('\n'.join(lines)+'\n', encoding='utf-8')
    print('SPRITE_QA frames=',len(report['frames']),'strike=',report['has_strike_frame'])


if __name__ == '__main__':
    main()
