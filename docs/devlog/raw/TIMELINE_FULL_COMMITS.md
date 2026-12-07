# 전체 개발 타임라인·일별 커밋·PR·태그 원장 (`TIMELINE_FULL_COMMITS`)

> **데이터 범위**: `2026-07-01` ~ `2026-12-07` · 총 **73일** 활성 개발 · 총 **1227커밋** (`main` 기준) · 병합 PR **109건** · 릴리스 태그 **22개**.
> 유튜브 타임라인 자막, 쓰레드 '개발 N일차' 시리즈, 인스타 월별 회고 카드 제작을 위해 `git log`와 GitHub PR API에서 직접 추출한 100% 원자료입니다.

## 1. 월별 개발 밀도 요약

| 월 | 활성 개발일 | 총 커밋 수 | 일 최대 커밋 (날짜) |
|---|---:|---:|---|
| 2026-07 | 19일 | 324 | 75커밋 (`2026-07-14`) |
| 2026-08 | 7일 | 59 | 28커밋 (`2026-08-06`) |
| 2026-09 | 8일 | 151 | 71커밋 (`2026-09-13`) |
| 2026-10 | 21일 | 483 | 73커밋 (`2026-10-21`) |
| 2026-11 | 15일 | 193 | 101커밋 (`2026-11-11`) |
| 2026-12 | 3일 | 17 | 11커밋 (`2026-12-05`) |

## 2. 역대 최고 몰입일 TOP 10 (일일 커밋 수 기준)

| 순위 | 날짜 | 커밋 수 | 대표 작업 요약 |
|---:|---|---:|---|
| 1 | `2026-11-11` | **101** | Redesign remaining monster promotions and add bold concept art / Document promotion redesign and concept QA handoff / Complete pre-1.4 campaign baseline and load policy measurements |
| 2 | `2026-07-14` | **75** | fix: align tutorial enemy click target / ci: pin tutorial enemy click web build / docs: hand off tutorial enemy click release |
| 3 | `2026-10-21` | **73** | Restore frozen pilot originals before Argon full application / Polish Argon dialogue: DAY01 / Polish Argon dialogue: DAY02 |
| 4 | `2026-09-13` | **71** | docs: record native art integration and targeted Windows evidence / docs: record successful art workstream policy check / Improve facility art in four facings and unify world placement la |
| 5 | `2026-10-20` | **67** | Fix enemy interception and restrict objective-first waves / Record enemy engagement validation and remaining balance gaps / Update Steam 1.3.0 notes for portrait and interception fixes |
| 6 | `2026-10-14` | **57** | fix(s1-02): report blocked checkpoint reads / fix(s1-05,s1-06,s1-07): align placement and upgrade feedback / docs(s1): record targeted fix results and handoff |
| 7 | `2026-07-13` | **54** | release: harden v0.2 gameplay and presentation / Add GitHub Pages web demo deployment / Implement Update 3 living castle campaign |
| 8 | `2026-10-15` | **49** | docs: record 1.3.0 patch and 1.5.0 DLC version decision / Implement M0 plot mask and width-two automatic roads / Implement M1 automatic road tiles and cutaway plot terrain |
| 9 | `2026-07-15` | **41** | docs: record v0.2.3 Pages release evidence / Merge pull request #20 from bluehige/hotfix/v0.2.3-pages-provenan / merge: record v0.2.3 maintenance lineage |
| 10 | `2026-09-14` | **40** | fix: recheck stage review funding after daily income / docs: record economy flow and stage funding recovery / feat: show actual battle resource changes in results |

## 3. 전체 릴리스 태그 연표 (SemVer 불변 태그)

| 태그 | 생성일 | 커밋 SHA | 커밋 제목 |
|---|---|---|---|
| `update3-web-20260713` | 2026-07-13 | `66d418de` | Add GitHub Pages web demo deployment |
| `v0.3.0` | 2026-07-14 | `acc8eb8c` | v0.3.0 |
| `v0.2.0` | 2026-07-14 | `74c1dc5f` | Mawang Castle v0.2.0 |
| `v0.2.1` | 2026-07-14 | `8292ea6e` | Mawang Castle v0.2.1 input layer hotfix |
| `v0.2.2` | 2026-07-14 | `9a1ad30e` | Mawang Castle v0.2.2 web release |
| `v0.2.3` | 2026-07-15 | `a7f167e8` | Release v0.2.3 - Pages provenance hotfix |
| `v1.2.0` | 2026-07-16 | `4235d104` | Release v1.2 |
| `v1.2.1` | 2026-07-20 | `eca4d82d` | Release v1.2.1 |
| `v1.2.2` | 2026-08-06 | `a2855e79` | 마왕성 v1.2.2 |
| `v1.2.3` | 2026-08-06 | `e19c6907` | 마왕성 v1.2.3 |
| `v1.2.4` | 2026-08-06 | `f445429a` | Mawang Castle v1.2.4 emergency hotfix |
| `v1.2.5` | 2026-08-10 | `ce89bbc4` | Release v1.2.5 |
| `v1.2.6` | 2026-08-20 | `2a66ebf5` | Mawang Castle v1.2.6 - Godot 4.6.3 |
| `v1.2.7` | 2026-09-14 | `c316e3ec` | Mawang Castle v1.2.7: validated UIUX improvements and Windows Steam release |
| `v1.2.8` | 2026-09-21 | `cce9f6a2` | v1.2.8: Korean and English Steam release |
| `v1.2.9` | 2026-09-22 | `97989e22` | Steam first-play input fix 1.2.9 |
| `v1.2.10` | 2026-10-07 | `201d96f3` | v1.2.10 Simplified Chinese Steam update; targeted verification |
| `backup/v1.2.12-head-3d96801` | 2026-10-13 | `3d96801f` | Record fresh-tab HTTP success and AI-operated Steam update preference |
| `v1.3.0` | 2026-10-20 | `62401838` | v1.3.0 Steam release - package e70e04c24b61 |
| `v1.5.1` | 2026-12-01 | `20f66e83` | v1.5.1 release (Steam Build 27037402, Android code 10501) |
| `v1.5.2` | 2026-12-05 | `b9b7dc40` | Release v1.5.2 (launch polish) |
| `v1.5.3` | 2026-12-05 | `2838e763` | Release v1.5.3 (10503) |

## 4. 전체 활성일 일별 커밋 마스터 로그 (Day 1 ~ Day 73)

> 각 날짜별로 첫 커밋·중간 주요 마일스톤·마지막 커밋을 원문 커밋 해시와 함께 모두 수록합니다. (일일 15커밋 이하인 날은 **전량 수록**, 16커밋 이상인 초고밀도 날은 핵심 대표 14개 + 전량 카운트 표기)

### Day 01 — 2026-07-01 (11커밋)
- `62ddd214` Initial Godot demo foundation
- `892b6727` Complete first playable demo checklist
- `0cdac9f8` Finish demo verification and structure split
- `c2a1b622` Build tile-based dungeon map
- `c6679763` Rework dungeon into connected tile paths
- `e571e72d` Decorate dungeon walls and doorways
- `82d715af` Add 2.5D dungeon wall depth
- `b81fbd82` Use GPT Image dungeon assets
- `d6ba3438` Use connected GPT Image dungeon map
- `098cca51` Fix connected dungeon entrance path
- `a3e99d96` Raise dungeon lower connection path

### Day 02 — 2026-07-02 (29커밋)
- `ca29da15` Add tactical combat states and animations
- `b40f68d7` Add room marker UI handoff
- `6ad82ba9` Improve combat UI readability handoff
- `35d92c8f` Add monster drag placement
- `d5f2719d` Add room purpose change system
- `b4419c95` Neutralize treasure room background
- `74ef447b` Fix direct monster control
- `74e18018` Plan quarterview module map transition
- `0d4dcace` Add quarter module debug renderer
- `f2bfa0a8` Render quarter module visuals
- `4de68e63` Render quarter dungeon floor tiles
- `789197ad` Add cave tile addon renderer assets
- `7a135d26` Render dungeon object slot props
- `c39f249b` Animate spike traps during combat
- *(외 해당 일자 15개 세부 커밋 포함, 총 29건)*

### Day 03 — 2026-07-03 (2커밋)
- `8b93d3f4` Improve quarter-view dungeon tile rendering
- `62dee289` Complete map custom dungeon pass

### Day 04 — 2026-07-06 (2커밋)
- `421f104b` Complete cave dungeon object placement pass
- `68a64ca2` Implement dungeon tutorial flow and UI skin

### Day 05 — 2026-07-07 (12커밋)
- `76559cfc` Improve map editor path authoring flow
- `8629ed91` Show map editor path socket pair preview
- `654c8108` Add onboarding dialogue portraits
- `8f5373c8` Add onboarding dialogue scene illustration
- `c6112540` Add character art rules and metadata
- `7ac41e19` Add onboarding emotion portrait variants
- `4a607124` Add Leon onboarding emotion portraits
- `092aef45` Fix onboarding dialogue layout and fonts
- `77f9718d` Add goblin onboarding emotion portrait
- `2b1c2052` Increase onboarding dialogue spacing
- `6c800c8f` Center onboarding dialogue text vertically
- `bf7ffae5` Add tutorial gameplay loop handoff

### Day 06 — 2026-07-08 (7커밋)
- `421686e8` Polish tutorial map UX and handoff
- `157a8877` Update tutorial web demo build
- `0cde5b8c` Update web demo runtime-only map save
- `103a5263` Update web demo resource icons
- `1938c231` Update tutorial UI and web demo build
- `d2320885` Merge remote-tracking branch 'origin/main' into codex/map-custom-2026-07-03
- `ae2f364a` Add raid loop and kobold scout captain

### Day 07 — 2026-07-09 (2커밋)
- `eea53d6e` Polish combat and management UI feedback
- `d1784785` Implement campaign progression through DAY15

### Day 08 — 2026-07-11 (1커밋)
- `1db50c0c` Polish core gameplay loop feedback

### Day 09 — 2026-07-12 (10커밋)
- `70da5ce9` Implement campaign days 16-20 and kingdom engineer
- `ed354cb8` Polish engineer motions and implement DAY21 rally
- `ed677f0a` Replace engineer poses with full animation set
- `a0ae72a8` Complete staged castle evolution system
- `aebe6356` Complete Day 27 citadel evolution
- `0315e17a` Complete Day 30 campaign finale
- `ab2d445d` Add campaign save and continue support
- `0532b46e` Fix engineer spawn and disable performance
- `3e69145d` feat: complete v0.2 legacy expansion and GPT art
- `11769401` build: add v0.2 Windows friend test export

### Day 10 — 2026-07-13 (54커밋)
- `b9985153` release: harden v0.2 gameplay and presentation
- `66d418de` Add GitHub Pages web demo deployment
- `1f808775` Implement Update 3 living castle campaign
- `98eb6e66` release: integrate Update 2 campaign systems
- `199d2d03` release: integrate v0.3.0 update with v0.2 hardening
- `a66351c8` docs: establish repository versioning policy
- `ddb2e93b` test: ignore formatted error gutters
- `c8eded5f` release: integrate v0.3 lineage into main (#2)
- `d6320732` docs: hand off tutorial Pages redeploy
- `9917593b` docs: normalize tutorial review fields
- `0a605041` test: add update 3 repeat balance evidence
- `58e2e420` test: register update 3 hardening checks
- `ce6598ba` test: tighten update 3 observation outcomes
- `446045bf` fix: wait for initial Godot imports
- *(외 해당 일자 40개 세부 커밋 포함, 총 54건)*

### Day 11 — 2026-07-14 (75커밋)
- `91acdec6` fix: align tutorial enemy click target
- `d546bb85` ci: pin tutorial enemy click web build
- `61fdc690` docs: hand off tutorial enemy click release
- `67b2ec53` docs: point current handoff to enemy click release
- `ded2e7f7` Merge pull request #8 from bluehige/codex/v03-tutorial-enemy-click
- `122ae10c` docs: record tutorial enemy click deployment
- `a0e17650` feat: establish council votes and rival relations
- `5dbbdcd9` feat: add mirella enemy package
- `5afbb83b` feat: complete rival boss presentation
- `98d6f83f` docs: record input layer guard validation
- `966b9dbb` merge: record v0.2.2 release lineage
- `e3d8b173` docs: record v0.2.2 main release lineage
- `5f82f66a` Merge pull request #19 from bluehige/codex/v022-release-main-lineage
- `35b2913c` fix: release v0.2.3 with canonical evidence hashing
- *(외 해당 일자 61개 세부 커밋 포함, 총 75건)*

### Day 12 — 2026-07-15 (41커밋)
- `e3fa05f9` docs: record v0.2.3 Pages release evidence
- `7ec0156d` Merge pull request #20 from bluehige/hotfix/v0.2.3-pages-provenance
- `77d9ede3` merge: record v0.2.3 maintenance lineage
- `08121a7d` docs: record v0.2.3 main release lineage
- `8dd0e1b5` Merge pull request #21 from bluehige/codex/v023-pages-main-lineage
- `7cbdb0e5` docs: finalize v0.2.3 Web deployment
- `6eef61ad` feat: expand Lyria music and skill audio
- `0390ebe1` Merge pull request #26 from bluehige/codex/v05-public-playtests
- `034e81d5` 가독성 검수 범위 기준 수정
- `22822577` Merge pull request #30 from bluehige/codex/v05-mobile-deployment-handoff
- `75a8ec2e` docs: note repository policy validation
- `bb61ba99` Merge pull request #33 from bluehige/codex/v05-platform-performance
- `5556a221` docs: record platform performance deployments
- `71311102` Merge pull request #34 from bluehige/codex/v05-platform-performance-deployment-record
- *(외 해당 일자 27개 세부 커밋 포함, 총 41건)*

### Day 13 — 2026-07-16 (13커밋)
- `6530e231` feat: ship directive combat for version 1.2
- `e0da9591` test: isolate Bebe rescue priority check
- `e645adcf` docs: record version 1.2 final review
- `159aa7f6` docs: normalize final review policy fields
- `114b4ed4` docs: link version 1.2 pull request
- `93ba1596` Merge pull request #35 from bluehige/codex/v12-directive-combat
- `42a99b43` docs: record version 1.2 main merge
- `8c6a7cb6` Merge pull request #36 from bluehige/codex/v12-merge-record
- `9e02b967` fix: use official Godot Windows asset
- `a69c3033` docs: record v1.2 public release
- `4a02eaac` Merge pull request #37 from bluehige/codex/v12-public-release
- `7b397936` docs: finalize v1.2 release handoff
- `50844170` Merge pull request #38 from bluehige/codex/v12-public-release-record

### Day 14 — 2026-07-20 (16커밋)
- `6a2dd174` fix: resolve v1.2 playtest blockers
- `0fef9bfc` docs: record v1.2 user playtest QA
- `aeac8724` docs: link v1.2 playtest draft PR
- `25a41a4f` Merge pull request #40 from bluehige/codex/v12-playtest-fixes
- `07586e51` release: prepare v1.2.1 metadata
- `16761789` docs: record v1.2.1 release verification
- `8b2f1e4f` test: derive Steam manifest version from project
- `61be5303` docs: update v1.2.1 reviewed SHA
- `c483d135` Merge pull request #41 from bluehige/hotfix/v1.2.1
- `a694967b` ci: validate tagged Windows runtime audio
- `bc7ca8e2` Merge pull request #42 from bluehige/codex/v121-release-workflow-runtime
- `4b16eda9` docs: record v1.2.1 public release
- `8c541b45` docs: link final v1.2.1 release PR
- `7ee0b509` Merge pull request #43 from bluehige/codex/v121-release-record-final
- *(외 해당 일자 2개 세부 커밋 포함, 총 16건)*

### Day 15 — 2026-07-27 (36커밋)
- `b0018813` docs(v122): establish selective integration contract
- `64b4a332` docs(v122): record P0 verification
- `f255ee6f` docs(v122): audit selective transplant sources
- `1ffc81dc` docs(v122): record P1 source audit
- `9090f1c7` feat(v122): close building compatibility
- `a7f0642c` docs(v122): record P2 building verification
- `6a1e10b8` integrate v1.2.2 day 1-5 parity fixtures
- `84272fd8` document v1.2.2 combat UI handoff
- `0fb1c1db` recalculate v1.2.2 balance for days 6 to 10
- `b9c413ef` document v1.2.2 days 16 to 20 balance handoff
- `317eba73` close v1.2.2 implementation gaps
- `90c2ce3f` document v1.2.2 implementation closure
- `8ae909a9` record update4 enemy image provenance
- `e98fc370` align p16 review metadata
- *(외 해당 일자 22개 세부 커밋 포함, 총 36건)*

### Day 16 — 2026-07-28 (4커밋)
- `4051d9a3` prepare v1.2.2 release readiness
- `321d56af` document v1.2.2 owner qa handoff
- `d7f5051b` simplify v1.2.2 management and combat UI
- `23b87060` document v1.2.2 UI simplification handoff

### Day 17 — 2026-07-29 (2커밋)
- `b76ac4a7` document S09 play review findings
- `49388876` document S09 graphic design audit

### Day 18 — 2026-07-30 (6커밋)
- `c0c5871a` complete v1.2.2 visual overhaul integration
- `cee86be8` document v1.2.2 Windows QA test build
- `5b423c9e` fix defender routing and combat redraw performance
- `53facedf` streamline non-release test build workflow
- `a5679c0f` feat: integrate DAY 1-5 story dialogue runtime
- `e3bc4258` docs: hand off DAY 1-5 story playtest

### Day 19 — 2026-07-31 (1커밋)
- `e5facb11` chore: remove web build artifacts from versioned changes

### Day 20 — 2026-08-01 (3커밋)
- `42e58299` feat: connect day 6-30 story dialogue
- `481be99b` docs: record day 6-30 story publish
- `f9a912b8` fix: honor combat target priorities

### Day 21 — 2026-08-02 (1커밋)
- `efab13e7` feat: unify dungeon roads and structural walls

### Day 22 — 2026-08-05 (2커밋)
- `c20e97b5` prepare v1.2.2 release candidate
- `a0973152` normalize v1.2.2 policy whitespace

### Day 23 — 2026-08-06 (28커밋)
- `74bac37d` fix(v1.2.2): correct dungeon depth and directive readability
- `243de594` docs(v1.2.2): record final SHA review evidence
- `69ec66c8` docs(v1.2.2): normalize review policy fields
- `d14be429` chore(assets): normalize image source provenance
- `552e6d40` docs(v1.2.2): close final review evidence
- `45feecfe` Merge pull request #80 from bluehige/codex/v122-ui-simplification
- `60e296a7` docs(v1.2.2): record release branch policy fix
- `e0fbfb37` docs(v1.2.2): record final integration review
- `42d763b2` Merge pull request #82 from bluehige/release/v1.2.2
- `2929e9cf` docs(steam): align v1.2.3 build examples
- `e30387f7` fix(v1.2.3): overwrite release with hotfix build
- `424a2db8` release(v1.2.4): prepare emergency hotfix
- `2f3805ba` ci: allow one-time v1.2.4 Pages deployment
- `1bbeaa2d` Revert "ci: allow one-time v1.2.4 Pages deployment"
- *(외 해당 일자 14개 세부 커밋 포함, 총 28건)*

### Day 24 — 2026-08-10 (8커밋)
- `8bff4bd4` release(v1.2.5): complete graphics story and retry polish
- `e6ae83d5` docs(v1.2.5): record release candidate handoff
- `1e4b86c1` Merge pull request #88 from bluehige/codex/v125-release-candidate
- `9deece75` test: align v1.2.5 release gates
- `a3cd9591` docs(v1.2.5): record release gate fix
- `f757ffa9` Merge pull request #89 from bluehige/codex/v125-release-gate-fix
- `a67ec1a0` docs(v1.2.5): record public release completion
- `ce601b81` Merge pull request #90 from bluehige/codex/v125-release-closeout

### Day 25 — 2026-08-13 (2커밋)
- `10817c5c` improve v1.2.6 combat feedback and campaign polish
- `e8aca24c` bump product target to v1.2.6

### Day 26 — 2026-08-20 (15커밋)
- `608a3da4` fix v1.2.6 combat AI and management clarity
- `970f8f1e` docs v1.2.6 user feedback fixes
- `75a4115b` fix(v1.2.6): align room directives across defenders
- `46e7047a` docs: establish authoritative current handoff
- `963147fe` merge current handoff reorganization into v1.2.6 candidate
- `b8854bb8` docs(v1.2.6): prepare release candidate gate
- `d1ea9a1b` chore(godot): track deterministic release test UIDs
- `2c2d46ca` fix(v1.2.6): space entrance defender formation
- `204d0e01` docs(v1.2.6): align final candidate evidence
- `ab817105` release(v1.2.6): adopt Godot 4.6.3
- `755aaa37` docs(v1.2.6): record Godot 4.6.3 targeted pass
- `1f36c8a7` Merge v1.2.6 Godot 4.6.3 release candidate
- `bff6fdfa` docs(v1.2.6): mark public release stable
- `24a026e7` docs(v1.2.6): record release completion
- `69a75970` Merge v1.2.6 release completion docs

### Day 27 — 2026-09-12 (9커밋)
- `07680032` feat(ui): connect real building drag placement and management toolbox
- `2fc53c77` docs(handoff): record UIUX construction evidence and remaining art
- `bc52628a` feat(ui): connect growth combat and campaign workflows
- `faa1e9bd` docs: record UIUX V2 workflow verification and art gaps
- `a22927dd` feat(ui): extend campaign workspaces and native-alpha ward art
- `d728f1ff` fix(ui): restore focus only in active campaign menus
- `5ba66252` docs: hand off campaign UI and transparent ward assets
- `e9a56631` docs: record final repository policy result
- `2b4514ea` feat(ui): add obsidian skins and native 3D-style actor and barracks art

### Day 28 — 2026-09-13 (71커밋)
- `563ba15f` docs: record native art integration and targeted Windows evidence
- `bab1a3be` docs: record successful art workstream policy check
- `9a46ad8d` Improve facility art in four facings and unify world placement labels
- `6eff7c8c` Document facility remaster evidence and remaining UIUX work
- `42fc299c` Record facility workstream policy validation
- `5f20e889` feat(uiux): remaster castle landmarks and reveal all build slots
- `f0ed900b` fix(ui): align roster workspace and map with deployed companions
- `2ec5dc43` docs: align maze review with provenance correction
- `840c0098` docs(handoff): record dark earth floor validation
- `0a0e898a` docs(handoff): record translucent wall overlap verification
- `1f1adc02` feat(uiux): show initial defenders along forecast invasion routes
- `605df8b1` docs(handoff): record route preparation evidence and remaining balance work
- `ca544f6d` fix: preserve zero damage and ground balance fixtures in growth evidence
- `2efb8ceb` docs: hand off growth evidence and remaining economy work
- *(외 해당 일자 57개 세부 커밋 포함, 총 71건)*

### Day 29 — 2026-09-14 (40커밋)
- `098c9901` fix: recheck stage review funding after daily income
- `44eab95e` docs: record economy flow and stage funding recovery
- `4c123446` feat: show actual battle resource changes in results
- `33e983cd` docs: hand off actual resource result evidence
- `317bee9c` Improve raid cost clarity and defense effect previews
- `6dda1bfc` Document raid clarity changes and targeted verification
- `7fd2401e` docs(assets): normalize portrait provenance policy fields
- `076d706b` Merge pull request #93 from bluehige/codex/v127-uiux-release
- `31f2f6ec` chore(steam): configure assigned app and Windows depot IDs
- `3f59dca3` docs: record Steam default activation and promotion publication
- `8ad18b86` docs: hand off Steam submission and rating inquiry
- `92892055` docs: preserve AI provenance markers and refresh store observations
- `7aa73c77` docs: refresh final Steam checklist and validation evidence
- `df9b4f88` Merge pull request #99 from bluehige/codex/v127-steam-submission
- *(외 해당 일자 26개 세부 커밋 포함, 총 40건)*

### Day 30 — 2026-09-20 (3커밋)
- `ad96c196` Localize DAY 1-10 story dialogue and provide verified delivery bundle
- `02a4210f` Record Steam review resubmission and verified story translation handoff
- `97de6cd3` Link translation draft PR and record remote delivery

### Day 31 — 2026-09-21 (17커밋)
- `5386ade5` feat: complete DAY 1-30 English localization and Steam artwork
- `7f1b8976` docs: record verified full English localization delivery
- `ee6dc9c0` docs: confirm full English branch publication
- `1408261a` release: prepare v1.2.8 bilingual Steam build and store copy
- `17b5c2f3` docs: record v1.2.8 Steam deployment validation
- `4d49c1a1` Merge pull request #100 from bluehige/codex/content-english
- `873d8ecc` docs: record v1.2.8 Steam upload and store verification
- `590491e4` Merge pull request #101 from bluehige/codex/v128-steam-deployment
- `6fe9a3b2` docs: align Steam store copy with bilingual v1.2.8 visuals
- `00274d8a` docs: record completed v1.2.8 store polish and release gates
- `cf0831ea` docs: record automatic review block on Korean agency confirmation
- `8ca42c99` docs: record user rating registration and published cloud configuration
- `e47c90d0` docs: hand off verified Korea rating and cloud test setup
- `1be65978` Merge pull request #103 from bluehige/codex/v128-korea-release
- *(외 해당 일자 3개 세부 커밋 포함, 총 17건)*

### Day 32 — 2026-09-22 (6커밋)
- `be8176ca` Fix tutorial overlay blocking first-play castle placement
- `03cc09d7` Record Steam review reproduction and targeted verification
- `e5466fc6` Record verified Steam candidate and pending version approval
- `4076e099` Merge pull request #104 from bluehige/codex/v128-steam-review-fix
- `368b1673` docs: record v1.2.9 Steam default and review submission
- `54e33082` Merge pull request #105 from bluehige/codex/v129-steam-review-publish

### Day 33 — 2026-09-25 (2커밋)
- `7c8029cc` docs: record store approval and Coming Soon publication
- `2c06cb5d` Merge pull request #106 from bluehige/codex/v129-coming-soon-release-status

### Day 34 — 2026-09-30 (3커밋)
- `c500de7d` docs: record Valve build approval and optional recommendations
- `f7d77a37` docs: verify both Steam approvals and unchanged release schedule
- `b06be967` Merge pull request #107 from bluehige/codex/v129-build-approval-status

### Day 35 — 2026-10-07 (5커밋)
- `e24a651b` Add Simplified Chinese localization for v1.2.10 Steam update
- `75e74683` Record targeted v1.2.10 verification and Steam rollback state
- `98a0ebe0` Merge pull request #108 from bluehige/codex/v1210-zh-cn-release
- `e277f132` Record immutable v1.2.10 package and pending Steam upload
- `0ac9fdc7` Merge pull request #109 from bluehige/codex/v1210-zh-cn-release

### Day 36 — 2026-10-08 (5커밋)
- `feb230dd` fix(v1.2.10): normalize portraits and improve window/dialogue controls
- `597c988b` docs(v1.2.10): hand off verified player feedback hotfix build
- `585eb8ef` docs: record Steam hotfix upload awaiting file selection
- `fd6cb510` docs: record verified Steam hotfix and mobile confirmation pending
- `8dc52c96` docs: record Steam v1.2.10 hotfix live on default

### Day 37 — 2026-10-09 (2커밋)
- `515ed745` fix: improve day-one feedback UI and remember combat speed without version bump
- `b88252e9` docs: record live v1.2.10 hotfix and Steam patch notes

### Day 38 — 2026-10-11 (7커밋)
- `386f29da` Improve caption continuity, safe checkpoint controls and dialogue history
- `316fa961` Document private continuity review results and remaining Cloud validation
- `8b4d2a26` Verify local save compatibility with Auto-Cloud and document release gates
- `b0e0a791` Version the continuity maintenance patch as 1.2.11
- `f0d9676c` Record private 1.2.11 build verification and release limits
- `7dac1499` Fix countdown pause and modal keyboard and acknowledgement failure paths
- `34d6f0e8` Keep keyboard focus within the active continuity modal

### Day 39 — 2026-10-12 (27커밋)
- `42594bd9` Clear discarded update modal state and align regression fixtures
- `2786be4d` Match reply portraits to promoted combat forms and protect editor input
- `c3424135` Record final 1.2.11 verification and approved release coordination
- `249445d9` Record full 162-check release PASS and actual publication blockers
- `ca7d42bb` Restore missing combat feedback and add readable pooled impact numbers
- `fbb10cb4` Record damage presentation stages and preservation checkpoint
- `cd8aea76` Validate native contract-monster art before correcting legacy expectations
- `6cc85119` WIP preserve automatic action frame continuation for targeted validation
- `6618c099` Audit every action form and reject data-only skill success fallback
- `5a30d774` docs: hand off partial skill connection and approved growth plan
- `e9f043de` Record verified Mori royal support and recovery checkpoint
- `15d5efb6` Connect royal facility repair, protection and moving forge
- `4e45805a` Record royal facility skill review and remaining approved scope
- `d9de8a78` Restore live crown body stats, native forms and status resistance safely
- *(외 해당 일자 13개 세부 커밋 포함, 총 27건)*

### Day 40 — 2026-10-13 (33커밋)
- `f46638de` Record live crown verification and latest courier and mana decisions
- `a83460df` Connect royal jelly ancestry and actual danger-room courier movement
- `70f750e5` Record royal mobility implementation and private verification
- `dc22af2d` Implement Pynn mana efficiency and actual tricolor modes with manual controls
- `44dfc6e8` Record actual Pynn modes costs and private development verification
- `42068495` Connect royal Gob mark and walking normal-hit chain
- `bdf886a6` Keep skill results and touch Skip clear of HUD inspectors
- `d7f662b8` Show measured promotion support and existing next-cycle choices
- `b1a9e502` Keep council result data out of legacy saves and reset fresh campaign context
- `00d13c0f` Correct controlled final-boundary UI setup and typed fixture inputs
- `9f0be3be` Prepare 1.2.12 version and localized patch notes
- `8710ab72` Record final 1.2.12 package and SteamCMD auth handoff
- `5e170ce8` Document proven Steam release workflow and reusable skill
- `3d96801f` Record fresh-tab HTTP success and AI-operated Steam update preference
- *(외 해당 일자 19개 세부 커밋 포함, 총 33건)*

### Day 41 — 2026-10-14 (57커밋)
- `be98a27f` fix(s1-02): report blocked checkpoint reads
- `60629a0e` fix(s1-05,s1-06,s1-07): align placement and upgrade feedback
- `7162f57e` docs(s1): record targeted fix results and handoff
- `9b589b04` docs(v1213): record user design decisions for title and dialogue background
- `7330740b` fix(s1): align tutorial targets and unlock day-one growth selection
- `45eb9254` docs: record S1 follow-up verification commit
- `c57400c1` merge: UI/UX audit docs and tools
- `e18ab2ba` Document U4 fidelity validation and handoff
- `3aa052d5` docs(assets): normalize shared icon provenance fields
- `3cc86a04` Document U5-C combat HUD validation and handoff
- `41bb5c5c` Unify settings and records with scene music rotation
- `71587de4` Document U5-F settings and music verification
- `5b619a0b` docs(v20): propose council season 1F expansion story rewrite
- `97db85b3` docs: map planned content versions to current product
- *(외 해당 일자 43개 세부 커밋 포함, 총 57건)*

### Day 42 — 2026-10-15 (49커밋)
- `600f9366` docs: record 1.3.0 patch and 1.5.0 DLC version decision
- `8767d247` Implement M0 plot mask and width-two automatic roads
- `9081cbd5` Implement M1 automatic road tiles and cutaway plot terrain
- `40380675` Implement M2 generated combat routes and migrate coordinate tests
- `43f81eb1` Record final M0-M2 verification and migration handoff
- `be39d0ae` Document preservation of concurrent story proposal changes
- `e2f86062` Implement M4 decorations and improve plot readability
- `e7c708e8` Record final M4 projection repository policy result
- `8d4023e7` Document partial v1.3.0 BGM generation and the exhausted retry limit
- `de371eda` Document Android touch audit findings and handoff
- `a10372fb` Document defense graybox validation and captures
- `d4ad3181` Add two graybox sizes with staged defense lines and lava bridges
- `47826664` Normalize graybox test file ending
- `acc7f048` Document graybox size comparison and defense-line verification
- *(외 해당 일자 35개 세부 커밋 포함, 총 49건)*

### Day 43 — 2026-10-16 (30커밋)
- `40c857b3` Render the approved v7d map in the management preview
- `68010529` Document the map step one captures and pending user review
- `3d8c4966` Add dynamic map placement and generated icon controls
- `03728d71` Document step two placement validation and remaining visual differences
- `99ff71b3` Improve placement camera framing and construction interface
- `40c1c8d6` Document step 2B camera and construction UI validation
- `7d28603d` Document camera and font validation pending user review
- `eaf0eeac` Document step three placement checks and pending visual confirmation
- `9a0a20b9` Add grade F map assembly and preserve defenses across grade progression
- `898cbae8` Document battle scale validation and pending user review
- `6c74f182` Remove trailing blank line from scale test launcher
- `4188da2a` Document Step4C alpha measurements and local validation
- `545b8d84` Anchor battle labels to alpha heads and reveal occluded units
- `29dd21ce` Document Step4D label and occlusion validation
- *(외 해당 일자 16개 세부 커밋 포함, 총 30건)*

### Day 44 — 2026-10-17 (26커밋)
- `ee108a99` Draw occluded outlines and spread resting defenders
- `5fa96c43` Document Step4E silhouette and defense spacing verification
- `92e62e4b` Integrate 24 monsters into the approved defense map
- `b4bc1754` Preserve existing rank four bond memories
- `35de2147` Document Step 7 monster integration and validation
- `acc253c8` Rebalance defense waves at native physics cadence and adopt Kkogit sheets
- `414c8881` Document DAY 29 preparation restoration and regression results
- `3fda22dc` Design grade D and C dungeon map blueprints
- `84616513` Document Step9 specialization validation and balance
- `b738a4b6` Finalize D/C wave calibration and comparison evidence
- `0e08fd1c` Document Step11 story and duo verification
- `6b4012ff` Integrate C portrait health bars and verify combat readability
- `fabdc31f` Document Step12 portrait health bar integration
- `8d8d42f4` Record Step12 repository policy validation
- *(외 해당 일자 12개 세부 커밋 포함, 총 26건)*

### Day 45 — 2026-10-18 (32커밋)
- `7c77ac4c` Rebuild the title and first-day onboarding flow
- `456eb5e0` Document Step14 startup verification and handoff
- `82fec095` Record Step14 repository policy validation
- `58f6f68d` Integrate 100 Steam achievements with offline persistence and localized UI
- `8ac1fce9` Preserve official Steam addon text hashes across Windows checkouts
- `cbcdcebb` Document achievement integration verification and Steam client handoff
- `2130d958` Tidy Step10B handoff command formatting
- `c363c409` Use required version prefix in achievement asset provenance
- `1df81e4c` Record release audit commit and cleanup verification
- `d5f23cff` Unify Approved battle stats and campaign progression
- `0ce40933` Rebalance campaign routes and distribute rear defenders
- `b5225e3a` Honor campaign defender eligibility in recommended placement
- `99d21974` Tune continuous campaign objectives and legal defense roles
- `174f34fb` Recover campaign replay diagnostics after interrupted balance work
- *(외 해당 일자 18개 세부 커밋 포함, 총 32건)*

### Day 46 — 2026-10-19 (29커밋)
- `e694507a` Validate bounded campaign candidates and spread failed defense routes
- `984f5780` Separate deferred castle upgrades from combat HP reports
- `0dec2aac` Preserve Korean balance methodology in UTF-8
- `2db8a384` Finalize bounded B04 campaign results and remaining gaps
- `e7e89609` Fix transient battle command state and display remaining duration
- `e40eb91c` Document command fixes and unresolved paired battle regressions
- `58cab224` Require real disk saves in continuous campaign verification
- `8d3060ae` Document dialogue overflow audit and pending user verification
- `00453641` Fix mechanical English and Chinese localization errors
- `195d12e4` Fix dialogue portrait sizing, toolbar states, and Goldin alpha
- `f81169af` Size dialogue portraits by visible alpha bounds
- `28894c28` Keep dialogue tooltip text clear of frame ornaments
- `f5644419` Preserve baseline portrait comparison test compatibility
- `83e8e535` Document completed Computer Use playtest UI recheck
- *(외 해당 일자 15개 세부 커밋 포함, 총 29건)*

### Day 47 — 2026-10-20 (67커밋)
- `5745f4eb` Fix enemy interception and restrict objective-first waves
- `8884d973` Record enemy engagement validation and remaining balance gaps
- `1fce849b` Update Steam 1.3.0 notes for portrait and interception fixes
- `abea7792` Document refreshed Steam ready package and native EXE validation
- `6d3f0a13` Fix blocked battle navigation with explicit preparation prompts
- `2d31e7aa` Document battle button hotfix verification and ready package
- `4c92d67a` Document v1.3.1 combat feel audit and prototype evidence
- `17953073` Normalize existing V131 effect provenance version for policy validation
- `8aeedd12` Add generated combat effect sheets and pooled stage two presentation
- `0e7e24ff` Document stage-four presentation validation and EXE evidence
- `108b8c53` Document capture aspect diagnosis and corrected comparisons
- `bfd782ee` Add stronger dialogue gag pilot alternatives and offline guards
- `ecd1a7ba` Document dialogue comedy A/B comparison and await user selection
- `4d8dd217` docs: record Argon-only third dialogue pilot
- *(외 해당 일자 53개 세부 커밋 포함, 총 67건)*

### Day 48 — 2026-10-21 (73커밋)
- `40765ae3` Restore frozen pilot originals before Argon full application
- `2ba10a44` Polish Argon dialogue: DAY01
- `838a7b34` Polish Argon dialogue: DAY02
- `0f0bd7d4` Polish Argon dialogue: DAY03
- `df3a9eca` Polish Argon dialogue: DAY04
- `20058e37` Polish Argon dialogue: DAY05
- `53d30db4` Polish Argon dialogue: DAY17
- `82b30522` Add companion sprite redraw batch and offline quality checks
- `a37cf26c` Clarify batch three handoff entry in Korean
- `95a2cad0` Merge verified Claude width fixes into v131 after 0147d
- `9b20e588` Fix UTF-8 text in the normal balance handoff
- `d9400471` Add campaign difficulty selection and centralized scaling
- `9099d8d7` Fix UTF-8 encoding in difficulty handoff
- `cd8a2471` Preserve campaign difficulty and resume seed trials safely
- *(외 해당 일자 59개 세부 커밋 포함, 총 73건)*

### Day 49 — 2026-10-22 (9커밋)
- `4533fc83` Tune hard difficulty and preserve interrupted trial evidence
- `70dddaaa` Record completed difficulty tuning and EXE persistence checks
- `e34933e4` Prepare version 1.3.1 release checks and offline Steam packaging
- `29a3cc9d` Verify current localized release notes independently of legacy title UI
- `562f6a20` Preserve historical folder references in version-specific package guidance
- `372522a0` Exercise the Steam executable with its default renderer
- `61045eaf` Record 1.3.1 Steam package validation and remaining release gates
- `47c31a0b` Document Android 0170 readiness audit and debug build findings
- `06c0658a` Clarify Android audit process ownership during parallel work

### Day 50 — 2026-10-23 (12커밋)
- `32bc2373` Add Android touch gestures and safe-area controls
- `6367139f` Document Android 0171 touch validation and handoff
- `0aa5fdc0` Optimize isolated Android assets and measure emulator performance
- `e23a871c` Document Android 0172 size and performance results
- `e1afb446` docs: record S23 Ultra Android performance and sustained-load results
- `e9f50f99` Fix Android battle cleanup, sprite flicker, and dialogue touch layout
- `9c32baaa` Reduce mobile health bar layout and raster sampling cost
- `0c091d82` Cache unchanged mobile silhouette and lighting shader parameters
- `ce902e97` Document Android 0172h device validation and final APK handoff
- `e5505619` Prepare Android AAB signing and release build workflow
- `88a2f1aa` Document Android 0173 prerequisites and Play internal testing checklist
- `535e6516` Prepare Android Play Store listing materials

### Day 51 — 2026-10-24 (3커밋)
- `a05a1a59` Document Android store materials handoff
- `8a4ac27f` Fix Android bundle signing and verify device download sizes
- `518b3e86` Document Android 0173b signed AAB and size verification

### Day 52 — 2026-10-26 (7커밋)
- `ca914a37` Redesign placement phases and shared draggable card trays
- `62ed8a9a` Keep the cave background fitted after placement rebuilds
- `d95aa5c5` Use the APK export format for local Android UX builds
- `5acab02d` Use template SDK levels for non-Gradle debug APK exports
- `d9d93058` Document UX0176 builds, validation, and Android verification limits
- `7c97406f` feat: refine phase UX and four-command battle controls
- `9bac0564` docs: hand off completed UX0176b validation and local builds

### Day 53 — 2026-10-27 (4커밋)
- `207367d7` fix: keep battle command notices in the active locale
- `8d78efe9` docs: hand off UX0176c checks and S23 signing blocker
- `52162423` Prepare Android 1.3.2 internal test bundle metadata
- `88232b68` Document Android 0177 signed internal test delivery

### Day 54 — 2026-10-30 (2커밋)
- `9745067b` Prepare PC 1.3.2 Steam package and fix mouse regressions
- `8967e674` Document PC 1.3.2 package and pending native UI verification

### Day 55 — 2026-10-31 (4커밋)
- `f05fb477` Fix settlement text and unobtrusive multilingual feedback
- `a20fc6bf` Document task 0179 text and popup verification
- `1f3e4c37` Improve readable fonts and add accessible text size presets
- `1221c45d` Document task 0179b font census and platform verification

### Day 56 — 2026-11-01 (3커밋)
- `f02671bc` Add cute app branding and prepare version 1.3.3 artifacts
- `bd7a7cc3` Normalize app icon provenance whitespace
- `76215a8d` Document task 0180 verification and unresolved ARM64 crash

### Day 57 — 2026-11-02 (6커밋)
- `ab7c3a0d` Select third app icon for version 1.3.3
- `cee6c58a` Document icon selection and build verification
- `5d79175e` Prepare Steam 1.3.3 packaging templates
- `bae526bb` Document Steam 1.3.3 package verification
- `5bd264fb` Fix dialogue frame padding after battle settlement
- `29990e4c` Document 0181 dialogue verification and local builds

### Day 58 — 2026-11-10 (9커밋)
- `dcaacb13` Add version 1.4.0 patch plan
- `64900078` Add pre-1.4 growth baseline measurement tools and partial results
- `46b4c574` Add v1.4 promotion drafts and four-form art pilot
- `f9be003c` Preserve exact promotion prompts and normalize text whitespace
- `017486d2` Document partial baseline measurements and restart requirements
- `63d33861` Document v1.4 promotion design and art pilot validation
- `228c23f4` Update growth patch plan with verified baseline findings
- `f18e35d9` Replace conservative promotion art with dramatic concept variants
- `fd9b7ec4` Record rejected pilot and dramatic promotion concept review

### Day 59 — 2026-11-11 (101커밋)
- `a79214bc` Redesign remaining monster promotions and add bold concept art
- `5209bdef` Document promotion redesign and concept QA handoff
- `58148590` Complete pre-1.4 campaign baseline and load policy measurements
- `0303ffb9` Record completed growth baseline and final handoff
- `4f2e4d07` Add selected promotion animation and portrait pilot
- `bc5c7b7b` Document promotion animation pilot results and production limits
- `516c00e3` Add Under Bed Shadow promotion animations and portraits
- `639c433e` Complete localized growth copy and responsive card behavior
- `d481eafc` Document completed contract promotion art batch
- `1ee2e48e` Register all promotion rules and localized presentation data
- `25faaf09` Verify all promotion branches and transient battle lifecycle boundaries
- `865fb108` Compare recorded midgame battles with staged promotion rosters
- `83f3b754` Record complete promotion coverage and targeted verification
- `b46af8b8` Document completed promotion stage and next difficulty work
- *(외 해당 일자 87개 세부 커밋 포함, 총 101건)*

### Day 60 — 2026-11-12 (3커밋)
- `a9cf67a5` Add v1.4.0 head handoff snapshot before folder move
- `435ea257` Polish all v1.4.0 runtime dialogue, unify voices, and add zh_CN parity
- `0b88dab9` Update v1.4.0 handoff with dialogue polish and UI fit verification

### Day 61 — 2026-11-13 (27커밋)
- `cb2402ce` Implement difficulty controls and isolate persistent watchtower slows
- `4121407b` Document difficulty features and DAY12 causal comparisons
- `e3306809` Tune difficulty windows and add comparable campaign measurements
- `a5dba5f3` Avoid combat focus rewards on management-only days
- `4b91f283` Check authored wave compatibility with neutral difficulty scales
- `5a3971e3` Allow redirected explorers to return before repeated diversion
- `27653f2a` Accept CanvasLayer parents when presenting difficulty clear seals
- `74e1e06c` Document difficulty campaign results and remaining stage five targets
- `9ef9b601` Check seal artwork layering independently of test order
- `06044724` Check promotion UI isolation against the configured QA root
- `6a4ce458` Hand off the day sixteen pursuit fix and targeted checks
- `633a2973` Adopt round three difficulty criteria and restore the tuning baseline
- `208bd7a7` Support neutral-by-default wave pacing for difficulty tuning
- `e6f81514` Set the first round three difficulty tuning candidate
- *(외 해당 일자 13개 세부 커밋 포함, 총 27건)*

### Day 62 — 2026-11-14 (15커밋)
- `a48ccd96` Exclude unsuccessful walls from repeated-retry targets
- `36fb0380` Repair retry walls and retain safe normal battle pacing
- `f95a5acd` Record round three mandatory passes and remaining tuning gaps
- `5b802b09` Hand off round three tuning results and remaining targets
- `f6e87c02` Increase hard-mode opening pressure for campaign measurement
- `3154b2c0` Test late hard-mode pressure without changing protected dates
- `7ceb0065` Restore validated difficulty values after unsuccessful hard-mode trials
- `a6e25e21` Document hard-mode trials and capacity-limited measurements
- `97fe25f7` Record stage five hard-mode tuning handoff
- `b4fb9fea` Close stage five at user-approved values and start closing checks
- `701e15c6` Count completed engineer sabotage actions in battle summaries
- `4bd1b740` Fix legacy save restoration and close v140 presentation checks
- `469a818b` Document v140 closing checks and user playtest handoff
- `80530483` Simplify v1.4.0 screen copy and improve reading space
- `1bebca96` Document v1.4.0 UI readability verification and review steps

### Day 63 — 2026-11-15 (3커밋)
- `17868e0e` Record v1.4.0 UI design revision plan
- `340845d0` Polish v1.4.0 UI hierarchy and action styling
- `cd180608` Document v1.4.0 UI design verification and handoff

### Day 64 — 2026-11-16 (4커밋)
- `1d841523` Fix management layout and selection emphasis for v1.4.0
- `875a8784` Document v1.4.0 management layout verification
- `90a43973` Add configurable resource pressure with neutral fallback
- `35712e46` Document resource pressure fallback and validation

### Day 65 — 2026-11-17 (2커밋)
- `9963f043` Enable hard food and facility resource pressure
- `53a5e2d8` Document hard resource pressure results and handoff

### Day 66 — 2026-11-18 (2커밋)
- `69887733` Fix difficulty selection, actor flicker, and picture-button audio
- `64e6820d` Document v1.4.0 GUI findings fixes and verification

### Day 67 — 2026-11-19 (3커밋)
- `c2fd85c3` Allow extended Godot capacity waits for hard tuning retries
- `2c9a1d72` Retune hard waves and record bounded campaign verification
- `08cf2746` Document hard flattening retry results and handoff

### Day 68 — 2026-11-23 (1커밋)
- `5673d250` Restore 0192b hard resource pressure values

### Day 69 — 2026-11-28 (2커밋)
- `28beb8ad` Implement v1.4.1 monster attachment, combat/dialogue/placement fixes, and partial optimization
- `db12cc25` Prepare v1.4.1 Steam release with UI overhaul, draggable info, and audio/placement fixes

### Day 70 — 2026-11-29 (12커밋)
- `8ce85961` Start v1.5.0 branch with master roadmap and version metadata
- `8913379d` Implement v1.5.0 Stage 1 road placement and relaxed leash
- `2fce3fdf` Implement v1.5.0 Stage 2 new traps, synergies, and trap artwork
- `c8ba3037` Implement v1.5.0 Stage 3 enemy telegraph and counter system
- `87bae105` Implement v1.5.0 Stage 4 demon powers, combat HUD, and power icons
- `d13a38be` Implement v1.5.0 Stage 5 castle promotion spending and decoration combat effects
- `878e4d77` Implement v1.5.0 Stage 6 autonomous castle wandering and chatter bubbles
- `10526815` Tune v1.5.0 Stage 7 wave pacing and record route balance experiment
- `a48fd1ed` Complete v1.5.0 Stage 8 E18 artwork, integrated QA, and patch notes
- `4aa57798` Compact battle command buttons to match speed button height
- `207b33d5` Eliminate dialogue advance delay with precomputed portrait bounds and in-place updates
- `4eee6a38` Fix button outer glow framing and tooltip sizing/chrome on PC and Mobile

### Day 71 — 2026-12-01 (3커밋)
- `db35bf32` Add clickable and touchable Castle Heart activation button to battle HUD
- `a23be88f` Implement v1.5.1 fixes, UX improvements, and runtime optimizations
- `48cca693` Polish PC/Mobile extension UI screens and bump version to v1.5.1

### Day 72 — 2026-12-05 (11커밋)
- `2e6080b2` Add v1.5.2 launch polish plan and update roadmap registry
- `62608b14` Polish and simplify v1.5.2 Stage 1 extension and gameplay UI for PC and mobile
- `b14ab689` Add v1.5.2 Stage 2 non-blocking 5-feature guides and decoration placement UI
- `5ae544dd` Tune v1.5.2 Stage 3 demon powers, traps, decorations, and hard late-game balance
- `dd5685cc` Complete v1.5.2 Stage 4 multi-cycle, save migration, and full regression QA
- `e680f609` Prepare v1.5.2 Stage 5 Steam and Google Play store assets and trilingual captures
- `837cc7e9` Release v1.5.2 (10502): version metadata, patch notes, and plan closure
- `a77cd5e3` Merge codex/v152 (v1.5.2 launch polish) into main
- `a9d9130e` Fix v1.5.3 touch dropdowns, naming tap-advance, and fixed battle HP panel
- `3b30a124` Release v1.5.3 (10503): patch notes and version handoff docs
- `1be15bd7` Merge codex/v153 (v1.5.3 UX and Android hotfix) into main

### Day 73 — 2026-12-07 (3커밋)
- `caced1cc` docs(devlog): add YouTube devlog archive, screenshots, and v1.5.0 provenance
- `06d683b0` docs(handoff): record v1.5.3 YouTube devlog archive and policy verification
- `3301b460` Merge pull request #112 from bluehige/codex/v153-devlog-archive

## 5. GitHub 병합 PR 전체 목록 (#1 ~ #112)

| PR # | 병합일 | 브랜치 | 제목 |
|---:|---|---|---|
| #1 | 2026-07-13 | `` | docs: establish repository versioning and commit policy |
| #2 | 2026-07-13 | `` | release: integrate v0.3 lineage into main |
| #3 | 2026-07-13 | `` | fix: return success from Web demo policy |
| #4 | 2026-07-13 | `` | docs: finalize v0.3 Web demo handoff |
| #5 | 2026-07-13 | `` | fix: deploy corrected tutorial Web build |
| #6 | 2026-07-13 | `` | fix: harden tutorial focus targets and web deployment |
| #7 | 2026-07-13 | `` | docs: record hardened tutorial web deployment |
| #8 | 2026-07-14 | `` | fix: align tutorial enemy click and web release |
| #9 | 2026-07-14 | `` | docs: record tutorial enemy click deployment |
| #10 | 2026-07-14 | `` | Finalize v0.3 before sequential v0.4 development |
| #11 | 2026-07-14 | `` | Record v0.3 release tag and handoff |
| #12 | 2026-07-14 | `` | feat: complete update 4 sequential development |
| #13 | 2026-07-14 | `` | release: integrate update 4 into main |
| #14 | 2026-07-14 | `` | fix: prevent decorative ui layers from blocking input |
| #15 | 2026-07-14 | `` | docs: record input layer guard merge |
| #16 | 2026-07-14 | `` | fix: release v0.2.1 input layer hotfix |
| #17 | 2026-07-14 | `` | merge: record v0.2.1 hotfix lineage |
| #18 | 2026-07-14 | `` | chore: add v0.2.2 release evidence provenance |
| #19 | 2026-07-14 | `` | merge: record v0.2.2 release lineage |
| #20 | 2026-07-14 | `` | fix: release v0.2.3 with canonical Pages evidence |
| #21 | 2026-07-14 | `` | merge: record v0.2.3 maintenance release lineage |
| #22 | 2026-07-14 | `` | docs: finalize v0.2.3 Web deployment |
| #23 | 2026-07-14 | `` | docs: finalize v0.2.3 Web deployment |
| #24 | 2026-07-15 | `` | Integrate Steam release readiness and Lyria audio |
| #25 | 2026-07-15 | `` | Record Lyria release build application |
| #26 | 2026-07-15 | `` | Record public Web and mobile playtests |
| #27 | 2026-07-15 | `` | 모바일 터치 UI와 온보딩 입력 개선 |
| #28 | 2026-07-15 | `` | 모바일 텍스트 가독성 확대 |
| #29 | 2026-07-15 | `` | 모바일 튜토리얼 터치 진행 개선 |
| #30 | 2026-07-15 | `` | 모바일 개선 공개 배포 핸드오프 갱신 |
| #31 | 2026-07-15 | `` | 모바일 전용 경량 Web PCK 빌드 추가 |
| #32 | 2026-07-15 | `` | 모바일 경량 PCK 배포 결과 기록 |
| #33 | 2026-07-15 | `` | Fix PC Web and mobile playtest performance |
| #34 | 2026-07-15 | `` | docs: record platform performance Pages deployments |
| #35 | 2026-07-16 | `` | Version 1.2 directive combat and UI fixes |
| #36 | 2026-07-16 | `` | Record version 1.2 main merge |
| #37 | 2026-07-16 | `` | Release v1.2 publicly and fix Windows tag workflow |
| #38 | 2026-07-16 | `` | Record merged v1.2 public release |
| #40 | 2026-07-20 | `` | fix: resolve v1.2 user playtest blockers |
| #41 | 2026-07-20 | `` | release: publish v1.2.1 |
| #42 | 2026-07-20 | `` | ci: harden tagged Windows LFS build |
| #43 | 2026-07-20 | `` | docs: finalize v1.2.1 public release record |
| #44 | 2026-07-20 | `` | docs: define v2 core rebuild contract |
| #45 | 2026-07-20 | `` | feat: add v2 decision data contracts |
| #46 | 2026-07-20 | `` | feat: rebuild v2 HUD information architecture |
| #47 | 2026-07-20 | `` | feat: add direct v2 placement workflow |
| #48 | 2026-07-20 | `` | feat: add strategic weighted routing |
| #49 | 2026-07-20 | `` | Phase 5: rework strategic facilities |
| #50 | 2026-07-20 | `` | Phase 6: connect monster role growth |
| #51 | 2026-07-20 | `` | Phase 7: add tactical command loop |
| #52 | 2026-07-20 | `` | v2 Phase 8: rebuild DAY 1-5 encounters |
| #53 | 2026-07-20 | `` | v2 Phase 9: redesign difficulty and economy |
| #54 | 2026-07-20 | `` | Phase 10: onboarding, retry, and isolated v2 save |
| #56 | 2026-07-21 | `` | v2.0: 직관형 침략로·배치 보드 UX |
| #57 | 2026-07-21 | `` | Record Phase 11 public Web deployment |
| #58 | 2026-07-22 | `` | feat(v20): Phase 11R 비주얼 커맨드 보드 재설계 |
| #59 | 2026-07-22 | `` | docs(v20): record phase 11r public deployment |
| #60 | 2026-07-22 | `` | docs(v20): record phase 11r policy pass |
| #61 | 2026-07-22 | `` | feat(v20): rebuild fixed castle route strategy UI |
| #62 | 2026-07-22 | `` | docs(v20): record Phase 11S public deployment |
| #63 | 2026-07-22 | `` | fix: make v2.0 staged defense readable |
| #64 | 2026-07-22 | `` | docs: record phase 11t public deployment |
| #66 | 2026-07-22 | `` | docs: DAY 1~5 검증 제품 계약 고정 |
| #67 | 2026-07-22 | `` | feat(v20): unify DAY 1-5 spatial model |
| #68 | 2026-07-23 | `` | DAY 1~5 진행을 다섯 상태와 동일 snapshot 재도전으로 고정 |
| #69 | 2026-07-23 | `` | feat(v20): connect placement to physical combat evidence |
| #70 | 2026-07-23 | `` | docs(v20): lock PR4 DAY 1-5 balance candidate contract |
| #71 | 2026-07-23 | `` | feat(v20): establish DAY 1-5 balance candidates |
| #72 | 2026-07-23 | `` | docs(v20): define acceptance test kit contract |
| #73 | 2026-07-27 | `` | docs: v2.0 최종 UI·출시 이식 게이트 고정 |
| #74 | 2026-07-27 | `` | feat(v20): U1 공통 UI·타이틀·침입 브리핑 단순화 |
| #75 | 2026-07-27 | `` | feat(v20): finalize placement UI |
| #76 | 2026-07-27 | `` | U3: finalize v2.0 combat HUD |
| #77 | 2026-07-27 | `` | U4: 결과 화면을 원인·다음 행동 중심으로 재설계 |
| #78 | 2026-07-27 | `` | U5: freeze v2.0 final UI acceptance candidate |
| #79 | 2026-07-28 | `` | docs: add repository-scoped 마왕성 UI·UX skill |
| #80 | 2026-08-05 | `` | release(v1.2.2): integrate validated patch candidate |
| #81 | 2026-08-05 | `` | fix(ci): allow v1.2.2 release branch policy |
| #82 | 2026-08-05 | `` | release: publish v1.2.2 |
| #83 | 2026-08-05 | `` | docs(v1.2.2): close final release review |
| #84 | 2026-08-05 | `` | fix(release): v1.2.3 검증 증빙 정규화 |
| #85 | 2026-08-05 | `` | release: v1.2.3 provenance patch |
| #86 | 2026-08-05 | `` | docs(handoff): v1.2.3 출시 완료 기록 |
| #87 | 2026-08-10 | `` | fix(v1.2.3): overwrite buggy release with input and visibility fixes |
| #88 | 2026-08-10 | `` | release(v1.2.5): complete graphics, story, retry and UI polish |
| #89 | 2026-08-10 | `` | Align v1.2.5 release verification gates |
| #90 | 2026-08-10 | `` | Document v1.2.5 public release completion |
| #91 | 2026-08-20 | `` | release: v1.2.6 on Godot 4.6.3 |
| #92 | 2026-08-20 | `` | docs: close v1.2.6 release |
| #93 | 2026-09-13 | `` | release: v1.2.7 UIUX improvements and Windows Steam build |
| #94 | 2026-09-13 | `` | docs: record v1.2.7 Steam build and main source verification |
| #95 | 2026-09-13 | `` | docs: record v1.2.7 release publication and verified assets |
| #96 | 2026-09-14 | `` | chore(steam): record v1.2.7 app configuration and uploaded build |
| #97 | 2026-09-14 | `` | v1.2.7 Steam 상점 소개·홍보 자료와 게시 상태 반영 |
| #98 | 2026-09-14 | `` | 영어 홍보 그림과 실제 언어·STOVE 등급 증빙 정리 |
| #99 | 2026-09-14 | `` | docs: record Steam store updates and Korean rating inquiry |
| #100 | 2026-09-20 | `` | v1.2.8 한국어·영어 지원 및 Steam 배포 준비 |
| #101 | 2026-09-20 | `` | docs: 1.2.8 Steam 업로드·상점 반영 결과 기록 |
| #102 | 2026-09-20 | `` | docs: 1.2.8 Steam 한영 상점 이미지 구성 완료 |
| #103 | 2026-09-20 | `` | docs: 한국 등급 등록 확인과 Steam Cloud 구성 기록 |
| #104 | 2026-09-22 | `` | Fix Steam first-play placement and Defense blocking (1.2.9) |
| #105 | 2026-09-22 | `` | docs: record v1.2.9 Steam default and review submission |
| #106 | 2026-09-24 | `` | docs: 상점 승인 및 Coming Soon 공개 결과 기록 |
| #107 | 2026-09-29 | `` | docs: Valve 빌드 승인과 선택 권고 처리 기록 |
| #108 | 2026-10-07 | `` | Add Simplified Chinese localization for v1.2.10 Steam update |
| #109 | 2026-10-07 | `` | Record v1.2.10 package and pending Steam file selection |
| #110 | 2026-10-20 | `` | Release v1.3.0 |
| #111 | 2026-10-20 | `` | Restore v1.3.0 provenance for PR #110 |
| #112 | 2026-12-07 | `codex/v153-devlog-sync` | Sync v1.5.3 and add YouTube devlog archive |
