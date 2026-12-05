# 마왕님, 마왕성은 누가 지켜요? v1.5.3 패치 노트 / Patch Notes / 更新公告

- **버전 (Version / 版本)**: `1.5.3` (Windows `1.5.3.0` / Android `versionCode: 10503`, `versionName: "1.5.3"`)
- **기준 저장소 / 태그 (Repository / Tag)**: `mawangseong` · `main` / `codex/v153` · `v1.5.3`
- **저장 호환 (Save Compatibility)**: `v5` 하위 호환 유지 (`1.3.3~1.5.2` 기존 저장 안전 이어하기 지원)

---

## [한국어] v1.5.3 주요 변경 사항 (전투 HP 시인성 · 안드로이드 터치 조작 개선)

### 1. 전투 화면 아군·적군 고정 HP 현황판 & 머리 위 단순 HP바
- **좌측 고정 HP 현황판 추가**: 전투 중 아군과 적군의 HP를 화면 왼쪽 빈 공간(옥좌/웨이브 상태 아래)에 **아군(왼쪽) · 적군(오른쪽)** 2열로 고정 표시합니다. 유닛이 움직이거나 겹쳐도 HP 창이 흔들리지 않고 한눈에 체력 잔량과 보호막을 확인할 수 있으며, 아군 줄을 클릭/터치해 바로 몬스터를 선택하거나 `공격!` 대상 지정 중 적군 줄을 눌러 집중 공격할 수 있습니다.
- **유닛 머리 위 HP바 단순화**: 기존 머리 위 이름표·초상화·연결선·겹침 회피 점프를 제거하고, 각 유닛 머리 위 고정 위치에 **조금 두껍고 단순한 HP 게이지**만 남겨 시인성을 높였습니다. 적 특수 행동 저지 경고(`COUNTER!`) 바는 그대로 유지됩니다.
- **전투 말풍선 위치 조정**: 전투 중 짧은 반응 대사 창이 고정 HP 패널과 겹치지 않도록 우측 미니맵 아래로 이동했습니다.

### 2. 안드로이드 환경설정·전투 드롭다운 터치 선택 버그 수정
- 안드로이드(터치 UI)에서 **환경 설정**(글자 크기, 화면 레이아웃, 색 조화, 성 안 수다, 스킬 컷씬, 번쩍임 줄이기, 타격 강도, 전투 속도, 관전 카메라, HP바 숨김 등)이나 전투·관리 화면의 드롭다운 목록을 열었을 때 항목이 터치 선택되지 않고 바깥을 눌러도 닫히지 않던 문제를 수정했습니다.
- 터치 UI에서는 게임 UI 레이어 안의 **터치 전용 선택 카드**(`TouchOptionPopupOverlay`)가 열려 **항목 터치 선택**, **바깥 영역 터치 닫기**, **안드로이드 뒤로가기(`ESC`)로 목록만 닫기**가 정상 동작합니다.

### 3. 바티 이름 안내 대화창 화면 전체 터치/클릭 넘기기
- 새 게임 시작 시 바티가 마왕 이름을 안내하는 대화창(*"왕국이 떨 만한 이름으로 정하시죠..."*)에서도 프롤로그 및 본편 대화창과 동일하게 `계속` 버튼뿐 아니라 **화면 아무 곳이나 터치·클릭해 다음으로 넘어갈 수 있도록** 수정했습니다.

### 4. 자동화 검증 결과 (모두 실패 0건 · `stderr` 0바이트)
- `V153HotfixTest`: 안드로이드 터치(`2340×1080 --mobile-touch-ui`) `283 checks / 0 fail`, PC(`1280×720`) `268 checks / 0 fail`
- `V140Stage6FTest` 실제 입력(`ko`): `589 checks / 0 fail` (`144` 사례)
- `V140Stage6UITest`(`ko 1.0`): 안드로이드 `53,068 checks / 0 fail`, PC `52,932 checks / 0 fail`

---

## [English] v1.5.3 Release Notes (Battle HP Readability & Android Touch UX Hotfix)

### 1. Fixed Left-Side Ally/Enemy Battle HP Panel & Simplified Overhead HP Bars
- **Fixed Battle HP Panel**: Added a steady 2-column **Allies | Enemies** HP monitor in the left-middle open area below wave/throne status. Unit movement and melee clustering no longer shake HP readouts; tapping an ally row selects that defender, and tapping an enemy row during `Attack!` targeting issues Focus Fire.
- **Simpler, Thicker Overhead HP Bars**: Removed jumping collision-avoidance offsets, portraits, name ribbons, and connector lines above units, replacing them with a steady, slightly thicker pure HP bar anchored above each unit (while keeping enemy `COUNTER!` telegraph warning bars).
- **Combat Feed Relocation**: Moved transient battle dialogue/bark cards below the top-right minimap so they never overlap the fixed HP panel.

### 2. Android Touch Dropdown Selection Fix
- Fixed a bug on Android (`mobile_touch_ui`) where opening `OptionButton` dropdowns in **Settings** (Text Size, Layout Mode, Skill Cutscenes, Combat Effects, Battle Speed, etc.) or battle/management panels prevented tapping options or dismissing on outside taps.
- Touch UI now opens an in-layer touch selection card (`TouchOptionPopupOverlay`) supporting direct item taps, outside-tap dismissal, and Android Back (`ESC`) to close only the dropdown. Desktop mouse/keyboard behavior is unchanged.

### 3. Tap Anywhere to Advance Batty's Naming Prompt
- Enabled tapping/clicking anywhere on the screen during Batty's naming intro lines (*"Choose a name..."*), matching the prologue and main dialogue screens without double-advancing when clicking `Continue`.

### 4. Automated Verification (0 failures, 0 stderr)
- `V153HotfixTest`: Android (`2340×1080 --mobile-touch-ui`) `283/0`, PC (`1280×720`) `268/0`
- `V140Stage6FTest` (`ko`): `589/0` (`144` cases)
- `V140Stage6UITest` (`ko 1.0`): Android `53,068/0`, PC `52,932/0`

---

## [简体中文] v1.5.3 更新日志（战斗血条固定显示与安卓触控修复）

### 1. 战斗界面我方/敌方固定血量面板与加粗简洁头顶血条
- **左侧固定血量面板**：在战斗界面左侧中部空白区域（王座/波次状态下方）新增 **我方 | 敌方** 双栏固定血量面板，单位移动或扎堆时血量数字和护盾依然一目了然；点击我方条目可直接选中魔物，在“攻击！”选择目标期间点击敌方条目可直接集火。
- **简洁加粗头顶血条**：移除单位头顶会随碰撞四处跳动的头像、名称条与连接线，改为稳定固定在单位头顶的**加粗纯血条**，战斗中只需一眼即可判断剩余血量（同时保留敌方蓄力打断警告 `COUNTER!` 条）。
- **战斗气泡位置调整**：将战斗短对话提示移至右上角小地图下方，避免遮挡左侧固定血量面板。

### 2. 修复安卓端设置等下拉列表无法触控选择的问题
- 修复安卓触控模式下打开**环境设置**（字体大小、布局模式、技能动画、打击强度、战斗速度等）及局内下拉选项时无法点击选项、点击空白处无法关闭、只能靠系统返回键退出的问题。
- 触控模式下现改为打开游戏 UI 层内的专用选择卡片（`TouchOptionPopupOverlay`），支持直接点击选项、点击空白处取消以及按安卓返回键仅关闭下拉列表；PC 端键鼠交互保持不变。

### 3. 巴蒂命名引导对话支持点击屏幕任意位置继续
- 修复新游戏开始时巴蒂提示起名的对话界面只能点击“继续”按钮的问题，现与序章和主线对话一致，点击屏幕任意位置均可推进。

### 4. 自动化回归测试（全部零失败、零 `stderr`）
- `V153HotfixTest`：安卓触控（`2340×1080 --mobile-touch-ui`）`283/0`、PC（`1280×720`）`268/0`
- `V140Stage6FTest`（`ko`）：`589/0`（`144` 用例）
- `V140Stage6UITest`（`ko 1.0`）：安卓 `53,068/0`、PC `52,932/0`
