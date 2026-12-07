# 1.4.1 패치 계획 — 내 식구 만들기 (애착·돌보기·생동감)

작성: 2026-11-26 · 상태: **구현 및 자동 테스트 검증 완료** · 현재 작업: `codex/v140` 위에서 1.4.1 핵심 개선 + 안전 부분 최적화 일괄 반영 (미커밋)

## 이 파일이 왜 필요한지

1.4.0에서 별명·전적·돌보기·유대 효과·32종 승급의 뼈대가 들어갔지만, 실제 플레이에서 **"내 몬스터가 살아 숨 쉬는 식구 같다"**는 체감은 아직 부족하다. 이 문서는 **새 그림 제작 없이** 기존 자산과 코드 구조를 최대한 활용해 1.4.0 출시 직후 바로 적용할 **1.4.1 「내 식구 만들기」** 패치의 확정 방향과 상세 구현 명세를 정리한다.

---

## 1. 배경 및 목표 (1.4.0 이후 남는 5대 애착·교감 병목)

| # | 현재 문제 (1.4.0 코드 기준) | 1.4.1 목표 |
|---|---|---|
| 1 | 돌보기 1회 보상이 유대 `+0.25` 소수점 누적이라 체감이 없고, 유료 간식(식량 1)과 무료 쓰다듬기의 보상이 같으며, 전투 대사(`barks.json`)를 그대로 재활용함 | 정수 유대 보상(`+2`/`+4`), 간식 전용 다음 방어전 버프, 24종 전용 짧은 반응 대사 도입 |
| 2 | 유대 전투 효과가 보호막 2%·첫 피격 -5%·위기 회복 3%로 작아 전투 중 눈에 띄지 않으며, 식구 버팀 대사가 공용 한 줄임 | 효과를 체감 수치(8% / 25% / 12%)로 상향하고, 위기 버팀 시 종별 고유 대사 + 황금 연출 출력 |
| 3 | 성 관리 화면의 배치 몬스터가 정지 그림 1장(`Sprite2D`, frame 0)으로 멈춰 있고, 돌보려면 8개 탭 맨 끝까지 들어가야 함 | `AnimatedSprite2D`(`idle_down`)로 대기 애니메이션을 재생하고, 성 지도 위 몬스터 클릭 카드에서 즉시 쓰다듬기·간식 실행 |
| 4 | 이미 구현된 16종 합동기(동료 케미) 편성·사용이 `campaign_cycle_index >= 2` 조건으로 2회차 이후에만 열려 있음 | 1회차 중반(DAY 8+ 또는 1개 해금 시)부터 개방하고, 해금 조건을 완화해 첫 플레이에서도 동료 협동 필살기 체험 |
| 5 | 몬스터 관리 화면이 8개 탭(2줄)으로 흩어져 있어 원하는 기능을 한눈에 찾기 어려움 | 1줄짜리 **4개 탭(`성장` / `전투` / `식구` / `인연`)**으로 통합 (옛 탭 키 하위 호환 유지) |

```mermaid
flowchart LR
    A["성 지도 위 몬스터\n(숨 쉬는 대기 모션)"] -->|클릭| B["즉시 쓰다듬기 / 특식 간식\n(폴짝 + 하트 + 전용 말풍선)"]
    B --> C["유대 +2~+4 상승\n& 다음 전투 기분 버프"]
    C --> D["1회차 합동기 해금\n& 유대 전투 효과 강화"]
    D --> E["전투 중 위기 버팀 고유 대사\n& 동료 합동기 필살기"]
    E -->|"애착 상승 → 다시 성으로"| A
```

---

## 2. 사용자 확정 사항

| 항목 | 확정 내용 | 비고 |
|---|---|---|
| 출시 순서 | **1.4.0 먼저 출시 → 1.4.1(내 식구 만들기) → 1.5.0(마왕 권능·신규 함정·자유 배치)** | 1.4.0과 섞지 않고 `codex/v141`에서 분리 진행 |
| 1. 1회차 합동기 해금 조건 | **A안 확정**: `유대 각 35 / 동반 출전 2일 / 역할 연계 3회`로 완화 | DAY 8 이상 또는 해금 1개 이상 시 편성 개방 + 첫 해금 자동 장착 |
| 2. 몬스터 관리 화면 탭 | **A안 확정**: **4개 탭 1줄 통합** (`성장` / `전투` / `식구` / `인연`) | 기존 탭 키(`training`, `traits`, `skills`, `promotion`, `care`, `records`, `memory`, `duo`) 자동 매핑 유지 |

---

## 3. 상세 변경 명세

### 3-1. 돌보기 보상·특식 버프·유대 전투 효과 (`data/monster_bond.json`)

- **돌보기(`care.actions`) 개편**:
  - `pet`(쓰다듬기): 유대 `+2`, 식량 `0`, 전용 트리거 `care_pet`
  - `talk`(대화): 유대 `+2`, 식량 `0`, 전용 트리거 `care_talk`
  - `snack`(간식·특식): 유대 `+4`, 식량 `1`, 전용 트리거 `care_snack`, 다음 방어전 한정 버프 `battle_buff: { "max_hp_mult": 1.08, "atk_mult": 1.08 }`
- **유대 단계 전투 효과(`effects`) 상향**:
  - `1` (신뢰, 유대 25+): `barrier_ratio: 0.08` (시작 보호막 8%)
  - `2` (동료, 유대 50+): `barrier_ratio: 0.08`, `first_hit_reduction: 0.25` (첫 피격 -25%)
  - `3` (식구, 유대 75+): 위 효과 + `low_hp_threshold: 0.35`, `endure: true` (HP 35% 이하 치명타 1회 버팀)
  - `4` (운명 공동체, 유대 100): 위 효과 + `rally_heal_ratio: 0.12` (위기 시 12% 회복)
- **문구 동기화**: `text.effects_hint`, `text.care_hint`, `text.care_gain`을 한·영·중·일 4개 언어로 새 수치와 특식 버프 안내에 맞게 갱신한다.

### 3-2. 24종 전용 반응 대사 (`data/v141_care_reactions.json` [NEW])

- 보유·계약·의회 포함 24종 몬스터 각각에 대해 전용 짧은 대사 4종(`care_pet`, `care_talk`, `care_snack`, `endure`)을 한국어·영어·중국어 3개 언어로 작성한다.
- 말풍선 및 결과 카드 UI 넘침 방지를 위해 한국어 기준 34자 이내(영어 72자, 중국어 34자 이내)로 제한한다.

### 3-3. 유대·돌보기 서비스 (`scripts/systems/monsters/MonsterBond.gd`)

- `v141_care_reactions.json`을 로드하는 `static var reactions` 추가.
- `care_cue()` 및 `care_response()`가 전용 반응 대사를 우선 반환하도록 변경(누락 시에만 기존 전투 바크 `barks.json`으로 폴백).
- `endure_line(species: String, locale: String = "") -> String` 함수 추가: 종별 고유 위기 버팀 대사를 반환한다.

### 3-4. 코어 상태·전투 버프·1회차 합동기 개방 (`scripts/game/GameRoot.gd`)

- `_care_for_monster()`(L13319 근처):
  - 소수점 누적 대신 `gain := roundi(float(rule.bond) * GameState.Difficulty.growth(GameState.difficulty, "bond"))`로 매 회 정수 유대를 즉시 부여한다. (옛 저장의 `care_bond_fraction` 잔여분은 1회 합산 후 정리)
  - `rule.has("battle_buff")`인 경우 `roster["care_battle_buff"] = {"day": GameState.day, "max_hp_mult": 1.08, "atk_mult": 1.08}`를 저장한다.
- `_monster_combat_stats()`: 활성 `care_battle_buff`가 있으면 `max_hp`와 `atk`에 적용하고, 전투 승리 결산 시 소멸시킨다(패배 후 재도전 시에는 유지).
- `_update3_duo_loadout_edit_available()`(L6700 근처):
  - `campaign_cycle_index >= 2` 강제 잠금을 완화해 **1회차에서도 DAY 8 이상이거나 해금된 합동기가 1개 이상**이면(`not campaign_postgame_active` 유지) 편성·전투 사용을 허용한다.
  - 새 게임(1회차) 시작 시 합동기 상태(`equipped_duo_links`, `duo_link_states`)를 초기화하고, 첫 합동기 해금 시 빈 슬롯에 자동 장착해 편성 화면을 거치지 않아도 전투에서 바로 체험할 수 있게 한다.

### 3-5. 유대 전투 시각 연출 (`scripts/systems/monsters/BondCombat.gd`)

- `incoming()`(L57~64 근처)의 식구 버팀(`endure`) 발동 시 공용 `Bond.text("endure_line")` 대신 `Bond.endure_line(unit.unit_id)`를 출력한다.
- 버팀 발동 시 유닛 스프라이트에 황금빛 펄스(`Color(1.4, 1.25, 0.7)` → `Color.WHITE`, 0.45초 트윈)와 머리 위 배지 강조를 추가한다.
- 초기 보호막 배지가 보호막이 0이 되면 자연스럽게 숨겨지도록 정리한다.

### 3-6. 관리 화면 생동감 및 지도 위 즉시 쓰다듬기 (`scripts/map_builder/ApprovedMonsterPlacementUI.gd`)

- `render_units()`(L152~177 근처):
  - 정지 `Sprite2D` (`ActorArt.frame(sheet, 0)`) 대신 **`AnimatedSprite2D`**를 생성하고, `Unit.warm_animation_frames(path)` 캐시로 `idle_down` 애니메이션을 재생한다.
  - 종·개체별 시작 프레임을 분산(`hash(id) % frame_count`)해 성 안 몬스터들이 각자 자연스럽게 숨 쉬게 한다. (기존 발 기준선 `anchor` 및 `Presentation.body_scale` 유지)
- `show_info()`(L314~368 근처):
  - 배치 몬스터 정보 카드 하단에 **빠른 돌보기 버튼 2개(`쓰다듬기`, `간식 · 식량 1`)**와 오늘 남은 횟수(`● ○`)를 표시한다.
  - 실행 성공 시 `play_care_feedback(id, result)`로 ① 몬스터 **폴짝 트윈**(0.28초, `TRANS_BACK`) ② 머리 위 **`♥ +2` / `♥ +4` 떠오름 라벨**(0.9초) ③ **전용 반응 말풍선**(3초, `MOUSE_FILTER_IGNORE`)을 재생하고 식량·정보 카드를 즉시 갱신한다.

### 3-7. 합동기 해금 조건 완화 (`data/regular_version/update3/duo_links.json`, `data/v130r/duo_links_new.json`)

- 1회차 중반(DAY 8~12)에 자연스럽게 첫 합동기를 달성할 수 있도록 해금 조건(`unlock_condition`)을 `bond_each: 35`, `deployed_together_days: 2`, `role_combo_count: 3`으로 완화한다. (`personal_memory_each: 1` 유지)

### 3-8. 몬스터 관리 화면 4개 탭 단순화 (`scripts/ui/MonsterWorkspaceUI.gd`)

- 상단 8개 탭을 1줄짜리 4개 탭으로 통합한다:
  - `growth` (**성장**): 훈련(`_training`) + Lv3·5·8 특성(`_traits`, 선택 가능 시 `◇` 표시)
  - `combat` (**전투**): 보유 스킬(`_skills`) + 전술 특화(`_specialization`) + 승급(`_promotion`)
  - `family` (**식구**): 성격 + 돌봄(`_care`) + 별명(`_nickname`) + 개인 전적(`_personal_records`)
  - `bonds` (**인연**): 추억(`memory_archive_ui`) + 합동기(`_duo`)
- `_normalize_tab()` 매핑으로 기존 외부 코드·테스트의 옛 탭 지정(`"training"`, `"traits"`, `"skills"`, `"promotion"`, `"care"`, `"records"`, `"memory"`, `"duo"`)도 오류 없이 동작하게 하위 호환을 유지한다.
- `_duo()`(L636~639 근처)의 잠금 안내 문구를 1회차 해금 조건에 맞게 한·영·중으로 갱신한다.

### 3-9. 안전한 부분 성능 최적화 (체감 로딩·프레임 끊김 완화)

- **`data/unit_visual_profiles.json` 경량화**: `redraw_profiles`에서 `enabled: true`로 이미 대체되는 57종의 구버전 `units` 엔트리(사용되지 않는 `head_coverage` 포함 23.74 MB)를 제거해 **24.78 MB → 1.03 MB**로 축소(런타임 최종 해석 결과 89종 100% 동일).
- **남은 `get_image()`·탐색 병목 캐시화**:
  - `scripts/map_builder/ApprovedPlacementView.gd`: `building_screen_rect()`·`facility_screen_rect()`의 실내 알파 영역 계산 `_interior_used_rect()` 정적 캐시 추가.
  - `scripts/ui/kit/UIKit.gd`: `scaled_theme()`의 `OptionButton` 화살표 축소 텍스처 `_scaled_arrow_cache` 추가.
  - `scripts/ui/UIUXActorArt.gd`: `entry()` 선형 순회를 `_path_index` O(1) 해시 조회로 변경.
  - `scripts/map_builder/ApprovedActorPresentation.gd`: `pixels()`의 `FORMAT_RGBA8` 불필요 재변환 가드 추가.

---

## 4. 저장 호환 및 밸런스 주의사항

- **저장 호환**: 신규 필드(`care_battle_buff` 등)는 "없으면 기본값"으로 읽으며, 옛 저장의 `care_bond_fraction` 잔여분은 첫 돌보기 시 자연 합산·정리해 **1.3.3 및 1.4.0 저장 파일에서 그대로 이어하기**가 가능하다.
- **밸런스 점검**: 유대 전투 효과 상향(보호막 8% / 첫 피격 -25% / 위기 회복 12%) 이후 자동 봇 측정에서 **쉬움 ≥ 보통 ≥ 어려움** 순서가 유지되는지 반드시 재확인하고, 필요 시 어려움 수치만 미세 조정한다.

---

## 5. 검증 계획

### 자동화 테스트
- `tools/tests/V140Stage3Test.gd`의 기대값을 1.4.1 새 수치(돌보기 +2/+4, 특식 버프, 보호막 8%/첫 피격 25%/위기 회복 12%, 전용 대사 24종×3언어)에 맞게 갱신하고, **지도 위 빠른 돌보기 · 대기 애니메이션 · 1회차 합동기 개방** 검사 케이스를 추가한다.
- 실행 순서:
  1. `python tools/run_v140_stage1.py V140Stage3Test`
  2. `python tools/run_v140_stage1.py V140Stage1Test` / `V140Stage2ATest` / `V140Stage2BTest` / `V131DifficultyTest`
  3. UI 넘침 검사: `V140Stage6UITest` (`android` 2340×1080, `pc720` 1280×720) 실패 0건
  4. 실제 입력·렌더링 검사: `python tools/run_v140_stage6f.py input language=ko`, `python tools/run_v140_stage6f.py render`
  5. 밸런스 순서 확인: `V140Stage5GTest`

### 수동 플레이 확인 (5항목)
1. 관리 화면에 배치된 몬스터들이 멈춰 있지 않고 `idle_down`으로 자연스럽게 숨 쉬며 움직이는가?
2. 성 지도 위 몬스터를 눌러 `쓰다듬기`/`간식`을 눌렀을 때 폴짝 모션·하트·전용 말풍선이 자연스럽게 뜨는가?
3. 전투에서 특식 버프(+8%), 신뢰 보호막(8%), 식구 위기 버팀(종별 고유 대사+황금 펄스)이 눈에 확 띄는가?
4. 1회차 DAY 8~12 전후에 합동기가 열리고 전투에서 발동되는가?
5. 몬스터 관리 화면 4개 탭이 1줄로 깔끔하게 보이고 원하는 기능에 바로 접근할 수 있는가?

---

## 6. 1.5.0 연계 메모

1.4.1으로 몬스터 애착과 교감을 완성한 뒤, **1.5.0**에서는 전투·던전 배치의 손맛을 끌어올리는 다음 항목으로 이어간다:
- 마왕 권능(남는 마력을 소비하는 전투 액티브 4종)
- 적 특수 행동 경고(2~3초) → 카운터(저지 성공!) 시스템
- 신규 함정 3종(밀치기 발판·폭발 지뢰·공포 석상) + 조합 시너지 표시
- 길목 자유 배치·목줄 완화 및 성 안 몬스터 자율 생활·말풍선 수다
- 전투 시간 다이어트(2분 이내 압축)
