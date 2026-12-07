"""0183g resumable source-only art batch. GPT calls are made by the worker, never this script."""
from pathlib import Path
import argparse,csv,json,subprocess,io,contextlib
from datetime import datetime,timezone
import numpy as np
from PIL import Image,ImageDraw
import run_v140_promotion_pilot2 as p

ROOT=p.ROOT;SOURCE=ROOT/'assets/source/imagegen/v140_promotion/batch1';OUT=ROOT/'tmp/v140_promotion/batch1'
START='045f3926d5db1d7bec94edc804b418fc5152d6d2';SPECIES=['kobold_scout','rat_union','crumpled_map','river_frog','glue_snail','under_bed_shadow','candle_wisp','curse_doll','mole_digger','hollow_armor']
TASK='0183g';BATCH_NAME='batch1';CALL_LIMIT=550;NEW_SPECIES_CUTOFF=540;HARD_LIMIT=600
PROFILE_PATH=ROOT/'data/v140/unit_visual_profiles_batch1.draft.json';ALLOWED_ADDITIONS=set()
dump,load,sha,font,fit=p.dump,p.load,p.sha,p.font,p.fit_paste
def dump(path,value):
 path=Path(path);path.parent.mkdir(parents=True,exist_ok=True);pending=path.with_name(path.name+'.writing')
 pending.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8',newline='\n');pending.replace(path)
p.dump=dump
# Accent changes are user-authorized; preserve concept geometry, original species color and face.
CONFIG=[
 ('kobold_scout_expedition_captain','초록갈색','남색·아이보리','556C43 263F66 E5D8B5 BD9B51 70513D 9CA9AF 353B39','Navy coat, ivory trim; gold limited to buttons/telescope.','flag1, map tube1, large buttons3, no fine embroidery','short forward telescope baton thrust','raise expedition flag; three existing buttons and telescope lens flare locally','coat',1),
 ('kobold_scout_thousand_tracks','초록갈색','보라·청록','566E46 685080 55AAA8 C6BFA5 75604A A8D4C8 353C46','Violet cloak and teal lanterns; no dominant gold.','lanterns2, close footprint marks3, one clasp','short close-body lantern pole jab','lanterns and three close footprint marks become intensely teal','cloak',1),
 ('rat_union_cheese_knights','회색·분홍 귀','은색·치즈 노랑','858B91 C4CCD0 D4B85F B78892 697E96 6B5949 343C46','Silver armor and muted cheese yellow, blue-gray tabards.','exactly3 rats,3 cheese shields,3 short fork spears,one pennant; huddle touching','all three make one synchronized short fork-lance poke','three shields and the single pennant glow together','armor',1),
 ('rat_union_grand_union','회색·치즈색','청록·황동','898B8C C9AA58 427D79 B790A0 8E754E D1D9BC 3B4847','Cheese cart, teal tabards and weathered brass; replace red trim with teal.','captain plus3 small rats on ONE cart,2 wheels,one crown and pennant','cart nudges forward a short distance; riders brace','two wheel runes blaze teal without extending outside cart','cart',1),
 ('crumpled_map_labyrinth_blueprint','따뜻한 지도 종이','청록·청동','CDBB90 378D89 8E784D E6DCC0 5B6C6F 98B7AC 494638','Warm parchment main; strong teal route and cloak lining, bronze compass.','one compass crown,2 scroll wings,3 close dotted route marks,one pointer','short compass-pointer thrust, scroll wings stay open','three teal route marks and compass core become much brighter','teal_routes',1),
 ('crumpled_map_paper_crane_flight','상아색 지도 종이','남보라·연보라','D8CFAE 716293 B19FC5 9C9275 EDE5C8 617380 41444E','Ivory parchment, indigo-violet folded wing lining and lavender glow; GOLD only tiny map print.','one large crane,2 small escorts held close above feet,one simple tail fold','short folded beak dip, wings remain broad','two escorts and wing-fold seals shine lavender-white','wing_lining',1),
 ('river_frog_pond_king','청록 피부','연분홍·연잎 초록','57978A 829754 CC9CA7 D4BD72 E0D4AE 4F685F 3A4C4D','Teal skin, green leaf cape, pink lotus; gold only crown edge.','crown3 points,one lotus scepter,3 large leaf panels','short lotus-scepter bump while staying planted','lotus scepter and crown lotus glow pink-white','cape',1),
 ('river_frog_monsoon_singer','청록 피부','하늘색·청보라','57998D 6C9FBF 8DA780 A79BC8 D9D9BD 526E85 374A51','Sky-blue rain robe with periwinkle raindrop glow.','one umbrella cap,one close cloud,2 tiny choir tadpoles,3 drops','short microphone-staff jab below umbrella','sing visibly with open mouth; three close raindrops and microphone glow blue-white','raincoat',1),
 ('glue_snail_castle_snail','연보라 몸·청동 껍질','석회색·청록','A391B5 89968F 9E8157 55A99F C9C8AF 62736A 41464B','Cool gray stone castle, bronze spiral base, teal crystal.','castle towers2,pennant1,crystals2,one apron, no tiny brick detail','short armored head push, castle remains upright','two fortress crystals blaze teal-white','castle',1),
 ('glue_snail_rainbow_trail','연보라 몸·청동 껍질','오팔·푸른 분홍','AD9ABA 80B6BA C498AF B59D70 D2D6C3 6D7D9A 49495C','Opal cyan and rose gems, subdued rainbow, no broad gold glow.','one spiral jewel shell,antenna lamps2,short contained slime ribbon3 colors','short head push with shell stable','two antenna lamps and opal spiral brighten; ribbon stays close above body foot','opal',1),
 ('under_bed_shadow_nightmare_captain','짙은 보라','자주·라일락','514164 8A648D B7A0CF 6D7891 D2C7BB 82724F 292E42','Plum blanket cloak, lavender star glow, minimal brass piping.','four rounded wing-arms,stars3,one pillow scepter,eyes2; cute no horror','short pillow-scepter tap with four rounded arms spread','three blanket stars and eye motifs flash lavender-white during peekaboo','blanket',1),
 ('under_bed_shadow_shadow_assassin','짙은 보라','은색·달빛 청색','4B405D 9DAFBF 617594 A6BBD3 6C577E C8CDD5 292D40','Silver armor and moon-blue blades, navy scarf.','two rounded daggers,one crescent crest,one broad scarf tail','short paired dagger thrust across chest, no overhead swing','dagger edges and back crescent blaze pale moon-blue','silver_armor',1),
 ('candle_wisp_chandelier','크림 촛농','황동·살구 불꽃','D9C9A0 B29A60 D19A6C E5D8B7 7E8D7D 7F694C 444B48','Muted brass, warm apricot flames; no red cloth.','four broad candle arms,one central flame,one short arch chain,3 gems','short whole-body forward chandelier bump','all four candles and central flame flare ivory-apricot while frame stays fixed','brass_frame',1),
 ('candle_wisp_blue_soulflame','크림 촛농','철색·청보라 불꽃','D7CEB4 7B8E9C 749DC6 9C8CC7 B9C4CD 53677C 353E50','Cool iron/silver, blue-violet soulflame, no gold trim.','one lantern helmet,one lance,two thick wax cape folds,3 close flame lobes','short lantern-lance thrust, keep helmet level','existing lantern spear and flame lobes intensify blue-white','iron_armor',1),
 ('curse_doll_curse_seamstress','베이지 인형','자주·붉은 실','C9B696 825E7F A65F73 B9A3B6 D8CDB7 7A7C86 463C50','Plum dress, cranberry red thread, silver needle/scissors.','one needle,one rounded toy scissors,one spool,thread loops2,buttons2','short sewing needle thrust with scissors held at waist','two contained red thread loops and button eyes glow pink-red-white','dress',1),
 ('curse_doll_plush_guardian','크림·자주 패치','청록·분홍 하트','D1C4AC 8E7D9E 6F9D98 C49BAE A9B6AF 77675C 4A4652','Cream/plum bear, teal shoulder patches, soft pink heart glow.','one bear,one doll in chest pouch,heart1,large mittens2,spools2','short padded mitten punch, doll remains in chest pouch','heart patch and two shoulder seams radiate soft pink-white','plum_patch',1),
 ('mole_digger_drill_foreman','갈색 털','철색·황록 작업등','8D7054 89989B B2B177 C8BA9A 5B6C70 C9D4B5 3E484A','Steel work armor and pale yellow-green mining lamp; sparks few amber.','one large drill,one gauntlet,one helmet lamp,one ore pack,sparks2','short forward drill thrust at waist height','helmet lamp and drill collar blaze yellow-green-white, only2 close sparks','steel_armor',1),
 ('mole_digger_tunnel_railway','갈색 털','청록·남색','8F7156 4D8B88 5F708B A4AFAD C3CFC0 756A55 37494D','Dark iron cart, navy work uniform, teal gem cargo glow.','one mole,one cart,wheels2,folded rails2,pickaxe1,gem cluster1','short cart bump with pickaxe held close','cargo gems and helmet lamp flare teal-white','teal_ore',1),
 ('hollow_armor_throne_paladin','은색 빈 갑옷','청남색·푸른 혼불','AEB8BE 596D92 79B9D0 B19D6B D1D4C8 6F7C84 343F50','Silver armor, navy royal cape instead of broad red, gold limited edging, blue soulfire.','one tall helmet crest,one tower shield,two broad pauldrons,cape1,blue core1','short upright tower-shield shove below helmet','chest core and shield seal blaze blue-white, cape stays broad','navy_cape',1),
 ('hollow_armor_ghost_swordmaster','짙은 은색 빈 갑옷','탁한 자주·붉은 혼불','87929D 825B77 B26C7D B7B9C0 596A79 D1C3C1 303A4B','Dark silver, muted plum banner cape, localized red soulfire only.','one greatsword,one crest,one broad torn banner tail,red core1, no loose scraps','short diagonal greatsword cut at chest height; sword never overhead','red chest soulcore and blade channel flare pink-red-white locally','plum_cape',1)
]
RULES=load(ROOT/'data/v140/evolution_rules_new.draft.json');UNITS={}
for ident,primary,accent,colors,override,simple,attack,skill,feature,index in CONFIG:
 d=RULES[ident];UNITS[ident]=dict(species=d['monster_id'],title=d['display_name'],size='LARGE' if d['monster_id']=='hollow_armor' or ident.endswith('plush_guardian') else 'SMALL',height=212 if d['monster_id']=='hollow_armor' or ident.endswith('plush_guardian') else 182,scale=d.get('scale_draft',1.23),palette=colors.split(),identity=d['prompt_direction']+' COLOR DIRECTION: '+override,inventory=[simple],simplify=simple,attack=attack,skill=skill,primary=primary,accent=accent,feature=feature,feature_index=index,group_bays=True)

def raw_concept(asset):return ROOT/load(ROOT/'assets/source/imagegen/v140_promotion/concept3/manifest.json')['chosen'][asset]
def masks(rgb,asset):
 r=UNITS[asset];pal=np.array([[int(h[i:i+2],16) for i in (0,2,4)] for h in r['palette']],float);dist=np.linalg.norm(rgb[:,:,None,:].astype(float)-pal[None,None,:,:],axis=3);nearest=np.argmin(dist,axis=2)
 # A feature's shadow can be closer to another palette entry than its own base
 # color. Use a fixed color neighborhood, as pilot2's broad material masks did.
 return {r['feature']:dist[:,:,r['feature_index']]<90}
p.SOURCE=SOURCE;p.OUT=OUT;p.UNITS=UNITS;p.GENERATION_LIMIT=548;p.raw_concept=raw_concept;p.feature_masks=masks

def prepare():
 SOURCE.mkdir(parents=True,exist_ok=True);OUT.mkdir(parents=True,exist_ok=True);assert (ROOT/'tmp/.gdignore').exists()
 if not (SOURCE/'manifest.json').exists():dump(SOURCE/'manifest.json',dict(task=TASK,start_sha=START,started_utc=datetime.now(timezone.utc).isoformat(),target_version='1.4.0',units=UNITS,generation_limit=CALL_LIMIT,row_retries=3,completed_species=[],runtime_connection=False))
 lines=[f'# {TASK} — {len(UNITS)}형태 색상·제작 기준','','첫 생성 전에 고정한 주색/보조색. 시안의 큰 형상과 종의 주조색을 유지하며 보조 의상/광원만 분리한다.','','| 형태 | 주색 | 보조색 | 단순화 |','|---|---|---|---|']
 for a,r in UNITS.items():lines.append(f"| {r['title']} | {r['primary']} | {r['accent']} | {r['simplify']} |")
 (SOURCE/'PALETTE_PLAN.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
 if not (SOURCE/'PROGRESS.md').exists():(SOURCE/'PROGRESS.md').write_text(f'# {TASK} 진행 기록\n\n한 종 완료마다 기록하고 영어 로컬 커밋한다. 총한도{CALL_LIMIT}회,{NEW_SPECIES_CUTOFF}분 이후 진행 종을 마무리한다.\n\n| 종 | 생성 횟수 | 거절 후보/재생성 | 최종 미달 | 남은 종 |\n|---|---:|---:|---:|---|\n',encoding='utf-8')
 for n in (2,4,6):
  g=Image.new('RGB',(960,360),'#29333c');d=ImageDraw.Draw(g);bay=960/n
  for i in range(n):d.rectangle((int((i+.30)*bay),int(316-bay*.55),int((i+.70)*bay),316),outline='#d1b078',width=2);d.text((int((i+.44)*bay),333),str(i+1),fill='white')
  g.save(OUT/f'gutter-{n}-compact.png')
 atlas=Image.open(ROOT/'assets/sprites/portraits/uiux_evolution/portraits_alpha_v131.png');atlas.thumbnail((960,750));atlas.save(OUT/'portrait-reference.png')
 for page in range((len(UNITS)+9)//10):
  board=Image.new('RGB',(960,960),'#29333c');d=ImageDraw.Draw(board)
  for i,(a,r) in enumerate(list(UNITS.items())[page*10:(page+1)*10]):
   q=load(raw_concept(a).with_name(raw_concept(a).stem+'-qa.json'));x=i%5*192;y=i//5*480;fit(board,Image.open(ROOT/q['assembled']),(x,y+30,192,350));d.text((x+4,y+390),r['title'],font=font(15),fill='white')
  board.save(OUT/f'approved-concepts-{page+1}.png')
 print(f'Prepared{len(UNITS)} units; native GPT-only; planned{len(UNITS)*16} calls; cap{CALL_LIMIT}.')

def job(asset,kind,direction='SE',slot='idle',attempt=1):
 r=UNITS[asset];folder=SOURCE/asset/(direction+'/'+slot if kind=='row' else kind);folder.mkdir(parents=True,exist_ok=True);dest=folder/f'attempt{attempt}.png';assert not dest.exists()
 style='0147 remake clean soft-painted modeled2D chibi, warm cute noble tone, restrained saturation, upper-left key light, cool ambient. NO white sticker outline or glowing perimeter around the entire unit. Natural material highlights are allowed, magic light only at existing local points. '
 identity='APPROVED BOLD TIER2 DESIGN: '+r['identity']+' Fixed production simplification: '+r['simplify']+'. '
 if kind=='bible':
  refs=[raw_concept(asset)];prompt='Use case: stylized-concept. ONE transparent RGBA CHARACTER BIBLE. Reference is approved concept, preserve its drastic promoted shape and all large equipment, never revert to base. '+identity+style+'EXACTLY THREE separated full-body equal-scale views in equal thirds: FRONT, SE FRONT3/4 toward bottomRIGHT, NE BACK3/4 toward upperRIGHT. REAR view must show back of helmet/hood/cape/vehicle, not second front face. Each party/vehicle is ONE complete unit per third. Below views:7 color swatches '+str(r['palette'])+' and concise English feature list, SIZE '+r['size']+'. Transparent margins, no background panel/paper/ground/shadow/checkerboard. All major shapes and local glow visible. Keep each entire view within central70% of its third.'
 elif kind=='row':
  b=p.selected(asset,'bible');assert b;refs=[ROOT/b['source'],OUT/f'gutter-{p.COUNTS[slot]}-compact.png',raw_concept(asset)]
  if direction=='NE':refs.insert(0,OUT/f'{asset}-NE-reference.png')
  idle=p.selected(asset,'row',direction,'idle')
  if slot!='idle' and idle:refs.append(ROOT/idle['source'])
  action=dict(idle='4 distinct subtle breathing poses, no bobbing, all major tops and bottom contacts level, less2% height variation',move='6 grounded walking/rolling/gliding phases appropriate to species. No bounce, under2% height variation, same scale',attack=r['attack']+'. 6 poses: F1/F2 preparation, F3 distinct strongest contact, F4/F5/F6 recover. Under8% height variation, no overhead swing',skill=r['skill']+'. 6 poses, preparation F1/F2, CLEARLY INTENSE LOCAL WHITE-CORED LIGHT at F3/F4 about3times brighter, recover F5/F6. No overall palette wash',hit='2 clearly different short grounded recoil poses, all equipment remains',death='4 sequential solid collapse poses: crouch,fall,slump,fully collapsed. Keep all major gear and entire group/vehicle in all4, no fading, disappearing, detached debris or explosion')[slot]
  camera='FRONT3/4 facing bottomRIGHT, face visible' if direction=='SE' else 'BACK3/4 facing upperRIGHT, AWAY from viewer, back surfaces visible; never both eyes or front chest. FIRST reference is exact rear bible crop'
  prompt=f'Use case: stylized-concept. ONE HORIZONTAL STRIP of EXACTLY {p.COUNTS[slot]} separated complete unit poses in equal-width bays, native transparent RGBA. '+identity+style+f'{direction}: {camera}. ACTION {slot}: {action}. '+f'Each bay contains exactly ONE complete promoted unit, even if unit has multiple rats or rider. Each unit stays compact and all of its companions remain in its own bay. '+ 'FIRST CALL PRODUCTION RULE: match COMPACT gutter guide, ZOOM FAR OUT. Entire figure INCLUDING all full-size equipment, companions, particles and glow is at most40% of its bay width and about15-18% of TOTAL canvas height. At least60% empty transparent width between complete silhouettes. Shared bottom-contact line88%canvas height. ALL raw figures are uniformly small; final assembly restores cell size. Never shrink only promotion gear. No bobbing or per-frame scaling. '+ 'Preserve major silhouette, equipment counts and local luminous points in EVERY frame including death. All particles close above body bottom and within10%bay width from owner. No broad haze, floor shadows, connected glows, trails across bays, drawn checkerboard, text, numbering, layout marks, panels, ground scenery or cropping. Native alpha0 empty pixels between and outside every pose. Hands touch held tools. True rear view throughout NE. '+ ('LAST reference is approved SAME-DIRECTION idle; lock its camera, body/gear proportions and simplified motifs. ' if idle and slot!='idle' else '')
  prompt+=' Material colors stay identical in ALL frames. Stronger skill light is limited to existing accent cores and compact halos, together UNDER10% of body area; never whitewash the body or costume. A rear-visible existing crest/tool tip may carry the same local magic light when the front lens is occluded. '
  if idle and slot!='idle':prompt+=' HELD-GEAR CONTINUITY: same hand and SAME CAMERA as the approved same-direction idle, never mirror the row or swap hands. F1 and final recovery must match idle tool placement/screen side; short action motion remains attached to that hand. '
  if direction=='NE' and r['species']=='candle_wisp':prompt+=' CANDLE NE HANDEDNESS LOCK: the approved NE bible and final NE idle hold the single staff/lance on SCREEN-LEFT of the body. Keep it SCREEN-LEFT, never mirror to screen-right. Match the rear wax cloak and lantern/chandelier orientation. '
  if direction=='NE' and r['species']=='curse_doll':prompt+=' NUBI NE HANDEDNESS LOCK: the approved NE bible holds the large needle or heart staff on SCREEN-LEFT of the body. Keep that tool SCREEN-LEFT, never mirror to screen-right. True rear view: back of hat, cape and spool pack; the front chest pouch may be normally occluded, never move the doll onto the back. '
  if direction=='NE' and asset=='mole_digger_drill_foreman':prompt+=' FOREMAN NE HANDEDNESS LOCK: rear bible has the huge drill arm on SCREEN-RIGHT and claw gauntlet on SCREEN-LEFT. Keep those sides, rear ore pack and navy cape visible, never mirror or swap arms. '
  if direction=='NE' and asset=='mole_digger_tunnel_railway':prompt+=' RAILWAY NE HANDEDNESS LOCK: rear bible holds pickaxe on SCREEN-LEFT, keep that side and rear navy cape/ore/rail pack visible. Do not mirror the mole/cart or move the pickaxe to screen-right. '
  if direction=='NE' and asset=='hollow_armor_throne_paladin':prompt+=' PALADIN NE HANDEDNESS LOCK: rear bible has tower shield SCREEN-LEFT and blue lantern mace SCREEN-RIGHT, keep these sides in every endpoint, no mirrored body or swapped hands. Back of helmet and broad navy cape face camera. '
  if direction=='NE' and asset=='hollow_armor_ghost_swordmaster':prompt+=' SWORDMASTER NE HANDEDNESS LOCK: rear bible shows back of helmet/plum cape, with greatsword blade projecting low toward SCREEN-RIGHT. Preserve that rear camera and two-handed attachment, blade returns to SCREEN-RIGHT, no mirroring or front face. '
  if slot in ('idle','move'):prompt+=' Highest crest/wingtip/roof/umbrella/antenna and lowest body contact stay on fixed horizontal lines, UNDER1% height variation. Large silhouette corners do not flap or tilt. Breathing/stride motion is confined to face, hands, inner folds, legs or wheels below the fixed top line; no per-frame body scale change. '
  if attempt>1:
   prev=p.selected(asset,'row',direction,slot,True);prompt+='Correct previous QA rejection without reducing promoted grandeur: '+str(prev.get('failures'))+'. Keep identical unit extent/gear color anchors, extra empty borders, ALL solid bodies separated by native alpha0. '
   human=[load(f).get('human_review_rejection') for f in folder.glob('attempt*-qa.json')];prompt+=' Keep ALL prior human corrections: '+'; '.join(h for h in human if h)+'. '
   if not prev.get('native_alpha'):prompt+=' NATIVE ALPHA REJECTION: actual previous PNG failed transparency inspection. Use genuine native RGBA alpha0 empty background/gutters, solid opaque characters. NO opaque gray/black/white canvas, background wash, drawn checkerboard or globally translucent body. Transparent output is mandatory; do not simulate transparency. '
   if any(f.get('height_check')=='REVIEW' for f in prev.get('frames',[])):prompt+=' HEIGHT REJECTION: lock the highest crown/wingtip/antenna and the lowest body contact to EXACTLY identical horizontal lines in every idle/move frame. No flapping wings, roof tilt, crest sway, bobbing, breathing scale or stretched folds. Hold all large silhouette corners still; breathing is tiny face/hand/inner-cloth motion only. Under1% height variation; keep full promoted shapes. '
   if any('boundary' in f.lower() or 'exceeds' in f.lower() for f in prev.get('failures',[])):prompt+=' Outer10% border of the ENTIRE raw canvas must be completely alpha0, not just visually empty. No speck, shadow, haze, cropping, guide line or ornament touches any canvas edge. Whole complete figures uniformly smaller; all gear stays full-proportion. '
   if any('color' in f for f in prev.get('failures',[])):prompt+=' COLOR REJECTION: all skin, coat, cape and armor materials must retain IDENTICAL base colors in EVERY frame. Brightness changes ONLY inside tiny existing lamp/lens/button/eye/glow accents, together UNDER10% of solid body area. No gold/white recoloring of body, no faded body or exposure bloom. F3/F4 accent cores brighter, compact halo no larger than the head; surrounding cloth remains dark. '
   if any('Connected' in f or 'Detached' in f or 'ambiguous' in f for f in prev.get('failures',[])):prompt+=' ISOLATION REJECTION: zoom the WHOLE complete unit farther out to central25% of each bay, at least75% empty transparent bay width. Existing full-size gear stays proportional. Light only inside existing runes/flag-tip/crystal core; no detached sparks, dotted trails, connecting haze, white outline or glow film. ALL space beyond the compact equipment envelope must be native alpha0. Bright skill is visible core intensity, not larger effect radius. '
 else:
  assert kind.startswith('portrait_');b=p.selected(asset,'bible');assert b;refs=[ROOT/b['source'],OUT/'portrait-reference.png',raw_concept(asset)];state=kind.split('_',1)[1]
  expression=dict(base='calm expert confidence',victory='proud joyful warm smile',wounded='clearly exhausted but brave: drooping half-closed eyelids, worried inner brows, small closed downturned mouth, slightly hunched shoulders, small clean cloth bandage; no smile, no happy open mouth, no blood')[state]
  prompt='Use case: stylized-concept. ONE square native transparent UI PORTRAIT. Reference1 production bible identity,reference2 existing promotion atlas framing only,reference3 approved bold concept. '+identity+style+'Centered FRONT3/4 BUST, same head scale and crop as existing promotion portraits; '+expression+'. Show face(s) and signature major promoted equipment/glow. For party show the compact squad faces; for vehicle/bear show rider and signature front. Bottom torso naturally cropped, transparent margin at top/sides. No full-body feet, frame, text, background, scenery, shadows or checkerboard. Final512x512.'
 if kind.startswith('portrait_'):prompt+=' TIGHT UI CROP OVERRIDE: group heads and signature headgear occupy most of the square, shoulders fill the lower area. NOT a miniature full-body sprite or character sheet. Lower torso, vehicle wheels, legs and bear feet MUST be outside the crop. For a vehicle party, show captain/companion HEADS and upper cart rim only. Face readability takes priority over fitting an entire flag, tool or vehicle. '
 if kind.startswith('portrait_') and r['species']=='crumpled_map':prompt+=' MAP IDENTITY OVERRIDE: the face is drawn on the EXISTING PARCHMENT TORSO, exactly as bible. Crop around that map face and upper folds/compass. NO new separate human head, bird head, flesh, human neck or additional eyes on the origami crest. '
 if r['species']=='mole_digger':prompt+=' MOLE PALETTE LOCK: original warm brown fur/goggles remain, but ALL broad capes and cloth are NAVY BLUE, no red fabric. Dominant armor/cart metal is cool dark IRON and SILVER, gold only tiny edging. Foreman light is pale yellow-green; railway ore/lantern light is TEAL. Preserve original full-size drill/cart geometry; this is a material accent change, never a smaller promotion. NO whole-body white sticker halo; emitters only local. '
 if r['species']=='hollow_armor':
  cloth='NAVY BLUE' if asset.endswith('throne_paladin') else 'MUTED PLUM PURPLE'
  prompt+=' EMPTY ARMOR PALETTE/IDENTITY LOCK: broad cape and cloth must be '+cloth+', not red cloth. Metal dominates in silver/steel, gold only limited edging. Red is allowed only in crest plume or tiny soulflame accents. Absolutely NO flesh, human face, eyeballs, teeth or mouth inside helmet: it is an empty enchanted suit with luminous slit/apertures. No whole-body white outline/haze. '
  if kind.startswith('portrait_'):prompt+=' HELMET EXPRESSION OVERRIDE: express emotion ONLY through helmet tilt, shoulders, slit/core light. Neutral upright; victory raised proud helmet and stronger core; wounded lowered helmet, slumped shoulders, weaker but still visible soulglow and small bandage on outer metal. Do NOT obey any human eyelid/mouth instruction: no human facial features. Tight armored shoulder/helmet bust, no legs. '
 if kind!='row' and attempt>1:
  prev=p.selected(asset,kind,direction,slot,True);prompt+=' Previous rejection to correct: '+str(prev.get('failures'))+'. Preserve all approved identity features while fixing this composition issue. '
 dest.with_name(dest.stem+'-prompt.txt').write_text(prompt.rstrip()+'\n',encoding='utf-8',newline='\n');jp=OUT/'jobs'/f'{asset}-{kind}-{direction}-{slot}-{attempt}.json';j=dict(asset=asset,kind=kind,direction=direction,slot=slot,attempt=attempt,destination=str(dest),prompt=prompt,referenced_image_paths=[str(x) for x in refs],job_path=str(jp));dump(jp,j);return j

def bible_reference(asset):
 b=p.selected(asset,'bible');im=Image.open(ROOT/b['source']);box=[int(im.width*2/3),0,im.width,int(im.height*.84)];im.crop(box).save(OUT/f'{asset}-NE-reference.png');dump(SOURCE/asset/'bible-crop.json',dict(source=b['source'],bbox=box,operation='exact right-third crop; group-safe, no repaint'))

def accept(job_path,generated):
 j=load(Path(job_path));receipt=SOURCE/'receipts'/(Path(job_path).stem+'.json');dump(receipt,dict(job=j,generated_path=generated,status='RETURNED_PENDING_QA'))
 dest=Path(j['destination']);report=dest.with_name(dest.stem+'-qa.json')
 if not report.exists():p.accept(job_path,generated)
 else:assert sha(dest)==sha(Path(generated))
 # Repair interrupted QA->prompt-index->call-index writes idempotently.
 rec=load(report);key=dest.relative_to(SOURCE/j['asset']).as_posix();exact=SOURCE/j['asset']/'exact-prompts.json';prompts=load(exact) if exact.exists() else {}
 if key in prompts:assert prompts[key]==j['prompt']
 else:prompts[key]=j['prompt'];dump(exact,prompts)
 calls_path=SOURCE/'generation-calls.json';calls=load(calls_path) if calls_path.exists() else [];matches=[c for c in calls if c['source']==rec['source']]
 if matches:assert len(matches)==1 and matches[0]['sha256']==rec['sha256']
 else:calls.append(rec);assert len(calls)<=p.GENERATION_LIMIT;dump(calls_path,calls)
 dump(receipt,dict(job=j,generated_path=generated,status='RECORDED',source_sha256=sha(dest)))

def recover_receipts():
 for path in (SOURCE/'receipts').glob('*.json'):
  receipt=load(path)
  if receipt['status']=='RECORDED':continue
  j=receipt['job'];job_path=Path(j['job_path']);assert Path(j['destination']).is_relative_to(SOURCE)
  if not job_path.exists():dump(job_path,j)
  with contextlib.redirect_stdout(io.StringIO()):accept(job_path,receipt['generated_path'])

STAGES=dict(bible=[('bible','SE','idle')],idle=[('row',d,'idle') for d in ('SE','NE')],combat=[('row',d,s) for s in ('attack','skill') for d in ('SE','NE')],rest=[('row',d,s) for s in ('move','hit','death') for d in ('SE','NE')]+[(f'portrait_{s}','SE','idle') for s in ('base','victory','wounded')])
def next_jobs(species,stage):
 recover_receipts();result=[];manifest=load(SOURCE/'manifest.json');calls=load(SOURCE/'generation-calls.json') if (SOURCE/'generation-calls.json').exists() else []
 elapsed=(datetime.now(timezone.utc)-datetime.fromisoformat(manifest['started_utc'])).total_seconds()/60
 if elapsed>=HARD_LIMIT:raise ValueError(f'{HARD_LIMIT} minute hard limit; preserve completed work and report partial')
 if elapsed>=NEW_SPECIES_CUTOFF and stage=='bible' and not any(c['asset'].startswith(species+'_') for c in calls):raise ValueError(f'{NEW_SPECIES_CUTOFF} minute boundary: do not start a new species')
 for asset,r in UNITS.items():
  if r['species']!=species:continue
  for kind,direction,slot in STAGES[stage]:
   if kind!='bible' and not p.selected(asset,'bible'):continue
   if p.selected(asset,kind,direction,slot):continue
   folder=SOURCE/asset/(direction+'/'+slot if kind=='row' else kind);records=list(folder.glob('attempt*-qa.json'));attempt=len(records)+1
   if attempt<=4:result.append(job(asset,kind,direction,slot,attempt))
 remaining=max(0,CALL_LIMIT-manifest.get('interrupted_before_output',0)-len(calls))
 print(json.dumps(result[:remaining],ensure_ascii=False))

def review(species,stage):
 assets=[a for a,r in UNITS.items() if r['species']==species];tiles=[]
 for a in assets:
  if stage=='bible':
   rec=p.selected(a,'bible')
   if rec:bible_reference(a);tiles.append((UNITS[a]['title'],Image.open(ROOT/rec['source'])))
  else:
   for kind,d,s in STAGES[stage]:
    rec=p.selected(a,kind,d,s)
    if rec:
     im=Image.open(ROOT/rec.get('assembled',rec['source']));tiles.append((UNITS[a]['title']+' '+d+' '+s+' '+kind,im))
 h=180 if stage!='bible' else 420;board=Image.new('RGB',(960,min(960,h*len(tiles))),'#29333c');draw=ImageDraw.Draw(board)
 # Multiple pages keep every raw frame visible and each preview <=960.
 pages=[];per=max(1,960//h)
 for page in range((len(tiles)+per-1)//per):
  subset=tiles[page*per:(page+1)*per];board=Image.new('RGB',(960,h*len(subset)),'#29333c');draw=ImageDraw.Draw(board)
  for row,(title,im) in enumerate(subset):draw.text((8,row*h+4),title,font=font(17),fill='white');fit(board,im,(0,row*h+30,960,h-30))
  path=OUT/f'{species}-{stage}-review-{page+1}.png';board.save(path);pages.append(str(path))
 print(json.dumps(pages))

def reject(asset,kind,direction,slot,reason):
 rec=p.selected(asset,kind,direction,slot);assert rec;rec.update(pass_all=False,human_review_rejection=reason);rec['failures'].append(reason);raw=ROOT/rec['source'];dump(raw.with_name(raw.stem+'-qa.json'),rec);calls=load(SOURCE/'generation-calls.json');calls=[rec if c['source']==rec['source'] else c for c in calls];dump(SOURCE/'generation-calls.json',calls)

def mark_review(species,stage,notes):
 path=SOURCE/'visual-review.json';history=load(path) if path.exists() else []
 sources=[]
 for a,r in UNITS.items():
  if r['species']!=species:continue
  for kind,d,s in STAGES[stage]:
   rec=p.selected(a,kind,d,s)
   if rec:sources.append(dict(source=rec['source'],sha256=rec['sha256'],attempt=rec['attempt']))
 previews=[dict(path=f.relative_to(ROOT).as_posix(),sha256=sha(f),size=list(Image.open(f).size)) for f in sorted(OUT.glob(f'{species}-{stage}-review-*.png'))]
 history.append(dict(species=species,stage=stage,status='TARGETED_VISUAL_PASS_USER_CONFIRMATION_PENDING',notes=notes,sources=sources,previews=previews,utc=datetime.now(timezone.utc).isoformat()));dump(path,history)

def finish(species):
 profiles=load(PROFILE_PATH)['profiles'] if PROFILE_PATH.exists() else {};live=load(ROOT/'data/unit_visual_profiles.json')['redraw_profiles'];calls=load(SOURCE/'generation-calls.json')
 for asset,r in UNITS.items():
  if r['species']!=species:continue
  folder=SOURCE/asset;assembled=folder/'assembled';assembled.mkdir(parents=True,exist_ok=True);directions={};audit=[]
  for direction in ('SE','NE'):
   sheet=Image.new('RGBA',(1536,1536));animations={}
   for row,(slot,n) in enumerate(p.COUNTS.items()):
    rec=p.selected(asset,'row',direction,slot)
    if not rec:continue
    rp=load((ROOT/rec['source']).with_name(Path(rec['source']).stem+'-profile.json'));strip=Image.open(ROOT/rec['assembled']);sheet.paste(strip,(0,row*256));spec=rp['animations'][slot].copy();spec['frames']=[row*6+i for i in range(n)];animations[slot]=spec;audit.append(rec)
    dest=OUT/'rows'/asset/direction/f'{slot}-review.png';dest.parent.mkdir(parents=True,exist_ok=True);p.qa.contact_sheet(strip,rp,dest)
   dest=assembled/f'{asset}-{direction}-sheet.png';sheet.save(dest,optimize=True);profile=dict(sheet=dest.relative_to(ROOT).as_posix(),grid=dict(columns=6,rows=6,cell_size=[256,256]),pivot=[128,232],animations=animations,palette=[[int(c[j:j+2],16) for j in (0,2,4)] for c in r['palette']],body_height=r['height'],native_facing_right=True);directions[direction]=profile;dump(assembled/f'{direction}-profile.json',profile);dump(assembled/f'{direction}-qa.json',p.qa.inspect(sheet,profile))
   if animations:p.qa.contact_sheet(sheet,profile,OUT/f'{asset}-{direction}-review.png')
  portraits={s:rec['assembled'] for s in ('base','victory','wounded') if (rec:=p.selected(asset,'portrait_'+s))};bible=p.selected(asset,'bible');base=live[species]
  profiles[asset]=dict(id=asset,monster_id=species,display_name=r['title'],enabled=False,runtime_connection=False,scale_draft=r['scale'],size_class=r['size'],directions=directions,portraits=portraits,bible=bible['source'] if bible else None,reference_concept=raw_concept(asset).relative_to(ROOT).as_posix(),simplifications=r['simplify'],**{k:base[k] for k in ('display_height','hp_offset','name_offset','base_name_offset')})
  dump(folder/'assembly-audit.json',dict(selected_rows=[dict(direction=c['direction'],slot=c['slot'],source=c['source'],attempt=c['attempt'],transforms=c['transforms']) for c in audit],simplifications=r['simplify'],algorithm='0183d whole-island-owner-v2; bay-group seeds for party/vehicle, same thresholds and common-row scale'))
  images=sorted(folder.rglob('*.png'));prompts=[]
  for im in images:
   if 'assembled' in im.parts:pr=im.with_suffix('.processing.txt');pr.write_text('Derived: whole alpha-island ownership; grouped same-bay solid seeds for party/vehicle; ONE uniform row scale, Lanczos placement foot232, alpha1..8 cleanup. No recolor, shape filter, local background removal. See assembly-audit and exact-prompts.\n',encoding='utf-8')
   else:pr=im.with_name(im.stem+'-prompt.txt')
   prompts.append(pr)
  dates=[c['generated_date'] for c in calls if c['asset']==asset]
  dest,content,_=p.provenance.render(images,prompts,[],folder/'SOURCE.md','1.4.0',dates[0],TASK+' '+BATCH_NAME+'. GPT internal native transparency requested on every call. Originals byte-preserved, including rejected sources. No runtime assets. Same 0183d QA thresholds, group-aware alpha ownership, common-row uniform resize/placement, only alpha1..8 cleanup. Equipment color proxies require human confirmation. Simplification: '+r['simplify'],source_only=True);dest.write_text(content,encoding='utf-8')
 dump(PROFILE_PATH,dict(target_version='1.4.0',runtime_connection=False,status='DRAFT_USER_REVIEW_PENDING',profiles=profiles));p.retention(profiles);comparisons(profiles);summarize()

def summarize():
 calls=load(SOURCE/'generation-calls.json') if (SOURCE/'generation-calls.json').exists() else [];rows=[];units={};missing=[];history=load(SOURCE/'visual-review.json') if (SOURCE/'visual-review.json').exists() else [];reviewed={(h['stage'],s['source'],s['sha256']) for h in history if h['status']=='TARGETED_VISUAL_PASS_USER_CONFIRMATION_PENDING' for s in h['sources']}
 for a,r in UNITS.items():
  selected=[];miss=[]
  for stage,items in STAGES.items():
   for kind,d,s in items:
    rec=p.selected(a,kind,d,s)
    if rec:
     selected.append(rec)
     if kind=='row':rows.append(rec)
     if (stage,rec['source'],rec['sha256']) not in reviewed:miss.append('visual_review/'+kind+'/'+d+'/'+s)
    else:miss.append(kind+'/'+d+'/'+s)
  c=[v for v in calls if v['asset']==a];frames=sum(p.COUNTS[v['slot']] for v in selected if v['kind']=='row');units[a]=dict(title=r['title'],species=r['species'],status='PASS' if not miss else 'PARTIAL',frames=frames,rows=sum(v['kind']=='row' for v in selected),generation_count=len(c),rejected=sum(not v['pass_all'] for v in c),retries=sum(v['attempt']>1 for v in c),missing=miss);missing.extend(a+'/'+m for m in miss)
 first=[v for v in calls if v['kind']=='row' and v['attempt']==1];summary=dict(task=TASK,status='success' if not missing else 'partial',generation_count=len(calls),first_row_candidates=len(first),first_row_failures=sum(not v['pass_all'] for v in first),first_row_failure_rate=sum(not v['pass_all'] for v in first)/max(1,len(first)),selected_rows=len(rows),selected_frames=sum(p.COUNTS[v['slot']] for v in rows),units=units,missing=missing,runtime_connection=False)
 dump(SOURCE/'qa-summary.json',summary)
 with (SOURCE/'consistency-metrics.csv').open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.writer(f);w.writerow(['asset','direction','slot','attempt','area_spread','area_cv','mean_rgb_delta','equipment_centroid_px'])
  for r in rows:
   c=r['consistency'];w.writerow([r['asset'],r['direction'],r['slot'],r['attempt'],c['area_spread_fraction'],c['area_cv'],c['max_pairwise_mean_rgb_distance'],max((v['max_centroid_shift_px'] for v in c['equipment_proxies'].values()),default=0)])
 return summary

def comparisons(profiles):
 for species in SPECIES:
  ids=[a for a,r in UNITS.items() if r['species']==species]
  if not all(a in profiles for a in ids):continue
  board=Image.new('RGB',(960,720),'#29333c');d=ImageDraw.Draw(board)
  for i,a in enumerate(ids):
   y=i*350;d.text((12,y+10),UNITS[a]['title']+' · 시안 → SE 대기',font=font(21),fill='white');q=load(raw_concept(a).with_name(raw_concept(a).stem+'-qa.json'));fit(board,Image.open(ROOT/q['assembled']),(60,y+45,280,280));fit(board,Image.open(ROOT/profiles[a]['directions']['SE']['sheet']).crop((0,0,256,256)),(560,y+45,280,280))
  board.save(OUT/f'{species}-concept-vs-idle.png');board=Image.new('RGB',(960,820),'#29333c');d=ImageDraw.Draw(board)
  for side,a in enumerate(ids):
   sheet=Image.open(ROOT/profiles[a]['directions']['SE']['sheet']);d.text((side*480+8,8),UNITS[a]['title'],font=font(19),fill='white')
   for row,(slot,n) in enumerate(p.COUNTS.items()):
    y=45+row*125;d.text((side*480+8,y),dict(idle='대기',move='이동',attack='공격',skill='스킬',hit='피격',death='사망')[slot],font=font(15),fill='#dfbf8a')
    for i in range(n):fit(board,sheet.crop((i*256,row*256,(i+1)*256,(row+1)*256)),(side*480+i*80,y+20,80,95))
  board.save(OUT/f'{species}-SE-animations.png')
 ids=list(profiles)
 for page in range((len(ids)+9)//10):
  board=Image.new('RGB',(960,600),'#29333c');d=ImageDraw.Draw(board)
  for i,a in enumerate(ids[page*10:(page+1)*10]):
   x=i%5*192;y=i//5*300;tile=Image.open(ROOT/profiles[a]['directions']['SE']['sheet']).crop((0,0,256,256)).resize((128,128),Image.Resampling.LANCZOS);board.paste(tile,(x+32,y+25),tile);d.text((x+4,y+175),UNITS[a]['title'],font=font(15),fill='white')
  board.save(OUT/f'overview-{page+1}.png')
 for page in range((len(ids)+6)//7):
  subset=ids[page*7:(page+1)*7];board=Image.new('RGB',(960,126*len(subset)),'#29333c');d=ImageDraw.Draw(board)
  for row,a in enumerate(subset):
   for col,state in enumerate(('base','victory','wounded')):
    x=col*320;y=row*126;d.text((x+4,y+3),UNITS[a]['title']+' '+dict(base='기본',victory='승리',wounded='부상')[state],font=font(13),fill='white')
    if state in profiles[a]['portraits']:fit(board,Image.open(ROOT/profiles[a]['portraits'][state]),(x+107,y+23,106,100))
  board.save(OUT/f'portraits-{page+1}.png')
 lines=[f'# {TASK} 비교 안내','','모든 프로필은 비활성 초안이며 사용자 채택/런타임 연결 전이다.\n']
 for s in SPECIES:
  if (OUT/f'{s}-concept-vs-idle.png').exists():lines.append(f'- {s}: [시안/대기]({s}-concept-vs-idle.png) · [SE 전체 줄]({s}-SE-animations.png)')
 for f in sorted(OUT.glob('overview-*.png'))+sorted(OUT.glob('portraits-*.png')):lines.append(f'- [{f.stem}]({f.name})')
 (OUT/'REVIEW.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')

def progress(species):
 s=summarize();m=load(SOURCE/'manifest.json');assert species not in m['completed_species'];m['completed_species'].append(species);dump(SOURCE/'manifest.json',m);u=[v for v in s['units'].values() if v['species']==species];remaining=[v for v in SPECIES if v not in m['completed_species']]
 with (SOURCE/'PROGRESS.md').open('a',encoding='utf-8') as f:f.write(f"| {species} | {sum(v['generation_count'] for v in u)} | {sum(v['rejected'] for v in u)}/{sum(v['retries'] for v in u)} | {sum(len(v['missing']) for v in u)} | {', '.join(remaining) or '없음'} |\n")
 print(json.dumps(dict(species=species,units=u,remaining=remaining),ensure_ascii=False))

def verify():
 s=summarize();calls=load(SOURCE/'generation-calls.json');assert len(calls)+load(SOURCE/'manifest.json').get('interrupted_before_output',0)<=CALL_LIMIT;owners={};profiles=load(PROFILE_PATH)['profiles'];assembly_missing=[a+'/profile' for a in UNITS if a not in profiles]
 for c in calls:
  raw=ROOT/c['source'];assert sha(raw)==c['sha256'];assert c['attempt']<=4;assert c['source'] not in owners;owners[c['source']]=1
  prompts=load(SOURCE/c['asset']/'exact-prompts.json');assert raw.with_name(raw.stem+'-prompt.txt').read_text(encoding='utf-8').rstrip()==prompts[raw.relative_to(SOURCE/c['asset']).as_posix()].rstrip()
 for a,profile in profiles.items():
  assert not profile['enabled'] and not profile['runtime_connection'];text=(SOURCE/a/'SOURCE.md').read_text(encoding='utf-8')
  assert set(profile['directions'])=={'SE','NE'}
  for field in ('Generation model: GPT internal image generation','Target version: 1.4.0','Runtime image path: N/A'):assert field in text
  import re
  mapped=re.findall(r'^- Source image path: (.+)$',text,re.M);assert len(mapped)==len(set(mapped))
  assert set(mapped)=={im.relative_to(ROOT).as_posix() for im in (SOURCE/a).rglob('*.png')}
  for direction,entry in profile['directions'].items():
   assert entry['grid']==dict(columns=6,rows=6,cell_size=[256,256]) and entry['pivot']==[128,232]
   for row,(slot,n) in enumerate(p.COUNTS.items()):
    if not p.selected(a,'row',direction,slot):continue
    assert slot in entry['animations'] and entry['animations'][slot]['frames']==[row*6+i for i in range(n)]
    if slot=='attack':assert entry['animations'][slot]['strike_frame']==2 and entry['animations'][slot]['frame_seconds']==[.08,.08,.06,.06,.06,.08]
   q=p.qa.inspect(Image.open(ROOT/entry['sheet']),entry)
   for f in q['frames']:assert f['foot_check']=='PASS' and f['height_check']!='REVIEW' and f['edge_pixels']==0 and f['fringe_noise_pixels']==0 and f['palette_distance']<=75
  for state in ('base','victory','wounded'):
   if p.selected(a,'portrait_'+state):assert state in profile['portraits']
  for path in profile['portraits'].values():assert Image.open(ROOT/path).size==(512,512)
 for species in SPECIES:
  if not all(a in profiles for a,r in UNITS.items() if r['species']==species):continue
  for suffix in ('concept-vs-idle','SE-animations'):
   if not (OUT/f'{species}-{suffix}.png').exists():assembly_missing.append('comparison/'+species+'/'+suffix)
 for prefix,count in [('overview',(len(profiles)+9)//10),('portraits',(len(profiles)+6)//7)]:
  for page in range(1,count+1):
   if not (OUT/f'{prefix}-{page}.png').exists():assembly_missing.append(f'comparison/{prefix}-{page}')
 if not (OUT/'REVIEW.md').exists():assembly_missing.append('comparison/REVIEW.md')
 for im in OUT.glob('*.png'):assert max(Image.open(im).size)<=960
 changed=subprocess.check_output(['git','diff','--name-only',START],cwd=ROOT,text=True).splitlines()+subprocess.check_output(['git','ls-files','--others','--exclude-standard'],cwd=ROOT,text=True).splitlines()
 allowed={'tools/run_v140_promotion_pilot2.py','tools/run_v140_promotion_batch1.py','tools/test_v140_promotion_batch1.py',PROFILE_PATH.relative_to(ROOT).as_posix(),'assets/source/imagegen/v140_promotion/README.md','docs/handoff/V140_PROMOTION_DESIGN_ART_PILOT_2026-11-10.md'}|ALLOWED_ADDITIONS
 assert all(v in allowed or v.startswith(SOURCE.relative_to(ROOT).as_posix()+'/') for v in changed),changed
 missing=s['missing']+assembly_missing;result=dict(status='PASS' if not missing else 'PARTIAL',generation_count=len(calls),profiles=len(profiles),frames=s['selected_frames'],missing=missing,godot='NOT_RUN',full_review='NOT_REQUESTED',source_policy='UNSUPPORTED_SOURCE_ONLY');dump(SOURCE/'verification.json',result);print(json.dumps({**{k:v for k,v in result.items() if k!='missing'},'missing_count':len(missing)},ensure_ascii=False))

if __name__=='__main__':
 parser=argparse.ArgumentParser();parser.add_argument('mode',choices=['prepare','next','accept','review','mark','reject','finish','progress','verify']);parser.add_argument('--species');parser.add_argument('--stage');parser.add_argument('--asset');parser.add_argument('--kind',default='row');parser.add_argument('--direction',default='SE');parser.add_argument('--slot',default='idle');parser.add_argument('--reason');parser.add_argument('--job');parser.add_argument('--generated');a=parser.parse_args()
 if a.mode=='prepare':prepare()
 elif a.mode=='next':next_jobs(a.species,a.stage)
 elif a.mode=='accept':accept(a.job,a.generated)
 elif a.mode=='review':review(a.species,a.stage)
 elif a.mode=='mark':mark_review(a.species,a.stage,a.reason)
 elif a.mode=='reject':reject(a.asset,a.kind,a.direction,a.slot,a.reason)
 elif a.mode=='finish':finish(a.species)
 elif a.mode=='progress':progress(a.species)
 else:verify()
