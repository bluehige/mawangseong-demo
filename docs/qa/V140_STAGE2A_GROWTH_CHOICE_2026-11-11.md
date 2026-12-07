# 0185 / 1.4.0 성장 선택·롤로 성장 검증

- 기준: `ce147cff9c38853717cee9276a5b8820e09b74f7`, 계획 A2·A6·저장 호환, 0184 인계. `codex/v140`만 변경.
- 역할 배정은 `monster_growth.json/species_types` 재사용. 특성은 새 `monster_traits.json`에 분리했다. 성장 공식과 번역문·선택 규칙을 섞지 않고 후속 표시 작업이 같은 자료를 읽게 하기 위함이다.
- 특성은 `selected_traits` 문자열 ID만 저장한다. 능력치·효과·미선택 구간은 레벨과 ID에서 재계산한다. 잘못된 역할·미도달·미등록 ID는 효과 없음, 중복 구간은 하나만 적용한다.
- Lv3/5/8의 선택은 **관리 화면**에서 한다. 지도에 미선택 개수가 남고, 동료 명단에도 표시한다. 특성 탭에서 언제든 선택·변경할 수 있으며 미선택 때문에 다음 전투나 날짜 진행을 잠그지 않는다. 결산 연출·리포트는 만들지 않았다.

## 특성 전체 표

각 역할·구간에서 다음 두 개 중 하나를 선택한다. 표의 체력 비율은 해당 피해/회복을 처리하기 직전 기준이며, 금액·피해·회복은 정수 반올림한다.

| 역할 | 레벨 | 이름 / ID | 실제 효과·수치 |
|---|---:|---|---|
| 방패 | 3 | 튼튼한 몸 / shield_endure | 레벨 성장 후 최대 HP ×1.15 |
| 방패 | 3 | 빠른 합류 / shield_march | 이동 속도 ×1.15 |
| 방패 | 5 | 버티기 / shield_last_stand | HP ≤40%이면 받는 피해 ×0.85 |
| 방패 | 5 | 반격 가시 / shield_counter | 실제 HP 손실의 15%를 공격자에게 반사; 보호막 흡수분 제외 |
| 방패 | 8 | 굳센 의지 / shield_resist | 해로운 상태 지속 시간 ×0.75 |
| 방패 | 8 | 곁의 방패 / shield_shelter | 같은 층 거리140 이내 다른 동료 받는 피해 ×0.9; 중첩 없음 |
| 공격 | 3 | 집중 추격 / attack_focus | 같은 적에게 두 번 연속 실제 HP 피해 후 세 번째부터 그 적 피해 ×1.15; 대상 변경 시 초기화 |
| 공격 | 3 | 주변 견제 / attack_sweep | 실제 HP 피해의 20%를 같은 층 거리100 이내 다른 적에게 추가 피해 |
| 공격 | 5 | 긴 사거리 / attack_reach | 기본 공격 사거리 ×1.2 |
| 공격 | 5 | 빠른 추격 / attack_chase | 이동 속도 ×1.2 |
| 공격 | 8 | 거물 사냥 / attack_boss | 보스에게 피해 ×1.15; 기존 이름 기반 보스도 포함 |
| 공격 | 8 | 마무리 / attack_finish | 대상 HP ≤35%이면 피해 ×1.2 |
| 지원 | 3 | 깊은 치유 / support_heal | 주는 회복량 ×1.15 |
| 지원 | 3 | 오래가는 도움 / support_duration | 지원 스킬 지속 시간 값 ×1.2; 재사용 대기·시전 시간 제외 |
| 지원 | 5 | 응급 처치 / support_emergency | 대상 HP ≤35%이면 주는 회복량 ×1.25 |
| 지원 | 5 | 보호 진형 / support_guard | 같은 층 거리140 이내 다른 동료 방어 +2; 중첩 없음 |
| 지원 | 8 | 재정비 / support_recovery | 스킬 재사용 대기 회복 속도 ×1.15 |
| 지원 | 8 | 기동 지원 / support_mobile | 이동 속도 ×1.2 |

- 반사·주변 피해는 다시 특성을 연쇄 발동하지 않는다. 공격력 기반 피해뿐 아니라 임프 고정 피해 주문과 분리된 신규 몬스터 스킬 접촉에도 연결했다. 기존 결산 통계를 재분류하지 않았다.
- 회복·지속시간 특성은 해당 동작을 가진 스킬에 적용한다. 없는 회복 기술을 새로 부여하지 않는다. 지속시간 대상 키는 특성 데이터의 `duration_fields`에 명시했다.
- 이름·설명 모두 ko/en/ja. 현재 앱 언어 선택은 ko/en/zh_CN이므로 zh_CN에서는 새 특성 문구가 영어로 대체된다. 일본어 앱 메뉴 추가는 범위 밖이며 ja 데이터는 직접 검증했다.

## 재선택·롤로 경험치 초안 근거

- 첫 선택 무료, **구간 하나를 변경할 때 금화60**, 이미 선택한 ID를 다시 요청하면 지불하지 않는다. 기존 훈련1회30의 두 배로, 초기 재선택을 막지 않으면서 훈련과 비용을 비교할 수 있는 출발값이다. 잔액 부족 시 ID·금화 모두 유지, 전투 중 변경 금지.
- 롤로: 원정 완료 **60 EXP**, 승리한 방어전 지원 **실제 획득한 보통 웨이브 공유 예산 ×1.0**, 이후 난이도 성장 배율 적용. 원정60은 초반 방어전 한 번 정도의 경험치다. 보상 튜닝이나 난이도 합격 판정은 하지 않았다.
- 활동 직후 출전자 평균 내림 −1레벨까지 부족한 EXP만 보충한다. 평균의 소수 부분은 1 미만이므로 이 하한은 평균과의 격차를 2 미만으로 만든다. 출전자가 없으면 보충 없음. 이미 높은 레벨을 내리지 않는다.
- `growth_activity_ids`는 없는 경우 빈 배열인 선택 필드다. 원정 ID·지원 날짜로 중복 지급을 막고 저장 후에도 유지한다. 패배·재시도 실패에는 지원 경험치가 없다. 새 저장 파일명·형식 버전 없음.
- 보통 단위 흐름(매 지원54 EXP, 원정60 시작; 실제 30일 플레이 결과가 아닌 날짜별 출전자 레벨 입력):

| 날짜 | 출전자 평균 | 롤로 활동 후 Lv | 지원 EXP | 추가 보충 EXP | 격차 |
|---:|---:|---:|---:|---:|---:|
| 5 | 2.667 | 2 | 54 | 0 | 0.667 |
| 10 | 3.667 | 3 | 54 | 0 | 0.667 |
| 17 | 5.667 | 4 | 54 | 18 | 1.667 |
| 30 | 9.667 | 8 | 54 | 686 | 1.667 |

## 실행 검증

실행기는 기존 `python tools/run_v140_stage1.py <Scene>`을 재사용했다. headless·격리 APPDATA·직렬 소유1개, 시작 전 전체 Godot3개 이상이면 60초 간격 대기 규칙을 유지한다. 캡처 인자는 주지 않았고 지원 테스트의 캡처 함수는 headless에서 즉시 반환한다.

| 검사 | 결과 |
|---|---|
| V140Stage2ATest | 325 PASS: 18특성·실제 새 게임 Lv3/5/8 선택/보류·재선택 비용·전투 능력치/스킬·6형식 저장/재로드·옛 저장·롤로 보상 |
| V140Stage1Test | 556 PASS; 특성 없음의 기존 성장·30일 보통 웨이브·쉬움 ×1.25·저장 호환 유지 |
| BasicSupportRecoveryTest | 262 PASS(기존253 + 새9); 실제 거미실 4→4.8초, 포자 회복 특성 중첩·마나/대기 보존 |
| V131DifficultyTest --logic-only | 279 PASS |
| V131DifficultyTest 기본 | 597검사 중 기존 영문 단일행 가정8건 실패 그대로, 새 실패0; stderr0·캡처0 |
| V125FailedBattleProgressRollbackTest | PASS |
| V122SaveProgressionTest | PASS; 의도한 손상 JSON 진단3건은 기존과 동일 |
| SilkyCombatPhase13Test / PopoCombatPhase15Test | 25 / 19 PASS |
| git diff --check | PASS |

- 새 형식6개 각각에서 유료 재선택한 ID·금화·파생 HP 재계산·롤로 중복 방지 기록 유지. 전체 저장 JSON에 `trait_effects` 없음 확인.
- 1.3.1~1.3.3의 새 필드 없는 구6형식 사본과 기존 v5/v6 fixture 이어하기·원본 해시 보존 확인. 실제 사용자 저장에 접근하지 않았다.
- 테스트 작성 중 경계값 반올림·쓰러진 배우 재사용·미입력 플레이어 이름·구 배우에 신규 스킬 사용 등 시험 조건을 수정했다. 마지막 검사 결과만 통과 근거로 사용한다.
- 로그·실행 시각·Godot 수: `tmp/v140_stage1/<Scene>/<실행시각>/`, 직접 근거 `tmp/v140_stage1/stage2a_checks.json`. 산출물은 커밋하지 않는다.
- 전 실행 관측 PC Godot 최대1·직렬 소유1, 각 실행 종료 소유0. 외부 프로세스 조작·그림 작업트리 접근 없음.
- 전체 회귀·전체 플레이·GUI·Sweep·패키징·업로드·별도 검수는 하지 않았다. A4/A5·B/C·D3~D6·A7·3난이도 수치 맞추기는 후속 범위다.

## 변경 파일 (20개)

- `data/monster_growth.json`, `data/monster_traits.json`
- `scripts/systems/monsters/MonsterGrowth.gd`, `scripts/systems/monsters/MonsterTraits.gd`
- `scripts/units/Unit.gd`, `scripts/game/GameRoot.gd`, `scripts/game/CombatSceneController.gd`
- `scripts/combat/DamageService.gd`, `scripts/combat/EchoAlarmRuntime.gd`, `scripts/combat/RoyalSupportRuntime.gd`, `scripts/combat/V130RMonsterSkills.gd`
- `scripts/map_builder/ApprovedPlacementView.gd`, `scripts/ui/ManagementWorkspaceUI.gd`, `scripts/ui/MonsterWorkspaceUI.gd`
- `tools/tests/V140Stage2ATest.gd`, `tools/tests/V140Stage2ATest.tscn`, `tools/tests/BasicSupportRecoveryTest.gd`
- `docs/qa/V140_STAGE2A_GROWTH_CHOICE_2026-11-11.md`, `docs/handoff/V140_STAGE2A_GROWTH_CHOICE_2026-11-11.md`, `docs/handoff/CURRENT.md`
