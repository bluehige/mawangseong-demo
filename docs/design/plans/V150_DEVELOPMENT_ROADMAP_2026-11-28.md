# 1.5.0 패치 개발 예정표 — 본편 완성 (전투 손맛·함정·자유 배치·경제·장식·자율 생활)

- 작성일: 2026-11-28 (사용자 확정 반영)
- 상위 문서: [전체 패치·대형 DLC 마스터 로드맵](MASTER_RELEASE_ROADMAP_2026-11-28.md)
- 기준 코드: `mawangseong` 브랜치 `codex/v141` (`db12cc25`, Steam 1.4.1 빌드 준비 완료 상태)
- 예정 브랜치: `codex/v150` (착수 시 `codex/v141` 최신 커밋 또는 병합된 `main`에서 로컬 분기)
- 예정 버전: **1.5.0** (Android 버전 코드 `10500`, Windows 파일/제품 버전 `1.5.0.0`, 저장 버전 `v5` 선택 필드 확장)
- 상태: **사용자 결정 4건 확정 완료 · Stage 0 착수 가능**

---

## 1. 확정 범위 요약 및 기존 계획서 통합

2026-11-28 사용자 확정에 따라, **1.5.0은 본편 1.x를 완성하는 대형 패치**로 진행하고 대형 DLC 2종은 이후 `2.0.0`·`3.0.0`으로 순차 개발한다([전체 마스터 로드맵](MASTER_RELEASE_ROADMAP_2026-11-28.md) 참고).

### 기존 계획서·백로그 1.5.0 통합표

| 출처 | 항목 | 1.5.0 처리 방식 |
|---|---|---|
| [1.4.1 연계 메모](V141_MONSTER_ATTACHMENT_PLAN_2026-11-26.md#L145-L152) | 길목 자유 배치 + 목줄(`leash_radius`) 완화 | **Stage 1** (확정 규칙: 식량 유지비 한도 내 자유 배치, 입구 앞 안전 2칸·함정 칸·물가만 제외) |
| [1.4.1 연계 메모](V141_MONSTER_ATTACHMENT_PLAN_2026-11-26.md#L145-L152) | 신규 함정 3종(밀치기 발판·폭발 지뢰·공포 석상) + 시너지 표시 | **Stage 2** + 병렬 아트 트랙 |
| [1.4.1 연계 메모](V141_MONSTER_ATTACHMENT_PLAN_2026-11-26.md#L145-L152) | 적 특수 행동 경고(2~3초) → 카운터(저지 성공!) | **Stage 3** |
| [1.4.1 연계 메모](V141_MONSTER_ATTACHMENT_PLAN_2026-11-26.md#L145-L152) | 마왕 권능(남는 마력 소비 전투 액티브 4종) | **Stage 4** (확정 4종: 어둠의 충격파·마왕의 격려·속박의 장막·왕좌의 수호) + 병렬 아트 트랙 |
| [1.5.0 백로그](V150_DLC_BACKLOG_2026-10-15.md) | **① 성 승격 자원(금화 720·악명 720) 실제 지출 재설계** | **Stage 5 (S5-1)** — 사용자 확정으로 1.5.0 포함 |
| [1.5.0 백로그](V150_DLC_BACKLOG_2026-10-15.md) | **② 장식 6종 전투 효과·비용·상한 재설계** | **Stage 5 (S5-2)** — 사용자 확정으로 1.5.0 포함 |
| [1.4.1 연계 메모](V141_MONSTER_ATTACHMENT_PLAN_2026-11-26.md#L145-L152) | 성 안 몬스터 자율 생활 · 말풍선 수다 | **Stage 6** |
| [1.4.1 연계 메모](V141_MONSTER_ATTACHMENT_PLAN_2026-11-26.md#L145-L152) + [백로그](V150_DLC_BACKLOG_2026-10-15.md) | 전투 시간 2분 이내 압축 + **③ 길 길이·배치 장기 실험** + 전체 경제·장식·난이도 재측정 | **Stage 7** |
| [1.5.0 백로그](V150_DLC_BACKLOG_2026-10-15.md) | **④ E18 새 그림 제작·연결** + **⑤ 자연 30일 완주 검증** + 통합 QA | **병렬 아트 트랙 + Stage 8** — 사용자 확정으로 1.5.0 포함 |
| [v0.5 연맹 주간](v0.5/UPDATE5_ALLIANCE_WEEK_SEVEN_NIGHTS_PLAN_2026-07-12.md) | 7밤 반복 모드·경쟁 마왕성·왕관 C07~C12·도전 공방 등 | **`2.0.0` 대형 DLC #1로 순차 이관** |

---

## 2. 전체 개발 순서 한눈에 보기

```mermaid
flowchart TD
    S0["Stage 0: 브랜치 분기 & 1.4.1 기준선 측정"] --> S1["Stage 1: 길목 자유 배치 + 목줄 완화"]
    S1 --> S2["Stage 2: 신규 함정 3종 + 조합 시너지 표시"]
    S2 --> S3["Stage 3: 적 특수 행동 경고(2~3초) -> 카운터(저지 성공!)"]
    S3 --> S4["Stage 4: 마왕 권능 4종(마력 소비) + 전투 HUD 정비"]
    S4 --> S5["Stage 5: 경제·장식 재설계 (승격 720 실제 지출 + 장식 6종 전투 효과/상한)"]
    S5 --> S6["Stage 6: 성 안 몬스터 자율 생활 & 말풍선 수다"]
    S6 --> S7["Stage 7: 전투 2분 압축 · 길/배치 실험 · 전체 경제/난이도 재측정"]
    S7 --> S8["Stage 8: 통합 QA · E18 연결 · 구 저장 호환 · 자연 30일 완주 · 릴리스 준비"]

    ART1["병렬 아트 트랙: 함정 3종 스프라이트 + 권능 4종 아이콘 + E18 새 그림"] -.->|"함정 3종 교체"| S2
    ART1 -.->|"권능 아이콘 교체"| S4
    ART1 -.->|"E18 엔딩 연결"| S8
```

### 왜 이 순서로 개발하는가? (핵심 의존성 5가지)

1. **길목 자유 배치·목줄 완화(Stage 1)가 맨 앞**: 현재 `ApprovedMonsterPlacement.gd`는 건물 슬롯만 받고 `ApprovedBattleController.gd`의 `leash_radius()`가 고정 3칸(`3.0 * 71.554175`)이다. 공간 규칙을 먼저 열어야 함정·교전 위치가 확정된다.
2. **신규 함정 3종(Stage 2) → 카운터(Stage 3)**: 밀치기 발판(강제 이동)·공포 석상(도주)을 만들면서 넣는 상태이상을 Stage 3의 "적 시전 끊기(저지)"에 바로 연결한다.
3. **카운터(Stage 3) → 마왕 권능(Stage 4)**: 충격파 권능을 카운터에 바로 연동하고, 전투 하단 HUD(`ApprovedBattleUI.gd`)를 카운터 알림과 함께 한 번에 정비한다.
4. **경제·장식 재설계(Stage 5)를 전투 기능 직후, 밸런스 측정 직전에 두는 이유**: 승격 자원 금화 720·악명 720 실제 지출은 캠페인 금화·악명 경제를 크게 흔들고, 장식 6종 전투 효과는 아군/왕좌/시설 전투력에 영향을 준다. 전투 기능(Stage 1~4)이 고정된 직후에 경제·장식을 붙이고, 곧바로 **Stage 7에서 720 지출 + 장식 + 함정 + 권능을 한꺼번에 측정해 숫자를 맞추기** 위함이다.
5. **전투 압축·길/배치 실험·난이도 재측정(Stage 7)이 기능 완성 뒤 마지막**: 모든 전투·경제 요소가 들어간 상태에서 한 번만 측정·조정해야 중복 테스트(회당 ~75분)를 막는다.

---

## 3. 단계별 상세 개발 예정표 (Stage 0 ~ Stage 8)

| 단계 | 핵심 목표 | 주요 대상 파일 | 완료 게이트(통과 기준) |
|---|---|---|---|
| **Stage 0** | 브랜치 분기 · 1.4.1 기준선(시간·승률·경제) 기록 | `project.godot`, `export_presets.cfg`, `docs/PRODUCT_VERSIONING.md` | `codex/v150` 분기, 3난이도×3시드 기준선 저장 |
| **Stage 1** | 길목 자유 배치 + 목줄(`leash_radius`) 완화 | `ApprovedMonsterPlacement.gd`, `ApprovedMonsterPlacementUI.gd`, `ApprovedBattleController.gd`, `FacilityGrowth.gd` | 길목 배치/저장/복원/목줄 테스트 PASS + 구 저장 이어하기 PASS |
| **Stage 2** | 신규 함정 3종 + 조합 시너지 미리보기 | `data/facility_growth.json`, `FacilityGrowth.gd`, `ApprovedPlacement.gd`, `ApprovedPlacementView.gd`, `Unit.gd`, `ApprovedBattleController.gd` | 3종 함정 효과·보스 저항·시너지 발동·저장 재로드 PASS |
| **Stage 3** | 적 특수 행동 경고(2~3초) → 카운터(저지 성공!) | `data/v150_counter_rules.json` [NEW], `EnemyTelegraphRuntime.gd` [NEW], `ApprovedBattleController.gd`, `Unit.gd` | 도둑·공병·정예·보스 시전→저지 성공/실패 테스트 PASS |
| **Stage 4** | 마왕 권능 4종(마력 소비) + 전투 HUD 정비 | `data/demon_powers.json` [NEW], `DemonPowerRuntime.gd` [NEW], `ApprovedBattleUI.gd`, `CommandMapFeedback.gd`, `ApprovedBattleController.gd` | 4종 발동·마력 차감·재도전 롤백 PASS + UI 넘침 0건 |
| **Stage 5** | 성 승격 720 실제 지출 + 장식 6종 전투 효과·상한 재설계 | `GameRoot.gd`, `data/castle_evolution_stages.json`, `data/map_builder/decorations.json`, `PlotDecorationRules.gd`, `PlotDecorationSession.gd`, `ApprovedPlacement*.gd`, `ApprovedBattleController.gd` | 중복 차감 0·구 저장 소급 차감 0·장식 상한/무장식 클리어 PASS |
| **Stage 6** | 성 안 몬스터 자율 생활 · 말풍선 수다 | `data/v150_castle_chatter.json` [NEW], `ApprovedMonsterPlacementUI.gd`, `UISettings.gd` | 클릭·드래그·돌보기 간섭 0건, 3언어 말풍선 넘침 0건 |
| **Stage 7** | 전투 2분 압축 · 길/배치 비교 실험 · 전체 경제/난이도 재측정 | `data/waves.json`, `data/difficulty.json`, `V140Stage5GTest.gd` | 보통 전일 평균 ≤120초, 720 지출 포함 3/3 완주, 쉬움≥보통≥어려움 |
| **Stage 8** | 통합 QA · E18 새 그림 연결 · 구 저장 호환 · 자연 30일 완주 · 릴리스 준비 | `council_endings.json`, `ending_two_floors_one_throne.png`, `docs/release/V150_PATCH_NOTES.md`, `tools/tests/` | UI 전수/실제 입력/Forward+ 렌더 FAIL 0 + E18 확인 + 30일 자연 완주 |

---

### Stage 0. 착수 준비 · 기준선 고정

- **S0-1. 브랜치·버전 메타 준비**: `codex/v141`(`db12cc25`)에서 로컬 브랜치 `codex/v150`을 분기하고, `project.godot`, `export_presets.cfg`(Android 버전 코드 `10500`, Windows `1.5.0.0`), `docs/PRODUCT_VERSIONING.md`에 1.5.0 작업 시작 상태를 기록한다.
- **S0-2. 1.4.1 기준선 측정**: 변경 전 코드에서 3난이도 × 3시드(`130401`~`130403`) 전투 시간·승률·왕좌 잔여 HP·**DAY14~16 누적 금화/악명**을 측정해 `tmp/v150_baseline/`에 보관한다(Stage 5 승격 720 지출과 Stage 7 시간 압축 비교 기준).

> [!NOTE]
> 테스트·측정 실행 전에 다른 프로젝트(동급생리메이크)의 Godot 프로세스가 떠 있지 않은지 확인한다. PC 전체 Godot 수는 3개 이하로 제한한다.

---

### Stage 1. 길목 자유 배치 + 목줄(Leash) 완화

- **S1-1. 길목 배치 데이터 모델 확장 (`scripts/map_builder/ApprovedMonsterPlacement.gd`)**
  - 확정 규칙: **식량 유지비 한도 안에서 길목(`road_cells`) 어디든 자유 배치**. 단, **입구 앞 안전 2칸, 함정 칸, 물가 타일, 건물 내부**는 `put()`·`sanitize()`에서 배치 불가로 막는다.
  - 기존 건물 슬롯 형식(`{"building": id, "slot": idx}`)에 더해 **길목 타일 형식(`{"road": [x, y]}`)** 을 저장·복원하고, 옛 저장(`{"building", "slot"}`)은 100% 그대로 읽는다.
- **S1-2. 길목 배치 UI·자동 배치 (`scripts/map_builder/ApprovedMonsterPlacementUI.gd`)**
  - 드래그/탭 배치 중 놓을 수 있는 길목 칸과 금지 칸(입구 앞 2칸·함정·물가)을 시각적으로 구분해 하이라이트하고, 길목 배치 몬스터의 `defense_home()` 좌표를 정확히 계산한다.
  - `auto_place()`/`recommend()`는 기존 건물 슬롯 배치를 기본으로 유지하되 길목 배치 인원을 포함해 식량 유지비를 계산한다.
- **S1-3. 목줄(`leash_radius`) 완화 (`scripts/game/ApprovedBattleController.gd`)**
  - 현재 L345의 고정 3칸(`3.0 * 71.554175`)을 역할·상황에 맞게 완화한다(근접/추격형 확대, 집결·집중 공격 명령 중 유연화). 본진 이탈 폭주를 막기 위해 최대 상한선과 복귀(`return_home()`) 규칙은 유지한다.
- **S1-4. 시설 범위 미리보기 보정 (`scripts/systems/FacilityGrowth.gd`)**
  - `preview_model()`이 건물 슬롯뿐 아니라 길목에 서 있는 몬스터도 시설 버프 범위(`s.influence`) 안 수비수로 세도록 수정한다.
- **완료 게이트**: `V140Stage1Test` PASS + 길목 배치/금지 칸/저장 복원/목줄 완화 신규 테스트 PASS + 1.3.3/1.4.0/1.4.1 저장 이어하기 PASS.

---

### Stage 2. 신규 함정 3종 + 조합 시너지 표시

- **S2-1. 함정 3종 데이터·비용·문구 (`data/facility_growth.json`, `scripts/systems/FacilityGrowth.gd`)**
  - 기존 `spikes`(가시), `sticky`(끈적)에 아래 3종을 추가하고 한·영·중·일 설명을 작성한다.
    1. **밀치기 발판 (`push_pad`)**: 밟은 적을 입구 방향(뒤쪽 길)으로 일정 칸 밀쳐낸다(재발동 대기 포함).
    2. **폭발 지뢰 (`blast_mine`)**: 적이 밟거나 근접하면 범위 폭발 피해 + 짧은 경직을 준다(긴 재장전 또는 전투당 발동 제한으로 남용 방지).
    3. **공포 석상 (`fear_statue`)**: 주변 적에게 짧은 공포(입구 방향 도주)를 건다(보스·정예는 지속 시간 감소 또는 면역 쿨타임 적용).
- **S2-2. 건설·철거·카탈로그 연결 (`scripts/map_builder/ApprovedPlacement.gd`)**
  - 신규 함정 3종을 `catalog`에 등록하고, 길 재계산 시 도로 상실 검증(`trap_has_lost_its_road`) 및 철거 환급이 동일하게 작동하게 한다.
- **S2-3. 강제 이동·공포 상태이상 (`scripts/units/Unit.gd`, `scripts/units/ApprovedBattleUnit.gd`)**
  - 도로 경로를 따라 뒤로 밀리는 넉백 처리와 공포 도주 상태를 추가하며 `clamp_to_walkable`로 벽·건물 관통을 차단한다.
- **S2-4. 함정 발동·조합 시너지·통계 (`scripts/game/ApprovedBattleController.gd`)**
  - `apply_cell_traps()` 확장 + 함정 조합 시너지(`끈적+폭발` 연쇄 추가 피해, `밀치기→가시` 콤보 피해, `공포+망루` 공포 지속 연장) 판정 및 결산 통계(`trap_damage`, `synergy_applications`) 합산.
- **S2-5. 배치 미리보기 시너지 표시 (`scripts/map_builder/ApprovedPlacementView.gd`, `FacilityGrowth.gd`)**
  - 함정이나 건물을 놓기 전 미리보기에서 인접 함정·시설과 시너지가 연결되는 칸을 강조선/배지로 바로 표시한다.
- **아트 연동**: 플레이스홀더로 로직 검증 후 병렬 아트 트랙의 3종 스프라이트로 교체한다.
- **완료 게이트**: 함정 3종 발동·보스 저항·시너지 계산·저장 재로드 테스트 PASS.

---

### Stage 3. 적 특수 행동 경고(2~3초) → 카운터(저지 성공!) 시스템

- **S3-1. 카운터 대상 특수 행동 정의 (`data/v150_counter_rules.json` [NEW], `scripts/combat/EnemyTelegraphRuntime.gd` [NEW])**
  - 카운터 대상 적 행동을 데이터로 정의한다: 도둑 금고 절도 시전, 공병 시설 무력화 시전, 정예/보스 강공격·돌진 준비 등.
- **S3-2. 2~3초 시전 경고 연출 (`scripts/units/Unit.gd`, `ApprovedBattleController.gd`)**
  - 발동 전 2~3초 예고 시간 동안 머리 위 시전 게이지 + 바닥 위험 원 + 경고음을 출력한다. 기존 `tick_theft()`, `engineer` 무력화, 보스 패턴과 충돌 없이 통합한다.
- **S3-3. 저지(카운터) 판정 및 보상 연출**
  - 예고 중 **밀치기·공포·기절(`action_interrupt_timer`)·집중공격 명령·카운터 스킬·어둠의 충격파(마왕 권능)** 가 적중하면 시전을 취소하고 **"저지 성공!"** 팝업(한·영·중) + 추가 경직 + 보너스 마력/피해를 부여한다.
- **S3-4. 결산 기록 연결**: 전투 결산에 `카운터 성공 횟수`를 기록하고 보스 단계 잠금/진행 불능이 없는지 확인한다.
- **완료 게이트**: 도둑·공병·정예·보스 각 시전→저지 성공/미저지 자동 테스트 PASS.

---

### Stage 4. 마왕 권능 4종 (남는 마력 소비) + 전투 HUD 정비

- **S4-1. 마왕 권능 4종 데이터·런타임 (`data/demon_powers.json` [NEW], `scripts/combat/DemonPowerRuntime.gd` [NEW])**
  - 확정 4종을 `GameState.mana` 소비 액티브로 구현한다(소비 마력·쿨타임·해금 성 단계 정의):
    1. **어둠의 충격파** (지정 위치): 범위 적 피해 + 밀치기 + **특수 행동 카운터 저지**
    2. **마왕의 격려** (아군/범위): 공격 속도 상승 + 소량 즉시 회복
    3. **속박의 장막** (지정 위치): 일정 시간 적 이동 둔화 + 받는 피해 증가 장판
    4. **왕좌의 수호** (왕좌/아군): 왕좌와 인근 아군에게 일시 보호막 부여
- **S4-2. 전투 자원·재도전 롤백 연동 (`scripts/game/ApprovedBattleController.gd`)**
  - 승리 결산 시 `view.placement.resources.mana`에 소비 마력을 정확히 반영하고, 패배 후 재도전 시 `battle_resource_start` 기준으로 복구한다.
- **S4-3. 전투 HUD 통합 정비 (`scripts/ui/ApprovedBattleUI.gd`, `scripts/ui/CommandMapFeedback.gd`)**
  - 기존 전술 명령 4종 + 속도 버튼 구성을 유지하면서 현재 마력과 **권능 4버튼**, 지점 지정 미리보기 원을 배치한다. 모바일(`2340×1080`) 터치 최소 크기·PC(`1280×720`) 겹침 0 준수.
- **S4-4. 첫 권능 해금 시 짧은 1회 안내 툴팁 추가(강제 멈춤 최소화)**.
- **아트 연동**: 병렬 아트 트랙의 권능 아이콘 4종 적용.
- **완료 게이트**: 권능 4종 발동·마력 차감·재도전 롤백 PASS + `V140Stage6UITest`(android/pc720) 실패 0건.

---

### Stage 5. 경제·장식 재설계 *(2026-10-15 백로그 2건 통합)*

#### S5-1. 성 승격 자원(금화 720·악명 720) 실제 지출 재설계
- **대상**: `scripts/game/GameRoot.gd`(`_stage_two_upgrade_cost()` L9538, `_stage_two_upgrade_budget_ready()` L9548, `_apply_castle_evolution_for_day()`, `_apply_council_plot_progression()`, L12375/L12537 안내), `data/castle_evolution_stages.json`, 한/영/중 대사(`data/localization/`).
- **구현 규칙**:
  1. 현재 `can_pay({"gold": 720, "infamy": 720})` 보유 검사만 하던 Stage 02(소마왕성) 승격을 **승격 확정 시점 1회 실제 차감**으로 전환한다.
  2. 선택 저장 필드 `campaign_stage_two_upgrade_paid: bool`을 도입해 **중복 차감을 원천 차단**한다.
  3. **패배/재도전 롤백**: 승격 심사 직후 전투 패배 시 차감 전 상태로 깔끔히 되돌린다.
  4. **의회 지연 승격**: DAY14~15 시점에 자원이 부족해 지연됐다가 이후 DAY16+에서 조건을 채운 경우에도 정확히 1회만 차감·승격한다.
  5. **구 저장 보호**: 이미 Stage 02 이상(`stage >= 2` 또는 `DAY15+` 승격 완료)인 1.3.3~1.4.1 저장을 불러올 때는 지불 완료로 간주해 **소급 차감하지 않는다**.
  6. **문구 동기화**: `GameRoot.gd:12375`·`12537` 및 한·영·중 대사/안내의 "심사 시 차감되지 않습니다" 문구를 "승격 확정 시 금화 720·악명 720을 소모합니다"로 일치시킨다.

#### S5-2. 장식 6종 전투 효과·비용·상한 재설계
- **대상**: `data/map_builder/decorations.json`(횃불·마왕 깃발·해골 더미·자수정·수호 동상·용암 화로 6종), `scripts/map_builder/PlotDecorationRules.gd`, `scripts/map_builder/PlotDecorationSession.gd`, 그리고 **현행 맵 빌더(`ApprovedPlacement.gd`, `ApprovedPlacementView.gd`, `ApprovedBattleController.gd`) 연결 브리지**.
  *(현재 코드 기준 `PlotDecorationSession`은 구 `BuildingPlacementController.gd`에 연결돼 있으므로, 1.5.0에서 현행 `ApprovedPlacement` 관리/전투 루프에서도 배치·적용되도록 통합한다.)*
- **구현 규칙**:
  1. **무료·256개 무제한 폐지 → 비용 + 수량/효과 상한 도입**:
     - 각 장식에 적정 **금화 비용**(철거 시 일부 환급)과 **종류별 배치 상한**(또는 위압감 평가 구간 캡)을 설정한다.
     - 6종 각각에 작지만 직관적인 **고유 전투/성 방어 효과**(예: 횃불=인접 수비수 명중/시야 보조, 마왕 깃발=아군 사기/공격 소폭 보너스, 해골 더미=적 이동/공포 저항 소폭 약화, 자수정=마력 회복 소량 보조, 수호 동상=왕좌/인접 방어 소폭 보너스, 용암 화로=인접 화상/가시 보조)를 부여하되, **동종 무한 중첩 불가 + 총합 전투 보너스 상한(캡)** 을 엄격히 걸어 256개 도배 꼼수를 막는다.
  2. **구 저장 호환**: 옛 저장에 이미 무료로 많이 놓인 장식이 있어도 강제 삭제하지 않으며, 상한까지만 전투 효과를 인정하고 안내한다.
  3. **강요 금지 원칙**: 장식을 하나도 놓지 않아도 보통 난이도 클리어가 가능해야 한다(Stage 7에서 무장식 vs 풀장식 비교 검증).
- **완료 게이트**: 승격 720 지출/롤백/지연 승격/구 저장 소급 방지 테스트 PASS + 장식 비용/상한/전투 효과/무장식 클리어 테스트 PASS.

---

### Stage 6. 성 안 몬스터 자율 생활 · 말풍선 수다

- **S6-1. 성 일상 수다 데이터 (`data/v150_castle_chatter.json` [NEW])**
  - 몬스터별 혼자 중얼거리기 + 같은 방/인접 짝꿍(합동기 동료 포함) 2인 짧은 대사를 한·영·중 3개 언어로 작성(한국어 34자, 영어 72자, 중국어 34자 이내).
- **S6-2. 자율 배회 + 수다 연출 (`scripts/map_builder/ApprovedMonsterPlacementUI.gd`)**
  - 건물/길목 배치 몬스터가 담당 자리 주변 좁은 안전 반경을 천천히 거닐다 쉬며, 한 번에 1~2마리씩만 말풍선을 띄운다.
  - 말풍선은 `MOUSE_FILTER_IGNORE`로 처리해 **클릭·드래그·즉시 돌보기를 절대 방해하지 않는다**.
- **S6-3. 설정 토글 (`scripts/core/UISettings.gd`)**: 설정창에 `성 안 자율 수다 표시` ON/OFF 토글 추가.
- **완료 게이트**: 관리 화면 조작 간섭 0건, 창 모드 렌더 깜빡임/레이어 오류 0건, 3언어 말풍선 넘침 0건.

---

### Stage 7. 전투 시간 다이어트 · 길/배치 실험 · 전체 경제/난이도 재측정 *(백로그 1건 통합)*

- **S7-1. 병목 날짜 분리 진단**: Stage 1~5 기능이 모두 들어간 상태에서 3난이도 × 3시드 봇 측정으로 Stage 0 기준선과 비교해 2분 초과 날짜 원인을 분리한다.
- **S7-2. 웨이브 압축 및 경제·난이도 재조정 (`data/waves.json`, `data/difficulty.json`)**
  - 불필요한 웨이브 출현 공백을 줄여 보통 난이도 전투를 **2분 이내**로 압축한다.
  - **720 금화·악명 실제 지출** 때문에 DAY14~16 구간에 막힘 벽이 생기지 않는지(어려움 포함) 캠페인 경제 곡선을 검증한다.
  - **필수 원칙**: 마왕 권능·신규 함정·장식 없이도 보통 난이도 클리어가 가능해야 한다(강요 금지).
- **S7-3. 백로그 통합 항목: 길 길이·배치 장기 밸런스 실험**
  - 근거리 배치 / 기본 건물 배치 / 길목 자유 배치 3패턴 × 주요 날짜(`DAY12/15/16/18/23/27/30`) × 여러 시드로 왕좌 피해·목표 무력화·절도·지원 도착·승리율을 기록하고 보고서를 남긴다.
- **완료 게이트**: `V140Stage5GTest` + 3난이도×3시드 측정에서 미종료 0건, 보통 모든 전투일 평균 ≤120초, 쉬움 ≥ 보통 ≥ 어려움 순서 유지, 720 지출로 인한 억지 벽 0건.

---

### Stage 8. 통합 QA · E18 새 그림 연결 · 자연 완주 · 릴리스 준비 *(백로그 2건 통합)*

- **S8-1. E18 새 그림 연결 (`data/regular_version/update4/council_endings.json`, `assets/ui/endings/update4/ending_two_floors_one_throne.png`)**
  - 기존 두 층 구도 그림 원본은 백업/기록 보존하고, 현행 1층 확장 구역과 본성이 연결 통로로 이어진 방어 서사에 맞는 새 E18 일러스트를 교체 연결한다.
  - 실제 엔딩 화면(`E18: 넓어진 땅, 하나의 왕좌`)에서 출력·여백·해상도를 직접 확인한다.
- **S8-2. 구 저장 호환 전수 검사**: 1.3.3 / 1.4.0 / 1.4.1 저장 이어하기 → Stage 1~6 신규 기능 사용 → 저장 → 재로드 100% 통과.
- **S8-3. UI 넘침 + 실제 입력 + Forward+ 렌더링 검사**
  - `V140Stage6UITest` (`android` 2340×1080, `pc720` 1280×720 × 3언어 × 글자 3단계) 실패 0건.
  - `run_v140_stage6f.py input`(ko/en/zh_CN) 및 `render`(창 모드 Forward+) 실패 0건.
- **S8-4. 백로그 통합 항목: 자연 30일 완주 검증 + 패치 노트**
  - 최종 실행 파일(EXE/AAB)로 새 게임부터 DAY30까지 자동 날짜 이동·픽스처 없이 **자연 진행 완주 검증**(기본/의회 회차 실행 범위와 미실행 범위 구분 기록)을 완료하고, 3개 언어 `docs/release/V150_PATCH_NOTES.md`를 작성한다.
- **S8-5. 패키지 준비**: 사용자 확인 후 Steam Windows 및 Android AAB(`10500`)를 `release/<플랫폼>-1.5.0-<용도>/`에 준비한다(push·태그·업로드·`main` 병합은 사용자 별도 지시 시에만 수행).

---

## 4. 병렬 트랙: 신규 그래픽·일러스트 제작 계획

| 대상 | 위치 및 규격 | 제작 방식과 순서 |
|---|---|---|
| **① 신규 함정 3종 스프라이트** (`push_pad.png`, `blast_mine.png`, `fear_statue.png`) | `assets/maps/v130r_step1/traps/` (기존 `spikes.png`, `sticky.png` 동일 규격·아이소메트릭 바닥 정렬) | Stage 2 플레이스홀더 구현 → 한 컷 시안 사용자 확인 → 최종 교체. 알파 검사·`SOURCE.md` 필수 |
| **② 마왕 권능 4종 아이콘** | `assets/maps/v130r_step4/` (기존 `tactic_*.png` 동일 규격, `CommandGold.gdshader` 호환) | Stage 4 HUD 정비 전 시안 확정·적용 |
| **③ E18 새 그림** (`ending_two_floors_one_throne.png`) | `assets/ui/endings/update4/` (기존 2층 구도 원본 보존 뒤 1층 확장 구역 방어 서사로 재제작) | GPT 내부 이미지 생성, 원본/런타임 분리·`SOURCE.md`·알파 검사 후 Stage 8에서 실제 엔딩 화면 확인 |

---

## 5. 사용자 확정 결정 기록 (2026-11-28)

| # | 결정 항목 | 확정 내용 |
|---|---|---|
| 1 | **전체 로드맵 순서** | **확정**: `1.4.1 → 1.5.0(본편 완성) → 2.0.0 대형 DLC #1(구 v0.5) → 3.0.0 대형 DLC #2(구 v0.6)` 순차 개발 ([마스터 로드맵](MASTER_RELEASE_ROADMAP_2026-11-28.md)) |
| 2 | **10-15 보류 백로그 3건** | **확정 (전부 1.5.0 포함)**: 승격 720 실제 지출(Stage 5) + 장식 전투 효과·상한 재설계(Stage 5) + E18 새 그림(아트 트랙·Stage 8) |
| 3 | **마왕 권능 4종** | **확정 (초안 채택)**: 어둠의 충격파 / 마왕의 격려 / 속박의 장막 / 왕좌의 수호 |
| 4 | **길목 자유 배치 규칙** | **확정**: 식량 유지비 한도 안에서 길목 자유 배치(입구 앞 안전 2칸·함정 칸·물가만 제외) |

---

## 6. 리스크 및 1.4.0·1.4.1 교훈 체크리스트

- **저장 호환은 항상 "없으면 기본값"**: 신규 필드(`road` 좌표, `campaign_stage_two_upgrade_paid`, 장식 비용/상한, 권능 해금 등)가 없는 1.3.3~1.4.1 저장을 열어도 오류·소급 차감·장식 삭제가 일어나지 않게 처리한다.
- **Godot 동시 실행 제한 준수**: 측정·테스트 전 PC 전체 Godot 수가 3개 이하인지 확인하고, 다른 프로젝트(동급생리메이크) Godot은 절대 건드리지 않는다.
- **헤드리스 검사만 믿지 않기**: 배치·넘침 검사뿐 아니라 실제 클릭과 창 모드 Forward+ 렌더 깜빡임 검사를 Stage 4·6·8에서 반드시 돌린다.
- **규칙 문구는 예외까지 함께 쓰기**: 작업 지시서에 예외 조건(길목 금지 칸, 구 저장 720 소급 차감 면제, 장식 캡·무장식 클리어 보장, 보스 공포 면역/저항, 권능 마력 재도전 롤백)을 명시한다.
- **밸런스는 기능 완성 후 마지막에 집중**: Stage 1~5 구현 중에는 기능 통과만 보고, Stage 7에서 경제·장식·함정·권능·길 배치를 한꺼번에 맞춰 75분짜리 재측정을 최소화한다.

---

## 7. 핵심 검증 명령어 요약

- **기존 회귀(단계별 필수)**:
  - `python tools/run_v140_stage1.py V140Stage1Test`
  - `python tools/run_v140_stage1.py V140Stage2ATest` / `V140Stage2BTest` / `V140Stage3Test` / `V140Stage4Test` / `V131DifficultyTest`
- **1.5.0 신규 테스트(단계별 추가)**:
  - `V150RoadPlacementTest` (Stage 1), `V150TrapSynergyTest` (Stage 2), `V150CounterTest` (Stage 3), `V150DemonPowerTest` (Stage 4), `V150EconomyDecorationTest` (Stage 5), `V150ChatterTest` (Stage 6)
- **UI 넘침 전수 검사**:
  - `V140Stage6UITest` (`size=2340x1080 suite=android --mobile-touch-ui`, `size=1280x720 suite=pc720`)
- **실제 입력·Forward+ 렌더링 검사**:
  - `python tools/run_v140_stage6f.py input language=ko` (및 `en`, `zh_CN`)
  - `python tools/run_v140_stage6f.py render`
- **난이도·경제·전투 시간 측정**:
  - `MAWANG_QA_OUTPUT=tmp/v150_stage7 python tools/run_v140_stage1.py V140Stage5GTest`
