"""0183 offline promotion pilot. No Godot invocation or runtime writes."""
from pathlib import Path
import argparse, hashlib, json, shutil, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import run_v131_redraw_pilot as pipeline
import sprite_sheet_qa as qa
import write_imagegen_source as provenance

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT/'assets/source/imagegen/v140_promotion'
OUT = ROOT/'tmp/v140_promotion/pilot'
COUNTS = pipeline.COUNTS
PILOTS = {
 'spore_healer_rescue_lantern': dict(species='spore_healer', name='왕진 등불 모리',
  action='배치 범위 안 위급한 아군에게 다가가 회복을 먼저 건넨다.',
  appearance='붉은 흰점 버섯갓·베이지 몸·올리브 망토·갈색 가방·금빛 등불 지팡이를 유지한다. 갓 뒤에 짧게 묶은 두 갈래 올리브 두건과 몸 옆에 두툼한 왕진 가방을 더한다. 등불은 앞으로 굽은 갈고리형, 포인트는 꿀빛 노랑이다.',
  identity='Mori, small mushroom healer with scarlet cap and cream spots, beige body, olive cloak, brown boots and gold lantern staff. Add TWO SHORT olive scarf tails tied behind the cap, a chunky brown medical satchel at the hip and a forward-hooked lantern staff with honey-gold accent. Keep the original dominant red/beige/olive palette.',
  attack='short forward staff tap below cap height', skill='lean toward a nearby patient while extending the lantern staff horizontally',
  palette=['F7D5B8','8B6A23','AA0C0A','644113','3B1B06','F01521','DD9443'], size='SMALL', height=152),
 'spore_healer_shelter_cap': dict(species='spore_healer', name='쉼터 갓 모리',
  action='배치 지점에 남아 몰려든 아군이 해로운 효과를 씻도록 돕는다.',
  appearance='붉은 흰점 버섯갓·베이지 몸·올리브 망토·갈색 가방·금빛 등불 지팡이를 유지한다. 갓 양옆을 낮고 넓게 편 우산 실루엣과 종아리까지 내려오는 둥근 올리브 망토를 더한다. 등불은 몸 가까이 든 둥근 고리형, 포인트는 갓 아래 크림색 물결 테두리다.',
  identity='Mori, small mushroom healer with scarlet cap and cream spots, beige body, olive cloak, brown boots and gold lantern staff. Cap spreads LOW AND BROAD like a shelter umbrella with a cream scalloped underside rim. Add a ROUND calf-length olive cape. Lantern staff has a round ring top held close to body. Keep original dominant red/beige/olive palette. No scarf tails or medical satchel enlargement.',
  attack='short close-body staff tap below cap height', skill='plant feet and open the rounded cape slightly while holding the lantern close, welcoming nearby allies',
  palette=['F7D5B8','8B6A23','AA0C0A','644113','3B1B06','F01521','DD9443'], size='SMALL', height=152),
 'bridge_troll_queue_plank': dict(species='bridge_troll', name='줄서기 판자 벙벙',
  action='적이 모인 길목에 자리를 잡고 통행금지를 더 자주 외친다.',
  appearance='청회색 돌 피부·처진 귀·작은 엄니·이끼 머리·갈색 앞치마와 목수건·맨발을 유지한다. 통행 판자를 가로로 넓힌 이중 가로대와 양쪽의 짧은 밧줄 고리를 더한다. 어깨는 낮고 넓은 실루엣, 포인트는 낡은 황토색 판자 끝이다.',
  identity='Beongbeong, large gentle bridge troll, blue-gray stone skin, drooping ears, two small ivory tusks, moss hair and shoulders, worried kind eyes, brown apron, red-brown neckerchief, bare three-toed feet. Hold a WIDE HORIZONTAL DOUBLE-RAIL wooden toll plank across chest, short rope loops firmly attached at both ends, low broad shoulders, weathered ochre plank ends. Retain blue-gray/moss/brown dominant palette. No metal armor.',
  attack='chest-level forward shove of the horizontal double-rail plank', skill='brace and push the horizontal double-rail plank forward to stop a queue',
  palette=['758A91','43585F','667047','414C38','80634B','5F423D','B7AEA0'], size='LARGE', height=184),
 'bridge_troll_shelter_plank': dict(species='bridge_troll', name='등받이 방패 벙벙',
  action='배치 범위 안 위급한 아군 앞에 서서 적의 시선을 끈다.',
  appearance='청회색 돌 피부·처진 귀·작은 엄니·이끼 머리·갈색 앞치마와 목수건·맨발을 유지한다. 통행 판자를 세로로 세운 둥근 등받이형 나무 방패와 한쪽 어깨의 접힌 이끼 천을 더한다. 높고 한쪽으로 치우친 실루엣, 포인트는 방패의 크림색 둥근 나무못이다.',
  identity='Beongbeong, large gentle bridge troll, blue-gray stone skin, drooping ears, two small ivory tusks, moss hair and shoulders, worried kind eyes, brown apron, red-brown neckerchief, bare three-toed feet. Turn original toll plank into a VERTICAL ROUND-TOP CHAIR-BACK wooden shield held on one side, cream round wooden pegs, folded moss cloth on one shoulder. Tall asymmetric silhouette. Retain blue-gray/moss/brown dominant palette. No metal armor or horizontal double rail.',
  attack='short forward bump with the vertical round-top shield at chest height', skill='step protectively to one side with the vertical shield in front of a nearby ally',
  palette=['758A91','43585F','667047','414C38','80634B','5F423D','B7AEA0'], size='LARGE', height=184),
}

def dump(path, value):
 path.parent.mkdir(parents=True,exist_ok=True)
 path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

def prepare():
 """Rebuild reference composites and layout guide from existing approved art."""
 OUT.mkdir(parents=True,exist_ok=True);(ROOT/'tmp/.gdignore').touch(exist_ok=True)
 live=json.loads((ROOT/'data/unit_visual_profiles.json').read_text(encoding='utf-8'))
 for species,base in [('spore_healer','v131_redraw_batch1'),('bridge_troll','v131_redraw')]:
  board=Image.new('RGBA',(960,700),'#22232c');draw=ImageDraw.Draw(board)
  bible=Image.open(ROOT/f'assets/source/imagegen/{base}/{species}/bible-original.png').convert('RGBA');bible.thumbnail((950,490))
  board.paste(bible,((960-bible.width)//2,10),bible)
  for i,direction in enumerate(('SE','NE')):
   entry=live['redraw_profiles'][species]['directions'][direction]
   frame=Image.open(ROOT/entry['sheet'].removeprefix('res://')).convert('RGBA').crop((0,0,256,256));frame.thumbnail((180,180))
   board.paste(frame,(i*260+70,500),frame);draw.text((i*260+70,680),direction,fill='white')
  board.convert('RGB').save(OUT/f'{species}-reference.png')
 guide=Image.new('RGB',(960,320),'#24282c');draw=ImageDraw.Draw(guide)
 for i in range(6):
  x=i*160;draw.rectangle((x+44,150,x+116,282),outline='#b7aea0',width=2);draw.line((x,282,x+159,282),fill='#667047');draw.text((x+56,299),str(i+1),fill='white')
 guide.save(OUT/'gutter-guide.png')
 Image.open(ROOT/'assets/sprites/portraits/uiux_evolution/portraits_alpha_v131.png').crop((0,0,512,512)).save(OUT/'portrait-reference.png')
 # Reference crop only: no sprite pixels are painted or background-removed.
 from scipy.ndimage import label,find_objects
 crops={}
 for asset in PILOTS:
  path=SOURCE/asset/'bible-original.png'
  if not path.exists():continue
  im=Image.open(path).convert('RGBA');pixels=np.array(im)
  labs,_=label(pixels[:,:,3]>=128,structure=np.ones((3,3)))
  sizes=np.bincount(labs.ravel());sizes[0]=0;objects=find_objects(labs)
  bodies=sorted([objects[k-1] for k in np.argsort(sizes)[-3:]],key=lambda b:b[1].start)
  y,x=bodies[-1];box=[max(0,x.start-8),max(0,y.start-8),min(im.width,x.stop+8),min(im.height,y.stop+8)]
  im.crop(box).save(OUT/f'{asset}-NE-identity.png')
  crops[asset]=dict(source=path.relative_to(ROOT).as_posix(),source_sha256=pipeline.sha(path),bbox=box,role='NE viewpoint reference only; exact crop, no color or shape edit')
 if crops:dump(SOURCE/'reference-crop-audit.json',crops)

def job(asset, kind, direction='SE', slot='idle', attempt=1):
 r=PILOTS[asset]; folder=SOURCE/asset
 palette=' '.join('#'+c for c in r['palette'])
 style=('Match reference chunky charming chibi anatomy, clean softly painted modeled 2D sprite shading, '
        'same restrained saturation, cool slate/teal dungeon ambient and subtle warm upper-left torch highlights. ')
 if kind=='bible':
  dest=folder/'bible-original.png'
  refs=[OUT/f"{r['species']}-reference.png"]
  prompt=('Use case: stylized-concept. ONE production CHARACTER BIBLE, native transparent RGBA. '
   'Reference image contains the BASIC character bible and current SE/NE game sprites. Preserve recognizable SAME character while applying ONLY the following promotion. '
   +r['identity']+' '+style+
   'Exactly THREE uniform-scale full-body views FRONT / SE front three-quarter facing screen bottom-RIGHT / NE back three-quarter facing screen top-RIGHT. '
   f"Below: seven flat swatches labelled {palette}, title '{asset.upper()}', SIZE {r['size']}, concise feature labels. "
   'All three views show identical equipment and proportions. Clear separated views. True transparent background around figures and labels, no page panel, ground, cast shadows, environment or painted checkerboard. Wide landscape.')
 elif kind=='row':
  dest=folder/direction/slot/f'attempt{attempt}.png'
  refs=[folder/'bible-original.png',OUT/'gutter-guide.png']
  action={
   'idle':'four successive subtle breathing poses, unchanged head height, no bobbing, under 2% total height variation',
   'move':'six successive grounded walking poses, alternating feet, constant crown and sole heights, NO jumping or bobbing, under 2% total height variation',
   'attack':r['attack']+'. F1/F2 anticipation, F3 single strongest contact, F4/F5/F6 recovery. All movement BELOW top of head, height variation under 9%',
   'skill':r['skill']+'. Six successive preparation/use/recovery poses. No detached effects',
   'hit':'two successive distinct grounded recoil poses, retain same body proportions and equipment',
   'death':'four successive collapse poses: wounded crouch, falling, slumped, fully collapsed on ground; same body and equipment remain, no disappearance'
  }[slot]
  facing='FRONT three-quarter facing screen RIGHT and slightly DOWN, face/chest visible' if direction=='SE' else 'BACK three-quarter facing screen RIGHT and slightly UP, back/cape visible, NOT front-facing'
  prompt=('Use case: stylized-concept. ONE production ANIMATION STRIP, native transparent RGBA. '
   'Reference1 is promotion identity bible. Reference2 is GUTTER LAYOUT ONLY: render NO guide marks or text. '
   +r['identity']+' '+style+
   f'EXACTLY {COUNTS[slot]} separate FULL-BODY poses in ONE HORIZONTAL ROW, equal-width bays, same scale. {direction}: {facing}. {slot.upper()}: {action}. '
   f'Palette {palette}. Every complete pose, including equipment, fits CENTRAL 45% of its bay. At least 55% bay-width EMPTY TRANSPARENT gutter between silhouettes. '
   'Figures about 35-40% canvas height, shared ground at 88% canvas height, generous empty outer margins. '
   'Each pose ONE connected silhouette; hands touch equipment firmly. No isolated particles, glow halo, projectiles, floating objects, motion streaks, scenery, ground, cast shadows, labels, grid, panels, checkerboard paint. No clipped parts. '
   'Never enlarge weapons or change costume across poses.')
  if direction=='NE':
   refs=[OUT/f'{asset}-NE-identity.png',folder/'bible-original.png',OUT/'gutter-guide.png']
   prompt=prompt.replace('Reference1 is promotion identity bible. Reference2 is GUTTER LAYOUT ONLY: render NO guide marks or text.',
    'Reference1 is the ONLY PERMITTED VIEWPOINT: the exact REAR view cropped from the bible. Reference2 is full identity bible, identity only. Reference3 is gutter layout only, render NO guides.')
   prompt+=(' ABSOLUTE REAR-VIEW LOCK: CAMERA BEHIND CHARACTER. Show BACK OF HEAD, BACK OF CLOAK/APRON and BACK OF EQUIPMENT as in reference1 throughout EVERY frame. '
    'NE means character looks AWAY from viewer toward upper RIGHT. NEVER show both eyes, front face, front belly or chest-facing camera. '
    'Do not turn toward the camera during attack, skill, recoil or collapse. Collapse with the BACK still facing the viewer. Keep camera and body orientation fixed for all frames. ')
  if attempt>1:
   report=json.loads((folder/direction/slot/f'attempt{attempt-1}-qa.json').read_text(encoding='utf-8'))
   prompt+=f" Previous candidate failed: {report.get('failures')}. "
   if slot in ('idle','move','attack'):
    prompt+='Keep crown and soles on identical horizontal lines; no overhead action, no changing body scale. '
   if not report.get('native_alpha',False):
    prompt+='CRITICAL native alpha: empty background and gutters must contain truly fully transparent alpha=0 pixels, NOT a translucent gray wash or painted checkerboard. '
   prompt+='Keep every accessory visibly attached to the same body; no floating rope ends, detached pegs or loose debris. '
 elif kind.startswith('portrait_'):
  state=kind.split('_',1)[1];dest=folder/f'portrait-{state}-original.png'
  refs=[folder/'bible-original.png',OUT/'portrait-reference.png']
  expression={'base':'gentle neutral attentive expression','victory':'relieved joyful proud smile, subtle celebratory pose','wounded':'tired pained but brave expression, small cloth bandage, no gore'}[state]
  prompt=('Use case: stylized-concept. ONE transparent game UI PORTRAIT. Reference1 locks exact promoted identity. Reference2 is existing evolution portrait framing/style only. '
   +r['identity']+' '+style+f'Expression: {expression}. '
   'Square composition, centered FRONT three-quarter bust at same scale and crop as reference portrait, head and key promotion prop fully visible, lower torso ends softly at bottom without a frame. '
   'No scenery, text, labels, border, checkerboard paint, cast shadow or glow halo. Native transparent RGBA background, generous transparent headroom and side margins. Output will be assembled to 512x512.')
 else: raise ValueError(kind)
 prompt_path=dest.with_name(dest.stem+'-prompt.txt');prompt_path.parent.mkdir(parents=True,exist_ok=True)
 prompt_path.write_text(prompt.rstrip()+'\n',encoding='utf-8')
 result=dict(asset=asset,kind=kind,direction=direction,slot=slot,attempt=attempt,prompt=prompt,referenced_image_paths=[str(p.resolve()) for p in refs],destination=str(dest.resolve()))
 dump(OUT/'jobs'/f'{asset}-{kind}-{direction}-{slot}-{attempt}.json',result)
 return result

def accept(job_path, generated):
 j=json.loads(Path(job_path).read_text(encoding='utf-8'));dest=Path(j['destination'])
 if dest.exists(): raise ValueError('Preserve existing original')
 shutil.copyfile(generated,dest)
 assert pipeline.sha(dest)==pipeline.sha(Path(generated))
 exact_path=SOURCE/j['asset']/'exact-prompt-text.json'
 exact=json.loads(exact_path.read_text(encoding='utf-8')) if exact_path.exists() else {}
 exact[dest.with_name(dest.stem+'-prompt.txt').relative_to(SOURCE/j['asset']).as_posix()]=j['prompt']
 dump(exact_path,exact)
 im=Image.open(dest).convert('RGBA');a=np.array(im)[:,:,3]
 audit=dict(source=dest.relative_to(ROOT).as_posix(),sha256=pipeline.sha(dest),size=list(im.size),alpha_min=int(a.min()),alpha_max=int(a.max()),transparent_fraction=float(np.mean(a==0)),native_alpha=bool(a.min()==0 and a.max()>=250))
 if not audit['native_alpha']: audit.update(pass_all=False,failures=['Opaque or invalid native alpha'])
 elif j['kind']=='row':
  r=PILOTS[j['asset']];species='bridge_troll' if r['height']==184 else 'v140_small'
  pipeline.PALETTES[species]=r['palette']
  try:
   strip,profile,report=pipeline.assemble(dest,species,j['slot'])
   prefix=dest.with_suffix('')
   assembled=SOURCE/j['asset']/'assembled'/'rows'/j['direction']/j['slot']/f"attempt{j['attempt']}.png"
   assembled.parent.mkdir(parents=True,exist_ok=True);strip.save(assembled,optimize=True)
   report['assembled']=assembled.relative_to(ROOT).as_posix()
   dump(prefix.with_name(prefix.name+'-profile.json'),profile)
   audit.update(report)
  except (ValueError,IndexError) as exc: audit.update(pass_all=False,failures=[str(exc)])
 else:
  audit.update(pass_all=True,failures=[])
  if j['kind'].startswith('portrait_'):
   clean,removed=qa.clean_alpha(im,8)
   clean.thumbnail((512,512),Image.Resampling.LANCZOS)
   result=Image.new('RGBA',(512,512));result.paste(clean,((512-clean.width)//2,(512-clean.height)//2))
   result,post=qa.clean_alpha(result,8)
   target=SOURCE/j['asset']/'assembled'/f"portrait-{j['kind'].split('_',1)[1]}.png"
   target.parent.mkdir(parents=True,exist_ok=True);result.save(target,optimize=True)
   audit.update(alpha_cleanup=dict(threshold=8,before_resize=removed,after_resize=post),assembled=target.relative_to(ROOT).as_posix())
 dump(dest.with_name(dest.stem+'-qa.json'),audit)
 calls=SOURCE/'generation-calls.json';history=json.loads(calls.read_text(encoding='utf-8')) if calls.exists() else []
 history.append(dict(**{k:j[k] for k in ('asset','kind','direction','slot','attempt')},generated_path=str(generated),**audit))
 dump(calls,history)
 print(json.dumps(dict(asset=j['asset'],kind=j['kind'],direction=j['direction'],slot=j['slot'],attempt=j['attempt'],pass_all=audit['pass_all'],failures=audit['failures']),ensure_ascii=False))

def finish():
 profiles={};summary=[];missing=[]
 live=json.loads((ROOT/'data/unit_visual_profiles.json').read_text(encoding='utf-8'))
 for asset,r in PILOTS.items():
  folder=SOURCE/asset;assembled=folder/'assembled';assembled.mkdir(parents=True,exist_ok=True)
  directions={};chosen=[]
  for direction in ('SE','NE'):
   sheet=Image.new('RGBA',(1536,1536));animations={};absent=[]
   for index,(slot,n) in enumerate(COUNTS.items()):
    reports=[]
    for path in sorted((folder/direction/slot).glob('attempt*-qa.json')):
     report=json.loads(path.read_text(encoding='utf-8'));reports.append((path,report))
     summary.append(dict(asset=asset,direction=direction,slot=slot,attempt=path.stem.split('-')[0],pass_all=report['pass_all'],failures=report['failures']))
    passed=[(path,v) for path,v in reports if v['pass_all']]
    if not passed:
     missing.append(f'{asset}/{direction}/{slot}');absent.append(slot);continue
    path,report=passed[-1];row_image=ROOT/report['assembled']
    sheet.paste(Image.open(row_image),(0,256*index))
    row_profile=json.loads(path.with_name(path.name.replace('-qa','-profile')).read_text(encoding='utf-8'))
    spec=row_profile['animations'][slot];spec['frames']=[index*6+i for i in range(n)]
    spec['fps']={'idle':5,'move':10,'attack':12.5,'skill':12,'hit':11.11111111111111,'death':7}[slot]
    animations[slot]=spec;chosen.append(dict(direction=direction,slot=slot,attempt=path.stem.split('-')[0],source=report['source'],source_sha256=report['source_sha256'],assembled=report['assembled']))
   target=assembled/f'{asset}_sheet{("_ne" if direction=="NE" else "")}.png';sheet.save(target,optimize=True)
   entry=dict(sheet=target.relative_to(ROOT).as_posix(),grid=dict(columns=6,rows=6,cell_size=[256,256]),pivot=[128,232],native_facing_right=True,body_height=r['height'],body_width=172 if r['size']=='LARGE' else 136,palette=[[int(c[i:i+2],16) for i in (0,2,4)] for c in r['palette']],animations=animations,complete=not absent,missing_rows=absent)
   directions[direction]=entry
   dump(assembled/f'{direction}-profile.json',entry);dump(assembled/f'{direction}-qa.json',qa.inspect(sheet,entry))
  base=live['redraw_profiles'][r['species']]
  portraits={state:(assembled/f'portrait-{state}.png').relative_to(ROOT).as_posix() for state in ('base','victory','wounded') if (assembled/f'portrait-{state}.png').exists()}
  for state in ('base','victory','wounded'):
   if state not in portraits:missing.append(f'{asset}/portrait/{state}')
  profiles[asset]=dict(monster_id=r['species'],enabled=False,runtime_connection=False,draft_status='DRAFT_NOT_CONNECTED',display_height=base['display_height'],hp_offset=base['hp_offset'],name_offset=base['name_offset'],base_name_offset=base['base_name_offset'],directions=directions,portraits=portraits)
  dump(folder/'assembly-audit.json',dict(selected=chosen,missing=[v for v in missing if v.startswith(asset+'/')],operations='0147 connected-alpha ownership; common row scale; individual cell centering and solid foot232; Lanczos; alpha1..8 cleanup only; no recoloring/background removal'))
  images=sorted(folder.rglob('*.png'));prompts=[]
  for image in images:
   prompt=image.with_name(image.stem+'-prompt.txt')
   if 'assembled' in image.parts:
    prompt=image.with_suffix('.processing.txt')
    prompt.write_text('No generation for this derived file. See assembly-audit.json and row original -prompt.txt. Only 0147 assembly, uniform resize, placement, fine alpha1..8 cleanup. Original GPT outputs are preserved unchanged.\n',encoding='utf-8')
   if not prompt.exists():raise ValueError('Missing prompt '+str(prompt))
   prompts.append(prompt)
  processing=('0183 source-only pilot. All generated originals are preserved byte-for-byte, including rejected candidates. '
   'Native alpha checked per original; failures remain rejected and are not cleaned into transparency. '
   'Derived files only: 0147 connected-alpha component ownership, common row scale, centered cells, solid foot y232; Lanczos resize; alpha1..8 ->0 before/after resize. '
   'Portraits uniformly contained in transparent512x512. No color correction, shape filter, local background removal, external generation or API. '
   'Bible visual acceptance is a pilot working choice, not user approval. Runtime connection is prohibited; all assembled PNGs remain below assets/source. '
   'NE direction corrections reference an exact crop of the bible rear view, plus the full bible and unchanged gutter guide; reference-crop-audit.json records those crops. '
   'Target version is 1.4.0 per user; current repository-policy requires v-prefix and real runtime paths, so policy compatibility is unsupported. '
   'Exact prompts are sibling *-prompt.txt. Per-image QA, raw hashes, selected attempts and transform audits are retained. Derived processing.txt is a transformation record, not a new generation prompt.')
  destination,content,_=provenance.render(images,prompts,[],folder/'SOURCE.md','1.4.0','2026-11-10',processing,source_only=True)
  destination.write_text(content,encoding='utf-8')
 dump(ROOT/'data/v140/unit_visual_profiles_new.draft.json',dict(target_version='1.4.0',runtime_connection=False,profiles=profiles))
 dump(SOURCE/'qa-summary.json',dict(status='partial' if missing else 'success',attempts=summary,missing=missing,required_rows=48,passed_rows=48-sum('/portrait/' not in m for m in missing),generation_count=len(json.loads((SOURCE/'generation-calls.json').read_text(encoding='utf-8')))))
 comparisons(profiles)
 print(json.dumps(dict(missing=missing,generation_count=len(json.loads((SOURCE/'generation-calls.json').read_text(encoding='utf-8')))),ensure_ascii=False))

def comparisons(profiles):
 font_path=ROOT/'assets/fonts/NotoSansCJKkr-Regular.otf'
 font=ImageFont.truetype(str(font_path),18);small=ImageFont.truetype(str(font_path),14)
 live=json.loads((ROOT/'data/unit_visual_profiles.json').read_text(encoding='utf-8'))
 def paste(board,im,box):
  im=im.convert('RGBA');im.thumbnail(box[2:],Image.Resampling.LANCZOS);board.paste(im,(box[0]+(box[2]-im.width)//2,box[1]+(box[3]-im.height)//2),im)
 def cell(entry):return Image.open(ROOT/entry['sheet'].removeprefix('res://')).convert('RGBA').crop((0,0,256,256))
 def portrait(species):
  path=ROOT/('assets/sprites/portraits/uiux3d/mori_base.png' if species=='spore_healer' else f'assets/sprites/v130r/{species}/portrait_{species}_base.png')
  return Image.open(path).convert('RGBA')
 for species,name in [('spore_healer','모리'),('bridge_troll','벙벙')]:
  ids=[a for a,r in PILOTS.items() if r['species']==species]
  board=Image.new('RGB',(960,640),'#22232c');d=ImageDraw.Draw(board)
  entries=[live['redraw_profiles'][species]['directions']['SE']]+[profiles[a]['directions']['SE'] for a in ids]
  labels=['기본형 '+name]+[PILOTS[a]['name'] for a in ids]
  for i,entry in enumerate(entries):
   x=i*320;d.text((x+16,16),labels[i],font=font,fill='white')
   paste(board,cell(entry),(x+32,55,256,256))
   im=portrait(species) if i==0 else Image.open(ROOT/profiles[ids[i-1]]['portraits']['base']) if 'base' in profiles[ids[i-1]]['portraits'] else Image.new('RGBA',(512,512))
   paste(board,im,(x+60,320,200,200))
   action='현재 기본형 / 같은 크기 등급' if i==0 else PILOTS[ids[i-1]]['action']
   # Fixed character-wrap keeps Korean readable without shrinking to tiny text.
   import textwrap
   for k,line in enumerate(textwrap.wrap(action,19)):d.text((x+15,545+k*24),line,font=small,fill='#eee2d3')
  board.save(OUT/f'{species}-branches.png')
  for direction in ('SE','NE'):
   anim=Image.new('RGB',(960,790),'#22232c');d=ImageDraw.Draw(anim)
   for side,a in enumerate(ids):
    entry=profiles[a]['directions'][direction];sheet=Image.open(ROOT/entry['sheet']);d.text((side*480+10,8),PILOTS[a]['name']+' / '+direction,font=font,fill='white')
    for row,(slot,n) in enumerate(COUNTS.items()):
     y=42+row*120;d.text((side*480+8,y),slot,font=small,fill='#d8c8af')
     for col in range(n):paste(anim,sheet.crop((col*256,row*256,(col+1)*256,(row+1)*256)),(side*480+col*80,y+20,80,88))
     if slot not in entry['animations']:d.text((side*480+100,y+40),'QA 미달 / 미조립',font=font,fill='#ff9090')
   anim.save(OUT/(f'{species}-SE-animations.png' if direction=='SE' else f'{species}-NE-review.png'))
 reduced=Image.new('RGB',(960,550),'#22232c');d=ImageDraw.Draw(reduced)
 d.text((18,12),'칸 256 → 128px 축소 비교 / 실제 엔진 캡처 아님',font=font,fill='white')
 for row,species in enumerate(['spore_healer','bridge_troll']):
  ids=[a for a,r in PILOTS.items() if r['species']==species]
  entries=[live['redraw_profiles'][species]['directions']['SE']]+[profiles[a]['directions']['SE'] for a in ids]
  names=['기본형']+[PILOTS[a]['name'] for a in ids]
  for col,(entry,name) in enumerate(zip(entries,names)):
   x=70+col*300;y=65+row*235;paste(reduced,cell(entry),(x,y,128,128));d.text((x-20,y+146),name,font=font,fill='white')
 reduced.save(OUT/'half-size-comparison.png')

if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('mode',choices=['prepare','job','accept','finish']);p.add_argument('--asset');p.add_argument('--kind');p.add_argument('--direction',default='SE');p.add_argument('--slot',default='idle');p.add_argument('--attempt',type=int,default=1);p.add_argument('--job');p.add_argument('--generated');a=p.parse_args()
 if a.mode=='job': print(json.dumps(job(a.asset,a.kind,a.direction,a.slot,a.attempt),ensure_ascii=False))
 elif a.mode=='accept': accept(a.job,a.generated)
 elif a.mode=='finish': finish()
 else: prepare()
