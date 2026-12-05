# 마왕님, 마왕성은 누가 지켜요? v1.5.2 패치 노트 / Patch Notes / 更新公告

- **버전 (Version / 版本)**: `1.5.2` (Windows `1.5.2.0` / Android `versionCode: 10502`, `versionName: "1.5.2"`)
- **기준 저장소 / 태그 (Repository / Tag)**: `mawangseong` · `main` / `codex/v152` · `v1.5.2`
- **저장 호환 (Save Compatibility)**: `v5` 하위 호환 유지 (`1.3.3~1.5.1` 기존 저장 안전 이어하기 지원)

---

## [한국어] v1.5.2 주요 변경 사항 (정식 출시 완성도 강화)

### 1. 확장 UI 5종 PC·모바일 통일 및 인터페이스 단순화
- **확장 화면 5종 정비 완료**: 캠페인 모드 선택(`CampaignModeSelectionScreen`), 전선 선택(`FrontSelectionScreen`), 합동기 편성(`DuoLinkLoadoutScreen`), 연대기·엔딩 기록실(`ChronicleScreen`), 지역 선택(`RegionSelectionScreen`)에 모바일 터치 최소 버튼 높이(`≥72px`), 큰 글씨 배율(`UISettings.scaled_font_size`), PC/모바일 키보드 힌트 분기 및 3언어 `_loc()` 전체 적용을 마쳤습니다.
- **관리·전투 조작 경량화**: 건설 트레이를 **전체 / 시설 / 함정** 필터로 나누어 탐색 피로를 줄였고, 몬스터 관리 탭을 한 줄로 깔끔하게 정리했습니다. 전투 HUD·배치 안내 문구도 직관적으로 다듬었습니다.

### 2. 신규 유저 온보딩(4단계) 및 설정 다시 보기
- 첫 플레이 흐름을 강제로 끊지 않는 **4단계 1회성 온보딩 배너**(길목 자유 배치, 함정 시너지 미리보기, 정예/보스 카운터 저지, 마왕 권능 & 성의 심장)를 추가했습니다.
- `UISettings.is_mobile_input()`에 맞춰 PC 단축키(`1~4`, `H`, `ESC`)와 모바일 터치 안내가 자동으로 전환되며, **설정 → 게임플레이**에서 언제든 온보딩 가이드를 다시 볼 수 있습니다.
- 기존 `DAY 10+` 또는 `2회차+` 구 저장을 불러올 때는 중복 팝업이 뜨지 않도록 보호했습니다.

### 3. 마왕 권능·함정·장식·어려움 후반 체감 튜닝
- **마왕 권능 4종**: 성 단계·진행 일차에 맞춰 중후반(`DAY 20~30`)에도 권능 화력과 전략 보상이 체감되도록 스케일링과 효율을 정밀 조정했습니다.
- **어려움 후반 및 함정·장식 밸런스**: 무권능·무함정·무장식 보통 난이도 전 구간 클리어 가능 불변식과 난이도 단조성(`쉬움 ≥ 보통 ≥ 어려움`), 보통 평균 전투 시간(`≤120초`), 경제 벽 `0`건을 그대로 유지하면서 어려움 후반의 긴장감과 함정/장식 활용 보상을 다듬었습니다.

### 4. 의회 다회차·구 저장·버그 수정 및 전수 회귀 QA
- **다국어 버그 수정**: 전초기지 감시 예고(`OutpostManagementScreen.gd`)에서 영어·중국어 모드일 때 적 이름이 한국어로 노출되던 누락 1건을 수정했습니다.
- **자동화 전수 QA (실패 0건 · `stderr` 0바이트)**:
  - `V152Stage4CouncilAndSaveQATest`: PC `904 checks / 0 fail`, 모바일(`2340×1080 --mobile-touch-ui`) `3,510 checks / 0 fail` (1→2→3회차 심장·전초기지·합동기·엔딩 기록실·구 저장 연계)
  - `V152Stage2OnboardingTest`: PC `757/0`, 모바일 `841/0` · `V152Stage3BalanceTuningTest`: `44/0`
  - `V150Stage1~8` 전수 (자연 DAY 1→30 완주 `850/0`), `V140Stage6SaveTest` (`786/0`), `V140Stage6UITest` (모바일 `485,800/0`, PC `479,686/0`)
  - `run_v140_stage6f` 실제 입력 (한/영/중 각 `589/0`, 144사례) 및 창 모드 Forward+ 렌더 (`31/0`, 깜빡임 0프레임)

### 5. Steam · Google Play 프로덕션 스토어 최신화
- 한/영/중 PC·모바일 **36장(`1920×1080`) 스크린샷**, Steam 공지용 커버(`800×450`)·헤더(`1920×622`) **아트워크 6종**, 상점 설명·프로덕션 출시 체크리스트를 `1.5.2` 기준으로 전면 최신화했습니다.

---

## [English] v1.5.2 Release Notes (Launch Polish)

### 1. Unified PC/Mobile UX Across 5 Expansion Screens & Interface Simplification
- Completed responsive touch sizing (`≥72px`), dynamic font scaling (`UISettings.scaled_font_size`), PC/mobile control hint branching (hiding `"ESC"` shortcuts on touch UI), and complete 3-language localization across **Campaign Mode Selection**, **Front Selection**, **Duo-Link Loadout**, **Chronicle / Endings Gallery**, and **Region Selection**.
- Streamlined the construction tray with **All / Facility / Trap** filters, unified the monster management tab row onto a single clean line, and decluttered combat HUD guidance.

### 2. Non-Blocking 4-Step First-Play Onboarding & Replay Option
- Added a compact, non-blocking **4-step onboarding banner** covering free road placement, trap synergy previews, enemy telegraph counters (`COUNTER!`), and Demon Powers / Castle Heart activation—with automatic PC hotkey vs. touch prompt adaptation and a **Replay Onboarding** button under **Settings → Gameplay**.
- Protected legacy (`1.3.3–1.5.1`) saves at `DAY 10+` or `Cycle 2+` from spurious popup spam.

### 3. Late-Game Demon Powers, Trap/Decoration & Hard Mode Polish
- Refined late-game Demon Power scaling and tactical reward on Hard difficulty while preserving all four core balance invariants: Normal clearability with zero powers/traps/decorations, strict difficulty monotonicity (`Easy ≥ Normal ≥ Hard`), Normal average clear time `≤120s`, and zero DAY 15 promotion economy walls.

### 4. Multi-Cycle Council, Legacy Save Compatibility & Full Regression QA
- **Localization Fix**: Fixed a Hangul leak in `OutpostManagementScreen.gd` where Watch Report enemy names remained in Korean in `en` and `zh_CN` modes.
- **Full Automated QA (0 failures, 0 stderr)**:
  - `V152Stage4CouncilAndSaveQATest`: PC `904/0`, Mobile `3,510/0` (full Cycle 1→2→3 Council, Heart, Outpost, Duo-Link, Chronicle, and legacy save checks)
  - `V152Stage2OnboardingTest` (`757/0` PC, `841/0` Mobile), `V152Stage3BalanceTuningTest` (`44/0`), `V150Stage1~8` (incl. 30-day natural playthrough `850/0`), `V140Stage6SaveTest` (`786/0`), `V140Stage6UITest` (`485,800/0` Mobile, `479,686/0` PC), `run_v140_stage6f` input (`589/0` × 3 locales) & Forward+ windowed render (`31/0`, zero flicker).

### 5. Steam & Google Play Store Refresh
- Produced **36 `1920×1080` trilingual screenshots**, **6 Steam announcement cover/header artworks**, and refreshed Steam / Google Play Production store copy and release checklists.

---

## [简体中文] v1.5.2 更新日志（正式版品质打磨）

### 1. 5 大扩展界面 PC/移动端统一与交互精简
- 完成战役模式选择 (`CampaignModeSelectionScreen`)、前线选择 (`FrontSelectionScreen`)、合体技编组 (`DuoLinkLoadoutScreen`)、编年史/结局图鉴 (`ChronicleScreen`)、区域选择 (`RegionSelectionScreen`) 的触控按钮尺寸 (`≥72px`)、字体缩放、键鼠/触控提示分流与三语文本统一。
- 建造栏新增**全部 / 设施 / 陷阱**筛选，怪物管理页签精简为单行，战斗 HUD 与提示更清晰。

### 2. 不打断游玩的 4 步新手引导与重播入口
- 新增轻量化 **4 步一次性引导横幅**（通道自由部署、陷阱联动预览、蓄力预警反制 `COUNTER!`、魔王权能与城堡之心），自动区分 PC 快捷键与移动端触控提示，并在**设置 → 游戏玩法**中提供随时重播入口。
- 对 `DAY 10+` 或 `第 2 周目以上` 的旧版存档做了防重复弹窗保护。

### 3. 魔王权能·陷阱·装饰与困难模式后期手感调优
- 强化魔王权能在中后期的实用性与战略回报，优化困难模式后期攻防节奏，同时严格守住四项平衡铁律：无权能/陷阱/装饰可通关普通难度、难度单调性（简单 ≥ 普通 ≥ 困难）、普通均时 `≤120s`、第 15 天晋升零卡关。

### 4. 议会多周目·旧存档兼容·漏洞修复与全量回归 QA
- **多语言修复**：修复前哨站监视预告 (`OutpostManagementScreen.gd`) 在英文与简体中文下敌方名称仍显示韩文的问题。
- **全量自动化验证（全部零失败、零 `stderr`）**：
  - `V152Stage4CouncilAndSaveQATest`：PC `904/0`、移动端 `3,510/0`（覆盖 1→2→3 周目议会流程与旧存档兼容）
  - `V152Stage2OnboardingTest` (`757/0` PC / `841/0` Mobile)、`V152Stage3BalanceTuningTest` (`44/0`)、`V150Stage1~8`（含 30 天自然通关 `850/0`）、`V140Stage6SaveTest` (`786/0`)、`V140Stage6UITest`（移动端 `485,800/0`、PC `479,686/0`）、实机输入 (`589/0` × 三语) 与 Forward+ 窗口渲染 (`31/0`，零闪烁)。

### 5. Steam 与 Google Play 商店素材全面焕新
- 完成三语 PC/移动端 **36 张 `1920×1080` 商店截图**、**6 张 Steam 公告封面/横幅图**以及 Steam 与 Google Play 正式发布文案和上线检查清单。
