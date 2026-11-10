"""0183d source-only promoted animation pilot. No generation or Godot calls."""
from pathlib import Path
import argparse, json, shutil, subprocess
from collections import Counter
from datetime import datetime, timezone, timedelta
import numpy as np
from scipy.ndimage import label, find_objects, distance_transform_edt
from PIL import Image, ImageDraw
import run_v140_promotion_concept2 as concept
import sprite_sheet_qa as qa
import write_imagegen_source as provenance

ROOT=concept.ROOT
SOURCE=ROOT/'assets/source/imagegen/v140_promotion/pilot2'
OUT=ROOT/'tmp/v140_promotion/pilot2'
START='5209bdef5314e3678af142511291b8583c8c533f'
COUNTS=dict(idle=4,move=6,attack=6,skill=6,hit=2,death=4)
GENERATION_LIMIT=200
dump,load,sha,font,fit_paste=concept.dump,concept.load,concept.sha,concept.font,concept.fit_paste
UNITS={
 'spore_healer_rescue_lantern':dict(species='spore_healer',title='야간 구조대장 모리',size='SMALL',height=182,scale=1.20,
  palette=['F1D9AE','B93830','C69B42','FFF0C8','7C5737','476B59','45352B'],
  identity='RED SPOTTED mushroom captain cap, cream mushroom face, WHITE AND GOLD rescue commander cape and coat, LARGE herb-and-potion backpack, long gold LANTERN LANCE, exactly THREE hanging cap lantern pods. Glowing honey-gold lantern and close healing spores. Tall brave rescue captain, not the basic healer.',
  inventory=['large red cap with three lantern pods','white/gold rescue cape','large herb backpack','long lantern lance','gold lantern glow'],
  simplify='갓 등불은3개, 배낭 약병은큰2개, 자수는십자문장1개, 잎과 포자는소수로 고정한다. 큰 갓·흰금 망토·배낭·랜턴 창은 축소하지 않는다.',
  attack='a short forward lantern-lance thrust kept BELOW cap height',
  skill='extend the lantern lance toward an unseen patient; golden lantern and cap lanterns brighten markedly at frames3/4, TWO close healing spores, then return'),
 'spore_healer_shelter_cap':dict(species='spore_healer',title='버섯 성소 모리',size='SMALL',height=182,scale=1.20,
  palette=['E8D6AC','B64035','2E786D','CAA149','98B65B','4C6549','654B32'],
  identity='VERY BROAD RED SPOTTED SANCTUARY ROOF-CAP, tiny mushroom tower and moss garden ON TOP, calm cream mushroom face, LONG TEAL PRIEST ROBES, LARGE ROOTED BRONZE BELL beside body, luminous TEAL/LIME spore curtain under cap. Broad living mushroom sanctuary, not a basic mushroom with a staff.',
  inventory=['broad red sanctuary roof-cap','one small roof tower and moss terrace','long teal robes','large rooted bell','teal/lime spore curtain'],
  simplify='지붕 위 탑1개·이끼정원1덩어리·작은등불2개, 종 뿌리3갈래, 포자커튼3줄로 단순화한다. 넓은 지붕갓·긴 로브·큰 종은 유지한다.',
  attack='a short close-body forward bump using the large bell, BELOW cap height',
  skill='ring the large rooted bell; the THREE teal/lime spore-curtain strands brighten strongly at frames3/4 without widening the canopy, then return'),
 'bridge_troll_queue_plank':dict(species='bridge_troll',title='관문지기 벙벙',size='LARGE',height=212,scale=1.15,
  palette=['83989B','657447','BA9B57','E89A3D','444D4B','A4ADA3','8A4933'],
  identity='BLUE STONE gentle troll with MOSS HAIR and kind eyes; HUGE VERTICAL IRON-REINFORCED GATE-LEAF BARRICADE, BOTH shoulders massive BRIDGE-PILLAR PAULDRONS, tall BRIDGE-ARCH STONE CROWN, guardian armor, toll bell and waist chain, glowing ORANGE GATE RUNES. Tall proud gatekeeper, never a small wooden plank.',
  inventory=['huge vertical iron gate leaf','two bridge-pillar pauldrons','bridge-arch crown','waist bell and chain','orange gate runes'],
  simplify='관문 룬3개·통행종1개·굵은사슬1줄·덩굴1줄로 고정한다. 성문 문짝·양어깨 돌기둥·아치 왕관의 큰 덩어리는 유지한다.',
  attack='a chest-level forward shove with the HUGE UPRIGHT gate shield; keep crown and shoulders level',
  skill='plant both feet and brace the huge gate leaf; THREE orange runes and crown keystone blaze brighter at frames3/4, then settle'),
 'bridge_troll_shelter_plank':dict(species='bridge_troll',title='수호 석상 벙벙',size='LARGE',height=212,scale=1.15,
  palette=['879FA7','973D43','6C8245','B69B58','58B9D0','3F535D','B7BDA7'],
  identity='BLUE STONE gentle troll with MOSS HAIR and kind eyes; EXACTLY TWO substantial BRIDGE-ARCH TOWER SHIELDS attached to BOTH forearms, broad stone guardian shoulder armor, LONG RICH RED CAPE, THREE large BLUE GLOWING CRYSTALS and small moss flowers. Wide protective statue, no ordinary wooden shield.',
  inventory=['two forearm arch tower shields','broad stone shoulder armor','long red guardian cape','moss flowers','three blue crystal glow points'],
  simplify='큰 수정3개·이끼꽃3송이·망토 금테1줄로 단순화한다. 양팔 탑방패2개·넓은 견갑·긴 붉은 망토는 모든 프레임에 유지한다.',
  attack='a short forward push with BOTH large forearm shields at chest level, keep head height fixed',
  skill='open both forearm shields protectively sideways without changing their size; THREE blue crystals blaze brighter at frames3/4, red cape remains broad, then return')
}

def raw_concept(asset):
 m=load(concept.SOURCE/'manifest.json');return ROOT/m['chosen'][asset+'_tier2']

def selected(asset,kind,direction='SE',slot='idle',allow_failed=False):
 folder=SOURCE/asset/(direction+'/'+slot if kind=='row' else kind)
 records=[load(p) for p in sorted(folder.glob('attempt*-qa.json'))]
 records=[r for r in records if r.get('pass_all') or allow_failed]
 return records[-1] if records else None

def prepare():
 SOURCE.mkdir(parents=True,exist_ok=True);OUT.mkdir(parents=True,exist_ok=True);assert (ROOT/'tmp/.gdignore').exists()
 board=Image.new('RGB',(960,530),'#29333c');d=ImageDraw.Draw(board)
 for i,(asset,r) in enumerate(UNITS.items()):
  raw=raw_concept(asset);report=load(raw.with_name(raw.stem+'-qa.json'));fit_paste(board,Image.open(ROOT/report['assembled']),(i*240,35,240,400));d.text((i*240+8,465),r['title'],font=font(17),fill='white')
 board.save(OUT/'selected-concepts-reference.png')
 atlas=Image.open(ROOT/'assets/sprites/portraits/uiux_evolution/portraits_alpha_v131.png').convert('RGBA');atlas.thumbnail((960,750));atlas.save(OUT/'portrait-reference.png')
 for n in (2,4,6):
  guide=Image.new('RGB',(960,360),'#29333c');gd=ImageDraw.Draw(guide);bay=960/n
  for i in range(n):
   x=i*bay;gd.rectangle((round(x+bay*.24),125,round(x+bay*.76),316),outline='#d1b078',width=2);gd.line((round(x),316,round(x+bay-1),316),fill='#6c8c94');gd.text((round(x+bay*.42),330),str(i+1),fill='white')
  guide.save(OUT/f'gutter-{n}.png')
 dump(SOURCE/'manifest.json',dict(task='0183d',target_version='1.4.0',start_sha=START,status='PREPARED',runtime_connection=False,units=UNITS,planned_calls=64,generation_limit=200,row_retries=3,reference_concepts={a:dict(path=raw_concept(a).relative_to(ROOT).as_posix(),sha256=sha(raw_concept(a))) for a in UNITS}))
 print('Prepared4 units,64 planned calls, source-only.')

def job(asset,kind,direction='SE',slot='idle',attempt=1):
 r=UNITS[asset];folder=SOURCE/asset/(direction+'/'+slot if kind=='row' else kind);folder.mkdir(parents=True,exist_ok=True);dest=folder/f'attempt{attempt}.png'
 style='Clean softly painted modeled2D chibi art, 0147 remake warm cute tone, restrained saturation, cool slate/teal ambient, warm upper-left key light. '
 identity='LOCKED USER-SELECTED TIER2 PROMOTION: '+r['identity']+' Production simplification: '+r['simplify']+' '
 if kind=='bible':
  refs=[raw_concept(asset),OUT/'selected-concepts-reference.png']
  prompt=('Use case: stylized-concept. ONE production CHARACTER BIBLE, native transparent RGBA. Reference1 is EXACT APPROVED TIER2 concept, reference2 shows all four approved concepts for style only. '+identity+style+
   'Preserve the bold promoted silhouette and major equipment, never revert to basic form. EXACTLY THREE separated equal-scale FULL BODY views, left FRONT, middle SE front-three-quarter toward bottomRIGHT, right NE BACK-three-quarter toward upperRIGHT. NE MUST show BACK of cap/crown, backpack/cape and equipment, not a second front view. '
   'All views have the SAME large equipment proportions and local luminous points; each is complete, generous margins, no cropping. Below the figures: SEVEN flat color swatches '+str(r['palette'])+', concise English feature labels, SIZE '+r['size']+'. Wide landscape composition, true transparent space around figures and labels; no board panel, paper background, ground, shadows, checkerboard paint. No extra bodies. Keep simple repeatable big shapes, not more tiny jewelry.')
 elif kind=='row':
  bible=selected(asset,'bible');assert bible
  facing='FRONT3/4 toward lowerRIGHT; face visible' if direction=='SE' else 'BACK3/4 toward upperRIGHT, facing AWAY, back of cap/crown and cape visible, NEVER front-facing, no both eyes'
  actions=dict(idle='FOUR distinct subtle breathing poses, planted feet, identical crown height; under2% height change, no body scaling',move='SIX grounded walking phases, alternating feet, no jump or head bob, under2% crown-height change',attack=r['attack']+'. SIX poses: F1/F2 anticipation,F3 SINGLE maximum contact,F4/F5/F6 recovery. Under8% total height variation, no overhead strike',skill=r['skill']+'. SIX preparation/use/recovery poses. Light is brighter, equipment sizes stay fixed',hit='TWO distinct grounded recoil poses; keep ALL equipment and the same material colors',death='FOUR successive collapse poses: wounded crouch, falling, slumped, fully collapsed. All LARGE equipment remains visibly attached or held, never vanishes, no detached broken parts; same viewing direction throughout')
  refs=[ROOT/bible['source'],OUT/f'gutter-{COUNTS[slot]}.png',raw_concept(asset)]
  if attempt>1:
   compact=OUT/f'gutter-{COUNTS[slot]}-compact.png'
   if not compact.exists():
    guide=Image.new('RGB',(960,360),'#29333c');gd=ImageDraw.Draw(guide);bay=960/COUNTS[slot]
    for i in range(COUNTS[slot]):
     x=i*bay;gd.rectangle((round(x+bay*.30),round(316-bay*.55),round(x+bay*.70),316),outline='#d1b078',width=2);gd.text((round(x+bay*.44),333),str(i+1),fill='white')
    guide.save(compact)
   refs[1]=compact
  if direction=='NE':refs.insert(0,OUT/f'{asset}-NE-reference.png')
  approved_idle=selected(asset,'row',direction,'idle')
  if asset+'/'+direction not in load(SOURCE/'manifest.json').get('viewed_idle_references',[]):approved_idle=None
  if slot!='idle' and approved_idle:refs.append(ROOT/approved_idle['source'])
  prompt=('Use case: stylized-concept. ONE HORIZONTAL ANIMATION STRIP, native transparent RGBA. References: '+('FIRST is exact REAR bible crop: viewpoint MUST match it. Next full bible is identity only; then gutter layout only; last approved concept is equipment/design only, NOT camera. ' if direction=='NE' else 'FIRST full bible locks identity, SECOND gutter guide is layout only, THIRD approved concept locks equipment grandeur. ')+identity+style+
   f'EXACTLY {COUNTS[slot]} FULL-BODY POSES, ONE SINGLE ROW in equal-width bays, shared scale. {direction}: {facing}. {slot.upper()}: {actions[slot]}. '
   'Keep all major cap/crown, gate leaf, BOTH shields, big bell, cape and backpack visible in EVERY frame when present in this identity; even death retains them. Tiny embroidery, leaves and ornament counts use the fixed simplified bible. '
   'Each complete silhouette plus local glow fits central50% of its bay, at least45% bay-width EMPTY TRANSPARENT gutter between figures, generous transparent outer margins. Shared foot line88% canvas height. Keep all head tops and soles level except intentional collapse, do NOT zoom or scale between frames. '
   'Hands firmly touch tools and shields. Luminous ornaments are BAKED into sprite: small close glowing spores/crystals are ALLOWED, remain above feet, close to their owner and inside their own bay; no long sweeping halos across gutters. Skill glow brighter at F3/F4. '
   'No scene, ground plane, cast shadow, pedestal, painted checkerboard, translucent background wash, labels, numbers, guide marks, panels, cropped parts or extra characters. Native fully transparent alpha0 around each figure and gutters. Never turn toward viewer in NE.')
  if slot!='idle' and approved_idle:prompt+=' FINAL reference is the approved SAME-DIRECTION IDLE STRIP: keep its exact body/equipment proportions, ornament simplification, relative scale and viewing direction while changing only the action. '
  if attempt>1:
   prev=selected(asset,'row',direction,slot,True);prompt+=' Previous rejected row: '+str(prev.get('failures',[]))+'. Correct these specific failures; do not remove or shrink the major promotion equipment. Keep complete empty outer borders. '
   human_requirements=[load(p).get('human_review_rejection','') for p in folder.glob('attempt*-qa.json')]
   if any('height' in x or 'geometry' in x for x in prev.get('failures',[])):prompt+='LOCK crown/roof and soles to identical horizontal lines, absolutely NO bobbing or scale change. All pose motion stays below crown. '
   if any('area' in x for x in prev.get('failures',[])):prompt+='Keep the same visible SOLID equipment/body mass in every frame; do not hide shields or cap behind body, no sudden thin side view. '
   if not prev.get('native_alpha'):prompt+='CRITICAL: use native alpha0 empty pixels for ALL background/gutters. NO opaque or translucent dark gray canvas, no wash, no drawn checkerboard. '
   if any('Detached' in x or 'boundary' in x for x in prev.get('failures',[])):prompt+='Keep ALL luminous ornaments immediately adjacent to their body (within10% bay width). No stray distant dot, line, spark, or hidden guide. Increase empty outer border; keep all flame tips inside. '
   if any('position' in x for x in prev.get('failures',[])):prompt+='Equipment and crystal glow anchors remain in EXACTLY SAME places across idle, no alternating concealment or changing crystal count/side. '
   if any('Missing full-body' in x for x in prev.get('failures',[])):prompt+=f'EXACTLY {COUNTS[slot]} complete distinct SOLID OPAQUE characters, never fade or disappear in the last pose. Even the fully collapsed body and all major equipment stay clearly present and connected, not a heap of detached armor. No combining two phases into one figure. '
   if any('Human skill glow' in x for x in human_requirements):prompt+='VISUAL REJECTION: prior skill looked like idle. F1/F2 normal dim local accents, F3/F4 CLEARLY INTENSE luminous WHITE-TEAL/BLUE cores with about THREE TIMES larger bright area and strong compact local halos at the EXISTING spore-curtain/bell/crystal points; F5/F6 fade back. Make the burst obvious at128px, no overall exposure wash. Preserve all equipment and body colors. Keep each bright point close to its own body; central40% of each raw bay, completely empty alpha0 gutters. '
   if any('Human attack motion' in x for x in human_requirements):prompt+='VISUAL REJECTION: previous attack poses looked too similar. Keep cap and body planted, but visibly pull the big bell toward torso in F1/F2, swing/tilt the SAME large bell outward on the visible screen-LEFT side about25degrees at F3 for a distinct contact silhouette, then bring it back through F4/F5/F6. No character turn, no bell disappearance, same scale. '
   if any(any(word in x for word in ('straddles','touch across','ambiguous frame')) for x in prev.get('failures',[])):prompt+='CRITICAL separate silhouettes: no soft glow film, shadow, magic line, baseline or translucent fog may CONNECT adjacent poses. Every disconnected sparkle must sit clearly beside only ONE owner. Use central40% of each bay, at least60% bay-width completely alpha0 gap; the ENTIRE promoted figure including full-size gear is uniformly smaller on raw canvas, never shrink only the equipment. Every miniature figure fully isolated in native transparency; no horizontal visual connection at any opacity. Short forward actions remain close to torso.'
   prompt+=' FINAL CAMERA/LAYOUT OVERRIDE: use the COMPACT guide rectangles, not the earlier large figure boxes. ZOOM FARTHER OUT: each COMPLETE miniature character including equipment AND glow is at most40% of its bay width and only about15-18% of the TOTAL canvas height. Broad transparent gaps, at least60% of every bay empty. Body, equipment and effects are ALL uniformly smaller on RAW canvas; final cell assembly restores size. Do not enlarge figures to fill canvas height. No guide marks.'
 else:
  assert kind in ('portrait_base','portrait_victory','portrait_wounded');bible=selected(asset,'bible');assert bible
  refs=[ROOT/bible['source'],OUT/'portrait-reference.png',raw_concept(asset)]
  expression=dict(portrait_base='calm attentive kind confidence',portrait_victory='proud joyful relieved smile, gentle celebratory pose',portrait_wounded='tired pained but brave, small cloth bandage, NO blood or gore')[kind]
  prompt=('Use case: stylized-concept. ONE game UI PORTRAIT, native transparent RGBA. Reference1 exact production bible, reference2 existing evolution PORTRAIT ATLAS for framing/crop only, reference3 approved tier2 concept for grandeur. '+identity+style+'Expression: '+expression+'. Square centered FRONT3/4 BUST, large face/head and key promotion equipment visible, same head crop/scale as existing evolution portraits. Preserve crown/cap, cape/shield/bell/lantern identity and visible luminous point. Generous transparent top and sides, lower torso cropped naturally at bottom, no frame, background, ground, text, labels, panel, painted checkerboard or cast shadow. Final512x512.')
 prompt_path=dest.with_name(dest.stem+'-prompt.txt');prompt_path.write_text(prompt.rstrip()+'\n',encoding='utf-8')
 j=dict(asset=asset,kind=kind,direction=direction,slot=slot,attempt=attempt,destination=str(dest),prompt=prompt,referenced_image_paths=[str(p) for p in refs],job_path=str(OUT/'jobs'/f'{asset}-{kind}-{direction}-{slot}-{attempt}.json'))
 dump(Path(j['job_path']),j);return j

def feature_masks(rgb,asset):
 p=rgb.astype(float);r,g,b=p[:,:,0],p[:,:,1],p[:,:,2];yy,xx=np.indices(r.shape);v=np.max(p,axis=2);low=np.min(p,axis=2)
 red=(r>g*1.25)&(r>b*1.18)&(r>90);gold=(r>120)&(g>75)&(r>b*1.4)&(g>b*1.15);teal=(g>75)&(b>55)&(r<g*1.05)&(b>r*.8);pale=(low>130)&((v-low)<100);stone=((v-low)<75)&(v>60);blue=(g>100)&(b>110)&(b>r*1.12)
 if asset.endswith('rescue_lantern'):return dict(cap=red&(yy<145),cape=pale&(yy>85),lantern=gold&((xx<90)|(xx>166)))
 if asset.endswith('shelter_cap'):return dict(cap=red&(yy<155),robe=teal&(yy>85),bell=gold&(yy>105))
 if asset.endswith('queue_plank'):return dict(crown=stone&(yy<110),gate=stone&(yy>90)&(xx>128),runes=gold)
 return dict(left_shield=stone&(xx<112)&(yy>80),right_shield=stone&(xx>144)&(yy>80),cape=red&(yy>75),crystals=blue)

def consistency(strip,asset,slot):
 n=COUNTS[slot];frames=[np.array(strip.crop((256*i,0,256*(i+1),256)).convert('RGBA')) for i in range(n)];areas=[];means=[];equipment={};centers=[];glows=[]
 for a in frames:
  solid=a[:,:,3]>=128;areas.append(int(solid.sum()));ys,xs=np.nonzero(solid);centers.append([float(xs.mean()),float(ys.mean())]);weights=a[:,:,3][solid]/255;means.append(np.average(a[:,:,:3][solid],weights=weights,axis=0).tolist())
  p=a[:,:,:3];glow=(np.max(p,axis=2)>200)&((np.max(p,axis=2)-np.min(p,axis=2))>45)&solid;glows.append(int(glow.sum()))
  for k,mask in feature_masks(p,asset).items():
   mask=mask&solid;y,x=np.nonzero(mask);equipment.setdefault(k,[]).append(dict(pixels=len(x),centroid=[float(x.mean()),float(y.mean())] if len(x) else None))
 av=np.array(areas);colors=np.array(means);distance=max(float(np.linalg.norm(a-b)) for a in colors for b in colors);spread=float((av.max()-av.min())/av.mean());cv=float(av.std()/av.mean())
 limits=dict(idle=(.18,22,10),move=(.30,25,18),attack=(.50,38,None),skill=(.70,55,None),hit=(.40,35,None),death=(None,60,None));area_limit,color_limit,position_limit=limits[slot]
 failures=[]
 if area_limit is not None and spread>area_limit:failures.append(f'area spread {spread:.3f}>{area_limit}')
 if distance>color_limit:failures.append(f'color mean delta {distance:.2f}>{color_limit}')
 gear={}
 for k,items in equipment.items():
  counts=np.array([v['pixels'] for v in items]);points=np.array([v['centroid'] for v in items if v['centroid']]);drift=max((float(np.linalg.norm(a-b)) for a in points for b in points),default=0)
  present=[int(v>=12) for v in counts];ratio=float(counts.min()/max(1,np.median(counts)));gear[k]=dict(frames=items,presence_proxy=present,presence_fraction=sum(present)/n,min_to_median_area_ratio=ratio,max_centroid_shift_px=drift)
  if slot in ('idle','move') and (not all(present) or ratio<.25):failures.append('equipment color/region proxy missing '+k)
  if position_limit is not None and slot in ('idle','move') and drift>position_limit:failures.append(f'equipment position {k} drift {drift:.1f}>{position_limit}')
 return dict(silhouette_area=areas,area_spread_fraction=spread,area_cv=cv,mean_rgb=means,max_pairwise_mean_rgb_distance=distance,body_centroids=centers,equipment_proxies=gear,glow_bright_color_pixels=glows,limits=dict(area_spread=area_limit,mean_rgb_delta=color_limit,equipment_centroid_px=position_limit),limitations='Equipment is COLOR+REGION proxy, not semantic detection. Presence/occlusion and skill brighter-glow require human contact-sheet confirmation. Death silhouette/position changes are intentional and reported, not forced equal.',failures=failures,pass_all=not failures)

def assert_island_ownership(visible,owners):
 visible_labels,count=label(visible,structure=np.ones((3,3)))
 for component,obj in enumerate(find_objects(visible_labels),1):
  if obj is not None and len(np.unique(owners[obj][visible_labels[obj]==component]))>1:raise ValueError('Connected visible island straddles frame owners')
 return int(count)

def body_components(labs,n,group_bays=False):
 sizes=np.bincount(labs.ravel());sizes[0]=0;objects=find_objects(labs)
 if not group_bays:
  ids=np.argsort(sizes)[-n:]
  return sorted([(objects[i-1],int(sizes[i]),int(i)) for i in ids],key=lambda v:v[0][1].start)
 # A party or rider+vehicle may contain several disconnected solid bodies.
 # Group substantial seeds within each fixed source bay, without cutting pixels.
 bay=labs.shape[1]/n;groups=[[] for _ in range(n)]
 for i,obj in enumerate(objects,1):
  if obj is None or sizes[i]<60:continue
  center=(obj[1].start+obj[1].stop)/2;groups[min(n-1,int(center/bay))].append(i)
 result=[]
 for ids in groups:
  if not ids:raise ValueError('Missing full-body group in source bay')
  threshold=max(60,max(sizes[i] for i in ids)*.08);ids=[i for i in ids if sizes[i]>=threshold]
  y=slice(min(objects[i-1][0].start for i in ids),max(objects[i-1][0].stop for i in ids));x=slice(min(objects[i-1][1].start for i in ids),max(objects[i-1][1].stop for i in ids))
  result.append(((y,x),int(sum(sizes[i] for i in ids)),ids))
 return result

def assemble(path,asset,slot):
 r=UNITS[asset];im=Image.open(path).convert('RGBA');cleaned,removed=qa.clean_alpha(im,8);a=np.array(cleaned);labs,_=label(a[:,:,3]>=128,structure=np.ones((3,3)));n=COUNTS[slot];main=body_components(labs,n,r.get('group_bays',False))
 if len(main)!=n or min(v[1] for v in main)<500:raise ValueError('Missing full-body components')
 centers=[(v[0][1].start+v[0][1].stop)/2 for v in main];bay=im.width/n
 if len(set(min(n-1,int(x/bay)) for x in centers))!=n:raise ValueError('Ambiguous bodies / duplicate occupied bay')
 seeds=np.zeros(labs.shape,dtype=np.uint8)
 for i,(_,_,component) in enumerate(main):seeds[np.isin(labs,component)]=i+1
 distances,nearest=distance_transform_edt(seeds==0,return_indices=True);nearest_owners=seeds[nearest[0],nearest[1]];visible=a[:,:,3]>0
 # Own whole visible components. A body's soft fringe must not be sliced merely
 # because the neighboring body's seed is closer to one fringe pixel.
 visible_labels,_=label(visible,structure=np.ones((3,3)));owners=np.zeros_like(seeds)
 for component,obj in enumerate(find_objects(visible_labels),1):
  if obj is None:continue
  mask=visible_labels[obj]==component;body_ids=np.unique(seeds[obj][mask]);body_ids=body_ids[body_ids>0]
  if len(body_ids)>1:raise ValueError('Connected visible bodies touch across frames')
  choices=body_ids if len(body_ids) else np.unique(nearest_owners[obj][mask])
  if len(choices)!=1:raise ValueError('Detached island has ambiguous frame owner')
  region=owners[obj];region[mask]=choices[0]
 visible_islands=assert_island_ownership(visible,owners)
 if np.any((a[:,:,3]>8)&(distances>max(20,bay*.30))):raise ValueError('Detached glow exceeds owner-bay radius')
 assigned=np.zeros(labs.shape,dtype=np.uint8);crops=[];boxes=[];body_feet=[]
 for i,(obj,_,component) in enumerate(main):
  own=(owners==i+1)&visible;assigned[own]+=1
  if np.any(own&(seeds>0)&(seeds!=i+1)):raise ValueError('Neighbor body contamination')
  p=a.copy();p[:,:,3][~own]=0;frame=Image.fromarray(p);box=frame.getbbox()
  if not box or box[0]==0 or box[1]==0 or box[2]==im.width or box[3]==im.height:raise ValueError('Source frame boundary contact')
  if box[0]<max(0,(i-.15)*bay) or box[2]>min(im.width,(i+1.15)*bay):raise ValueError('Equipment/glow crosses neighboring bay')
  boxes.append(list(box));crops.append(frame.crop(box));body_feet.append(obj[0].stop-box[1])
 if np.any(assigned[visible]!=1):raise ValueError('Visible pixel ownership not once')
 # Common scale for the ENTIRE row. No per-frame height normalization.
 body_heights=[obj[0].stop-obj[0].start for obj,_,_ in main]
 scale=min(r['height']/max(body_heights),224/max(body_feet),232/max(c.width for c in crops),20/max(max(0,c.height-f) for c,f in zip(crops,body_feet)) if any(c.height>f for c,f in zip(crops,body_feet)) else 100)
 strip=Image.new('RGBA',(256*n,256));transforms=[];post_clean=0
 for i,crop in enumerate(crops):
  resized=crop.resize((max(1,round(crop.width*scale)),max(1,round(crop.height*scale))),Image.Resampling.LANCZOS);resized,post=qa.clean_alpha(resized,8);post_clean+=post
  l,_=label(np.array(resized)[:,:,3]>=128,structure=np.ones((3,3)));s=np.bincount(l.ravel());s[0]=0;foot=body_components(l,1,True)[0][0][0].stop if r.get('group_bays',False) else find_objects(l)[int(np.argmax(s))-1][0].stop;x=(256-resized.width)//2;y=232-foot
  if min(x,y)<4 or x+resized.width>252 or y+resized.height>252:raise ValueError('Frame exceeds padded cell')
  strip.paste(resized,(256*i+x,y));transforms.append(dict(source_bbox=boxes[i],scale=scale,destination=[x,y],body_foot232=True))
 spec=dict(frames=list(range(n)),fps=dict(idle=5,move=10,attack=12.5,skill=12,hit=1000/90,death=7)[slot],loop=slot in ('idle','move'))
 if slot=='attack':spec.update(strike_frame=2,frame_seconds=[.08,.08,.06,.06,.06,.08],phases=dict(anticipation=[0,1],contact=[2],recovery=[3,4,5]))
 profile=dict(grid=dict(columns=n,rows=1,cell_size=[256,256]),pivot=[128,232],palette=[[int(c[j:j+2],16) for j in (0,2,4)] for c in r['palette']],animations={slot:spec})
 report=qa.inspect(strip,profile);failures=[]
 for f in report['frames']:
  if f['empty'] or f['height_check']=='REVIEW' or f['foot_check']=='REVIEW' or f['edge_pixels'] or f['fringe_noise_pixels']:failures.append('geometry/noise frame '+str(f['frame']))
  if f['palette_distance']>75:failures.append('palette frame '+str(f['frame']))
 c=consistency(strip,asset,slot);failures+=c['failures'];report.update(consistency=c,transforms=transforms,alpha_cleanup=dict(threshold=8,before_resize=removed,after_resize=post_clean),visible_islands=visible_islands,island_owner_conflicts=0,neighbor_solid_pixels=0,unassigned_visible_pixels=0,particle_ownership='whole connected visible islands: contained body seed owns entire fringe; seedless particles require unique nearest-body owner; touching bodies rejected; max distance30% source bay; bbox within own bay plus15% angled-equipment allowance',failures=failures,pass_all=not failures)
 return strip,profile,report

def accept(job_path,generated):
 j=load(Path(job_path));dest=Path(j['destination'])
 if dest.exists():
  assert not dest.with_name(dest.stem+'-qa.json').exists(),'Already recorded source'
  assert sha(dest)==sha(Path(generated)),'Interrupted copy differs; never overwrite'
 else:shutil.copyfile(generated,dest)
 assert sha(dest)==sha(Path(generated));im=Image.open(dest).convert('RGBA');a=np.array(im)[:,:,3]
 report=dict(asset=j['asset'],kind=j['kind'],direction=j['direction'],slot=j['slot'],attempt=j['attempt'],source=dest.relative_to(ROOT).as_posix(),sha256=sha(dest),generated_path=generated,generated_date=datetime.fromtimestamp(Path(generated).stat().st_mtime,timezone(timedelta(hours=9))).date().isoformat(),size=list(im.size),alpha_min=int(a.min()),alpha_max=int(a.max()),transparent_fraction=float(np.mean(a==0)),native_alpha=bool(a.min()==0 and a.max()>=250),failures=[])
 if not report['native_alpha']:report['failures'].append('Missing genuine native alpha')
 elif j['kind']=='row':
  try:
   strip,profile,details=assemble(dest,j['asset'],j['slot']);report.update(details);out=SOURCE/j['asset']/'assembled'/'rows'/j['direction']/j['slot']/dest.name;out.parent.mkdir(parents=True,exist_ok=True);strip.save(out,optimize=True);report['assembled']=out.relative_to(ROOT).as_posix();dump(dest.with_name(dest.stem+'-profile.json'),profile)
   qa.contact_sheet(strip,profile,OUT/f"{j['asset']}-{j['direction']}-{j['slot']}-attempt{j['attempt']}.png")
  except (ValueError,IndexError) as e:report['failures'].append(str(e))
 elif j['kind'].startswith('portrait'):
  clean,removed=qa.clean_alpha(im,8);clean.thumbnail((512,512),Image.Resampling.LANCZOS);tile=Image.new('RGBA',(512,512));tile.paste(clean,((512-clean.width)//2,(512-clean.height)//2));tile,post=qa.clean_alpha(tile,8);out=SOURCE/j['asset']/'assembled'/f"{j['kind']}-attempt{j['attempt']}.png";out.parent.mkdir(parents=True,exist_ok=True);tile.save(out,optimize=True);report.update(assembled=out.relative_to(ROOT).as_posix(),alpha_cleanup=dict(threshold=8,before_resize=removed,after_resize=post))
 report['pass_all']=not report['failures'];dump(dest.with_name(dest.stem+'-qa.json'),report)
 exact=SOURCE/j['asset']/'exact-prompts.json';prompts=load(exact) if exact.exists() else {};prompts[dest.relative_to(SOURCE/j['asset']).as_posix()]=j['prompt'];dump(exact,prompts)
 p=SOURCE/'generation-calls.json';calls=load(p) if p.exists() else [];calls.append(report);assert len(calls)<=GENERATION_LIMIT;dump(p,calls)
 print(json.dumps({k:report[k] for k in ('asset','kind','direction','slot','attempt','pass_all','failures')},ensure_ascii=False))

def bible_references():
 board=Image.new('RGB',(960,720),'#29333c');d=ImageDraw.Draw(board);audit={}
 for i,(asset,r) in enumerate(UNITS.items()):
  record=selected(asset,'bible');assert record;raw=ROOT/record['source'];im=Image.open(raw).convert('RGBA');fit_paste(board,im,(i%2*480,i//2*360,480,330));d.text((i%2*480+10,i//2*360+333),r['title'],font=font(16),fill='white')
  labs,_=label(np.array(im)[:,:,3]>=128,structure=np.ones((3,3)));sizes=np.bincount(labs.ravel());sizes[0]=0;objects=find_objects(labs);main=sorted([objects[k-1] for k in np.argsort(sizes)[-3:]],key=lambda b:b[1].start);y,x=main[-1];box=[max(0,x.start-8),max(0,y.start-8),min(im.width,x.stop+8),min(im.height,y.stop+8)];im.crop(box).save(OUT/f'{asset}-NE-reference.png');audit[asset]=dict(source=record['source'],sha256=record['sha256'],bbox=box,operation='exact crop only, no editing')
 board.save(OUT/'bibles-review.png');dump(SOURCE/'bible-reference-crops.json',audit)

def reaudit():
 calls=load(SOURCE/'generation-calls.json')
 for record in calls:
  if record['kind']!='row' or not record['native_alpha']:continue
  path=ROOT/record['source'];assert sha(path)==record['sha256']
  try:
   strip,profile,details=assemble(path,record['asset'],record['slot']);record.update(details)
   if record.get('human_review_rejection'):record['failures'].append(record['human_review_rejection']);record['pass_all']=False
   out=SOURCE/record['asset']/'assembled'/'rows'/record['direction']/record['slot']/path.name;out.parent.mkdir(parents=True,exist_ok=True);strip.save(out,optimize=True);record['assembled']=out.relative_to(ROOT).as_posix();dump(path.with_name(path.stem+'-profile.json'),profile)
  except (ValueError,IndexError) as e:record.update(pass_all=False,failures=[str(e)])
  record['qa_algorithm']='0183d island-owner-v2';dump(path.with_name(path.stem+'-qa.json'),record)
 dump(SOURCE/'generation-calls.json',calls)
 print(json.dumps(dict(reaudited=sum(c['kind']=='row' and c['native_alpha'] for c in calls)),ensure_ascii=False))

def finish():
 profiles={};missing=[];rows=[]
 live=load(ROOT/'data/unit_visual_profiles.json')['redraw_profiles']
 for asset,r in UNITS.items():
  folder=SOURCE/asset;assembled=folder/'assembled';assembled.mkdir(parents=True,exist_ok=True);directions={}
  for direction in ('SE','NE'):
   sheet=Image.new('RGBA',(1536,1536));animations={}
   for index,(slot,n) in enumerate(COUNTS.items()):
    selected_row=selected(asset,'row',direction,slot)
    if not selected_row:missing.append(f'{asset}/{direction}/{slot}');continue
    raw=ROOT/selected_row['source'];rp=load(raw.with_name(raw.stem+'-profile.json'));strip=Image.open(ROOT/selected_row['assembled']);sheet.paste(strip,(0,256*index));spec=rp['animations'][slot].copy();spec['frames']=[index*6+i for i in range(n)];animations[slot]=spec
    review=OUT/'rows'/asset/direction/f'{slot}-review.png';review.parent.mkdir(parents=True,exist_ok=True);qa.contact_sheet(strip,rp,review)
    rows.append(dict(asset=asset,direction=direction,slot=slot,source=selected_row['source'],attempt=selected_row['attempt'],consistency=selected_row['consistency'],row_review=review.relative_to(ROOT).as_posix()))
   target=assembled/f'{asset}-{direction}-sheet.png';sheet.save(target,optimize=True);profile=dict(sheet=target.relative_to(ROOT).as_posix(),grid=dict(columns=6,rows=6,cell_size=[256,256]),pivot=[128,232],animations=animations,palette=[[int(c[j:j+2],16) for j in (0,2,4)] for c in r['palette']],body_height=r['height'],native_facing_right=True)
   directions[direction]=profile;dump(assembled/f'{direction}-profile.json',profile);dump(assembled/f'{direction}-qa.json',qa.inspect(sheet,profile))
   if animations:
    target=OUT/f'{asset}-{direction}-review.png';qa.contact_sheet(sheet,profile,target);contact=Image.open(target);board=Image.new('RGB',(contact.width,contact.height+36),'#29333c');board.paste(contact,(0,36));ImageDraw.Draw(board).text((8,5),r['title']+' / '+direction,font=font(19),fill='white');board.save(target)
  portraits={}
  for state in ('base','victory','wounded'):
   p=selected(asset,'portrait_'+state)
   if p:portraits[state]=p['assembled']
   else:missing.append(asset+'/portrait/'+state)
  bible=selected(asset,'bible')
  if not bible:missing.append(asset+'/bible')
  base=live[r['species']]
  profiles[asset]=dict(monster_id=r['species'],display_name=r['title'],enabled=False,runtime_connection=False,scale_draft=r['scale'],size_class=r['size'],directions=directions,portraits=portraits,bible=bible['source'] if bible else None,reference_concept=raw_concept(asset).relative_to(ROOT).as_posix(),simplifications=r['simplify'],**{k:base[k] for k in ('display_height','hp_offset','name_offset','base_name_offset')})
  images=sorted(folder.rglob('*.png'));prompts=[]
  for im in images:
   if 'assembled' in im.parts:
    p=im.with_suffix('.processing.txt');p.write_text('Derived only: connected-alpha nearest-body ownership with bounded local particles, common-row uniform Lanczos scaling, translation to body foot232, alpha1..8 cleanup only. See row QA, profiles, consistency metrics and exact source prompts. No color/shape filter or background removal.\n',encoding='utf-8')
   else:p=im.with_name(im.stem+'-prompt.txt')
   prompts.append(p)
  dates=[c['generated_date'] for c in load(SOURCE/'generation-calls.json') if c['asset']==asset]
  dest,content,_=provenance.render(images,prompts,[],folder/'SOURCE.md','1.4.0',dates[0],'0183d user-selected tier2 animation pilot. Native transparency requested for EVERY GPT internal call. Originals byte-preserved, SHA and actual dates in generation-calls/attempt QA. Rejected opaque outputs are retained and never repaired into transparency. Only uniform resize, placement, whole connected-alpha island ownership and fine alpha1..8 cleanup. Local glow/particles are user-authorized, bounded to owner bay, no neighboring body contamination. Equipment measurements are color/region PROXIES, require human review. No color/shape correction, local background removal, external generator or paid API. Runtime connection prohibited, source-only policy unsupported. Simplification: '+r['simplify'],source_only=True);dest.write_text(content,encoding='utf-8')
 dump(ROOT/'data/v140/unit_visual_profiles_pilot2.draft.json',dict(target_version='1.4.0',runtime_connection=False,status='ANIMATION_PILOT_USER_REVIEW_PENDING',profiles=profiles))
 summary=dict(status='partial' if missing else 'success',generation_count=len(load(SOURCE/'generation-calls.json')),selected_rows=len(rows),required_rows=48,selected_frames=sum(COUNTS[r['slot']] for r in rows),required_frames=224,missing=missing,rows=rows,visual_review='PENDING',runtime_connection=False,full_review='NOT_REQUESTED')
 dump(SOURCE/'qa-summary.json',summary);m=load(SOURCE/'manifest.json');m.update(status=summary['status'],generation_count=summary['generation_count'],missing=missing);dump(SOURCE/'manifest.json',m)
 retention(profiles)
 comparisons(profiles)
 print(json.dumps({k:v for k,v in summary.items() if k!='rows'},ensure_ascii=False))

def comparisons(profiles):
 combined=Image.new('RGB',(960,960),'#29333c');cd=ImageDraw.Draw(combined)
 for row,(a,r) in enumerate(UNITS.items()):
  y=row*240;cd.text((12,y+8),r['title']+' · 선택 시안 / SE 대기',font=font(18),fill='white');raw=raw_concept(a);q=load(raw.with_name(raw.stem+'-qa.json'));fit_paste(combined,Image.open(ROOT/q['assembled']),(180,y+32,200,200));fit_paste(combined,Image.open(ROOT/profiles[a]['directions']['SE']['sheet']).crop((0,0,256,256)),(650,y+32,200,200))
 combined.save(OUT/'concept-vs-idle-all-four.png')
 for species,title in [('spore_healer','모리'),('bridge_troll','벙벙')]:
  ids=[a for a,r in UNITS.items() if r['species']==species];board=Image.new('RGB',(960,720),'#29333c');d=ImageDraw.Draw(board)
  for i,a in enumerate(ids):
   y=i*350;d.text((10,y+8),UNITS[a]['title']+' · 시안 → 애니메이션 SE 대기',font=font(20),fill='white');raw=raw_concept(a);q=load(raw.with_name(raw.stem+'-qa.json'));fit_paste(board,Image.open(ROOT/q['assembled']),(60,y+45,280,280));fit_paste(board,Image.open(ROOT/profiles[a]['directions']['SE']['sheet']).crop((0,0,256,256)),(560,y+45,280,280))
  board.save(OUT/f'{species}-concept-vs-idle.png')
  board=Image.new('RGB',(960,820),'#29333c');d=ImageDraw.Draw(board)
  for side,a in enumerate(ids):
   p=profiles[a]['directions']['SE'];sheet=Image.open(ROOT/p['sheet']);d.text((side*480+8,8),UNITS[a]['title'],font=font(19),fill='white')
   for row,(slot,n) in enumerate(COUNTS.items()):
    y=45+row*125;d.text((side*480+8,y),slot,font=font(14),fill='#dfbf8a')
    for i in range(n):fit_paste(board,sheet.crop((i*256,row*256,(i+1)*256,(row+1)*256)),(side*480+i*80,y+20,80,95))
  board.save(OUT/f'{species}-SE-animations.png')
 board=Image.new('RGB',(960,530),'#29333c');d=ImageDraw.Draw(board);live=load(ROOT/'data/unit_visual_profiles.json')['redraw_profiles']
 for row,species in enumerate(('spore_healer','bridge_troll')):
  ids=[a for a,r in UNITS.items() if r['species']==species];base=Image.open(ROOT/live[species]['directions']['SE']['sheet'].removeprefix('res://')).crop((0,0,256,256));tiles=[base]+[Image.open(ROOT/profiles[a]['directions']['SE']['sheet']).crop((0,0,256,256)) for a in ids]
  for col,tile in enumerate(tiles):
   x=65+col*300;y=30+row*250;fit_paste(board,tile,(x,y,128,128));d.text((x-25,y+150),'기본형' if col==0 else UNITS[ids[col-1]]['title'],font=font(18),fill='white')
 board.save(OUT/'half-size-comparison.png');board=Image.new('RGB',(960,870),'#29333c');d=ImageDraw.Draw(board)
 for row,(a,p) in enumerate(profiles.items()):
  for col,state in enumerate(('base','victory','wounded')):
   x=col*320;y=row*215;d.text((x+4,y+3),UNITS[a]['title']+' / '+dict(base='기본',victory='승리',wounded='부상')[state],font=font(15),fill='white')
   if state in p['portraits']:fit_paste(board,Image.open(ROOT/p['portraits'][state]),(x+55,y+27,200,180))
 board.save(OUT/'portraits-twelve.png')

def retention(profiles):
 result={}
 for asset in UNITS:
  raw=raw_concept(asset);concept_report=load(raw.with_name(raw.stem+'-qa.json'));reference=np.array(Image.open(ROOT/concept_report['assembled']).convert('RGBA'))[:,:,3]>=128
  directions={}
  for direction in ('SE','NE'):
   idle=selected(asset,'row',direction,'idle');skill=selected(asset,'row',direction,'skill')
   if not idle:continue
   tile=np.array(Image.open(ROOT/idle['assembled']).crop((0,0,256,256)).convert('RGBA'))[:,:,3]>=128
   row_sizes={}
   for slot in ('idle','move','attack','skill','hit','death'):
    r=selected(asset,'row',direction,slot)
    if r:row_sizes[slot]=dict(max_height=max(f['height'] for f in r['frames']),mean_area=float(np.mean(r['consistency']['silhouette_area'])))
   glow_ratio=None
   if skill:
    baseline=np.median(np.array(idle['consistency']['glow_bright_color_pixels'])/np.array(idle['consistency']['silhouette_area']));peak=max(np.array(skill['consistency']['glow_bright_color_pixels'])[2:4]/np.array(skill['consistency']['silhouette_area'])[2:4]);glow_ratio=float(peak/max(.000001,baseline))
   directions[direction]=dict(concept_area_ratio=float(tile.sum()/reference.sum()),row_sizes=row_sizes,skill_peak_bright_color_fraction_vs_idle=glow_ratio,glow_metric_note='Saturated bright-pixel proxy, not proof of emission; manually inspect actual lantern/rune/crystal glow.')
  result[asset]=directions
 dump(SOURCE/'design-retention.json',result)
 return result

def verify():
 summary=load(SOURCE/'qa-summary.json');calls=load(SOURCE/'generation-calls.json');profiles=load(ROOT/'data/v140/unit_visual_profiles_pilot2.draft.json')['profiles'];owners=Counter();missing=summary['missing']
 assert len(calls)<=GENERATION_LIMIT and len({c['source'] for c in calls})==len(calls)
 for c in calls:
  assert sha(ROOT/c['source'])==c['sha256'];assert c['attempt']<=4
  prompt=load(SOURCE/c['asset']/'exact-prompts.json')[Path(c['source']).relative_to(SOURCE.relative_to(ROOT)/c['asset']).as_posix()]
  j=load(OUT/'jobs'/f"{c['asset']}-{c['kind']}-{c['direction']}-{c['slot']}-{c['attempt']}.json");assert prompt==j['prompt']
 for asset,p in profiles.items():
  assert not p['enabled'] and not p['runtime_connection'];assert p['scale_draft']==UNITS[asset]['scale']
  for direction,entry in p['directions'].items():
   im=Image.open(ROOT/entry['sheet']);report=qa.inspect(im,entry)
   for f in report['frames']:assert f['foot_check']=='PASS' and f['height_check']!='REVIEW' and f['edge_pixels']==0 and f['fringe_noise_pixels']==0
   if not any(m.startswith(asset+'/'+direction) for m in missing):assert len(report['frames'])==28 and set(entry['animations'])==set(COUNTS) and entry['animations']['attack']['strike_frame']==2
  for state,path in p['portraits'].items():
   assert Image.open(ROOT/path).size==(512,512);assert selected(asset,'portrait_'+state)['native_alpha']
  text=(SOURCE/asset/'SOURCE.md').read_text(encoding='utf-8')
  for field in ('Generation model: GPT internal image generation','Generated date:','Target version: 1.4.0','Runtime image path: N/A'):assert field in text
  import re
  owners.update(re.findall(r'^- Source image path: (.+)$',text,re.M))
  for image in (SOURCE/asset).rglob('*.png'):assert owners[image.relative_to(ROOT).as_posix()]==1
 expected=['spore_healer-concept-vs-idle.png','bridge_troll-concept-vs-idle.png','spore_healer-SE-animations.png','bridge_troll-SE-animations.png','half-size-comparison.png','portraits-twelve.png']
 assert all(max(Image.open(OUT/p).size)<=960 for p in expected);assert (ROOT/'tmp/.gdignore').exists()
 changed=subprocess.check_output(['git','diff','--name-only',START],cwd=ROOT,text=True).splitlines()+subprocess.check_output(['git','ls-files','--others','--exclude-standard'],cwd=ROOT,text=True).splitlines()
 allowed={'tools/run_v140_promotion_pilot2.py','tools/test_v140_promotion_pilot2_consistency.py','data/v140/unit_visual_profiles_pilot2.draft.json','assets/source/imagegen/v140_promotion/README.md','docs/handoff/V140_PROMOTION_DESIGN_ART_PILOT_2026-11-10.md'}
 for p in changed:assert p in allowed or p.startswith('assets/source/imagegen/v140_promotion/pilot2/'),p
 result=dict(status='PARTIAL' if missing else 'PASS',forms=len(profiles),rows=summary['selected_rows'],frames=summary['selected_frames'],generation_count=len(calls),mapped_images=len(owners),missing=missing,required_comparisons=6,old_png_changes=0,prohibited_changes=0,godot='NOT_RUN',full_review='NOT_REQUESTED',source_policy='UNSUPPORTED_SOURCE_ONLY')
 dump(SOURCE/'verification.json',result);print(json.dumps(result,ensure_ascii=False))

if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('mode',choices=['prepare','job','accept','bible-references','finish','reaudit','verify']);p.add_argument('--asset');p.add_argument('--kind');p.add_argument('--direction',default='SE');p.add_argument('--slot',default='idle');p.add_argument('--attempt',type=int,default=1);p.add_argument('--job');p.add_argument('--generated');a=p.parse_args()
 if a.mode=='prepare':prepare()
 elif a.mode=='job':print(json.dumps(job(a.asset,a.kind,a.direction,a.slot,a.attempt),ensure_ascii=False))
 elif a.mode=='accept':accept(a.job,a.generated)
 elif a.mode=='bible-references':bible_references()
 elif a.mode=='reaudit':reaudit()
 elif a.mode=='verify':verify()
 else:finish()
