# V131 색 조화 B 외형 고정 파일럿 / 0146b

**전체 결과 partial · 사용자 확인 대기. B 채택이라는 사용자 결정은 유지하지만, 이번 생성본은 전부 불합격이라 실제 게임 원화 교체는 0건이다. 자동 검사·원본 유지 경로만 TARGETED_PASS이며 B 그래픽 채택 성공을 뜻하지 않는다.**

## 1. 메타데이터

- 작성일: 2026-10-20
- 목표 버전: 1.3.1. 화면·manifest 버전 변경 없음.
- 작업 브랜치: `codex/v131`
- 작업트리: `C:/Users/blueh/Documents/Codex/2026-10-11/task-2/mawangseong-v131`
- 기준 브랜치 및 SHA: `codex/v130-final f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`
- 세션 시작 SHA: `9cebd76b98820c7849066cab507af44a4bb05691`
- 마지막 제품·도구·자산 커밋 SHA: `d6c73e41b314692fce2854cddae289f0c9d41b0e`. 이 문서와 CURRENT는 후속 문서 커밋한다.
- WORKSTREAM_ID: V131_COLOR_B_PILOT_0146B
- 원격 푸시 여부: 없음. fetch/push/PR/태그/main/Steam 조작 0.
- 관련 PR 또는 태그: 없음. 기존 PR #110 관련 출처 매핑 조건을 로컬 검사한다.
- 시작 tuple: main `f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`, origin/main `0ac9fdc7f1a5f3d2e8cc23ca2ec771873094c53b`, v1.2.5 `f757ffa9f9e962158f2123856c8568a3163ecb6c`.
- main/origin 불일치·원격 최신성 미확정. 제공 정책과 main 정책/CURRENT, [0146a](V131_COLOR_HARMONY_PROTO_2026-10-20.md)를 읽고 최신 사용자 범위만 수행했다.

## 2. 이번 세션 목표

2026-10-20 14:19 사용자 결정: 전투 유닛 기본 1.4배 유지, 색 조화 B(원화 재채색) 채택. 고브·푸딩·핀·탐험가·니아·견습 성기사 셀렌의 외형을 고정해 재생성하고 조건 통과 프레임만 게임에 연결한다. 최대 3회 실패한 프레임은 원본을 유지한다.

전체 회귀·전체 캠페인·별도 검수 에이전트·나머지 51종 생성·공개 배포는 범위 밖이다. 판정·피해·쿨다운·사용자 세이브 변경 없음.

## 3. 완료한 작업과 미달 결과

- 몬스터 3종은 실제 SE/NE 각각 16프레임, 적 3종은 방향 공용 16프레임으로 총 9시트·144개 고유 프레임이다.
- 적에게는 원본 NE 전용 시트가 없다. 기존 방향 공용 동작을 유지했으며 새 NE 포즈를 만들어 원본과 동일하다고 주장하지 않는다.
- 기존 애니메이션은 idle2/down2/move4/attack4/skill4다. hit는 현재 프레임에 기존 타격 효과를 겹치므로 별도 프레임을 추가하지 않았다.
- 각 시트 원본을 참조한 GPT image_gen을 3회씩, 총 27호출했다. 전부 `transparent_background=true`, 원본 크기 1254×1254 또는 셀렌1296×1213과 RGBA를 확인했다.
- 2·3차에는 종·방향·애니메이션 순서와 모든 원본 셀의 크기·알파 경계 좌표, 직전 실패 이유를 프롬프트에 전달했다.
- 원본 유지: **144/144프레임**. 채택 **0/144**, 후보 검사 **432/432 불합격**. 시트별 3차까지 채택 수는 모두 0.
- 후보 432개 중 IoU ≥.92는 69개, 높이 오차≤3%는281개, 발 기준선≤3%는318개, alpha>0 기준 사각형 일치는29개였다. **외곽 잡음 조건 통과는0개**다. 개별 조건 통과를 종합 채택으로 계산하지 않았다.
- 원본 시트 9개와 원래 import 설정을 source 폴더에 보존했다. 게임의 9 PNG와 import는 최종적으로 이전 바이트 그대로다. 실제 게임은 원본을 계속 쓴다.
- 시트 조립 코드는 채택된 전체 셀만 같은 좌표에 복사하며, 합성 후 픽셀 일치를 검사한다. 이번에는 채택 셀이 없어 원본 파일을 그대로 유지했다.
- 제품 스크립트·데이터·씬 변경0. 0141s의1.4와0141 타격 효과, A 기본OFF 유지. 능력치·피해·쿨다운·충돌·저장 변경0.

## 4. 변경 파일

| 경로 | 변경 목적 | 상태 |
|---|---|---|
| `tools/v131_color_b_pipeline.py` | 원본 보존·좌표 프롬프트·프레임 검사·3회 제한·무보정 조립·출처·접촉 시트 | 완료 |
| `tools/run_v131_color_b_pilot.py` | 저장 격리·직렬 Godot·테스트·Windows EXE·수집 | 완료 |
| `tools/tests/V131ColorBPilotProbe.gd` / `.gd.uid` | 실제 유닛 설정·288개 포즈/피격 앵커·원본/B 비교 | 완료 |
| `tools/tests/V131ColorBPilotTest.tscn` | 직접 검사 진입점 | 완료 |
| `tools/tests/test_v131_color_b_pipeline.py` | 크기 변화·발 이동·알파 잡음·기존 반투명 효과·불투명 배경 등7검사 | 완료 |
| `assets/source/imagegen/v131_color_b_pilot/` | 원본9·생성본27·프롬프트27·import원본9·출처/검사/실패/시간/manifest 등78파일 | 완료, 생성본 전부 미채택 |
| `docs/handoff/V131_COLOR_B_PILOT_2026-10-20.md` / `CURRENT.md` | 결정·증거·실패 및 사용자 확인 경계 | 완료 |

세부 파일은 [manifest](../../assets/source/imagegen/v131_color_b_pilot/manifest.json)와 본 문서 말미 전체 목록을 따른다. tmp의 캡처/참조/EXE/PCK/프로필은 커밋하지 않는다.

## 5. 그래픽 및 오디오 자산

- GPT 내부 이미지 생성 사용 여부: 예. 다른 서비스·API·로컬 색보정·배경 제거 없음.
- 생성 모델: GPT internal image generation
- 생성 원본·원본 보존·프롬프트: `assets/source/imagegen/v131_color_b_pilot/{actor}-{SE|NE}-{original.png|attempt1.png|attempt2.png|attempt3.png|attemptN.txt}`
- [SOURCE.md](../../assets/source/imagegen/v131_color_b_pilot/SOURCE.md): 같은 폴더의 변경 이미지36개가 Source image path에 각각 정확히1번 연결되며 기존 런타임9경로도 Runtime image path에 명시했다.
- [기계 검사 전체](../../assets/source/imagegen/v131_color_b_pilot/gate-report.json), [원본 유지144프레임](../../assets/source/imagegen/v131_color_b_pilot/fallback-frames.csv), [2·3차 생성 지연](../../assets/source/imagegen/v131_color_b_pilot/generation-timings.json).
- 후처리: 생성본은 바이트 그대로 보존. 코드의 RGB/알파 필터·마스크 덮어쓰기·리사이즈·실루엣 정합·워핑 없음. 검사 과정의 마스크 팽창은 거리 측정용 배열이며 이미지 파일에 적용하지 않는다.
- 앵커는 제품의 alpha>0 사각형·실제 선형 샘플링 머리 위치·피벗·표시 크기·이름표·HP바 위치를 원본과 비교한다. 0보다 큰 극저알파 때문에 기준점이 커지는 문제를 IoU만으로 놓치지 않는다.
- 오디오 변경 없음.

### 자동 채택 기준과 가정

- 실루엣: 셀의 원래 좌표에서 alpha≥128 교집합/합집합 ≥.92. best-fit 이동/확대 없음.
- 높이 및 발: alpha≥128 바운딩박스 높이와 하단 오차를 원본 높이로 나누어 각각≤.03.
- 외곽 잡음: alpha1..31이 원본 alpha>0 지지 영역과 후보 alpha≥128 영역 **양쪽에서2px보다 멀리** 있는 새 픽셀. 한도 `max(8, round(원본 solid 면적×0.001))`.
- 이 잡음 한도와1..31/2px 정의는 사용자에게 고정 숫자가 없었던 항목의 이번 파일럿 가정이다. 원본의 의도된 반투명 효과는 잡음으로 판정하지 않는다. 원본 자기 대조144/144 PASS.
- alpha>0 used rect는 정확히 같아야 한다. 제품이 여기서 크기와 앵커를 계산하므로 고체 실루엣만 비슷한 그림을 채택하지 않는다.
- native RGBA·원본 시트/셀 크기·순서·개수·애니메이션 속도/loop/margin·import 유지. 실제 게임 앵커 검사는 별도로 시행했다.
- 기준을 낮추거나 생성 알파를 코드로 정리해 합격시키지 않았다.

## 6. 테스트 및 실제 EXE

| 검수 명령/방법 | 결과 | 근거 |
|---|---|---|
| `python -m unittest discover -s tools/tests -p test_v131_color_b_pipeline.py` | 7 PASS | 콘솔 요약, 테스트 코드 |
| `python tools/v131_color_b_pipeline.py finalize` | 후보432 FAIL → 원본144 유지, 최종 셀 픽셀/9import 일치 PASS | source의gate-report/fallback CSV |
| 원본 자기 대조 | 144/144 PASS | 원본과 동일한 입력이 잡음 검사로 거부되지 않음 |
| `python tools/run_v131_color_b_pilot.py test` | 1,294 PASS·오류/경고0 | `tmp/v131_color_b/v131_scale-pilot-test.json` 및 격리profile의pilot-result |
| `... related` | 유닛 크기70 + 타격572 =642 PASS·오류/경고0 | `v131_scale-v131_feel-pilot-*.json` |
| `... prepare` / `... export` | Windows release export0·오류/경고0 | `tmp/v131_color_b/export.json` |
| `... launch --manual`, Computer Use F6/F10 | 실제 EXE1,306 PASS·종료0·오류/경고0 | `pilot-result.json`, `v131_scale-pilot-exe.json` |
| `... import` | 종료0·오류0·기존 누락UID 경고123 | `import.json`, 대상 외 자동생성UID124개만 제거 기록 |
| Python 구문·`git diff --check` | PASS | 로컬 검사 |
| 새 이미지 출처 매핑 | 변경 PNG36개·누락/중복0 | SOURCE.md 고정 필드 대조 |
| 요청 정책 검사 | 최종 문서 커밋 후 아래 결과 기록 | `tmp/v131_color_b/policy-final.log` |
| 전체 회귀/전체 플레이/별도 검수 에이전트 | NOT_REQUESTED | 미실행 |

- 실제 EXE: Vulkan/Forward+/RTX3060Ti, 창900×506, 논리1920×1080, 기본1.4배, 타격 효과ON. 같은 정지6종·공격F3·탐험가 피격을 원본/B에서 비교했다. 별도 자연 전투·성능 측정으로 확대 해석하지 않는다.
- [원본 캡처960×540](../../tmp/v131_color_b/pilot-original.png), [B 슬롯 캡처960×540](../../tmp/v131_color_b/pilot-B.png), [6종 전 애니·SE/NE 접촉 시트960×792](../../tmp/v131_color_b/all-animations-contact.png).
- **B 슬롯도 원본 유지다. 두 캡처는 새 원화가 성공적으로 연결됐다는 증거가 아니다.** 최종9PNG/import가 원본 바이트와 같아서 생성 마감 전 확보한 이 EXE 비교가 최종 원본 유지 상태에도 유효하다.
- 144개 고유 프레임×일반/피격 =288개 원본/B 포즈 상태의 크기·피벗·머리·이름표·HP바 앵커 일치. 기본1.4와타격효과ON, HP/ATK/DEF/공격 간격/쿨다운/위치 스냅샷 일치.
- 사용자 세이브 수정0: APPDATA/LOCALAPPDATA는 `tmp/v131_color_b/profiles/`, 테스트 프로필명은v131_scale/v131_feel을 포함하며 `MAWANG_DISABLE_STEAM=1`.
- Godot/게임 작업당1개, 종료0개 확인. export 중 launch를 한 차례 요청했으나 직렬 가드가 차단했고 export 종료 후 정상 실행했다.
- 초기 fixture의 타입 추론 오류와 부팅 뒤 창 크기를 바꿔 생긴 UI 참조 오류는 fixture만 수정해 재검증했다. related 검사 첫 프로필 이름은 격리 가드에 막혔고 v131_feel 이름으로 수정 후70+572 PASS. 제품 수정 없음.
- 직접 이미지 열람13장, 전부 최대960px: 이전후보/GIF 합본1 + 원본 참조9 + 실제 EXE2 + 전애니 접촉 시트1. 생성 대형파일은 기계 검사만 했다.

### 정책 CI용 최종 승인 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 17953073df59dd4d91e3153c4bd05d304b21ec15
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..17953073df59dd4d91e3153c4bd05d304b21ec15
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

TARGETED_PASS는 도구·거부/원본유지·기존게임 표적검사에만 적용한다. 신규 B 자산 채택 및 전체 사용자 목표는 미완료(partial)다.

## 7. 미해결 항목과 위험

- **B 원화 실게임 연결 미완료.** 모든 후보가 알파 잡음 조건을 초과했고 대부분 실루엣/앵커도 미달했다. 실루엣 IoU 최고값만으로 채택하면0146a 문제를 다시 넣는다.
- 기존 렌더/판정/세이브를 바꿔 이를 숨기지 않았다. 색감 취향 판단으로 외형·알파 실패를 대체하지 않는다.
- 원본은 통과하지만 생성본은 불합격인 검사를 유지했다. 정확한 알파·실루엣을 보존하는 생성 방법이 확보되어야 후속 채택을 기대할 수 있다.
- 전체 기능/밀집 전투/전체캠페인 검수 미실행. 적의 신규 NE 그림은 없으며 기존 방향공용 유지다.

## 8. 나머지51종 추정과 다음 작업

- 대상: 남은21몬스터×SE/NE +30적 공용 =72논리시트, 현재목록의 고유 경로71개.
- 같은 최대3회 방식이면213~216회 생성. 이번 툴 요청 지연은2차145~622초,3차44~323초로 동시 요청 대기열을 포함한다. 이를 합산해 순수 생성 시간으로 보지 않는다. 묶음당 처리량은 대략 호출당40~70초 수준이었다.
- **예상 총3~6시간**(생성약2.4~4.2시간 +검사/조립/EXE확인여유). 계정 대기열과 실제 재생성 횟수에 따라 달라진다. 비용 금액은 내부 도구가 제공하지 않아 추정하지 않았다.
- 관측 실패율: 후보432/432 =100%, 3회 뒤 원본유지144/144 =100%, 성공종0/6. 독립 표본이 아닌 동일6종의 반복 생성이라51종의 통계적 보장으로 사용할 수 없다. 이 방법 그대로면 매우 높은 원본 유지율을 예상하며 일괄 실행을 시작하지 않았다.

1. 헤드가 이 실패 근거와 생성기 알파·실루엣 보존 방식 개선 방향을 검토한다. **사용자 확인 대기.**
2. 현재 외형/알파 기준과 image_gen 전용 조건을 사용자 결정 없이 완화하지 않는다. 새 접근이 승인되면 같은 gate와 실제 앵커 검사로 소수 재검증한다.
3. 51종 일괄 생성·0142 이후·0135/0136/0137·push/main/Steam을 자동 진행하지 않는다.

## 9. 작업 트리 상태

시작 clean. 제품/도구/출처84파일은 영어 로컬커밋 `d6c73e41`, 이 문서/CURRENT2파일만 후속 로컬 문서 커밋. 대상 외 생성UID124개는 선택한 작업트리 안에서만 명시적으로 제거했고 증거는tmp에 남겼다. 기존 변경·다른 작업트리·사용자 저장0. 외부 푸시/PR/태그/main변경0. 캡처/참조/프로필/EXE/PCK는 `tmp/v131_color_b/`에만 있다.

## 10. 종료 체크리스트

- [x] 6종×실제 방향×16포즈의 원본 참조·최대3회 생성
- [x] 자동검사·실패 프레임 목록·원본 및 import 보존
- [x] 생성본/프롬프트/SOURCE.md 함께 로컬 커밋
- [x] 실제 EXE·동일장면2캡처·전애니1접촉 시트
- [x] 1.4·타격 효과·수치/앵커 표적검증·사용자저장격리
- [x] 전체검수 NOT_REQUESTED 및 후보FAIL/전체partial 명시
- [x] CURRENT 갱신·로컬커밋·외부금지 경계 기록
- [ ] B 재채색 이미지 실제 게임 채택
- [ ] 사용자 확인

## 전체 변경 경로

제품·도구·출처 커밋84파일과 종료 문서2파일이다.


```text
assets/source/imagegen/v131_color_b_pilot/.gdignore
assets/source/imagegen/v131_color_b_pilot/SOURCE.md
assets/source/imagegen/v131_color_b_pilot/explorer-SE-attempt1.png
assets/source/imagegen/v131_color_b_pilot/explorer-SE-attempt1.txt
assets/source/imagegen/v131_color_b_pilot/explorer-SE-attempt2.png
assets/source/imagegen/v131_color_b_pilot/explorer-SE-attempt2.txt
assets/source/imagegen/v131_color_b_pilot/explorer-SE-attempt3.png
assets/source/imagegen/v131_color_b_pilot/explorer-SE-attempt3.txt
assets/source/imagegen/v131_color_b_pilot/explorer-SE-original.import.txt
assets/source/imagegen/v131_color_b_pilot/explorer-SE-original.png
assets/source/imagegen/v131_color_b_pilot/fallback-frames.csv
assets/source/imagegen/v131_color_b_pilot/gate-report.json
assets/source/imagegen/v131_color_b_pilot/generation-timings.json
assets/source/imagegen/v131_color_b_pilot/goblin-NE-attempt1.png
assets/source/imagegen/v131_color_b_pilot/goblin-NE-attempt1.txt
assets/source/imagegen/v131_color_b_pilot/goblin-NE-attempt2.png
assets/source/imagegen/v131_color_b_pilot/goblin-NE-attempt2.txt
assets/source/imagegen/v131_color_b_pilot/goblin-NE-attempt3.png
assets/source/imagegen/v131_color_b_pilot/goblin-NE-attempt3.txt
assets/source/imagegen/v131_color_b_pilot/goblin-NE-original.import.txt
assets/source/imagegen/v131_color_b_pilot/goblin-NE-original.png
assets/source/imagegen/v131_color_b_pilot/goblin-SE-attempt1.png
assets/source/imagegen/v131_color_b_pilot/goblin-SE-attempt1.txt
assets/source/imagegen/v131_color_b_pilot/goblin-SE-attempt2.png
assets/source/imagegen/v131_color_b_pilot/goblin-SE-attempt2.txt
assets/source/imagegen/v131_color_b_pilot/goblin-SE-attempt3.png
assets/source/imagegen/v131_color_b_pilot/goblin-SE-attempt3.txt
assets/source/imagegen/v131_color_b_pilot/goblin-SE-original.import.txt
assets/source/imagegen/v131_color_b_pilot/goblin-SE-original.png
assets/source/imagegen/v131_color_b_pilot/imp-NE-attempt1.png
assets/source/imagegen/v131_color_b_pilot/imp-NE-attempt1.txt
assets/source/imagegen/v131_color_b_pilot/imp-NE-attempt2.png
assets/source/imagegen/v131_color_b_pilot/imp-NE-attempt2.txt
assets/source/imagegen/v131_color_b_pilot/imp-NE-attempt3.png
assets/source/imagegen/v131_color_b_pilot/imp-NE-attempt3.txt
assets/source/imagegen/v131_color_b_pilot/imp-NE-original.import.txt
assets/source/imagegen/v131_color_b_pilot/imp-NE-original.png
assets/source/imagegen/v131_color_b_pilot/imp-SE-attempt1.png
assets/source/imagegen/v131_color_b_pilot/imp-SE-attempt1.txt
assets/source/imagegen/v131_color_b_pilot/imp-SE-attempt2.png
assets/source/imagegen/v131_color_b_pilot/imp-SE-attempt2.txt
assets/source/imagegen/v131_color_b_pilot/imp-SE-attempt3.png
assets/source/imagegen/v131_color_b_pilot/imp-SE-attempt3.txt
assets/source/imagegen/v131_color_b_pilot/imp-SE-original.import.txt
assets/source/imagegen/v131_color_b_pilot/imp-SE-original.png
assets/source/imagegen/v131_color_b_pilot/manifest.json
assets/source/imagegen/v131_color_b_pilot/selen_trainee_paladin-SE-attempt1.png
assets/source/imagegen/v131_color_b_pilot/selen_trainee_paladin-SE-attempt1.txt
assets/source/imagegen/v131_color_b_pilot/selen_trainee_paladin-SE-attempt2.png
assets/source/imagegen/v131_color_b_pilot/selen_trainee_paladin-SE-attempt2.txt
assets/source/imagegen/v131_color_b_pilot/selen_trainee_paladin-SE-attempt3.png
assets/source/imagegen/v131_color_b_pilot/selen_trainee_paladin-SE-attempt3.txt
assets/source/imagegen/v131_color_b_pilot/selen_trainee_paladin-SE-original.import.txt
assets/source/imagegen/v131_color_b_pilot/selen_trainee_paladin-SE-original.png
assets/source/imagegen/v131_color_b_pilot/slime-NE-attempt1.png
assets/source/imagegen/v131_color_b_pilot/slime-NE-attempt1.txt
assets/source/imagegen/v131_color_b_pilot/slime-NE-attempt2.png
assets/source/imagegen/v131_color_b_pilot/slime-NE-attempt2.txt
assets/source/imagegen/v131_color_b_pilot/slime-NE-attempt3.png
assets/source/imagegen/v131_color_b_pilot/slime-NE-attempt3.txt
assets/source/imagegen/v131_color_b_pilot/slime-NE-original.import.txt
assets/source/imagegen/v131_color_b_pilot/slime-NE-original.png
assets/source/imagegen/v131_color_b_pilot/slime-SE-attempt1.png
assets/source/imagegen/v131_color_b_pilot/slime-SE-attempt1.txt
assets/source/imagegen/v131_color_b_pilot/slime-SE-attempt2.png
assets/source/imagegen/v131_color_b_pilot/slime-SE-attempt2.txt
assets/source/imagegen/v131_color_b_pilot/slime-SE-attempt3.png
assets/source/imagegen/v131_color_b_pilot/slime-SE-attempt3.txt
assets/source/imagegen/v131_color_b_pilot/slime-SE-original.import.txt
assets/source/imagegen/v131_color_b_pilot/slime-SE-original.png
assets/source/imagegen/v131_color_b_pilot/thief-SE-attempt1.png
assets/source/imagegen/v131_color_b_pilot/thief-SE-attempt1.txt
assets/source/imagegen/v131_color_b_pilot/thief-SE-attempt2.png
assets/source/imagegen/v131_color_b_pilot/thief-SE-attempt2.txt
assets/source/imagegen/v131_color_b_pilot/thief-SE-attempt3.png
assets/source/imagegen/v131_color_b_pilot/thief-SE-attempt3.txt
assets/source/imagegen/v131_color_b_pilot/thief-SE-original.import.txt
assets/source/imagegen/v131_color_b_pilot/thief-SE-original.png
tools/run_v131_color_b_pilot.py
tools/tests/V131ColorBPilotProbe.gd
tools/tests/V131ColorBPilotProbe.gd.uid
tools/tests/V131ColorBPilotTest.tscn
tools/tests/test_v131_color_b_pipeline.py
tools/v131_color_b_pipeline.py
assets/source/imagegen/v131_combat_feel/SOURCE.md
docs/handoff/V131_COLOR_B_PILOT_2026-10-20.md
docs/handoff/CURRENT.md
```
