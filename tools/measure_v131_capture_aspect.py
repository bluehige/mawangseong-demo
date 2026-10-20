"""Measure alpha>=128 sprite bounds through recorded live renderer transforms."""
from pathlib import Path
import csv
import json
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
PILOT = ROOT / 'tmp/v131_redraw/pilot2'
OUT = PILOT / 'aspect'
CASES = ['legacy-before', 'legacy-after', 'fixed-before', 'fixed-after',
         'normal-window-before', 'normal-window-after',
         'normal-fullscreen-before', 'normal-fullscreen-after']


def matrix(values):
    x, y, u, v, tx, ty = values
    return np.array([[x, u, tx], [y, v, ty], [0, 0, 1]])


def bounds(points, transform):
    # Opaque pixel centres plus their transformed half-pixel extents. This uses
    # the actual silhouette, not the four corners of its enclosing rectangle.
    projected = points @ transform[:2, :2].T
    extent = np.ptp(projected, axis=0) + np.abs(transform[:2, :2]).sum(axis=1)
    return extent


def folder(case):
    paths = list((OUT / 'profiles' / ('v131_feel-' + case)).rglob('aspect.json'))
    if len(paths) != 1:
        raise RuntimeError(f'Expected one measurement for {case}: {paths}')
    return paths[0].parent


def main():
    rows, summary = [], {}
    cache = {}
    for case in CASES:
        data = json.loads((folder(case) / 'aspect.json').read_text())
        assert len(data) == 48
        for frame in data:
            stretch = matrix(frame['stretch'])
            resize = np.diag([frame['capture'][0] / frame['raw'][0],
                              frame['capture'][1] / frame['raw'][1], 1])
            for actor in frame['actors']:
                key = (actor['sheet'], tuple(actor['region']))
                if key not in cache:
                    image = Image.open(ROOT / actor['sheet'].removeprefix('res://')).convert('RGBA')
                    x, y, w, h = actor['region']
                    alpha = np.array(image.crop((x, y, x+w, y+h)))[:, :, 3]
                    ys, xs = np.nonzero(alpha >= 128)
                    cache[key] = np.column_stack((xs+.5, ys+.5))
                points = cache[key].copy()
                source = bounds(points, np.eye(3))
                if actor['flip_h']: points[:, 0] *= -1
                if actor['flip_v']: points[:, 1] *= -1
                canvas = matrix(actor['canvas'])
                world = bounds(points, canvas)
                raw = bounds(points, stretch @ canvas)
                output = bounds(points, resize @ stretch @ canvas)
                row = dict(case=case, species=actor['id'], direction=frame['direction'],
                           sample=frame['sample'], animation_frame=actor['frame'],
                           source_w=source[0], source_h=source[1], source_ratio=source[0]/source[1],
                           canvas_w=world[0], canvas_h=world[1], canvas_ratio=world[0]/world[1],
                           raw_w=raw[0], raw_h=raw[1], raw_ratio=raw[0]/raw[1],
                           capture_w=output[0], capture_h=output[1], capture_ratio=output[0]/output[1],
                           gif_w=output[0]/2, gif_h=output[1]/2,
                           ratio_multiplier=(output[0]/output[1])/(source[0]/source[1]),
                           scale_xy=actor['scale'][0]/actor['scale'][1], rotation=actor['rotation'],
                           live_clock=actor['live_clock'])
                rows.append(row)
        values = [r for r in rows if r['case'] == case]
        summary[case] = dict(window=data[0]['window'], raw=data[0]['raw'],
                             window_mode=data[0]['window_mode'], capture=data[0]['capture'],
                             stretch=data[0]['stretch'], samples=len(values),
                             min_multiplier=min(r['ratio_multiplier'] for r in values),
                             max_multiplier=max(r['ratio_multiplier'] for r in values),
                             max_scale_xy=max(r['scale_xy'] for r in values))
        if not case.startswith('legacy'):
            assert all(abs(r['ratio_multiplier']-1)<.002 for r in values), case
            assert all(abs(r['scale_xy']-1)<.00001 for r in values), case
    with (OUT / 'measurements.csv').open('w', newline='', encoding='utf-8') as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0].keys()); writer.writeheader(); writer.writerows(rows)
    (OUT / 'summary.json').write_text(json.dumps(summary, indent=2)+'\n')
    (OUT / 'sample12.json').write_text(json.dumps([r for r in rows if r['sample']==12 and r['direction']==0], indent=2)+'\n')

    # Actual new 16:9 EXE captures, original and redraw, at exactly the same clock.
    pairs = []
    for left, right in zip(sorted(folder('fixed-before').glob('capture-*.png')),
                           sorted(folder('fixed-after').glob('capture-*.png'))):
        frame = Image.new('RGB', (960, 294), '#20292b'); draw = ImageDraw.Draw(frame)
        draw.text((8, 6), 'ORIGINAL / fixed aspect', fill='white')
        draw.text((488, 6), 'REDRAW / fixed aspect / 2.57x slow', fill='white')
        for x, path in [(0, left), (480, right)]:
            im = Image.open(path).convert('RGB')
            assert im.size == (960, 540)
            frame.paste(im.resize((480, 270), Image.Resampling.LANCZOS), (x, 24))
        pairs.append(frame)
    target = PILOT / 'comparison_fixed.gif'
    # GIF stores centiseconds: alternate 40/50 ms to really average 45 ms.
    pairs[0].save(target, save_all=True, append_images=pairs[1:],
                  duration=[40 if i % 2 == 0 else 50 for i in range(len(pairs))], loop=0)
    assert target.stat().st_size < 30_000_000
    for label in ['before', 'after']:
        Image.open(folder('fixed-'+label) / 'capture-0-12.png').save(PILOT / ('still_fixed_'+label+'.png'))
    print(json.dumps(dict(cases=summary, measurements=len(rows), gif_bytes=target.stat().st_size), indent=2))


if __name__ == '__main__':
    main()
