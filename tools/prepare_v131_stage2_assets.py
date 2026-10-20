"""Preserve native generated alpha; resize/repack only, with provenance and QA."""
from pathlib import Path
import hashlib
import json
import shutil
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v131_feel/stage2'
SOURCE = ROOT / 'assets/source/imagegen/v131_combat_effects_stage2'
RUNTIME = ROOT / 'assets/sprites/effects/v131_stage2'


def main():
    manifest = json.loads((OUT / 'generated.json').read_text(encoding='utf-8'))
    assert len(manifest) == 10
    SOURCE.mkdir(parents=True, exist_ok=True)
    RUNTIME.mkdir(parents=True, exist_ok=True)
    report = []
    # This is a QA contact sheet of generated pixels, not a runtime drawn effect.
    contact = Image.new('RGB', (960, 800), '#252e2e')
    draw = ImageDraw.Draw(contact)
    for row, entry in enumerate(manifest):
        asset = entry['id']
        original = SOURCE / (asset + '_generated.png')
        shutil.copy2(entry['path'], original)
        image = Image.open(original)
        assert image.mode == 'RGBA', (asset, image.mode)
        alpha = image.getchannel('A')
        assert alpha.getextrema()[0] == 0 and alpha.getextrema()[1] >= 240, (asset, alpha.getextrema())
        transparent = alpha.histogram()[0] / (image.width*image.height)
        assert transparent > .35, (asset, transparent)
        assert image.width == image.height and image.width % 2 == 0
        runtime = image.resize((512,512),Image.Resampling.LANCZOS)
        runtime.save(RUNTIME / (asset + '.png'), optimize=True)
        cells = []
        for i in range(4):
            frame = runtime.crop(((i%2)*256,(i//2)*256,(i%2+1)*256,(i//2+1)*256))
            fa = frame.getchannel('A')
            assert fa.getbbox(), (asset, i, 'empty frame')
            cells.append({'alpha_bounds': fa.getbbox(), 'alpha_sum': sum(v*n for v,n in enumerate(fa.histogram()))})
            frame.thumbnail((160,72),Image.Resampling.LANCZOS)
            contact.paste(frame,(240+i*175+(160-frame.width)//2,row*80+(80-frame.height)//2),frame)
        draw.text((12,row*80+30),asset,fill='#eee4cb')
        (SOURCE / (asset + '_PROMPT.txt')).write_text(entry['prompt']+'\n',encoding='utf-8')
        report.append({'id':asset,'source_size':image.size,'native_zero_alpha_fraction':transparent,'frames':cells,
                       'source_sha256':hashlib.sha256(original.read_bytes()).hexdigest()})
    lines = ['# V131 combat effects stage2', '', '- Generation model: GPT internal image generation',
             '- Generated date: 2026-10-20', '- Target version: v1.3.1', '']
    for entry in manifest:
        asset = entry['id']
        lines.extend(['- Source image path: '+(SOURCE / (asset+'_generated.png')).relative_to(ROOT).as_posix(),
                      '- Runtime image path: '+(RUNTIME / (asset+'.png')).relative_to(ROOT).as_posix()])
    lines.extend(['', 'Each *_PROMPT.txt is the exact built-in image_gen prompt; transparent_background=true.',
                  'Original RGBA bytes preserved. Runtime: whole sheet resized to 512x512 with Lanczos, PNG optimization.',
                  'No background removal, recoloring, alpha substitution or locally painted pixels. 2x2 = four frames per sheet.',
                  'Generated native-alpha sprites matched to 1.4x units and strong A dungeon palette. Runtime scales and profiles live in data/v131_combat_effects.json.',
                  'QA contact sheet / alpha audit remain untracked under tmp/v131_feel/stage2/.'])
    (SOURCE / 'SOURCE.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    contact.save(OUT / 'contact-sheet.png')
    (OUT / 'asset-audit.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print('STAGE2_ASSETS native-alpha=10/10 frames=40 contact=960x800')


if __name__ == '__main__':
    main()
