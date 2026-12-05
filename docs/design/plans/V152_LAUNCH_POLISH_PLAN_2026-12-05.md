# 1.5.2 패치 기획서 — 정식 출시 완성도 강화 (UI 마감 · 온보딩 · 체감 밸런스 · 실기기 QA · 스토어 최신화 · main 병합)

- 작성일: `2026-12-05`
- 상위 문서: [전체 패치·대형 DLC 마스터 로드맵](MASTER_RELEASE_ROADMAP_2026-11-28.md)
- 기준 코드: `mawangseong` 브랜치 `codex/v150`, 커밋 `48cca69306bc1b35289375c421d0fe95539fdb5e` (불변 태그 `v1.5.1`)
- 예정 브랜치: `codex/v152` (`48cca693`에서 로컬 분기 후 준비된 기획 문서 3건 먼저 커밋)
- 예정 버전: **`1.5.2`** (Windows 파일/제품 버전 `1.5.2.0`, Android `version/code=10502` / `version/name="1.5.2"`, 저장 스키마 **`v5` 유지** — `1.3.3~1.5.1` 구 저장 100% 하위 호환)
- 채택 방향: **방향 2 — 정식 출시 완성도 강화형**
- 상태: **Stage 0~6 완료 (v1.5.2 배포 패키지·Git 정렬 완료 · Steam/Play 최종 업로드 대기)**

---

## 1. 현재 기준선 및 `1.5.2`의 목적 (2026-12-05)

### 라이브 · 저장소 현황
| 구분 | 현재 상태 | 비고 |
|---|---|---|
| **Steam (PC)** | **`v1.5.1`** (`Build 27037402`) `default` 라이브 | v1.5.1 업데이트 공지 게시 완료 (`https://store.steampowered.com/news/app/5267750/view/667257305800117017`) |
| **Google Play (Android)** | **`1.5.1 (10501)`** `비공개 테스트 - Alpha` 배포 중 | **Google Play 프로덕션 액세스 권한 승인 완료** (정식 출시 가능) |
| **GitHub (`origin`)** | `codex/v150` (`48cca693`), 태그 `v1.5.1` 푸시 완료 | 로컬 `main`은 `1.3.3` (`9201b526`), `origin/main`은 `1.3.0` (`d0e9436f`)에 머물러 있음 |
| **로컬 작업 공간** | `mawangseong/` 단일 저장소 (`codex/v150`) | `worktrees/`는 2026-11-28 정리 완료 |

### 왜 `1.5.2`를 방향 2(정식 출시 완성도 강화형)로 진행하는가?
1. **Google Play 프로덕션 정식 출시 직전 품질 완성**: 비공개 Alpha 14일 요건을 통과해 프로덕션 액세스가 승인되었으므로, 일반 유저가 유입되기 전에 남은 확장 UI 5종 마감·온보딩 안내·실기기 터치 검증·스토어 스크린샷/문구 최신화를 끝내 초기 평점과 잔존율을 지킨다.
2. **1.5.0~1.5.1 미결 QA·밸런스 완결**: [v1.5.0 패치 노트](../../release/V150_PATCH_NOTES.md#L49)에 미완료 범위로 남아 있던 **의회(2·3회차) 다회차 자연 플레이 및 Android 실기기 스모크 테스트**, 그리고 [Stage 7 밸런스 보고서](../reports/V150_STAGE7_BALANCE_AND_ROUTE_EXPERIMENT_2026-11-29.md#L39)에서 드러난 **어려움 후반(DAY 30 `117.5s` / 승률 `67%`)·마왕 권능 후반 체감**을 정밀 보완한다.
3. **`2.0.0` 대형 DLC #1 진입 게이트 확보**: `codex/v152` 마감 시 `main` 브랜치와 `origin/main`을 `v1.5.2` 최신 본편 기준선으로 동기화해야 이후 `2.0.0` (`연맹 주간과 일곱 밤`, 저장 `v6`) 분기가 깔끔해진다.

---

## 2. 전체 개발 흐름도 및 단계 요약 (Stage 0 ~ Stage 6)

```mermaid
flowchart TD
    S0["Stage 0: codex/v152 분기 · 기획서 커밋 · 실플레이/테스터 피드백 수합"] --> S1["Stage 1: 미보완 확장 UI 5종 PC/모바일 통일 & UX 미결 마감"]
    S1 --> S2["Stage 2: 신규 유저 온보딩 · 1.5.x 5대 기능 가이드/툴팁 3언어 정비"]
    S2 --> S3["Stage 3: 체감 밸런스·손맛 미세 튜닝 (권능·함정·장식·어려움 후반)"]
    S3 --> S4["Stage 4: 의회 2·3회차 자연 완주 · Android 실기기 스모크 · 전수 회귀 QA"]
    S4 --> S5["Stage 5: Steam · Google Play 프로덕션용 스토어 자산/문구 1.5.2 최신화"]
    S5 --> S6["Stage 6: 1.5.2(10502) 패키징 · 문서 갱신 · (승인 후) 배포/main 병합/v1.5.2 태그"]
    S6 --> V200["2.0.0 대형 DLC #1 (M0: 저장 v6) 착수 준비 완료"]
```

| 단계 | 핵심 목표 | 주요 대상 파일 / 산출물 | 완료 게이트 (통과 기준) |
|---|---|---|---|
| **Stage 0** | `codex/v152` 로컬 분기 · 기준선 고정 · 피드백 수합 | `V152_LAUNCH_POLISH_PLAN_2026-12-05.md`, `MASTER_RELEASE_ROADMAP_2026-11-28.md` | `codex/v152` 첫 커밋 완료 · 사용자 4대 결정 확정 · `1.5.1` 기준선 회귀 확인 |
| **Stage 1** | 남은 확장 UI 5종 PC/모바일 통일 · 미결 UX 마감 | `CampaignModeSelectionScreen.gd`, `FrontSelectionScreen.gd`, `DuoLinkLoadoutScreen.gd`, `ChronicleScreen.gd`, `RegionSelectionScreen.gd` | 5종 PC(`1280×720`)·Mobile(`2340×1080`) 3언어×3배율 육안 PASS + `V140Stage6UITest` FAIL 0 |
| **Stage 2** | 신규 유저 온보딩 · 1.5.x 핵심 5기능 1회성 가이드 | `TutorialGuidanceHistory.gd`, `OnboardingFlow.gd`, `TutorialManager.gd`, `ApprovedBattleUI.gd`, `ApprovedPlacementView.gd`, `ApprovedMonsterPlacementUI.gd`, `CampaignWorkspaceUI.gd` | 신규 온보딩 테스트 PASS + 구 저장 중복 팝업 0건 + 3언어 UI 넘침 0건 |
| **Stage 3** | 마왕 권능·함정·장식·어려움 후반 체감 미세 튜닝 | `data/demon_powers.json`, `data/v150_counter_rules.json`, `data/facility_growth.json`, `data/map_builder/decorations.json`, `data/difficulty.json`, `data/waves.json`, `DemonPowerRuntime.gd`, `EnemyTelegraphRuntime.gd` | `V150Stage7BalanceExperimentTest`·`V140Stage5GTest`·`V131DifficultyTest` PASS + `V152_BALANCE_TUNING_REPORT.md` |
| **Stage 4** | 의회 2·3회차 다회차 QA · Android 실기기 · 전수 회귀 | `tools/tests/V150*`, `tools/tests/Update4*`, `V140Stage6SaveTest`, `run_v140_stage6f.py` | 1.3.3~1.5.1 구 저장 호환 + 의회 E00~E22 확인 + input/render/UI 전수 FAIL 0 + 실기기 체크리스트 PASS |
| **Stage 5** | Steam · Google Play 정식 출시용 스토어 전면 최신화 | `docs/store/v1.5.2/` (PC/모바일 스크린샷 3언어 + 상점 설명 + Play 프로덕션 점검표) | Steam 상점 + Google Play 프로덕션 제출용 문구·이미지·체크리스트 완비 |
| **Stage 6** | 버전 범프(`1.5.2`/`10502`) · 패키징 · 문서 마감 · `main` 병합 | `project.godot`, `export_presets.cfg`, `release/*-1.5.2-Ready/`, `docs/PRODUCT_VERSIONING.md`, `docs/release/V152_PATCH_NOTES.md`, `HANDOFF_V140_HEAD.md` | `VerifyContent.py`·AAB 검증 PASS; 사용자 승인 후 Steam/Play 배포·`main` 병합·`v1.5.2` 태그 |

---

## 3. 단계별 상세 개발 명세

### Stage 0. 착수 · `codex/v152` 분기 · 실플레이 피드백 수합

- **S0-1. 브랜치 분기 및 기획 문서 커밋**
  1. `mawangseong` 저장소가 `codex/v150` (`48cca693`)에 있는지 확인한다.
  2. `git -C mawangseong checkout -b codex/v152`로 새 작업 브랜치를 로컬 생성하고, 준비된 기획 문서 3개(`V152_LAUNCH_POLISH_PLAN_2026-12-05.md`, `MASTER_RELEASE_ROADMAP_2026-11-28.md`, `docs/design/plans/README.md`)를 첫 영어 커밋으로 정리한다.
- **S0-2. 사용자 확인 & 실플레이 피드백 반영**
  - 본 문서 **4절(다음 세션 착수 시 먼저 확인할 질문 4가지)**과 더불어 사용자/안드로이드 Alpha 테스터의 최신 버그 제보·번역 지적·조작 불편 사항을 수집해 Stage 1~3 작업 우선순위표에 반영한다.
- **S0-3. `1.5.1` 기준선 스모크**
  - 코드 수정 전 `V150Stage4DemonPowerTest`, `V150Stage7BalanceExperimentTest`, `V140Stage6UITest`가 현재 클린 통과하는지 기준 로그를 확보한다.

---

### Stage 1. 남은 확장 UI 화면 5종 PC/모바일 통일 & UX 미결 마감

> [!IMPORTANT]
> `1.5.1` (`48cca693`)에서는 8개 확장 화면 중 3종(`ExpansionObjectivesScreen.gd`, `HeartSelectionScreen.gd`, `OutpostManagementScreen.gd`)만 PC/모바일 레이아웃·터치 타깃·큰 글씨 배율(`UISettings.scaled_font_size`)·3언어화를 마감했다. `1.5.2`에서는 **나머지 5개 화면**을 동일한 완성도로 끌어올린다.

#### 코드 감사 결과 요약 (`48cca693` 기준)
| 화면 스크립트 | 줄 수 | 현재 감사 결과 (결손 지점) | `1.5.2` 정비 목표 |
|---|---:|---|---|
| [CampaignModeSelectionScreen.gd](../../../scenes/ui/screens/CampaignModeSelectionScreen.gd) | 187 | `is_touch_ui()`/`is_mobile_input()` **미적용** (`touch=False`), `"ESC"` 문구 고정, 한글 리터럴 **15개** | 모바일 터치 높이(`≥72px`)·간격 확대, 모바일에서 `"ESC"` 숨김, 3언어 `_loc()` 완전 검증 |
| [FrontSelectionScreen.gd](../../../scenes/ui/screens/FrontSelectionScreen.gd) | 292 | `is_touch_ui()`/`is_mobile_input()` **미적용** (`touch=False`), `"ESC"` 문구 고정, 한글 리터럴 **23개** | 모바일 터치 분기·카드 본문 VBox 흐름 재배치, `"ESC"` 모바일 분기, 큰 글씨 겹침 제거 |
| [DuoLinkLoadoutScreen.gd](../../../scenes/ui/screens/DuoLinkLoadoutScreen.gd) | 262 | `UISettings.scaled_font_size()` **전면 미적용** (`fontScale=False`), 하드코딩 한글 리터럴 **77개** | 모든 라벨/버튼에 `scaled_font_size` 적용 + 한글 리터럴 `_loc(ko, en, zh)` 일괄 치환 + VBox/스크롤 클리핑 보정 |
| [ChronicleScreen.gd](../../../scenes/ui/screens/ChronicleScreen.gd) | 390 | 한글 리터럴 **56개**, `"ESC"` 분기 확인 필요 (23종 엔딩 도감·해금 힌트·연대기 탭) | 모든 탭/도감/해금 힌트 3언어 `_loc()` 완비, 큰 글씨 배율(`1.2x`) 스크롤·클리핑 보정, 모바일 터치 버튼 크기/ESC 분기 |
| [RegionSelectionScreen.gd](../../../scenes/ui/screens/RegionSelectionScreen.gd) | 305 | 한글 리터럴 **19개**, `"ESC"` 문구 고정 | 3언어 `_loc()` 누락 제거, 모바일 `"ESC"` 숨김 및 카드/버튼 터치 여백 점검 |

#### 적용할 통일 디자인 규칙 (`1.5.1` `HeartSelectionScreen.gd` 기준)
1. **하드코딩 좌표 대신 흐름 컨테이너(`VBoxContainer` + `autowrap_mode = WORD_SMART` + `clip_contents = true`)** 사용으로 큰 글씨·영어/중국어 장문 시 겹침 원천 차단.
2. 모든 텍스트에 `UISettings.scaled_font_size(maxi(14~16, base_size))` 적용.
3. `UISettings.is_touch_ui()` / `UISettings.is_mobile_input()` 분기:
   - 터치 버튼 최소 높이 `72px` 이상 확보.
   - 모바일 환경에서는 `"· ESC"`, `"[1]~[4]"` 등 키보드 전용 힌트를 문구에서 자동 제외.
4. 모든 화면 텍스트를 `_loc(ko, en, zh)` 또는 `tr()`/로컬라이제이션 키로 100% 3언어화.
5. **소규모 UX 미결 항목 마감**: 최상위 [HANDOFF_V140_HEAD.md](../../../../HANDOFF_V140_HEAD.md#L111)에 남아 있던 *"몬스터 화면 탭 줄 배치, 능력치 펼치기 방식"*을 현재 `CampaignWorkspaceUI.gd` / `ApprovedMonsterPlacementUI.gd` 기준으로 재검토해 필요 시 깔끔히 정리한다.
6. **완료 게이트**:
   - 5개 화면 PC(`1280×720`) · Mobile(`2340×1080 --mobile-touch-ui`) 3언어 스크린샷 직접 확인 (`tmp/ui_check_152/`).
   - `V140Stage6UITest` (`pc720` & `android`) 실패 0건 + `Update4ChronicleAccessibilityPhase35Test`, `Update4EndingsPhase32Test`, `Update4WorldArtPhase34Test` 통과.

---

### Stage 2. 신규 유저 온보딩 & 1.5.x 핵심 5기능 가이드 정비

> Google Play 프로덕션 출시로 유입되는 신규 유저가 `1.5.0~1.5.1`에서 추가된 전략 요소를 놓치지 않고 자연스럽게 익히도록, **플레이 흐름을 강제로 막지 않는 1회성 안내/툴팁**을 정비한다.

- **대상 파일**:
  - `scripts/core/TutorialGuidanceHistory.gd`
  - `scripts/systems/tutorial/OnboardingFlow.gd`
  - `scripts/systems/tutorial/TutorialManager.gd`
  - `scripts/ui/ApprovedBattleUI.gd`
  - `scripts/map_builder/ApprovedPlacementView.gd`
  - `scripts/map_builder/ApprovedMonsterPlacementUI.gd`
  - `scripts/ui/CampaignWorkspaceUI.gd`
- **보강 대상 5대 시스템 & 원칙**:
  1. **길목 자유 배치**: 몬스터 배치 모드 진입 시 허용 길목과 제외 3구역(입구 앞 안전 2칸·함정 칸·물가)을 1회성 짧은 배너/툴팁으로 안내.
  2. **신규 함정 3종 & 시설 시너지**: 함정 탭에서 `밀치기 발판(push_pad)`·`폭발 지뢰(blast_mine)`·`공포 석상(fear_statue)` 첫 선택 시 시너지 미리보기 선 읽는 법 1회 안내.
  3. **적 특수 행동 예고 & 카운터 (`COUNTER!`)**: 첫 텔래그래프 경고 발생 순간, 저지 방법(집중 공격 / 넉백·스턴 / `어둠 충격파` / `폭발 지뢰`)을 전투를 멈추지 않는 짧은 상단 배너 또는 경량 툴팁으로 1회 안내.
  4. **마왕 권능 4종**: 권능 해금·첫 마나 충분 시 사용법 안내 — `UISettings.is_mobile_input()`에 따라 **PC 문구(`"[1]~[4] 단축키 · ESC 취소"`)**와 **모바일 문구(`"아이콘 터치 후 목표 위치 탭 · 취소 버튼"`)** 자동 분기.
  5. **성의 심장 전투 발동 버튼(`H`) & 장식 6종 전투 효과**:
     - 2회차 이상 성의 심장 각성 후 첫 전투 진입 시 심장 버튼 1회 하이라이트 안내(PC `H` / 모바일 터치).
     - 장식 탭 첫 진입 시 "장식 6종 전투 보너스 및 상한(무장식 클리어 가능)" 짧은 요약 표시.
- **기존 유저 & 구 저장 보호**:
  - 모든 안내 기록은 `TutorialGuidanceHistory`의 선택적 키로 저장하며, 이미 `DAY 10+` 또는 `2회차+`인 기존 저장(`1.3.3~1.5.1`)을 불러올 때 팝업이 연달아 뜨지 않도록 조건을 제어한다.
- **완료 게이트**:
  - 신규 온보딩 가이드 단위/통합 테스트 PASS + `V150Stage1~6` 회귀 0건 + 3언어(`ko`/`en`/`zh_CN`) 문구 잘림·넘침 0건.

---

### Stage 3. 체감 밸런스·손맛 미세 튜닝

> `1.5.0 Stage 7` 데이터와 `1.5.1` 코드 감사에서 확인된 수치를 토대로, **불변 원칙(무권능·무함정·무장식 보통 클리어 가능)**을 해치지 않는 선에서 후반 손맛과 어렵다/지루하다 체감을 다듬는다.

- **대상 데이터 & 런타임**:
  - [demon_powers.json](../../../data/demon_powers.json), [DemonPowerRuntime.gd](../../../scripts/combat/DemonPowerRuntime.gd)
  - [v150_counter_rules.json](../../../data/v150_counter_rules.json), [EnemyTelegraphRuntime.gd](../../../scripts/combat/EnemyTelegraphRuntime.gd)
  - [facility_growth.json](../../../data/facility_growth.json), [decorations.json](../../../data/map_builder/decorations.json)
  - [difficulty.json](../../../data/difficulty.json), [waves.json](../../../data/waves.json)
- **세부 점검 항목**:
  1. **마왕 권능 4종 중후반 스케일링 검토 (`data/demon_powers.json`)**:
     - 현재 `dark_shockwave`는 `mana: 35`, `cooldown: 14.0`, `damage: 55` 고정 피해다. 초반에는 강력하지만 후반 DAY 20~30의 수천 HP 적에게는 피해 존재감이 약해지고 순수 카운터/넉백 용도로만 축소될 수 있다 → 성 단계(`unlock_stage`) 또는 일차 기반 고정 보너스/비율 피해 보정, 혹은 `binding_veil`(2단계, 마나 45)·`throne_aegis`(3단계, 마나 55) 마나 효율 미세 조정을 실험으로 검증한다.
  2. **어려움(Hard) 후반부 및 긴 전투일 템포 정리**:
     - [Stage 7 보고서](../reports/V150_STAGE7_BALANCE_AND_ROUTE_EXPERIMENT_2026-11-29.md#L39)에서 보통 난이도는 DAY 1~30 평균 `19.9s~67.3s`, 승률 `100%`로 안정화됐으나, **어려움 DAY 30**은 무함정·무권능·무장식 기준 승률 `67%`, 평균 `117.5s`(왕좌 피해 500)이다.
     - 어려움 DAY 5·10·12·14·30 전투 시간과 **권능+함정+장식 적극 활용 시 어려움 승률/체감**을 A/B 측정해, 불필요한 늘어짐만 다듬고 전략 보상이 체감되도록 맞춘다.
  3. **장식 6종·신규 함정 3종 비용/효율 균형**:
     - 장식 6종(`torch` 35G, `skulls` 40G, `banner` 45G, `crystal` 50G, `brazier` 55G, `statue` 60G, 각 최대 3개)과 함정 3종의 실제 전투 기여도 로그를 비교해 지나치게 약하거나 과한 항목이 있으면 미세 조정한다.
- **절대 유지할 밸런스 불변식 4가지**:
  1. **강요 금지**: 무권능·무함정·무장식 상태에서도 **보통 난이도 전 구간 클리어 가능**(승률·안정성 유지).
  2. **난이도 단조성**: 모든 대표 일차에서 `쉬움 ≥ 보통 ≥ 어려움` 순서 유지 (`difficulty.json` 역전 재발 방지).
  3. **보통 전투 시간 상한**: 보통 난이도 전일 평균 **`≤ 120초`**.
  4. **경제 벽 0건**: DAY 15 2단계 승격(금화 720 + 악명 720 지출)으로 막힘 0건.
- **완료 게이트**:
  - `V150Stage7BalanceExperimentTest`, `V140Stage5GTest`, `V131DifficultyTest`, `V150Stage4DemonPowerTest`, `V150Stage5EconomyDecorationTest` 모두 실패 0건.
  - 수정 전/후 비교 수치를 `mawangseong/docs/design/reports/V152_BALANCE_TUNING_REPORT.md`에 기록.

---

### Stage 4. 의회(2·3회차) 다회차 QA · Android 실기기 스모크 · 전수 회귀

> `v1.5.0` 릴리스 당시 미완결로 명시했던 **의회 다회차 실플레이**와 **Android 실기기 검증**을 `1.5.2`에서 완결한다.
> - 상세 검증 결과: [V152_STAGE4_QA_REPORT.md](../reports/V152_STAGE4_QA_REPORT.md) (`V152Stage4CouncilAndSaveQATest` PC `904`건·모바일 `3,510`건, `V140Stage6SaveTest` `786`건, `V140Stage6UITest` PC `479,686`건·모바일 `485,800`건, `V140Stage6FTest`/`FRenderTest` 모두 실패 `0`건 통과; `OutpostManagementScreen.gd` 감시 예고 한글 누락 1건 수정 완료)

- **S4-1. 의회(2·3회차) 다회차 및 23종 엔딩 자연 검증**
  - 1회차 → 2회차(`전선/심장/전초기지/확장 구역 목표`) → 3회차 전환 흐름에서 `HeartSelectionScreen`, `OutpostManagementScreen`, `ExpansionObjectivesScreen`, `DuoLinkLoadoutScreen`, `ChronicleScreen` 간 상태 누락·언어 혼용·잠금 오류 없는지 확인.
  - 성의 심장 전투 발동(`H` / 터치) 및 `E00~E22` 엔딩 도달과 기록실 해금 힌트 일치 확인.
- **S4-2. 구 저장 마이그레이션 전수 검증 (`v5` 하위 호환)**
  - `1.3.3` / `1.4.0` / `1.4.1` / `1.5.1` 세이브 이어하기 → 신규 1.5.2 기능(길목 배치, 함정 3종, 권능 4종, 장식 6종, 온보딩 플래그) 사용 → 저장/재로드 후 720 소급 차감 0건, 장식 강제 삭제 0건 확인.
- **S4-3. Android 실기기 스모크 테스트 체크리스트** *(사용자 기기 또는 연결 가능 기기에서 최종 AAB/APK로 직접 확인)*
  - [ ] **`1.5.1 (10501)` → `1.5.2 (10502)` 덮어쓰기 업데이트** 후 기존 세이브 정상 로드
  - [ ] 모바일 터치로 **길목 자유 배치** 드래그/금지 칸 표시/취소 정확도 확인
  - [ ] **마왕 권능 4종** 지점 지정(`어둠 충격파`·`속박 장막`) 터치 조준 & 취소 버튼 반응 확인
  - [ ] **성의 심장 버튼** 전투 HUD 터치 크기·위치 겹침 없음 확인
  - [ ] 홈 버튼 백그라운드 전환 후 복귀 시 오디오·화면·전투 타이머 이상 없음
  - [ ] 한/영/중 언어 전환 및 큰 글씨(`1.2x`) 상태에서 신규 5개 확장 화면 넘침/잘림 없음
- **S4-4. 자동화 전수 회귀 게이트**
  - `V150Stage1~8` 전수 스위트 + `Update4*` 스위트 + `V140Stage6SaveTest`
  - `V140Stage6UITest` (`size=2340x1080 suite=android --mobile-touch-ui` 및 `size=1280x720 suite=pc720`)
  - `python tools/run_v140_stage6f.py input language=ko` / `en` / `zh_CN`
  - `python tools/run_v140_stage6f.py render` (창 모드 Forward+ 깜빡임 0건)

---

### Stage 5. Steam & Google Play 정식 출시 스토어 전면 최신화

> 현재 [docs/store/](../../../docs/store) 내 상점 소개·스크린샷 패키지는 `1.3.1~1.3.3` 기준에 머물러 있다. Google Play 프로덕션 정식 출시에 맞춰 `mawangseong/docs/store/v1.5.2/`를 신설하고 Steam + Google Play 상점 자산을 전면 갱신한다.
> - **Stage 5 완료 결과**: [START_HERE_KO.md](../../../docs/store/v1.5.2/START_HERE_KO.md) · [validation.json](../../../docs/store/v1.5.2/validation.json) (`PASS`, `36`장 `1920×1080` 한·영·중 PC/모바일 스크린샷 + `6`종 Steam 공지 표지/헤더 + Steam/Play 문구·출시 노트 500자 이내·프로덕션 점검표 검증 완료, 실제 이미지는 `marketing/v1.5.2/` 보관)

- **S5-1. 신규 1.5.2 스크린샷 세트 (`docs/store/v1.5.2/screenshots/`)**
  - PC (`1920×1080` 또는 `1280×720`) · 모바일 (`2340×1080`) 각 **6~8장** 구성 (언어 구성은 Stage 0 사용자 질문 #4 결정에 따름):
    1. **마왕 권능 발동 전투** (`어둠 충격파` 또는 `왕좌 수호` 이펙트·마력 HUD 강조)
    2. **적 특수 행동 예고 & `저지 성공! / COUNTER!` 팝업** (카운터 직격 순간)
    3. **길목 자유 배치 & 신규 함정 3종 시너지 미리보기** (밀치기·폭발 지뢰·공포 석상 연결선)
    4. **마왕성 일상 & 장식 6종** (동료 몬스터 자율 배회·말풍선 수다 + 횃불/깃발/자수정/화로 배치)
    5. **23종 엔딩 도감 & E18 1층 파노라마** (`ChronicleScreen` 23슬롯 + 해금 힌트)
    6. **2·3회차 심장 선택 / 전초기지 / 합동기 편성 화면** (정비된 UI)
- **S5-2. 상점 소개 문구 & 릴리스 노트 3개 언어 최신화**
  - **Steam 상점**: 짧은 설명(Short Description) + 본문 설명(About This Game: 1.5.x 마왕 권능·카운터·신규 함정·자율 생활·23엔딩 반영) + `v1.5.2` 공지문(BBCode) + 깔끔한 `800×450` 표지 / `1920×622` 헤더 아트워크 세트.
  - **Google Play 프로덕션**:
    - 간단한 설명 (80자 이내, 한·영·중)
    - 자세한 설명 (4,000자 이내, 한·영·중)
    - 프로덕션 출시 노트 (`ko-KR`, `en-US`, `zh-CN` 각 500자 이내 — Google Play `release_notes` 형식 준수)
- **S5-3. Google Play 프로덕션 출시 점검표**
  - 프로덕션 트랙 국가/가격/콘텐츠 등급/데이터 보안/개인정보처리방침(`bluehige.github.io/mawangcastle`) 재확인.
  - `release/Steam-1.5.2-Ready/` 및 `release/Android-1.5.2-Ready/` 아트워크/문구 파일 분리 검증.

---

### Stage 6. 버전 범프(`1.5.2`/`10502`) · 패키징 · 문서/저장소 마감 · `2.0.0` 진입 준비

- **S6-1. 버전 메타 동기화** (코드/QA 전수 통과 후 최종 커밋 직전)
  - [x] `project.godot`: `config/version="1.5.2"`
  - [x] `export_presets.cfg`: Windows `file_version="1.5.2.0"`, `product_version="1.5.2.0"`, Android `version/code=10502`, `version/name="1.5.2"`
  - [x] `docs/PRODUCT_VERSIONING.md`: `1.4.0`~`1.5.2` 이력 및 단일 저장소(`mawangseong/`) 규칙 최신화
  - [x] `docs/release/V152_PATCH_NOTES.md`: 한·영·중 패치 노트 확정
  - [x] 최상위 [HANDOFF_V140_HEAD.md](../../../../HANDOFF_V140_HEAD.md): `1.5.2` 완료 및 `2.0.0` (`M0: 저장 v6`) 인계 상태로 갱신
- **S6-2. 배포 패키지 로컬 생성 및 검증** (반드시 마왕성 폴더 내부 `release/`에 생성)
  - [x] `release/Steam-1.5.2-Ready/`: Windows Steam Export + `VerifyContent.py` (`PASS v1.5.2`) + 업로드 ZIP + SteamCMD 업로드 스크립트 + `800×450`/`1920×622` 공지 아트워크.
  - [x] `release/Android-1.5.2-Ready/`: Gradle 격리 캐시(`tmp/gradle_home`) 무서명 AAB Export → 사용자 서명 안내(`1_안드로이드_서명하기.bat`) → `versionCode=10502` / `versionName="1.5.2"` 검증.
- **S6-3. 최종 배포 및 `main` 동기화** *(⚠️ Steam/Play 콘솔 로그인·모바일 가드·서명 키는 사용자가 직접 진행)*
  1. [ ] **Steam** *(사용자 직접)*: `release/Steam-1.5.2-Ready/1_Upload_Steam_1.5.2.cmd` 실행(Steam Guard 승인) → Steamworks `default` 브랜치 전환 → `v1.5.2` 공지/아트워크 게시.
  2. [ ] **Google Play** *(사용자 직접)*: `release/Android-1.5.2-Ready/1_안드로이드_서명하기.bat` 실행 → `1.5.2 (10502)` AAB 제출 + 스토어 스크린샷/문구 최신화 + S4-3 실기기 스모크 확인.
  3. [x] **Git 저장소 정렬**:
     - `codex/v152` → `main` 병합 (`--no-ff`)
     - `origin/main` 및 `origin/codex/v152` 푸시
     - 불변 annotated 태그 `v1.5.2` 생성 및 푸시 (기존 `v1.5.1` 등 과거 태그는 보존)
     - 완료 후 `main`이 `v1.5.2`와 정확히 일치하여 곧바로 **`2.0.0` 대형 DLC #1 (`M0: 저장 v6`)** 분기 가능!

---

## 4. 다음 세션 착수 시 사용자에게 먼저 확인할 4가지 질문

다음 세션이 `HANDOFF_V140_HEAD.md`를 읽고 시작하면 아래 4가지를 사용자에게 먼저 물어 확정받은 뒤 Stage 1 구현에 들어간다.

| # | 질문 항목 | 선택지 / 확인 내용 | 영향 범위 |
|---|---|---|---|
| 1 | **실플레이·테스터 제보 버그** | `1.5.1` 직접 플레이 / Google Play Alpha 테스터 피드백 중 불편·버그·오역이 있는지? | Stage 1~3 최우선 수정 목록 |
| 2 | **후반·어려움·권능 체감** | 어려움 후반(DAY 30)과 마왕 권능/함정 체감을 **유지 / 약간 시원하게 / 더 쫄깃하게** 중 어느 쪽을 원하는지? | Stage 3 수치 조정 기준 |
| 3 | **Google Play 프로덕션 첫 출시 시점** | 승인된 프로덕션 트랙을 **지금 `1.5.1 (10501)`로 먼저 열어 둘지**, **`1.5.2 (10502)` 완성 후 첫 정식 오픈할지**? | Stage 4~6 일정/트랙 운영 |
| 4 | **스토어 스크린샷 언어 구성** | Steam·Google Play 새 스크린샷 6~8장을 **한·영·중 3언어 별도 촬영**할지, **한국어+영어 2세트**로 갈지? | Stage 5 캡처 자동화/수량 |

### 확정 결과 (2026-12-05 사용자 답변)
1. **실플레이·테스터 제보**: UI가 불편하다는 피드백 → **UI 단순화 최우선 반영** (Stage 1: 확장 UI 5종 정보량 축소 + 건설 트레이 전체/시설/함정 필터 + 몬스터 탭 1줄 정리 + 전투 HUD 경량화; Stage 2: 방해 없는 초간단 1회성 가이드)
2. **후반·어려움·권능 체감**: **③ 더 쫄깃하게(어렵게)** (Stage 3: 4대 불변식 유지 선에서 어려움 후반·전략 보상 체감 강화)
3. **Google Play 프로덕션 첫 출시 시점**: **① 지금 `1.5.1 (10501)`로 먼저 오픈** (`10501` → `10502` 덮어쓰기 업그레이드 호환 필수 보장; 실제 업로드는 사용자 승인 후 진행)
4. **스토어 스크린샷 언어 구성**: **① 한·영·중 3언어 별도 촬영** (Stage 5)

---

## 5. 절대 금지 규칙 · 작업 환경 · 검증 명령어 요약

### 운영 규칙 (`AGENTS.md` / `README.md` 준수)
1. **폴더 경계 준수**: 모든 마왕성 작업·빌드·임시 파일은 `c:\Users\blueh\Desktop\진행중인프로젝트\codex\마왕성\` 내부에만 둔다(임시 파일은 `tmp/`).
2. **비밀 파일 접근 금지**: `private/` 폴더와 외부 서명 키(`Documents\MawangCastle-Signing`)는 읽거나 옮기거나 외부로 보내지 않는다.
3. **무단 배포 금지**: 사용자 명시적 지시 없이 패키지 빌드·Git `push`·태그 생성·Steam/Play 업로드·`main` 병합을 시작하지 않는다.
4. **Godot 동시 실행 제한**: 테스트/캡처 전 다른 프로젝트(`동급생리메이크`) Godot이 떠 있는지 확인하고, **PC 전체 Godot 수를 3개 이하**로 유지하며 다른 프로젝트 프로세스는 절대 종료하지 않는다.
5. **태그·저장 불변식**: `v1.5.1` 등 기존 공개 태그는 절대 수정/삭제하지 않으며, 저장 스키마 `v5` 하위 호환(누락 시 기본값, 720 소급 차감 면제, 장식 유지)을 깨지 않는다.

### 핵심 검증 명령어 일람 (`mawangseong/` 기준)
- **v1.5.x 기능 회귀**:
  - `V150Stage1RoadLeashTest`, `V150Stage2TrapSynergyTest`, `V150Stage3CounterTest`, `V150Stage4DemonPowerTest`, `V150Stage5EconomyDecorationTest`, `V150Stage6CastleChatterTest`, `V150Stage7BalanceExperimentTest`, `V150Stage8ReleaseQATest`
- **의회·엔딩·접근성 회귀**:
  - `Update4ChronicleAccessibilityPhase35Test`, `Update4EndingsPhase32Test`, `Update4EndingsPhase33Test`, `Update4WorldArtPhase34Test`, `Update4ReleaseCandidatePhase36Test`
- **밸런스·경제·구 저장**:
  - `V131DifficultyTest`, `V140Stage5GTest`, `V140Stage6SaveTest`
- **UI 전수 · 실제 입력 · 창 모드 Forward+ 렌더**:
  - `python -c "import sys; sys.path.insert(0,'tools'); import run_v140_stage1 as r; sys.exit(r.run('V140Stage6UITest',['size=2340x1080','suite=android','--mobile-touch-ui']))"`
  - `python -c "import sys; sys.path.insert(0,'tools'); import run_v140_stage1 as r; sys.exit(r.run('V140Stage6UITest',['size=1280x720','suite=pc720']))"`
  - `python tools/run_v140_stage6f.py input language=ko` (및 `en`, `zh_CN`)
  - `python tools/run_v140_stage6f.py render`
