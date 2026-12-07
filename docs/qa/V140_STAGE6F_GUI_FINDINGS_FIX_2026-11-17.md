# 0193a — 직접 플레이에서 발견한 입력·그림·버튼 소리 결함

- 목표 1.4.0, `codex/v140`, 시작 `53a5e2d842634706cc3378817f9b108dfca953c2`.
- 난이도·자원·전투 수치, 봇, 저장 형식은 변경하지 않았다. `data/difficulty.json` SHA256은 `07c16de0b42343e3ac899dceb995d8b053575c1f1dbf252af94ba6cf9c03eae5`로 동일하다.
- 원자료·격리 APPDATA·캡처는 `tmp/v140_stage6f/`에만 두었다. 실제 사용자 저장·private·서명 키 접근, 새 자산, export·업로드는 없다.

## 1. 원인과 수정

| 문제 | 원인 | 수정 |
|---|---|---|
| 어려움 카드 몸통을 눌러도 선택되지 않음 | 카드처럼 보이지만 이름 버튼에만 입력 연결 | 설명·특징·아래 여백까지 마우스/터치 입력을 받고, 가리키는 손 모양과 밝은 테두리로 반응. 기존 이름 버튼·포커스·선택 크기·주 버튼 유지 |
| PC 몸통·그림자가 한 프레임 사라짐 | Harmony 노드가 애니메이션보다 먼저 이전 칸의 `frame_uv`를 기록 | PC의 기존 갱신을 `frame_pre_draw`로 옮겨 실제 그리기 직전에 한 번 실행. 셰이더 수식·색·횃불 계산은 동일 |
| 실루엣이 전환 전 칸/좌우를 유지 | 별도 그림 노드가 애니메이션·방향 변경을 늦게 따라옴 | PC에서 칸·애니메이션 변경 신호로 갱신하고, 좌우 변경도 즉시 동기화. 색 보정을 꺼도 적용 |
| 좌우가 번갈아 뒤집힘 | `face_direction`의 옛 규칙과 프로필의 `native_facing_right` 규칙 충돌 | 방향·자세 모두 같은 프로필 계산 함수를 사용. 이동·공격 판정은 그대로 |
| 그림 버튼을 누르면 스크립트 오류 | 글자 없는 `TextureButton`에서도 `.text` 접근 | `Button`만 `.text`, 나머지는 툴팁을 사용. 기존 소리 분류 우선순위 유지 |

모바일 Harmony의 `live_actor_alpha`·`frame_changed`·캐시·처리 루프는 그대로이며, 새 그리기 콜백/실루엣 신호는 PC에만 연결한다. 좌우 계산은 양쪽에서 기존 프로필 규칙으로 통일한다.

## 2. 실제 그리기 측정

Forward+ 창 모드, 고정 난수 시작값 193, 실제 게임/유닛의 진행을 켜고 `game.monster_units + game.enemy_units`를 관찰했다. 관찰 함수에서는 강제로 Harmony를 갱신하지 않는다. 각 프레임의 실제 아틀라스 칸·텍스처·좌우와 셰이더 값을 비교한다.

| 표본 | 프레임 | 몸통 불일치 | 그림자 불일치 | 같은 방향에서 잘못 뒤집힘 |
|---|---:|---:|---:|---:|
| 수정 전 1.4.0 DAY1 | 600 | 174 | 174 | 임프 154회 |
| 수정 후 동일 탐침 DAY1 | 600 | 0 | 0 | 0 |
| 실제 1.3.3 `29990e4c` DAY1, 보고만 | 600 | 170 | 170 | 임프 154회 |

- 헤드의 277/600은 별도 실행이다. 위 표는 이 작업에서 같은 탐침으로 직접 수집한 값이며, 실시간 애니메이션 표본의 불일치 횟수는 실행 시점에 따라 조금 달라진다.
- 최초 살아 있는 유닛 표본의 실루엣 불일치는 0이었다. 숨겨진 사망 실루엣까지 포함한 참조 검사에서 DAY1 175/600·승급 DAY12 134/600 프레임의 지연을 발견해 함께 고쳤다. 이 참조 수치는 아래의 ‘보이는 실루엣만’ 검사와 조건이 다르므로 직접적인 감소량으로 비교하지 않는다.
- 최종 `V140Stage6FRenderTest`: **31검사 PASS**. DAY1·승급 DAY12 각각 600프레임, 몸통·그림자·보이는 실루엣·프로필 좌우 불일치 모두 0. 피격·스킬·사망 전환을 실제 관찰했고, 색 보정 OFF에서 실루엣 즉시 반영도 확인했다.
- 승급은 로스터 ID만 확인하지 않고 `slime_rescue_alchemy_gel`·`imp_ember_shaman`의 실제 유닛 그림/아틀라스 경로까지 검사했다. 전투 중단·빈 장면 표본은 0이었다.
- 실행: `python tools/run_v140_stage6f.py render draw_shots=true`. Headless의 가상 렌더러는 `frame_pre_draw`를 발생시키지 않으므로 이 검사는 짧은 창 모드 전용이며, headless 실행을 통과로 오인하지 않는다.
- 1.3.3은 이 작업의 `historical/legacy133` 임시 복사본에서만 실행했다. 제품 752파일의 원본 해시를 실행 뒤에도 대조했다. 기존 1.3.3 작업트리·코드·패키지 변경 0, 정리 후 stderr 0.

### 정지 화면 색과 연속 프레임

같은 원본 idle 칸·Harmony 재질·횃불 방향/세기·바닥 그림자를 고정한 비교 장면을 수정 전후 같은 크기(1280×720)로 렌더링했다. 시간/포즈 차이가 색 차이에 섞이지 않도록 한 통제 표본이며, 전체 플레이 화면이 항상 같은 픽셀이라는 주장은 아니다.

| 유닛 영역 | 배경 제외 픽셀 | RGB 평균 절댓값 차이(0~255) | 최대 차이 | 변한 픽셀 |
|---|---:|---:|---:|---:|
| 탐험가 | 1,517 | 0 | 0 | 0 |
| 고블린 | 1,388 | 0 | 0 | 0 |
| 임프 | 1,631 | 0 | 0 | 0 |
| 슬라임 | 2,782 | 0 | 0 | 0 |

전체 이미지도 RGB 평균/최대 차이 0. 근거: `static_before.png`, `static_after.png`, `static_compare.png`, `static_color_delta.json`.
DAY1·승급 DAY12의 실제 연속 301~303프레임 6장을 저장하고 `consecutive_frames.png`를 직접 열어 봤다. 이 표본에서 가운데 한 프레임만 몸통이 사라지는 현상은 없었다. 원본은 `stage6f/day*_30*.png`이며 전투 효과에 가려지는 정상 장면은 깜빡임으로 세지 않았다.

## 3. 입력·소리 회귀

- `python tools/run_v140_stage6f.py input language=<ko|en|zh_CN>`: 언어3×글자3×난이도3×이름/몸통3지점×마우스/터치×저장 유무 = **432 실제 입력 사례**. 시작 버튼까지 누르고 `GameState.difficulty`를 확인한다.
- 카드 몸통은 `InputEventScreenTouch`만으로도 검사한다. 이름/시작 등 기존 버튼은 `Viewport.push_input`이 OS 터치→마우스 변환을 생략하므로 원래의 변환 이벤트도 함께 전달한다. 직접 `pressed.emit`으로 선택을 대신하지 않는다.
- 저장은 게임의 실제 저장 함수로 만들고, 덮어쓰기 확인 버튼도 실제 입력으로 누른다. 키보드/패드 이동·확정, 몸통 hover, 선택 테두리/크기, 주 버튼 1개도 검사한다.
- 실제 `ReadableTooltipTextureButton`을 눌러 click/cancel/confirm/danger/fail/select 여섯 소리 분류를 확인한다. 실행기의 stderr 검사는 스크립트 오류를 허용하지 않는다.
- 최종 입력 검사: **ko/en/zh_CN 각각144케이스·589검사 PASS**, 총432케이스·1,767검사. 모든 경우 선택한 난이도로 시작됐고, 예기치 않은 stderr 0.

## 4. 최종 검증

|검사|검사 수|결과|
|---|---:|---|
|신규 실제 입력/소리 ko (144케이스)|589|PASS|
|신규 실제 입력/소리 en (144케이스)|589|PASS|
|신규 실제 입력/소리 zh_CN (144케이스)|589|PASS|
|신규 실제 렌더링 DAY1·승급 DAY12|31|PASS / 각600프레임|
|`V140Stage5ATest`|730|PASS / exit0|
|`V140Stage1Test`|638|PASS / exit0|
|`V140Stage2ATest`|328|PASS / exit0|
|`V140Stage2BTest`|1235|PASS / exit0|
|`V140Stage3Test`|1352|PASS / exit0|
|`V140Stage4Test`|693|PASS / exit0|
|`V140Stage45ATest`|805|PASS / exit0|
|`V140Stage45BTest`|938|PASS / exit0|
|`V140PromotionLegacyUITest`|34|PASS / exit0|
|`V140Stage5BTest`|96|PASS / exit0|
|`V140Stage5DTest`|12|PASS / exit0|
|`V140Stage5ETest`|553|PASS / exit0|
|`V122StoryRuntimeIntegrationTest`|58|PASS / exit0|
|`V131DifficultyAchievements`|2682|PASS / exit0|
|`V130RStep4BattleTest`|385|PASS / exit0|
|`V125FailedBattleProgressRollbackTest`|수치 미출력|PASS / exit0|
|`V122SaveProgressionTest`|수치 미출력|PASS / exit0|
|`V131DifficultyTest`|987|PASS / exit0|
|`V140Stage5GTest`|4606|PASS / exit0|
|`V140Stage6CounterTest`|15|PASS / exit0|
|`V140Stage5GTest`|4606|PASS / exit0|

Import 2회 뒤 지정20씬(G 포함)+G 별도 재실행 총21회, 수치 출력19회 합계20,753검사 및 수치 미출력2회 PASS. 신규 입력은 총432케이스·1,767검사, 모든 실행의 예기치 않은 stderr 0. 난이도 검사987 실패0이며 기대값 수정은 없다.

### 화면 27조합

|범위|해상도|조합|검사 수|실패|
|---|---|---:|---:|---:|
|기본|pc720|9|321,826|0|
|기본|pc1080|9|321,826|0|
|기본|android|9|323,803|0|
|보충|pc720_supplement|9|117,249|0|
|보충|pc1080_supplement|9|117,249|0|
|보충|android_supplement|9|117,431|0|
|시설|pc720_facilities|9|14,707|0|
|시설|pc1080_facilities|9|14,707|0|
|시설|android_facilities|9|15,050|0|

기본·보충·시설 각각27조합, 합계1,363,848검사 실패0. 언어 ko/en/zh_CN × 글자1.0/1.15/1.3 × 1280×720·1920×1080·Android 대표2340×1080. 기존 여백24·단어 줄바꿈·겹침·주 버튼0~1·고정 비용·포커스/터치 검사 유지.

### 옛 저장

|실제1.3.3 작성 난이도|저장|작성 검사|이어하기·하루·재저장·재로드|
|---|---|---:|---:|
|normal|1회차 DAY2|17 PASS(묶음)|786 PASS(묶음)|
|normal|1회차 DAY12|17 PASS(묶음)|786 PASS(묶음)|
|normal|2회차 DAY16|17 PASS(묶음)|786 PASS(묶음)|
|hard|1회차 DAY2|17 PASS(묶음)|779 PASS(묶음)|
|hard|1회차 DAY12|17 PASS(묶음)|779 PASS(묶음)|
|hard|2회차 DAY16|17 PASS(묶음)|779 PASS(묶음)|

실제1.3.3의 저장 함수로 만든6종, 원본 제품752파일씩 해시 불변. 0189c DAY12/2회차DAY16 두 프로필도 Stage5A의 복사본 이어하기 검사에 포함했다. 사용자 실제 APPDATA는 사용하지 않았다.

`V122SaveProgressionTest`는 깨진 저장 복구를 검사하므로 기존 JSON 파싱 진단 3건이 의도적으로 나온다. 실행기가 이 정확한 진단만 구분하며 새 스크립트 오류는 0이다. Import 2회 뒤 기존 UID/리소스 가져오기 메타데이터도 원래 상태임을 확인했다. 최종 검증일: 2026-11-18 00:02 KST.

## 5. 이전 검사에서 놓친 이유와 범위

기존 화면 검사는 함수/버튼 신호를 직접 호출하거나 게임 진행을 멈춘 배치 검사가 중심이었다. 기존 색 보정 탐침도 관찰 전에 `_process(0)`을 직접 호출해 잘못된 처리 순서를 가렸다. 데스크톱 그림 버튼의 실제 누름이 소리 콜백을 지나는 검사도 없었다. 이번에는 실제 입력을 넣고, 렌더러 경계에서 진행 중인 게임을 관찰하는 별도 검사를 남겼다.

이번 작업은 요청한 표적 회귀이며 전체 캠페인·전체 플레이·모든 GPU 실기기 검수는 하지 않는다. 난이도/자원 목표 미달에 관한 0192b의 기존 판단은 바꾸지 않는다.

## 6. 변경 파일

- `scripts/ui/StartFlow.gd`: 카드 몸통 입력·포커스·hover 연결.
- `scripts/combat/V131ColorHarmony.gd`: PC 그리기 직전 동기화.
- `scripts/units/ApprovedBattleUnit.gd`: 방향 규칙 통일·실루엣 동기화.
- `scripts/game/GameRoot.gd`: 그림 버튼의 소리 처리 타입 확인.
- `tools/run_v140_stage6f.py`: 격리된 입력/짧은 실제 렌더링 실행기.
- `tools/tests/V140Stage6FTest.gd`, `tools/tests/V140Stage6FTest.gd.uid`, `tools/tests/V140Stage6FTest.tscn`: 실제 입력·덮어쓰기·포커스·소리 회귀.
- `tools/tests/V140Stage6FRenderTest.gd`, `tools/tests/V140Stage6FRenderTest.gd.uid`, `tools/tests/V140Stage6FRenderTest.tscn`: 진행 중 그리기·승급 그림 경로·피격/스킬/사망 회귀.
- 이 QA, `docs/handoff/V140_STAGE6F_GUI_FINDINGS_FIX_2026-11-17.md`, `docs/handoff/CURRENT.md`.
