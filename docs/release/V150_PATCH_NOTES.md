# 마왕님, 마왕성은 누가 지켜요? v1.5.0 패치 노트 / Patch Notes / 更新公告

- **버전 (Version / 版本)**: `1.5.0` (`versionCode: 10500`)
- **기준 브랜치 (Branch / 分支)**: `codex/v150`
- **릴리스 패키지 상태**: 개발·통합 QA 완료(Steam Windows / Android AAB 서명 패키징은 사용자 최종 확인 후 S8-5에서 생성 예정)

---

## [한국어] 주요 변경 사항

### 1. 길목 자유 배치 및 목줄(교전 반경) 완화
- 방(건물) 슬롯뿐만 아니라 **성 내부 길목 타일 위에도** 식량 유지비 한도 안에서 몬스터를 자유롭게 배치할 수 있습니다.
  - 예외 보호 칸: 입구 앞 안전 2칸, 함정 설치 칸, 물(수변) 타일에는 배치할 수 없습니다.
- 몬스터 전투 목줄(교전 반경)을 완화하고 길목 배치 부대는 추가 추적 여유(`+0.5`셀)를 받아 길목 봉쇄·합류 효율이 높아졌습니다.

### 2. 신규 전략 함정 3종 & 시설·함정 연계 추가
- **충격 발판 (`push_pad`)**: 밟은 적을 뒤로 밀쳐내 진형을 붕괴시키고 후속 화력·함정에 재노출합니다.
- **폭발 지뢰 (`blast_mine`)**: 넓은 범위 광역 폭발 피해를 입히고 적의 정예/보스 시전을 차단할 수 있습니다.
- **공포 석상 (`fear_statue`)**: 주변 적에게 공포를 부여해 일시적으로 후퇴·행동 불능으로 만듭니다(보스급 저항/면역 규칙 반영).
- 기존 **야전 병원·감시망·미끼·가시** 외에 함정 조합 시너지와 전용 아이소메트릭 스프라이트를 추가했습니다.

### 3. 정예·보스 위험 예고(텔래그래프) 및 카운터(파훼) 시스템
- 정예·보스 적의 강공/특수기 발동 전 **2~3초 시전 예고 바·이펙트**가 표시됩니다.
- **집중 공격(`focus_attack`)**, 넉백/스턴 스킬, 폭발 지뢰 등으로 시전을 끊으면 **카운터(`COUNTER!`)**가 발동해 시전을 무효화하고 큰 역습 피해를 줍니다.

### 4. 마왕 권능 4종 & 전투 HUD / 결과 화면 개선
- 전투 중 마력을 소모해 직접 발동할 수 있는 **마왕 권능 4종**(`어둠의 충격파`, `마왕의 격려`, `속박의 장막`, `왕좌의 수호`)과 전용 하단 HUD·아이콘·쿨다운 표시를 추가했습니다.
- 전투 중 권능에 쓴 마력은 **재도전 시 전투 시작 시점으로 안전하게 롤백**됩니다.
- 패배 결과 화면 하단 2개 버튼이 겹치지 않도록 동적 너비·간격(`16px`)을 정비했습니다.

### 5. 성 2단계 승급(720 골드 + 720 악명) 실제 지출 & 장식 6종 전투 효과 재설계
- DAY 15 마왕성 2단계 승급 시 **720 골드와 720 악명을 실제로 지출**하도록 연결하고, 재도전 시 롤백과 **1.3.3~1.4.1 구 저장 소급 차감 면제**를 보장했습니다.
- 성 장식 **6종**에 고유 전투 보너스(공격력/마나/치명/회복/이속·감속 등)와 균형 상한(캡)·부분 환불 규칙을 적용했습니다(무장식 클리어 보장 유지).

### 6. 성 내부 배회 및 말풍선 일상 + 설정 토글
- 관리 화면 성 안에서 몬스터들이 자기 구역 주변(`≤14px`)을 아기자기하게 거닐며 **솔로·듀오 말풍선**을 나눕니다.
- **설정 → 화면(Display)** 메뉴에 **성 내부 배회·말풍선 토글(`castle_chatter_enabled`)**을 추가했습니다(기존 저장 기본값 켜짐).

### 7. 후반 웨이브 다이어트 · 난이도 곡선 교정 · 장기 배치 실험
- DAY 15(`78s→50s`), DAY 20(`56s→44s`), DAY 23, DAY 30(`84s→50s`)의 불필요한 스폰 대기 공백을 압축해 보통 난이도 전 구간 평균 전투 시간을 **`19.9초~67.3초` (`≤120초`)**로 정비했습니다.
- DAY 21~24 기형적 체력 급등(`hp_scale 23.56`)을 완만화하고, 쉬움(Easy) 난이도 후반부(`DAY 11~30`) 적이 보통보다 단단하던 역전 버그(`difficulty.json` `date_ranges`)를 바로잡았습니다.
- 3패턴(`입구 근접` / `기존 건물추천` / `길목 자유 배치`) 장기 실험 결과, D/C 등급 후반전에서 길목 자유 배치가 공병의 시설 무력화를 `0.00회`로 막고 소탕 속도를 **38%~55% 단축**함을 확인했습니다.

### 8. E18 엔딩 일러스트 교체 및 통합 QA 검증 범위
- **E18('넓어진 땅, 하나의 왕좌')** 일러스트를 현행 **1층 평면 연결 성채 서사**에 맞춘 새 `1920×1080` 파노라마 일러스트로 교체했습니다(기존 2층 구도 원본은 `docs/art_archive/`에 보관).
- **통합 QA 검증 현황 (실패 0건 · `stderr` 0바이트)**:
  - `V150Stage1~8` 전수 검사 통과 (Stage 8 자연 DAY 1→30 보통 완주 `850 checks / 0 failures`)
  - 1.3.3 구 저장 호환(`V140Stage6SaveTest`: `786 checks / 0 failures`), PC `1280×720` & Android `2340×1080` 3언어×3배율 UI 검사(`169,858` / `171,281 checks / 0 failures`), 실제 입력(`432 cases / 1,741 checks / 0 failures`), 창 모드 Forward+ 렌더(`31 checks / 0 failures`), `V140Stage5GTest`(`4,882 checks / 0 failures`), `V131DifficultyTest`(`987 checks / 0 failures`).
  - *비고*: 자연 30일 완주는 헤드리스 자동 주행 기준 기본 회차 보통 난이도로 검증되었으며, 의회(Council) 다회차 세부 분기와 최종 배포용 서명 패키지(EXE/AAB) 실기기 스모크 테스트는 S8-5 패키징 단계에서 이어서 점검합니다.

---

## [English] Release Highlights

### 1. Free Road Placement & Relaxed Engagement Leash
- Monsters can now be deployed directly onto **interior road tiles** within your food upkeep limit (excluding entrance 2-tile safe zones, trap cells, and water tiles).
- Combat engagement leashes were relaxed, with road-deployed defenders gaining extra pursuit leeway (`+0.5` cells) for tighter chokepoint intercepts.

### 2. Three New Tactical Traps & Synergies
- **Push Pad (`push_pad`)**, **Blast Mine (`blast_mine`)**, and **Fear Statue (`fear_statue`)** added with isometric sprites, trap combo synergies, knockback/AoE/fear mechanics, and boss immunity/resistance rules.

### 3. Enemy Telegraphs & Counter System
- Elite & Boss enemies now display **2–3s warning telegraphs** before heavy/special strikes.
- Interrupting telegraphs via **Focus Attack (`focus_attack`)**, knockback/stun skills, or Blast Mines triggers a **COUNTER!** strike that cancels the attack and deals bonus counter damage.

### 4. Four Demon Powers & Combat HUD
- Added 4 active **Demon Powers** (`Dark Shockwave`, `Demon Rally`, `Binding Veil`, `Throne Aegis`) with custom icons, cooldowns, mana costs, retry rollback safety, and dynamic two-button spacing on defeat result screens.

### 5. Stage 02 720 Gold & Infamy Payment + Decoration Effects
- Castle Stage 02 evolution on DAY 15 now genuinely spends **720 Gold & 720 Infamy** (with retry rollback and legacy 1.3.3–1.4.1 save protection against retroactive charges).
- Redesigned **6 Castle Decorations** with clear combat bonuses, caps, and refund rules while guaranteeing zero-decoration clearability.

### 6. Autonomous Castle Life, Chatter Bubbles & Display Toggle
- Defenders gently wander (`≤14px`) around their posts on the management map with localized solo and duo chatter bubbles, toggleable under **Settings → Display (`castle_chatter_enabled`)**.

### 7. Wave Pacing Diet, Easy HP Curve Fix & Route Balance
- Compressed dead-air boss/late-wave `spawn_delay` gaps (`day_15`, `day_20`, `day_23`, `day_30`) so Normal battles clear in **`19.9s–67.3s`** (`≤120s`), smoothed the DAY 21–24 HP spike, and fixed an inverted Easy late-game `date_ranges.hp` multiplier (`0.75` → `0.38`/`0.28`).
- Verified in 3-pattern × 3-seed experiments that road-chokepoint placement eliminates late-game Engineer facility disables (`0.00`) and cuts clear time by **38%–55%**.

### 8. E18 Single-Floor Panorama Artwork & QA Scope
- Replaced the legacy stacked-floor E18 ending artwork with a unified **flat 1-floor `1920×1080` panorama** (`ending_two_floors_one_throne.png`; legacy original archived in `docs/art_archive/`).
- Passed all integrated automated QA suites with **0 failures and 0 stderr** (including `V150Stage1~8`, natural DAY 1→30 Normal playthrough `850/0`, legacy 1.3.3 save compatibility `786/0`, `pc720` & `android` trilingual UI audits `169,858`/`171,281`, live GUI input `432 cases`, Forward+ windowed render `31/0`, `V140Stage5GTest` `4,882/0`, and `V131DifficultyTest` `987/0`). Release export packaging (`EXE`/`AAB`) remains pending user go-ahead.

---

## [简体中文] 更新日志

### 1. 通道自由部署与交战牵引（Leash）放宽
- 在粮食维护费上限内，现可将魔物直接部署于**城堡内部通道格子**（入口安全区 2 格、陷阱格及水域除外），并放宽交战范围（通道部署单位额外获得 `+0.5` 格追击余量）。

### 2. 新增 3 种战术陷阱与联动效果
- 新增**冲击踏板 (`push_pad`)**、**爆裂地雷 (`blast_mine`)**、**恐惧石像 (`fear_statue`)** 及等距地面美术资源、组合联动效果与首领抗性/免疫规则。

### 3. 精英/首领蓄力预警与反制（Counter）系统
- 精英与首领释放强力技能前将显示 **2–3 秒预警条与特效**；通过**集中攻击 (`focus_attack`)**、击退/眩晕或爆裂地雷打断即可触发 **COUNTER!**，取消敌方攻势并造成反击伤害。

### 4. 4 种魔王权能与战斗 HUD
- 新增 4 项消耗魔力的主动**魔王权能**（暗影冲击波、魔王鼓舞、束缚帷幕、王座庇护）及图标、冷却、重开回滚机制，并修复战败结算页双按钮间距。

### 5. 城堡二阶段 720 金币与恶名实际消耗 + 6 种装饰战斗加成
- 第 15 天二阶段晋升改为实际扣除 **720 金币与 720 恶名**（含重开回滚与 1.3.3–1.4.1 旧存档免追溯保护）；为 **6 种城堡装饰**实装平衡上限、部分退款与战斗加成，同时保持无装饰通关可行性。

### 6. 城堡日常漫步对话气泡与设置开关
- 管理界面中魔物会在驻地周边（`≤14px`）轻量走动并弹出单人/双人对话气泡，可在**设置 → 显示 (`castle_chatter_enabled`)**中自由开关。

### 7. 波次节奏精简、简单难度生命曲线修复与路线对比实验
- 压缩 `day_15`、`day_20`、`day_23`、`day_30` 过长出场间隔，普通难度战斗均时稳定在 **`19.9s–67.3s`（`≤120s`）**；平滑第 21–24 天异常血量峰值，并修复简单难度后期 (`DAY 11~30`) 敌方生命倍率反超普通难度的历史问题。
- 3 套路对比实验证明：后期多设施关卡中使用通道卡位可将工兵瘫痪设施次数降至 `0.00` 次并缩短 **38%–55%** 通关耗时。

### 8. E18 单层全景新插画与全量集成 QA
- 将结局 **E18「更广阔的土地，同一座王座」** 插画替换为贴合当前单层连廊设定的 `1920×1080` 全景图（旧版双层原图归档于 `docs/art_archive/`）。
- 全套 `V150Stage1~8`（含第 1→30 天普通难度自然通关 `850/0`）、1.3.3 旧存档兼容 (`786/0`)、PC/Android 三语 UI 检查 (`169,858`/`171,281`)、实机输入 (`432` 用例)、Forward+ 窗口渲染 (`31/0`)、`V140Stage5GTest` (`4,882/0`) 与 `V131DifficultyTest` (`987/0`) 全部零失败且无 `stderr` 报错通过；正式打包（Steam Windows / Android AAB `10500`）待用户确认后执行。
