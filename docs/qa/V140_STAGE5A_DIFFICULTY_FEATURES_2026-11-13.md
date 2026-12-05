# 0190a / 1.4.0 난이도 기능·DAY12 원인 분리

## 범위와 시작 상태
- `worktrees/v140`, `codex/v140`, 시작 clean `0b88dab997d0bedf93f0c3fef374bfd37a9de192`. 0189b 뒤 헤드의 대사/중국어/글자 크기 수정 보존.
- main `9201b526`, origin/main `d0e9436f`의 승인된 차이 유지. 원격 최신성 미조회, fetch/push/태그/main 변경·merge/rebase 없음.
- 계획서 D·4절, CURRENT, 0189b 인계, 0182 기준선을 읽고 기존 축/결산/설정/재도전/저장 함수를 연결했다. D5·3난이도 튜닝·9캠페인·전체 회귀/전체 플레이·GUI/캡처/새 그림/효과음은 실행하지 않았다.

## 데이터로 켜고 끄는 기능
| 축 | 이번 동작·시작값 | 조정 위치 |
|---|---|---|
| 어려움 정예 | DAY6부터 3일 간격, 기존 일반 적 1기 추가, 그날 배율 위 HP×1.25/공격×1.15, 2초 뒤 출현 | `levels.hard.combat_rules.extra_elite` |
| 어려움 절도 | 기존 100→125금화(보유량 한도) | `thief_theft.enabled/multiplier` |
| 어려움 공병 | 기존 10→12.5초 | `engineer_disable.enabled/duration_multiplier` |
| 쉬움 재도전 | 당일 실패 후 재도전마다 HP/공격×0.95, 원래 쉬움 배율의 85%까지 | `levels.easy.defeat.retry_weakening` |
| 비교/낮추기/재도전 편의/인장 | 각각 독립 기능 스위치 | `features` |
- 정예는 보스·주요 인물·도둑·공병을 복제하지 않고 DAY29 빈 웨이브도 유지한다. 기본 경험치 총량은 증가시키지 않는다. 정예 표식은 전투 한정이며 기존 정예 우선 스킬에도 전달한다.
- 계획서는 정예 DAY6부터 1기 외에 간격·강화량·절도/무력화 증가·약화 폭을 숫자로 정하지 않았다. 위 값은 보수적인 최초 구현 가정이며 합격 기준에 맞춘 튜닝 결과가 아니다. 날짜별 HP/공격·성장·수입의 기존 출발값은 그대로다.
- D3 한·영·중 비교는 실제 날짜 구간/배율 데이터를 읽는다. 관리 배지, 스크롤 비교표, 추천 문구를 연결했다. 기존 짧은 난이도 설명은 수정하지 않았다.
- D4 전투 사이 관리/몬스터 화면에서 연 설정과 패배 화면에서 낮춘다. 올리기 금지·취소 가능한 확인·불가역 경고·자동 저장 실패 시 롤백. 기존 자원에 새 게임 보너스를 재지급하지 않는다. 어려움→쉬움 직접 낮추기도 허용한다.
- 새 선택 필드는 `game_state.difficulty_retry_state={}`와 프로필 `difficulty_seals=[]`; 낮춘 기록은 기존 선택 필드 사용. 필드 없는 옛 저장은 중립 기본값. 저장 버전 변경 없음. 인장은 꾸밈이며 Steam 업적 변경 없음.
- D6 실제 왕좌 HP 손실 상위3종·첫 아군 쓰러짐 시각·왕좌 도달/도주 적 종류만 기록한다. 과거 기록을 추정하지 않는다. 같은 배치/편집 재도전 모두 배치를 보존하고, DAY1 안내·DAY30 결전 진입·영입/전투 전 대사·등장 연출을 건너뛴다. 전투 스킬 동작은 생략하지 않는다.

## DAY12 측정 방식부터 분리
- 원기록 `tmp/v140_baseline/normal_130401/days.json` SHA256 `c181aa687c6f7baed534584b3296e6559195ff1c274b664615d0e644b760bf87`. 자연 진행 기록 DAY12 111.00초는 2220스텝×3/60초로 단위 오류가 아니다.
- 같은 파일의 진입 로스터/레벨/기존 슬라임 승급/배치/건물/자원/왕좌/실제9적 웨이브를 고정하고 동일 봇·60Hz·속도3·재시드142401로 비교. 신규 승급 OFF. 기록 원래의 RNG 스트림·모든 원정 모디파이어/진행 플래그는 없으므로 원본 자연 진행과 완전히 같은 실험이 아니다.
- `git archive`로 각 커밋의 제품 코드/데이터를 `tmp/v140_stage5a/snapshots`에 복원했다. refs/worktree를 바꾸지 않았다. 역사 코드에 동일한 관측 훅만 추가하고 제품 규칙은 그대로 실행했다. 현재 미술 생략 봇과 역사 봇의 전투 루프/이동/타겟팅은 동일하며, 훅은 첫 틱 전에 기록 웨이브를 주입한다.

| 고정 진입 코드 | 의미 | 왕좌 HP | 전투 초 |
|---|---|---:|---:|
| `29990e4c` | 1.3.3 같은 봇·고정 진입 |1200|126.65|
| `67f4c389` | A1 직전 |1200|126.65|
| `05bd60df` | A1 역할 성장 도입 |1200|298.80|
| `e4735b74` / `b5dd215b` | Stage1 / Stage2A |1200|298.80|
| `ae48f9d0` / `f1d264c5` / `fc00148d` / `36908f2b` | Stage3 / C6 / C2 / C3 직전 |1200|295.80|
| `801e24ef` | C3 망루 둔화·피해/결계 효과 연결 |1200|344.75|
| `0eab68a9` / `06153fdb` / `83f3b754` | Stage4 / 4.5A / 4.5B |1200|344.75|
| 현재 수정 뒤 | 망루와 시간제 둔화 수명 분리 |1200|435.85|

### 원인과 대조 실험
1. **측정 문맥**: 111.00→126.65(+15.65초)는 같은 1.3.3에서도 발생한다. 원기록/독립 진입의 RNG·누락 문맥 차이를 제품 변화로 계산하지 않는다.
2. **A1 의도된 성장 변화**: 최초 증가 커밋은 정확히 `05bd60df1e02`. 같은 커밋에서 성장 카탈로그만 메모리에서 옛 +20HP/+3공격/+1방어/스킬0으로 돌리면 **298.80→126.65초로 정확히 복귀**한다. 이 진단 값은 파일에 저장하지 않았다. 역할 수치 조정은 0190b에 남긴다.

| DAY12 진입 몬스터 | 레벨 | HP 전→후 | 공격 전→후 | 방어 전→후 |
|---|---:|---:|---:|---:|
| 슬라임 |6|404→445|24→19|18→23|
| 고블린 |6|240→210|31→36|9→9|
| 꼬깃 |5|205→197|20→16|7→7|
| 느릿 |4|270→288|15→12|12→15|
| 퐁당 |4|210→204|20→17|8→8|

진입8명의 표면 공격 합은180→180, 체력 합1887→1842, 방어 합72→80이다. 공격의 역할별 배분·생존·지원 스킬 배율이 달라지는 변화이며, 전체 공격 합 감소만으로 설명되는 결과는 아니다.

3. **C3 효과 민감도와 실제 결함**: `801e24ef07b0`에서 망루 둔화만 메모리에서0으로 두면 **344.75→101.00초**(망루 피해/결계는 그대로). ON에서는 앞줄3마리 쓰러짐·포포 피해3476/5처치·함정20회, OFF는 앞줄 생존·포포 피해1082/1처치·함정53회다. 10% 이속에 정비례하는 변화가 아니라 교전/전열 붕괴가 바뀌는 임계치 민감도다.
4. 기존 `apply_slow()`는 긴 수명과 강한 강도를 한 쌍에 저장한다. 망루가 매 틱 약한 0.9배를 재적용하면서 스킬/함정의 강한 0.55/0.6배까지 무기한 연장했다. **망루는 지속 환경 배율, 스킬은 독립 시간제 상태로 분리**하고 이속에서 가장 강한 하나를 선택하도록 고쳤다. 직접 검사로 3초 뒤 강한 둔화 소멸→망루 배율만 유지→범위 밖 정상, 비활성 망루의 비간섭을 확인했다.
5. 수정 뒤는 **435.85초(+91.10초)**·9적 전부 처치·왕좌1200·함정59회·아군4마리 쓰러짐이다. 따라서 수명 버그는 존재하고 수정했지만 **344.75초의 단일 원인이라고 주장하지 않는다**. 정상 둔화의 교전/이동 민감도와 A1 성장 영향은 남아 있다. 신규 승급/속도 도구 차이가 원인이라는 증거는 없다. 배치 Dictionary 순서만 원기록 순서로 되돌린 대조도 수정 전344.75초였다.

## 검증 결과
모든 실행은 `python tools/run_v140_stage1.py <Scene>` 방식으로 격리 APPDATA·headless·단일 소유 프로세스를 사용했다. 사용자 실제 저장은 읽지 않는다. 0189c의 명시된 두 프로필만 tmp에 복사해 이어하기하고 원본 바이트는 보존했다.

| 검사 | 검사 수 | 결과 |
|---|---:|---|
| V140Stage5ATest |637| PASS: 새 축 실제 동작·ON/OFF·낮추기 취소/확인·저장/재로드·두 GUI 저장·DAY1/30 실제 재도전 버튼·첫 엔딩·둔화 수명·언어/글자/해상도 |
| V140Stage1Test |556| PASS |
| V140Stage2ATest |325| PASS |
| V140Stage2BTest |1208| PASS |
| V140Stage3Test |1387| PASS |
| V140Stage4Test |693| PASS |
| V140Stage45ATest |805| PASS |
| V140Stage45BTest |938| PASS |
| V140PromotionLegacyUITest |34| PASS |
| V125FailedBattleProgressRollbackTest |8(소스의 고정 호출 수)| PASS·자체 합계 출력 없음 |
| V122SaveProgressionTest |합계 미출력| PASS·고의 손상 JSON 진단3개만 예상 출력 |
| V122StoryRuntimeIntegrationTest |58| PASS·종료 진단0 |
| V131DifficultyAchievements |2682| PASS·쉬움/보통/어려움 각각894 |
| V130RStep4BattleTest |385| PASS |
| V131DifficultyTest |777| 769 PASS·기존 EN 단일행4/가로폭4 실패 동일·새 실패0 |
| 고정 DAY12 probe |시점별11| PASS·9적 처치·왕좌1200·timeout 없음 |

- 비교표·패배 안내·하향 확인창은 한/영/중×1280×720/1920×1080×글자1.0/1.15/1.3의 실제 컨트롤 크기/표시 행/버튼 폭을 headless로 검사한다. 실제 GUI 외관을 보았다는 뜻은 아니다.
- 개발 중 새 패배 안내가 기존 유대 효과 카드를 가린 Stage3 회귀를 잡아 같은 스크롤 안에 기존 성장/유대/시설 카드와 함께 표시하도록 고쳤다. 컨테이너 안 패배 원인 라벨은 글자 크기에 따라 최소 높이가 늘어난다.
- 반복 대화 생략은 준비 트리거에만 적용한다. 같은 날 재도전한 뒤 처음 승리해 보는 DAY30 엔딩은 실제 이야기 트리거로 여는 검사로 보호한다.
- 기존 이야기 연결 검사는 헤드의 `435ea257` 대사 개정 전 문구를 찾고 있었다. 제품 대사는 그대로 두고 DAY4 선택 동료의 고정 cue ID4개 포함/미선택 ID2개 제외를 검증하도록 갱신했다. 트리에 붙이지 않은 bare-script 시험용 StartFlow 노드도 명시적으로 해제했다. 이것은 기존 EN 단일행 가정8건과 별개다.
- 글자 크기 갱신에서 닫힌 라벨의 지연 콜백과 가로 늘림 앵커 크기 경합도 수정했다. 오류/경고를 숨기는 필터는 추가하지 않았다. 저장 손상 복구 검사의 기존 예상 JSON 진단만 기존 runner 예외를 유지한다.
- PC Godot 관측 최대3, 소유 최대1·각 종료0. 다른 프로젝트 프로세스 조작0. Python 두 도구 py_compile·난이도 JSON UTF-8/3언어 키·`git diff --check` 확인.

### 원인 분리 재현 명령
```powershell
python tools/run_v140_stage1.py V140Stage5ATest gui_profiles=true
python tools/run_v140_stage1.py V140Stage5ADay12Historical snapshot=29990e4c
python tools/run_v140_stage1.py V140Stage5ADay12Historical snapshot=05bd60df
python tools/run_v140_stage1.py V140Stage5ADay12Historical snapshot=05bd60df legacy_growth=true
python tools/run_v140_stage1.py V140Stage5ADay12Historical snapshot=801e24ef
python tools/run_v140_stage1.py V140Stage5ADay12Historical snapshot=801e24ef watch_slow=false
python tools/run_v140_stage1.py V140Stage5ADay12Probe
```
- 역사 씬은 runner가 tmp에 생성하므로 제품 테스트 씬을 옛 브랜치에 추가하지 않는다. 입력 원자료가 있는 이 작업트리에서 재현한다. 원자료·시점별 제품 스냅샷·stdout/stderr·기능 검사 JSON은 모두 `tmp/v140_stage5a/` 및 `tmp/v140_stage1/` 아래이며 커밋하지 않는다.

## 변경 파일
- `data/difficulty.json`: 축 시작값/기능 스위치/한·영·중 문구.
- `scripts/systems/Difficulty.gd`, `scripts/systems/DifficultyBattleReport.gd`: 데이터 읽기/날짜/비교 모델/실측 패배 원인.
- `scripts/core/GameState.gd`, `scripts/core/CampaignSaveStore.gd`, `scripts/systems/legacy/NewCycleService.gd`: 하향 이력/당일 재도전/선택 저장 필드/꾸밈 인장.
- `scripts/combat/WaveManager.gd`, `scripts/combat/V140PromotionCombat.gd`, `scripts/combat/V140ContractPromotionCombat.gd`: 추가 정예/정예 우선 스킬 연계.
- `scripts/game/ApprovedBattleController.gd`, `scripts/game/CombatSceneController.gd`, `scripts/game/GameRoot.gd`, `scripts/units/Unit.gd`: 두 전투 경로의 축/원인/재도전·저장/엔딩/둔화 수명 수정.
- `scripts/map_builder/ApprovedPlacementView.gd`, `scripts/story/V130RStoryRuntime.gd`: 배지/재도전 준비 생략.
- `scripts/ui/DifficultyFeaturesUI.gd`, `scripts/ui/StartFlow.gd`, `scripts/ui/SettingsWorkspaceUI.gd`, `scripts/ui/ResultWorkspaceUI.gd`, `scripts/ui/TitleWorkspaceUI.gd`, `scripts/ui/FontReadability.gd`: 비교/확인/패배 안내/인장/글자 경계.
- `tools/run_v140_stage1.py`, `tools/prepare_v140_day12_snapshot.py`: 격리·실행 직전 프로세스 수 재확인/원본 프로필 보호 복사/역사 코드 복원.
- `tools/tests/V140Stage1Test.gd`, `tools/tests/V140Stage4Test.gd`: 켠 축과 지속 둔화 의미에 맞춘 기존 기대값 갱신.
- `tools/tests/V122StoryRuntimeIntegrationTest.gd`: 문구 개정에 독립적인 선택 반응 검사/시험용 노드 해제.
- `tools/tests/V140Stage45BBattleProbe.gd`, `tools/tests/V140Stage5ADay12Probe.gd`, `tools/tests/V140Stage5ADay12Probe.tscn`: 동일 기록 DAY12 비교 진입점.
- `tools/tests/V140Stage5ATest.gd`, `tools/tests/V140Stage5ATest.tscn`: 직접 기능/흐름/저장/레이아웃/회귀 검사.
- 본 QA, `docs/handoff/V140_STAGE5A_DIFFICULTY_FEATURES_2026-11-13.md`, `docs/handoff/CURRENT.md`.
