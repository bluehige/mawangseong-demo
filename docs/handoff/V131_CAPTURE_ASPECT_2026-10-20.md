# V131 0147b 캡처 비율 교정

**TARGETED_PASS. 늘어남의 주원인은 0147b 촬영 도구의 공격 자세 재현 오류였다.** 일반 Main/GameRoot를 실행한 Windows release EXE에서는 원작·재제작 모두 1280×720 창모드와 1920×1080 전체화면에서 시트 비율을 보존했다. 게임의 유닛·프로필·셰이더·쿼터뷰 코드는 수정하지 않았다.

[수정 비교 GIF](../../tmp/v131_redraw/pilot2/comparison_fixed.gif) · [원작 정지](../../tmp/v131_redraw/pilot2/still_fixed_before.png) · [재제작 정지](../../tmp/v131_redraw/pilot2/still_fixed_after.png). 이전 `comparison.gif`, `before.gif`, `after.gif`는 보존하되 캐릭터 형태 판단 근거로 사용하지 않는다.

## 1. 메타데이터

- 작성일: 2026-10-20 KST. 목표 버전 1.3.1, 공개 버전 변경 없음.
- WORKSTREAM_ID: V131_CAPTURE_ASPECT_0147B.
- 작업 브랜치/작업트리: `codex/v131`, `worktrees/v131`.
- 시작 SHA: `7623ad8385035f8b88f7662981c6fb57b986706f`.
- 마지막 구현·검증 커밋 SHA: `2679dd96372daffddf8ece23a2e1a2ce1ae82c8a`.
- 마지막 문서 커밋은 `git log -1`로 확인한다. 위 SHA 이후에는 인계 문서만 변경한다.
- 시작 local main/origin/main: 모두 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`. 권위 AGENTS/CURRENT를 읽었으며 fetch/원격 조회는 하지 않아 원격 최신성 미확정.
- 영어 로컬 커밋만. push/PR/태그/main/Steam 조작/사용자 저장 수정 없음.

## 2. 목표와 측정 방법

10/20 22:19의 “시트는 좋은데 GIF는 늘어나 보임”을 재현하고, 시트→실제 렌더 변환→원본 캡처→축소 PNG→비교 GIF의 가로세로비를 비교했다. 고브·핀·다리 트롤, SE/NE 각24시점, 원작/재제작, 기존/수정 QA와 일반 EXE 두 해상도를 측정했다. 총8조건×48시점×3종=**1,152개 바운딩박스**다.

바운딩박스는 런타임 시트의 알파≥128인 픽셀 외곽에 EXE가 기록한 실제 sprite/canvas/stretch 행렬을 적용한 **투영 외곽의 서브픽셀 측정값**이다. 배경색으로 화면 속 몸체를 추정 분리한 결과가 아니다. 회전 시 네모의 모서리 대신 실루엣 픽셀 전체를 투영했다. GIF 단계는 PNG를 가로·세로 모두 1/2로 줄이는 변환이며 양자화는 색상만 바꾼다. 정수 래스터 경계/필터의 약1px 반올림과 기하 비율을 구분한다.

`goblin-SE-all-animations.png` 등은 검토용 접촉 시트다. 수치 기준은 같은 그림의 실제 런타임 시트 `assets/sprites/v131_redraw_pilot2/*_sheet*.png`와 보존된 원작 `quarter_final/` 시트의 해당 공격 프레임을 사용했다.

전체 자료: [measurements.csv](../../tmp/v131_redraw/pilot2/aspect/measurements.csv), [조건별 요약](../../tmp/v131_redraw/pilot2/aspect/summary.json), [210ms 표본](../../tmp/v131_redraw/pilot2/aspect/sample12.json). 원본 JSON/PNG/로그는 같은 `aspect/profiles/`와 `aspect/`에 있다.

## 3. 원인 확정과 수정

기존 `V131RedrawPilotProbe`는 매 프레임 별도 `V131CombatFeel` 객체를 만들고 `sync_attack_frame()`으로 `actor.attack_anim_timer`를 설정했다. 하지만 **실제 `actor.combat_feel.attack_elapsed`는 -1**이었다. `ApprovedBattleUnit._apply_visual_pose()`가 공용 타격감 동작 중의 옛 변형 억제를 적용하지 못해 `Unit._apply_visual_pose()`의 가로 확대/세로 압축/회전이 재적용됐다.

210ms 표본에서 재제작 고브의 sprite scale은 `(1.014909,0.805792)`, 가로/세로 배율 **1.259518**, 회전 **0.098542rad=5.646°**였다. 수정 후 `(0.884211,0.884211)`, 배율1, 회전0, 실제 공격 시계0.21이다. 트롤도 같은 배율 차이를 보였으며 수정 후 `(0.84,0.84)`다. 원작도 같은 잘못된 촬영 경로의 영향을 받았다.

수정: 촬영에서 임시 객체를 제거하고 **유닛에 연결된 실제 combat_feel**로 프레임·자세를 맞춘다. 일반 EXE 계측은 제품의 `begin_attack()`→`tick()` 경로를 따로 실행해 동일 결과를 확인했다. 게임의 의도된 피격/보행 변형을 제거한 변경은 아니다.

### 늘어남이 발생하는 단계

SE 210ms, 재제작 공격 F3 표본. 각 칸은 `폭×높이 px / 폭÷높이`다.

| 단계 | 기존 QA 고브 | 기존 QA 트롤 | 판정 |
|---|---:|---:|---|
| 시트 알파 외곽 | 168×149 / 1.1275 | 162×168 / 0.9643 | 기준 |
| 게임 좌표의 표시 변환 | 215.66×149.21 / 1.4454 | 192.13×168.28 / 1.1418 | **여기서 옛 변형이 잘못 적용** |
| 캡처 원본899×506 | 100.98×69.91 / 1.4445 | 89.96×78.84 / 1.1411 | 약0.062% 비율 반올림 |
| PNG960×540 강제 변환 | 107.83×74.61 / 1.4454 | 96.07×84.14 / 1.1418 | 원본의 작은 비율 차이를 역보정, 주원인 아님 |
| 비교 GIF의480×270 패널 | 53.92×37.30 / 1.4454 | 48.03×42.07 / 1.1418 | 1/2 균등 축소, 추가 늘어남 없음 |
| 수정 QA 원본1280×720 | 123.79×109.79 / 1.1275 | 113.40×117.60 / 0.9643 | 시트 비율 보존 |
| 수정 PNG960×540 | 92.84×82.34 / 1.1275 | 85.05×88.20 / 0.9643 | 0.75 균등 축소 |
| 수정 GIF의480×270 패널 | 46.42×41.17 / 1.1275 | 42.53×44.10 / 0.9643 | 시트 비율 보존 |

기존 프로젝트 stretch는 `canvas_items / keep`, 논리 화면1920×1080이다. QA 창900×506에서 원본899×506이 나왔고 stretch 축은0.468229/0.468519였다. 이 차이는 사용자 지적의30~40%를 설명하지 못한다. 수정 창1280×720은 원본도1280×720, stretch는 양축0.666667이다.

### 원작/재제작의 수정 전후

48시점 전체의 최대 `(표시 폭÷높이)/(해당 시트 프레임 폭÷높이)`다. 동작 자체의 포즈 차이는 매번 해당 시트 프레임과 비교해 제외했다.

| 종 | 원작 기존 QA 최대 | 재제작 기존 QA 최대 | 원작 수정 QA | 재제작 수정 QA |
|---|---:|---:|---:|---:|
| 고브 | 1.337164 | 1.339443 | 1.000000 | 1.000000 |
| 핀 | 1.276376 | 1.276317 | 1.000000 | 1.000000 |
| 다리 트롤 | 1.358735 | 1.225638 | 1.000000 | 1.000000 |

늘어남은 포즈·방향·시점에 따라 달랐다. 모든 프레임이 일정하게1.3배였다는 뜻은 아니다.

## 4. 일반 export EXE 확인

Windows Desktop release export, Godot4.6.3/Vulkan/Forward+/RTX3060Ti. 일반용 임시 복사본은 원래 `project.godot`·Main/GameRoot로 시작한다. 복사본 Main에 **명시적 `--aspect-measure`에서만 작동하는 관찰 노드1개**를 추가했다. 저장소의 Main/GameRoot는 수정하지 않았다. 제품7경로(유닛/프로필/공격 시계/셰이더/지도/프로필 데이터) SHA256이 저장소와 일치한다: `aspect/{normal,qa}-integrity.json`.

| 실제 EXE 조건 | 창/원본 해상도 | 실제 창 모드 | 표본 | 시트 대비 비율배수 |
|---|---|---|---:|---:|
| 원작 창모드 | 1280×720 / 동일 | WINDOWED=0 | 144 | 1.000000 |
| 재제작 창모드 | 1280×720 / 동일 | WINDOWED=0 | 144 | 1.000000 |
| 원작 전체화면 | 1920×1080 / 동일 | FULLSCREEN=3 | 144 | 1.000000 |
| 재제작 전체화면 | 1920×1080 / 동일 | FULLSCREEN=3 | 144 | 1.000000 |

각 조건 종료0·12검사·48실제 캡처·오류/경고0. 가로/세로 sprite scale은 모든 표본에서 정확히 같았고, 비율배수의 부동소수점 오차는5e-16 이하다. 두 해상도의 재제작 화면을960×540으로 직접 열람했다. Computer Use로 일반 EXE의 실제 창도 확인했다.

- 0143의 표시 높이 정규화는 양축 공통 배율이며 원인이 아니었다.
- 0141의 옛 공격 변형은 잘못된 QA 경로에서만 재적용됐다. 실제 연결된 공격 시계는 이를 억제한다.
- 색 조화 셰이더는 fragment 색/알파 처리이며 캐릭터 vertex 투영을 바꾸지 않는다. 바닥 그림자 투영과 몸체를 구분했다.
- 쿼터뷰/지도 카메라의 `world.scale`은 양축 같은 값이다.

계측은 같은 장면을 비교하기 위해 AI를 정지하고 공격 시계를 직접 진행한다. 무계측 자연 전체 전투/전체 캠페인 검수는 아니다. 피격·보행의 의도된 일시 변형이나 모든 다른 종을 무변형이라고 보증하는 결과도 아니다.

## 5. 캡처 도구와 이전 결과 영향

`scripts/qa/V131Capture.gd`는16:9 원본(엔진1px 반올림 허용)을 검사하고 같은 비율로 최대960×540까지 **축소만** 한다. 다른 비율은 release에서도 오류로 거부한다. 공통/단계1·2/크기 도구의 창을 전투 생성 전1280×720으로 정했다. 단계3·4, 색 조화A 도구도 같은 축소 함수를 사용한다.

| 이전 자료 | 공통 경로/영향 | 이번 처리 |
|---|---|---|
| `v131_feel/stage1` | 900×506→899×506→960×540. 자연 전투 시계, 0147b의 임시 객체 없음 | 약0.062% 캡처 반올림 영향만 기록 |
| `v131_feel/stage2` | 단계1과 같은 캡처 계열, 실제 타격감 시계 사용 | 동일 |
| `v131_feel/stage3` | 단계2 기반 정지 자세/별도 자연 전투 | 동일 |
| `v131_feel/stage4` | 단계2 기반 자연 전투와 실제 시계를 진행하는 별도 연출 | 동일 |
| `v131_color_a2` | UnitScale 기반 창/고정 축소, 색 비교는 정지 자세 | 동일 |
| `v131_scale` | 같은 창/고정 축소, 실제 자연 전투 | 동일 |
| `v131_redraw/pilot2` 기존 GIF | 위 작은 캡처 차이 + 별도 공격 객체로 옛 변형 재적용 | **형태 비교본을 새 GIF로 교체** |

이전 단계들을 재촬영하지 않았다. 예전의 타격/피격 의도 변형을 이번 촬영 버그로 일괄 판정하지 않는다.

## 6. 결과물과 변경 파일

- `tmp/v131_redraw/pilot2/comparison_fixed.gif`: **10,535,119bytes**, 960×294, 48프레임, SE/NE 각24. 좌/우 원작/재제작 같은 장면·시점·카메라.
- `still_fixed_before.png`, `still_fixed_after.png`: 각각960×540, SE210ms 표본.
- GIF는10ms 단위 제약 때문에40/50ms를 번갈아 사용한다. 실제 총2160ms/평균45ms, 시뮬레이션 표본17.5ms 대비2.57배 느린 재생이다.
- 생성형 이미지 호출/신규 그림/런타임 자산·알파·스토리·밸런스·저장 형식 변경 없음. 캡처 축소와 GIF 조립만 수행했다.

| 변경 파일 | 목적 |
|---|---|
| `scripts/qa/V131Capture.gd` | 캡처 전용 비율 검사/균등 축소 |
| `tools/tests/V131RedrawPilotProbe.gd` | 실제 유닛 공격 시계로 촬영 |
| `tools/tests/V131CombatFeelProbe.gd` | 16:9 창·공통 축소·측정 창 설정 지점 |
| `tools/tests/V131CombatFeelStage{1,2,4}Probe.gd` | 기존 단계 캡처 비율 보존 |
| `tools/tests/V131{UnitScale,ColorHarmony,ColorAStrong,VisualProfileExe}Probe.gd` | 같은 캡처 교정 |
| `tools/tests/V131CaptureAspectProbe.gd`, `V131CaptureNormalObserver.gd` | 격리된 실제 EXE 계측 |
| `tools/tests/V131CaptureAspectTest.{gd,tscn}` | 옛 오류 재현·원작/재제작 양방향 교정 회귀 |
| `tools/run_v131_capture_aspect.py`, `measure_v131_capture_aspect.py` | 직렬 export/실행·자료 보존·측정/결과 조립 |
| 본 인계·`CURRENT.md` | 결과와 다음 작업 |

## 7. 검증과 제한

| 검증 | 결과 | 근거 |
|---|---|---|
| CaptureAspectTest | **876 PASS**, 종료0/오류·경고0 | `aspect/v131_feel-final-V131CaptureAspectTest.log` |
| 기존 RedrawPilotTest | **599 PASS**, 종료0/오류·경고0 | `aspect/v131_feel-final-V131RedrawPilotTest.log` |
| 변경된11개 GDScript 파싱/생성 가능 검사 | PASS·오류/경고0 | `aspect/v131_feel-final-parse.log` |
| QA/일반 Windows release export | 최종 양쪽 종료0·오류/경고0 | `aspect/export-{qa,normal}.json` |
| 기존/수정 QA와 일반4조건, 총8 EXE | 모두 종료0·오류/경고0, 각12검사/48캡처 | `aspect/v131_feel-{case}.json` |
| 알파 외곽/실제 변환 측정 | 1,152개, 수정 QA/일반 모두 비율 보존 | `aspect/measurements.csv`, `summary.json` |
| GIF/PIL 검사 | 30MB 미만·48프레임·960×294·2160ms | `comparison_fixed.gif` |
| Python py_compile / git diff --check | PASS | 2개 새 Python 도구/커밋 전 검사 |
| 직접 이미지 열람 | **4장**, 모두 최대960px | 진단 접촉1·일반 창/전체화면2·최종 비교1 |
| 전체 회귀/전체 플레이/별도 전체검수 | **NOT_REQUESTED** | 미실행 |

초기 계측 실패도 완료 검사와 구분한다. 전투 생성 후 창 크기 변경이 UI를 재생성하여 첫 QA export에서 네이티브 종료3221225477, source 진단에서 해제 객체 오류가 났다. 창을 생성 전에 정해 최종8조건은 정상 종료했다. export EXE에서 `--script`로 관찰자를 시작하려던 시도는 정상 타이틀만 떠 전투 측정으로 인정하지 않았다. 이후 일반 Main의 명시적 관찰 노드로 계측했다. 무계측 대기 시도 하나는 정상 종료, 다음 대기 시도는 이 작업 소유 프로세스만 정리했다. 재시도 자료는 `aspect/attempts/`와 source 진단 로그에 보존한다.

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 2679dd96372daffddf8ece23a2e1a2ce1ae82c8a
- Review range: 7623ad8385035f8b88f7662981c6fb57b986706f..2679dd96372daffddf8ece23a2e1a2ce1ae82c8a
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 8. 다음 작업

헤드는 새 `comparison_fixed.gif`와 정지2장으로 파일럿 외형/동작을 판단한다. 추가 코드 수정이나 원작 복귀 결정은 필요하지 않다. 나머지54종·다른 패킷·출시/Steam은 자동 진행하지 않는다.

## 9. 작업트리와 종료 상태

기존 미추적 `assets/ui/kit/surface.gdshader.uid`는 보존하고 커밋에 섞지 않았다. tmp 캡처/EXE/PCK/프로필/로그는 로컬에만 남긴다. 사용자 APPDATA/LOCALAPPDATA 대신 tmp 격리 경로를 사용했고 `MAWANG_DISABLE_STEAM=1`이다. 실제 사용자 세이브를 열거나 수정하지 않았다. 엔진/EXE는 이 작업에서 직렬1개, 최종0개를 확인했다. 원격 push/fetch/PR/태그/main 변경 및 Steam 조작 없음.

## 10. 종료 체크

- [x] 기존 GIF 오류의 단계와 원작 영향 수치화
- [x] 일반 EXE 창모드/전체화면 원작·재제작 확인
- [x] 촬영 시계/16:9 창/균등 축소 수정과 직접 회귀
- [x] 수정 GIF·동일 장면 정지2장·측정표 생성
- [x] 기존 자료 보존·이전 GIF 영향 범위 기록·로컬 영어 커밋
- [x] CURRENT 갱신·전체검수 NOT_REQUESTED·사용자 확인 대기
