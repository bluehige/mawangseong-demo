"""Package GPT-generated artwork; only resize, alpha composite and encode icons.

Never draws or filters mascot artwork. Candidate originals remain byte-identical.
"""
from pathlib import Path
import argparse
import json
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
BRAND = ROOT / 'assets/branding'
BG = (255, 241, 214, 255)


def on_background(art, size):
    image = Image.new('RGBA', (size, size), BG)
    image.alpha_composite(art.resize((size, size), Image.Resampling.LANCZOS))
    return image


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--selected', type=int, required=True, choices=range(1, 5))
    parser.add_argument('--release', type=Path, required=True)
    args = parser.parse_args()
    candidates = []
    report = []
    for number in range(1, 5):
        path = BRAND / f'icon_candidates/candidate_{number:02}.png'
        art = Image.open(path).convert('RGBA')
        alpha = art.getchannel('A')
        assert alpha.getextrema()[0] == 0 and alpha.getextrema()[1] == 255
        report.append({'candidate': number, 'size': art.size,
                       'alpha_extrema': alpha.getextrema(), 'bbox': alpha.getbbox()})
        candidates.append(art)
    art = candidates[args.selected - 1]
    # Tight content re-centred inside the adaptive icon's 66/108 safe circle.
    # Measure visible pixels, without changing the generated alpha or artwork.
    ys, xs = np.nonzero(np.array(art.getchannel('A')) >= 16)
    bbox = (int(xs.min()),int(ys.min()),int(xs.max())+1,int(ys.max())+1)
    cropped = art.crop(bbox)
    radius = float(np.hypot(xs-(bbox[0]+bbox[2])/2,ys-(bbox[1]+bbox[3])/2).max())
    diameter = 254
    factor = (diameter/2) / radius
    cropped = cropped.resize(tuple(round(v * factor) for v in cropped.size), Image.Resampling.LANCZOS)
    foreground = Image.new('RGBA', (432, 432), (0, 0, 0, 0))
    foreground.alpha_composite(cropped, ((432-cropped.width)//2, (432-cropped.height)//2))
    foreground.save(BRAND/'android_foreground_432.png')
    Image.new('RGBA', (432, 432), BG).save(BRAND/'android_background_432.png')
    # Legacy/desktop art fills the square more than the adaptive foreground.
    icon_art = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ratio = 450 / max(art.crop(bbox).size)
    content = art.crop(bbox).resize(tuple(round(v*ratio) for v in art.crop(bbox).size), Image.Resampling.LANCZOS)
    icon_art.alpha_composite(content, ((512-content.width)//2,(512-content.height)//2))
    app = on_background(icon_art, 512)
    app.save(BRAND/'app_icon.png')
    app.resize((192,192),Image.Resampling.LANCZOS).save(BRAND/'android_launcher_192.png')
    app.save(BRAND/'app_icon.ico', sizes=[(v,v) for v in (16,24,32,48,64,128,256)])
    args.release.mkdir(parents=True, exist_ok=True)
    app.save(args.release/'store_icon_512.png')
    # Labels are QA annotations, never part of the app artwork.
    sheet = Image.new('RGB',(1440,1400),'#eee8dd')
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.truetype('C:/Windows/Fonts/arial.ttf',24)
    for i,candidate in enumerate(candidates):
        x,y = (i%2)*720,(i//2)*700
        draw.text((x+20,y+15),f'{i+1}'+('  SELECTED' if i+1==args.selected else ''),font=font,fill='black')
        for size,offset in [(512,(20,60)),(96,(550,90)),(48,(570,270))]:
            thumb=on_background(candidate,size).convert('RGB')
            sheet.paste(thumb,(x+offset[0],y+offset[1]))
            draw.text((x+offset[0],y+offset[1]+size+10),f'{size}px',font=font,fill='black')
    (ROOT/'docs/qa').mkdir(exist_ok=True)
    sheet.save(ROOT/'docs/qa/0180_icon_candidates.png')
    sheet.thumbnail((960,960),Image.Resampling.LANCZOS)
    sheet.save(ROOT/'tmp/0180/icon_candidates_preview.png')
    result={'selected':args.selected,'candidates':report,
            'adaptive_content_box':foreground.getchannel('A').getbbox(),
            'safe_circle_diameter':264,'foreground_visible_diameter':diameter,
            'ico_sizes':sorted(Image.open(BRAND/'app_icon.ico').ico.sizes()),
            'store_size':app.size,'store_mode':app.mode}
    (ROOT/'tmp/0180/branding.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
    print(json.dumps(result))


if __name__=='__main__': main()
