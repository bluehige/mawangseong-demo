# 0184 / 1.4.0 1단계 뼈대 표적 검증

- 기준: `0303ffb9631c2fa289cad66d54867411a1e26bca`, `codex/v140` 한 작업트리.
- [계획](../design/plans/V140_GROWTH_BOND_FACILITY_DIFFICULTY_PLAN_2026-11-10.md)의 A1·A3·D1·D2·저장 호환과 [0182c 기준선](V140_BASELINE_2026-11-10.md)을 사용했다.
- 단계 0~6은 각각 `64e4b272`, `4f231614`, `beb29987`, `67f4c389`, `05bd60df`, `7d6be986`, `940bd299`로 커밋했다. 단계 7은 테스트와 발견한 연결 결함 수정을 함께 기록한다.
- 재개 시 로컬 main=`9201b526`, origin/main=`d0e9436f` 차이는 헤드가 승인한 정상 상태다. fetch·push·main 변경·merge/rebase·태그·패키지·업로드 없음. 그림 작업트리 접근 없음.

## 켠 축과 꺼 둔 축

| 축 | 적용 상태와 값 |
|---|---|
| 체력·공격 | 켬. 쉬움 .75/.65, 보통 1/1, 어려움 DAY1~10 1.25/1.20, 11~21 1.30/1.25, 22~30 1.12/1.10 |
| 적 수 | 켬. 쉬움은 날짜 전체 웨이브 수 ×.85를 반올림하고 보스를 보존. 30일 262→221명(−15.65%); 예전 항목별 반올림은 243명이었음 |
| 경험치·유대 | 켬. 쉬움 ×1.25, 보통·어려움 ×1. 훈련·기존 집중 성장 경험치도 포함. 정수 보상은 반올림 |
| 훈련 상한 | 켬. 쉬움 +1, 나머지 +0 |
| 일수입·처치 금화 | 켬. 쉬움 1.15/1.15, 보통 1/1, 어려움 .9/1. 시작 자원·등장 간격은 기존 값 유지 |
| 출전·대기·MVP | 켬. 공유 경험치 100%/70%, MVP 1마리에게 보통 총량에서 정규화한 획득분의 10% 추가 |
| 패배 기본 규칙 | 기존 무제한 재도전·벌칙 없음·자원/성장 복원 유지 |
| 어려움 정예 추가 | 꺼 둠. DAY6·추가 1기 자리와 읽기만 제공 |
| 도둑 절도량·공병 무력화 | 꺼 둠. 데이터 자리와 읽기만 제공. 계획에 없는 배율은 null |
| 재도전 시 적 약화 | 꺼 둠. enabled=false, 미확정 체력·공격 배율 null |
| 새 축 없는 6개 숫자 저장/카탈로그 | 원래 배율 유지, 성장 1·상한 +0·처치 금화 1로 기본값 적용 |

## 경험치와 MVP의 의미

날짜별 보통 웨이브(원정 등 기존 수정 포함)의 경험치 총량을 실제 스케줄에 배분하고 결산에서 한 번 지급한다. 쉬움이 적 수를 줄여도 전원 처치 경험치는 줄지 않는다. 탈출한 적은 지급하지 않고 전투 중 별도 증원은 기존 경험치를 보존한다. 첫 구현에서 DAY3 탈출 보상 +10 차이를 발견해 이 경로를 보정했다. 분배 과정의 소수 오차는 최종 반올림 전에 소수점 여섯 자리로 정규화한다.

보통의 30일 정규 스케줄은 1.3.3의 실제 `WaveManager`와 정확히 같고, 전원 처치 공유 경험치는 2,268로 기준선과 같다. 쉬움의 날짜별 지급은 `round(동일 보통 총량 ×1.25)`다. 활동 경험치는 공격 기여를 난이도 체력 배율로, 방어 기여를 공격 배율로 나눈 뒤 기존 문턱과 상한을 적용한다. 실제 난이도별 탈출·활약이 다르면 최종 경험치 비율은 달라질 수 있다.

MVP는 이미 결산에 기록되는 `damage_dealt + damage_absorbed + effective_healing + shield_absorbed`로 정한다(각 가중치 1). 실제 출전자를 전투 시작 시 기록하고 쓰러진 출전자도 포함한다. 양수 기여가 없으면 미선정, 동점은 종 ID 순서로 한 마리만 선정한다. 출전/대기/MVP 배율과 가중치는 `data/monster_growth.json`에 있다. 원정 전용 롤로 성장 복구(A6)는 이번 범위가 아니다.

## 기준선과 실제 전투 비교

같은 시드 130401로 DAY1~3만 실행했다. 기존 성장 수치와 공유 100%·MVP 0%를 데이터에서 복원한 대조 실행은 원본 기준선의 승패·왕좌 HP·시간·등장/처치 수·스케줄·전후 자원·도난·개별 경험치와 모두 일치했다. 따라서 새 구조 자체의 차이와 A1·A3의 의도한 차이를 구분할 수 있다. 전투 도중 배율이나 승패를 바꾸는 테스트 대체 함수는 쓰지 않았다.

| DAY | 보통 기준선 HP / 초 | A1·A3 적용 HP / 초 | 3명 경험치 기준선→적용 | 공유 EXP/명 기준선→적용 |
|---:|---|---|---|---|
| 1 | 1500 / 26.1167 | 1500 / 26.1167 | 80→82 | 24→24 |
| 2 | 1500 / 56.4000 | 1500 / 56.4000 | 129→133 | 40→40 |
| 3 | 1272 / 82.8000 | 1260 / 80.8333 | 143→148 | 44→44 |

3일 총 경험치는 352→363(+3.13%): MVP 추가 10, 활동 차이 +1. DAY3 시간 −2.38%, 왕좌 HP −12(최대 HP의 −0.8%p). 세 날 모두 승리했다. 30일 실제 전투 동일성·난이도 합격 판정으로 확대하지 않는다.

쉬움의 실제 DAY1~3도 3/3 승리·왕좌 HP 1500을 유지했다. 공유 경험치는 각 30/50/68로 보통 전원 처치 예산 24/40/54의 ×1.25 반올림과 일치했다. DAY3 용사도 실제 스케줄에 남아 있다. 초기 보스 4종에 `boss` 플래그가 없던 점을 확인해 보존 ID 6종을 데이터로 지정했고, 30일 전부에서 보스 수 불변을 검사했다.

## 종별 Lv5·Lv10 능력치 전후

값 순서는 **체력/공격/방어**다. 특화·승급·왕관·굶주림 등 별도 보정 전의 종 기본 능력치이며, 지원형 스킬 효과는 Lv5 ×1.12, Lv10 ×1.27이다. 기존 저장의 레벨에서 즉시 다시 계산하며 누적 능력치를 저장하지 않는다. 방패/공격/지원 역할은 24종 모두 명시적으로 데이터에 연결했다.

| 종 ID | 유형 | Lv5 기존→변경 | Lv10 기존→변경 |
|---|---|---|---|
| slime | shield | 260/20/12 → 284/16/16 | 360/35/17 → 414/26/26 |
| goblin | attack | 220/28/8 → 196/32/8 | 320/43/13 → 266/52/13 |
| imp | attack | 200/30/7 → 176/34/7 | 300/45/12 → 246/54/12 |
| kobold_scout | support | 210/22/7 → 202/18/7 | 310/37/12 → 292/28/12 |
| spore_healer | support | 212/20/8 → 204/16/8 | 312/35/13 → 294/26/13 |
| stone_sentinel | shield | 318/21/16 → 342/17/20 | 418/36/21 → 472/27/30 |
| war_drummer | support | 234/22/10 → 226/18/10 | 334/37/15 → 316/28/15 |
| moon_tracker | attack | 216/30/8 → 192/34/8 | 316/45/13 → 262/54/13 |
| mimic_porter | support | 252/24/11 → 244/20/11 | 352/39/16 → 334/30/16 |
| ghost_housemaid | support | 192/21/6 → 184/17/6 | 292/36/11 → 274/27/11 |
| graveyard_hound | attack | 248/26/9 → 224/30/9 | 348/41/14 → 294/50/14 |
| armored_beetle | shield | 275/23/11 → 299/19/15 | 375/38/16 → 429/29/25 |
| spider_tailor | support | 208/23/7 → 200/19/7 | 308/38/12 → 290/29/12 |
| bat_courier | support | 190/21/6 → 182/17/6 | 290/36/11 → 272/27/11 |
| river_frog | support | 230/23/9 → 222/19/9 | 330/38/14 → 312/29/14 |
| glue_snail | shield | 290/18/13 → 314/14/17 | 390/33/18 → 444/24/27 |
| bridge_troll | shield | 350/25/14 → 374/21/18 | 450/40/19 → 504/31/28 |
| under_bed_shadow | attack | 198/27/7 → 174/31/7 | 298/42/12 → 244/51/12 |
| hollow_armor | shield | 370/24/18 → 394/20/22 | 470/39/23 → 524/30/32 |
| candle_wisp | attack | 190/28/6 → 166/32/6 | 290/43/11 → 236/52/11 |
| mole_digger | attack | 230/24/10 → 206/28/10 | 330/39/15 → 276/48/15 |
| crumpled_map | support | 205/20/7 → 197/16/7 | 305/35/12 → 287/26/12 |
| rat_union | attack | 200/19/6 → 176/23/6 | 300/34/11 → 246/43/11 |
| curse_doll | support | 195/23/7 → 187/19/7 | 295/38/12 → 277/29/12 |

24종의 레벨당 체력+공격+방어 단순 합계 평균은 24→22.5833(−5.90%). 이 합계는 체력과 공격의 전투 가치를 같게 보는 거친 참고치이며 밸런스 합격 지표가 아니다. 요청된 역할별 초안 값을 사용했고 수치 튜닝은 하지 않았다.

## 저장과 실행한 검사

- 저장 파일명·경로·v1~v6 버전 유지. `nickname=""`, `personal_record={}`, `selected_traits=[]`, `difficulty_lowered_history=[]`, 결산 경험치 기록을 선택 필드로 추가했다. 과거 개인 전적은 만들어 채우지 않는다.
- 1.3.1~1.3.3의 동일한 6개 저장 스키마에서 새 필드를 모두 제거한 격리 사본을 생성해 검사·이어하기·다시 저장을 검증했다. 커밋되어 있던 구 v5/v6 원본 fixture 2개도 별도로 복사해 이어갔다. 원본 해시는 유지되고 실제 사용자 저장은 열지 않았다.
- 준비된 웨이브 스케줄은 기존 계약대로 다시 배율을 적용하지 않는다. 화면에서 별명·전적·특성·난이도 변경을 쓰는 코드는 추가하지 않았다.

| 검사 명령/방법 | 결과 |
|---|---|
| `python tools/run_v140_stage1.py` | 556 PASS: 30일 스케줄·EXP·보스 보존, 역할 성장, MVP/대기/패배/중복 지급, 저장 호환 |
| `python tools/run_v140_stage1.py V131DifficultyTest -- --logic-only` | 기존 난이도·6형식 저장 279 PASS |
| `python tools/run_v140_stage1.py V125FailedBattleProgressRollbackTest` | 기존 패배/승리 성장·자원 복원 PASS |
| `python tools/run_v140_stage1.py V122SaveProgressionTest` | 기존 저장·날짜 진행·손상/복구 PASS, 의도한 JSON 오류 3회 외 오류 없음 |
| `python tools/run_v140_stage1.py BasicSupportRecoveryTest` | 현재 1층 지원 스킬 통합 253 PASS, headless 캡처 함수는 무동작 |
| `python tools/run_v140_stage1.py SilkyCombatPhase13Test` / `PopoCombatPhase15Test` | 현재 API·자산 경로로 기대값 갱신 후 25/19 PASS |
| `V140Stage1BattleProbe` 시드130401·보통/대조/쉬움 각각 DAY1~3 | 각 50 PASS, 모두 3/3 승리. `label=normal_d3_fixed`, `legacy_d3`(`legacy_growth=true`), `easy_d3_final` |
| 원본 기준선↔대조·보통 수치 비교 스크립트 | 10종 전투 필드와 원본 성장 필드 전부 일치, 보통 공유 EXP 일치. `tmp/v140_stage1/combat_comparison.json` |
| `python -m unittest discover -s tools/tests -p 'test_v140_baseline_*.py'` | 10 PASS. 부하 검사는 모의 프로세스이며 추가 Godot 실행 없음 |
| `git diff --check` | PASS |

기존 난이도 테스트를 기본 옵션으로 처음 실행했을 때 영어 설명의 ‘한 줄 유지/가로폭’ 가정 8개가 실패했다. 실제 화면 결함 판정이나 UI 통과 판정은 하지 않았다. 이번에 화면을 수정하지 않았으며 기존 테스트의 데이터·저장 경로를 `--logic-only` 옵션으로 분리했다. 이 옵션은 기본 UI 검사를 삭제하거나 통과 처리하지 않는다. 기존 저장 진행 테스트의 DAY6 기대값은 현재 제품의 자동 관리 화면으로 갱신했다. 실키의 제거된 층 전이 API와 실키/포포의 옛 고정 자산 경로 가정도 현재 경로 지원·자산 존재 검사로 갱신했다. 손상 JSON 검사에서 의도적으로 발생하는 파싱 오류 3회는 로그에 보존하고 그 종류만 실행기에서 구분한다.

전체 회귀·전체 플레이·검수 에이전트·GUI·캡처·Sweep·export는 실행하지 않았다. 모든 Godot 실행은 headless이며 시작 전 PC 3개 이상이면 60초 간격·최대 60분 대기, 이 작업의 실행은 직렬 1개였다. 관측 PC 최대 3개, 각 실행 종료 시 소유 Godot 0. 외부 프로세스는 조작하지 않았다. 원자료와 격리 프로필은 `tmp/v140_stage1/`에만 있다.

## 변경 파일

- `data/difficulty.json`
- `data/monster_growth.json`
- `docs/PRODUCT_VERSIONING.md`
- `docs/design/plans/V140_GROWTH_BOND_FACILITY_DIFFICULTY_PLAN_2026-11-10.md`
- `docs/handoff/CURRENT.md`
- `docs/handoff/V140_STAGE1_SKELETON_2026-11-11.md`
- `docs/qa/V140_STAGE1_SKELETON_2026-11-11.md`
- `export_presets.cfg`
- `project.godot`
- `scripts/combat/EchoAlarmRuntime.gd`
- `scripts/combat/V130RMonsterSkills.gd`
- `scripts/combat/WaveManager.gd`
- `scripts/core/CampaignSaveMigratorV1ToV2.gd`
- `scripts/core/CampaignSaveStore.gd`
- `scripts/core/GameState.gd`
- `scripts/game/ApprovedBattleController.gd`
- `scripts/game/CombatSceneController.gd`
- `scripts/game/GameRoot.gd`
- `scripts/systems/Difficulty.gd`
- `scripts/systems/monsters/MonsterGrowth.gd`
- `scripts/ui/PlayerContinuityUI.gd`
- `scripts/units/Unit.gd`
- `tools/run_v140_stage1.py`
- `tools/tests/PopoCombatPhase15Test.gd`
- `tools/tests/SilkyCombatPhase13Test.gd`
- `tools/tests/V122SaveProgressionTest.gd`
- `tools/tests/V131DifficultyTest.gd`
- `tools/tests/V140Stage1BattleProbe.gd`
- `tools/tests/V140Stage1BattleProbe.tscn`
- `tools/tests/V140Stage1Test.gd`
- `tools/tests/V140Stage1Test.tscn`

## 다음

2~3단계의 A2·애정·표시 연결, 이후 시설 묶음과 5단계 난이도 측정. 정예·절도·무력화·재도전 약화는 5단계 전까지 비활성 상태를 유지한다. 공개 배포나 main 통합은 별도 작업이다.
