# 0189b / 1.4.0 승급 연결 뒤 절반·4.5단계 마감

## 범위·기준
- 기준 `2f45a6217ad529225876799356b035d6d07557ac`(0189a), 시작 clean. 0189a 미완료1회차 종0, 계약5종10형태만 남아 있었다.
- 0189a 인계·이 대화의0189a/0189b 지시·승급 설계 A7/4.5절을 적용. 지정 `_orchestra/tasks/done/0189a-v140-stage45-promotion-link-run1.md`는 작업트리/상위 작업 루트에 없었다.
- `codex/v140` 한 곳, 로컬 영어 종별5커밋. main9201b526·origin/main d0e9436f 차이는 승인 상태로 유지, 원격 최신성 미조회. fetch/push/태그/main 수정·merge/rebase/배포0.
- 종별 커밋: 모리 `d8c797e7` / 돌콩 `d41b5a09` / 두둠 `706ba446` / 루미 `ce69b015` / 미미 `3eb87ab8`. 전수 경계 `25faaf09`, 짧은 전투 대조 `865fb108`.
- 새 그림/재채색/형태/scale/SOURCE/효과음 변경0. 0189a의32형태 시트·초상·프로필·선택·1.5초 연출을 재사용, 초안 능력치/비용/해금 변경0.

## 계약10형태 구현·최소 경계
기존 native 스킬 준비→재검증→마나→효과→CD/특화/연출 경로를 보존하고 효과 실행 전 승급 층만 교체했다. 전투 상태는 RefCounted/Unit 메타데이터이며 저장에 캐시하지 않는다.

| 형태 | 효과·수치·경계 |
|---|---|
|야간 구조대장 모리|배치3칸·HP70% 미만 최저 다른 아군, 같은 방 호위 허용·가까운 빈 길 선택. 포자 재생46/대상수 유지·CD6, 기존 성장/특화 회복 배율 유지.|
|버섯 성소 모리|배치점 복귀 우선. 같은 방 부상/약화가 있을 때만 native 정화24·1개·CD10, 건강한 방 무소모.|
|성벽 거인 돌콩|native 수호8초 DEF+5/25% 감소·고정. 임시 경로 점유1칸/몸 폭 최대1.5칸, 전체 연결과 각 문 앞 접근점 보존 시만 생성. 아군·비행 통과, 사망/만료 제거·목표 문 대체. 자세 중 파동 범위만180→230(더 큰 기존 특화 범위는 유지).|
|구름바위 돌콩|길 그래프 최대2칸, 현재 이동속도로 실제 굴림. 접촉32·일반0.75칸 안전 밀침·도착120px를 한 토큰으로 합쳐 대상당1타. 기본공격 정지·원 배치점 복귀, 보스/고정은 밀침0·기존 둔화만.|
|행진 악단장 두둠|기존 DEF+2/7초·특화 적 약화 보존, 공격간격÷1.15. 공유1.5초×4박(6초) 당시 범위의 생존 아군만 다음 기본공격×1.25 한 번,2초 만료. 큰 delta도 만료를 늦추거나 재발동하지 않음.|
|천둥 북 두둠|아군 방어/적 공격간격 장단을200px 충격파로 교체. 일반0.8초 정지·0.5칸 안전 밀침, 보스0.25초 상한/좌표 불변. 아군 없이도 자동 사용·마나14/CD11 유지.|
|보름달 저격수 루미|사거리 내 보스→정예→일반 선택, native1.65/도발6초 유지. 단일 표식 동안 본인 기본공격만×1.3·실제 공격 대상 고정, 사망/360px 이탈/6초 종료. 보스 자체 스킬/단계 경로는 먼저 실행.|
|별무리 인도자 루미|220px 가까운3명 각각×0.65·6초 별 표식·팀 피해+10%, 자기 도발0·마나18/CD8. 기존 공격 사거리·연결 길 안 후보만 우선, 강제 도발/집중 명령 우선. 사냥꾼15%와 같은 표식군 최대값, 저격수 기본30%는 별도.|
|황금 금고 미미|유인320px/6초(+기존 특화), 둔화3초×0.66/CD10/마나10 유지·자신20% 감소4초(방패 최대값). 자동 조건/실제 적 위협 거리/특화 원장도320px, 배치 범위 밖 추적 없음.|
|깜짝 상자 미미|준비 시 고른 일반1명만2.5초 격리·마나16/CD14. 피해/마법·DOT/회복/이동/공격/지연 투사체 차단, 적 목록·생존 판정 유지. 보스/용사/고정 제외·기존 유인/둔화만. 원 목표/위치 보존·빈 앞길 배출, 사망 콜백/만료/전투 종료에1회 복구, 놓친 대상 재선택0.|

스킬 마나 표시는 같은 승급 데이터로 읽어 실제 결제와 맞췄다. 보스 표식·유인 중 기존 강제 목표/단계를 취소하지 않고 자체 스킬 경로를 계속 실행한다. `pending_0189b`0, 신규32 모두 implemented이며 (나)14/(다)18이다.

## 32형태 완료 증거
`V140Stage45BTest`는0189a 실제 전투 커널22행동과 native 요청10행동을 함께 실행한다. 아래 PASS는 단순 배율 확인이 아니라 실제 HP/이동/대상/경로/상태 검사 뒤 남긴 전투 이벤트다. 모든16종 두 분기 ID가 다르며, 기존6+신규32 총38선택을 실제 비용 지불·그림 경로·초상 전환·스킵으로 검사한다. 이름 ko/en/zh_CN·종-프로필 일치·SE/NE/down 프레임·대사 초상도 전수 검사한다.

| 형태ID / 이름 | 등급 | 선택·그림·이름·연출 | 행동 기록 |
|---|---|---|---|
| `kobold_scout_expedition_captain` / 원정 선장 로로 | 다 | PASS | `expedition_settlement` PASS |
| `kobold_scout_thousand_tracks` / 천 발자국 로로 | 다 | PASS | `false_path` PASS |
| `spore_healer_rescue_lantern` / 야간 구조대장 모리 | 나 | PASS | `rescue_mend` PASS |
| `spore_healer_shelter_cap` / 버섯 성소 모리 | 나 | PASS | `sanctuary_cleanse` PASS |
| `stone_sentinel_wall_colossus` / 성벽 거인 돌콩 | 다 | PASS | `colossus_guard` PASS |
| `stone_sentinel_rolling_boulder` / 구름바위 돌콩 | 다 | PASS | `boulder_finished` PASS |
| `war_drummer_marching_maestro` / 행진 악단장 두둠 | 다 | PASS | `maestro_fourth_beat` PASS |
| `war_drummer_thunder_drum` / 천둥 북 두둠 | 나 | PASS | `thunder_shock` PASS |
| `moon_tracker_full_moon_sniper` / 보름달 저격수 루미 | 나 | PASS | `sniper_mark` PASS |
| `moon_tracker_constellation_guide` / 별무리 인도자 루미 | 다 | PASS | `constellation_marks` PASS |
| `mimic_porter_golden_vault` / 황금 금고 미미 | 나 | PASS | `golden_vault_lure` PASS |
| `mimic_porter_surprise_box` / 깜짝 상자 미미 | 다 | PASS | `surprise_swallowed` PASS |
| `rat_union_cheese_knights` / 치즈 기사단 | 다 | PASS | `living_thief_seizure` PASS |
| `rat_union_grand_union` / 대왕 쥐 연합 | 나 | PASS | `swarm_area` PASS |
| `crumpled_map_labyrinth_blueprint` / 미궁 설계도 꼬깃 | 나 | PASS | `expanded_wrong_way` PASS |
| `crumpled_map_paper_crane_flight` / 종이학 편대 꼬깃 | 다 | PASS | `crane_flight_arrived` PASS |
| `river_frog_pond_king` / 연못 대왕 퐁당 | 나 | PASS | `waterside_bind` PASS |
| `river_frog_monsoon_singer` / 장맛비 가수 퐁당 | 다 | PASS | `temporary_waterside` PASS |
| `glue_snail_castle_snail` / 성채 달팽이 느릿 | 나 | PASS | `rear_shell_guard` PASS |
| `glue_snail_rainbow_trail` / 무지개 점액 느릿 | 다 | PASS | `travelled_puddle` PASS |
| `under_bed_shadow_nightmare_captain` / 악몽 대장 쉿 | 다 | PASS | `reveal_fear` PASS |
| `under_bed_shadow_shadow_assassin` / 그림자 자객 쉿 | 다 | PASS | `charged_ambush` PASS |
| `bridge_troll_queue_plank` / 관문지기 벙벙 | 나 | PASS | `gate_taunt` PASS |
| `bridge_troll_shelter_plank` / 수호 석상 벙벙 | 나 | PASS | `escort_taunt` PASS |
| `candle_wisp_chandelier` / 샹들리에 녹녹 | 나 | PASS | `wax_splash_reveal` PASS |
| `candle_wisp_blue_soulflame` / 푸른 혼불 녹녹 | 다 | PASS | `soulflame_tick` PASS |
| `curse_doll_curse_seamstress` / 저주 재봉사 누비 | 다 | PASS | `curse_spread` PASS |
| `curse_doll_plush_guardian` / 봉제 수호 거인 누비 | 다 | PASS | `plush_stitched` PASS |
| `mole_digger_drill_foreman` / 굴착 대장 파파 | 나 | PASS | `drill_landing` PASS |
| `mole_digger_tunnel_railway` / 땅굴 철도 파파 | 다 | PASS | `railway_arrived` PASS |
| `hollow_armor_throne_paladin` / 옥좌의 성기사 텅텅 | 나 | PASS | `paladin_reassemble` PASS |
| `hollow_armor_ghost_swordmaster` / 유령 검호 텅텅 | 다 | PASS | `duel_started` PASS |

## DAY12~20 짧은 비교
- 원자료 `tmp/v140_baseline/normal_130401/days.json`, SHA256 `c181aa687c6f7baed534584b3296e6559195ff1c274b664615d0e644b760bf87`. 제품 기준29990e4c,1.3.3 당시 자연 캠페인 기록이다.
- DAY12/16/20 각각 독립 초기화. 기록의 로스터·레벨·유대·기존 특화/슬라임 승급·F1/E2/D3 건물/강화/함정·배치·지갑·왕좌 현재/최대HP·실제 웨이브 packet(9/10/11명)을 복원. 현재 선택 필드는 기본값, 기존 성장/유대/시설1.4.0 효과는 양쪽에 적용.
- 현재 off/on 두 군은 배치·지갑·웨이브·재시드(`130401+day*1000`) 동일. off는 신규 승급만0이고 기존 슬라임 승급1마리는 유지. on은 신규1/3/5마리로 전체2/4/6마리(팀 한도 준수). 실제 구매비는 빼지 않은 효과 비교이며 비용/해금/저장은 별도 통합 시험.
- on 목록: DAY12 치즈 기사단; DAY16 +성채 달팽이·연못 대왕; DAY20 +미궁 설계도·악몽 대장. 원 기록의 레벨·해금 조건 충족을 검사, 레벨/수치 튜닝0.
- 당일 필수 승급/원정 선택 게이트만 시험 준비로 통과, 보상·새 원정/칙령·다음 날 성장·재시도0. 시작 전에 기록된 웨이브와 neutral EXP예산 주입. 기존60Hz 봇/미술 생략 클래스 사용, 피해·AI·이동·결산은 제품 코드.
- 원본 난수 위치·완전한 진행 플래그/원정 모디파이어 원본은 없어 **1.3.3 전체 재현이 아니다**. 1.3.3 열은 참고, 승급 영향은 현재 off↔on에서만 계산한다. 특히 DAY12의 긴 전투는 이 제한과 기존1.4.0 변화가 포함된 관측값이며 승급 회귀로 단정하지 않는다.

| 날짜·지도 | 1.3.3 당시 HP/초(참고) | 현재 신규off HP/초 | 신규on HP/초 | 신규/전체 승급 | off→on 시간 |
|---|---:|---:|---:|---:|---:|
|12 F|1200 /111.00|1200 /344.75|1200 /344.75|1 /2|0.00초|
|16 E|1390 /75.80|1390 /73.40|1390 /74.55|3 /4|+1.15초(+1.57%)|
|20 D|1351 /146.55|1351 /129.45|1351 /130.25|5 /6|+0.80초(+0.62%)|

6전6승·왕좌 변화0, off27/on36검사 PASS·stderr0. 합격 판정/난이도 보정/전체 플레이가 아니라5단계 입력 표본이다.

## 검증·실패 처리
- 모든 Godot은 `python tools/run_v140_stage1.py <Scene>`로 직렬·격리 APPDATA·headless, GUI/캡처/Sweep0. PC 관측 최대3·소유1·각 종료0, 타 프로젝트 프로세스 조작0.
- 직접 `V140Stage45BTest`938 PASS·stderr0(전수32행동/선택/연출/구6형식+원본v5/v6 이어하기). `V140Stage45ATest`805 / Stage1 556 / Stage2A325 / Stage2B1208 / Stage3 1387 / Stage4 693 PASS.
- 관련 `BasicSupportRecoveryTest`262 / `SkillRuntimeConnectionTest`126 / `V130RStep4BattleTest`385 / `V140PromotionLegacyUITest`34 / `GrowthSupportFeedbackTest -- --growth-runtime`80 / `V122SaveProgressionTest` PASS. 저장 진행의 고의 손상 JSON 진단3개는 기존 복구 시나리오의 예상 출력, 나머지 stderr0·예상 밖 진단0.
- Python 그림/데이터는0189a와 같은 **각 파일 독립 프로세스**로2+9+6=17 PASS, py_compile·git diff --check PASS. 와일드카드 단일 프로세스 discovery는 옛 batch1 도구가 pilot2 전역 마스크를 교체하는 import 부작용 때문에4오류였고, 파일별 실행으로 재확인했다. 원본 제작 도구는 변경하지 않았다.
- `python tools/register_v140_promotions.py` 재등록 전후 현재 카탈로그 바이트 동일 PASS(SHA256 `edbd0a5bb1838ecdf19bdfa47019f43db32628a15fc88e5fd63dff79c9b449d0`). 등록 기본 상태도32개 implemented로 전환, 임시 상태가 재생성되지 않는다.
- 개발 중 함수 중복/동적 타입 선언과 시험 준비의 Dictionary/Array 혼동·특화 meta 캐시를 수정, 전투 fixture의 당일 계획 게이트/날짜·정규화·기록 웨이브를 보완하고 재검증했다. 실패 필터 추가0.
- `V131DifficultyTest`597 중589 PASS/기존 EN 단일행·가로 넘침 가정8건 동일(각4건), 새 실패0·stderr0·소유 Godot 종료0. 전체 회귀·전체 플레이·독립 종합 검수·export·업로드·새 그림/소리는 NOT_REQUESTED.

## 변경 파일
- `data/evolution_rules.json`: 계약10개 상태를 implemented로 변경(초안 수치 불변).
- `scripts/combat/V140ContractPromotionCombat.gd`: 계약10형태 전투/이동/수명주기.
- `scripts/combat/V140PromotionCombat.gd`: 계약 helper 연결·보스 자체 스킬 경로.
- `scripts/combat/V130RMonsterSkills.gd`: 격리 적 시계/행동 차단.
- `scripts/game/CombatSceneController.gd`: 기존 결제 경로의 기본 no-op 승급 검증/효과/기본공격 훅.
- `scripts/game/ApprovedBattleController.gd`: 준비/효과/AI/대상/경로·접촉·퇴장 연결.
- `scripts/game/GameRoot.gd`: 승급 마나 quote/실결제 일치.
- `scripts/systems/SpecializationEffects.gd`: 표식 최대값·확장 유인 특화 원장.
- `scripts/units/ApprovedBattleUnit.gd`: 격리·굴림/수호 고정·공격속도·회복 차단.
- `tools/register_v140_promotions.py`:32개 implemented 기본 등록·재등록 시 implemented_0189b 보존.
- `tools/tests/V130RB04Campaign.gd`: 기본 무동작인 짧은 시험 웨이브 주입 훅.
- `tools/tests/V140Stage45ATest.gd`: 계약 hook/보고 이름/분리 증거 경로·새 상태 허용, 기존 검사 유지.
- `tools/tests/V140Stage45BTest.gd`, `tools/tests/V140Stage45BTest.tscn`:32형태 완료·계약 경계 시험.
- `tools/tests/V140Stage45BBattleProbe.gd`, `tools/tests/V140Stage45BBattleProbe.tscn`:3개 기록 진입 상태 대조.
- 계획/승급 설계의 완료 상태, 본 QA, `docs/handoff/V140_STAGE45B_PROMOTION_LINK_2026-11-11.md`, `docs/handoff/CURRENT.md`.

## 가정·후속
- 새 상태/경로/박자/표식/격리는 저장하지 않는다. 기존 promotion_id와0189a 선택 필드만 유지, 옛 저장에 승급을 임의 부여하지 않는다.
- 돌콩 굴림 속도는 별도 초안이 없어 기존 move_speed를 사용. 성벽 경로 점유는 한 grid칸·몸 판정 최대1.5칸이며 우회/각 문 앞 접근을 보존한다.
- 새 언어/새 UI 화면/새 그림·효과음/승급 수치 조정0. 계약 기본 스킬과 특화는 교체 대상 한 스킬을 제외하고 기존 효과를 유지한다.
- 다음은5단계 D3~D6·3난이도 실측/수치 조정. 위 비교는1시드3날짜이며 계약 자연 영입/전체캠페인/GUI 취향 검수를 대신하지 않는다.
