"""Measure GPU renders and compose screenshots; never changes source artwork."""
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

from analyze_v131_color_harmony import colors, js

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v131_color_a2'


def main():
    ids = json.loads((OUT / 'atlas-ids.json').read_text(encoding='utf-8'))
    arrays = {mode: np.asarray(Image.open(OUT / f'atlas-{mode}.png').convert('RGBA'))
              for mode in ('original', 'strong', 'original-flash', 'strong-flash')}
    stats = {}
    for mode in ('original', 'strong'):
        rows = {}
        for i, unit_id in enumerate(ids):
            x, y = i % 6 * 160, i // 6 * 160
            crop = arrays[mode][y:y+160, x:x+160]
            mask = crop[..., 3] > 127
            value, cv = colors(crop[..., :3][mask], crop[..., 3][mask])
            rows[unit_id] = dict(S=float(value[0]), V=float(value[1]), Y=float(value[2]),
                                 luminance_cv=float(cv), hue=value[3:].tolist())
        stats[mode] = rows
    silhouette = {}
    for i, unit_id in enumerate(ids):
        x, y = i % 6 * 160, i // 6 * 160
        a, b = [arrays[m][y:y+160, x:x+160, 3] > 127 for m in ('original', 'strong')]
        silhouette[unit_id] = float(100 * (a & b).sum() / max(1, (a | b).sum()))
    def summary(mode, subset):
        rows = stats[mode]
        matches = {unit_id: min(subset, key=lambda other: js(np.array(rows[unit_id]['hue']),
                   np.array(stats['original'][other]['hue']))) for unit_id in subset}
        return dict(mean_S=float(np.mean([rows[k]['S'] for k in subset])),
                    mean_V=float(np.mean([rows[k]['V'] for k in subset])),
                    min_pair_hue_JS_x100=float(100 * min(js(np.array(rows[a]['hue']), np.array(rows[b]['hue']))
                    for i, a in enumerate(subset) for b in subset[i+1:])),
                    nearest_original_palette=matches, palette_matches=sum(k == v for k, v in matches.items()))
    a, b = arrays['original-flash'], arrays['strong-flash']
    opaque = (a[..., 3] > 250) & (b[..., 3] > 250)
    white = np.min(b[..., :3], axis=2) >= 250
    core = (a[..., 3] == 255) & (b[..., 3] == 255)
    # A translucent white overlay still blends with its differently shaded body.
    # Quantized output alpha 255 can include that fringe: do not require RGB equality.
    max_core_delta = int(np.abs(a[..., :3].astype(int)-b[..., :3].astype(int))[core].max())
    near_white_pct = float((np.min(b[..., :3], axis=2)[core] >= 245).mean()*100)
    result = dict(species=stats, silhouette_IoU_pct=silhouette,
                  six_species={m: summary(m, ids[:6]) for m in stats},
                  ranked_and_six={m: summary(m, ids) for m in stats},
                  flash=dict(opaque_pixels=int(opaque.sum()), white_pixels=int((white & opaque).sum()),
                             opaque_RGB_exact=bool(np.array_equal(a[..., :3][opaque], b[..., :3][opaque])),
                             max_core_composite_RGB_delta=max_core_delta, near_white_core_pct=near_white_pct),
                  static_fps=json.loads((OUT / 'color-result.json').read_text())['measurements'])
    boxes = json.loads((OUT / 'color-result.json').read_text())['boxes']
    screen_stats = {}
    for mode in ('original', 'weak', 'strong', 'B'):
        image = Image.open(OUT / f'color-{mode}.png').convert('RGB')
        samples = []
        for x, y, width, height in boxes.values():
            crop = image.crop((round(x), round(y), round(x+width), round(y+height)))
            samples.append(colors(np.asarray(crop))[0][:2])
        mean = np.mean(samples, axis=0)
        screen_stats[mode] = dict(S=float(mean[0]), V=float(mean[1]))
    result['same_body_AABB_screen_proxy'] = screen_stats
    canvas = Image.new('RGB', (960, 640), '#181a22')
    draw = ImageDraw.Draw(canvas)
    for i, (mode, title) in enumerate([('original', 'Original'), ('weak', 'Weak A (0146a)'),
                                     ('strong', 'Strong A (source sprites)'), ('B', 'B target (QA only)')]):
        image = Image.open(OUT / f'color-{mode}.png').convert('RGB')
        x, y = i % 2 * 480, i // 2 * 320
        canvas.paste(image.crop((310, 95, 790, 390)), (x, y + 25))
        draw.text((x + 12, y + 6), title, fill='white')
    canvas.save(OUT / 'comparison.png')
    for mode in ('original', 'strong'):
        path = OUT / f'day27-{mode}/scale-natural.json'
        if path.exists():
            data = json.loads(path.read_text())
            result[f'day27_{mode}'] = {key: data[key] for key in
                                     ('fps', 'mean_ms', 'p95_ms', 'max_ms', 'peak_enemies', 'combat_time', 'frames')}
    if all(f'day27_{m}' in result for m in ('original', 'strong')):
        states = []
        keys = ('id', 'hp', 'max_hp', 'atk', 'def', 'interval', 'position')
        for mode in ('original', 'strong'):
            sample = json.loads((OUT / f'day27-{mode}/scale-natural.json').read_text(encoding='utf-8'))
            states.append([{key: actor[key] for key in keys} for actor in sample['actors']])
        result['day27_simulation_equal'] = states[0] == states[1]
        assert result['day27_simulation_equal'], 'Paired DAY27 simulation changed'
    (OUT / 'analysis.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps({key: result[key] for key in ('six_species', 'ranked_and_six', 'flash')}, ensure_ascii=False))
    assert min(silhouette.values()) == 100, 'Original silhouette changed'
    assert max_core_delta <= 5 and near_white_pct > 99, 'White flash core changed visibly'
    assert result['six_species']['strong']['palette_matches'] == 6, 'Six-species color identity changed'


if __name__ == '__main__':
    main()
