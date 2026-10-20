"""Pilot2 assembly: native-alpha components into cells; never paints new sprite pixels."""
from pathlib import Path
import argparse, json, hashlib, shutil, sys
import numpy as np
from scipy.ndimage import label, find_objects, distance_transform_edt
from PIL import Image, ImageDraw
import sprite_sheet_qa as qa
import write_imagegen_source as provenance

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT/'assets/source/imagegen/v131_redraw'
OUT = ROOT/'tmp/v131_redraw/pilot2'
RUNTIME = ROOT/'assets/sprites/v131_redraw_pilot2'
COUNTS = dict(idle=4, move=6, attack=6, skill=6, hit=2, death=4)
IDS = dict(goblin='goblin', imp='imp', bridge_troll='bridge_troll')
PALETTES = {
'goblin':['87904F','434D38','843F36','684E3D','353A3C','A8AAA2','B89659'],
'imp':['A65345','633F3B','302F35','514459','8D744F','BD813E','C4B16E'],
'bridge_troll':['758A91','43585F','667047','414C38','80634B','5F423D','B7AEA0']}
def dump(path, value):
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def assemble(path, species, slot):
    original=Image.open(path).convert('RGBA')
    cleaned, removed=qa.clean_alpha(original,8)
    a=np.array(cleaned)
    labels, _=label(a[:,:,3]>=128,structure=np.ones((3,3)))
    sizes=np.bincount(labels.ravel()); sizes[0]=0
    n=COUNTS[slot]
    ids=np.argsort(sizes)[-n:]
    objects=find_objects(labels)
    main=sorted([(objects[i-1],int(sizes[i]),int(i)) for i in ids],key=lambda x:x[0][1].start)
    if len(main)!=n or min(x[1] for x in main)<500: raise ValueError('Missing full-body components')
    # Follow connected silhouettes, not vertical cuts: a diagonal dagger can
    # overlap its neighbor's x-range while remaining an entirely separate body.
    seeds=np.zeros(labels.shape,dtype=np.uint8)
    for i,(_,_,component) in enumerate(main): seeds[labels==component]=i+1
    distance,nearest=distance_transform_edt(seeds==0,return_indices=True)
    owners=seeds[nearest[0],nearest[1]]
    if np.any((a[:,:,3]>8)&(distance>20)):
        raise ValueError('Detached visible component more than 20px from a body')
    assigned=np.zeros(labels.shape,dtype=np.uint8)
    gaps=[]
    for i,(_,_,component) in enumerate(main):
        others=(seeds>0)&(seeds!=i+1)
        if np.any(others): gaps.append(float(distance_transform_edt(seeds!=i+1)[others].min()))
    crops=[];bounds=[];islands=[]
    for i in range(n):
        component=main[i][2]
        own=(owners==i+1)&(a[:,:,3]>0)
        assigned[own]+=1
        pixels=a.copy();pixels[:,:,3][~own]=0
        frame=Image.fromarray(pixels)
        box=frame.getbbox()
        if box is None or box[0]==0 or box[2]==a.shape[1] or box[1]==0 or box[3]==a.shape[0]:
            raise ValueError('Source frame touches image border')
        if np.any((labels!=component)&(seeds>0)&own): raise ValueError('Neighbor body contamination')
        bounds.append(list(box))
        crops.append(frame.crop(box))
        lab,k=label(np.array(frame)[:,:,3]>=128,structure=np.ones((3,3)))
        areas=np.bincount(lab.ravel())[1:]
        islands.append(int(np.sum(areas<=3)))
    if np.any(assigned[a[:,:,3]>0]!=1): raise ValueError('Pixel ownership is not exactly once')
    target=184 if species=='bridge_troll' else 152
    # One common row scale preserves pose-height differences.
    scale=min(target/max(c.height for c in crops),224/max(c.width for c in crops))
    strip=Image.new('RGBA',(256*n,256))
    transforms=[]; post_clean=0
    for i,crop in enumerate(crops):
        resized=crop.resize((max(1,round(crop.width*scale)),max(1,round(crop.height*scale))),Image.Resampling.LANCZOS)
        resized,removed_after=qa.clean_alpha(resized,8);post_clean+=removed_after
        solid=np.array(resized)[:,:,3]>=128
        ys,xs=np.nonzero(solid)
        foot=int(ys.max()+1)
        dx=(256-resized.width)//2;dy=232-foot
        if dy<8 or dy+resized.height>248: raise ValueError('Frame exceeds padded cell')
        strip.paste(resized,(256*i+dx,dy))
        transforms.append(dict(source_bbox=bounds[i],destination=[dx,dy],scale=scale,solid_foot=232))
    spec=dict(frames=list(range(n)),fps=10,loop=slot in ('idle','move'))
    if slot=='attack': spec.update(strike_frame=2,frame_seconds=[.08,.08,.06,.06,.06,.08],phases=dict(anticipation=[0,1],contact=[2],recovery=[3,4,5]))
    profile=dict(grid=dict(columns=n,rows=1,cell_size=[256,256]),pivot=[128,232],
                 palette=[[int(c[j:j+2],16) for j in (0,2,4)] for c in PALETTES[species]],animations={slot:spec})
    report=qa.inspect(strip,profile)
    failures=[]
    for row in report['frames']:
        if row['empty'] or row['height_check']=='REVIEW' or row['foot_check']=='REVIEW' or row['edge_pixels'] or row['fringe_noise_pixels']:
            failures.append('geometry/noise frame '+str(row['frame']))
        if row['palette_distance'] is None or row['palette_distance']>75:
            failures.append('palette frame '+str(row['frame']))
    # Opaque leaf/cloth tips are reported, not erased. The QA noise gate is
    # zero low-alpha fringe after authorized cleanup; detached art >20px fails above.
    if slot=='attack' and not report['has_strike_frame']: failures.append('strike declaration')
    report.update(source=str(path.relative_to(ROOT)),source_sha256=sha(path),source_size=list(original.size),
                  alpha_cleanup=dict(threshold=8,before_resize=removed,after_resize=post_clean),
                  component_gutters=gaps,neighbor_solid_pixels=0,unassigned_visible_pixels=0,source_solid_micro_islands=islands,transforms=transforms,
                  palette_limit=75,failures=failures,pass_all=not failures)
    return strip,profile,report
def rows():
    summary=[]
    for species in IDS:
      for direction in ('SE','NE'):
       for slot in COUNTS:
        folder=SOURCE/species/'pilot2'/direction/slot
        for path in sorted(folder.glob('attempt[1-4].png')):
          try:
            strip,profile,report=assemble(path,species,slot)
            folder_out=OUT/'rows'/species/direction/slot/path.stem
            folder_out.mkdir(parents=True,exist_ok=True)
            strip.save(folder_out/'assembled.png');dump(folder_out/'profile.json',profile)
            dump(folder_out/'report.json',report)
            qa.contact_sheet(strip,profile,folder_out/'contact-sheet.png')
            record=dict(key=f'{species}/{direction}/{slot}',attempt=path.stem,pass_all=report['pass_all'],
                        failures=report['failures'],spread=report['frames'][0]['height_spread_percent'],
                        palette=max(r['palette_distance'] for r in report['frames']))
          except (ValueError,IndexError) as exc:
            record=dict(key=f'{species}/{direction}/{slot}',attempt=path.stem,pass_all=False,failures=[str(exc)])
            dump(OUT/'rows'/species/direction/slot/path.stem/'report.json',record)
          summary.append(record)
    dump(OUT/'row-summary.json',summary)
    for row in summary: print(json.dumps(row))
def sheets():
    summary=json.loads((OUT/'row-summary.json').read_text(encoding='utf-8'))
    profiles={}
    for species in IDS:
      directions={}
      for direction in ('SE','NE'):
        sheet=Image.new('RGBA',(1536,1536));animations={}
        for row,(slot,n) in enumerate(COUNTS.items()):
          candidates=[r for r in summary if r['key']==f'{species}/{direction}/{slot}' and r['pass_all']]
          if not candidates: raise ValueError(f'No passing row: {species}/{direction}/{slot}')
          chosen=candidates[-1]
          folder=OUT/'rows'/species/direction/slot/chosen['attempt']
          sheet.paste(Image.open(folder/'assembled.png'),(0,256*row))
          spec=json.loads((folder/'profile.json').read_text())['animations'][slot]
          spec['frames']=[row*6+i for i in range(n)]
          spec['fps']={'idle':5,'move':10,'attack':12.5,'skill':12,'hit':11.11111111111111,'death':7}[slot]
          animations[slot]=spec
        runtime=RUNTIME/f'{species}_sheet{("_ne" if direction=="NE" else "")}.png'
        runtime.parent.mkdir(parents=True,exist_ok=True);sheet.save(runtime,optimize=True)
        entry=dict(sheet='res://'+runtime.relative_to(ROOT).as_posix(),grid=dict(columns=6,rows=6,cell_size=[256,256]),
                   pivot=[128,232],native_facing_right=True,body_height=184 if species=='bridge_troll' else 152,body_width=172 if species=='bridge_troll' else 136,
                   animations=animations,palette=[[int(c[j:j+2],16) for j in (0,2,4)] for c in PALETTES[species]])
        directions[direction]=entry
        folder=OUT/'sheets'/species/direction;folder.mkdir(parents=True,exist_ok=True)
        dump(folder/'profile.json',entry);dump(folder/'report.json',qa.inspect(sheet,entry))
        qa.contact_sheet(sheet,entry,OUT/f'{species}-{direction}-all-animations.png')
      profiles[species]=directions
    dump(SOURCE/'pilot2-directions.json',profiles)
def register():
    path=ROOT/'data/unit_visual_profiles.json'
    text=path.read_text(encoding='utf-8')
    document=json.loads(text)
    if 'redraw_profiles' in document: raise ValueError('Profiles already registered; preserve the existing file')
    directions=json.loads((SOURCE/'pilot2-directions.json').read_text(encoding='utf-8'))
    overrides={}
    for species in IDS:
        legacy=document['units'][species]
        overrides[species]={key:legacy[key] for key in ('source_path','faction','display_height','hp_offset','name_offset','base_name_offset')}
        overrides[species].update(enabled=True,directions=directions[species])
    # Leave the 22MB legacy profile section byte-for-byte unchanged.
    result=text.rstrip()[:-1].rstrip()+',\n  "redraw_profiles": '+json.dumps(overrides,indent=2).replace('\n','\n  ')+'\n}\n'
    assert json.loads(result)['units']==document['units']
    path.write_text(result,encoding='utf-8')
def sources():
    for species in IDS:
        folder=SOURCE/species
        old=folder/'SOURCE.md'
        archive=folder/'PILOT1_PROVENANCE.md'
        if archive.exists():
            if 'Runtime image path: N/A' not in old.read_text(encoding='utf-8'):
                print('SOURCE_POLICY_SELF_CHECK already finalized',species); continue
        else: shutil.copy2(old,archive)
        sources=sorted(path for path in folder.rglob('*.png') if not path.stem.startswith('legacy-'))
        prompts=[]
        legacy=json.loads(subprocess_output('git','show','0031361f:data/unit_visual_profiles.json'))['units'][species]
        for direction,entry in legacy['directions'].items():
            backup=folder/('legacy-'+direction+'.png')
            original=ROOT/entry['sheet'].removeprefix('res://')
            shutil.copy2(original,backup)
            prompt=folder/('legacy-'+direction+'-preservation.txt')
            prompt.write_text('No generation. Existing game sheet preserved byte-for-byte for rollback. Original runtime path: '+entry['sheet']+'\n',encoding='utf-8')
            sources.append(backup)
        for source in sources:
            if source.stem.startswith('attempt'): prompt=source.with_name(source.stem+'-prompt.txt')
            elif source.stem.startswith('legacy-'): prompt=source.with_name(source.stem+'-preservation.txt')
            elif source.stem.startswith('bible'): prompt=folder/('bible-revision-prompt.txt' if species=='imp' and source.stem=='bible-original' else 'bible-prompt.txt')
            else: prompt=folder/'attack-prompt.txt'
            if not prompt.exists(): raise ValueError('Missing exact prompt '+str(prompt))
            prompts.append(prompt)
        runtime=[RUNTIME/f'{species}_sheet{suffix}.png' for suffix in ('','_ne')]
        processing=('Pilot1 identity bible approved by user 2026-10-20 17:23 KST. Pilot1 attack-assembled.png is rejected historical evidence, never used in game. '
            'Pilot2: GPT native transparent RGBA strips; each full silhouette isolated by connected alpha components, each visible pixel assigned once. '
            'One common scale per row, centered into 256px cells with solid foot baseline y=232; Lanczos resampling; alpha 1..8 set to zero before and after resizing, RGB otherwise preserved. '
            'No repainting, local background removal, or external generator. Threshold8 noise gate=0 detached low-alpha fringe; palette nearest-RGB mean limit75. '
            'Exact component bounds, scale, alpha counts, original/output hashes and selected attempts are in pilot2/assembly-audit.json. '
            'Legacy-SE/NE files are byte-preserved pre-existing sheets, not generated on this date; preservation text is not a generation prompt. Original runtime files remain for rollback. '
            'Archived PILOT1_PROVENANCE.md records the original source-only state; this document supersedes its N/A runtime fields.')
        destination,content,paths=provenance.render(sources,prompts,runtime,old,'v1.3.1','2026-10-20',processing)
        provenance.validate_policy(content,destination,paths)
        old.write_text(content,encoding='utf-8')
        print('SOURCE_POLICY_SELF_CHECK PASS',species)
def subprocess_output(*args):
    import subprocess
    return subprocess.check_output(args,cwd=ROOT).decode('utf-8')
def main():
    p=argparse.ArgumentParser();p.add_argument('mode',choices=['rows','sheets','register','sources']);args=p.parse_args()
    globals()[args.mode]()
if __name__=='__main__': main()
