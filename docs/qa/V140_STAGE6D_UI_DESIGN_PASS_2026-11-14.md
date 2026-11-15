# 0191d / 1.4.0 UI 디자인 정리

## 범위와 변경
- 시작 `1bebca960a786d5dec7a64fdfb4ba0bcc6f59349`, 브랜치 `codex/v140`. [디자인 계획](../design/plans/V140_UI_DESIGN_REVISION_PLAN_2026-11-14.md).
- 0191c의 짧은 문구·24 안쪽 여백을 유지하고, 큰 이름·숫자와 차분한 본문/보조의 차이를 만든다.
- 새 그림/효과음, 전투·성장·유대·시설·난이도 규칙/수치, 저장 형식, 봇 변경 없음. `difficulty.json`은 문구까지 전체 바이트 동일.

|화면|전|후|
|---|---|---|
|승급 장면|네모 빛·배경 글자 비침·그림과 겹친 이름|방사형 그라디언트·불투명 가림막·그림 아래 큰 이름·조용한 건너뛰기|
|몬스터 틀|비슷한 글자 크기·빈 알약 장식·떠 있는 배치 정보|이름/역할/Lv/유대/배치 머리 카드·선택 목록만 강조·특성 ◇|
|탭|같은 칼·얼굴·붓을 여러 의미로 재사용|훈련=경험치, 스킬=전술, 추억=책, 전적=기록. 특성/승급/합동기/돌봄은 글자|
|개인 전적|동일 크기의 이름·값 나열|작은 이름표와 오른쪽 큰 숫자2열·최고 기록 별도 카드|
|돌보기|큰 세로 버튼3개|같은 높이의 가로3카드·남은 횟수 ●○·현재/다음 효과|
|특성|카드 클릭 즉시 확정|좌우 대칭 선택 미리보기·고른 테두리·하단 확정 주 버튼|
|승급 선택|작은 이름·선택/확정의 위계 약함|큰 분기 이름·선택 테두리·조건은 버튼 위·확정만 강조|
|추억 목록|열림/잠김이 비슷한 글자|잠긴 항목 자물쇠·흐린 보조, 열린 항목 선택 테두리|
|결산 틀|성공/실패·다음 DAY가 주변과 비슷함|DAY+큰 금색/붉은 제목·다음 DAY 주 버튼·하단3칸 높이/아래선 일치|
|보상|전부+0도 동일한 보상 칸|획득 없음 한 줄·실제 보상은 아이콘과 큰 숫자|
|LEVEL UP·유대|기록 줄 중심|작은 초상·큰 이름/Lv·초록 상승값·EXP를 동료 카드로 묶음|
|성장 돌아보기|문장 속 수치|작은 이름표+큰 값의3통계 카드|
|패배·낮추기|맨 버튼·일반 확인색|보라 유리 보조 버튼·확정 경고색·유지하기 기본 포커스|
|난이도 선택|선택 글자색 위주|3카드·선택 금테/밝기/1.025배·시작만 주 버튼|
|관리1.4.0 요소|반투명 맨 버튼/떠 있는 정보|돌·금테 버튼·특성 수 배지·난이도 칩·수입 받침 판|
|시설 상세|제목/효과/비용이 비슷함|큰 제목/비용·초록 비교·부족 비용 붉게·하단 확인 고정|
|연계 안내|한 문장에 모두 나열|경로/인원 보조+강조된 연계 이름 칩|
|추억 대사|화자/본문/페이지가 비슷함|큰 화자·본문·추억/페이지 보조. 일반 옛 대화는 제외|

## 공용 값
|역할|기준 크기|표현|대표 쓰임|
|---|---:|---|---|
|title|64|굵게·금색, 실패 붉게|결산/난이도/승급 이름|
|key|42|굵게|몬스터 이름/Lv·보상·전적 값·비용|
|section|34|굵게·금색|카드/돌보기/패배 원인 제목|
|body|28|보통·흰색|설명·능력치·버튼|
|support|22|보통·흐린 보라회색|이름표·조건·단위|

- 위치: `UIKitTokens.DESIGN_FONTS`와 `UIKit.design_text/design_screen`, 명시적 `design_font_role`.
- 이웃 비율: 64/42=1.52, 42/34=1.24, 34/28=1.21, 28/22=1.27. 설정 배율/터치 배율은 기존 `UISettings.scaled_font_size` 그대로다.
- 기존 `FontReadability.BODY=26`, `SUPPORT=22`는 불변. 보조는 기존22 경로를 명시적으로 사용한다. 중국어 강조는 번들 글꼴의 FontVariation 굵기만 적용한다.
- 공용 금색 `#edc981`, 본문 `#f4eadc`, 보조 `#b7a9c5`, 상승 `#85d6a0`, 하락 `#ed8b9e`; 안쪽24·묶음 간격24·반경16.
- 유리/돌·금테/장식 금테 재질 유지. 주 버튼 채움, 선택 카드 테두리, 포커스3px, 누름/비활성을 구분한다.
- 승급 장면은 건너뛰기를 보조로 유지하므로 주 버튼0개인 명시적 예외. 나머지 조작 화면은1개다.

## 화면별 글자 단계 분포
- 한국어·보통·PC의 실제 표시 트리 기준이며 스크롤 내용도 포함한다. 결산 알림은 같은 결산 틀, 관리 요소는 수정된 chrome을 센다. 옛 타이틀/설정/전투 전체로 범위를 넓히지 않았다.
|화면(한국어·보통·PC)|제목64|핵심42|묶음34|본문28|보조22|주 버튼|
|---|---:|---:|---:|---:|---:|---:|
|result_levels|1|7|2|95|8|1|
|result_trait_notice|1|7|2|95|8|1|
|result_bond|1|9|2|98|10|1|
|growth_review_20|1|9|2|104|10|1|
|traits_slime|0|36|0|23|29|1|
|promotion_choice_bridge_troll_queue_plank|0|13|1|21|10|1|
|promotion_scene_bridge_troll_queue_plank|1|0|0|1|1|0|
|care_armored_beetle|0|10|1|17|10|1|
|memory_armored_beetle|0|10|2|19|12|1|
|personal_records|0|37|2|18|35|1|
|memory_dialogue|0|1|0|5|1|1|
|difficulty_badge|0|1|0|5|3|1|
|difficulty_compare|1|3|0|8|1|1|
|difficulty_lower|0|1|1|3|0|1|
|defeat_retry|1|3|2|58|4|1|
|facility_barracks_1|0|3|0|5|1|1|
|facility_synergy_hospital|0|1|1|5|4|1|
|facility_synergy_watch_trap|0|1|1|5|4|1|
|facility_synergy_decoy_spike|0|1|1|5|4|1|

## 검증 방법과 발견한 문제
- 요청일2026-11-14, 최종 검증2026-11-15 KST. 원자료는 ignored `tmp/v140_stage6d/`만 사용한다.
- 첫 전체27조합에서 모바일3건(승급 능력치 버튼1, 아주 큰 영문 패배 제목의 여백/잘림2)을 발견했다. 버튼은 상단 요약 행, 제목 칸은 실제 글꼴 폭으로 넓혀 수정했다.
- 앞선 짧은 탐침에서 중국어 큰 글자의 자원 띠/훈련 하단 고정 높이를 보완했다. 최종 화면 검증 중 제품 UI 소스 해시를 고정했다.
- 마우스/키보드 상태뿐 아니라 Tab/Enter, 패드 방향/A, A를 누른 채 포커스 이동, 특성 카드/돌봄 탭 터치 좌표를 검사한다. 선택 미리보기는 저장된 특성·금화를 바꾸지 않는지도 확인한다.
- 터치는 화면 입력과 기존 마우스 에뮬레이션을 통한 GUI hit-test다. 실제 Android 기기/물리 패드 설치 검증으로 표현하지 않는다.
- 기본27조합에 입력 검사9개씩, 총243개를 포함한다. 글자 역할/정확한 배율/최소3단계/주 버튼 수/포커스 테두리/동일 높이·아래선/탭 아이콘 중복도 실제 생성 화면에서 검사한다.
- 시설 창은 창 내부만 세지 않고 관리 화면 전체에서 주 버튼이 하나인지 검사한다. 닫으면 관리 주 행동을 복원한다.

- 회귀 Stage2A에서 새 미리보기 검사가 생략 가능한 `selected_traits`를 직접 읽는 테스트 오류를 발견했다. `.get(...,[])`로 고쳤고328검사 PASS. 제품 UI 소스는 바꾸지 않았다.
- 전적을 2열로 바꾼 뒤 Stage3의 옛 합쳐진 문장 검사를 이름표·실제 값·오른쪽 정렬 검사로 갱신했다. 누적/저장 검사는 그대로다.
- 마지막 별명 탐침에서 6글자 한국어 별명이 모바일 아주 큰 글자에서 잘리는 것을 발견했다. 이름의 가장 긴 단어 폭+여백으로 머리 카드 너비를 계산한다. 별명 길이/입력/저장 규칙은 불변이다. 짧은 재검사18개 PASS 후, 한·영·중 6글자 표본×4탭을 보충27조합에 넣고 전체 기본27조합과 영향받는 회귀4씬을 재실행하여 모두 통과했다.

## 최종 검증 결과
- **TARGETED_PASS**: 기본/보충/시설 각27조합, 총5,481화면 상태·1,015,862검사 실패0. 기본784,295 / 보충206,795 / 시설24,772.
- `MAWANG_QA_OUTPUT=tmp/v140_stage6d` 아래에서 `python tools/run_v140_stage6.py ui-matrix`, `ui-supplement`, `ui-facilities` 실행. PC1280×720·1920×1080·Android대표2340×1080 × 한/영/중 × 1.0/1.15/1.3.
- 승급32형태의 선택/장면, 종별 긴 돌보기 반응도 실제 화면으로 검사한다. 19장 캡처만 검사한 결과가 아니다.
- 아래 표는 통과한 최종 자료만 합산했다. 폐기한 탐침/실패/재실행 횟수를 합격 검사 수에 더하지 않았다.

|해상도|언어|글자 배율|검사 수|화면 상태|실패|
|---|---|---:|---:|---:|---:|
|pc720|ko|1.0|37,725|203|0|
|pc720|ko|1.15|37,624|203|0|
|pc720|ko|1.3|37,824|203|0|
|pc720|en|1.0|37,680|203|0|
|pc720|en|1.15|38,132|203|0|
|pc720|en|1.3|38,338|203|0|
|pc720|zh_CN|1.0|36,797|203|0|
|pc720|zh_CN|1.15|36,706|203|0|
|pc720|zh_CN|1.3|36,989|203|0|
|pc1080|ko|1.0|37,725|203|0|
|pc1080|ko|1.15|37,624|203|0|
|pc1080|ko|1.3|37,824|203|0|
|pc1080|en|1.0|37,680|203|0|
|pc1080|en|1.15|38,132|203|0|
|pc1080|en|1.3|38,338|203|0|
|pc1080|zh_CN|1.0|36,797|203|0|
|pc1080|zh_CN|1.15|36,706|203|0|
|pc1080|zh_CN|1.3|36,989|203|0|
|android|ko|1.0|37,773|203|0|
|android|ko|1.15|37,686|203|0|
|android|ko|1.3|38,258|203|0|
|android|en|1.0|37,988|203|0|
|android|en|1.15|38,565|203|0|
|android|en|1.3|38,880|203|0|
|android|zh_CN|1.0|36,850|203|0|
|android|zh_CN|1.15|36,852|203|0|
|android|zh_CN|1.3|37,380|203|0|

|검사 씬|검사 수|결과|
|---|---:|---|
|V140Stage5ATest|730|PASS|
|V140Stage1Test|637|PASS|
|V140Stage2ATest|328|PASS|
|V140Stage2BTest|1235|PASS|
|V140Stage3Test|1352|PASS|
|V140Stage4Test|693|PASS|
|V140Stage45ATest|805|PASS|
|V140Stage45BTest|938|PASS|
|V140PromotionLegacyUITest|34|PASS|
|V140Stage5BTest|96|PASS|
|V140Stage5DTest|12|PASS|
|V140Stage5ETest|553|PASS|
|V122StoryRuntimeIntegrationTest|58|PASS|
|V131DifficultyAchievements|2682|PASS|
|V130RStep4BattleTest|385|PASS|
|V125FailedBattleProgressRollbackTest|개수 미출력|PASS|
|V122SaveProgressionTest|개수 미출력|PASS|
|V131DifficultyTest|987|PASS|
|V140Stage6CounterTest|15|PASS|

### 회귀·저장 호환
- `V140PromotionImport`2회 후 위19씬을 `python tools/run_v140_stage1.py <Scene>` 방식으로 실행. Stage5A는 `gui_profiles=true seal_last=true`로 인장과0189c 두 프로필까지 확인했다.
- 마지막 이름 폭 변경 후 기본/보충27조합, 영향받는 Stage2A·2B·3·PromotionLegacyUI 및 모든 캡처를 재실행했다. 시설·전투·데이터/저장 경로는 그 뒤 변경하지 않았다.
- 난이도987검사 실패0: 0191c에서 해결된 영문8건도 재발0. 이번에는 난이도 문구도 바꾸지 않았다.
- Import 첫 실행의 누락UID 캐시 복구 경고 외 두 번째 stderr0, 원본 UID/import 메타데이터 복원 동일 확인. 저장 손상 입력3개의 의도된JSON오류는 기존 SaveProgression의 예상 출력이며 새 오류0.

|검사|조건|결과|
|---|---|---|
|`legacy-fixtures`|실제1.3.3 `29990e4c` 저장 작성기|17 PASS|
|`save`|1회차 초반·DAY12·2회차 이어하기→하루→저장→재로드|768 PASS|
|Stage5A 프로필|0189c DAY12/2회차DAY16 복사본 이어하기|730검사에 포함·PASS|
|원본 보존|임시1.3.3 제품752파일 해시 재확인|동일|
|정적 확인|Python 문법·`git diff --check`|PASS|

### 캡처·직접 확인
- 한국어 보통 글자 PC19장+Android19장, 영어·중국어 난이도/특성/결산 각 기기3장씩12장. 총50장과 전후 비교38장·한눈에 보기2장 생성. 최종6캡처 실행 모두 stderr0.
- [PC 한눈에 보기](../../tmp/v140_stage6d/shots/PC_OVERVIEW.png), [Android 한눈에 보기](../../tmp/v140_stage6d/shots/ANDROID_OVERVIEW.png), [PC 전후 비교](../../tmp/v140_stage6d/compare/shots_pc/), [Android 전후 비교](../../tmp/v140_stage6d/compare/shots_android/).
- 두 한눈에 보기로19화면씩 훑고 주요 한국어 원본·전후 비교, 영/중12원본을 직접 열어 확인했다. 이름/숫자와 설명의 크기 차이, 선택 테두리와 주 버튼 채움, 승급의 둥근 빛·가림막, 시설 비용·확인을 확인했다.
- 직접 확인하며 자원 띠·관리 칩 겹침, 승급 이름 간격, 결산 비용/EXP, 하단 높이·긴 제목, 긴 별명을 한 번 더 다듬었다. 새 그림 제안 없음, 판단이 갈리는 취향 대안 캡처0곳.
- 한국어 결산 캡처는 성장 확인/적용이 끝난 fixture로 다음DAY 활성 상태를 보여 준다. 0191c 전 이미지 및 영/중 추가 결산은 미확인 상태이므로 버튼 상태까지 같은 입력이라고 주장하지 않는다. 실제 진행 가능 여부는 별도 흐름 회귀로 확인했다.
- 앞선 중국어 추가 캡처1회에서 종료 객체 정리 경고가 있었다(exit0·검사 실패0). 0191c에도 기록된 유형이다. 이번에 원인을 특정/수정했다고 주장하지 않는다. verbose PC/Android 재현2회와 최종6캡처 실행은 모두 stderr0이며 원자료 보존.

### 보존·범위·남은 제한
- `difficulty.json` 전체 SHA256 `ecdc9b10eed27dd5644a8a89238b7602a4715dd300621acb69435f7843c83933`: 시작 파일과 바이트 동일. 다른 데이터·게임 규칙·저장 형식·봇·자산도 변경0.
- UI/입력 검사는 headless, 캡처만 네이티브 렌더. 소유 Godot1개·PC3개 이하를 지켰고 유효 실행 종료 소유0. 실제 사용자APPDATA·private/·서명 키 접근0.
- Android는 기존 keep-aspect 1920×1080 viewport의2340×1080 대표 터치 UI이며 좌우210px 검은 여백을 포함한다. 실제 기기/안전 영역·물리 패드 확인은 아직 하지 않았다.
- export/업로드·새 그림/효과음·캠페인 재측정·전체 플레이/전체 회귀는 실행하지 않았다. 요청한 관련 씬 묶음만 통과했다.
- 필수 미완료 없음. 사용자 화면 확인 뒤0191b로 넘긴다.
- 근거: `verification_summary.json`, `final_artifact_verification.json`, `frozen_nickname_source_manifest.json`, `regression_manifest.json`, UI별 manifest와 실행 로그(모두 `tmp/v140_stage6d/`).


## 변경 파일
- `docs/design/plans/V140_UI_DESIGN_REVISION_PLAN_2026-11-14.md`
- `docs/handoff/CURRENT.md`
- `docs/handoff/V140_STAGE6D_UI_DESIGN_PASS_2026-11-14.md`
- `docs/qa/V140_STAGE6D_UI_DESIGN_PASS_2026-11-14.md`
- `scripts/map_builder/ApprovedMonsterPlacementUI.gd`
- `scripts/map_builder/ApprovedPlacementView.gd`
- `scripts/story/StoryDialoguePresenter.gd`
- `scripts/ui/DifficultyFeaturesUI.gd`
- `scripts/ui/FontReadability.gd`
- `scripts/ui/MemoryArchiveUI.gd`
- `scripts/ui/MonsterWorkspaceUI.gd`
- `scripts/ui/ObsidianStyleBox.gd`
- `scripts/ui/PromotionPresentation.gd`
- `scripts/ui/ResultWorkspaceUI.gd`
- `scripts/ui/StartFlow.gd`
- `scripts/ui/kit/KitButton.gd`
- `scripts/ui/kit/KitSurface.gd`
- `scripts/ui/kit/UIKit.gd`
- `scripts/ui/kit/UIKitTokens.gd`
- `tools/run_v140_stage6.py`
- `tools/tests/V140Stage2ATest.gd`
- `tools/tests/V140Stage2BTest.gd`
- `tools/tests/V140Stage3Test.gd`
- `tools/tests/V140Stage6UITest.gd`
