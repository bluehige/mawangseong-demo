# 0186 / 1.4.0 성장 표시·리포트 검증

- 작업 기준 `05152649e3e4d8bfc5e9755ae3ce487f1e65cb85`, `codex/v140`만 변경. 계획 A4·A5와0184/0185 인계를 기준으로 구현했다.
- 기존 레벨업 카드의 레벨 전환·EXP 진행 계산을 `GrowthPresentation.level_card`와 현재 `ResultWorkspaceUI`로 옮겼다. 옛 결산의 카드 함수도 같은 렌더러에 위임한다.
- 현재 결산의 기존 스크롤에 레벨업 카드3개 + `외 N마리 · 모두 보기`를 표시한다. 확장하면 모든 몬스터의 이전→이후 레벨/HP/ATK/DEF, 지원 효과%를 볼 수 있다. 능력치는 `MonsterGrowth.stats_at_level` 기준이며 일시적 전투 강화는 포함하지 않는다.
- 지원 전용 롤로도 실제 지원 보상으로 레벨업하면 카드에 포함한다. 출전 전용 집중성장 버튼은 롤로에게 생성하지 않는다. 기존 보상/특성/훈련 수치는 바꾸지 않았다.
- 카드에 Lv3/5/8 미선택을 표시하고 기존 관리 특성 화면으로 이동한다. 이름·설명은0185 특성 데이터 재사용. 선택하거나 보류한 뒤 같은 날짜 결산으로 돌아오며 이 왕복 상태도 선택 필드로 저장한다. 다음 날짜 잠금 추가 없음.

## 전투 구간 표시

| 레벨 | 이름표 테두리 | 발밑 고리 표식 | 색 |
|---|---:|---:|---|
| 1~2 | 1px | 1개 | 회녹 |
| 3~4 | 2px | 2개 | 청록 |
| 5~7 | 3px | 3개 | 금색 |
| 8+ | 4px | 4개 | 보라 |

- `Unit.setup`에서 레벨을 받아 표시를 한 번 만들고, 현재 Approved 전투의 지도 시각 노드에 연결했다. 이름표 자식의 테두리는 이름표 재배치와 함께 이동하고, 고리는 배우의 발 위치를 따른다. 쓰러지면 숨긴다.
- 단순 도형/기존 UI만 사용했다. 새 그림·셰이더·효과음 파일 없음. 고리와 이름표 패널은 프레임마다 생성하지 않는다. 40마리 갱신 시 기존 노드 유지 검사 통과; FPS·실화면 검증은 하지 않았다.

## 승급 연출

- 기존 `evolution_rules.json`의6형태(`slime_gate_bulwark`, `slime_rescue_alchemy_gel`, `goblin_ambush_captain`, `goblin_vault_keeper`, `imp_flame_adept`, `imp_ember_shaman`) ID·초상화·이름·전투 그림 경로 재사용.
- 상태/비용을 먼저 확정한 뒤 1.5초 초상 교차 전환·빛·크기 변화·새 형태 이름을 표시한다. 기존 `SkillActionStage` 시계와 `combat.outcome.reward` 효과음 사용. 건너뛰기/자동 종료는 상태를 다시 변경하지 않는다.
- 연출은 `{form_id,before_portrait,after_portrait,display_name,seconds,sound_event}` 데이터만 받는다. 규칙의 선택 `presentation` 값으로 길이/소리를 덮어쓸 수 있어 후속32형태는 같은 경로를 사용한다. 새32형태·승급 조건/상한/A7 연결은 추가하지 않았다.

## 리포트와 저장

- 한 줄 우선순위: 같은 난이도의 이전 **승리**보다 0.1초 이상 빠름 → DAY1 동료 피해 집계보다1% 이상 증가 → 실제 레벨업 횟수 → 생략. 패배는 비교 기록을 갱신하지 않으며 난이도가 바뀌면 이전 비교를 사용하지 않는다.
- DAY1 피해는 그날 실제 결산 통계가 있을 때만 기록한다. 기존 저장을 열면서 과거 수치를 만들지 않는다. 전체 피해 증가가 전투력/DPS 증가를 뜻한다고 해석하지 않는다.
- DAY10/20/30은 각 동료의 첫 관측 레벨→현재 평균, 최다 성장 동료, 유효하게 선택한 특성 수를 표시한다. 늦게 합류한 동료의 기준은 그 동료를 처음 기록한 시점이다. 새 기록이 없는 옛 저장에서는 생략한다.
- 필요한 선택 필드: `personal_record.growth_origin`, `result.growth_report_state`, `result.trait_return_to_result`, `result.summary.growth_report`. 없으면 빈 기록/false. 파일명과 저장 형식 버전은 유지한다. UI 능력치를 저장하지 않는다.
- 새 문구17키는 ko/en/ja로 작성했다. 기존 앱의 언어 선택 ko/en/zh_CN은 유지하고 새 zh_CN 문구는 영어 대체. 일본어 앱 메뉴는 추가하지 않았다.

## headless 실행 검사

명령: `python tools/run_v140_stage1.py <Scene>` (기존 직렬·격리 프로필 실행기 재사용).

| 검사 | 결과 |
|---|---|
| V140Stage2BTest | 984 PASS / stderr0 |
| V140Stage2ATest | 325 PASS |
| V140Stage1Test | 556 PASS |
| BasicSupportRecoveryTest | 262 PASS |
| V125FailedBattleProgressRollbackTest | PASS |
| V122SaveProgressionTest | PASS; 의도한 손상 JSON 진단3건은 기존과 동일 |
| V131DifficultyTest 기본 | 597검사 중589통과·기존 영문 단일행 가정8건 그대로; 새 실패0·stderr0 |
| git diff --check | PASS |

- 직접984: 24종×구간별 전후 능력치 공식 일치,8마리 묶음/확장, 알림→선택→결산 왕복, 롤로 카드, Lv2/3·4/5·7/8 경계, 기존6승급 실제 실행/스킵/비용1회/자동 종료, 데이터 전용 가상 형태, 리포트 무기준/악화/개선·DAY10/20/30을 검사했다.
- ko/en/zh_CN 현재 화면에서 글자3단계(1.0/1.15/1.3)의 카드 줄바꿈·세로 크기·가로 스크롤 없음 검사. ja는17키 존재 및 같은 줄바꿈 라벨의3단계 크기 검사. 렌더 픽셀 검수나 GUI 캡처를 했다고 판정하지 않는다.
- 새 필드가6저장 형식에 기록됨을 확인하고 최신형에서 기록·개인 기준·특성 선택 왕복을 저장/재로드했다. 새 필드 없는 구6형식 사본과 기존 v5/v6 fixture 이어하기·원본 해시 보존도 통과했다. 실제 사용자 저장 미접근.
- 작성 중 버튼의 임시 객체 수명, 묶음 확장, 기존 스탯바의 고정 앵커 경고를 수정했다. 최종 검사에 경고/새 오류 없음. 승급 유대 조건과 JSON 정수/실수 변환은 테스트 조건에 반영했다.

## DAY1~12 흐름 근거

새 게임을 만들고 보통 웨이브 EXP 예산, 피해/시간을 입력해 **공용 실제 결산 함수와 현재 UI**를 연속 실행했다. 승률·실전 성능 측정이나 전체 플레이가 아니다. 시간은 하루마다2초 감소, 피해는 하루마다 증가하도록 입력해 리포트의 선택 결과를 확인했다.

| DAY | 레벨업한 동료 수 | 푸딩 Lv / 구간 | 미선택 구간 수 | 표시 |
|---:|---:|---|---:|---|
| 1 | 0 | 1 / 1 | 0 | 근거 없는 과거 비교 생략 |
| 2 | 3 | 2 / 1 | 0 | LEVEL UP · 이전 승리보다2초 빠름 |
| 3 | 1 | 2 / 1 | 1 | 고브 특성 도달 알림 |
| 4 | 2 | 3 / 2 | 3 | 푸딩 구간 변경·특성 알림 |
| 5 | 1 | 3 / 2 | 3 | 카드·선택 이동 가능 |
| 6 | 2 | 4 / 2 | 3 | 카드·리포트 |
| 7 | 0 | 4 / 2 | 3 | 레벨업을 만들지 않고 리포트만 |
| 8 | 1 | 4 / 2 | 4 | 다음 특성 구간 알림 |
| 9 | 2 | 5 / 3 | 6 | 푸딩 구간 변경 |
| 10 | 0 | 5 / 3 | 6 | 성장 돌아보기 카드 |
| 11 | 3 | 6 / 3 | 6 | LEVEL UP 카드 |
| 12 | 0 | 6 / 3 | 6 | 기존 알림 유지·리포트 |

- 보류한 선택을 계속 남겨 둔 시험이다. 별도 흐름에서 실제 선택 후 알림 해제와 결산 복귀를 확인했다. Lv8+는 독립 경계 시험으로 확인했다.
- 로그/수치: `tmp/v140_stage1/stage2b_checks.json`, 각Scene 실행 폴더. 소유1개 직렬·시작 전 전체3개 이상이면60초 간격 대기, 외부 Godot 조작 없음. 관측 실행 중 PC 최대3·각 종료 소유0.
- 전체 회귀·전체 플레이·별도 검수·GUI·캡처·Sweep·export·새 자산·원격 작업은 하지 않았다. 읽기 전용 하위 에이전트는 기존 승급 자산/함수 조사만 수행했다.

## 변경 파일 (17개)

- `data/growth_presentation.json`
- `scripts/systems/monsters/GrowthPresentation.gd`, `scripts/systems/monsters/MonsterGrowth.gd`
- `scripts/game/CombatSceneController.gd`, `scripts/game/GameRoot.gd`, `scripts/game/ManagementSceneController.gd`
- `scripts/ui/MonsterWorkspaceUI.gd`, `scripts/ui/PromotionPresentation.gd`, `scripts/ui/ResultWorkspaceUI.gd`
- `scripts/units/ApprovedBattleUnit.gd`, `scripts/units/GrowthBandAura.gd`, `scripts/units/Unit.gd`
- `tools/tests/V140Stage2BTest.gd`, `tools/tests/V140Stage2BTest.tscn`
- `docs/qa/V140_STAGE2B_GROWTH_PRESENTATION_2026-11-11.md`, `docs/handoff/V140_STAGE2B_GROWTH_PRESENTATION_2026-11-11.md`, `docs/handoff/CURRENT.md`
