# 0188 — 1.4.0 C1~C8 시설 검증

작업 위치 `worktrees/v140`, 브랜치 `codex/v140`, 기준 `b043c320`(0187). 로컬 영어 커밋만 사용했다. main `9201b526`·origin/main `d0e9436f`의 승인된 차이를 보존했고 원격 최신성은 조회하지 않았다.

## 시설 수치와 적용 범위

아래는 성 1단계 기준 Lv1/2/3/4 값이다. 기존 강화 비용·주둔 인원 증가·강화 해금일/상한은 유지한다. 능력과 설명은 `FacilityGrowth.effects/description`에서 같은 데이터를 읽는다.

| 시설 | Lv1 → Lv2 → Lv3 → Lv4 | 범위(칸) | 전투 밖 효용 |
|---|---|---|---|
| 병영 | 공격 +25/30/35/40%, 피해 감소 22/24/26/28% | 3/3.5/4/4.5 | 실제 출전 주둔자의 공유 EXP ×1.15, MVP·활약 EXP는 별도 |
| 회복 둥지 | 초당 최대 HP 4/4.5/5/5.5% 회복 | 2.5/3/3.5/4 | 주둔자 하루 유대 +1 |
| 망루 | 적 둔화 10/12/14/16%, 범위 내 적을 향한 기본 공격 피해 +8/10/12/14%, 아군 사거리 +18/20/22/24% | 4/4.5/5/5.5 | 다음 알려진 침공의 종류·수·출현 시각·목표·HP/공격 범위 예고 |
| 결계 핵 | 전역 감소 3/4/5/6%, 범위 내 총 감소 9.79/12.64/15.45/18.22% | 3/3.5/4/4.5 | 전역 보호는 왕좌와 아군의 일반·마법·지속 피해에 적용 |
| 미끼 보물방 | 기존 도둑 5초 지연 유지 | 없음 | 건물당 하루 금화 8 |
| 가시 / 끈끈이 | 가시 성1/2/3/4 피해 14/18/21/25, 끈끈이 이속 −45%·2초 | 해당 칸 | 가격 40/60금화, 적별 칸별 기본 재발동 2초 |

기존 성 배율: 병영 `1/1.08/1.16/1.25`, 둥지 `1/1.15/1.3/1.5`, 망루 `1/1/1.2/1.4`. 각 보너스에 곱한다. 화면 백분율은 소수 첫째 자리, 실제 피해/회복은 정수로 반올림하거나 소수 누적 후 지급한다. 결계는 `(1−전역 감소)×(1−지역 감소)×기존 지역 배율(1/1/.9/.82)`이며 지역 밖은 전역 감소만 적용한다. 겹친 같은 종류는 최댓값, 서로 다른 시설은 곱하며 공병에게 무력화된 시설은 전투 효과·연계에서 빠진다.

수치 근거: 병영 Lv1 방어22%·망루 Lv1 사거리18%는 기존 값을 보존했다. 둥지4%는 HP200에서 기존 초당8과 같고 성장한 HP에 비례한다. 망루/결계의 새 축은 작은 출발값이다. 미끼8금화는 보통 기본 하루 수입32의 1/4, 함정40/60은 기존 가격을 유지하며 재사용 제어 함정에 50% 프리미엄을 둔다. 난이도 합격을 위한 수치 튜닝은 하지 않았다.

## 연계 3종

| 연계 | 판정 | 실제 효과·중첩 |
|---|---|---|
| 야전 병원 | 병영·둥지 외벽 사이 0~2빈칸, 직교 투영이 1칸 이상 겹침. 모서리만 닿으면 제외 | 둥지 회복 ×1.25, 같은 연계 중복 불가 |
| 망루 함정 | 건물 rect.get_center 정수 좌표와 셀 좌표의 유클리드 거리≤망루 반경인 기존 영향 칸(물 제외)에 함정 | 가시 피해 ×1.5, 끈끈이 지속시간 ×1.5. 같은 연계 중복 불가 |
| 미끼 가시 | 미끼가 차지하는 칸의 바로 옆 직교 칸(최소 맨해튼 거리1)에 가시 | 도둑에게만 피해 ×1.5, 끈끈이·대각선 제외. 망루와 함께면 ×2.25 |

F맵 352칸 중 초기6채가93칸, 원본 빈칸149·마른도로66·다리8·물 등록44칸이다(다리는 물/도로에 중복). 고정3채 제외 전 6/6→선택3/6, **추가3채**. 실제 `Placement.preview`로 망루3×3 `(8,0)→(11,0)→(0,0)` 동시 추가, 모든 문/왕좌/금고 경로와 기존 함정 보존을 확인했다. 둥지5×5 `(8,0)` 추가도 실제 연결된다. 단순 빈 면적을 건설 가능 채수로 세지 않았다.

미리보기 경로는 입구의 두 출현 칸에서 왕좌·금고·미끼 문까지 기존 A* 최단 경로를 읽는다. 경로 밖 경고는 우회/추격 가능성을 고려해 “지나가지 않을 수 있음”이라고 표시한다. 거리는 건물 점유 칸(함정은 해당 칸)과 기준 경로 사이의 최소 맨해튼 거리다. 도로 생성·적 경로 결정 알고리즘은 바꾸지 않았다.

## 지급·저장·표시

하루 효용은 승리 또는 관리 전용일 결산 때 한 번 지급한다. 패배/재도전/재로드로 중복 지급하지 않는다. 금화는 D1 수입 배율, 둥지 유대는 공통 기억 해금 서비스를 사용하며 쉬움×1.25의 소수 부분을 보존한다(4일=5유대). 돌보기의 소수 저장과 별도다.

새 선택 필드: 건물 `payment_recorded/free_initial`, 배치 `facility_daily.days`, 개인 전적 `facility_bond_fraction`. 없으면 기본값. 초기 무료 건물 `paid={}`, 구매·강화는 실제 비용만 누적해 절반 환급한다. 옛 출처는 설계 ID·전역 구매 serial 및 같은 serial을 가진 다른 건물의 증거로 판별하고, 확장 때 같은 이름이 된 구매 건물도 검사했다. 파생 전투 수치는 레벨·성 단계·배치에서 재계산한다.

건설 카드의 핵심 수치/전체 툴팁, 강화 전후 스크롤, 미리보기 수비 인원·경로 거리·연계, 기존 아이콘 4개를 한 번만 생성한 전투 배지, 기본 결산 시설 기여를 연결했다. 둥지 통계는 실제 HP 회복, 함정은 과잉 피해를 뺀 실제 HP 손실, 결계는 실제 입력 피해 감소량을 집계한다. 병영/결계 감소량을 중복·오분류하지 않는다.

실행 언어 ko/en/zh_CN과 기존 성장 트랙 자료 언어 ja까지 4개 자료 키를 넣었다. 앱 언어 목록은 늘리지 않았다. 새 카드/강화 설명은 3개 글자 크기에서 줄바꿈·스크롤을 검사하고, 기존 영문 단일행 가정을 새 기능에 강제하지 않았다.

## 실행 결과

모두 `python tools/run_v140_stage1.py <Scene>`로 격리 APPDATA·headless·직렬 실행했다.

| Scene | 결과 |
|---|---|
| V140Stage4Test | **693 PASS**, 시설·환급·연계·통계·6형식 저장/재로드·옛 저장·3언어×3크기 실제 강화 표시 |
| V140Stage3Test | 1,387 PASS |
| V140Stage2BTest | 984 PASS |
| V140Stage2ATest | 325 PASS |
| V140Stage1Test | 556 PASS, 보통30일 웨이브/EXP·쉬움 성장 배율 포함 |
| V130RStep2PlacementTest | 2,764 PASS |
| V130RStep5GradeFTest | 367 PASS |
| V130RStep4BattleTest | 385 PASS |
| V122FacilityZoneEffectResolverTest / V122FacilityZoneCombatConsumerTest | 둘 다 PASS |
| CrownFacilityRecoveryTest | 120 PASS |
| V122SaveProgressionTest | PASS, 손상 복구 시험의 의도된 JSON 진단3건만 유지 |
| V131DifficultyTest | 597 중589 PASS, 기존 영문 단일행/가로 넘침 가정8건 그대로·새 실패0 |
| V140Stage4BattleProbe control / current | 각각146 PASS, 각각9전투 승리·stderr0 |
| Python py_compile / git diff --check | PASS |

기존 시험은 초기 유료/전체 건물 수/고정8HP 전제를 새 규칙으로 바꿨다. 누락된 로컬 저장 복사본은 추적된 v5/v6 fixture에서 준비하고, 식량 기본값 정규화·현재 D/C 확장·현행 카메라/웨이브·출전자 수·집중 공격의 필수 대상/동기 접촉·명시적 합류 구역 fixture도 현행 계약에 맞췄다. 검사를 삭제하거나 제품 경로를 바꾸지 않았다. headless에서 외부 캡처 폴더도 만들지 않게 했다.

재현 로그: `tmp/v140_stage1/<Scene>/<실행시각>/stdout.log`, `stderr.log`, `run.json`; 마지막 요약 `latest.json`. 직접 상세 `tmp/v140_stage1/stage4_checks.json`. 로그/테스트 프로필은 소스에 커밋하지 않았다.

### 보통 DAY1~3 짧은 비교

시드130401/130402/130403 각각 같은 기존 봇·추천 배치·자동 구매·필수 특화·첫 집중 선택·60Hz를 유지했다. 아래 값은 **3시드 모두 동일**했다. 각 셀은 **왕좌 HP / 전투 초 / 전투 EXP 합계(3마리)**. EXP는 공유+MVP+활약이며 결산 집중 EXP는 제외한다.

| DAY | 1.3.3 기준선 | 0187 성장·애정 대조 | 0188 시설 적용 |
|---|---|---|---|
| 1 | 1500 / 26.117 / 80 | 1500 / 26.117 / 82 | 1500 / 26.200 / 90 |
| 2 | 1500 / 56.400 / 129 | 1500 / 56.400 / 133 | 1500 / 56.400 / 146 |
| 3 | 1272 / 82.800 / 143 | 1260 / 80.833 / 148 | 1260 / 80.633 / 160 |

시설만의 영향은 3일 EXP363→396(+33,+9.09%: 병영 공유+34·활약−1·MVP동일), 왕좌 HP차0, 시간 DAY1+0.083초/DAY2동일/DAY3−0.200초, 미끼 금화 합계+24였다. 원본1.3.3 대비 EXP352→396(+12.5%), DAY3 HP−12/시간−2.167초 중 기존 A1/A3 영향은 대조군으로 분리했다. F초기에는 둥지/결계가 없어 짧은 비교의 해당 통계는0이며, 실제 E 지도 배치 시험에서 회복·결계 감소 양수와 기본 결산 표시를 별도로 확인했다. 난이도 합격 판정은 하지 않았다.

재현: `python tools/run_v140_stage1.py V140Stage4BattleProbe legacy_facilities=true last_day=3 seeds=130401,130402,130403 label=control`, 이어 같은 명령에서 `legacy_facilities=true`를 빼고 `label=current`. runner가 읽기 전용 `git show b043c320`으로 옛 전투 어댑터를 tmp에 준비한다. 새 성장/애정은 유지하고 어댑터만 대조하며, 제품 파일 교체/브랜치 전환/게임 수치 변경은 하지 않는다. 다중 시드의 관측 신호 중복 연결은 시험 하위 클래스에서 해제 후 한 번만 연결했다.

기록: `tmp/v140_stage1/stage4_battle_{control,current}/{days,checks}.json`. 3시드의 배치·웨이브 수 동일, 각9승·146검사·진단0을 추가 Python 대조로 확인했다.

## 변경 경로

총23경로(자산 파일 변경0):

- `data/facility_growth.json`
- `scripts/systems/FacilityGrowth.gd`
- `scripts/game/ApprovedBattleController.gd`
- `scripts/game/CombatSceneController.gd`
- `scripts/game/GameRoot.gd`
- `scripts/units/ApprovedBattleUnit.gd`
- `scripts/map_builder/ApprovedPlacement.gd`
- `scripts/map_builder/ApprovedGradeProgression.gd`
- `scripts/map_builder/ApprovedPlacementView.gd`
- `scripts/ui/PortraitHealthBar.gd`
- `scripts/ui/ResultWorkspaceUI.gd`
- `tools/run_v140_stage1.py`
- `tools/tests/V140Stage4Test.gd`
- `tools/tests/V140Stage4Test.tscn`
- `tools/tests/V140Stage4BattleProbe.gd`
- `tools/tests/V140Stage4BattleProbe.tscn`
- `tools/tests/V130RStep2PlacementTest.gd`
- `tools/tests/V130RStep5GradeFTest.gd`
- `tools/tests/V130RStep4BattleTest.gd`
- `tools/tests/V122FacilityZoneCombatConsumerTest.gd`
- `docs/qa/V140_STAGE4_FACILITY_2026-11-11.md`
- `docs/handoff/V140_STAGE4_FACILITY_2026-11-11.md`
- `docs/handoff/CURRENT.md`

전체 회귀·전체 플레이·별도 종합 검수는 NOT_REQUESTED. GUI/캡처/Sweep/export/새 이미지·음원 생성/업로드를 하지 않았다. 그림 작업트리는 수정하지 않았다. 소유 Godot1개 직렬·시작 직전 PC<3·종료 소유0을 각 실행 로그로 확인한다.
