# v1.5.2 Stage 4 의회 다회차 · 구 저장 호환 · 전수 회귀 QA 보고서

- 작성일: `2026-12-05`
- 대상 브랜치: `codex/v152`
- 상위 기획서: [V152_LAUNCH_POLISH_PLAN_2026-12-05.md](../plans/V152_LAUNCH_POLISH_PLAN_2026-12-05.md)
- 신규 QA 테스트: [V152Stage4CouncilAndSaveQATest.gd](../../../tools/tests/V152Stage4CouncilAndSaveQATest.gd)

---

## 1. Stage 4 점검 요약

1. **S4-1 의회(2·3회차) 다회차 · 23종 엔딩 · 성의 심장 검증**:
   - PC(`1280×720`, `904`건) 및 모바일(`2340×1080 --mobile-touch-ui`, `1.0x`/`1.2x` 글씨 배율, `3,510`건)에서 8종 확장 화면(`CampaignModeSelectionScreen`, `FrontSelectionScreen`, `HeartSelectionScreen`, `DuoLinkLoadoutScreen`, `RegionSelectionScreen`, `OutpostManagementScreen`, `ExpansionObjectivesScreen`, `ChronicleScreen`)과 `E00~E22` 엔딩 도감·해금 힌트, 2회차 성의 심장 전투 발동(`H` 키 및 모바일 터치 버튼)을 모두 통과했습니다.
   - **발견 및 수정한 결함 1건**: [`OutpostManagementScreen.gd`](../../../scenes/ui/screens/OutpostManagementScreen.gd#L176-L179)에서 전초기지 감시 예고 문구(`"감시 예고 · " + ", ".join(parts)`)가 동적 합성 문자열이라 영어(`en`)·중국어(`zh_CN`)에서 적 이름(`탐험가`)이 한글로 노출되던 문제를 발견해 `_loc("감시 예고 · %s", "Watch Report · %s", "监视预告 · %s")` + `LanguageSettings.ui_text(...)`로 즉시 수정하고 재검증해 통과했습니다.
2. **S4-2 구 저장 마이그레이션 (`v5` 하위 호환)**:
   - 실제 `1.3.3` 저장 픽스처 3종(`V140Stage6SaveTest`, `786`건, 실패 `0`) 통과.
   - `1.4.0`/`1.4.1` Stage 02+(`stage_two_upgrade_paid` 누락 시 `720` 소급 차감 `0`건, Stage 2 온보딩 팝업 중복 `0`건) 및 `1.4.1` 초과 장식(`torch` 5개 무삭제 보존 + `0.09` 상한 클램프), `1.5.1 (10501)` 2회차 세이브 → `1.5.2` 신규 기능(길목 배치·`push_pad` 함정·`torch`/`statue` 장식·`dark_shockwave` 권능 시전) → 저장·재로드 왕복을 모두 실패 `0`건으로 통과했습니다.
3. **S4-3 Android 실기기 스모크 상태**:
   - PC 에뮬레이션(`2340×1080 --mobile-touch-ui`) 기준 터치 UI·심장 버튼·3언어·`1.2x` 큰 글씨·입력/렌더링 자동화 게이트는 모두 통과했습니다.
   - 현재 PC에 USB/ADB로 연결된 실기기가 없어(`adb devices` 0대), 실제 단말 설치·백그라운드 복귀·덮어쓰기 업데이트(`10501 → 10502`) 6항목은 **Stage 6 AAB 빌드 직후 실기기 확인 대기 목록**으로 유지합니다.

---

## 2. S4-1 · S4-2 Stage 4 전용 통합 QA 결과 (`V152Stage4CouncilAndSaveQATest`)

| 환경 | 점검 수 | 실패 | 소요 시간 | stderr | 주요 검증 항목 |
|---|---:|---:|---:|---:|---|
| **PC (`1280×720`)** | `904` | `0` | `27.09s` | `0B` | 8종 확장 화면 3언어, `E00~E22` 도감·E18 일러스트, `H` 심장 발동, `1.4.0/1.4.1/1.5.1→1.5.2` 저장 왕복 |
| **Mobile (`2340×1080 --mobile-touch-ui`)** | `3,510` | `0` | `33.75s` | `0B` | 8종 확장 화면 3언어×(`1.0x`/`1.2x`), PC 단축키(`ESC`/`[H]`/`[1]`) 미노출, 터치 심장 발동, 저장 왕복 |

---

## 3. S4-3 Android 실기기 스모크 테스트 체크리스트

> 현재 `adb devices` 연결 기기 `0`대 및 Stage 6 패키징 대기 상태이므로, 아래 체크리스트는 Stage 6 `1.5.2 (10502)` AAB 생성 후 실기기에서 최종 확인합니다.

- [ ] **`1.5.1 (10501)` → `1.5.2 (10502)` 덮어쓰기 업데이트** 후 기존 세이브 정상 로드
- [ ] 모바일 터치로 **길목 자유 배치** 드래그/금지 칸 표시/취소 정확도 확인
- [ ] **마왕 권능 4종** 지점 지정(`어둠 충격파`·`속박 장막`) 터치 조준 & 취소 버튼 반응 확인
- [ ] **성의 심장 버튼** 전투 HUD 터치 크기·위치 겹침 없음 확인 *(자동화 `2340×1080` 검증 완료)*
- [ ] 홈 버튼 백그라운드 전환 후 복귀 시 오디오·화면·전투 타이머 이상 없음
- [ ] 한/영/중 언어 전환 및 큰 글씨(`1.2x`) 상태에서 신규 확장 화면 넘침/잘림 없음 *(자동화 `2340×1080` 검증 완료)*

---

## 4. S4-4 자동화 전수 회귀 게이트 결과

### 4-1. v1.5.x & v1.5.2 기능 · 온보딩 · 밸런스 · 구 저장 · UI · 입력/렌더

| 스위트 | 조건 | 점검 수 | 실패 | 소요 시간 | 비고 |
|---|---|---:|---:|---:|---|
| `V150Stage1RoadLeashTest` | headless | `6,392` | `0` | `11.62s` | 길목 배치·유인 범위 |
| `V150Stage2TrapSynergyTest` | headless | `32` | `0` | `11.92s` | 신규 함정 3종·시너지 |
| `V150Stage3CounterTest` | headless | `21` | `0` | `11.94s` | 적 예고·`COUNTER!` |
| `V150Stage4DemonPowerTest` | headless | `215` | `0` | `13.25s` | 마왕 권능 4종·HUD |
| `V150Stage5EconomyDecorationTest` | headless | `50` | `0` | `14.62s` | DAY 15 `720` 지출·장식 6종 |
| `V150Stage6CastleChatterTest` | headless | `132` | `0` | `12.94s` | 동료 일상 배회·말풍선 |
| `V150Stage7BalanceExperimentTest` | headless | `45` | `0` | `239.55s` | 3난이도×3시드 4대 불변식 |
| `V150Stage8ReleaseQATest` | headless | `850` | `0` | `455.12s` | E18 + 30일 자연 캠페인 완주 |
| `V152Stage2OnboardingTest` | `pc720` (`1280×720`) | `757` | `0` | `18.95s` | 1.5.x 5대 기능 온보딩 |
| `V152Stage2OnboardingTest` | `android` (`2340×1080`) | `841` | `0` | `18.91s` | 모바일 터치 온보딩·문구 분기 |
| `V152Stage3BalanceTuningTest` | headless | `44` | `0` | `173.62s` | Stage 3 권능 스케일링·어려움 A/B |
| `V152Stage4CouncilAndSaveQATest` | `pc720` (`1280×720`) | `904` | `0` | `27.09s` | 의회 다회차·심장·23엔딩·구 저장 |
| `V152Stage4CouncilAndSaveQATest` | `android` (`2340×1080`) | `3,510` | `0` | `33.75s` | 모바일 다회차·`1.2x`·구 저장 |
| `V140Stage6SaveTest` | `1.3.3` 실제 픽스처 | `786` | `0` | `71.22s` | 1.3.3 저장 이어하기·재저장 왕복 |
| `V140Stage6UITest` | `android` (`2340×1080`) | `485,800` | `0` | `248.48s` | 3언어×3배율 모바일 UI 전수 |
| `V140Stage6UITest` | `pc720` (`1280×720`) | `479,686` | `0` | `261.52s` | 3언어×3배율 PC UI 전수 |
| `V140Stage6FTest` (`ko`) | 실제 입력 (`144` 사례) | `589` | `0` | `118.50s` | 마우스·터치·키보드·패드 |
| `V140Stage6FTest` (`en`) | 실제 입력 (`144` 사례) | `589` | `0` | `116.41s` | 마우스·터치·키보드·패드 |
| `V140Stage6FTest` (`zh_CN`) | 실제 입력 (`144` 사례) | `589` | `0` | `118.28s` | 마우스·터치·키보드·패드 |
| `V140Stage6FRenderTest` | 창 모드 `Forward+` | `31` | `0` | `42.00s` | DAY1/DAY12 각 600프레임 깜빡임 `0` |

### 4-2. Update 4 의회 · 왕관 · 엔딩 · 연대기 · 접근성 스위트

| 스위트 | 단언 수 | 결과 | 소요 시간 | 비고 |
|---|---:|---|---:|---|
| `Update4DataContractTest` | `14` | **PASS** | `1.12s` | `stderr 0B` |
| `Update4CrownAssetsPhase29Test` | `61` | **PASS** | `1.67s` | Godot 종료 `0` (`Image.load` 에디터 내보내기 경고만 출력) |
| `Update4ContractMonsterPresentationPhase30Test` | `37` | **PASS** | `1.69s` | Godot 종료 `0` (`Image.load` 에디터 내보내기 경고만 출력) |
| `Update4RivalPresentationPhase31Test` | `42` | **39 PASS / 3 FAIL** | `1.41s` | 기존 테스트가 `.ogg` Vorbis 압축(`4e93eb7e`) 이전 `>50,000B` 기준을 검사(`boss_brassa_motif.ogg` `8,572B`, `boss_mirella_motif.ogg` `8,473B`, `boss_vesper_motif.ogg` `8,558B` 모두 정상 존재·임포트 완료, 런타임 회귀 없음) |
| `Update4EndingsPhase32Test` | `48` | **PASS** | `1.67s` | `E17~E19` 판정·수평 보상·저장 왕복 (`stderr 0B`) |
| `Update4EndingsPhase33Test` | `53` | **PASS** | `1.66s` | `E20~E22` 판정·수평 보상·저장 왕복 (`stderr 0B`) |
| `Update4WorldArtPhase34Test` | `60` | **PASS** | `2.22s` | 전초기지·확장 구역 월드 아트 (`stderr 0B`) |
| `Update4ChronicleAccessibilityPhase35Test` | `24` | **PASS** | `1.95s` | 연대기 5회차·접근성·오버레이 (`stderr 0B`) |
| `Update4ReleaseCandidatePhase36Test` | `286` | **PASS** | `7.22s` | 30일 의회 시즌 완주·3라이벌 보스 루트 (`ObjectDB`/`1 resources still in use` 종료 경고 `236B`) |
