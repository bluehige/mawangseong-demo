# V131 공용 타격 시스템 단계1 — 0141

## 1. 메타데이터

- 작성일: 2026-10-20 KST / 목표: 1.3.1 단계1 / WORKSTREAM_ID `V131_COMBAT_FEEL_STAGE1_0141`.
- 브랜치: `codex/v131`, 작업트리 `C:/Users/blueh/Documents/Codex/2026-10-11/task-2/mawangseong-v131`.
- 세션 기준 SHA: `4c92d67a3f7cf1c4515e22e4d33f182465909570` (0140 승인 상태).
- 제품 커밋: `4ea5c36d9685bdd88d98deb75d0baa587fc1724b`. 최종 검증 대상/QA 촬영 도구 커밋: `22679912706fbeed981d39f88f240bfef1512694`. 후속 QA 두 커밋은 게임 동작을 바꾸지 않고 촬영 카메라·기록과 배열 타입 선언만 보완했다. 이후 추적 파일 변경은 `docs/handoff/`만 허용한다. 마지막 문서 커밋은 `git log -1`로 식별한다.
- 시작 시 로컬 `main=f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`, `origin/main=0ac9fdc7f1a5f3d2e8cc23ca2ec771873094c53b`로 달랐다. 원격 최신성·현재 권위는 확정하지 않았고 지정 브랜치에서만 작업했다.
- 영어 로컬 커밋만. push/fetch/PR/태그/main 변경/Steam 조작 0. 사용자 세이브를 열거나 수정하지 않았다.

## 2. 목표·범위

사용자 승인(10/20 11:03)의 고브·탐험가 시제품을 전체 몬스터24·적33종에 적용한다. 계획 `C:/Users/blueh/Desktop/진행중인프로젝트/_orchestra/plans/V131_COMBAT_FEEL_PLAN.md`, [0140 진단](V131_COMBAT_FEEL_AUDIT_2026-10-20.md), [0140 인계](V131_COMBAT_FEEL_HANDOFF_2026-10-20.md)를 기준으로 진행했다.

완료 조건은 공용 타격 동기·지역 정지·현재 포즈의 흰색 반응·숫자·VFX 수명·음향 분류·지도 카메라, 관련 회귀, 10시드×4일 전후 시간표와 DAY30 실제 EXE/FPS/GIF다. 0141s 크기/카메라·0146 색 조화·0142 신규 자산·0143 원화 판독/보강·0144 결정타·0145 튜닝·0135 밸런스·0136/0137은 진행하지 않는다.

## 3. 구현·변하지 않은 수치

- `combat_feel_prototype`를 `combat_feel_enabled` 공용 런타임 설정(기본 true)으로 대체. 캠페인 세이브나 새 설정 화면 필드는 추가하지 않았다.
- 기본 근접은 시작 시 계산한 피해·대상을 보존하고 F3에서 피해/숫자/피격/음향/VFX를 한 번 처리한다. 기본 투사체인 `imp`는 F3에 발사·무기 소리, 기존120ms 비행 후 피해·피격·숫자·재질/결과 소리를 처리한다. 도착 때 무기 소리는 반복하지 않는다.
- 실제 기본 광역 경로는 없다. 광역은 별도 스킬 경로로 남기고 공용 피격·숫자·소리를 연결했다. 새 기본 광역 판정이나 새 투사체 종을 만들지 않았다. 은신 기본 공격 대체 `peekaboo`는 원래1.8배 피해·공포 대상 선정·스킬/공격 쿨다운 수치를 보존해 F3에 접촉한다.
- 왕관 연속 기본 공격은 예약 반환으로 다음 단계에 넘어가지 않고 실제 접촉 콜백에서 다음 표적/복귀로 넘어간다. 직접 검사로 실제2접촉·사용1회 확인.
- 일반70ms·강타/치명110ms 지역 정지. 강타 분류는 기존 강타 요청 또는 피해30 이상이다. 동시에 최대8유닛만 정지하며 진행 중인 정지를 연장하지 않는다. `Engine.time_scale`은 바꾸지 않는다. 정지 종료 프레임의 남은 delta를 보존한다. 명목 시간과 화면 관측에는 물리/렌더 틱의 양자화가 있다.
- 예비 −3px→타격 +10px→복귀, 임프는 반동. 피격180ms·±16% 찌그러짐·7px 표시 밀림/복귀. 충돌/길찾기 좌표는 옮기지 않는다. 흰색45ms는 피격 회복 시계 기준이며 정지 동안 유지된다.
- 흰색은 사용자 허용 범위인 런타임 알파 셰이더다. 현재 AnimatedSprite의 실제 프레임 텍스처·변환·뒤집기를 그대로 복제하고 기존 크로마 렌더 조건도 반영한다. 참고 포즈2개를 확대하던 한계를 제거했다.
- `reduce_combat_effects`면 흰색 숨김·찌그러짐±7%·접촉 시트65%·흔들림 생략. 일반 공격에는 새 흔들림을 넣지 않고 강타·처치·옥좌 피해만 `view.set_camera`로110ms 흔든 뒤 원위치 복구한다. 지도 경계 clamp도 복구에 반영하고 게임 난수를 사용하지 않는다.
- 기존 slash는4/18초(222.22ms), impact는4/16초(250ms) 이상 유지한다. 각 시트의 실제 프레임별 길이 합을 수명 하한으로 사용한다. GPT 접촉 시트는4/24초 전체 재생한다. 투사체 비행120ms는 유지한다.
- 숫자 팝·강타/막힘/회복 색/문구·현재 숫자 사각형을 이용한 분산을 적용했다. 막힘도 접촉 시점에 반응/소리, 회복은 실제 유효 회복량만 표시한다. 한·영·중 문구와 CJK 대체 글꼴을 연결했다.
- 무기군57종을 명시하고 새 종의 둔기·할퀴기·마법, 갑옷 재질 누락을 보완했다. 기존3변형·피치 범위·동시발음/간격 제한·음원을 재사용했다.
- `DamageService`, 원래 Unit 피해/회복 계산, 능력치·사거리·쿨다운 데이터·웨이브·세이브 스키마·스토리·출시 버전 값은 변경하지 않았다. **실제 처치 순서와 전투시간은 달라지므로 밸런스 불변을 뜻하지 않는다.**

### 종별 타격 프레임 데이터 표

[런타임 데이터](../../data/v131_combat_timing.json). F는1부터 센다. 전 종4프레임의 길이는80/80/100/160ms(행동420ms), F3 시작은160ms다. 고브·탐험가만0140에서 그림을 판독했으며 나머지55종은 사용자 허용 `F3_default_unread`다. 이번에57종 그림을 직접 판독했다고 주장하지 않는다. `launch`는 발사 프레임이며 피해는120ms 뒤다.

| ID | 이름 | F / 시작ms | 근거 | 기본 접촉 | 무기군 / 재질 |
|---|---|---|---|---|---|
| `armored_beetle` | 톡톡 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |
| `bat_courier` | 포포 | F3 / 160 | `F3_default_unread` | melee | claw_bite / body |
| `bridge_troll` | 벙벙 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / body |
| `candle_wisp` | 녹녹 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `crumpled_map` | 꼬깃 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `curse_doll` | 누비 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `ghost_housemaid` | 베베 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `glue_snail` | 느릿 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `goblin` | 고블린 | F3 / 160 | `0140_confirmed` | melee | blade / body |
| `graveyard_hound` | 코코 | F3 / 160 | `F3_default_unread` | melee | claw_bite / body |
| `hollow_armor` | 텅텅 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |
| `imp` | 임프 | F3 / 160 | `F3_default_unread` | launch | fire_magic / body |
| `kobold_scout` | 로로 | F3 / 160 | `F3_default_unread` | melee | claw_bite / body |
| `mimic_porter` | 미미 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / body |
| `mole_digger` | 파파 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / body |
| `moon_tracker` | 루미 | F3 / 160 | `F3_default_unread` | melee | claw_bite / body |
| `rat_union` | 찍찍단 | F3 / 160 | `F3_default_unread` | melee | claw_bite / body |
| `river_frog` | 퐁당 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / body |
| `slime` | 슬라임 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / body |
| `spider_tailor` | 실키 | F3 / 160 | `F3_default_unread` | melee | claw_bite / body |
| `spore_healer` | 모리 | F3 / 160 | `F3_default_unread` | melee | claw_bite / body |
| `stone_sentinel` | 돌콩 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / stone |
| `under_bed_shadow` | 쉿 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `war_drummer` | 두둠 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / body |
| `anti_magic_archer` | 파마 궁수 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `bounty_tracker` | 현상금 추적자 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `bronze_automaton` | 청동 자동병 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |
| `choir_exorcist` | 성가 퇴마사 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `coal_spark` | 숯불 정령 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `combat_alchemist` | 전투 연금술사 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `dusk_courier` | 황혼 전령 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `engineer` | 왕국 공병 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |
| `explorer` | 탐험가 | F3 / 160 | `0140_confirmed` | melee | blade / body |
| `guild_commissioner_roman` | 길드 총감사관 로만 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `investigator` | 왕국 조사관 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `ledger_binder` | 장부 구속술사 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `monster_binder` | 마물 구속병 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / body |
| `official_hero_leon` | 정식 용사 레온 | F3 / 160 | `F3_default_unread` | melee | blade / metal |
| `official_paladin_selen` | 정식 성기사 셀렌 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |
| `reliquary_guard` | 성물 수호기사 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |
| `rival_brassa_council_champion` | 철종 공방마왕 브라사 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |
| `rival_mirella_council_champion` | 안개정원 마왕 미렐라 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `rival_vesper_council_champion` | 야간우편 마왕 베스퍼 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `roman` | 길드 조사대장 로만 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `root_tender` | 뿌리 정원사 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `royal_field_medic` | 왕실 야전의무관 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `royal_scout` | 왕실 정찰병 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `royal_strategist_evelyn` | 왕실 전략가 에블린 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `seal_chainbearer` | 봉인 사슬병 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |
| `selen_trainee_paladin` | 성기사 견습 셀렌 | F3 / 160 | `F3_default_unread` | melee | blade / metal |
| `shadow_duelist` | 그림자 결투사 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `shieldbearer` | 왕국 방패병 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |
| `spore_doll` | 포자 인형 | F3 / 160 | `F3_default_unread` | melee | fire_magic / body |
| `supply_raider` | 보급 약탈병 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `thief` | 도둑 | F3 / 160 | `F3_default_unread` | melee | blade / body |
| `trainee_hero` | 수련생 용사 | F3 / 160 | `F3_default_unread` | melee | blade / metal |
| `ward_breaker` | 결계 파쇄병 | F3 / 160 | `F3_default_unread` | melee | blunt_shield / metal |

## 4. 변경 파일

- `data/v131_combat_timing.json`
- `scripts/audio/CombatAudioProfile.gd`
- `scripts/combat/CrownCommandRuntime.gd`
- `scripts/combat/V130RMonsterSkills.gd`
- `scripts/combat/V131CombatFeel.gd`
- `scripts/combat/v131_hit_flash.gdshader`
- `scripts/combat/v131_hit_flash.gdshader.uid`
- `scripts/game/ApprovedBattleController.gd`
- `scripts/units/ApprovedBattleUnit.gd`
- `tools/run_v131_stage1.py`
- `tools/tests/V130RB04FastController.gd`
- `tools/tests/V130RCommandsTest.gd`
- `tools/tests/V130REngagementTest.gd`
- `tools/tests/V131CombatFeelDuration.gd`
- `tools/tests/V131CombatFeelDuration.tscn`
- `tools/tests/V131CombatFeelStage1Probe.gd`
- `tools/tests/V131CombatFeelTest.gd`
- `tools/tests/V131CombatFeelTimingController.gd`
- `docs/handoff/V131_COMBAT_FEEL_STAGE1_2026-10-20.md`
- `docs/handoff/CURRENT.md`

## 5. 그래픽·오디오

신규 그림 생성·재생성·픽셀 편집·배경 제거·필터 후처리 0. 승인된 [GPT 내부 생성 원본과 출처](../../assets/source/imagegen/v131_combat_feel/SOURCE.md), 기존 런타임 시트를 재사용했다. `generated_atlas.png`와 `assets/sprites/effects/v131_combat_feel_atlas.png`는 기존 SHA256 `5d8fb8e31d02435d79ce678a1b2ebd6158f03fa3811a903cd63d79d4cddd11a3`를 보존한다. 코드의 신규 시각 처리는 사용자 명시 허용인 알파 흰색 셰이더와 위치/크기/프레임 조립뿐이다. 기존 래스터의 가장자리 잡음 개선과 새 무기군 전용 그림은0142 이후 범위다.

음원 파일 변경0. 발사/접촉 시점·무기군·재질·중복 방지·라우팅은 검사했으며 사람의 주관적 청취 승인은 하지 않았다. GIF는 무음이다.

## 6. 테스트·측정

`python tools/run_v131_stage1.py regression` 및 실패 원인 수정 뒤 해당 검사만 `--check`로 재실행했다. 최종 관련 검사 **3,301개 PASS**, 각 종료0·오류0·경고0. 이 검사와 시간 측정의 제품 소스는 `4ea5c36d`이며, 이후 `22679912`의 변경은 별도 QA 촬영 도구1개뿐이다. 최종 실제 EXE는 그 QA 도구를 포함해 확인하고 제품 소스 불변을 해시로 대조한다.

| 검사 | 결과 | 근거 |
|---|---:|---|
| 공용57종·F3·발사/도착·알파/방향·지역 정지·접근성·카메라·VFX·취소·은신·왕관 |572 PASS |`tmp/v131_feel/stage1/direct.*` |
| 기존 교전·도둑/공병 차단·돌진·가짜 목표 |244 PASS |`tmp/v130r_engage/unit/checks.json` |
| 실제 v1~v6 디스크 왕복·24종 |1,912 PASS |`tmp/v130r_release_blockers/unit_checks.json` |
| 구 QA 세이브 사본 |42 PASS |`tmp/v130r_release_blockers/legacy_checks.json` |
| B01 기본 / 새 게임→DAY3 대사·저장 복귀 |172+48 PASS |`tmp/v131_feel/stage1/b01-{unit,replay}/checks.json` |
| 5명령 수락·만료·교체·저장·배속/일시정지 |236 PASS |`tmp/v130r_commands/stage1/checks.json` |
| 접촉 / 무기군 / 재생 라우팅 |23+43+9 PASS |`tmp/v131_feel/stage1/{contact,audio,routing}.*` |
| 전후 시뮬레이션 / 원본 시각 계산 대조 |80전투·원본 시각 계산 대조8전투 PASS, 양쪽 진입 보존각3,731검사 PASS |`tmp/v131_feel/stage1/*duration*.json`, `*-raster-equivalence.json` |
| Windows release export·실제 EXE·Computer Use |전후 각 export/실행 종료0·오류0·경고0, 실제 EXE 준비각124검사 PASS |`tmp/v131_feel/stage1/{export,exe}-{before,after}.json` |
| 전체 회귀·전체 캠페인·별도 전체 검수 |NOT_REQUESTED/미실행 |관련 범위만 실행 |

### 0135 전달용 전투시간 전후 표

같은 QA 캠페인 진입 사본·같은 추천 배치·시드130401~130410·DAY1/10/20/30, 양쪽 x1·60Hz. 전후40쌍의 진입 SHA256을 맞췄다. 체크포인트 출처는 기존 `mawangseong-action/tmp/v130r_b04/v13_final/checkpoints/`이며 필요한50개만 이 작업트리에 복사했다. 사용자 세이브와 다른 작업트리의 제품 변경은 가져오지 않았다. 원본·복사본 해시는 `tmp/v131_feel/stage1/fixture_manifest.json`에 있다.

빠른 실행은 유닛의 반복 픽셀 경계/라벨 측정만 생략하고 **실제 지도·AI·피해·상태·쿨다운·이동·음향·VFX 난수와 시계**를 사용한다. 양쪽 대표시드130401×4일은 원본 유닛 시각 계산 실행과 전투시간·승패·HP·생성/스킬/함정·스텝 수 등을 대조했다. 이 표는 동일 진입의 자연 전투 재생이며 새30일 연속 캠페인 성공률 검증은 아니다. 실제 소요 벽시계 시간은 검사의 수행 비용이다.

| DAY | 전 평균초 | 후 평균초 | 전/후 중앙값초 | 전/후 승리수 | 전 범위초 | 후 범위초 |
|---:|---:|---:|---|---|---|---|
| 1 | 21.52 | 19.23 | 21.52 / 19.23 | 10/10 · 10/10 | 21.52–21.52 | 19.23–19.23 |
| 10 | 145.57 | 158.17 | 138.58 / 153.37 | 10/10 · 10/10 | 96.22–195.98 | 63.60–263.17 |
| 20 | 117.01 | 128.61 | 118.22 / 123.99 | 10/10 · 10/10 | 98.92–147.40 | 100.72–183.25 |
| 30 | 182.83 | 180.88 | 190.97 / 198.38 | 4/10 · 8/10 | 131.02–202.72 | 125.43–203.30 |

W/L은 승리/패배. 변화율은 `(후−전)/전`, HP는 종료 시 옥좌 HP다. 시간 또는 승패 차이를 숨기거나 재조정하지 않았다.

| DAY | 시드 | 전 초 | 후 초 | 증감 초 | 증감% | 전/후 W·L | 전/후 HP |
|---:|---:|---:|---:|---:|---:|---|---|
| 1 | 130401 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 1 | 130402 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 1 | 130403 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 1 | 130404 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 1 | 130405 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 1 | 130406 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 1 | 130407 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 1 | 130408 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 1 | 130409 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 1 | 130410 | 21.52 | 19.23 | -2.28 | -10.61 | W/W | 1500/1500 |
| 10 | 130401 | 175.65 | 63.60 | -112.05 | -63.79 | W/W | 1216/1216 |
| 10 | 130402 | 162.08 | 130.95 | -31.13 | -19.21 | W/W | 1216/1216 |
| 10 | 130403 | 195.98 | 263.17 | +67.18 | +34.28 | W/W | 1216/1216 |
| 10 | 130404 | 142.82 | 146.15 | +3.33 | +2.33 | W/W | 1216/1216 |
| 10 | 130405 | 134.33 | 186.02 | +51.68 | +38.47 | W/W | 1216/1216 |
| 10 | 130406 | 96.22 | 160.58 | +64.37 | +66.90 | W/W | 1216/1216 |
| 10 | 130407 | 127.00 | 95.40 | -31.60 | -24.88 | W/W | 1216/1216 |
| 10 | 130408 | 122.55 | 218.33 | +95.78 | +78.16 | W/W | 1216/1216 |
| 10 | 130409 | 165.40 | 213.20 | +47.80 | +28.90 | W/W | 1216/1216 |
| 10 | 130410 | 133.70 | 104.25 | -29.45 | -22.03 | W/W | 1216/1216 |
| 20 | 130401 | 121.12 | 114.07 | -7.05 | -5.82 | W/W | 769/769 |
| 20 | 130402 | 118.95 | 109.72 | -9.23 | -7.76 | W/W | 1402/1402 |
| 20 | 130403 | 112.82 | 100.72 | -12.10 | -10.73 | W/W | 1013/1013 |
| 20 | 130404 | 117.48 | 139.88 | +22.40 | +19.07 | W/W | 1291/1291 |
| 20 | 130405 | 147.40 | 183.25 | +35.85 | +24.32 | W/W | 1097/1097 |
| 20 | 130406 | 98.92 | 126.87 | +27.95 | +28.26 | W/W | 1376/1376 |
| 20 | 130407 | 120.38 | 143.18 | +22.80 | +18.94 | W/W | 1081/1081 |
| 20 | 130408 | 112.12 | 133.75 | +21.63 | +19.30 | W/W | 966/966 |
| 20 | 130409 | 119.28 | 121.12 | +1.83 | +1.54 | W/W | 1326/1326 |
| 20 | 130410 | 101.65 | 113.50 | +11.85 | +11.66 | W/W | 1412/1412 |
| 30 | 130401 | 131.02 | 173.35 | +42.33 | +32.31 | W/W | 845/845 |
| 30 | 130402 | 202.17 | 201.80 | -0.37 | -0.18 | L/W | 0/1774 |
| 30 | 130403 | 188.42 | 200.07 | +11.65 | +6.18 | L/W | 0/931 |
| 30 | 130404 | 146.27 | 125.93 | -20.33 | -13.90 | L/L | 0/0 |
| 30 | 130405 | 202.72 | 125.43 | -77.28 | -38.12 | L/W | 0/1515 |
| 30 | 130406 | 195.13 | 203.30 | +8.17 | +4.19 | L/W | 0/465 |
| 30 | 130407 | 192.03 | 196.68 | +4.65 | +2.42 | W/W | 1747/1747 |
| 30 | 130408 | 191.08 | 200.82 | +9.73 | +5.09 | W/W | 1716/1716 |
| 30 | 130409 | 188.57 | 202.13 | +13.57 | +7.19 | W/W | 811/811 |
| 30 | 130410 | 190.85 | 179.25 | -11.60 | -6.08 | L/L | 0/0 |

원시 전후 자료: `tmp/v131_feel/stage1/before-durations.json`, `after-durations.json`. 지연 접촉·피격 정지·스킬/공격의 경합·처치 순서 변화가 함께 반영되므로 특정 한 요소의 단독 효과로 해석하지 않는다. 밸런스 수치 조정은 하지 않았다.

### DAY30 실제 EXE·혼전·FPS

같은 DAY30 시드130401 QA 진입을 실제 Windows EXE에만 포함했다. 원래 수치/AI/웨이브로42초까지 예열 후 일시정지, Computer Use F6로 재개한다. 카메라는 실제 교전 중인 무리를 선택해1.05배로 맞춘다. 양쪽의 움직임이 달라 선택된 중심도 다를 수 있으며 중심·배율은 각 JSON에 기록한다. 다종 혼전60장·명목50ms 간격을 메모리에 수집한 뒤 별도10초 동안 캡처/PNG 압축 없이 FPS를 측정했다. PNG 저장은 측정 이후다. GIF의 각 프레임 길이는 기록한 실제 캡처 간격을10ms 단위로 반영한다.

| 항목 | 변경 전 | 변경 후 |
|---|---:|---:|
| 평균 FPS | 60.140 | 60.172 |
| 표본 프레임 | 601 | 601 |
| p95 프레임 ms | 20.734 | 18.548 |
| 최대 생존 적 | 8 | 9 |
| 관측 생존 종 수 | 16 | 17 |
| 카메라 중심 | (995.7292, 1729.135) | (1304.125, 1318.937) |
| 카메라 배율 | 1.05 | 1.05 |

증거: `tmp/v131_feel/stage1/before.gif`, `after.gif`, `before-exe-result.json`, `after-exe-result.json`. 창900×506·viewport1920×1080, 저장 PNG960×540. `APPDATA/LOCALAPPDATA`는 모두 `tmp/v131_feel/stage1/profiles/` 아래이고 `MAWANG_DISABLE_STEAM=1`이다. QA EXE는 직접 더블클릭 대신 다음 격리 명령으로 실행하고 F6를 누른다.

```powershell
python tools/run_v131_stage1.py launch --label after
```

### 수정·재실행 이력

- 명령 테스트의 단일4.1초 호출은 지연 접촉과 맞지 않아60Hz 틱으로 바꿨다. 지역 정지 종료 프레임의 남은 시간을 버리던 처리를 고쳐 `4.1−0.07=4.03초`가 원래 상태 타이머에 반영됨을 확인했다. 원래 타이머는0 이하로 만료되므로 검사도 그 의미를 사용했다.
- 처음 빠진 v5 QA 사본과 과거 v6 QA 사본을 복사해 실제 저장 파서 검사를 완료했다. 원본은 바꾸지 않았다.
- B01 재실행은 이전 테스트 프로필의 저장/설정으로 새 게임 버튼 경로가 달라져 실패했다. 이전 프로필과 실패 증거를 보존하고 매 실행을 빈 격리 프로필에서 시작하도록 실행 도구를 고쳤다. 최종48검사 PASS.
- DAY1 재생은 기존 캠페인 도구와 같이 가이드1을 실제 진행한 뒤 전투를 시작한다. 초기 준비 누락 뒤 수정·재실행했다.
- 숫자 문구의 PowerShell 파이프 인코딩 문제는 UTF-8 원문 패치와 한·영·중 문구로 수정했고 `?` 대체 문자 검사를 추가했다.
- QA EXE 첫 export에서 촬영 스크립트의 `live` 배열 타입 추론 오류가 잡혔다. 명시적 Array 선언으로 수정한 뒤 전후 export·실행을 완료했다. 제품 코드·전투시간 측정 입력은 바꾸지 않았다.
- 동시 Godot이 있는 동안 prepare를 시도한 호출은 실행 가드가 거절했다. 추가 엔진을 띄우지 않았다. 최종 증거는 통과한 실행만 사용한다.

### 정책 CI 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 22679912706fbeed981d39f88f240bfef1512694
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..22679912706fbeed981d39f88f240bfef1512694
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 7. 제한·위험

- 그림의 타격 위치 미판독55종은 F3 기본값이다. 종별 원화 재판독·프레임 보강, 새 무기군/원소 전용 그림·음원, 사망 확대는 이번에 하지 않았다.
- DAY30 승리는 전4/10→후8/10이며 다른 날짜도 시간 증감이 섞인다. 결과 보존이나 밸런스 완료로 판정하지 않는다. 0135에 원시40쌍·평균/중앙값·승패/HP를 넘긴다.
- 실제 FPS는 DAY30의 별도10초·적 최대8/9명·1.05배 카메라·900×506 창 장면이다. 서로 다른 전투 진행과 선택된 중심을 감안해야 하며 모든 밀집 상황·해상도·배속의 성능 개선/60fps 보장은 아니다. x3 전투시간 행렬과 전체 캠페인/모든 스킬 조합은 미실행이다.
- 기존 GPT 접촉 시트의 가장자리·개별 모션/음향 취향과 다종 가독성은 사용자 확인 사항이다. 일부 초기 GIF 프레임에는 자연 전투 중 동료 대사 바가 남아 있다.
- 직접 이미지 열람은 네이티브4장(902×538)·저장 PNG4장(960×540), 합계8장이다. 원화/시트 추가 직접 열람0. 모든 엔진/게임은 직렬1개였고 종료 시 Godot/QA EXE0개를 확인했다.
- 원격 최신성은 미확정이며 최신 안정 main 승인·정식 출시 승인·Steam 제출/업로드를 수행한 결과가 아니다. 사용자 확인 대기.

## 8. 다음 순서

1. 사용자: 실제 EXE 전후 GIF의 공용 타격감·흰색·숫자·혼전 가독성을 확인한다. **사용자 확인 대기.**
2. 헤드가 승인 뒤0141s(크기·전투 카메라)→0146a 사용자 선택→0146b→0142 이후를 투입한다. 해당 단계는 자동 진행하지 않았다.
3. 타격감 작업 뒤0135에서 이40쌍 자료를 참고해 밸런스를 조정한다. 난이도0136·패키지0137·Steam은 미실행이다.

## 9. 작업트리·산출물

추적 제품·검증 도구18경로는 영어 로컬 커밋으로 고정했다. 이 인계와 CURRENT만 후속 문서 커밋에 포함한다. tmp/PNG/GIF/EXE/PCK/프로필/가져오기 캐시는 커밋하지 않는다. 생성된 비대상 UID만 정리하고 기존 다른 작업트리·0135 잔여를 보존한다. 종료 시 추적/비추적 작업트리와 Godot/QA EXE 잔여를 확인한다.

## 10. 종료 체크리스트

- [x] 공용57종·종별 프레임/음향 표·수치/저장 형식 보존
- [x] 요청 관련 회귀3,301검사 PASS
- [x] 전후40쌍·대표 시각 계산 일치·DAY30 FPS/실제 EXE/GIF
- [x] 직접 열람15장 이하/960px 이하·엔진 직렬1/종료0
- [x] CURRENT 갱신·문서 커밋·작업트리 정리·사용자 확인 대기
