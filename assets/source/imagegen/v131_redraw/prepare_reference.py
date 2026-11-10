"""Review-only assembly: no drawing, recoloring or runtime edits."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import shutil

ROOT = Path(__file__).resolve().parents[4]
OUT = ROOT / 'tmp/v131_redraw/pilot'
OUT.mkdir(parents=True, exist_ok=True)
FONT = ImageFont.truetype('C:/Windows/Fonts/malgun.ttf', 18)
SMALL = ImageFont.truetype('C:/Windows/Fonts/malgun.ttf', 14)
SPECIES = ('goblin', 'imp', 'bridge_troll')
PORTRAITS = ('assets/sprites/portraits/uiux3d/gob_base.png',
             'assets/sprites/portraits/uiux3d/pynn_base.png',
             'assets/sprites/v130r/bridge_troll/portrait_bridge_troll_base.png')

def fit(im, box):
    im = im.convert('RGBA')
    im.thumbnail(box, Image.Resampling.LANCZOS)
    return im

board = Image.new('RGB', (960, 840), '#242a2d')
d = ImageDraw.Draw(board)
for row, (species, portrait) in enumerate(zip(SPECIES, PORTRAITS)):
    y = row*280
    d.text((12,y+8), f'{species} / CURRENT SE + NE / PORTRAIT', font=FONT, fill='#e2dccd')
    for col, suffix in enumerate(('', '_ne')):
        path = ROOT/f'assets/sprites/v130r/quarter_final/{species}/{species}_sheet{suffix}.png'
        im = Image.open(path).convert('RGBA')
        cell = im.crop((0,0,im.width//4,im.height//4))
        cell = fit(cell,(230,230))
        board.paste(cell,(12+col*250,y+42),cell)
    im = fit(Image.open(ROOT/portrait),(420,230))
    board.paste(im,(520,y+42),im)
board.save(OUT/'original-reference.png')

for name in ('gif-reference.png','comparison.png'):
    source = ROOT.parent/'mawangseong-v131/tmp/v131_color'/name
    if source.exists():
        im=Image.open(source)
        im.thumbnail((960,960))
        im.save(OUT/f'color-{name}')

palette = ['#22232C','#39323A','#023B4B','#555A5E','#86655D','#9D7C5B']
guide = Image.new('RGB',(960,540),'#20272a')
g=ImageDraw.Draw(guide)
g.text((20,14),'PILOT / 256 x 256 / foot pivot (128,232) / top reserve 24 px',font=FONT,fill='white')
for i,label in enumerate(('SMALL 152 px','MEDIUM 176 px','LARGE 208 px')):
    x=30+i*310; y=70
    g.rectangle((x,y,x+255,y+255),outline='#9bafa9',width=2)
    g.line((x,y+24,x+255,y+24),fill='#a78b62',width=1)
    g.line((x,y+232,x+255,y+232),fill='#d89051',width=2)
    g.line((x+128,y,x+128,y+255),fill='#426b70',width=1)
    g.text((x,y+270),label,font=FONT,fill='white')
    g.text((x,y+300),'No artwork: alignment guide only',font=SMALL,fill='#aab6b4')
for i,c in enumerate(palette):
    x=30+i*150
    g.rectangle((x,432,x+130,477),fill=c)
    g.text((x,487),c,font=FONT,fill='white')
guide.save(OUT/'common-guide.png')
# Unlabelled six-cell helper: explicit physical coordinates, no sprite content.
strip=Image.new('RGBA',(1536,256),(0,0,0,0)); sd=ImageDraw.Draw(strip)
for i in range(6):
    x=i*256
    sd.rectangle((x,0,x+255,255),outline='#555A5E',width=1)
    sd.line((x,232,x+255,232),fill='#9D7C5B',width=1)
    sd.line((x+128,0,x+128,255),fill='#023B4B',width=1)
strip.save(OUT/'six-cell-guide.png')
print('Reference previews and guides created; no runtime files written.')
