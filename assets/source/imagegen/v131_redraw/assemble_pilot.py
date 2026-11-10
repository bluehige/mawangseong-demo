"""Assemble generated rows with ONE shared transform; never repair poses.

Only allowed edge cleanup: alpha 1..8 -> 0. RGB/opaque alpha unchanged.
No recoloring, background removal, individual scaling, or foot alignment.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np
import json, csv, hashlib

ROOT=Path(__file__).resolve().parents[4]
SRC=ROOT/'assets/source/imagegen/v131_redraw'
OUT=ROOT/'tmp/v131_redraw/pilot'
IDS=('goblin','imp','bridge_troll')
FONT=ImageFont.truetype('C:/Windows/Fonts/malgun.ttf',18)

def islands(mask):
    visited=np.zeros_like(mask,dtype=bool); sizes=[]
    for y,x in zip(*np.where(mask)):
        if visited[y,x]: continue
        stack=[(y,x)]; visited[y,x]=True; count=0
        while stack:
            yy,xx=stack.pop(); count+=1
            for dy,dx in ((-1,0),(1,0),(0,-1),(0,1),(-1,-1),(-1,1),(1,-1),(1,1)):
                ny,nx=yy+dy,xx+dx
                if 0<=ny<mask.shape[0] and 0<=nx<mask.shape[1] and mask[ny,nx] and not visited[ny,nx]:
                    visited[ny,nx]=True; stack.append((ny,nx))
        sizes.append(count)
    return sum(n<=3 for n in sizes),sum(n for n in sizes if n<=3)

summary={}; rows=[]
for species in IDS:
    folder=SRC/species
    for kind in ('bible','attack'):
        path=folder/f'{kind}-original.png'
        im=Image.open(path)
        a=np.array(im.convert('RGBA'))[:,:,3]
        assert im.mode=='RGBA' and a.min()==0 and a.max()>=250, (species,kind,'native alpha failed')
        assert (a==0).mean()>.1, (species,kind,'insufficient transparent canvas')
        summary[f'{species}_{kind}']={'size':list(im.size),'mode':im.mode,'alpha_min':int(a.min()),'alpha_max':int(a.max()),'transparent_pct':round(float((a==0).mean()*100),3),'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
        if kind=='bible':
            im.thumbnail((960,960)); im.save(OUT/f'{species}-bible.png')
    im=Image.open(folder/'attack-original.png').convert('RGBA')
    raw=np.array(im); count=int(((raw[:,:,3]>0)&(raw[:,:,3]<=8)).sum())
    raw[:,:,3][raw[:,:,3]<=8]=0
    clean=Image.fromarray(raw)
    # Six equal source columns. A common top/bottom region and common scale
    # retain natural foot drift and body size differences between all frames.
    core=raw[:,:,3]>127
    # Crop only fully transparent rows after the allowed alpha threshold.
    # Never drop surviving translucent artwork to improve measurements.
    ys,xs=np.where(raw[:,:,3]>8)
    top,bottom=int(ys.min()),int(ys.max())+1
    cellw=im.width/6
    target_height=208 if species=='bridge_troll' else 152
    scale=min(256/cellw,target_height/(bottom-top))
    row=Image.new('RGBA',(1536,256))
    raw_edge=[]
    for f in range(6):
        x0=round(f*cellw); x1=round((f+1)*cellw)
        cell=clean.crop((x0,top,x1,bottom))
        edge=core[top:bottom,x0:x1]
        raw_edge.append(int(edge[:,0].sum()+edge[:,-1].sum()))
        w,h=round(cell.width*scale),round(cell.height*scale)
        cell=cell.resize((w,h),Image.Resampling.LANCZOS)
        row.alpha_composite(cell,(f*256+round((256-w)/2),232-h))
    row.save(folder/'attack-assembled.png')
    # Requested deliverable is the actual generated WHOLE ROW, not a falsely
    # repaired six-cell sheet. Keep the equal-slice experiment separately.
    prev=im.copy(); prev.thumbnail((960,960)); prev.save(OUT/f'{species}-attack.png')
    probe=row.copy(); probe.thumbnail((960,960)); probe.save(OUT/f'{species}-attack-grid-probe.png')
    heights=[];feet=[];frame_stats=[]
    for f in range(6):
        a=np.array(row.crop((f*256,0,(f+1)*256,256)))[:,:,3]
        m=a>127; yy,xx=np.where(m)
        height=int(yy.max()-yy.min()+1); heights.append(height)
        # Foot baseline proxy: opaque lowest point in central 50% of cell.
        center=m[:,64:192]; cy=np.where(center)[0]
        foot=int(cy.max()) if len(cy) else None; feet.append(foot)
        tiny,tinypx=islands(a>8)
        stat={'species':species,'frame':f+1,'phase':('anticipation','anticipation','strike','recovery','recovery','recovery')[f],
              'height_px':height,'foot_proxy_y':foot,'foot_error_px':None if foot is None else foot-231,
              'top_margin_px':int(yy.min()),'cell_edge_opaque_px':int(m[0,:].sum()+m[-1,:].sum()+m[:,0].sum()+m[:,-1].sum()),
              'source_split_edge_px':raw_edge[f], 'tiny_islands_le3px':tiny,'tiny_island_pixels':tinypx,
              'soft_alpha_pct':round(float(((a>8)&(a<128)).sum()/max(1,(a>8).sum())*100),3)}
        frame_stats.append(stat); rows.append(stat)
    variation=(max(heights)-min(heights))/float(np.mean(heights))*100
    foot_range=max(feet)-min(feet)
    summary[species]={'assembly':{'source_cell_width':cellw,'common_source_y':[top,bottom],'shared_scale':scale,'target_cell':[256,256],'baseline_exclusive_y':232,'per_frame_alignment':False,'per_frame_scaling':False,'alpha_threshold':8,'raw_alpha_pixels_cleared':count},
       'height_variation_pct':round(variation,3),'height_limit_pct':12,'height_pass':variation<=12,
       'foot_proxy_range_px':foot_range,'foot_proxy_pass':foot_range<=3,
       'boundary_proxy_pass':not any(s['cell_edge_opaque_px'] or s['source_split_edge_px'] for s in frame_stats),
       'frames':frame_stats}

(SRC/'measurements.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
with (SRC/'measurements.csv').open('w',encoding='utf-8-sig',newline='') as f:
    writer=csv.DictWriter(f,fieldnames=rows[0].keys());writer.writeheader();writer.writerows(rows)

review=Image.new('RGB',(960,660),'#242a2d'); rd=ImageDraw.Draw(review)
for i,species in enumerate(IDS):
    y=i*220
    rd.text((12,y+8),f'{species} | F1-2 예비 / F3 타격 / F4-6 후딜',font=FONT,fill='#ded8cb')
    strip=Image.open(OUT/f'{species}-attack-grid-probe.png').convert('RGBA')
    review.paste(strip,(0,y+45),strip)
    for c in range(6):
        x=c*160
        rd.rectangle((x,y+45,x+159,y+204),outline='#4a585b',width=1)
        rd.line((x,y+190,x+159,y+190),fill='#8a674b',width=1)
review.save(OUT/'attack-review.png')

raw_review=Image.new('RGB',(960,900),'#242a2d'); rr=ImageDraw.Draw(raw_review)
for i,species in enumerate(IDS):
    y=i*300
    rr.text((12,y+8),f'{species} | GPT 원본 한 줄 / 재생성 없음',font=FONT,fill='#ded8cb')
    strip=Image.open(OUT/f'{species}-attack.png').convert('RGBA')
    strip.thumbnail((870,250));raw_review.paste(strip,((960-strip.width)//2,y+42),strip)
raw_review.save(OUT/'attack-original-review.png')

# Reviewer comparison: cropped original sprite and full three-view bible
# scaled only for layout, on a neutral review background.
board=Image.new('RGB',(960,900),'#242a2d'); d=ImageDraw.Draw(board)
for i,species in enumerate(IDS):
    y=i*300; d.text((16,y+8),f'{species} | 원작 SE/NE → 파일럿 바이블',font=FONT,fill='#ded8cb')
    for col,suffix in enumerate(('', '_ne')):
        im=Image.open(ROOT/f'assets/sprites/v130r/quarter_final/{species}/{species}_sheet{suffix}.png').convert('RGBA')
        im=im.crop((0,0,im.width//4,im.height//4))
        box=im.getbbox()
        if box: im=im.crop(box)
        im.thumbnail((140,190));board.paste(im,(20+col*145,y+65),im)
    im=Image.open(SRC/species/'bible-original.png').convert('RGBA')
    im.thumbnail((630,250));board.paste(im,(320,y+40),im)
board.save(OUT/'original-vs-pilot.png')
print(json.dumps({s:{k:v for k,v in summary[s].items() if k not in ('frames','assembly')} for s in IDS},ensure_ascii=False,indent=2))
