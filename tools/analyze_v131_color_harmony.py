"""Measure existing pixels; never recolors, masks, or overwrites artwork."""
import csv
import io
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v131_color'
HANDOFF = ROOT / 'docs/handoff'
IDS = ('goblin', 'slime', 'imp', 'explorer', 'thief', 'selen_trainee_paladin')


def load(path):
    return json.loads((ROOT / path).read_text(encoding='utf-8-sig'))


CATALOG = load('data/uiux_actor_art.json')


def colors(rgb, weights=None):
    rgb = np.asarray(rgb, dtype=float).reshape(-1, 3) / 255
    weights = np.ones(len(rgb)) if weights is None else weights
    weights = weights / weights.sum()
    v = rgb.max(1)
    delta = v - rgb.min(1)
    saturation = np.divide(delta, v, out=np.zeros_like(v), where=v > 0)
    hue, k = np.zeros(len(v)), rgb.argmax(1)
    for channel in range(3):
        mask = (k == channel) & (delta > 0)
        hue[mask] = ((rgb[mask, (channel + 1) % 3] - rgb[mask, (channel + 2) % 3])
                     / delta[mask] + 2 * channel)
    hue = hue * 60 % 360
    linear = np.where(rgb <= .04045, rgb / 12.92, ((rgb + .055) / 1.055) ** 2.4)
    luma = linear @ np.array([.2126, .7152, .0722])
    bins = np.where((saturation >= .15) & (v >= .1), (hue // 30).astype(int), 12)
    histogram = np.bincount(bins, weights=weights, minlength=13)
    mean = luma @ weights
    cv = np.sqrt(((luma - mean) ** 2) @ weights) / max(mean, .000001)
    return np.r_[saturation @ weights * 100, v @ weights * 100, mean, histogram], cv


def measure(path, sprite=False, warm=False):
    path = Path(path)
    array = np.asarray(Image.open(path).convert('RGBA'))
    weight = array[..., 3] / 255
    mask = weight > .5
    if sprite:
        key = 'res://' + path.relative_to(ROOT).as_posix()
        info = next((v for v in CATALOG.values() if v.get('path') == key), None)
        if info:
            union = np.zeros(weight.shape, bool)
            for x, y, dx, dy in info['regions']:
                union[y:y + dy, x:x + dx] = True
            mask &= union
    if warm:
        hsv = np.asarray(Image.fromarray(array[..., :3]).convert('HSV')) / 255
        mask &= (hsv[..., 0] * 360 >= 10) & (hsv[..., 0] * 360 < 65)
        mask &= (hsv[..., 1] >= .35) & (hsv[..., 2] >= .5)
    return colors(array[..., :3][mask], weight[mask])[0]


def contrast(a, b):
    return (np.maximum(a, b) + .05) / (np.minimum(a, b) + .05)


def js(p, q):
    mean = (p + q) / 2
    def kl(a):
        mask = a > 0
        return np.sum(a[mask] * np.log2(a[mask] / mean[mask]))
    return (kl(p) + kl(q)) / 2


def palette_audit():
    rows = list(csv.DictReader((HANDOFF / 'V131_COMBAT_FEEL_AUDIT_2026-10-20.csv').open(encoding='utf-8-sig')))
    names = load('data/v130r/upkeep.json')['monsters']
    paths = [('cave', 'assets/maps/v130r_step1/background/cave_background.png'),
             ('stone', 'assets/maps/v130r_step2/floor_cells.png'),
             ('water', 'assets/maps/v130r_step2/water_cells.png')]
    background = np.array([measure(ROOT / p) for _, p in paths])
    base = background.mean(0)
    warm = measure(ROOT / paths[0][1], warm=True)
    values, all_paths = [], []
    for row in rows:
        pp = [row['sprite_path'][6:]]
        if row['faction'] == 'monster':
            pp.append(pp[0].replace('_sheet.png', '_sheet_ne.png'))
        all_paths.append(pp)
        values.append(np.mean([measure(ROOT / p, sprite=True) for p in pp], axis=0))
    values = np.array(values)
    ratios = contrast(values[:, 2], base[2])
    hue_distance = np.array([js(a[3:], base[3:]) for a in values])
    features = np.c_[values[:, :2], ratios, hue_distance]
    scores = np.mean([[(np.sum(features[:, j] < x) + .5 * np.sum(features[:, j] == x))
                      / len(rows) * 100 for j, x in enumerate(row)] for row in features], axis=1)
    buffer = io.StringIO(newline='')
    writer = csv.writer(buffer, lineterminator='\n')
    writer.writerow(['rank', 'faction', 'id', 'name', 'runtime_path', 'ne_path', 'S_pct', 'V_pct',
                     'Y', 'C_base', 'C_cave', 'C_stone', 'C_water', 'C_warm_proxy', 'hue_JS', 'score']
                    + [f'H_{i*30}_{(i+1)*30}_pct' for i in range(12)] + ['neutral_pct'])
    for rank, index in enumerate(np.argsort(-scores, kind='stable'), 1):
        row, value = rows[index], values[index]
        metrics = [*value[:3], ratios[index], *[contrast(value[2], b) for b in [*background[:, 2], warm[2]]],
                   hue_distance[index], scores[index], *(value[3:] * 100)]
        writer.writerow([rank, row['faction'], row['id'], names.get(row['id'], {}).get('display_name', row['name']),
                         row['sprite_path'], 'res://' + all_paths[index][1] if len(all_paths[index]) > 1 else '']
                        + [f'{v:.6f}' for v in metrics])
    (HANDOFF / 'V131_COLOR_HARMONY_PALETTE_2026-10-20.csv').write_text(buffer.getvalue(), encoding='utf-8')
    return {name: dict(S_pct=a[0], V_pct=a[1], Y=a[2]) for (name, _), a in zip(paths, background)}


def gif_audit():
    result = {}
    for label in ('before', 'after'):
        gif = Image.open(ROOT / f'tmp/v131_feel/{label}.gif')
        measurements = {'screen': [], 'unit_region': []}
        exact = 0
        for i in range(gif.n_frames):
            gif.seek(i)
            png = Image.open(ROOT / f'tmp/v131_feel/{label}/{label}_{i:02}.png').convert('RGB')
            exact += np.array_equal(np.asarray(gif.convert('RGB')),
                                    np.asarray(png.quantize(colors=256, method=Image.Quantize.MEDIANCUT).convert('RGB')))
            for area, rect in [('screen', None), ('unit_region', (403, 140, 550, 336))]:
                pair = []
                for image in (png, gif.convert('RGB')):
                    image = image.crop(rect) if rect else image
                    a, cv = colors(np.asarray(image))
                    pair.append([*a[:3], cv])
                measurements[area].append(pair)
        result[label] = {key: np.mean(value, axis=0).tolist() for key, value in measurements.items()}
        result[label]['exact_adaptive_256_frames'] = int(exact)
    return result


def candidate_audit():
    rows = list(csv.DictReader((HANDOFF / 'V131_COMBAT_FEEL_AUDIT_2026-10-20.csv').open(encoding='utf-8-sig')))
    result = {}
    for id in IDS:
        path = next(row['sprite_path'][6:] for row in rows if row['id'] == id)
        original = Image.open(ROOT / path).convert('RGBA')
        candidate = Image.open(OUT / f'{id}-generated.png').convert('RGBA')
        # Resampling is only for a measurement; no modified artwork is written.
        resized = candidate.resize(original.size, Image.Resampling.NEAREST)
        a = np.asarray(original.getchannel('A')) > 127
        b = np.asarray(resized.getchannel('A')) > 127
        ious, occupancy = [], []
        for i in range(16):
            y, x = i // 4, i % 4
            ys = slice(round(y * a.shape[0] / 4), round((y + 1) * a.shape[0] / 4))
            xs = slice(round(x * a.shape[1] / 4), round((x + 1) * a.shape[1] / 4))
            aa, bb = a[ys, xs], b[ys, xs]
            ious.append(100 * (aa & bb).sum() / max(1, (aa | bb).sum()))
            occupancy.append(int(bb.sum()))
        src = np.asarray(original); dst = np.asarray(candidate)
        sm = colors(src[..., :3][src[..., 3] > 127])[0]
        dm = colors(dst[..., :3][dst[..., 3] > 127])[0]
        alpha = candidate.getchannel('A')
        result[id] = {'original_size': original.size, 'generated_size': candidate.size,
                      'alpha_extrema': alpha.getextrema(), 'transparent_pixels': alpha.histogram()[0],
                      'occupied_cells': sum(n > 0 for n in occupancy),
                      'silhouette_IoU_pct': float(np.mean(ious)), 'frame_IoU_pct': ious,
                      'S_original_candidate': [sm[0], dm[0]], 'V_original_candidate': [sm[1], dm[1]],
                      'hue_original': sm[3:].tolist(), 'hue_candidate': dm[3:].tolist()}
    return result


def rendered_audit():
    path = OUT / 'color-result.json'
    if not path.exists() or not (OUT / 'color-C.png').exists():
        return None
    boxes = json.loads(path.read_text(encoding='utf-8'))['boxes']
    stats = {}
    canvas = Image.new('RGB', (960, 640), '#181a22')
    draw = ImageDraw.Draw(canvas)
    for index, mode in enumerate(('original', 'A', 'B', 'C')):
        image = Image.open(OUT / f'color-{mode}.png').convert('RGB')
        stats[mode] = {}
        for id, (x, y, width, height) in boxes.items():
            crop = image.crop((round(x), round(y), round(x + width), round(y + height)))
            values, cv = colors(np.asarray(crop))
            stats[mode][id] = {'S': values[0], 'V': values[1], 'Y': values[2],
                               'luminance_cv': cv, 'hue': values[3:].tolist()}
        x, y = (index % 2) * 480, (index // 2) * 320
        draw.text((x + 12, y + 6), mode, fill='white')
        canvas.paste(image.crop((310, 95, 790, 390)), (x, y + 25))
    canvas.save(OUT / 'comparison.png')
    summaries = {}
    for mode, rows in stats.items():
        pairs = [js(np.array(rows[a]['hue']), np.array(rows[b]['hue']))
                 for i, a in enumerate(IDS) for b in IDS[i + 1:]]
        matches = {id: min(IDS, key=lambda other: js(np.array(row['hue']),
                        np.array(stats['original'][other]['hue']))) for id, row in rows.items()}
        summaries[mode] = {'mean_S': float(np.mean([row['S'] for row in rows.values()])),
                           'mean_V': float(np.mean([row['V'] for row in rows.values()])),
                           'min_pair_hue_JS_x100': float(min(pairs) * 100),
                           'nearest_original_palette': matches,
                           'palette_matches_out_of_6': sum(a == b for a, b in matches.items())}
    return {'sampling': 'Same original body AABB, includes transparent background; proxy only, not a human recognition test.',
            'species': stats, 'summaries': summaries}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    result = {'background': palette_audit(), 'gif': gif_audit(), 'candidates': candidate_audit(),
              'rendered': rendered_audit()}
    (OUT / 'analysis.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print('COLOR_ANALYSIS 57 species, 24 GIF frames, 96 candidate cells')
    for id, row in result['candidates'].items():
        print(id, 'IoU', round(row['silhouette_IoU_pct'], 2), 'S', [round(v, 2) for v in row['S_original_candidate']])


if __name__ == '__main__':
    main()
