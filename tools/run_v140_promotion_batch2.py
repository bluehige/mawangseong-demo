"""0183f: configure the batch1 pipeline for eight source-only forms; no generator calls."""
import argparse,json,subprocess
from datetime import datetime,timezone
from PIL import Image,ImageDraw
import run_v140_promotion_batch1 as b

ROOT=b.ROOT;SOURCE=ROOT/'assets/source/imagegen/v140_promotion/batch2';OUT=ROOT/'tmp/v140_promotion/batch2'
START='893d847c76ac45c96e5486912a1427146961fb70'
SPECIES=['stone_sentinel','war_drummer','moon_tracker','mimic_porter']
CONFIG=[
 ('stone_sentinel_wall_colossus','먹빛 돌','이끼 초록·호박 핵','747D79 5D7F61 CFA65C B9C0B5 4C5C58 8D8070 303D3F','Charcoal/silver stone, deep moss green vines, one local amber core; no gold armor.','one crenellated crown,2 battlement shoulders,one square tower torso,one amber core,one large battlement lantern staff,2 broad vine strands','short battlement-staff shove below crown, same hand and full tower shoulders','existing chest core and one rear keystone glow amber-white','castle_stone',0),
 ('stone_sentinel_rolling_boulder','푸른 먹빛 돌','구리 주황 균열·냉회색','777F91 D58258 474F60 B1B4C0 8C8278 C8BBA8 303B4D','Cool blue-gray round stone plates, local copper-orange crack light; no gold, no moss castle.','one nearly spherical rock shell,2 massive gauntlets,one large round stone mace,2 tiny horns,3 thick crack channels','short low round-stone-mace strike, spherical armor stays broad','three existing crack channels and rear round-shell seams blaze orange-white','round_stone',0),
 ('war_drummer_marching_maestro','상아 해골·붉은 두건','남색 제복·상아·황동','D8CDB7 4D637C A65C5B B39B68 84949B 706454 343E49','NAVY/IVORY uniform and shako, original red headwrap only small; brass restricted to drums/trim. No broad red cape or coat.','one tall shako plume,2 back drums and1 front snare,2 short baton sticks,2 close music notes','two short baton taps onto front snare, strongest strike at frame3','drum rims and two close music notes glow ivory-gold','navy_uniform',1),
 ('war_drummer_thunder_drum','상아 해골·탁한 청동 북','철색·하늘색 번개','D5C8AD 7C8F9F B39B6B 76A9C3 627183 8D6660 344451','Cool iron vest/helmet, muted bronze drum and localized sky-blue lightning; red scarf small only.','one broad barrel drum,one horned iron helmet,2 short mallets,3 rune marks,one close arc','two short heavy mallet strikes onto the huge drum at frame3','three drum runes and existing close arc intensify blue-white','iron_vest',1),
 ('moon_tracker_full_moon_sniper','짙은 보라 털','은색·남색·달빛 흰색','635477 ACB9C4 526A86 C7D7DD 9987AC 7B7D91 333D50','Silver plate and navy cloak, cool white moon halo, no dominant gold or red cloth.','one large upright crescent bow,one moon disc,one circlet,3 broad armor plates,quiver3 arrows','short restrained bow draw at frames1/2, release at frame3 then recover; bow never disappears','bow crescent inset, arrow tip and compact moon disc brighten pale moon-white','silver_plate',1),
 ('moon_tracker_constellation_guide','보라 털','청록 로브·라일락 별빛','6B557D 4B8F90 A99CC1 C4B67F D2C7BC 5D6E86 333C50','TEAL priest robe/cloak lining, lavender/teal stars, gold only tiny crown/staff edging; no red cloth or gold cloak.','one star crown,one broad constellation cloak,one star lantern staff,3 close star spirits,one simple robe','short close-body star-lantern staff thrust below crown','staff star and three close spirits flare teal-lavender-white','teal_robe',1),
 ('mimic_porter_golden_vault','황금갈색 금고','청록 보석·짙은 철색','AF945D 4F9691 77664D C8B87B D1C8AD 737E80 343F45','One intentionally GOLDEN vault; muted brass-gold plates, strong teal jewels and dark iron base; red tongue only, no red cape.','one broad safe chest,one coin pile,2 dial eyes,one large key-lantern staff,3 teal gems,2 stout claw feet','short friendly lid bite at frame3, keep crown hinges and coin pile attached','three teal gems and existing coin seal brighten teal-gold-white','teal_gems',1),
 ('mimic_porter_surprise_box','황금갈색 상자','보라·라일락·분홍 별빛','AC956F 79608F B19CC0 C49CAF D2C6AC 737D8C 3C4050','PURPLE ribbon and violet box panels dominate secondary material, muted brass only edge; pink-lavender star light, red tongue small.','one star-shaped lid,one thick spring neck,one huge ribbon,one large star wand,2 curved feet,2 close confetti stars','short playful toothy lid snap at frame3; star lid and spring remain intact','existing star lid seal and two close stars brighten pink-lavender-white','violet_panel',1)
]

UNITS={}
for ident,primary,accent,colors,override,simple,attack,skill,feature,index in CONFIG:
 r=b.RULES[ident];large=r['monster_id']=='stone_sentinel'
 UNITS[ident]=dict(species=r['monster_id'],title=r['display_name'],size='LARGE' if large else 'SMALL',height=212 if large else 182,scale=r['scale_draft'],palette=colors.split(),identity=r['prompt_direction']+' COLOR DIRECTION: '+override,inventory=[simple],simplify=simple,attack=attack,skill=skill,primary=primary,accent=accent,feature=feature,feature_index=index,group_bays=True)
b.SOURCE=SOURCE;b.OUT=OUT;b.START=START;b.SPECIES=SPECIES;b.UNITS=UNITS
b.TASK='0183f';b.BATCH_NAME='batch2';b.CALL_LIMIT=230;b.NEW_SPECIES_CUTOFF=430
b.PROFILE_PATH=ROOT/'data/v140/unit_visual_profiles_batch2.draft.json'
b.ALLOWED_ADDITIONS={'tools/run_v140_promotion_batch2.py','assets/source/imagegen/v140_promotion/batch1/PALETTE_PLAN.md'}
b.p.SOURCE=SOURCE;b.p.OUT=OUT;b.p.UNITS=UNITS;b.p.GENERATION_LIMIT=230
_base_job=b.job

def job(asset,kind,direction='SE',slot='idle',attempt=1):
 j=_base_job(asset,kind,direction,slot,attempt);r=UNITS[asset]
 extra=' BATCH2 COLOR LOCK: '+CONFIG[list(UNITS).index(asset)][4]+'. Preserve all bold large equipment from approved concept. No whole-unit white sticker border, ground shadow or outer haze; actual native alpha0 outside opaque materials. Local glow only on existing small emitters. '
 locks=b.load(SOURCE/'direction-locks.json') if (SOURCE/'direction-locks.json').exists() else {}
 if kind=='row' and asset in locks:extra+=' PRODUCTION DIRECTION LOCK: '+locks[asset].get(direction,'')+' '
 if asset=='stone_sentinel_rolling_boulder' and kind=='row' and slot=='move':extra+=' Short rolling-ready rocking advance: nearly spherical outer plates stay round and broad; inner face/gauntlets stable, no full somersault or transformation, no vertical bounce. '
 if r['species']=='mimic_porter':
  extra+=' MIMIC IDENTITY: face/eyes/teeth belong to the existing BOX, not a separate puppet, clown, humanoid head, neck or torso. No victim, no gore. Preserve broad safe or tall spring/star-lid geometry. '
  if kind.startswith('portrait_'):extra+=' NONHUMANOID PORTRAIT: close crop of BOX FACE, signature lid/ribbon/gems and upper chest. Lower claw feet and bottom spring base outside crop. Expression through lid angle, existing eyes and tongue only; no human face. Wounded means sagging lid, dim but visible jewels and small clean bandage on box panel. '
 if r['species']=='war_drummer':extra+=' Keep the original cute stylized skull-goblin face and red headwrap/scarf accent, not a realistic human skeleton or fleshy human head; no scary teeth detail. '
 if r['species']=='stone_sentinel':extra+=' Keep carved friendly stone face and small horns, never human skin, flesh or hair. Portrait emotion uses carved brows/eyes, head tilt and core intensity. '
 if asset=='moon_tracker_full_moon_sniper' and kind=='bible':extra+=' ARCHER NE CAMERA CORRECTION: third view is TRUE BACK3/4 looking and aiming toward upper-RIGHT. Bow is on SCREEN-RIGHT and arrow tip points RIGHT, back of hood and quiver toward camera. Never aim left in the NE view. Front and SE also aim right. No second front face in rear view. Preserve the same huge crescent bow, moon disc, silver armor and purple fur. '
 if asset=='moon_tracker_full_moon_sniper' and kind=='row' and slot=='attack':extra+=' Arrow release at F3 is a compact flash at the right-pointing bow/arrow tip, not a long missile trajectory or beam across bays. Bow remains full-size and attached to the same hand throughout. '
 if asset=='moon_tracker_constellation_guide' and kind=='row' and slot=='skill':extra+=' GUIDE SKILL COLOR/ISOLATION LOCK: whole complete figure at most25% bay width,75% empty transparent gap. Violet fur, teal robe, back cloak and its embroidered constellation stars retain EXACTLY their original material/exposure in every frame. ONLY tiny cores of the THREE floating star spirits and lantern central star brighten F3/F4, together UNDER5% solid area, no expanding halos or beams. Do not brighten every cape star or recolor cloak white/cyan. Existing core intensity, not larger light radius, carries the skill. '
 if asset=='mimic_porter_surprise_box' and kind=='row':extra+=' SURPRISE MATERIAL PALETTE LOCK: use muted antique brass #AC956F, violet panels/ribbon #79608F, lavender #B19CC0, pink accent #C49CAF, cream highlights #D2C6AC, cool metal #737D8C, dark shadow #3C4050. No saturated orange/yellow gold wash or hot-magenta cloth. Preserve every large equipment shape and original warm brown box; this is restrained material color, not a smaller design. Emission only at two tiny stars and wand core; opaque materials never turn white. '
 j['prompt']+=extra;dest=b.Path(j['destination']);dest.with_name(dest.stem+'-prompt.txt').write_text(j['prompt'].rstrip()+'\n',encoding='utf-8',newline='\n');b.dump(b.Path(j['job_path']),j);return j
b.job=job

def prepare():
 b.prepare()
 palette=ROOT/'assets/source/imagegen/v140_promotion/batch1/PALETTE_PLAN.md';text=palette.read_text(encoding='utf-8')
 if '## 0183f — batch2 추가8형태' not in text:
  pilot=[('야간 구조대장 모리','빨간 갓·크림 몸','흰금 망토·꿀빛 등불'),('버섯 성소 모리','빨간 갓·크림 몸','청록 로브·연두 포자'),('관문지기 벙벙','푸른 돌·이끼','철색 문짝·주황 룬'),('수호 석상 벙벙','푸른 돌·이끼','붉은 망토·푸른 수정')]
  text+='\n## pilot2 기존4형태 참고 — 변경 없음\n\n| 형태 | 주색 | 보조색 |\n|---|---|---|\n'+'\n'.join('| '+' | '.join(v)+' |' for v in pilot)+'\n'
  text+='\n## 0183f — batch2 추가8형태\n\n20형태+pilot2 기존4형태+아래8형태로 전체32형태의 분포를 확인한다. 기존 그림은 재채색하지 않는다. 황금 금고만 금색 덩어리를 의도적으로 유지하고 다른 형태는 돌/남색/철색/은색/청록/보라로 나눈다.\n\n| 형태 | 주색 | 보조색 | 단순화 |\n|---|---|---|---|\n'
  text+='\n'.join(f"| {r['title']} | {r['primary']} | {r['accent']} | {r['simplify']} |" for r in UNITS.values())+'\n';palette.write_text(text,encoding='utf-8')
 m=b.load(SOURCE/'manifest.json');m['instruction_start_utc']='2026-11-11T03:51:46+00:00';m['started_utc']=m['instruction_start_utc'];m['units']=UNITS;b.dump(SOURCE/'manifest.json',m)

def all32():
 profiles={}
 for suffix in ('pilot2','batch1','batch2'):profiles.update(b.load(ROOT/f'data/v140/unit_visual_profiles_{suffix}.draft.json')['profiles'])
 assert set(profiles)==set(b.RULES) and len(profiles)==32
 order=list(b.RULES);paths=[]
 for page in range(2):
  board=Image.new('RGB',(960,920),'#29333c');d=ImageDraw.Draw(board);d.text((12,8),'승급32형태 · 128px 전체 보기 '+str(page+1),font=b.font(22),fill='white')
  for i,a in enumerate(order[page*16:(page+1)*16]):
   x=i%4*240;y=i//4*215+40;p=profiles[a];tile=Image.open(ROOT/p['directions']['SE']['sheet']).crop((0,0,256,256)).resize((128,128),Image.Resampling.LANCZOS);board.paste(tile,(x+56,y+12),tile);d.text((x+8,y+151),p['display_name'],font=b.font(17),fill='white');d.text((x+8,y+178),p['monster_id'],font=b.font(12),fill='#a8b9bf')
  path=ROOT/f'tmp/v140_promotion/all32-overview-{page+1}.png';board.save(path);paths.append(path)
 b.dump(SOURCE/'all32-overview.json',dict(forms=32,cell_display=128,paths=[dict(path=p.relative_to(ROOT).as_posix(),sha256=b.sha(p),size=list(Image.open(p).size)) for p in paths],runtime_connection=False))
 print(json.dumps([str(p) for p in paths]))

def complete():
 s=b.summarize();assert s['status']=='success';calls=b.load(SOURCE/'generation-calls.json');selected=[b.p.selected(a,k,d,slot) for a in UNITS for items in b.STAGES.values() for k,d,slot in items];rows=[r for r in selected if r['kind']=='row'];frames=[f for r in rows for f in r['frames']]
 assert len(calls)<=230 and len(selected)==128 and all(r['native_alpha'] for r in selected) and len(frames)==448
 expected=[OUT/f'{sp}-{suffix}.png' for sp in SPECIES for suffix in ('concept-vs-idle','SE-animations')]+[OUT/'overview-1.png',OUT/'portraits-1.png',OUT/'portraits-2.png']
 assert all(p.exists() and max(Image.open(p).size)<=960 for p in expected)
 all32();report=dict(task='0183f',status='PASS',generated_at=datetime.now(timezone.utc).isoformat(),generation_count=len(calls),rejected=sum(not c['pass_all'] for c in calls),first_row_candidates=s['first_row_candidates'],first_row_failures=s['first_row_failures'],first_row_failure_rate=s['first_row_failure_rate'],selected_native_alpha=len(selected),rows=len(rows),frames=len(frames),bibles=8,sheets=16,portraits=24,max_abs_foot_delta=max(abs(f['foot_delta']) for f in frames),edge_pixels=sum(f['edge_pixels'] for f in frames),fringe_noise_pixels=sum(f['fringe_noise_pixels'] for f in frames),max_palette_distance=max(f['palette_distance'] for f in frames if f['palette_distance'] is not None),comparison_sha256={p.name:b.sha(p) for p in expected},godot='NOT_RUN',full_review='NOT_REQUESTED',runtime_connection=False)
 b.dump(SOURCE/'completion-checks.json',report);print(json.dumps({k:v for k,v in report.items() if k!='comparison_sha256'}))

if __name__=='__main__':
 parser=argparse.ArgumentParser();parser.add_argument('mode',choices=['prepare','next','accept','review','mark','reject','finish','progress','verify','all32','complete']);parser.add_argument('--species');parser.add_argument('--stage');parser.add_argument('--asset');parser.add_argument('--kind',default='row');parser.add_argument('--direction',default='SE');parser.add_argument('--slot',default='idle');parser.add_argument('--reason');parser.add_argument('--job');parser.add_argument('--generated');a=parser.parse_args()
 if a.mode=='prepare':prepare()
 elif a.mode=='next':b.next_jobs(a.species,a.stage)
 elif a.mode=='accept':b.accept(a.job,a.generated)
 elif a.mode=='review':b.review(a.species,a.stage)
 elif a.mode=='mark':b.mark_review(a.species,a.stage,a.reason)
 elif a.mode=='reject':b.reject(a.asset,a.kind,a.direction,a.slot,a.reason)
 elif a.mode=='finish':b.finish(a.species)
 elif a.mode=='progress':b.progress(a.species)
 elif a.mode=='verify':b.verify()
 elif a.mode=='all32':all32()
 else:complete()
