# V131 재제작 54종 연결·대사 병합 / PARTIAL · 사용자 확인 대기

54종과 파일럿 3종의 게임 연결, 요청된 전투 회귀·고정 시드 전후 비교·실제 EXE 혼전 GIF·채도 캡처는 완료했다. 대사는 승인된 0160e 입력 179개를 그대로 병합했다. 기존 대사 폭 문제 7 UID가 재현되어 **요청 전체를 PASS로 기록하지 않는다.** 문장과 색 필터는 수정하지 않았다.

## 1. 메타데이터

- 작성일: 2026-10-21 KST. 목표 버전 1.3.1. 공개 버전·project·manifest는 변경하지 않았다.
- WORKSTREAM_ID: V131_REDRAW_CONNECT_0147D_20261021.
- 작업 브랜치/작업트리: `codex/v131`, `worktrees/v131` 한 곳.
- 시작 SHA: `108b8c538b838c7605aecf2e4ca47369204d5008`.
- 마지막 구현·검증 커밋 SHA: `ec32476899e30283a29674bdae5a24a74612e7e4`. 이후 변경은 docs/handoff 문서뿐이다. 마지막 문서 SHA는 `git log -1`로 확인한다.
- 아트 병합: `7117a4748de9ff4ddcaf0b0dbbcf5ad2ef05e146` → merge `296e9a27`. 대사 병합: `68afd1387af6a6c5a058a8e66d85a9f28c54cef6` → merge `9cbdc15bb945c69b7a240166fa7e65dec3d436da`.
- main/origin/main 로컬 기록은 모두 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`, v1.2.5는 `f757ffa9f9e962158f2123856c8568a3163ecb6c`. main 권위 AGENTS/CURRENT를 읽었다. 원격 조회/fetch를 하지 않아 서버 최신성은 미확정이다.
- 영어 로컬 커밋만. push/PR/main/태그/Release/Steam 조작 없음.

## 2. 이번 세션 목표

- batch3 completion-index의 비파일럿 54종과 기존 파일럿 3종을 사용해 게임에 연결한다.
- 종별 enabled 복귀, 0147b2 비율 교정, 교전·저장·B01·명령·타격감, 4일 고정 시드 시간, DAY30 FPS와 실제 EXE 혼전을 확인한다.
- codex/v131-text의 0160e를 병합하고 대사 검사를 재실행한다. 푸딩·모리 채도 비교 캡처는 각각 1장, 색 필터 변경 없이 수치만 보고한다.
- 전체 회귀·전체 캠페인 수동 플레이·별도 전체 검수·출시·외부 API 호출은 범위 밖이다.

## 3. 완료한 작업

- 아트와 대사를 merge commit으로 병합했다. 유일한 충돌인 CURRENT의 양쪽 기록을 모두 보존했다.
- `assets/source/imagegen/v131_redraw_batch3/completion-index.json`의 54종을 해당 배치 초안에서 가져와 `data/unit_visual_profiles.json`의 redraw_profiles에 enabled=true로 연결했다. 파일럿 포함 57종·114시트다.
- mimic_porter/rat_union/slime/explorer/royal_scout는 c3 복구 시트를 사용한다. 앞 배치의 불완전 초안은 등록하지 않았다. 포자 인형 skill 교체 2줄의 헤드 시각 확인 완료를 사용자 지시로 접수했다.
- 원작 units 57종과 기존 파일럿 3종은 JSON 의미와 원래 서식 모두 보존했다. 변경은 54개 항목 추가다. 종별 enabled=false 뒤 게임을 다시 시작하면 해당 원작 프로필로 돌아간다.
- 능력치·AI·대미지·저장 형식·대사 문장·색 필터·새 이미지 생성 변경 없음. 로더의 파일럿 한정 주석만 전체 종에 맞게 수정했다.
- 실제 사용할 새 시트 108개의 Godot import 설정을 커밋했다. 사용하지 않는 이전 후보의 자동 import와 관련 없는 자동 UID는 제거했다. 기존 surface UID는 보존했다.
- 기존 사망 이펙트 검사의 2프레임 가정을 선언된 애니메이션 길이에 맞췄다. 현재 4프레임이 모두 끝나야 연기/소멸이 시작하고 회복 가능한 아군은 남는지 확인했다. 제품 이펙트 코드는 바꾸지 않았다.

## 4. 변경 파일

[병합·이번 연결 전체 파일 목록](V131_REDRAW_CONNECT_FILES_2026-10-21.txt).

| 경로 | 변경 목적 |
|---|---|
| assets/source/imagegen/v131_redraw_batch{1,2,3}/, assets/sprites/v131_redraw_batch{1,2,3}/ | 승인 아트 결과 병합, 실제 시트 import 연결 |
| data/unit_visual_profiles.json | 완료 색인의 54종 활성 등록 |
| scripts/units/UnitVisualProfiles.gd | 종별 복귀 주석 갱신 |
| data/story/, data/localization/, data/v130r/ 등 | 승인 대사 브랜치의 원문 그대로 병합 |
| tools/tests/V131RedrawPilotTest.gd, V131CombatEffectsTest.gd | 57종 양방향·실제 공격 시계와 새 사망 시트 회귀 |
| tools/tests/V131RedrawConnectProbe.gd, V131RedrawColorProbe.gd | 별도 QA EXE의 실제 혼전/채도 관찰 |
| tools/run_v131_redraw_connect.py | 직렬 실행·격리·시간·EXE·GIF 자료 수집 |
| tools/measure_v131_redraw_colors.py | 실제 화면의 불투명 몸체 픽셀 채도 수치화 |
| tools/verify_v131_merged_dialogue.py | 현재 분기와 과거 UI 기록을 구분한 오프라인 대사 검증 |
| 본 인계·파일 목록·CURRENT.md | 결과·미해결 문제·다음 단계 |

## 5. 그래픽·출처와 실제 화면

- 신규 생성 호출 0. 병합된 원본은 GPT internal image generation, 원래 SOURCE.md/프롬프트/날짜/대상 버전/미채택 이력을 보존했다.
- 병합 이미지 **989개 / SOURCE.md 58개**의 모델·날짜·버전·실재 경로·소유 문서 단일성 검사: **출처 오류 0**. 활성 114시트의 문서 연결도 누락/중복 0이다.
- 근거: `tmp/v131_redraw/final/source-policy-audit.json`, `source-link-audit.json`. 전체 저장소 정책의 인계 판정 게이트와 이 출처 검사는 구분한다.
- [실제 EXE 혼전 GIF](../../tmp/v131_redraw/final/comparison.gif): **14,667,296bytes**, 960×294, 60프레임, 50ms/프레임, 3초. 각 패널은 동일한 480×270 전투 영역이며 가로/세로 비대칭 확대가 없다.
- 원본 EXE 창1280×720 → 비율 보존 캡처960×540 → 동일 영역 `[240,135,720,405]` 크롭 → 480×270 패널. 0147b2의 실제 유닛 공격 시계를 사용하고 별도 공격 객체를 만들지 않았다.
- 같은 카메라·배속1·시드130401·17종·최대 생존 적9명. 자연 전투의 프레임별 시각 차이는 최대33.333ms다. 완전한 픽셀 동기화 GIF라고 주장하지 않는다.
- 전체 지도 비교는 `comparison-full-map.gif`(13,986,410bytes), 전체 화면 정지는 `before-melee.png`, `after-melee.png`에 보존했다. 상세 자료는 comparison.json과 profiles 아래에 있다.
- 직접 열람 4장, 모두 최대960px. 전체 EXE 혼전의 크롭 전/후와 아래 채도 2장을 확인했다.

### 푸딩·모리 채도 수치

같은 게임 지도·셰이더·카메라에서 SE 대기 F0를 실제 release EXE로 촬영했다. 원본 시트 alpha≥224를 화면에 투영하고 밝기 V≥0.15인 실제 화면 RGB 픽셀의 HSV S 중앙값을 비교했다. 주변은 고브·핀·트롤의 각 중앙값 중 중앙값이다. 색 필터 수정 0.

| 대상 | 화면 채도 중앙값 | 주변 기준 | 차이 | 배율 | 캡처 |
|---|---:|---:|---:|---:|---|
| 푸딩 | 72.059% | 47.041% | +25.018%p | 1.5318 | [1장](../../tmp/v131_redraw/final/color-slime.png) |
| 모리 | 62.087% | 47.041% | +15.046%p | 1.3198 | [1장](../../tmp/v131_redraw/final/color-spore_healer.png) |

근거: color-samples.json, color-metrics.json. 일반 전투 중 모든 조명·방향의 보편적인 수치라는 뜻은 아니다.

## 6. 테스트 및 검수

`python tools/run_v131_redraw_connect.py test`의 12개 관련 검사, 최종 **14,996개 단언 PASS**. 이펙트와 57종 검사는 필요한 수정 이후 해당 검사만 재실행했다.

| 검사 | 최종 결과 |
|---|---|
| V131RedrawPilotTest | 11,573 PASS: 57종·SE/NE·6동작·F3 160ms/공격420ms·능력치 불변·원작 복귀·실제 공격 시계의 균등 배율 |
| V131CaptureAspectTest | 876 PASS: 과거 찌그러짐 재현과 올바른 실제 시계/비율 축소 |
| 교전 / 저장 / B01 / 명령 | 244 / 212 / 172 / 236 PASS |
| 타격감 / 크기 / 이펙트 / 스킬 연출 | 572 / 74 / 816 / 155 PASS |
| 접촉 피드백 / 오디오 프로필 | 23 / 43 PASS |
| 실제 Windows release EXE 혼전 | 전후 각각124확인, 종료0·오류/경고0 |
| 실제 release EXE 채도 촬영 | 종별 새 프로세스2회, 모두 종료0·오류/경고0, 960×540 캡처와 투영 자료 확보 |
| Python 대사 기존 unittest | 20 PASS |
| 병합 대사 입력 대조 | 179개 실제 적용값과 입력 UTF-8 정확 일치, 원문 작성/외부 호출0 |
| 대사 흐름 | 216장면·768분기/언어 경우, 19,469 PASS |
| 대사 기계적 폭 검사 | 기존 7 UID FAIL 재현. 나머지 글자 수·토큰·개행 무결성 통과 |
| 실제 Godot 0121b 대사 레이아웃 | 188,848 폭 검사 중 기존5 UID/68경우 폭 증가, 최대11px. 실제 넘침0·나머지73,696단언 PASS. **프로세스 종료1, 검사 전체 FAIL** |
| Python 문법 / git diff --check | PASS |
| 전체 회귀·전체 수동 플레이·별도 전체 검수 | NOT_REQUESTED |

대사 검증 명령은 `python tools/verify_v131_merged_dialogue.py`, 레이아웃 준비는 같은 도구의 `layout-prepare`다. 이후 격리 환경에서 DialogueFullMeasure.tscn과 DialogueFullFlow.tscn을 직접 실행했다. 기록의 `line:` 식별자를 가진 UI 등 54행은 시작 분기에서도 이미 과거 CSV와 달랐다. 해당 5파일이 시작 SHA와 같음을 확인했고, 이 54개 현재 UI만 양쪽 동일 기준으로 계측했다. 과거 CSV/대사 원문은 수정하지 않았다.

### 4일 고정 시드 전후 전투시간

`prepare --label before/after` 후 `timing --label before/after`. 시드130401, 원래 체크포인트, 실제 유닛 렌더 경로 유지(`raster=full`), 배속1·60Hz, 날짜별 새 프로세스다. 비교의 원작 쪽은 파일럿까지 포함해 57개 redraw enabled를 모두 껐으며 재제작 쪽은 모두 켰다. 대사와 제품 코드는 같다.

| DAY | 원작(초) | 재제작(초) | 차이 | 최종 HP | 결과 |
|---:|---:|---:|---:|---:|---|
| 1 | 19.2333333333335 | 19.2333333333335 | 0 | 1500 | 양쪽 승리 |
| 10 | 63.5999999999977 | 63.5999999999977 | 0 | 1216 | 양쪽 승리 |
| 20 | 114.066666666661 | 114.066666666661 | 0 | 769 | 양쪽 승리 |
| 30 | 173.35000000003 | 173.35000000003 | 0 | 845 | 양쪽 승리 |

시간·단계·HP·스킬 수·함정·승패 등 결과 JSON 전체 일치. 373확인씩/총746 PASS. DAY1·20·30은 양쪽 각각 종료 ObjectDB 경고1개(총6), 종료0·실행 오류0다. 이전 파일럿 시간 도구에서도 기록된 종료 경고이며 해결했다고 주장하지 않는다.

### DAY30 FPS

스크린샷 읽기/압축을 제외한 별도10초, Vulkan/Forward+·RTX3060Ti·창1280×720/논리1920×1080, 배속1·같은 카메라·같은17종/최대 적9명이다.

| 항목 | 원작 | 재제작 |
|---|---:|---:|
| FPS | 60.1584 | 60.1862 |
| p95 프레임 시간(ms) | 17.075 | 17.225 |
| 측정 프레임 | 601 | 601 |

최소 사양이나 모든 장면의 성능 보장은 아니다. pair-integrity.json으로 제품 유닛/공격/전투 코드 동일 및 enabled 이외 프로필 의미 동일을 확인했다. 마지막 JSON 서식 정리는 기존 영역을 보존하기 위한 것으로 의미는 같으며 최종57종 검사도 다시 통과했다.

### 검수 정책 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: ec32476899e30283a29674bdae5a24a74612e7e4
- Review range: 108b8c538b838c7605aecf2e4ca47369204d5008..ec32476899e30283a29674bdae5a24a74612e7e4
- Remaining P1/P2: N/A
- Final review result: PARTIAL

대사 관련 실패가 있으므로 TARGETED_PASS로 바꾸지 않았다. 현행 저장소 정책은 PASS/TARGETED_PASS 인계만 받으며 PARTIAL을 통과 상태로 지원하지 않는다. 실제 정책 실행 결과는 아래 종료 기록에 남긴다. 정책을 완화하거나 실패를 통과로 바꾸지 않는다.

## 7. 미해결 항목과 검증 중 발견 사항

- 대사 폭7 UID와 그중 Godot 실측5 UID/68경우는 0160e 인계와 동일하다. [기존 문제 목록](V131_DIALOGUE_CLAUDE_ISSUES_2026-10-21.json)을 따른다. 승인 입력 그대로 유지했으며 재작성·원문 복귀 결정은 헤드에게 남긴다.
- 촬영 QA에서 미영입 모리/트롤의 능력치를 읽어 빈 유닛을 만든 문제가 있었다. release의 접근 위반3회와 별도 디버그에서의 명단 누락/빈 SpriteFrames 오류를 보존했다. 촬영 사본 명단에만 Lv1 항목을 보완하고 최종 두 release EXE 촬영은 정상 종료했다. 일반 제품의 모든 접근 위반을 해결했다는 뜻은 아니다.
- 초기 채도 관찰 노드의 즉시 add_child 오류1회는 deferred 추가로 수정했다. 해당 소유 프로세스만 종료했다.
- JSON 서식 보존 작업과 첫 최종 검사 읽기가 겹쳐 일시적인 JSON 읽기 실패1회가 있었다. 쓰기 완료 후 11,573검사를 다시 실행해 통과했다.
- 사망 이펙트의 최초5실패는 이전2프레임 고정 기대값이었다. 선언된4프레임 종료/연기/회복 가능한 아군 유지로 검사만 수정해 최종816검사 PASS다.
- 실패 시도는 `tmp/v131_redraw/final/attempts/`와 color-debug 로그에 보존했다. 최초 이펙트 실패는 대화 출력에 남아 있으며 최종 파일은 재검사 로그다.
- 최초 editor import는 캐시에 있던 누락 UID 재생성 경고124개, 오류0·종료0이었다. 원래 추적 파일은 변하지 않았고 관련 없는 새 UID를 종료 시 정리했다.

## 8. 다음 작업 순서

1. 헤드가 비교 GIF와 채도2장을 확인한다. **사용자 확인 대기.** 색 필터는 자동 수정하지 않는다.
2. 대사7 UID의 승인 문장 유지/재작성/원문 복귀를 결정한다. 결정 후 해당 대사·폭 검사를 재실행하고 최종 인계 판정을 갱신한다.
3. 관련 실패를 해소한 뒤에만 저장소 정책 통과와 이후 작업 여부를 판단한다. push/main/출시/Steam은 이번 승인 범위가 아니다.

## 9. 작업 트리·산출물

- 시작 미추적 `assets/ui/kit/surface.gdshader.uid`는 그대로 보존했다. 소스 변경과 활성 import 설정만 명시적으로 스테이징했다. stash/다른 worktree 수정 없음.
- EXE/PCK/GIF/캡처/격리 APPDATA·LOCALAPPDATA/로그는 `tmp/v131_redraw/final/`에만 있다. 커밋하지 않았다.
- 사용자 실제 저장 파일을 열거나 수정하지 않았고 모든 실행은 MAWANG_DISABLE_STEAM=1이다. 원래 APPDATA에서는 Godot export 템플릿만 읽었다.
- 이 작업 소유 엔진은 직렬1개, 종료 시0개를 확인한다. 다른 작업트리의 프로세스는 종료하지 않았다.

## 10. 종료 기록

- 구현·검증 SHA 이후에는 이 인계·CURRENT·파일 목록만 커밋한다.
- `powershell.exe -NoProfile -File tools/ci/ValidateRepositoryPolicy.ps1 -BaseRef 108b8c538b838c7605aecf2e4ca47369204d5008 -HeadRef codex/v131`: **FAIL / exit1**. 검사 HEAD는 문서 커밋 `282d2d77aa9b10f7694e9c86edde8088423be260`이다. 오류는 `session handoff must record a coherent targeted or requested-full validation result; only handoff files may change after the reviewed SHA`이며, 본 인계의 PARTIAL은 통과 결과 형식으로 인정되지 않는다. Reviewed SHA 이후 실제 변경은 docs/handoff뿐임을 별도 확인했다. **출처 오류는 독립 검사에서 0이며, 전체 정책 PASS는 미달이다.**
- 첫 정책 호출의 `-HeadRef HEAD`는 브랜치 이름 패턴 검사에서 거부됐다. `codex/v131`로 바로잡아 위 실제 결과를 얻었으며 첫 호출은 attempts/policy-head-alias에 분리했다.
- 전체 범위 `git diff --check 108b8c53 HEAD` PASS. 실제 종료 확인에서 이 작업 소유 엔진0개, 추적 파일 미커밋0, 기존 surface UID만 미추적이다. `final-state.json`의 문서 HEAD는 종료 문서 커밋 뒤 갱신한다.
- 관련 대사 실패가 있는 현재 상태는 PARTIAL이며 전체 완료/출시 승인으로 확대하지 않는다. 입력 문장이나 정책을 임의 변경해 통과 상태를 만들지 않았다.
- 사용자 확인 대기.


## 11. 2026-10-21 사용자 명시 예외 — 푸딩 채도만 조정

[이번 변경·검증·승인 범위](V131_PUDDING_SATURATION_2026-10-21.md). 사용자 08:42 “푸딩채도 조금만 낮추자”에 따라 이번 건의 푸딩 재제작 시트 표시만 색 필터 금지 예외로 처리했다. 원본 PNG/모리/다른 유닛 변경 없음.

redraw_profiles.slime.saturation=0.87, 런타임 개별 셰이더와 기존 전장 색조 최종 단계에 연결했다. H/V/알파/외곽선 유지 연산이다. 실제 EXE의 0147d 동일 측정에서 푸딩 72.059% → 62.617%, 주변 47.041% 유지, 차이 +15.576%p로 목표 통과. 모리 62.087% 유지·전후 캡처 픽셀 동일.

전후 960×540 캡처 1쌍은 tmp/v131_redraw/final/pudding_sat/before.png 및 after.png, 측정치는 before/color-metrics.json 및 after/color-metrics.json이다. 직접 열람 완료. 관련 검사 11,637+816 PASS. 이번 범위의 최종 정책·SHA·종료 기록은 위 새 인계를 따른다. 과거 0147d PARTIAL 기록은 당시 기록이며 직전 폭 수정과 이번 표적 검증을 대체하지 않는다.

로컬 구현·검증 커밋 d29d280b347a8f77531672b9f10839993fd309a9. push/main/태그/Steam 없음. 사용자 확인 대기.
