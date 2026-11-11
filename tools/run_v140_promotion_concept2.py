"""0183b concept-only production. Built-in imagegen is invoked outside this script."""
from pathlib import Path
import argparse, hashlib, json, re, shutil, subprocess
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import label,find_objects
import sprite_sheet_qa as qa
import write_imagegen_source as provenance

ROOT=Path(__file__).resolve().parents[1]
OLD=ROOT/'assets/source/imagegen/v140_promotion'
SOURCE=OLD/'concept2'
OUT=ROOT/'tmp/v140_promotion/concept2'
START='63d33861b8b536284c19e3e98b3aeb03eaf4159d'
UNITS={
 'spore_healer_rescue_lantern':dict(species='spore_healer',title='야간 구조대장 모리',axis='높고 전진하는 구조대장',accent='흰색·금색',
  direction='빨간 점박이 갓·주조색·얼굴형만 정체성으로 남긴다. 크게 자란 갓 테두리에 여러 포자 등불, 금색 십자 자수의 흰 구급 망토, 큰 약초 배낭과 약병 탄띠, 긴 랜턴 창, 치유 포자 무리로 머리·의상·도구·등·동반 소품을 함께 바꾼다. 자신 있게 달려 나가는 구조대장. 흰색·금색 보조색, 위로 자라는 실루엣.',
  tier2='Enlarged scarlet spotted mushroom cap with a ring of glowing honey-gold spore lanterns hanging from its rim; a white rescue commander cape with gold cross embroidery over a structured white-and-gold healer coat; a LARGE herb backpack rising behind the cap, glass potion bandoliers across the torso; a long heavy GOLD LANTERN LANCE, softly glowing healing spores above and beside the shoulders. Confident forward-running SE pose, experienced cheerful rescue captain. Tall forward silhouette, strong white and gold secondary colors.',
  tier3='A grand scarlet spotted mushroom captain crown-cap with TWO TIERS of hanging golden lantern pods; a bright white-and-gold ceremonial rescue coat with broad armored shoulders and long flying split cape; a towering apothecary rescue backpack with large glass potion cylinders and bundled herbs above shoulders; an OVERSIZED crystal lantern lance twice as substantial as tier2; a luminous golden spore escort halo following the cape. Brave dynamic forward stride. Monumental rescue commander, major evolution, tall silhouette; still warm cute mushroom face, NOT an ordinary mushroom wearing a small bag.'),
 'spore_healer_shelter_cap':dict(species='spore_healer',title='버섯 성소 모리',axis='옆으로 넓은 성소',accent='청록·연두 발광',
  direction='빨간 점박이 갓·주조색·얼굴형만 정체성으로 남긴다. 갓은 두 배로 펼친 성소 지붕, 아래는 빛나는 포자 비 커튼, 위는 작은 버섯 탑·이끼 정원·등불이다. 몸은 긴 청록 사제 로브, 도구는 뿌리 달린 큰 종으로 교체한다. 청록·연두 발광, 옆으로 넓고 듬직한 성소 실루엣.',
  tier2='A HUGE RED SPOTTED UMBRELLA-CAP, about twice the original canopy span, shaped as a broad curved sanctuary roof. Small mushroom tower, moss garden terraces and tiny lanterns grow ON TOP of the cap. A curtain of luminous teal/lime healing spore rain hangs from the canopy, contained above the feet. Long teal priest robes with soft gold trim, calm wise face. Replace the old staff with a LARGE ROOTED BRONZE SANCTUARY BELL held beside the body, roots curling back toward the robe. Wide horizontal sanctuary silhouette. Keep a clear full body, not a building hiding the face.',
  tier3='A living MUSHROOM CATHEDRAL: enormous RED SPOTTED TWO-LAYER curved roof-cap, branching mini mushroom bell towers and a lush moss terrace garden with jewel lanterns on top. A broad luminous teal/lime spore-rain sanctuary curtain forms a vaulted protective canopy around the character. Elaborate flowing teal priest robes and large leaf-shaped crystal clasps. A HUGE root-wrapped crystal-and-bronze bell forms an anchored ceremonial tool. Wider and grander than tier2, a warm tiny forest sanctuary with Mori visible underneath; must remain a cute mushroom character, not an empty landscape.'),
 'bridge_troll_queue_plank':dict(species='bridge_troll',title='관문지기 벙벙',axis='위로 큰 관문',accent='쇠·주황 발광',
  direction='푸른 돌 피부·이끼 머리·순한 얼굴형만 정체성으로 남긴다. 통행 판자는 쇠로 보강한 거대한 성문 문짝, 어깨는 다리 난간 돌기둥 견갑, 머리는 다리 아치 돌 왕관, 허리는 통행 종과 쇠사슬로 바꾼다. 문짝의 주황 룬이 빛나고 당당히 버티는 위로 큰 관문지기.',
  tier2='The gentle BLUE STONE troll becomes a TOWERING GATEKEEPER: old tiny plank replaced by a HUGE iron-reinforced castle GATE LEAF carried vertically as a barricade, orange glowing runes inset in stone/iron. Heavy stone bridge-railing PILLAR PAULDRONS on both shoulders, a bridge-ARCH stone crown rising over moss hair, leather-and-iron guardian apron armor, toll bells and heavy chains at the waist. Firm planted confident SE stance. Tall vertical silhouette, kind dependable eyes, iron and warm orange glow secondary colors.',
  tier3='A living CASTLE GATE COLOSSUS, cute and warm: huge BLUE STONE troll with towering double bridge-arch crown and twin stone tower shoulder bastions. A giant iron-and-stone rune-etched PORTCULLIS GATE SHIELD reaches almost from ground to crown; massive reinforced guardian armor, thick chained toll-bell waist, orange crystal keystone and brilliant orange gate runes. Proud deeply grounded stance. Dramatically taller, more architectural and better armored than tier2, gentle kind face clearly visible between stone towers, never intimidating or violent.'),
 'bridge_troll_shelter_plank':dict(species='bridge_troll',title='수호 석상 벙벙',axis='옆으로 넓은 수호상',accent='붉은 망토·푸른 수정',
  direction='푸른 돌 피부·이끼 머리·순한 얼굴형만 정체성으로 남긴다. 양팔에 다리 아치 모양 탑방패 두 개, 등과 몸에 이끼 꽃·발광 수정, 목수건은 긴 붉은 망토로 바꾼다. 뒤에 동료를 숨길 넓은 등, 푸른 수정 발광, 옆으로 큰 수호 석상.',
  tier2='The gentle BLUE STONE troll becomes a BROAD PROTECTIVE STATUE. BOTH forearms carry substantial stone BRIDGE-ARCH TOWER SHIELDS, opening sideways like protective wings. Blue luminous crystals and tiny moss flowers grow across shoulders, arms and back. The old red neckerchief becomes a LONG RICH RED GUARDIAN CAPE; broad layered stone guardian armor with a visible safe shelter gap behind the back. Calm heroic SE stance with wide planted feet, very kind reassuring eyes. Horizontal wide silhouette, red cape and blue crystal glow secondary colors.',
  tier3='A colossal warm GUARDIAN MONUMENT: BLUE STONE troll with an ENORMOUS pair of sweeping stone BRIDGE-ARCH BASTION SHIELDS on both arms and a broad arched stone back-aegis, making a huge protective wing-like silhouette. A flourishing moss-flower garden and towering BLUE GLOWING CRYSTAL clusters grow from the living stone shoulders/back. A long royal RED CAPE drapes from broad stone pauldrons and parts to suggest shelter for friends behind. Large blue crystal keystone in the chest. Very wide, solid and magnificent compared with tier2; calm gentle face remains obvious, no trapped companions or frightening faces.')
}

def dump(path,value):
 path.parent.mkdir(parents=True,exist_ok=True);path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def load(path):return json.loads(path.read_text(encoding='utf-8'))
def font(size):return ImageFont.truetype(str(ROOT/'assets/fonts/NotoSansCJKkr-Regular.otf'),size)
def live():return load(ROOT/'data/unit_visual_profiles.json')['redraw_profiles']
def first_frame(entry):return Image.open(ROOT/entry['sheet'].removeprefix('res://')).convert('RGBA').crop((0,0,256,256))
def fit_paste(board,im,box):
 im=im.convert('RGBA');im.thumbnail(box[2:],Image.Resampling.LANCZOS);board.paste(im,(box[0]+(box[2]-im.width)//2,box[1]+(box[3]-im.height)//2),im)
def silhouette(im):
 a=np.array(im.convert('RGBA'));a[:,:,:3]=0;a[:,:,3]=np.where(a[:,:,3]>=128,255,0);return Image.fromarray(a)

def prepare():
 OUT.mkdir(parents=True,exist_ok=True);(ROOT/'tmp/.gdignore').touch(exist_ok=True)
 evolutions=load(ROOT/'data/evolution_rules.json');profiles=live();board=Image.new('RGB',(960,940),'#262a30');d=ImageDraw.Draw(board)
 d.text((12,8),'기준선: 기존 6승급 / 기존 자산 크롭·배치만',font=font(22),fill='white')
 atlas=Image.open(ROOT/'assets/sprites/portraits/uiux_evolution/portraits_alpha_v131.png').convert('RGBA')
 sheets=Image.new('RGB',(960,750),'#262a30');sd=ImageDraw.Draw(sheets)
 for i,(asset,r) in enumerate(evolutions.items()):
  x=i*160;base=first_frame(profiles[r['monster_id']]['directions']['SE'])
  raw=Image.open(ROOT/r['combat_sprite'].removeprefix('res://')).convert('RGBA')
  # Existing evolution rendering uses its legacy four-column/four-row sheet convention.
  frame=raw.crop((0,0,round(raw.width/4),round(raw.height/4)))
  tile=Image.new('RGBA',(256,256));crop=frame.crop(frame.getbbox());crop.thumbnail((232,212),Image.Resampling.LANCZOS);tile.paste(crop,((256-crop.width)//2,232-crop.height))
  tres=(ROOT/r['portrait'].removeprefix('res://')).read_text(encoding='utf-8');rect=list(map(int,re.search(r'region = Rect2\(([^)]+)',tres)[1].split(',')));px,py,pw,ph=rect
  portrait=atlas.crop((px,py,px+pw,py+ph))
  d.text((x+8,45),r['display_name'][:10],font=font(14),fill='white');d.text((x+8,74),'기본형',font=font(14),fill='#d9c5aa')
  fit_paste(board,base,(x+16,100,128,128));d.text((x+24,235),'↓ 승급',font=font(17),fill='#e4bf75');fit_paste(board,tile,(x+16,265,128,128))
  fit_paste(board,portrait,(x+8,410,144,170));d.text((x+10,588),'128px 비교',font=font(14),fill='white')
  fit_paste(board,base,(x+16,615,128,128));fit_paste(board,tile,(x+16,750,128,128));fit_paste(board,silhouette(tile),(x+100,842,52,70))
  sx=(i%3)*320;sy=(i//3)*375;sd.text((sx+5,sy+5),r['display_name'],font=font(15),fill='white');fit_paste(sheets,raw,(sx+4,sy+35,312,332))
 board.save(OUT/'existing-six-baseline.png');sheets.save(OUT/'existing-six-sheet-reference.png')
 atlas_small=atlas.copy();atlas_small.thumbnail((960,640));atlas_small.save(OUT/'existing-six-portrait-reference.png')
 for species,base in [('spore_healer','v131_redraw_batch1'),('bridge_troll','v131_redraw')]:
  reference=Image.new('RGB',(960,720),'#262a30');rd=ImageDraw.Draw(reference)
  bible=Image.open(ROOT/f'assets/source/imagegen/{base}/{species}/bible-original.png').convert('RGBA');fit_paste(reference,bible,(0,0,960,490))
  for i,direction in enumerate(('SE','NE')):
   fit_paste(reference,first_frame(profiles[species]['directions'][direction]),(50+i*270,490,200,200));rd.text((70+i*270,690),direction,font=font(14),fill='white')
  reference.save(OUT/f'{species}-basic-reference.png')
 dump(SOURCE/'manifest.json',dict(task='0183b',target_version='1.4.0',runtime_connection=False,status='CONCEPT_SELECTION_PENDING',units=UNITS,generation_limit=30,planned_calls=8))

def job(asset,tier,attempt=1):
 r=UNITS[asset];folder=SOURCE/f'{asset}_tier{tier}';dest=folder/f'attempt{attempt}.png'
 prompt=('Use case: stylized-concept. Asset: ONE DRAMATIC EVOLVED MONSTER CONCEPT, single SE three-quarter FULL BODY, native transparent RGBA, square canvas. '
  'Reference1 is the BASIC unevolved species bible/current sprite: retain ONLY its dominant color family, signature motif and cute face shape, NOT its small old costume, equipment or silhouette. '
  'Reference2 contains SIX EXISTING IN-GAME PROMOTIONS: this transformation must be equally obvious or MORE DRAMATIC. A small accessory swap is a failure. '
  'Keep 0147 clean softly painted modeled 2D chibi style, warm approachable charm, restrained torchlit saturation, cool slate/teal ambient and upper-left warm highlights. '
  f"Character {asset}. Transformation intensity: TIER {tier} / "+('BOLD MAJOR EVOLUTION. ' if tier==2 else 'VERY BOLD, one full step grander and more transformed than tier2. ')
  +r[f'tier{tier}']+' '
  +('Identity anchors: RED SPOTTED MUSHROOM CAP, cream cute mushroom face, warm red color family. No need to preserve olive outfit or brown staff. ' if r['species']=='spore_healer' else 'Identity anchors: BLUE STONE SKIN, MOSS HAIR, gentle kind troll face. No need to preserve the little wooden plank or apron. ')
  +'Change at least FOUR major feature groups: head/cap/crown, torso costume/armor, weapon/tool, back/shoulders, accompanying magical ornaments. '
  'Entire silhouette substantially larger and transformed versus base, worthy of a promotion reward. Clearly visible luminous magical accent, but disciplined local glow, no washed-out exposure. '
  'Camera: FRONT three-quarter toward screen lower RIGHT (SE), entire head, feet, equipment, cape and magical ornaments fully inside image. No extra characters. '
  'Design for a 256x256 cell, solid foot baseline y232, generous empty transparent outer margins, union of character and effects inside a roughly square envelope; never crop equipment. '
  'Floating spores/crystals may be separate but must stay close to the figure and ABOVE the feet. No pedestal ground plane, scene, cast shadow, text, border, label, checkerboard paint, gore, menace or photorealism. '
  'Native transparent background must include genuinely empty alpha=0 pixels; no translucent gray wash.')
 if attempt>1:
  previous=load(folder/f'attempt{attempt-1}-qa.json');prompt+=' Previous rejected candidate: '+str(previous.get('failures',[]))+'. Correct these failures with the same dramatic design, do not simplify the promotion. '
  if any('boundary' in f for f in previous.get('failures',[])):
   prompt+='ZOOM OUT CAMERA. Keep the complete character AND every spore/glow inside the CENTRAL 76% of the square canvas with a fully empty transparent 12% border on every side. No light streak, particle or equipment may reach the image edge. '
 refs=[OUT/f"{r['species']}-basic-reference.png",OUT/'existing-six-baseline.png']
 if tier==3:
  tier2=SOURCE/f'{asset}_tier2'
  passing=[load(p) for p in sorted(tier2.glob('attempt*-qa.json')) if load(p)['pass_all']]
  if passing:
   refs.append(ROOT/passing[-1]['source'])
   prompt+=' Reference3 is the completed BOLD tier2 concept. Make this VERY BOLD tier3 visibly grander in silhouette, equipment and magical ornaments; do not merely brighten or recolor tier2. '
 folder.mkdir(parents=True,exist_ok=True);dest.with_name(dest.stem+'-prompt.txt').write_text(prompt.rstrip()+'\n',encoding='utf-8')
 j=dict(asset=asset,tier=tier,attempt=attempt,prompt=prompt,referenced_image_paths=[str(p.resolve()) for p in refs],destination=str(dest.resolve()),job_path=f'tmp/v140_promotion/concept2/jobs/{asset}-tier{tier}-attempt{attempt}.json')
 dump(ROOT/j['job_path'],j);return j

def accept(job_path,generated):
 j=load(Path(job_path));folder=SOURCE/f"{j['asset']}_tier{j['tier']}";dest=Path(j['destination'])
 assert not dest.exists();shutil.copyfile(generated,dest);assert sha(dest)==sha(Path(generated))
 im=Image.open(dest).convert('RGBA');pixels=np.array(im);alpha=pixels[:,:,3]
 report=dict(source=dest.relative_to(ROOT).as_posix(),sha256=sha(dest),size=list(im.size),alpha_min=int(alpha.min()),alpha_max=int(alpha.max()),transparent_fraction=float(np.mean(alpha==0)),failures=[])
 if alpha.min()!=0 or alpha.max()<250:report['failures'].append('Missing native fully transparent/opaque pixels')
 if np.any(alpha[[0,-1],:]>8) or np.any(alpha[:,[0,-1]]>8):report['failures'].append('Source touches image boundary')
 if not report['failures']:
  cleaned,removed=qa.clean_alpha(im,8);a=np.array(cleaned);labs,_=label(a[:,:,3]>=128,structure=np.ones((3,3)));sizes=np.bincount(labs.ravel());sizes[0]=0
  main=int(np.argmax(sizes));body=find_objects(labs)[main-1];ys,xs=body;foot=ys.stop
  box=cleaned.getbbox();crop=cleaned.crop(box);body_foot=foot-box[1]
  target_h=(198 if j['tier']==3 else 182) if UNITS[j['asset']]['species']=='spore_healer' else (224 if j['tier']==3 else 212)
  scale=min(232/crop.width,target_h/max(1,body_foot),24/max(1,crop.height-body_foot) if crop.height>body_foot else 100)
  resized=crop.resize((max(1,round(crop.width*scale)),max(1,round(crop.height*scale))),Image.Resampling.LANCZOS);resized,post=qa.clean_alpha(resized,8)
  resized_labels,_=label(np.array(resized)[:,:,3]>=128,structure=np.ones((3,3)))
  resized_sizes=np.bincount(resized_labels.ravel());resized_sizes[0]=0
  actual_body_foot=find_objects(resized_labels)[int(np.argmax(resized_sizes))-1][0].stop
  x=(256-resized.width)//2;y=232-actual_body_foot
  if x<0 or y<0 or x+resized.width>256 or y+resized.height>256:report['failures'].append('Concept cannot fit 256 cell at foot232')
  else:
   tile=Image.new('RGBA',(256,256));tile.paste(resized,(x,y));out=folder/'assembled'/f'attempt{j["attempt"]}-cell.png';out.parent.mkdir(parents=True,exist_ok=True);tile.save(out,optimize=True)
   solid=np.array(tile)[:,:,3]>=128;by,bx=np.nonzero(solid);base=first_frame(live()[UNITS[j['asset']]['species']]['directions']['SE']);base_solid=np.array(base)[:,:,3]>=128
   profile=dict(grid=dict(columns=1,rows=1,cell_size=[256,256]),pivot=[128,232],animations=dict(concept=dict(frames=[0],fps=1,loop=False)))
   inspect=qa.inspect(tile,profile)
   report.update(assembled=out.relative_to(ROOT).as_posix(),assembly=dict(source_bbox=box,common_scale=scale,destination=[x,y],body_foot_target=232,alpha_cleanup_before=removed,alpha_cleanup_after=post),tile_bbox=[int(bx.min()),int(by.min()),int(bx.max()+1),int(by.max()+1)],opaque_area_ratio=float(solid.sum()/base_solid.sum()),inspection=inspect)
   if solid.sum()<base_solid.sum()*1.10:report['failures'].append('Opaque silhouette area not visibly larger than basic')
   if inspect['frames'][0]['edge_pixels']:report['failures'].append('Assembled cell edge contact')
 report['pass_all']=not report['failures'];dump(dest.with_name(dest.stem+'-qa.json'),report)
 exact=folder/'exact-prompts.json';prompts=load(exact) if exact.exists() else {};prompts[dest.name]=j['prompt'];dump(exact,prompts)
 calls=SOURCE/'generation-calls.json';history=load(calls) if calls.exists() else [];history.append(dict(asset=j['asset'],tier=j['tier'],attempt=j['attempt'],generated_path=str(generated),**report));dump(calls,history)
 print(json.dumps(dict(asset=j['asset'],tier=j['tier'],attempt=j['attempt'],pass_all=report['pass_all'],failures=report['failures'],opaque_area_ratio=report.get('opaque_area_ratio')),ensure_ascii=False))

def update_design():
 path=ROOT/'docs/design/v140/V140_PROMOTION_DESIGN.md';text=path.read_text(encoding='utf-8')
 if '## 외형 기준 — 0183b' in text:raise ValueError('0183b design already updated; do not duplicate historical disposition')
 criteria='''## 외형 기준 — 0183b / 2026-11-10 사용자 결정

**0183 그림 4형태는 미채택(사용자 2026-11-10: 변화가 약함), 재사용 금지.** 기존의 “실루엣 변화 1~2개”와 “원래 모습·복장·도구를 대부분 유지” 제한은 폐기한다. 기준선은 이미 게임에 있는 승급 6종의 갑옷·방패·로브·약병·중갑·창·열쇠 방패·깃털 망토·마력 오라이며, 새 승급은 그 변화 폭과 같거나 그 이상이어야 한다.

1. 실루엣: 128px로 줄여 검게 칠해도 기본형과 확연히 다르게. 머리/갓, 몸통 의상, 무기/도구, 등/어깨, 동반 마법 소품 중 **4개 이상**을 함께 바꾼다.
2. 크기: 한 단계 상승해 256칸을 눈에 띄게 더 채운다. 프로필 scale 초안은1.15~1.30. 발 기준선 y232·칸 밖 넘침0을 유지하며, 넓은 가지는 폭과 면적도 비교한다.
3. 등급: 천→갑옷·로브·보석, 나무→철·돌·수정 등 재질이 올라간다. 발광 도구·포자·수정·마력 오라 중 빛나는 포인트1개 이상.
4. 태도: 당당함·노련함이 자세·표정에서 드러난다. 성격은 남긴다. 벙벙은 순한 눈매를 유지하면서 듬직하게 선다.
5. 정체성은 주조색·대표 모티프·얼굴형 중 **2~3개만** 유지한다. 모리는 빨간 점박이 갓, 벙벙은 이끼 머리·푸른 돌 피부를 기준으로 삼고 나머지 복장·도구·체형은 과감히 바꿔도 된다.
6. 두 분기도 보조색과 실루엣 축을 다르게. 모리 A는 흰색·금색의 높은 구조대장, B는 청록·연두의 넓은 성소. 벙벙 A는 쇠·주황 발광의 높은 관문, B는 붉은 망토·푸른 수정의 넓은 수호상.
7. 귀엽고 따뜻한 게임 톤, 0147의 재제작 화풍·채도·횃불 광원 유지. 잔인하거나 무서운 묘사 금지.

이번에는 각 분기의 **2단계(과감)·3단계(아주 과감)** SE 전신 시안8장만 만든다. 여기서 단계는 변화 강도 선택지이며 게임의 2차/3차 승급을 뜻하지 않는다. 사용자 시안 선택 전에는 애니메이션을 만들지 않는다. 아래32형태의 행동·수치 초안은 유지하되, 나머지28형태의 이전 외형 지시는 기준 미달로 폐기하고 후속 작업에서 다시 쓴다.

'''
 first=text.index('\n')+1;text=text[:first]+'\n'+criteria+text[first:].lstrip('\n')
 text=re.sub(r'그림 기준: 0147.*?\n', '그림 기준: 위 0183b 외형 기준이 우선한다. 기본형은 정체성 앵커2~3개만 참고하고, 전체 실루엣·재질·복장·도구·등급 상승은 기존 승급6종 이상으로 바꾼다. 성격을 남기되 보수적인 장비 추가에 머물지 않는다.\n',text,count=1)
 current=None;result=[]
 for line in text.splitlines():
  if line.startswith('### ') and ' / ' in line:current=line.rsplit(' / ',1)[1].strip()
  if line.startswith('- 외형 지시문:'):
   line='- 외형 지시문: '+(UNITS[current]['direction'] if current in UNITS else '기준 미달 — 다음 작업에서 재작성')
  result.append(line)
 text='\n'.join(result)+'\n'
 start=text.index('## 파일럿 4형태와 검증 경계')
 text=text[:start]+'''## 0183b 시안·제작 경계

0183의 바이블·시트·초상은 삭제하지 않고 미채택·재사용 금지로 보관한다. 그 기술 QA는 외형 채택을 뜻하지 않는다. 새 결과는 assets/source/imagegen/v140_promotion/concept2 아래8개 시안 폴더에 원본·프롬프트·SOURCE.md와 함께 보관한다.

2단계는 위4가지 외형 지시를 따른다. 3단계는 모리 A의 갓 왕관·2층 포자 등불·약제탑·수정 랜턴 창, 모리 B의 이중 성소 지붕·버섯 종탑·정원 테라스·거대 수정종, 벙벙 A의 이중 아치 왕관·성탑 견갑·거대 낙하문 방패·주황 수정 열쇠돌, 벙벙 B의 양날개 탑방패·등의 석조 아치·큰 수정 정원·긴 붉은 망토로 한 걸음 더 변신한다.

scale 초안은 모리2단계1.20/3단계1.30, 벙벙2단계1.15/3단계약1.22. 폭이 넓은 시안은 256칸의 폭232px·발232 안에 균등 축소해 배치한다. 상하·가로를 따로 늘리지 않는다. 광원·포자까지 칸 안에 두며 몸체의 접지점을 기준으로 정렬한다. 이것은 표시용 시안 배치이며 실제 엔진 scale 적용이나 애니메이션 프로필 확정이 아니다.

네이티브 투명 생성과 실제 알파 검사, 원본 바이트·정확한 프롬프트 보존을 적용한다. 허용 후처리는 균등 크기 조정·배치·알파1~8 미세 정리뿐이다. 검은 실루엣은 사용자 비교판에만 표시한다. 이번 시안에는 떠다니는 포자·수정·발광을 허용하며, 과거 애니메이션의 단일 연결 몸체 규칙을 콘셉트에 강요하지 않는다.

Godot·게임 연결·전체 애니메이션·실제 UI 검수·나머지28형태 재작성/생성은 하지 않는다. 비교3장과 128px 검은 실루엣을 보고 사용자가 변화 강도를 선택한 뒤 다음 제작을 진행한다. CURRENT.md·push·태그·main 변경 없음.
'''
 path.write_text(text.rstrip()+'\n',encoding='utf-8')
 rules_path=ROOT/'data/v140/evolution_rules_new.draft.json';rules=load(rules_path)
 for key,r in rules.items():
  r['appearance_direction']=UNITS[key]['direction'] if key in UNITS else '기준 미달 — 다음 작업에서 재작성'
  r['appearance_status']='CONCEPT_SELECTION_PENDING_0183B' if key in UNITS else 'REWRITE_REQUIRED_0183B'
 dump(rules_path,rules)
 profiles_path=ROOT/'data/v140/unit_visual_profiles_new.draft.json';profiles=load(profiles_path)
 profiles['status']='0183_ART_REJECTED_USER_2026_11_10';profiles['reuse_allowed']=False
 for key,r in profiles['profiles'].items():
  r.update(draft_status='REJECTED_USER_0183',reuse_allowed=False,rejection_reason='미채택(사용자 2026-11-10: 변화가 약함)',enabled=False,runtime_connection=False)
 profiles['concept_candidates']={f'{key}_tier{tier}':dict(monster_id=r['species'],promotion_id=key,tier=tier,scale_draft=(1.20 if tier==2 else 1.30) if r['species']=='spore_healer' else (1.15 if tier==2 else 1.22),pivot=[128,232],cell_size=[256,256],enabled=False,runtime_connection=False,status='USER_CONCEPT_SELECTION_PENDING') for key,r in UNITS.items() for tier in (2,3)}
 dump(profiles_path,profiles)
 for key in UNITS:
  path=OLD/key/'SOURCE.md';raw=path.read_text(encoding='utf-8');first=raw.index('\n')+1
  raw=raw[:first]+'\n## 현재 채택 상태\n\n**미채택(사용자 2026-11-10: 변화가 약함). 바이블·시트·초상 모두 재사용 금지.** 기술 QA 기록과 원본은 역사 자료로 보존한다. 0183b 새 콘셉트는 ../concept2/에 있다.\n\n- Disposition: rejected-user-2026-11-10\n- Reuse allowed: false\n'+raw[first:]
  path.write_text(raw.rstrip()+'\n',encoding='utf-8')
 (OLD/'README.md').write_text('''# 0183 승급 그림 파일럿 — 미채택 / 재사용 금지

**미채택(사용자 2026-11-10: 변화가 약함).** 기존4형태의 바이블·시트·초상은 모두 재사용 금지다. 삭제하지 않고 원본·프롬프트·QA·출처를 보존한다. 과거 기술 QA success는 사용자 채택을 의미하지 않는다.

사용자: “이게 무슨 승급이야 좀 드라마틱하게 변해야지”. 기존 지시의 실루엣1~2개·원래 모습 대부분 유지라는 제한은 폐기됐다. 현재 외형 기준은 docs/design/v140/V140_PROMOTION_DESIGN.md 맨 위0183b 절이다.

새 작업은 **concept2/** 아래의 변화 강도2단계·3단계 시안8장뿐이다. 사용자 선택 전에는 애니메이션을 다시 만들거나 게임에 연결하지 않는다. 기존 run_v140_promotion_pilot.py를 실행해 미채택 자산을 다시 채택/등록해서는 안 된다.

## 0183 역사 기록

- 생성84회: 바이블4 + 애니 후보68 + 초상12. 과거 선택48줄/224프레임·시트8장·초상12장.
- 기계/오프라인 시각 QA는 통과했지만 외형의 승급 만족도에서 사용자 미채택.
- PNG167개·SOURCE.md4개·원본 SHA·알파·정확한 프롬프트는 보존.
- Runtime image path: N/A. 현 저장소 정책은 source-only를 지원하지 않으며 정책 PASS가 아니다.
- 기존 프로필 초안은 비활성·재사용 금지로 표시했다. source 밖 런타임 자산은 수정하지 않는다.

새 시안 비교: tmp/v140_promotion/concept2/REVIEW.md. 사용자 시안 선택 대기.
''',encoding='utf-8')

def selected(asset,tier):
 folder=SOURCE/f'{asset}_tier{tier}'
 passing=[load(p) for p in sorted(folder.glob('attempt*-qa.json')) if load(p)['pass_all']]
 return passing[-1] if passing else None

def review(tier):
 for species in ('spore_healer','bridge_troll'):
  board=Image.new('RGB',(960,720),'#262a30');d=ImageDraw.Draw(board)
  for i,(asset,r) in enumerate((a,r) for a,r in UNITS.items() if r['species']==species):
   report=selected(asset,tier);x=i*480;d.text((x+18,15),r['title']+f' · {tier}단계',font=font(24),fill='white')
   d.text((x+18,55),r['axis']+' / '+r['accent'],font=font(17),fill='#ddc59c')
   if report:
    im=Image.open(ROOT/report['source']).convert('RGBA');im=im.crop(im.getbbox());fit_paste(board,im,(x+15,95,450,600))
  board.save(OUT/f'{species}-tier{tier}-review.png')

def comparisons(choices):
 for species,name in [('spore_healer','모리'),('bridge_troll','벙벙')]:
  assets=[a for a,r in UNITS.items() if r['species']==species]
  basic=first_frame(live()[species]['directions']['SE'])
  old=[Image.open(OLD/a/'assembled'/f'{a}_sheet.png').convert('RGBA').crop((0,0,256,256)) for a in assets]
  ids=[f'{a}_tier{t}' for a in assets for t in (2,3)]
  tiles=[basic]+old+[Image.open(ROOT/choices[k]['assembled']).convert('RGBA') for k in ids]
  detail=[basic]+old+[Image.open(ROOT/choices[k]['source']).convert('RGBA') for k in ids]
  labels=['기본형 '+name,'0183 미채택 A','0183 미채택 B','A · 2단계','A · 3단계','B · 2단계','B · 3단계']
  board=Image.new('RGB',(960,810),'#262a30');d=ImageDraw.Draw(board)
  d.text((16,12),name+' 승급 변화 강도 선택 / 상단 상세·하단 동일 크기',font=font(22),fill='white')
  for i,(label_text,im) in enumerate(zip(labels,detail)):
   x=18+i*132;d.text((x+2,58),label_text,font=font(14),fill='#c8c0b5' if i in (1,2) else 'white')
   if i>=3:
    title=UNITS[assets[(i-3)//2]]['title'].replace(' '+name,'');d.text((x+2,83),title,font=font(12),fill='#edca7c')
   im=im.crop(im.getbbox());width,height=(76,140) if i in (1,2) else (124,250)
   fit_paste(board,im,(x+(128-width)//2,110+(250-height)//2,width,height))
  d.text((18,372),'128px 축소본 / 256칸 → 128칸, 동일 배율·접지선',font=font(17),fill='white')
  d.rectangle((14,565,946,711),fill='#e7e2d6')
  for i,tile in enumerate(tiles):
   x=18+i*132;fit_paste(board,tile,(x,408,128,128));fit_paste(board,silhouette(tile),(x,575,128,128))
  d.text((18,543),'검은 실루엣 / 위와 같은 순서·128px / alpha ≥128',font=font(14),fill='#edca7c')
  d.text((18,732),'2단계 = 과감 / 3단계 = 아주 과감. 어느 강도를 고를지 보는 시안이며 게임 연결·애니메이션 없음.',font=font(15),fill='white')
  d.text((18,760),'기존 0183 두 그림은 사용자 미채택·재사용 금지. 새 시안의 얼굴·모티프 외 복장과 장비는 전면 변신.',font=font(14),fill='#d5c3aa')
  board.save(OUT/f'{species}-concept-comparison.png')
 # Existing assets only; no generated or repainted character pixels.
 evolutions=load(ROOT/'data/evolution_rules.json');board=Image.new('RGB',(960,900),'#262a30');d=ImageDraw.Draw(board)
 for i,(asset,r) in enumerate(evolutions.items()):
  x=i%3*320;y=i//3*450;d.text((x+8,y+10),r['display_name'],font=font(19),fill='white')
  base=first_frame(live()[r['monster_id']]['directions']['SE']);raw=Image.open(ROOT/r['combat_sprite'].removeprefix('res://')).convert('RGBA')
  frame=raw.crop((0,0,round(raw.width/4),round(raw.height/4)));frame=frame.crop(frame.getbbox());frame.thumbnail((232,212),Image.Resampling.LANCZOS)
  evolved=Image.new('RGBA',(256,256));evolved.paste(frame,((256-frame.width)//2,232-frame.height))
  d.text((x+12,y+42),'기본형 → 승급 / 128px',font=font(15),fill='#edca7c')
  fit_paste(board,base,(x+12,y+75,128,128));fit_paste(board,evolved,(x+176,y+75,128,128))
  d.rectangle((x+6,y+225,x+314,y+367),fill='#e7e2d6');fit_paste(board,silhouette(base),(x+12,y+232,128,128));fit_paste(board,silhouette(evolved),(x+176,y+232,128,128))
  d.text((x+8,y+388),'기존 전투 시트 첫 칸 크롭·균등 배치',font=font(13),fill='white')
 board.save(OUT/'existing-six-before-after.png')

def finish():
 choices={};missing=[]
 profile_path=ROOT/'data/v140/unit_visual_profiles_new.draft.json';profiles=load(profile_path)
 for asset,r in UNITS.items():
  for tier in (2,3):
   key=f'{asset}_tier{tier}';folder=SOURCE/key;report=selected(asset,tier)
   if not report:missing.append(key)
   else:
    choices[key]=report
    profiles['concept_candidates'][key].update(source_image=report['source'],concept_cell=report['assembled'],geometry_qa='PASS',user_approval=False)
   images=sorted(folder.rglob('*.png'));prompts=[]
   for im in images:
    prompt=im.with_name(im.stem+'-prompt.txt')
    if 'assembled' in im.parts:
     prompt=im.with_suffix('.processing.txt');prompt.write_text('Derived concept cell only. Uniform Lanczos resize, translate to body foot232, alpha1..8 cleanup. No recolor, shape filter or background removal. See attempt QA and exact-prompts.json.\n',encoding='utf-8')
    prompts.append(prompt)
   destination,content,_=provenance.render(images,prompts,[],folder/'SOURCE.md','1.4.0','2026-11-10',
    '0183b concept only; user intensity selection pending. Native transparent GPT output preserved byte-for-byte, raw alpha and SHA recorded. '
    'Only uniform Lanczos resizing, cell placement with body foot232 and alpha1..8 cleanup are applied to derived cell PNG. Floating magic is intentionally allowed. '
    'No color correction, shape correction, local background removal, external generator or paid API. Exact prompts including whitespace are in exact-prompts.json. '
    'References: basic species bible/current sheets and existing six evolution assets; tier3 also references tier2. '
    'No animation, portrait production or runtime connection. Runtime image path N/A is truthful; current repository-policy does not support source-only provenance.',source_only=True)
   destination.write_text(content,encoding='utf-8')
 dump(profile_path,profiles)
 calls=load(SOURCE/'generation-calls.json');assert len(calls)<=30
 manifest=load(SOURCE/'manifest.json');manifest.update(status='partial' if missing else 'CONCEPTS_READY_USER_SELECTION_PENDING',chosen={k:v['source'] for k,v in choices.items()},missing=missing,actual_generation_count=len(calls));dump(SOURCE/'manifest.json',manifest)
 if not missing:comparisons(choices)
 metrics=[]
 for key,r in choices.items():
  asset=key.rsplit('_tier',1)[0];base=np.array(first_frame(live()[UNITS[asset]['species']]['directions']['SE']))[:,:,3]>=128;tile=np.array(Image.open(ROOT/r['assembled']))[:,:,3]>=128
  metrics.append(dict(id=key,alpha_min=r['alpha_min'],alpha_max=r['alpha_max'],opaque_area_ratio=r['opaque_area_ratio'],black_iou_with_base=float(np.logical_and(base,tile).sum()/np.logical_or(base,tile).sum()),tile_bbox=r['tile_bbox'],foot_delta=r['inspection']['frames'][0]['foot_delta'],edge_pixels=r['inspection']['frames'][0]['edge_pixels']))
 dump(SOURCE/'qa-summary.json',dict(status='partial' if missing else 'success',generation_count=len(calls),missing=missing,concepts=metrics,visual_review='PENDING_UNTIL_FINAL_COMPARISONS',runtime_connection=False,full_review='NOT_REQUESTED'))
 (OUT/'REVIEW.md').write_text('# 0183b — 사용자 시안 선택 대기\n\n- [모리: 기본/미채택/2·3단계](spore_healer-concept-comparison.png)\n- [벙벙: 기본/미채택/2·3단계](bridge_troll-concept-comparison.png)\n- [기존 승급6종 기준선](existing-six-before-after.png)\n\n2·3단계는 변화 강도 선택지이며 게임의 추가 승급 단계가 아닙니다. 현재 시안만 제작했고 애니메이션·게임 연결은 하지 않았습니다.\n',encoding='utf-8')
 print(json.dumps(dict(generation_count=len(calls),missing=missing,concepts=metrics),ensure_ascii=False))

def verify():
 manifest=load(SOURCE/'manifest.json');summary=load(SOURCE/'qa-summary.json');calls=load(SOURCE/'generation-calls.json')
 assert len(calls)<=30 and len(manifest['chosen'])==8 and not manifest['missing']
 image_owners={};originals=0
 for key,relative in manifest['chosen'].items():
  folder=SOURCE/key;doc=(folder/'SOURCE.md').read_text(encoding='utf-8')
  for text in ('Generation model: GPT internal image generation','Generated date: 2026-11-10','Target version: 1.4.0','Runtime image path: N/A'):assert text in doc
  for image in re.findall(r'^- Source image path: (.+)$',doc,re.M):image_owners[image]=image_owners.get(image,0)+1
  report=load((ROOT/relative).with_name(Path(relative).stem+'-qa.json'));assert report['pass_all']
  tile=Image.open(ROOT/report['assembled']);assert tile.size==(256,256) and report['inspection']['native_alpha']
  assert report['inspection']['frames'][0]['edge_pixels']==0 and report['opaque_area_ratio']>=1.10
  assert report['assembly']['body_foot_target']==232 and report['inspection']['frames'][0]['foot_delta']==0
  for file,prompt in load(folder/'exact-prompts.json').items():
   im=folder/file;record=next(c for c in calls if (ROOT/c['source']).resolve()==im.resolve());assert sha(im)==record['sha256'];originals+=1
   jpath=OUT/'jobs'/f"{record['asset']}-tier{record['tier']}-attempt{record['attempt']}.json";assert load(jpath)['prompt']==prompt
  for im in folder.rglob('*.png'):assert image_owners[im.relative_to(ROOT).as_posix()]==1
 assert originals==len(calls)
 rules=load(ROOT/'data/v140/evolution_rules_new.draft.json');assert len(rules)==32
 assert sum(v.get('appearance_status')=='REWRITE_REQUIRED_0183B' for v in rules.values())==28
 profiles=load(ROOT/'data/v140/unit_visual_profiles_new.draft.json')
 assert not profiles['reuse_allowed'] and len(profiles['concept_candidates'])==8
 assert all(not v['enabled'] and not v['runtime_connection'] and not v['reuse_allowed'] for v in profiles['profiles'].values())
 assert all(not v['enabled'] and not v['runtime_connection'] and 1.15<=v['scale_draft']<=1.30 and v['pivot']==[128,232] for v in profiles['concept_candidates'].values())
 for asset in UNITS:
  doc=(OLD/asset/'SOURCE.md').read_text(encoding='utf-8');assert '미채택(사용자 2026-11-10: 변화가 약함)' in doc and 'Reuse allowed: false' in doc
 for file in ('spore_healer-concept-comparison.png','bridge_troll-concept-comparison.png','existing-six-before-after.png'):
  assert max(Image.open(OUT/file).size)<=960
 assert (ROOT/'tmp/.gdignore').is_file()
 changed=subprocess.check_output(['git','diff','--name-only',START],cwd=ROOT,text=True).splitlines()
 changed+=subprocess.check_output(['git','ls-files','--others','--exclude-standard'],cwd=ROOT,text=True).splitlines()
 exact_allowed={'tools/run_v140_promotion_concept2.py','data/v140/evolution_rules_new.draft.json','data/v140/unit_visual_profiles_new.draft.json','docs/design/v140/V140_PROMOTION_DESIGN.md','docs/handoff/V140_PROMOTION_DESIGN_ART_PILOT_2026-11-10.md','assets/source/imagegen/v140_promotion/README.md'}
 for file in changed:
  assert file in exact_allowed or file.startswith('assets/source/imagegen/v140_promotion/concept2/') or (file.startswith('assets/source/imagegen/v140_promotion/') and file.endswith('/SOURCE.md')),file
 old_png_changes=[p for p in changed if p.endswith('.png') and not p.startswith('assets/source/imagegen/v140_promotion/concept2/')];assert not old_png_changes
 result=dict(status='PASS',concepts=8,generation_count=len(calls),images_mapped_once=len(image_owners),old_png_changes=old_png_changes,prohibited_changes=[],remaining28_marked=True,profiles_inactive=True,source_policy='UNSUPPORTED_SOURCE_ONLY',godot='NOT_RUN',full_review='NOT_REQUESTED')
 dump(SOURCE/'verification.json',result);print(json.dumps(result,ensure_ascii=False))

if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('mode',choices=['prepare','job','accept','update-design','review','finish','verify']);p.add_argument('--asset');p.add_argument('--tier',type=int);p.add_argument('--attempt',type=int,default=1);p.add_argument('--job');p.add_argument('--generated');args=p.parse_args()
 if args.mode=='prepare':prepare()
 elif args.mode=='job':print(json.dumps(job(args.asset,args.tier,args.attempt),ensure_ascii=False))
 elif args.mode=='accept':accept(args.job,args.generated)
 elif args.mode=='review':review(args.tier)
 elif args.mode=='finish':finish()
 elif args.mode=='verify':verify()
 else:update_design()
