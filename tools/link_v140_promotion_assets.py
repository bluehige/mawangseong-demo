"""Copy the 32 approved forms losslessly; never alter source pixels or artwork."""
from pathlib import Path
import json
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]


def connect():
    path = ROOT / 'data/unit_visual_profiles.json'
    document = json.loads(path.read_text(encoding='utf-8'))
    report = []
    for batch in ('pilot2', 'batch1', 'batch2'):
        draft = json.loads((ROOT / f'data/v140/unit_visual_profiles_{batch}.draft.json').read_text(encoding='utf-8'))
        for form, spec in draft['profiles'].items():
            profile = {k: v for k, v in spec.items() if k in ('monster_id', 'directions', 'hp_offset', 'name_offset', 'base_name_offset', 'size_class')}
            profile.update(enabled=True, id=form, runtime_connection=True)
            base = document['units'][spec['monster_id']]
            redraw = document.get('redraw_profiles', {}).get(spec['monster_id'], {})
            if redraw.get('enabled'): base = redraw
            height = float(base['display_height'])
            # The adopted silhouette grows by its draft multiplier. Giant Nubi
            # deliberately starts from LARGE, matching the adopted bear body.
            if spec['size_class'] == 'LARGE': height = max(height, 154.56)
            profile['display_height'] = min(192, round(height * spec['scale_draft'], 3))
            runtime_paths = []
            for direction, entry in profile['directions'].items():
                source = ROOT / entry['sheet']
                runtime = f'assets/sprites/monsters/v140_promotion/{form}_{direction.lower()}_sheet.png'
                copy_png(source, runtime)
                entry['sheet'] = 'res://' + runtime
                image = Image.open(source).convert('RGBA')
                geometry = {}
                for animation in entry['animations'].values():
                    for index in animation['frames']:
                        box = ((index % 6)*256, (index//6)*256, (index%6+1)*256, (index//6+1)*256)
                        bounds = image.crop(box).getchannel('A').getbbox()
                        assert bounds
                        x, y, r, b = bounds
                        geometry[str(index)] = {'bounds':[x,y,r-x,b-y], 'pivot':entry['pivot']}
                entry['frame_geometry'] = geometry
                runtime_paths.append(runtime)
            portraits = {}
            for emotion, source in spec['portraits'].items():
                runtime = f'assets/sprites/portraits/v140_promotion/{form}_{emotion}.png'
                copy_png(ROOT/source, runtime)
                portraits[emotion] = 'res://' + runtime
                runtime_paths.append(runtime)
            profile['portraits'] = portraits
            # Monsters use "down" while the authored sheet names this row "death".
            for entry in profile['directions'].values():
                entry['animations']['down'] = entry['animations']['death'].copy()
            profile['source_path'] = profile['directions']['SE']['sheet']
            profile['faction'] = 'monster'
            document['units'][form] = profile
            source_doc = ROOT / f'assets/source/imagegen/v140_promotion/{batch}/{form}/SOURCE.md'
            text = source_doc.read_text(encoding='utf-8')
            text = '\n'.join(line for line in text.splitlines() if 'Runtime image path:' not in line)
            text += '\n' + '\n'.join('- Runtime image path: ' + p for p in runtime_paths)
            text += '\n\n0189a runtime copy: approved assembled sheet/portrait pixels unchanged; PNG lossless optimize=True, compression level9. Source originals and all generation records preserved.\n'
            source_doc.write_text(text, encoding='utf-8')
            report.append({'form':form, 'species':spec['monster_id'], 'scale':spec['scale_draft'], 'base_height':height, 'display_height':profile['display_height'], 'paths':runtime_paths})
    path.write_text(json.dumps(document, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    target = ROOT/'data/v140/promotion_asset_manifest.json'
    target.write_text(json.dumps(report, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    print(f'Connected {len(report)} forms / {sum(len(e["paths"]) for e in report)} PNGs')


def copy_png(source, runtime):
    target = ROOT/runtime
    target.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(source) as image:
        image.save(target, optimize=True, compress_level=9)
        with Image.open(target) as copied:
            assert image.convert('RGBA').tobytes() == copied.convert('RGBA').tobytes()


if __name__ == '__main__': connect()
