"""0183c offline design/concept assembly; never invokes Godot or a generator."""
from pathlib import Path
import argparse, copy, json, re, shutil, subprocess
from datetime import datetime, timezone, timedelta
from collections import Counter
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import label, find_objects
import run_v140_promotion_concept2 as old
import sprite_sheet_qa as qa
import write_imagegen_source as provenance

ROOT=old.ROOT
SOURCE=ROOT/'assets/source/imagegen/v140_promotion/concept3'
OUT=ROOT/'tmp/v140_promotion/concept3'
START='fd9b7ec4f264f25e82798c5ea95eb1bf8977e662'
load,dump,sha,font,first_frame,fit_paste,silhouette=old.load,old.dump,old.sha,old.font,old.first_frame,old.fit_paste,old.silhouette
ORDER=['kobold_scout','spore_healer','stone_sentinel','war_drummer','moon_tracker','mimic_porter','rat_union','crumpled_map','river_frog','glue_snail','under_bed_shadow','bridge_troll','candle_wisp','curse_doll','mole_digger','hollow_armor']
LARGE={'stone_sentinel','bridge_troll','hollow_armor'}
NAMES=['로로','모리','돌콩','두둠','루미','미미','찍찍단','꼬깃','퐁당','느릿','쉿','벙벙','녹녹','누비','파파','텅텅']
JOINS=[1,7,9,12,16,17,4,5,6,8,10,13,15,18,20,25]
IDENTITIES={
 'kobold_scout':'green-brown kobold reptile skin, long cute snout, small tan horns',
 'stone_sentinel':'charcoal basalt stone body, little gargoyle horns, warm amber eyes',
 'war_drummer':'tan skull-like cute goblin face, red headwrap, golden round drum motif',
 'moon_tracker':'dark violet furry wolf-cat face, huge pointed ears, pale crescent motif',
 'mimic_porter':'golden-brown wooden chest body, playful toothy hinged mouth, red tongue',
 'rat_union':'compact gray rat trio, pink round ears, yellow cheese motif',
 'crumpled_map':'golden parchment body, curled map edges, tiny friendly map face',
 'river_frog':'plump teal frog body, sleepy broad eyes, cream belly',
 'glue_snail':'lavender snail body, drooping eye stalks, warm bronze spiral shell motif',
 'under_bed_shadow':'dark purple shadow body, bright violet eyes, soft blanket motif',
 'candle_wisp':'friendly cream wax face and dripping wax body, recognizable candle flame motif; branch B explicitly changes flame to blue/violet',
 'curse_doll':'beige ragdoll face, mismatched button eyes, plum-purple patchwork motif',
 'mole_digger':'squat brown mole face, round dark goggles, mining lamp motif',
 'hollow_armor':'empty silver/dark steel armor, slit helmet with NO human face inside, red cloth motif'
}
SHARED_BEHAVIOR_GROUPS={
 '가짜 목표·경로 유도':['kobold_scout_thousand_tracks','crumpled_map_labyrinth_blueprint'],
 '아군 운송':['crumpled_map_paper_crane_flight','mole_digger_tunnel_railway'],
 '적 밀기':['stone_sentinel_rolling_boulder','war_drummer_thunder_drum'],
 '둔화 지대 생성':['river_frog_monsoon_singer','glue_snail_rainbow_trail'],
 '위급 아군에게 접근':['spore_healer_rescue_lantern','bridge_troll_shelter_plank'],
 '집단 유인·도발':['mimic_porter_golden_vault','bridge_troll_queue_plank']
}

def form(species,branch,ko,en,zh,axis,behavior,skill,grade,baseline,delta,params,rules,visual,prompt,stats):
 return dict(id=species+'_'+branch,monster_id=species,branch=branch,display_name=ko,display_name_en=en,display_name_zh_CN=zh,behavior_axis=axis,role_summary=behavior,skill_id=skill,implementation_grade=grade,baseline=baseline,delta=delta,parameters=params,minimal_rules=rules,appearance_direction=visual,prompt_direction=prompt,stat_multipliers=stats)

# The list is explicit: behavior and image directions are the authored design, not inferred AI labels.
FORMS=[
 form('kobold_scout','expedition_captain','원정 선장 로로','Expedition Captain Roro','远征船长洛洛','원정 결산·동료 성장','원정을 이끌어 보상을 늘리고 함께 돌아온 동료를 성장시킨다.','rumor_boost','다','전투 악명 +8, CD18초. 원정 보상·동료 경험치 효과는 없음.','전투 효과는 유지. 성공 원정의 기본 금화 보상 +12%, 생환한 동행 몬스터 경험치 +15%(자신 제외), 결산당 1회.',{'expedition_gold_multiplier':1.12,'companion_xp_multiplier':1.15,'settlement_once':True},['소문 부풀리기의 원정 보고 확장으로 성공 결산 이벤트에 1회만 적용; 전투 CD로 원정 보상을 반복 지급하지 않는다.','동행 명단·생환 상태가 있는 몬스터만 경험치를 받는다. 악명·위험도는 바꾸지 않아 기존 원정 특화와 역할을 나눈다.','원정 중 방어 AI 없음. 복귀 뒤 전투 소문 효과는 기존 그대로이며 전투 시트 제작은 이번에 불필요하다.'],
 '큰 삼각 선장 모자, 금장 긴 선장 코트, 큰 망원경과 깃발, 등에 보물 지도 통, 빛나는 금 단추로 5요소를 바꾼다. 초록갈색 피부·긴 주둥이·작은 뿔만 유지. 금색·아이보리 보조색, 위로 높은 당당한 선장 실루엣.',
 'A brave kobold EXPEDITION CAPTAIN in a HUGE tricorn hat, long structured navy-and-ivory captain coat with glowing gold buttons, large brass telescope, tall gold-tipped expedition flag and treasure-map tube on the back. High heroic vertical silhouette, proud experienced SE stride. Green-brown reptile face remains visible. Gold and ivory accents.',{'max_hp':1.08,'move_speed':1.08}),
 form('kobold_scout','thousand_tracks','천 발자국 로로','Thousand Tracks Roro','千踪幻术洛洛','다중 가짜 경로','여러 갈래 가짜 발자국으로 적 무리의 진로를 흩뜨린다.','false_footprints','다','반경260px, 3초 이동속도×0.62, CD9초; 현재 실행부는 둔화·위협 지정이며 다중 경로 없음.','반경260px의 일반 적 최대5명을 3개 가짜 경로에 나누어 3초 유도. 기존 둔화×0.62·CD9 유지.',{'false_paths':3,'max_redirect_targets':5,'redirect_seconds':3.0},['방어 복귀 시에만 사용. 적을 거리순으로 뽑아 서로 다른 3개 유효 경로점에 순환 배정한다.','벽·미개방 방·층 경계를 넘지 않으며 보스는 경로 강제 없이 기존 둔화만 받는다.','3초 또는 경로점 도착 후 원래 목표를 복구한다. 로로B는 향후 SE/NE 전투 시트가 필요하다.'],
 '큰 뾰족 두건과 넓은 환술 망토, 보석 버클 로브, 등불 여러 개를 단 긴 장대, 등 뒤 부채꼴 빛 발자국으로 5요소 변화. 초록갈색 피부·주둥이·뿔 유지. 보라·청록 보조색, 옆으로 넓은 망토와 경로 소품, 노련한 장난기.',
 'A kobold master PATH ILLUSIONIST, enormous pointed hood and broad violet cloak with teal jewel clasps; long horizontal lantern pole carrying several luminous teal lanterns; three compact curling trails of glowing footprints fan out behind the shoulders ABOVE the feet. Wide spreading silhouette, sly confident kind smile. Not a ship captain.',{'max_hp':1.08,'def':1.06}),
 form('stone_sentinel','wall_colossus','성벽 거인 돌콩','Wall Colossus Dolkong','城墙巨像石豆','고정 길목 점유','뿌리내린 몸으로 넓은 길목을 막고 더 넓은 석맥 파동을 보낸다.','rooted_guard','다','뿌리내린 수호 8초 DEF+5·피해25% 감소, CD10초. 석맥 파동 기준 반경180px·피해32·2.5초 속도×0.7.','수호 8초 동안 이동 고정·통로 폭 최대1.5칸 차단. 수호 중 기존 석맥 파동 시전의 반경만180→230px, 피해·CD는 유지.',{'guard_seconds':8,'blocking_width_cells':1.5,'conditional_pulse_radius':230},['수호 자세에 임시 점유체를 만들되 아군 통행과 비행 적은 막지 않고 해제·사망 때 즉시 제거한다.','강화 대상 ID는 rooted_guard 하나. 석맥 파동 자체의 상시 수치·사용 횟수는 변경하지 않고 자세 중 범위 보정만 받는다.','우회 가능한 경로에서만 점유체를 허용하며 보스 밀어내기 면역을 관통하지 않는다.'],
 '암회색 돌·작은 뿔·호박 눈 유지. 몸통은 성탑 중갑, 머리는 성가퀴 왕관, 어깨는 성벽 흉벽, 가슴은 빛나는 호박 핵, 등은 덩굴 망토로 5요소 변화. 높고 각진 성탑 축, 은회색·호박빛, 든든한 정면 버팀.',
 'A towering charcoal BASALT CASTLE-TOWER GOLEM with crenellated crown, huge battlement shoulder armor, squared castle-tower torso, bright AMBER crystal chest core and trailing deep green vines. Small original gargoyle horns and warm amber eyes remain. Tall architectural vertical silhouette, heroic rooted stance, silver-gray stone and amber glow.',{'max_hp':1.20,'def':1.10}),
 form('stone_sentinel','rolling_boulder','구름바위 돌콩','Rolling Boulder Dolkong','滚石石豆','선형 굴림 밀기','길을 따라 굴러가며 앞의 적 줄을 밀어낸다.','stone_pulse','다','반경180px 피해32·2.5초 속도×0.7, CD9초·마나16. 이동·밀치기 없음.','제자리 파동 대신 길 방향 최대2칸 굴림, 접촉 적마다 피해32 1회·일반 적0.75칸 밀침. 도착 파동 반경120px, 총 타격은 대상당1회.',{'roll_distance_cells':2,'push_cells':0.75,'end_radius_px':120,'hits_per_target':1},['길 그래프의 다음 적 방향으로만 굴리고 벽·다리 끝 앞에서 멈춘다; 같은 적 중복 타격은 토큰으로 막는다.','보스·고정 적은 피해·기존 둔화만, 일반 적은 안전 경로 안에서 밀린다.','굴림 동안 기본 공격 정지, 도착 후 원래 배치 반경으로 복귀한다.'],
 '암회색 바위·뿔·호박 눈 유지. 둥근 바위 판금, 낮은 둥근 투구, 거대한 돌 건틀릿, 등 원형 돌 고리, 주황 용암 균열 발광으로 5요소 변화. 옆으로 낮고 넓은 구체 축, 검정·주황, 앞으로 구를 듯 자신 있는 자세.',
 'A broad ROUND BOULDER-armored charcoal gargoyle, huge curved rock plates form a nearly spherical body, enormous stone gauntlets, low rounded rock helmet with tiny horns, circular back rock plates. Controlled orange molten cracks glow between plates, not actual destructive fire. Low wide forward rolling-ready SE pose, friendly amber eyes. No castle towers.',{'max_hp':1.12,'atk':1.12}),
 form('war_drummer','marching_maestro','행진 악단장 두둠','Marching Maestro Dudum','行进乐队长咚咚','박자 동기 공격','장단으로 아군의 공격을 재촉하고 네 번째 박자에 함께 강타한다.','war_rhythm','다','같은 방 아군 DEF+2 7초, CD11초·마나14. 공격속도·박자 카운터 없음.','DEF+2 7초 유지 + 공격속도15% 증가. 1.5초마다 박자, 네 번째(6초)에 범위 내 아군 각자의 다음 기본 공격 피해+25%, 1회.',{'attack_speed_bonus':0.15,'beat_interval':1.5,'fourth_beat_next_hit_multiplier':1.25},['같은 장단의 시간축 하나를 공유하며 대상마다 독립 중첩하지 않는다.','4박 직전 범위에 있는 살아 있는 아군만 다음 기본 공격 1회를 강화, 2초 내 미사용 시 소멸한다.','기존 버팀 박자 회복·리듬 특화의 적 약화 수치는 변경하지 않고 속도/합주 효과만 승급 층에서 처리한다.'],
 '해골 같은 귀여운 얼굴·빨강 두건·금빛 북 모티프 유지. 큰 깃털 악단장 모자, 금술 제복, 등에 여러 크기 북, 지휘봉 겸 큰 북채, 떠다니는 금빛 음표로 5요소 변화. 위로 높은 행진 제복, 빨강·금색, 당당한 행진.',
 'A cheerful skeleton-goblin MARCHING BANDMASTER wearing a towering feathered red shako over red headwrap, crisp red-and-ivory uniform with gold tassels, several sizable brass drums in a ONE-MAN-BAND rack on the back, large baton drumsticks, compact glowing golden music notes. Proud marching SE stance, tall vertical silhouette, friendly original skull face.',{'max_hp':1.08,'atk':1.08}),
 form('war_drummer','thunder_drum','천둥 북 두둠','Thunder Drum Dudum','雷鸣战鼓咚咚','방사 충격 정지','거대한 북의 충격파로 적 무리를 멈추고 사방으로 밀어낸다.','war_rhythm','나','아군 DEF+2 7초, CD11초·마나14. 자장 북 특화는 반경180px 적 공격간격×(1/0.85≈1.17647)의 적대 장단 분기가 이미 있음.','장단의 아군 방어 버프를 반경200px 적 충격파로 교체: 일반 적 행동정지0.8초·바깥쪽0.5칸 밀침. CD11·마나14 유지.',{'replace_guard_buff':True,'shock_radius_px':200,'interrupt_seconds':0.8,'radial_push_cells':0.5},['기존 적대 장단 분기와 범위 조회를 재사용하고 버프 대신 정지·밀침을 적용한다.','보스는 정지0.25초만, 밀침 없음. 벽 뒤·불통 경로로 적을 보내지 않는다.','어느 특화여도 방어/적 공격간격 기본효과와 중복 지급하지 않고 해당 장단의 교체 규칙을 1회 적용한다.'],
 '귀여운 해골 얼굴·빨강 천·금빛 북 유지. 뿔투구, 철테 전투 조끼, 몸 옆을 넓게 채우는 초대형 전고, 번개 북채, 등 뒤 푸른 번개 고리로 5요소 변화. 철색·푸른 번개, 옆으로 넓은 북 실루엣, 안정된 연주 자세.',
 'A warm cute skull-faced goblin THUNDER DRUMMER wearing a rounded horned iron helmet and red scarf, reinforced iron ceremonial vest, a HUGE thunder-rune barrel war drum carried ACROSS the body, oversized lightning-shaped mallets, a controlled blue lightning arc behind the drum. Broad low horizontal silhouette, stable powerful SE drumming pose. Gold drum body remains, blue and iron accents.',{'max_hp':1.12,'def':1.08}),
 form('moon_tracker','full_moon_sniper','보름달 저격수 루미','Full Moon Sniper Lumi','满月狙手露米','단일 표식 집중 사격','표식 하나에 화력을 모아 정예와 보스를 빠르게 쓰러뜨린다.','moon_mark','나','단일 마법피해×1.65·자신을 향한 도발6초, CD6초·마나14. 팀 집중 표식은 없음.','정예/보스 우선, 첫 피해×1.65 유지. 6초 표식 동안 루미의 같은 대상 기본 공격 피해+30%, 표식은 동시1개.',{'marked_basic_damage_multiplier':1.30,'mark_seconds':6,'mark_limit':1,'prefer_elite_boss':True},['사거리 안 보스→정예→현재 적 순으로 선택하며 표식 생존 중 다른 적으로 바꾸지 않는다.','기존 6초 도발은 그대로이고 공격 증폭은 루미의 기본 공격에만 적용한다.','대상 사망·사거리 이탈 때 표식을 끝내고 다음 CD에 재평가한다; 사냥꾼의 표식 대상 피해+15%와 조합하되 승급은 정예/보스 목표고정·기본공격 추가증폭을 더한다. 달빛 길잡이의 팀 추적/이동+10%와도 별도 축이다.'],
 '짙은 보라 털·큰 귀·초승달 문양 유지. 은빛 달관, 은 판금과 긴 망토, 초승달 대궁, 등 보름달 후광, 수정 화살통으로 5요소 변화. 은색·차가운 흰빛, 위로 높은 대궁 축, 침착한 저격 자세.',
 'A dark violet wolf-cat FULL MOON SNIPER with huge expressive ears, silver crescent circlet, layered SILVER PLATE armor and long navy cloak, enormous upright CRESCENT GREATBOW, a pale full-moon halo behind shoulders and crystalline arrow quiver. Tall archer silhouette, poised expert SE aiming-ready stance. Silver and cool white glow, cute serene face.',{'atk':1.16,'max_hp':1.04}),
 form('moon_tracker','constellation_guide','별무리 인도자 루미','Constellation Guide Lumi','群星引路露米','다중 팀 표식','여러 적에게 별 표식을 나누어 모든 아군의 사냥을 이끈다.','moon_mark','다','단일 피해×1.65·자신 도발6초, CD6초·마나14; 다중 표식·팀 피해 보너스 없음.','반경220px 적 최대3명 각각 피해×0.65, 6초 별 표식으로 아군 피해+10%. 자기 도발은 없애고 CD8초·마나18.',{'max_targets':3,'damage_multiplier':0.65,'team_damage_taken_multiplier':1.10,'mark_seconds':6,'cooldown_override':8,'cost_mana_override':18},['가까운 서로 다른 적 3명에게 표식 ID를 공유하며 아군이 기본 목표를 평가할 때 표식 적을 우선한다.','강제 도발·벽 너머 추격은 없고 기존 사거리 안 후보에만 우선도 적용한다.','여러 루미·다른 피해증가 표식과는 같은 효과의 최대값만 적용해 곱연산 폭증을 막는다.'],
 '보라 털·큰 귀·달 문양 유지. 별보석 관, 옆으로 펼친 별자리 마력 망토, 긴 사제 로브, 별 등불 지팡이, 작은 별 정령 세 개로 5요소 변화. 금색·청록 별빛, 넓은 망토 축, 길을 안내하는 노련한 미소.',
 'A violet wolf-cat CONSTELLATION GUIDE in a star-jewel crown, flowing deep violet priest robe, a broad spread cloak with luminous constellation embroidery, large star LANTERN STAFF, three simple small golden-teal star spirits close above the shoulders. Wide graceful cloak silhouette, kind knowledgeable SE guide stance. Gold and teal star glow; NO bow.',{'max_hp':1.08,'def':1.06}),
 form('mimic_porter','golden_vault','황금 금고 미미','Golden Vault Mimi','黄金金库咪咪','집단 유인·자가 버팀','금고를 활짝 열어 더 먼 적까지 끌어모으고 혼자 버틴다.','false_treasure','나','반경250px 적 도발5초·3초 속도×0.66, CD10초·마나10.','유인 반경250→320px·도발5→6초, 시전 직후 자신 피해20% 감소4초. 둔화·CD·마나 유지.',{'radius_override':320,'taunt_seconds':6,'self_damage_reduction':0.20,'self_guard_seconds':4},['가짜 보물의 범위/도발 수치를 매개변수화하고 시전자에게 기존 방패 효과를 덧붙인다.','유인 범위 밖으로 추적하지 않고 들어온 적을 자기 주변에 묶는다.','피해감소는 다른 방패와 최대값으로 계산하며 미끼 장인의 유인+3초·금고 이빨의 첫타+50%와 달리 유인 중 자기 버팀을 더한다.'],
 '금갈색 상자·장난스런 입·빨강 혀 유지. 큰 금보석 금고 몸, 금고 왕관 같은 경첩 장식, 다이얼 눈 장식, 금속 받침 발, 위로 넘치는 발광 금화와 보석으로 5요소 변화. 청록 보석·금빛, 넓고 낮은 정육면체, 능청스럽고 든든한 태도.',
 'A huge GOLD-AND-JEWEL TREASURE VAULT MIMIC, squat wide reinforced golden chest body, heavy safe-door panels and dial-shaped eye ornaments, ornate crown-like gold hinges, stout metal claw feet, a compact pile of softly glowing gold coins and teal jewels rising from the open toothy lid. Friendly cheeky face, original red tongue. Broad stable cube silhouette, no human body.',{'max_hp':1.20,'def':1.10}),
 form('mimic_porter','surprise_box','깜짝 상자 미미','Surprise Box Mimi','惊喜魔盒咪咪','단일 적 임시 격리','유인한 적 하나를 꿀꺽 삼켜 잠시 전장에서 치운다.','false_treasure','다','반경250px 도발5초·둔화3초, CD10초·마나10; 적 임시 격리 없음.','가장 가까운 유인 일반 적1명을 2.5초 격리 후 앞의 빈 길에 배출. 격리 동안 피해·회복·행동 없음, CD14초·마나16.',{'swallow_targets':1,'swallow_seconds':2.5,'cooldown_override':14,'cost_mana_override':16},['시전 직후 유인 반경 안 일반 적1명만 선택; 보스·용사·고정 적은 기존 유인/둔화만 받는다.','삼킨 적의 목표·위치를 저장하고 미미 사망 시에도 즉시 안전하게 배출해 적 수·승리 판정을 보존한다.','공격이 적을 놓친 경우 재시도하지 않으며 시각 연출은 귀여운 상자 속 숨바꼭질로 한다.'],
 '금갈색 상자·큰 이빨 입·빨강 혀 유지. 별모양 큰 뚜껑, 용수철 몸통, 보라 리본 의상, 큰 곡선 금속 발, 별 폭죽 발광으로 5요소 변화. 보라·분홍금빛, 위로 솟는 용수철 축, 장난스러운 당당함. 적을 실제로 넣어 그리지 않는다.',
 'A dramatic cheerful JACK-IN-THE-BOX MIMIC, golden-brown box base with big friendly teeth and red tongue, a LARGE spring neck rising into a hinged star-shaped chest lid, huge purple ribbon bow and striped purple panels, chunky curved metal feet, compact glowing pink-gold star confetti ABOVE the feet. Tall bouncing vertical silhouette, playful NOT scary, no victim, no gore.',{'max_hp':1.12,'atk':1.08}),
 form('rat_union','cheese_knights','치즈 기사단','Cheese Knights','奶酪骑士团','포위·생존 도둑 압수','세 기사쥐가 도둑을 포위해 묶고 도망치기 전에 금화를 되찾는다.','swarm','다','단일 적 빠른3연타·2초 속도×0.85, CD9초. 치즈값 회수는 반경3칸 도둑 사망 시 이미100% 회수.','도둑에게 3연타 완료 시1.5초 속박·현재 소지 도난금50% 즉시 압수. 일반 적에게 기존 3연타/둔화, CD9초 유지.',{'thief_root_seconds':1.5,'carried_stolen_gold_reclaim_ratio':0.5,'hits_required':3},['3쥐의 포위는 한 유닛의3타 판정이며 독립 소환수·3칸 점유로 만들지 않는다.','실제로 남은 도난 원금만 차감·반환하고 사망 회수 기록과 같은 원장을 써 원금 중복 반환을 막는다. 금고 지부의 별도20% 보너스는 사망 시 남은 원금 회수분에만 적용, 조기 압수에는 미적용한다.','기존 특화의 반경/회수금 보너스와 달리 생존 중 조기 압수이며 세 번째 타격 전에 이탈하면 발동하지 않는다.'],
 '회색 쥐·분홍 귀·노랑 치즈 유지. 딱 세 마리의 금속 투구, 치즈 문장 판금, 큰 치즈 방패, 포크 창, 공용 금빛 발광 깃발로 5요소 변화. 은색·노랑, 세로로 선 삼각 기사 대형. 세 쥐를 한 칸 안 단순하게 묶고 당당하게.',
 'ONE compact unit of EXACTLY THREE cute gray RAT KNIGHTS with pink ears: three simple silver helmets and plate tabards, triangular yellow cheese shields, fork lances and one short shared glowing golden cheese pennant. Tight triangular formation, tall upright knight silhouette. Each rat face readable at tiny scale, no crowd, no separate ground tiles.',{'max_hp':1.12,'atk':1.08}),
 form('rat_union','grand_union','대왕 쥐 연합','Grand Rat Union','大王鼠联盟','이동 군집 덮치기','치즈 수레의 무리가 한꺼번에 덮쳐 넓은 적 무리를 늦춘다.','swarm','나','단일3연타·2초 속도×0.85, CD9초.','주 대상 주변1.5칸 최대5명에게 3연타 총피해의60%씩·3초 속도×0.75, CD11초.',{'area_cells':1.5,'max_targets':5,'total_damage_multiplier':0.60,'slow_seconds':3,'slow_factor':0.75,'cooldown_override':11},['기존3타를 개별 적마다 세 번 늘리지 않고 동일 시전 토큰의 광역3회로 처리한다.','시전 시작의 주 대상 지점까지 최대0.5칸 전진하며 유닛 점유는1칸 그대로이다.','보스도 둔화 저항을 적용하며 쥐 개체·수레를 새 전투 유닛으로 분리하지 않는다.'],
 '회색 쥐·분홍 귀·치즈 노랑 유지. 왕관 쓴 대장, 금테 제복, 거대한 치즈 수레 전차, 공용 치즈 창깃발, 금빛 바퀴 룬으로 5요소 변화. 빨강·금색, 옆으로 넓은 낮은 수레 축. 쥐는 대장과 동료 넷 이하, 바퀴 둘로 단순화.',
 'ONE compact CHEESE CHARIOT RAT UNION: a crowned gray rat captain and three small gray rat companions with pink ears ride one broad golden-yellow cheese cart, TWO large readable wheels, red-and-gold tabards, short cheese pennant, glowing gold wheel runes. Wide low wagon silhouette, four rats maximum, one connected simple vehicle fitting one cell, not a sprawling army.',{'max_hp':1.12,'move_speed':1.06}),
 form('crumpled_map','labyrinth_blueprint','미궁 설계도 꼬깃','Labyrinth Blueprint Kkogit','迷宫蓝图皱皱','건물 목표 오인','미궁 설계도로 탐험가와 일반 적을 엉뚱한 건물로 보낸다.','wrong_way','나','반경2.5칸 탐험가 계열 목표를 다른 건물로4초 변경, CD10초.','탐험가 전원 + 비보스 일반 적 최대2명까지 대상 확장, 유효 건물 목표4초·반경/CD 유지.',{'additional_normal_targets':2,'false_goal_seconds':4,'radius_cells':2.5},['기존 탐험가 필터 뒤에 일반 적2명을 추가하며 유효한 다른 건물이 없으면 해당 적은 제외한다.','보스·목표 고정·강제 도발 중 적은 제외하고 틀린 건물 도착/4초 뒤 원래 목표를 복구한다.','미궁 지도의 조사관 추가/지속+2초와 달리 일반 적까지 대상을 넓힌다. 진짜 길잡이의 아군 이동 버프는 유지한다.'],
 '금빛 양피지·말린 지도 끝·작은 얼굴 유지. 큰 나침반 왕관, 두루마리 날개와 망토, 금속 지도 프레임 갑주, 커다란 지도 바늘, 떠다니는 발광 점선 경로로 5요소 변화. 청록·금색, 위로 긴 펼친 설계도, 자신 있게 길을 지휘한다.',
 'A living golden PARCHMENT LABYRINTH BLUEPRINT, tiny original friendly map face centered on a tall unfurled scroll torso, huge curled scroll wings and cloak, brass compass crown, ornate metal map-frame armor edges, large compass pointer tool, compact luminous teal dotted route lines curling near shoulders. Tall angular map silhouette, NO human head or legs, warm gold and teal.',{'max_hp':1.08,'def':1.08}),
 form('crumpled_map','paper_crane_flight','종이학 편대 꼬깃','Paper Crane Flight Kkogit','纸鹤编队皱皱','긴급 단발 공수','종이학으로 아군을 태워 위험한 방어 지점에 빠르게 내려준다.','map_spread','다','반경2칸 아군 이동속도+15% 5초, CD16초; 운반 없음.','아군1명을 같은 방 또는 인접 방어선의 빈 지점에 최대2칸 운반, 이동0.8초·착지 후 속도+15% 5초, CD16초.',{'transport_allies':1,'max_transport_cells':2,'flight_seconds':0.8,'landing_move_bonus':0.15},['수동 목표 또는 적 압박이 큰 유효 지점 하나를 골라 가까운 비고정 아군에게 탑승 제안을 한다; HP최저 추적 AI를 재사용하지 않는다.','길 연결이 있는 방어 지점만 목적지로 삼고 이동 중 점유·피해 판정은 원래 아군 위치를 점진 이동해 보존한다.','아군이 없거나 목적지가 차면 기존 이동속도 버프만 적용한다. 순간 입구를 남기는 파파B와 달리1명 단발 공수이다.'],
 '금빛 지도 종이·말린 끝·작은 얼굴 유지. 큰 종이학으로 접힌 몸, 투구 같은 접힌 볏, 금박 날개, 큰 꼬리 두루마리, 작은 발광 종이학 둘로 5요소 변화. 아이보리·금빛, 옆으로 넓은 날개 축, 자랑스런 공수 자세. 탑승 아군은 그리지 않는다.',
 'A large friendly ORIGAMI CRANE made from warm golden map parchment, tiny original map face on the folded crane chest, dramatic folded crest, wide gold-foil patterned wings, curled scroll tail, TWO small glowing paper-crane escorts near the shoulders. Wide winged horizontal silhouette, ivory and gold accents, folded paper feet visible, no humanoid rider.',{'max_hp':1.08,'move_speed':1.12}),
 form('river_frog','pond_king','연못 대왕 퐁당','Pond King Pongdang','池塘大王扑通','물가 단일 속박','굵어진 혀로 물가의 강한 적도 오래 붙잡는다.','tongue_snag','나','다리·물가 적1명 속박1.5초 +3초 속도×0.6, CD9초.','일반/정예 속박1.5→2.5초, 속박 면역 보스는1초 이동속도×0.8 대체. 일반/정예는 기존 젖음3초×0.6 유지, 보스는 그 둔화까지1초×0.8로 대체. CD9 유지.',{'root_seconds':2.5,'boss_resisted_slow_seconds':1,'boss_resisted_slow_factor':0.8},['다리·물가 적을 우선하고 일반보다 정예를 먼저 붙든다.','보스 속박 면역을 제거하지 않고 면역 결과를 약한 둔화로 대체한다; 면역 대상에게 긴 속박을 약속하지 않는다.','기존 특화 사거리/일반 지속 보너스와 중복 시 가장 긴 속박 하나만 적용한다.'],
 '청록 몸·졸린 눈·크림 배 유지. 크게 자란 황소개구리 체형, 수련 보석 왕관, 연잎 왕실 망토, 금테 가슴 갑주, 빛나는 큰 수련 홀로 5요소 변화. 금색·연분홍 발광, 위로 높은 왕관 축, 느긋하지만 당당한 자세.',
 'A majestic plump teal BULLFROG POND KING with sleepy kind eyes and cream belly, large gold-and-lotus jewel crown, long layered lotus-leaf royal cape, gold-edged breastplate and oversized softly glowing pink lotus scepter. Tall proud crowned silhouette with stout frog feet. Warm cute royal dignity, no human proportions.',{'max_hp':1.16,'atk':1.08}),
 form('river_frog','monsoon_singer','장맛비 가수 퐁당','Monsoon Singer Pongdang','梅雨歌手扑通','임시 물가·젖음 지대','노래로 비를 불러 마른 길을 물가로 만들고 적 무리를 젖게 한다.','puddle_song','다','반경2칸 아군 DEF+3 5초, CD14초; 지형·적 젖음 없음.','기존 방어 버프 유지 + 반경1.5칸에 임시 water_adjacent 판정5초·적 속도×0.8. CD14 유지.',{'temporary_water_radius_cells':1.5,'temporary_water_seconds':5,'enemy_slow_factor':0.8},['장판이 겹쳐도 물가 참조 카운트만 늘리고5초 뒤 원래 지형으로 정확히 되돌린다.','혀 낚시·비 오는 날은 임시 물가를 읽지만 실제 다리/건물/이동 가능성은 바꾸지 않는다.','적은 비 안에서만 젖음 둔화; 다른 날씨·끈끈이와는 가장 강한 둔화만 적용한다.'],
 '청록 몸·졸린 눈·크림 배 유지. 넓은 연잎 우산 모자, 우비형 공연 로브, 큰 꽃 마이크, 등에 작은 비구름, 반짝 빗방울과 단순 올챙이 합창 둘로 5요소 변화. 하늘색·연두빛, 옆으로 넓은 우산 축, 즐겁고 노련한 노래 자세.',
 'A plump teal frog MONSOON SINGER with sleepy smiling eyes and cream belly, HUGE broad lotus-leaf umbrella hat, sky-blue raincoat performance robe, large lotus-flower microphone staff, one compact friendly rain cloud over the back, a few luminous raindrops and TWO simple tiny tadpole choir sprites close above the feet. Wide umbrella silhouette, joyful expert singer SE pose.',{'max_hp':1.12,'def':1.08}),
 form('glue_snail','castle_snail','성채 달팽이 느릿','Castle Snail Neurit','城堡蜗牛慢慢','후방 차폐','성채 껍질을 앞세워 등 뒤 아군이 받는 피해를 줄인다.','shell_retreat','나','HP35% 이하일 때 자신4초 피해60% 감소, CD20초.','자신 효과 유지 + 뒤쪽120도·1.5칸 아군 최대2명 피해20% 감소4초. HP35% 진입 조건·CD20 유지.',{'rear_arc_degrees':120,'rear_radius_cells':1.5,'ally_targets':2,'ally_damage_reduction':0.20},['기존 껍질 방어를 발동할 때 마지막 적 방향의 반대 부채꼴을 고정해 대상2명을 뽑는다.','정면으로 이동한 아군은 보호가 끝나며 자신 방패60%와 아군20%는 각각 적용한다.','기존 특화의 자신 방어·장판 지속을 강화하는 대신 뒤쪽 위치 보호를 만든다.'],
 '연보라 몸·처진 눈 더듬이·따뜻한 청동 나선 유지. 껍질은 큰 성탑 요새, 금속 성가퀴, 높은 깃발, 가슴 보호판, 등에 박힌 청록 수정으로 5요소 변화. 돌색·청록 수정, 위로 높은 성채 축, 느리지만 듬직한 수호 태도.',
 'A lavender CASTLE SNAIL with drooping friendly eyestalks, enormous warm bronze spiral shell transformed into a compact STONE FORTRESS with battlement towers, tall pennant, bronze armored apron and glowing TEAL crystal insets. Tall fortified shell silhouette, broad original snail foot clearly visible, gentle dependable SE stance. One simple castle shell, not a landscape.',{'max_hp':1.20,'def':1.10}),
 form('glue_snail','rainbow_trail','무지개 점액 느릿','Rainbow Slime Neurit','彩虹黏液慢慢','이동 경로 장판','기어간 길 전체에 반짝이는 끈끈이를 남긴다.','slime_trail','다','앞 길1칸 끈끈이6초, CD12초.','시전 후6초 동안 실제 통과한 길 칸마다6초 끈끈이, 동시최대4칸·CD12초. 느릿이 움직이지 않으면 앞1칸만.',{'trail_record_seconds':6,'puddle_seconds':6,'max_live_trail_cells':4},['실제 길 칸 변경 때만 장판을 기록하며 순간이동 사이의 칸은 채우지 않는다.','4칸 초과 시 가장 오래된 장판부터 제거; 기존 함정과 중복 속도감소는 최대값이다.','주변2칸 끈끈한 이웃의+2초는 한 번만 합산하고 길 칠장이의 앞2칸/CD-2초와 이동 경로 기록을 구분한다. 동시 장판4칸 상한은 특화와 합쳐도 유지한다.'],
 '연보라 몸·처진 더듬이·청동 나선 모티프 유지. 넓은 보석 나선 껍질, 수정 머리관, 더듬이 등불, 유리 같은 옆 갑주, 짧게 감긴 무지개 점액띠로 5요소 변화. 분홍·청록·금색의 절제된 국소 발광, 옆으로 긴 보석 축. 점액은 발 아래 멀리 늘리지 않는다.',
 'A lavender JEWEL SPIRAL SNAIL, large broad bronze-and-gem spiral shell with faceted opal insets, crystal crest, softly glowing antenna lanterns, translucent-looking jewel side armor (solid opaque body), a short contained rainbow slime ribbon curling beside and BEHIND the body ABOVE the bottom of the foot. Low wide shell silhouette, restrained pink teal gold glow, sleepy confident charm. No castle.',{'max_hp':1.12,'move_speed':1.08}),
 form('under_bed_shadow','nightmare_captain','악몽 대장 쉿','Nightmare Captain Shh','梦魇队长嘘嘘','은신 해제 집단 공포','이불에서 불쑥 나와 주변 적 무리를 입구로 달아나게 한다.','peekaboo','다','은신 공격1.8배 피해·맞은 적 공포2.5초, CD11초. 악몽 담당 특화는 이미 적중 대상 주변1칸 공포3.5초.','연속 은신3초 뒤 은신 해제 순간 자기 주변1.5칸 일반 적 최대4명에게 공포2.5초(적중 불필요), 까꿍 CD11초 소모. 공격으로 해제하면 기존1.8배 피해는 단일 대상에만.',{'armed_stealth_seconds':3,'self_fear_radius_cells':1.5,'fear_max_targets':4,'fear_seconds':2.5,'requires_hit':False},['3초 잠복 뒤 수동 공개 또는 공격/발각으로 은신이 풀릴 때 까꿍의 사용 가능 여부를 확인해 자기 중심 공포를1회 방출한다.','입구 쪽 유효 길로 유도하며 보스·공포면역은 제외한다. 군중이 없으면 시전을 보류하고 악몽 특화의 적중 공포와 같은 순간 중복 방출하지 않는다.','기존 악몽 특화의 적중 중심 광역과 달리 공격 명중 없이 자기 주위 군중을 흩뜨린다.'],
 '짙은 보라 그림자·밝은 보라 눈·이불 모티프 유지. 별무늬 큰 이불 왕관 후드, 여러 팔처럼 펼친 망토, 금빛 잠옷 갑주, 큰 별 베개 홀, 작은 귀여운 발광 눈 장식으로 5요소 변화. 연보라·금빛, 옆으로 넓은 날개 축. 무섭지 않은 장난 대장.',
 'A cute purple SHADOW NIGHTMARE CAPTAIN beneath an oversized star-pattern blanket crown-hood, broad flowing blanket cloak forming FOUR rounded shadow wing-arms, soft gold-trim pajama armor, oversized star-pillow scepter, a few tiny friendly glowing violet eye motifs. Wide winged silhouette, mischievous confident SE peekaboo pose, adorable not spooky, no teeth horror.',{'max_hp':1.12,'def':1.08}),
 form('under_bed_shadow','shadow_assassin','그림자 자객 쉿','Shadow Assassin Shh','暗影刺客嘘嘘','잠복 후방 급습','오래 숨어 기다렸다가 적 치유사와 마법사를 단숨에 덮친다.','peekaboo','다','은신 공격1.8배 피해·공포2.5초, CD11초.','연속 은신4초를 채우면 치유사/마법사 우선, 첫 타격×2.4·공포 없음·CD13초.4초 미충족은 기존×1.8·공포2.5초.',{'charged_stealth_seconds':4,'charged_damage_multiplier':2.4,'charged_fear_seconds':0,'cooldown_override':13},['연속 은신 시간은 피해·공격·발각 시 리셋하고 시전 직전4초를 확인한다.','배치3칸·같은 연결 길 안 치유사→마법사→현재 적 순, 뒤편 안전 지점으로 우회 접근하되 벽 통과·순간살해는 없다.','일격 처치는 보장하지 않으며 보스에게도 피해 공식·저항을 그대로 적용한다.'],
 '짙은 보라 몸·보랏빛 눈·부드러운 천 유지. 초승달 두건, 날렵한 은테 그림자 갑주, 긴 목도리, 달빛 단검 둘, 등에 초승달 발광 고리로 5요소 변화. 은색·차가운 달빛, 위로 긴 날렵한 축. 귀엽고 침착한 노련함, 잔혹 표현 없음.',
 'A sleek cute PURPLE SHADOW ASSASSIN with bright crescent-shaped violet eyes, tall crescent hood, fitted silver-trim shadow armor, long flowing navy scarf, TWO rounded moonlight daggers and compact pale crescent aura above the back. Tall slim vertical silhouette, confident expert SE crouch-ready stance, friendly stylized stealth hero, no victim no violence.',{'atk':1.16,'move_speed':1.08}),
 form('candle_wisp','chandelier','샹들리에 녹녹','Chandelier Noknok','吊灯烛灵融融','광역 촛농·노출 지대','촛농 비를 넓게 뿌리고 그 자리를 환히 비춘다.','wax_drip','나','단일 마법피해·2초 속도×0.8, 성스러운 적 피해+30%, CD8초. 촛불 비추기 기본 반경3칸 은신 노출.','반경1.5칸 최대4명 각각 기존 피해의70%·기존 둔화, 그 영역4초 은신 노출. CD10초.',{'area_cells':1.5,'max_targets':4,'damage_multiplier':0.70,'reveal_zone_seconds':4,'cooldown_override':10},['기존 촛농 타격을 범위화하고 맞은 지점에 촛불 비추기와 같은 노출 판정만4초 남긴다.','강화 ID는 wax_drip 하나이며 candle_light의 상시3칸 반경은 바꾸지 않는다.','지역 조명은 실제 광원·시야 전체 시스템을 추가하지 않고 해당 영역의 은신 노출 표시로 한정한다.'],
 '크림 촛농 얼굴·녹는 몸·불꽃 모티프 유지. 금빛 샹들리에 왕관 프레임, 촛대 팔 여러 개, 큰 중앙 불꽃, 금속 보석 조끼, 등 위 짧은 금사슬과 작은 불씨로 5요소 변화. 금색·주황, 옆으로 펼친 촛대 축. 떠 있어도 몸체 바닥을232에 정렬.',
 'A floating GOLDEN CHANDELIER WAX SPIRIT with original friendly drooping cream wax face, broad ornate gold chandelier crown frame and FOUR large candle arms, one prominent warm orange central flame, jewel-studded brass torso housing, short decorative chain arch over the back and a few compact glowing wax sparks. Wide chandelier silhouette, no ceiling attachment, no ground shadow, friendly noble SE pose.',{'max_hp':1.08,'atk':1.10}),
 form('candle_wisp','blue_soulflame','푸른 혼불 녹녹','Blue Soulflame Noknok','蓝魂烛火融融','단일 연소·성호 해체','한 적을 깊게 태우고 성스러운 적의 보호막을 녹인다.','wax_drip','다','단일 마법피해·둔화2초×0.8, 성스러운 적 피해+30%, CD8초. 지속연소·보호막 침식 없음.','기존 타격/둔화 유지 +4초간 매초기본 촛농 피해의15% 연소. 성스러운 적에게 매초 남은 보호막의8% 추가 침식(HP로 전이 없음).',{'burn_seconds':4,'burn_tick_base_damage_ratio':0.15,'holy_shield_current_ratio_per_second':0.08},['기본 타격 계산값을 저장해4틱 지속피해를 내고 같은 시전자의 연소는 시간만 갱신한다.','성스러운 태그가 있고 실제 보호막이 있을 때만 남은 보호막8%를 별도로 제거; 무적·피해감소·보스 기믹 해제 금지.','죽은 대상에게 틱을 남기지 않으며 모닥불의 주변1칸·2초·3DPS 화상과 달리 한 적을4초 태우며 보호막을 침식한다. 같은 적의 두 화상은 더 강한 틱만 적용하고 등대지기의 아군피해+5%는 그대로이다.'],
 '크림 촛농 얼굴·녹는 몸·불꽃 모티프 유지하되 요청에 따라 주 불꽃은 파랑·보라로 전환. 높은 랜턴 투구, 철·은 랜턴 갑주, 긴 촛농 망토, 큰 영혼불 창, 등 푸른 불꽃 고리로 5요소 변화. 위로 긴 혼불 축, 따뜻한 미소·절제된 발광.',
 'A friendly CREAM WAX SOULFLAME KNIGHT, tall lantern helmet framing the original soft drooping wax face, silver-and-iron lantern armor, long sculpted dripping-wax cape, large blue flame lantern spear, controlled BLUE AND VIOLET soulflame halo behind shoulders. Tall vertical flame silhouette. Original wax body readable, noble warm cute demeanor, not a sinister ghost.',{'atk':1.16,'max_hp':1.06}),
 form('curse_doll','curse_seamstress','저주 재봉사 누비','Curse Seamstress Nubi','诅咒裁缝布布','연결 저주 전파','붉은 실로 적들을 이어 한 몸의 저주를 옆으로 번뜨린다.','stitch_curse','다','적1명(보스 우선)6초 받는피해+20%·공격력-15%, CD12초.','주 대상 효과 유지, 1초 뒤 주 대상 주변1.5칸 일반 적 최대2명에게 같은 약화의 절반(피해+10%·공격-7.5%)4초 전파.',{'spread_delay':1,'spread_radius_cells':1.5,'spread_targets':2,'spread_seconds':4,'spread_damage_taken_bonus':0.10,'spread_attack_penalty':0.075},['원래 저주 대상과 주변2명을 실 링크로 표시하고1회만 전파; 전파본은 다시 전파하지 않는다.','주 대상이 지연 중 죽어도 마지막 유효 위치 기준으로 판정하며 죽은 적·범위 밖은 제외한다.','겹친 저주는 가장 강한 동일 약화만 적용한다; 기존 특화의 한 대상 강도와 전파 축을 분리한다.'],
 '베이지 인형 얼굴·짝짝이 단추·자주 패치 유지. 빛나는 큰 단추 모자, 프릴 재봉사 드레스, 거대한 바늘 창과 둥근 끝 가위, 등 실패 배낭, 떠다니는 붉은 실 고리로 5요소 변화. 진홍·금빛, 위로 높은 재봉사 축, 당당한 장인.',
 'A cute beige RAGDOLL CURSE SEAMSTRESS with mismatched luminous button eyes and plum patchwork face, oversized button fascinator hat, elaborate frilled plum seamstress dress, HUGE sewing needle lance and rounded toy scissors, large thread-spool backpack and contained glowing RED thread loops above the feet. Tall expert craftswoman silhouette, cheerful confidence, no horror pins in flesh.',{'atk':1.08,'max_hp':1.08}),
 form('curse_doll','plush_guardian','봉제 수호 거인 누비','Plush Guardian Nubi','缝偶守护巨人布布','다인 고통 분담·자가 봉합','큰 곰 인형으로 여러 아군의 아픔을 나눠 받고 스스로 꿰맨다.','proxy_pain','다','반경2칸 최저HP아군1명 피해30%를5초 대신 받음, CD18초.','아군최대3명 각각피해20%를5초 분담, 누적 전가피해의25%를 종료 시 자가회복(최대HP15% 상한), CD18 유지.',{'max_allies':3,'redirect_ratio':0.20,'self_heal_redirect_ratio':0.25,'self_heal_max_hp_cap':0.15},['아군마다 링크1개, 누비가 받은 전가 피해를 다른 링크로 재전가하지 않아 순환을 차단한다.','누비 HP가15% 이하이면 새 전가를 중단하고 즉시 링크 종료; 무적/사망 상태에 전가하지 않는다.','자가 봉합은 실제 받은 전가 피해만 기준으로 하며 종료1회, 과잉회복·부활 없음.'],
 '베이지 작은 누비 얼굴·짝짝이 단추·자주 패치만 유지. 누비가 조종하는 커다란 패치워크 곰 몸, 넓은 솜 견갑, 큰 봉제 장갑, 등 실패/실날개, 빛나는 하트 패치로 5요소 변화. 크림·연분홍, 옆으로 넓은 곰 축. 작은 누비를 곰 가슴 열린 주머니에 분명히 보이게 단순화.',
 'ONE compact PLUSH BEAR GUARDIAN unit, a BIG broad soft cream-and-plum PATCHWORK TEDDY BEAR with oversized stitched mittens, padded shoulder armor, simple back thread spools and a glowing pink HEART PATCH. The small original beige button-eyed NUBI doll is clearly seated in an open chest pouch controlling it; exactly one doll and one bear, large simple shapes readable at128px, wide protective SE stance, no additional riders.',{'max_hp':1.20,'def':1.08}),
 form('mole_digger','drill_foreman','굴착 대장 파파','Drill Foreman Papa','钻掘队长帕帕','출현 충격·공병 봉쇄','굴에서 솟구쳐 주변을 멈추고 공병의 작업을 무너뜨린다.','tunnel_hop','나','같은/다음 방어선의 적 있는 빈 수비 지점으로 자신 즉시이동, CD14초. 공사 방해 기준2.5초 행동방해·DEF-3 4초.','착지 반경1칸 일반 적 정지0.8초; 공병/방패병은 기존 공사 방해 효과(2.5초·DEF-3 4초)를 1회 전달. CD14 유지.',{'landing_radius_cells':1,'normal_interrupt_seconds':0.8,'engineer_interrupt_seconds':2.5,'engineer_def_penalty':3,'engineer_def_seconds':4},['굴 파기의 유효 착지 선택·이동 완료 훅을 재사용하고 착지 적 목록만 추가한다.','강화 ID는 tunnel_hop 하나, 공사 방해 별도 쿨타임/수치는 변경하지 않는다. 착지 부가 타격과 같은 순간의 공사 방해는 중복 시간 합산 금지.','보스 정지는0.25초 상한이며 공병 방해도 면역을 존중한다.'],
 '갈색 두더지·고글·광부 등불 유지. 큰 철제 헬멧, 강철 작업 중갑, 한쪽 거대 드릴 팔과 큰 집게 장갑, 등 광석 배낭, 주황 불꽃/램프 발광으로 5요소 변화. 쇠·주황, 위로 큰 드릴 축, 능숙한 공사 대장.',
 'A squat brown MOLE DRILL FOREMAN with original dark goggles and bright mining lamp, oversized steel mining helmet, heavy steel work armor, one HUGE conical DRILL ARM and one chunky digging gauntlet, ore-tool backpack and a few contained warm orange sparks. Tall equipment-forward silhouette, expert confident SE emergence-ready stance. No tunnel scenery or ground rubble.',{'max_hp':1.12,'atk':1.12}),
 form('mole_digger','tunnel_railway','땅굴 철도 파파','Tunnel Railway Papa','地道铁路帕帕','지속 양방향 통로','두 굴 입구를 이어 아군이 방어선 사이를 오가게 한다.','tunnel_hop','다','자신만 같은/다음 방어선 빈 지점으로 순간이동, CD14초.','시작·착지점에12초 양방향 통로1쌍. 아군이 입구를 선택하면1초 뒤 반대 빈 지점으로 이동, 개별 재사용4초, 시전CD18초.',{'portal_seconds':12,'portal_pairs':1,'transit_seconds':1,'ally_transit_cooldown':4,'cooldown_override':18},['굴 파기 성공 시 두 합법 수비 지점에만 입구 생성; 같은 방/인접 방어선 연결을 유지하며 적은 이용 불가.','한 번에 아군1명 통과, 도착점이 차면 대기 후 취소하고 원위치 보존; 소환물·고정시설은 제외한다.','파파 사망/통로만료 때 대기열을 원위치로 취소, 진행 중 이동은 안전 빈 지점에 마무리한다.'],
 '갈색 두더지·고글·램프 유지. 차장 헬멧, 금속 제복, 큰 광차, 짧은 곡괭이와 접힌 레일 묶음, 빛나는 보석 광맥 짐으로 5요소 변화. 청록·금빛, 옆으로 넓은 광차 축. 한 칸에 바퀴 둘·짧은 레일만, 배경 땅굴 없이.',
 'ONE brown MOLE RAILWAY CONDUCTOR in a broad compact iron MINECART, large conductor-miner helmet lamp, structured metal work uniform, original round dark goggles, chunky pickaxe, bundled short folded rails on the back, glowing TEAL gem ore cargo and two readable wheels. Wide low vehicle silhouette, confident kind SE driver pose. No ground rail extending outside the cart envelope, one mole only.',{'max_hp':1.12,'def':1.08}),
 form('hollow_armor','throne_paladin','옥좌의 성기사 텅텅','Throne Paladin Teongteong','王座圣骑空空','재조립·시선 회수','두 번 재조립하며 그 순간 멀리 있는 적의 시선까지 끌어온다.','reassemble','나','생존HP30% 이하 전투당1회, 3초 피해90% 감소 후 최대HP25% 회복. 용사의 자세는1.5칸 최대3명4초 도발.','재조립1→2회(발동 사이 최소12초), 각 발동 시 반경2칸 일반 적최대4명3초 도발. 재조립 방패·회복은 유지.',{'charges_per_battle':2,'retrigger_lock_seconds':12,'activation_taunt_radius_cells':2,'activation_taunt_targets':4,'activation_taunt_seconds':3},['강화 ID는 reassemble 하나, 발동 시 기존 도발 효과를 부가 방출하며 hero_pose 자체의 범위/CD는 바꾸지 않는다.','회복 완료 후에도HP30% 이하일 때만12초 뒤 남은1회가 발동, 사망 뒤 재조립·부활하지 않는다.','같은 적 도발은 덮어쓰되 시간합산 없음; 보스의 강제 목표 면역은 유지한다.'],
 '빈 은철 갑옷·틈 투구·붉은 천 유지. 높은 깃 왕관 투구, 금테 대형 판금, 큰 타워실드, 왕실 긴 망토, 내부 푸른 혼불과 가슴 보석으로 5요소 변화. 금빛·푸른 불꽃, 위로 높은 성기사 축, 속은 비어 있어도 당당한 수호 태도.',
 'A grand EMPTY SILVER ARMOR THRONE PALADIN, tall crowned slit helmet with red plume, massive gold-trim plate pauldrons and breastplate, enormous upright tower shield, long royal red cape, blue soulflame shining through empty armor gaps and a blue chest jewel. Tall proud knight silhouette, NO human face or flesh inside, warm cute chibi proportions.',{'max_hp':1.20,'def':1.08}),
 form('hollow_armor','ghost_swordmaster','유령 검호 텅텅','Ghost Swordmaster Teongteong','幽灵剑豪空空','강자 일대일 결투','가장 강한 적 하나를 붙잡아 자신과의 결투에 묶어 둔다.','hero_pose','다','반경1.5칸 최대3명4초 도발, CD10초.','반경2칸 보스→용사→최대공격력 적1명만5초 결투, 텅텅도 그 적만 공격. 일반 적 목표고정, 보스는 우선위협만. CD12초.',{'duel_radius_cells':2,'duel_targets':1,'duel_seconds':5,'cooldown_override':12},['결투쌍을 저장해 양쪽 목표평가에 적용하되 보스의 강제행동·단계전환·범위공격을 취소하지 않는다.','일반 적의 대상변경만 막고 이동속도·공격 자체는 그대로; 결투 범위 이탈/한쪽 사망이면 즉시 해제한다.','아군은 결투 적을 계속 공격 가능하며 무적격리·일격처치가 아니다. 재조립은 기본1회 그대로이다.'],
 '빈 은철 갑옷·틈 투구·붉은 천 유지. 날렵한 뿔깃 투구, 비늘 판금 코트, 거대한 곡선 대검, 옆으로 긴 찢어진 깃발 망토, 붉은 혼불 고리로 5요소 변화. 검은 은색·붉은 발광, 옆으로 긴 대검 축, 침착한 결투 자세. 인체·잔혹 묘사 없이.',
 'A sleek EMPTY SILVER ARMOR GHOST SWORDMASTER, refined slit helmet with swept crest, articulated dark silver lamellar coat, one HUGE curved GREATSWORD held diagonally across a broad silhouette, long flowing torn red banner-cape, controlled RED soulflame glowing through empty gaps and behind the blade. Calm expert SE duel-ready stance, no human face inside, cute noble proportions, no violence.',{'atk':1.16,'max_hp':1.08})
]

def prepare():
 SOURCE.mkdir(parents=True,exist_ok=True);OUT.mkdir(parents=True,exist_ok=True)
 assert (ROOT/'tmp/.gdignore').exists()
 profiles=old.live(); refs=[]
 for species in ORDER:
  if species in ('spore_healer','bridge_troll'):continue
  batch='v131_redraw_batch3' if species in ('mimic_porter','rat_union') else 'v131_redraw_batch1'
  bible=ROOT/f'assets/source/imagegen/{batch}/{species}/bible-original.png'
  assert bible.is_file(),bible
  board=Image.new('RGBA',(480,480),(38,42,48,255));d=ImageDraw.Draw(board)
  fit_paste(board,Image.open(bible),(0,0,480,300));fit_paste(board,first_frame(profiles[species]['directions']['SE']),(10,300,165,165));fit_paste(board,first_frame(profiles[species]['directions']['NE']),(190,300,165,165))
  d.text((370,325),species.split('_')[0],font=font(12),fill='white');p=OUT/f'{species}-basic-reference.png';board.save(p);refs.append(p)
 for n in range(4):
  board=Image.new('RGB',(960,960),'#262a30')
  for i,p in enumerate(refs[n*4:n*4+4]):board.paste(Image.open(p),(i%2*480,i//2*480))
  board.save(OUT/f'references-{n+1}.png')
 dump(SOURCE/'manifest.json',dict(task='0183c',target_version='1.4.0',start_sha=START,runtime_connection=False,forms=FORMS,planned_calls=28,generation_limit=70,status='PREPARED'))
 print(json.dumps(dict(forms=len(FORMS),references=14,reference_boards=4)))

def job(asset,attempt=1):
 r=next(r for r in FORMS if r['id']==asset);folder=SOURCE/asset;folder.mkdir(parents=True,exist_ok=True)
 prompt=('Use case: stylized-concept. Create ONE DRAMATIC EVOLVED MONSTER, tier2 BOLD MAJOR EVOLUTION, a single SE three-quarter FULL BODY in native transparent RGBA. '
 'Reference1 is the BASIC species bible and current SE/NE sprites. Keep only TWO OR THREE identity anchors: '+IDENTITIES[r['monster_id']]+'. '
 'Reference2 shows the SIX existing in-game promotions: match their warm cute modeled softly-painted 0147 remake style, restrained saturation, slate/teal ambient and upper-left warm key light. '
 'Reference3 is the USER-SELECTED tier2 mushroom/troll promotion strength; match its major equipment and silhouette transformation, NOT tier3 monumental complexity. '
 'Specific authored promotion direction: '+r['prompt_direction']+' '
 'At least FOUR major feature groups must transform: headwear, torso armor/robe, large weapon/tool, back/shoulder structure, and luminous ornaments. '
 'Enlarged one size class versus basic; strong readable masses, proud experienced attitude, one clearly luminous magical accent, controlled glow. A tiny accessory change is a failure. '
 'Camera: front three-quarter looking toward screen lower RIGHT (SE), whole body including top, feet, cape, tools, vehicle and magic. Single unified unit; no unrequested characters. '
 'Square composition for 256x256 sprite cell, body foot anchor y232 after uniform placement. Zoom out: keep the entire character AND every glow inside CENTRAL76% of canvas, at least12% fully empty transparent border on ALL sides. '
 'All floating ornaments stay close to the body and ABOVE the feet. No background, ground plane, cast shadow, pedestal, scene, checkerboard painting, text, labels, watermarks, gore, frightening horror, or photorealism. '
 'Native transparency: actual alpha0 empty pixels outside silhouette, no translucent gray wash. Clean clear contours, small-scale128px readability.')
 if attempt>1:
  prev=load(folder/f'attempt{attempt-1}-qa.json');prompt+=' Previous candidate failed: '+str(prev['failures'])+'. Correct only these failures while preserving the authored bold transformation. Enlarge empty border if clipped; simplify scattered detached particles without reducing main equipment.'
  if any('silhouette area' in f for f in prev['failures']):
   prompt+=' Make SOLID MAIN BODY AND EQUIPMENT MUCH BULKIER AND WIDER; the promoted opaque mass must exceed the basic creature, not just have thin tall accessories. Keep central76% envelope. '
   if r['monster_id']=='mimic_porter':prompt+='Use a big squat broad chest base, a THICK compact spring, broad heavy lid and substantial ribbon panels.'
   elif r['monster_id']=='crumpled_map':prompt+='CRITICAL: the character MUST ACTUALLY BECOME AN ORIGAMI BIRD, not just a flat map with accessories. A recognizable folded crane/dragon BEAK AND SHORT NECK, enormous PLUMP DIAMOND-SHAPED FOLDED PARCHMENT BIRD CHEST bearing the original map face, two large solid triangular wings RAISED UPWARD into a nearly SQUARE strong silhouette, broad layered folded tail and short sturdy folded paper feet. NO handheld staff, lantern or humanoid arms. Avoid a long thin neck, narrow wings or holes between appendages. Make the actual solid central origami body substantially larger, not the decoration.'
   elif r['monster_id']=='under_bed_shadow':prompt+='The assassin body remains sleek, but add a substantial broad SOLID NAVY CLOAK AND SCARF framing the entire body down to the ankles, larger armored shoulders and gauntlets, TWO large moonlight daggers. Avoid spindly exposed limbs and thin ribbon-only ornaments. Preserve the tall agile axis; use a filled triangular cloth silhouette behind the slim body, not wide shadow wings.'
   else:prompt+='For this empty armor swordmaster: a much larger solid suit of silver lamellar armor, broad substantial armored shoulders and layered armored coat panels, a broad SOLID RED BANNER CAPE spread directly behind the whole body down to the ankles. The front armor may remain agile, but the promoted mass must be larger than the basic squat armor. ONE thick wide greatsword held close diagonally across body, not stretched far out. Powerful substantial empty armor, no human body. Keep the wide sword-and-cape axis.'
 refs=[OUT/f"{r['monster_id']}-basic-reference.png",ROOT/'tmp/v140_promotion/concept2/existing-six-baseline.png',ROOT/'tmp/v140_promotion/concept2/selected-tier2-reference.png']
 assert all(p.exists() for p in refs)
 j=dict(asset=asset,tier=2,attempt=attempt,prompt=prompt,referenced_image_paths=[str(p) for p in refs],destination=str(folder/f'attempt{attempt}.png'),job_path=str(OUT/'jobs'/f'{asset}-attempt{attempt}.json'))
 (folder/f'attempt{attempt}-prompt.txt').write_text(prompt.rstrip()+'\n',encoding='utf-8');dump(Path(j['job_path']),j);return j

def accept(job_path,generated):
 j=load(Path(job_path));r=next(r for r in FORMS if r['id']==j['asset']);folder=SOURCE/r['id'];dest=Path(j['destination'])
 assert not dest.exists();shutil.copyfile(generated,dest);assert sha(dest)==sha(Path(generated))
 im=Image.open(dest).convert('RGBA');a=np.array(im)[:,:,3]
 report=dict(asset=r['id'],attempt=j['attempt'],source=dest.relative_to(ROOT).as_posix(),sha256=sha(dest),generated_path=generated,generated_date=datetime.fromtimestamp(Path(generated).stat().st_mtime,timezone(timedelta(hours=9))).date().isoformat(),size=list(im.size),alpha_min=int(a.min()),alpha_max=int(a.max()),transparent_fraction=float(np.mean(a==0)),failures=[])
 if a.min()!=0 or a.max()<250:report['failures'].append('Missing native alpha0/opaque pixels')
 if np.any(a[[0,-1],:]>8) or np.any(a[:,[0,-1]]>8):report['failures'].append('Source boundary contact')
 if not report['failures']:
  cleaned,removed=qa.clean_alpha(im,8);labs,_=label(np.array(cleaned)[:,:,3]>=128,structure=np.ones((3,3)));sizes=np.bincount(labs.ravel());sizes[0]=0;foot=find_objects(labs)[int(np.argmax(sizes))-1][0].stop
  box=cleaned.getbbox();crop=cleaned.crop(box);body_foot=foot-box[1];target=212 if r['monster_id'] in LARGE else 190
  scale=min(232/crop.width,target/max(1,body_foot),24/max(1,crop.height-body_foot) if crop.height>body_foot else 100)
  resized=crop.resize((max(1,round(crop.width*scale)),max(1,round(crop.height*scale))),Image.Resampling.LANCZOS);resized,post=qa.clean_alpha(resized,8)
  labs,_=label(np.array(resized)[:,:,3]>=128,structure=np.ones((3,3)));sizes=np.bincount(labs.ravel());sizes[0]=0;actual_foot=find_objects(labs)[int(np.argmax(sizes))-1][0].stop
  x=(256-resized.width)//2;y=232-actual_foot
  if min(x,y)<0 or x+resized.width>256 or y+resized.height>256:report['failures'].append('Does not fit cell with foot232')
  else:
   tile=Image.new('RGBA',(256,256));tile.paste(resized,(x,y));out=folder/'assembled'/f'attempt{j["attempt"]}-cell.png';out.parent.mkdir(exist_ok=True);tile.save(out,optimize=True)
   solid=np.array(tile)[:,:,3]>=128;base=np.array(first_frame(old.live()[r['monster_id']]['directions']['SE']))[:,:,3]>=128
   profile=dict(grid=dict(columns=1,rows=1,cell_size=[256,256]),pivot=[128,232],animations=dict(concept=dict(frames=[0],fps=1,loop=False)))
   inspect=qa.inspect(tile,profile);ys,xs=np.nonzero(solid)
   report.update(assembled=out.relative_to(ROOT).as_posix(),assembly=dict(source_bbox=box,common_scale=scale,destination=[x,y],body_foot_target=232,alpha_cleanup_before=removed,alpha_cleanup_after=post),tile_bbox=[int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1)],opaque_area_ratio=float(solid.sum()/base.sum()),black_iou_with_base=float(np.logical_and(solid,base).sum()/np.logical_or(solid,base).sum()),inspection=inspect)
   if inspect['frames'][0]['edge_pixels']:report['failures'].append('Cell edge contact')
   if inspect['frames'][0]['foot_delta']!=0:report['failures'].append('Body foot not232')
   if solid.sum()<base.sum()*1.1:report['failures'].append('Opaque silhouette area below1.1x base')
 report['pass_all']=not report['failures'];dump(folder/f'attempt{j["attempt"]}-qa.json',report)
 exact=folder/'exact-prompts.json';prompts=load(exact) if exact.exists() else {};prompts[dest.name]=j['prompt'];dump(exact,prompts)
 p=SOURCE/'generation-calls.json';calls=load(p) if p.exists() else [];calls.append(report);assert len(calls)<=70;dump(p,calls)
 print(json.dumps({k:report.get(k) for k in ('asset','attempt','pass_all','failures','opaque_area_ratio')},ensure_ascii=False))

def chosen():
 result={}
 for r in FORMS:
  candidates=[load(p) for p in sorted((SOURCE/r['id']).glob('attempt*-qa.json')) if load(p)['pass_all']]
  if candidates:result[r['id']]=candidates[-1]
 return result

def selected_reference():
 m=load(old.SOURCE/'manifest.json');board=Image.new('RGB',(960,520),'#262a30');d=ImageDraw.Draw(board)
 for i,asset in enumerate(old.UNITS):
  raw=ROOT/m['chosen'][asset+'_tier2'];r=load(raw.with_name(raw.stem+'-qa.json'));fit_paste(board,Image.open(ROOT/r['assembled']),(i*240,35,240,420));d.text((i*240+8,465),['모리 A','모리 B','벙벙 A','벙벙 B'][i],font=font(18),fill='white')
 board.save(ROOT/'tmp/v140_promotion/concept2/selected-tier2-reference.png')

def wrap(draw,text,x,y,width,size=16,fill='white'):
 line='';f=font(size)
 for ch in text:
  if draw.textlength(line+ch,font=f)>width:
   draw.text((x,y),line,font=f,fill=fill);line='';y+=size+6
  line+=ch
 if line:draw.text((x,y),line,font=f,fill=fill)
 return y+size+6

def all_choices(rules):
 result=chosen()
 m=load(old.SOURCE/'manifest.json')
 for asset in old.UNITS:
  raw=ROOT/m['chosen'][asset+'_tier2'];result[asset]=load(raw.with_name(raw.stem+'-qa.json'))
 return result

def comparisons(rules,choices):
 for species in ORDER:
  if species in ('spore_healer','bridge_troll'):continue
  forms=[r for r in rules.values() if r['monster_id']==species]
  board=Image.new('RGB',(960,870),'#303944');d=ImageDraw.Draw(board)
  d.text((16,10),NAMES[ORDER.index(species)]+' / 2단계(과감) 승급 시안',font=font(24),fill='white')
  tiles=[first_frame(old.live()[species]['directions']['SE'])]+[Image.open(ROOT/choices[r['id']]['assembled']).convert('RGBA') for r in forms]
  titles=['기본형']+[('A · ' if i==0 else 'B · ')+r['display_name'] for i,r in enumerate(forms)]
  for i,(tile,title) in enumerate(zip(tiles,titles)):
   x=i*320;d.text((x+14,55),title,font=font(19),fill='#f1c77e');fit_paste(board,tile,(x+16,95,288,288))
   if i:wrap(d,forms[i-1]['role_summary'],x+15,390,290,17)
   d.text((x+18,475),'128px',font=font(15),fill='#c6ccd5');fit_paste(board,tile,(x+24,510,128,128))
   # A pale backing ensures the black silhouette remains readable.
   d.rectangle((x+168,510,x+296,638),fill='#aeb8bf');fit_paste(board,silhouette(tile),(x+168,510,128,128))
   if i:wrap(d,'강화: '+forms[i-1]['skill_upgrade']['skill_display_name']+' / 구현('+forms[i-1]['implementation_grade']+')',x+15,680,290,16)
  wrap(d,'모든 수치는 초안 · 원본→균등 배치만 · 256칸 / 발232 / 런타임 미연결 · 애니메이션·초상 제작 전 사용자 확인',16,802,930,16,fill='#c6ccd5')
  board.save(OUT/f'{species}-comparison.png')
 # Three overview boards, all16 species and32 promotion forms; dimensions stay <=960.
 for page,(start,end) in enumerate(((0,6),(6,11),(11,16)),1):
  count=end-start;board=Image.new('RGB',(960,60+count*146),'#303944');d=ImageDraw.Draw(board)
  d.text((14,8),f'승급 전체 보기 {page}/3 · 기본형 → A → B · 2단계(과감)',font=font(23),fill='white')
  for row,species in enumerate(ORDER[start:end]):
   y=55+row*146;rs=[r for r in rules.values() if r['monster_id']==species]
   tiles=[first_frame(old.live()[species]['directions']['SE'])]+[Image.open(ROOT/choices[r['id']]['assembled']) for r in rs]
   for col,tile in enumerate(tiles):
    x=col*320;fit_paste(board,tile,(x+2,y+2,136,136));title=NAMES[ORDER.index(species)]+' 기본형' if col==0 else ('A ' if col==1 else 'B ')+rs[col-1]['display_name'];wrap(d,title,x+142,y+10,174,17,fill='#f1c77e')
    if col:wrap(d,rs[col-1]['role_summary'],x+142,y+58,174,13)
   d.line((0,y+144,960,y+144),fill='#53606b')
  board.save(OUT/f'overview-{page}.png')
 # Five contact sheets make every new128px view and black silhouette directly reviewable.
 for page in range(5):
  board=Image.new('RGB',(960,940),'#303944');d=ImageDraw.Draw(board)
  for i,r in enumerate(FORMS[page*6:page*6+6]):
   report=choices[r['id']];tile=Image.open(ROOT/report['assembled']);x=i%3*320;y=i//3*470
   d.text((x+8,y+7),r['display_name'],font=font(19),fill='#f1c77e');fit_paste(board,tile,(x+45,y+35,230,230))
   d.text((x+12,y+270),'128px / 검은 실루엣',font=font(14),fill='white');fit_paste(board,tile,(x+16,y+295,128,128));d.rectangle((x+170,y+295,x+298,y+423),fill='#aeb8bf');fit_paste(board,silhouette(tile),(x+170,y+295,128,128))
   d.text((x+12,y+432),f"면적{report['opaque_area_ratio']:.2f}배 · 발232 · 경계0",font=font(14),fill='#c6ccd5')
  board.save(OUT/f'qa-contact-{page+1}.png')

def disposition():
 marker='## 0183c 사용자 선택 확정 — 2026-11-10'
 text='''## 0183c 사용자 선택 확정 — 2026-11-10

**2단계(과감) 선택. 3단계4컷은 미선택(사용자 2026-11-10: 2단계 선택), 재사용 금지·삭제 금지.** 모리·벙벙2단계4컷만 이후 제작의 확정된 강도/외형 참조다. 현재 시안이 런타임 활성화되었다는 뜻은 아니다.

나머지14종28형태의 새 설계·2단계 콘셉트는 [concept3](concept3/README.md)에 있다. 사용자 개별 시안 확인 대기이며 애니메이션·초상은 제작하지 않았다. 아래0183/0183b 기록은 역사 자료로 보존한다.

'''
 for path in (old.OLD/'README.md',old.SOURCE/'README.md'):
  current=path.read_text(encoding='utf-8')
  if marker not in current:path.write_text(text+current,encoding='utf-8')
 m=load(old.SOURCE/'manifest.json');m.update(status='TIER2_SELECTED_0183C',selection_date='2026-11-10',selected_intensity=2,selected_concepts=[k+'_tier2' for k in old.UNITS],unselected_reuse_forbidden=[k+'_tier3' for k in old.UNITS],chosen_note='chosen preserves historical technical-QA candidates at BOTH tiers; current user selection is selected_concepts only.');dump(old.SOURCE/'manifest.json',m)
 for asset in old.UNITS:
  for tier in (2,3):
   p=old.SOURCE/f'{asset}_tier{tier}'/'SOURCE.md';current=p.read_text(encoding='utf-8')
   status='선택(사용자 2026-11-10: 2단계 선택)' if tier==2 else '미선택(사용자 2026-11-10: 2단계 선택)'
   if marker not in current:p.write_text(marker+'\n\n- Disposition: '+status+'\n- Reuse allowed: '+('true (concept reference only; runtime remains disabled)' if tier==2 else 'false')+'\n- 삭제 금지. 아래 생성 당시의 선택 대기 기록은 역사 자료이다.\n\n'+current,encoding='utf-8')
 print('Tier2 selected; tier3 preserved and reuse-forbidden.')

def design():
 monsters={**load(ROOT/'data/monsters.json'),**load(ROOT/'data/v130r/monsters_new.json')};skills={**load(ROOT/'data/skills.json'),**load(ROOT/'data/v130r/skills_new.json')}
 specializations={**load(ROOT/'data/specializations.json'),**load(ROOT/'data/v130r/specializations_new.json')}
 previous=load(ROOT/'data/v140/evolution_rules_new.draft.json');existing={k:v for k,v in previous.items() if v['monster_id'] in ('spore_healer','bridge_troll')}
 rules={};authored={r['id']:r for r in FORMS}
 for species in ORDER:
  candidates=[copy.deepcopy(v) for v in existing.values() if v['monster_id']==species] if species in ('spore_healer','bridge_troll') else [copy.deepcopy(r) for r in FORMS if r['monster_id']==species]
  for i,r in enumerate(candidates):
   if species in ('spore_healer','bridge_troll'):
    sid=r['skill_upgrade']['skill_id'];r['skill_upgrade']['baseline']=skills[sid]['description']+f" CD{skills[sid]['cooldown']}초·마나{skills[sid]['cost_mana']}.";r['skill_upgrade']['skill_display_name']=skills[sid]['display_name'];r['skill_upgrade']['baseline_data']=skills[sid]
    r['implementation_grade']='나';r['behavior_axis']={'spore_healer_rescue_lantern':'이동 왕진','spore_healer_shelter_cap':'고정 정화 거점','bridge_troll_queue_plank':'밀집 길목 도발','bridge_troll_shelter_plank':'전방 이동 호위'}[r['id']]
    r['implementation_rules']=r['minimal_ai_rules'];r['implementation_note']='0183b 행동·스킬 초안 유지. 이동/대기 우선도 확장이 있어 수치만 변경하는 (가)로 분류하지 않는다.'
   else:
    sid=r.pop('skill_id');assert sid in monsters[species]['skill_slots']
    r['skill_upgrade']=dict(skill_id=sid,skill_display_name=skills[sid]['display_name'],baseline=r.pop('baseline'),baseline_data=skills[sid],summary='초안: '+r.pop('delta'),draft_parameters=r.pop('parameters'))
    r['implementation_rules']=r.pop('minimal_rules');r['minimal_ai_rules']=r['implementation_rules'];r['ai_behavior']='NEW_PROMOTION_RULES_REQUIRED';r['role_tag']=r['branch'];r['needs_new_ai']=True
    r.update(stage=1,required_level=3,required_flags=['campaign_chapter_two_started'],cost=dict(gold=120 if i==0 else 140,mana=60 if i==0 else 80,infamy=20),draft_status='DRAFT_NOT_CONNECTED',balance_note='모든 수치 초안 — 밸런스 미확정, 게임 미연결',nominal_join_day_draft=JOINS[ORDER.index(species)],unlock_day=max(12,JOINS[ORDER.index(species)]+4),unlock_policy_draft='max(12, actual_join_day + 4); nominal day is fallback only',integration_note='설계 초안 전용. 새 스킬ID 없음. 기존 skill_id 한 개의 조건부 확장만 정의하며 코드·런타임 미연결.')
    if i==1:r['required_bond']=25
   r['appearance_status']='TIER2_SELECTED_STRENGTH_CONCEPT_REVIEW_PENDING_0183C' if species not in ('spore_healer','bridge_troll') else 'TIER2_SELECTED_0183C'
   r['appearance_intensity']='2단계(과감)';r['scale_draft']=1.20 if species=='spore_healer' else 1.15 if species=='bridge_troll' else 1.18 if species in LARGE else 1.23
   r['behavior_group']=next((k for k,ids in SHARED_BEHAVIOR_GROUPS.items() if r['id'] in ids),r['behavior_axis'])
   r['specialization_reference']={k:dict(display_name=v['display_name'],effect=v.get('short_effect',v.get('description',''))) for k,v in specializations.items() if v.get('monster_id')==species}
   assert len(r['specialization_reference'])==2
   # These accepted visual variants keep the requested behavioral axis and tier2 strength.
   visual_variants={
    'kobold_scout_thousand_tracks':'시안 채택 세부: 두건은 챙 넓은 뾰족 환술사 모자+후드 망토로 해석했다. 원정 선장의 삼각 모자/수직 코트와 더 명확히 구별되고 등불 장대를 유지한다.',
    'crumpled_map_paper_crane_flight':'시안 채택 세부: 통상 종이학 대신 허용된 종이용형 접기를 택했다. 뾰족하게 접힌 머리/가슴·큰 접이 날개가 한 칸에서 더 큰 면적과 A의 펼친 설계도와의 차이를 만든다.',
    'curse_doll_plush_guardian':'시안 채택 세부: 누비를 밖에 태우는 대신 곰 인형 안에 든 내장형으로 읽는다. 별도 작은 승객을 줄여128px에서도 단추 얼굴·패치워크 곰·하트가 읽히게 한다.'}
   if r['id'] in visual_variants:r['concept_visual_variant']=visual_variants[r['id']]
   if species=='kobold_scout':r['combat_sheet_requirement']='A: 원정 전용 역할에는 불필요. 향후 방어 복귀 연출 재사용 시 별도 제작 판단.' if i==0 else 'B: 방어 복귀 시 사용하므로 후속 SE/NE 전투 시트 필요. 이번에는 콘셉트 한 컷만.'
   rules[r['id']]=r
 dump(ROOT/'data/v140/evolution_rules_new.draft.json',rules)
 # Draft profiles preserve rejected0183 and unselected0183b history as inactive records.
 profile_path=ROOT/'data/v140/unit_visual_profiles_new.draft.json';profiles=load(profile_path)
 profiles['status']='DRAFT_0183C_USER_CONCEPT_REVIEW_PENDING';profiles['runtime_connection']=False
 for key,v in profiles['concept_candidates'].items():
  v.update(enabled=False,runtime_connection=False,reuse_allowed=key.endswith('_tier2'),selection_status='SELECTED_TIER2_2026-11-10' if key.endswith('_tier2') else 'UNSELECTED_TIER3_REUSE_FORBIDDEN_2026-11-10')
 prior=profiles.get('promotion_concept_profiles',{})
 profiles['promotion_concept_profiles']={k:dict(monster_id=r['monster_id'],enabled=False,runtime_connection=False,pivot=[128,232],cell_size=[256,256],size_class='LARGE' if r['monster_id'] in LARGE else 'SMALL',scale_draft=r['scale_draft'],intensity=2,selection_status=r['appearance_status'],source_image=prior.get(k,{}).get('source_image'),concept_cell=prior.get(k,{}).get('concept_cell')) for k,r in rules.items()};dump(profile_path,profiles)
 criteria='''# V1.4.0 승급 설계 — 0183c / 2026-11-10

## 외형 기준 — 사용자 선택: 2단계(과감)

**0183 미채택(사용자 2026-11-10: 변화가 약함), 재사용 금지. 0183b의 2단계(과감)를 선택했으며 3단계는 미선택·재사용 금지, 삭제하지 않는다.** 모리·벙벙의 선택된 네 시안은 유지한다. 기존의 “원래 복장/실루엣 대부분 유지” 제한과 기존 ai_behavior 재사용 요구는 폐기한다. 기준선은 현재 게임의 승급6종(갑옷·방패·로브·약병·중갑·창·열쇠방패·깃털망토·마력 오라)이며 이 수준 이상의 등급 상승을 보여야 한다.

1. **실루엣:**128px 검은 실루엣에서도 기본형과 확연히 다르게 한다. 머리/갓, 몸통 의상, 무기/도구, 등/어깨, 동반 소품 중4개 이상을 바꾼다.
2. **크기:**기본형보다256칸을 더 채운다. scale 초안1.15~1.30, 발232·경계접촉0. 무리/탈것도 한 칸이며 넓은 장비를 포함해 균등 배치한다.
3. **등급:**천→갑옷/로브/보석, 나무→철/돌/수정으로 재질을 올리고 빛나는 포인트1개 이상을 둔다.
4. **태도:**성격은 남기되 자세·표정에 당당함과 노련함이 보인다. 벙벙의 순한 눈매도 유지한다.
5. **정체성:**주조색·대표 모티프·얼굴형 중2~3개만 유지한다. 나머지는 과감히 바꾼다. 녹녹B의 파랑/보라 불꽃은 사용자 방향에 따른 허용 변화이며 크림 촛농 얼굴은 유지한다.
6. **분기:**보조색과 실루엣 축을 다르게 한다(높은 수직형 대 넓은 수평형 등). 색 차이만으로 구별하지 않는다.
7. **톤:**귀엽고 따뜻함,0147 재제작의 화풍·채도·왼쪽 위 광원 유지. 잔혹/공포 묘사 금지.

수치·비용·날짜·scale은 **모두 초안**이다. 아래 데이터는 어떤 코드도 읽지 않는 새 초안이다. 각 종의 기존 스킬 하나에서 행동을 확장하며 새 스킬ID는 만들지 않는다. **(가)** 기존 스킬 수치만, **(나)** 기존 로직 소폭 확장(조건/대상/기존 효과 추가), **(다)** 신규 상태·경로·결산·연결 로직. AI뿐 아니라 전투/원정의 실제 구현량으로 분류한다. NEW_PROMOTION_RULES_REQUIRED는 기존 동작명이 아니라 미구현 표시이다.

'''
 lines=[criteria,'## 32형태 한눈에 보기 (행동·등급·수치는 초안)','','| 종 | 분기 | 이름 / 행동 한 줄 | 구현 |','|---|---|---|---|']
 for species in ORDER:
  for i,r in enumerate([r for r in rules.values() if r['monster_id']==species]):lines.append(f"| {NAMES[ORDER.index(species)]} `{species}` | {'AB'[i]} | **{r['display_name']}** — {r['role_summary']} | ({r['implementation_grade']}) |")
 lines+=['','## 근거·해금·특화와의 조합','','기본9종의 소유 스킬은 `data/monsters.json`·`data/skills.json`, 추가종은 `data/v130r/monsters_new.json`·`skills_new.json`에서 확인했다. 두 특화 파일도 대조했다. 실제 전투 상수는 읽기 전용으로 `CombatSceneController.gd`·`V130RMonsterSkills.gd`를 확인했다. 공식명은 **석맥 파동**이며 특화 설명의 “석상 파동” 표기와 구별한다. JSON의 baseline_data는 기존 스킬 레코드 원문 사본이다. 현재 신종 데이터의 design_only 표기는 역사 값이므로 실행 구현 존재 여부와 구별한다.','','모든 분기는Lv3·챕터2 시작 플래그·금화100~140/마나40~100/악명20 범위를 유지한다. unlock_day는 **max(12, 실제 합류일+4)**이며 기록된 명목일은 대체값이다. 계약종은 실제 계약 합류일을 우선한다. 한 종당 유대25 조건은 최대 한 분기에만 둔다. 특화는 범위/시간/단일 효과의 조정, 승급은 행동 축의 변화다. 기존 특화 보너스와 새 효과는 동일 상태의 최대값/상한을 사용해 이중 보상을 막는다.','','로로A는 원정 결산 지원용이다. 원정 참여 명단·경험치 정산 연결은 후속 구현(다)이며 방어에 없는 동안 전투 시트가 필요하지 않다. 로로B는 방어 복귀 시 다중 가짜 경로를 써야 하므로 후속 전투 시트가 필요하다. 이번 두 시안은 역할 선택용 한 컷만이다.','','## 형태별 설계 (모든 수치 초안)']
 for r in rules.values():
  su=r['skill_upgrade'];lines+=['',f"### {r['display_name']} / `{r['id']}`",'',f"- 이름: 한국어 **{r['display_name']}** / English **{r['display_name_en']}** / 简体中文 **{r['display_name_zh_CN']}**",f"- 행동 한 줄: **{r['role_summary']}**",f"- 역할/AI: `{r['role_tag']}` / `{r['ai_behavior'] or '기본 AI + 아래 확장'}`. 구현 등급 **({r['implementation_grade']})**, 신규 규칙은 후속 구현이다.",f"- 기존 스킬 하나: `{su['skill_id']}` **{su['skill_display_name']}**. 기준: {su['baseline']}",f"- 강화 초안: {su['summary']}",'- 최소 규칙:']
  lines += ['  '+str(i+1)+'. '+v for i,v in enumerate(r['implementation_rules'])]
  lines += [f"- 능력치 배율 초안: {json.dumps(r['stat_multipliers'],ensure_ascii=False)}. 비용 초안: 금화{r['cost']['gold']} / 마나{r['cost']['mana']} / 악명20"+(' / 유대25.' if r.get('required_bond') else '. 유대 조건 없음.'),f"- 해금 초안: Lv3, 챕터2 시작, 명목 합류{r['nominal_join_day_draft']}일 → unlock_day {r['unlock_day']}; 실제 합류일+4와12 중 큰 값으로 재계산.",f"- 외형 지시문(2단계): {r['appearance_direction']} 256칸·발232·경계0, scale 초안{r['scale_draft']}, 귀엽고 따뜻한0147 재질/채도/광원."]
  if r.get('combat_sheet_requirement'):lines+=['- 전투 시트 판단: '+r['combat_sheet_requirement']]
  lines+=['- 기존 특화 대조: '+' / '.join(v['display_name']+' — '+v['effect'] for v in r['specialization_reference'].values())]
  if r.get('concept_visual_variant'):lines+=['- '+r['concept_visual_variant']]
 lines+=['','## 행동 중복 점검표','','같은 주 행동의 재표현으로 수를 쪼개지 않고 효과의 트리거·대상·결과를 함께 비교했다. 공통 둔화/도발은 보조 효과이며 선택 화면의 주 행동과 구분한다. 각 세부 축은1형태·1종이며, 가장 가까운 묶음인 잘못된 목표 유도(로로B/꼬깃A), 아군 운송(꼬깃B/파파B), 적 줄 밀기(돌콩B/두둠B), 지역 둔화(퐁당B/느릿B)는 각각2종이다. 단일 사냥은 루미A의 지속 표식 사격/쉿B의 잠복 후방 일격, 텅텅B의 적 공격을 받아내는 결투 억류로 트리거·목적이 다르다.','','| 행동의 축 | 형태 수 | 종 수 | 형태 |','|---|---:|---:|---|']
 for group in dict.fromkeys(r['behavior_group'] for r in rules.values()):
  group_rules=[r for r in rules.values() if r['behavior_group']==group]
  lines.append(f"| {group} | {len(group_rules)} | {len({r['monster_id'] for r in group_rules})} | "+' / '.join(r['display_name'] for r in group_rules)+' |')
 counts=Counter(r['implementation_grade'] for r in rules.values());lines+=['','### 구현 등급 집계 (초안)','','| 등급 | 형태 수 | 의미 |','|---|---:|---|']
 for grade,meaning in [('가','기존 수치만 변경'),('나','조건/대상/기존 효과를 확장'),('다','새 상태·경로·결산·연결 로직')]:lines.append(f'| ({grade}) | {counts[grade]} | {meaning} |')
 lines+=['',f"합계32형태. 단순 수치형을 억지로 만들지 않아 (가)는{counts['가']}개이며 구현 부담을 숨기지 않았다.",'','## 방향 조정·제작 경계','','헤드의28행동 축은 유지했다. 쉿A는 이미 있는 악몽 특화의 적중 광역과 구별하도록 은신 해제 순간 자기 중심·적중 없는 공포로 구체화했다. 찍찍단A는 기존100% 회수/회수금 특화와 겹치지 않도록 생존 도둑 조기 압수로 구체화했다. 돌콩A·텅텅A·파파A·녹녹A는 강화 스킬 ID 하나에만 발동 부가 규칙을 넣고 다른 기존 스킬의 상시 수치/CD는 유지한다. 퐁당A의 강한 적은 정예 속박과 보스 저항 시 약한 둔화로 분리했으며 면역을 무시하지 않는다. 쉿B의 한 방은 높은 첫타 피해의 플레이 목적이며 보스 즉사는 아니다.','','이번은14종28전신 콘셉트와 비교판만이다. 모리·벙벙의0183b2단계4컷을 재사용하고3단계4컷은 미선택·재사용 금지로 보존한다. 애니메이션·초상·런타임 연결·Godot·CURRENT 갱신·push·태그·main 수정은 하지 않는다. 다음: **사용자 시안 확인 대기**.']
 (ROOT/'docs/design/v140/V140_PROMOTION_DESIGN.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
 print(json.dumps(dict(forms=len(rules),implementation_counts=dict(counts)),ensure_ascii=False))

def finish():
 rules=load(ROOT/'data/v140/evolution_rules_new.draft.json');choices=all_choices(rules);missing=[r['id'] for r in FORMS if r['id'] not in choices]
 calls=load(SOURCE/'generation-calls.json')
 for record in calls:
  record['generated_date']=datetime.fromtimestamp(Path(record['generated_path']).stat().st_mtime,timezone(timedelta(hours=9))).date().isoformat()
  q=ROOT/record['source'];dump(q.with_name(q.stem+'-qa.json'),record)
 dump(SOURCE/'generation-calls.json',calls)
 for r in FORMS:
  folder=SOURCE/r['id'];images=sorted(folder.glob('*.png'))+sorted((folder/'assembled').glob('*.png'));prompts=[]
  for im in images:
   if im.parent.name=='assembled':
    prompt=im.with_suffix('.processing.txt');prompt.write_text('Derived concept cell: uniform Lanczos resize and translation to body foot232; alpha1..8 edge-noise cleanup. No recolor, morphology, background removal or extra drawing. Exact source prompt and all geometry are recorded in the corresponding attempt QA JSON.\n',encoding='utf-8')
   else:prompt=im.with_name(im.stem+'-prompt.txt')
   prompts.append(prompt)
  dates=[v for v in calls if v['asset']==r['id']];date=dates[0]['generated_date']
  dest,content,_=provenance.render(images,prompts,[],folder/'SOURCE.md','1.4.0',date,'0183c tier2 bold concept only, USER_CONCEPT_REVIEW_PENDING. Native transparent original copied byte-for-byte; actual alpha and SHA in attempt QA. Derived cell: uniform Lanczos resize, placement foot232, alpha1..8 cleanup only. No color/shape filter, background removal, external generator, paid API, animation, new portrait or runtime connection. References: current basic bible and SE/NE sprite, existing six promotions, user-selected0183b tier2 four concepts. Exact prompts in exact-prompts.json. Runtime image path N/A: source-only provenance, current repository-policy unsupported.',source_only=True)
  content+='\n## Generation history (KST)\n\n'+ '\n'.join(f"- {v['generated_date']}: `{Path(v['source']).name}` — "+('QA pass; candidate' if v['pass_all'] else 'Rejected: '+', '.join(v['failures'])) for v in dates)+'\n'
  dest.write_text(content,encoding='utf-8')
 profiles_path=ROOT/'data/v140/unit_visual_profiles_new.draft.json';profiles=load(profiles_path)
 for key,r in choices.items():
  p=profiles['promotion_concept_profiles'][key];p.update(source_image=r['source'],concept_cell=r['assembled'])
 dump(profiles_path,profiles)
 manifest=load(SOURCE/'manifest.json');manifest.update(status='partial' if missing else 'CONCEPTS_READY_USER_REVIEW_PENDING',forms=[rules[r['id']] for r in FORMS],chosen={r['id']:choices[r['id']]['source'] for r in FORMS if r['id'] in choices},missing=missing,actual_generation_count=len(calls));dump(SOURCE/'manifest.json',manifest)
 metrics=[{k:choices[r['id']].get(k) for k in ('asset','source','alpha_min','alpha_max','opaque_area_ratio','black_iou_with_base','tile_bbox','inspection')} for r in FORMS if r['id'] in choices]
 summary=dict(status='partial' if missing else 'success',generation_count=len(calls),new_concepts=28-len(missing),retained_tier2_concepts=4,missing=missing,implementation_counts={g:sum(r['implementation_grade']==g for r in rules.values()) for g in ('가','나','다')},behavior_group_counts=dict(Counter(r['behavior_group'] for r in rules.values())),maximum_species_per_shared_behavior=2,concepts=metrics,runtime_connection=False,full_review='NOT_REQUESTED',visual_review='PENDING')
 dump(SOURCE/'qa-summary.json',summary)
 if not missing:comparisons(rules,choices)
 (OUT/'REVIEW.md').write_text('# 0183c 승급 시안 — 사용자 확인 대기\n\n'+ '\n'.join(f'- [전체 보기{i}](overview-{i}.png)' for i in range(1,4))+'\n\n'+ '\n'.join(f'- [{NAMES[ORDER.index(s)]}](%s-comparison.png)'%s for s in ORDER if s not in ('spore_healer','bridge_troll'))+'\n\n2단계 강도는 사용자 선택 완료. 이번28형태의 개별 외형과 행동은 사용자 확인 대기. 애니메이션·초상은 다음 작업.\n',encoding='utf-8')
 print(json.dumps({k:v for k,v in summary.items() if k!='concepts'},ensure_ascii=False))

def verify():
 rules=load(ROOT/'data/v140/evolution_rules_new.draft.json');calls=load(SOURCE/'generation-calls.json');manifest=load(SOURCE/'manifest.json');profiles=load(ROOT/'data/v140/unit_visual_profiles_new.draft.json')
 assert len(rules)==32 and len(manifest['chosen'])==28 and not manifest['missing'];assert len(calls)<=70
 monsters={**load(ROOT/'data/monsters.json'),**load(ROOT/'data/v130r/monsters_new.json')};owners=Counter()
 for r in rules.values():
  assert r['id'].startswith(r['monster_id']+'_') and re.fullmatch('[a-z0-9_]+',r['id']);assert r['skill_upgrade']['skill_id'] in monsters[r['monster_id']]['skill_slots']
  assert len(r['stat_multipliers'])<=2 and all(1.04<=v<=1.20 for v in r['stat_multipliers'].values());assert 100<=r['cost']['gold']<=140 and 40<=r['cost']['mana']<=100 and r['cost']['infamy']==20
  assert r['required_level']==3 and r['unlock_day']==max(12,r['nominal_join_day_draft']+4);assert 2<=len(r['implementation_rules'])<=3
 for species in ORDER:
  rs=[r for r in rules.values() if r['monster_id']==species];assert len(rs)==2;assert sum('required_bond' in r for r in rs)<=1
 assert max(Counter(r['role_summary'] for r in rules.values()).values())<=2
 assert max(Counter(r['behavior_group'] for r in rules.values()).values())<=2
 for key,raw in manifest['chosen'].items():
  folder=SOURCE/key;report=load((ROOT/raw).with_name(Path(raw).stem+'-qa.json'));assert report['pass_all']
  assert report['alpha_min']==0 and report['alpha_max']==255 and report['opaque_area_ratio']>=1.10
  assert report['inspection']['frames'][0]['edge_pixels']==0 and report['inspection']['frames'][0]['foot_delta']==0
  doc=(folder/'SOURCE.md').read_text(encoding='utf-8')
  for field in ('Generation model: GPT internal image generation','Generated date:','Target version: 1.4.0','Runtime image path: N/A'):assert field in doc
  owners.update(re.findall(r'^- Source image path: (.+)$',doc,re.M))
  for name,prompt in load(folder/'exact-prompts.json').items():
   record=next(c for c in calls if c['source']==(folder/name).relative_to(ROOT).as_posix());assert sha(folder/name)==record['sha256'];assert prompt==load(OUT/'jobs'/f'{key}-attempt{record["attempt"]}.json')['prompt']
  for file in folder.rglob('*.png'):assert owners[file.relative_to(ROOT).as_posix()]==1
 assert len(profiles['promotion_concept_profiles'])==32 and all(not p['enabled'] and not p['runtime_connection'] and p['source_image'] and p['concept_cell'] for p in profiles['promotion_concept_profiles'].values())
 for key in old.UNITS:
  text=(old.SOURCE/(key+'_tier3')/'SOURCE.md').read_text(encoding='utf-8');assert '미선택(사용자 2026-11-10: 2단계 선택)' in text and 'Reuse allowed: false' in text
 comparisons_files=list(OUT.glob('*-comparison.png'))+list(OUT.glob('overview-*.png'));assert len(comparisons_files)==17 and all(max(Image.open(p).size)<=960 for p in comparisons_files)
 changed=subprocess.check_output(['git','diff','--name-only',START],cwd=ROOT,text=True).splitlines()+subprocess.check_output(['git','ls-files','--others','--exclude-standard'],cwd=ROOT,text=True).splitlines()
 allowed={'tools/run_v140_promotion_concept3.py','data/v140/evolution_rules_new.draft.json','data/v140/unit_visual_profiles_new.draft.json','docs/design/v140/V140_PROMOTION_DESIGN.md','docs/handoff/V140_PROMOTION_DESIGN_ART_PILOT_2026-11-10.md'}
 for p in changed:assert p in allowed or p.startswith('assets/source/imagegen/v140_promotion/concept3/') or (p.startswith('assets/source/imagegen/v140_promotion/') and (p.endswith('/SOURCE.md') or p.endswith('/README.md') or p.endswith('/manifest.json'))),p
 # Prior PNG blobs must be preserved, including all unselected and rejected candidates.
 for p in changed:
  if p.endswith('.png'):assert p.startswith('assets/source/imagegen/v140_promotion/concept3/'),p
 result=dict(status='PASS',forms=32,generated_concepts=28,generation_count=len(calls),native_alpha='28/28',foot232='28/28',edge_zero='28/28',provenance_images=len(owners),comparison_boards=17,implementation_counts={g:sum(r['implementation_grade']==g for r in rules.values()) for g in ('가','나','다')},duplicate_behavior_max=max(Counter(r['role_summary'] for r in rules.values()).values()),shared_behavior_group_max=max(Counter(r['behavior_group'] for r in rules.values()).values()),old_png_changes=0,prohibited_changes=0,godot='NOT_RUN',full_review='NOT_REQUESTED',source_policy='UNSUPPORTED_SOURCE_ONLY')
 dump(SOURCE/'verification.json',result);print(json.dumps(result,ensure_ascii=False))

if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('mode',choices=['prepare','selected-reference','design','job','accept','finish','verify','disposition']);p.add_argument('--asset');p.add_argument('--attempt',type=int,default=1);p.add_argument('--job');p.add_argument('--generated');a=p.parse_args()
 if a.mode=='prepare':prepare()
 elif a.mode=='selected-reference':selected_reference()
 elif a.mode=='design':design()
 elif a.mode=='job':print(json.dumps(job(a.asset,a.attempt),ensure_ascii=False))
 elif a.mode=='accept':accept(a.job,a.generated)
 elif a.mode=='finish':finish()
 elif a.mode=='disposition':disposition()
 else:verify()
