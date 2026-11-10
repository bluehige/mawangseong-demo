# V131 스프라이트 재제작 파일럿 2단계

**사용자 확인 대기.** 고브·핀·다리 트롤의 SE/NE 전 애니메이션을 게임에 연결했다. 바이블은 사용자 10/20 17:23 승인을 적용했다. 이 문서는 0147a의 바이블 승인 대기·등분 실패·source-only 정책 실패 상태를 이번 파일럿 범위에서 대체한다. 나머지 54종 제작이나 출시는 자동 진행하지 않는다.

## 1. 메타데이터

- 작성일: 2026-10-20 KST. 목표 버전 1.3.1. 공개 버전·manifest 변경 없음.
- WORKSTREAM_ID: V131_REDRAW_PILOT_ANIM_0147B
- 생성 브랜치: `codex/v131-art`, 연결·검증 브랜치: `codex/v131`.
- 작업트리: `C:/Users/blueh/Desktop/진행중인프로젝트/codex/마왕성/worktrees/{v131-art,v131}`.
- 기준 SHA: `0031361f6452540a25307df854601c19ed05b71f`.
- art의 v131 도구 병합은 시작 전에 `9a13ae9f`에 완료돼 있어 재병합 명령은 Already up to date였다.
- 아트 커밋: `c5ab283e`. v131 연결 merge commit: `21f5e1f7`.
- 마지막 제품·도구·검증 커밋 SHA: 1caaee984232f19d547573291c604b9d2287dce9
- 마지막 문서 커밋 SHA는 `git log -1`로 확인한다. 검증 SHA 이후 docs/handoff 문서만 변경한다.
- local main/origin/main: `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`. v1.2.5: `f757ffa9f9e962158f2123856c8568a3163ecb6c`.
- main 정책·CURRENT 확인. 원격 조회/fetch 없이 서버 최신성 미확정. 사용자 지정 두 브랜치 범위에서 작업했다.
- 영어 로컬 커밋만. push·PR·태그·main·Steam·사용자 저장 수정 없음.

## 2. 목표와 범위

계획서 `C:/Users/blueh/Desktop/진행중인프로젝트/_orchestra/plans/FUTURE_SPRITE_REDRAW_PLAN.md`, 0147a 인계, 0143 시각 메타데이터 도구를 사용했다. 시작 시 art에 있던 중단 잔여 38개 원본·조립/검증 도구를 보존해 이어받았으며, 이번 실행에서 트롤 5줄을 GPT image_gen으로 추가 생성했다. 기존 파일 주체 확인 질문에는 답변이 없었으나, 실행 프로세스가 없고 장시간 변경이 없는 중단 작업이라는 근거로 지정 범위 내에서 계속했다.

전체 캠페인·전체 플레이·별도 전체 검수는 NOT_REQUESTED다. 교전·저장·B01·명령·타격감 회귀와 지정 장면 EXE·전투시간 비교만 실행했다.

## 3. 완료 내용

- 3종 × 2방향 × 6동작 = 36줄, 168프레임. idle4/move6/attack6/skill6/hit2/death4.
- 런타임 시트 6장, 각 1536×1536/6열6행, 칸 256×256, pivot `[128,232]`.
- 알파 연결 영역으로 각 몸체를 찾고 주변 픽셀을 한 프레임에만 배정했다. 등분 자르기를 사용하지 않는다. 합성 회귀에서 가로 경계가 겹치는 무기·몸체도 이웃 조각 없이 분리하며 연결된 이웃·잘린 원본을 거부한다.
- 한 줄 공통 배율로 조립하고 칸 중앙·불투명 실루엣 바닥 y=232에 배치했다. death의 기준은 쓰러진 몸의 접지면이다.
- 미세 알파 1~8→0만 크기 조정 전후 적용. Lanczos 크기 조정·위치 조립을 기록했다. 원본 PNG 바이트 보존, 로컬 배경 제거·재채색·수작업 재그리기 없음.
- 트롤 공격은 판자를 머리 옆으로 들었다가 크게 아래로 내리친다. SE 초기+재생성3회 중 마지막 attempt4가 높이 편차 9.29%로 통과했다. NE도 같은 동작 원칙으로 9.29% 통과했다.
- `redraw_profiles.<species>.enabled: false` 한 줄과 재기동으로 종별 원작 복귀. 기존 `units` 57종 자료는 변경 전 JSON과 완전히 같으며 원작 시트 6개를 source 폴더에도 바이트 그대로 보존했다.
- SE/NE의 오른쪽 기준 방향을 새 프로필에서 읽도록 표시용 flip을 분기했다. 구형 프로필은 기존 방향 규칙을 사용한다.
- 표시 높이 고브/핀 134.4, 트롤 154.56, HP 오프셋 `[0,-6]`, 이름 오프셋 `[3,-22]`: 기존 1.4배 기준 유지.
- 공격 F1/F2 예비, F3 타격, F4/F5/F6 후딜. 시간 `[.08,.08,.06,.06,.06,.08]`로 160ms 접촉·420ms 공격 구간 유지. 공격 fps 12.5, idle5/move10/skill12/hit11.111/death7.
- 판정·피해·쿨다운·사거리·이동·저장 형식·스토리·밸런스 데이터 변경 없음.

## 4. 변경 파일

| 경로 | 목적 |
|---|---|
| `assets/source/imagegen/v131_redraw/{species}/pilot2/` | 생성 원본43개·프롬프트·알파/조립 감사 |
| 같은 종 폴더의 `SOURCE.md`, `PILOT1_PROVENANCE.md`, `legacy-SE/NE.png` | 갱신 출처·과거 출처 기록·원작 보존 |
| `assets/source/imagegen/v131_redraw/{PILOT2.md,pilot2-directions.json}` | 규격·재현 방법·방향 메타데이터 |
| `assets/sprites/v131_redraw_pilot2/` | 시트6장과 import 설정 |
| `data/unit_visual_profiles.json` | 원작 자료 보존 + 새 프로필3종 |
| `scripts/units/{UnitVisualProfiles,ApprovedBattleUnit}.gd` | 종별 복귀 플래그·신규 방향 표시 |
| `tools/run_v131_redraw_{pilot,verify}.py` | 조립·출처 생성·직렬 검증·EXE/GIF/시간 비교 |
| `tools/tests/V131RedrawPilot*`, `test_redraw_pilot_assembly.py` | 직접·조립 회귀·실제 EXE 캡처 |
| 본 인계·CURRENT | 결과·다음 단계 |

## 5. 그래픽 출처와 품질

생성 모델: GPT internal image generation. 모든 추가 호출은 `transparent_background=true`, 승인 바이블과 넓은 gutter 가이드를 참조했다. 기존 38개를 포함한 pilot2 원본43개 모두 실제 알파 min0/max250이상이다. 원본·프롬프트·해시·분할 경계·배율·알파 정리 수는 종별 `pilot2/assembly-audit.json` 및 로컬 `asset-checks.json`에 있다.

출처는 `write_imagegen_source.py`의 render/validate_policy로 작성했다. 세 SOURCE.md의 실제 정책 자가 검증 PASS. pilot1의 런타임 N/A 기록은 PILOT1_PROVENANCE.md로 보존하고, 바이블·과거 미채택 공격 시험·새 원본·원작 보존 사본·실제 런타임 경로를 현재 SOURCE에 정확히 한 번씩 연결했다. 원작 보존 사본의 생성 날짜를 이번 신규 생성으로 주장하지 않는다. 이전 세션 프롬프트의 끝 공백은 정책상 text에서 정리하고 원문 문자열을 exact-prompt-text.json에 보존했다.

QA 기준: idle/move 높이 편차≤4%, attack≤12%, 발 오차≤3px, 셀 경계0, 정리 후 저알파 잡음0, 승인 7색 대비 평균 최근접 RGB 거리≤75. skill/hit/death는 의도된 포즈 높이 변화를 수치로 보고한다. 팔레트 거리는 정체성 판단의 대체물이 아니다. 원본에서 이미 사라진 바깥 픽셀을 복원했다고 주장하지 않는다.

최종 36줄 모두 PASS. 선택 후보의 발 오차0·셀 경계0·저알파 외곽 잡음0·이웃 몸체 픽셀0·미배정 픽셀0. 색 거리 최대50.63. 최종 미달 목록은 비어 있다.

실패 후보: 핀 NE skill1(떨어진 조각), 트롤 SE idle1(높이5.43%), 트롤 SE attack1(몸체 누락), attack2(높이25.82%), attack3(높이30.60%). 43후보 중 실패5개(11.63%); 첫 후보 미달3/36줄(8.33%); 추가 호출7/36(19.44%). 현 조립기로 두 추가 대안 후보도 통과하며 재생성 이력은 모두 보존했다.

## 6. 검증

| 검사 | 결과 | 근거 |
|---|---|---|
| 줄별 sprite_sheet_qa.inspect + 연결 영역 검사 | 36줄/168프레임 PASS | `rows/`, `row-summary.json`, 종별 assembly-audit |
| 조립 회귀 unittest | 4 PASS | `test_redraw_pilot_assembly.py` |
| 기존 시각 도구 unittest | 8 PASS | `test_sprite_visual_tools.py` |
| 새 프로필 직접 검사 | 599 PASS·오류/경고0 | `v131_scale-v131_feel-V131RedrawPilotTest.{log,json}` |
| 교전/저장/B01/명령 | 244/212/172/236 PASS | `v130r_engage-redraw`, `v130_m6-redraw`, `v130r_b01-redraw`, `v130r_commands-redraw` |
| 타격감/크기/이펙트/스킬/접촉/오디오 | 572/70/812/155/23/43 PASS | 같은 폴더 회귀 로그 |
| 회귀 합계 | 2,539 PASS·최종 오류/경고0 | 위 10종 |
| 원작 프로필·원작 보존 | 57종 JSON 동일, 시트6개 해시 동일 | `asset-checks.json` |
| Windows release export | 전/후 종료0·오류/경고0 | `export-{before,after}.json` |
| 실제 EXE | 전/후12검사씩 PASS, 캡처48장씩, 종료0·오류/경고0 | `v131_feel-exe-*`, `before.gif`, `after.gif`, `comparison.gif` |
| 고정 전투시간 | 4일 전후 완전 동일·8회 완주·오류0 | `duration-before.json`, `duration-after.json`, `comparison.json` |
| 저장소 정책 | PASS·출처 오류0, 163 final files/10 commits 검사 | `policy.log` |
| 전체 캠페인/전체 플레이/별도 전체검수 | NOT_REQUESTED | 미실행 |

EXE는 실제 게임 지도·유닛·HP 표시를 같은 위치·카메라·동작 시점으로 캡처했다. 캡처마다 960×540, 접촉 시트 768×888. 이번 직접 이미지 열람은 바이블/가이드2 + 전 애니 시트6 + EXE2 = 10장, 모두 최대960px 이하다. 생성 원본을 대형 이미지로 직접 열지 않았다. GIF는 17.5ms 간격의 시뮬레이션 표본을45ms로 보여주는 약2.57배 느린 재생이며 SE/NE 각24프레임이다.

전투시간은 보관된 동일 진입 스냅샷·시드130401·60Hz·배속1로 DAY1/10/20/30을 각각 독립 프로세스에서 비교했다. 시간 검사만 기존 FastUnit으로 반복적인 화면 위치 계산을 생략했으며 전투 계산·프로필·타격 시계는 유지했다. 실제 그림 렌더는 별도 EXE 검사다. DAY1 19.233333초/1,154단계, DAY10 63.6초/3,816단계, DAY20 114.066667초/6,844단계, DAY30 173.35초/10,401단계로 전후 완전히 같고 모두 승리했다. 재제작 EXE 소스7경로도 작업트리와 해시가 일치한다. 짧은 고정 표본으로 전체 밸런스나 모든 장비 성능을 보장하지 않는다.

검사 중 조치: 직접 테스트의 battle_runtime 없는 HP 초기화 문제를 표시 전용 fixture로 수정했다. 이동 전 경로를 가리킨 QA junction을 현재 경로로 복구했다. 캡처 autoload와 시간 장면의 동시 GameRoot 사용, 여러 날 연속 복원 시 해제된 표시 객체 참조는 검사 도구에서 각각 분리했다. 제품의 전투 코드는 바꾸지 않았다. 첫 import의 누락 UID 캐시 재생성 경고125개는 기록하고, 이때 만든 관련 없는 UID125개만 정리했다. 시간 검사 종료의 기존 ObjectDB 누수 경고는 DAY1/20/30 전후 각각1건, DAY10은0건이다. 관련 직접 검사·회귀·EXE·최종 export에는 경고0이다.

### 정책 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 1caaee984232f19d547573291c604b9d2287dce9
- Review range: 0031361f6452540a25307df854601c19ed05b71f..1caaee984232f19d547573291c604b9d2287dce9
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 7. 남은 54종 예상

648줄·약3,024프레임이다. 파일럿의43/36 호출 비율을 적용하면 약774호출이며 계획 범위는700~900호출, 직렬 생성30~90초/호출 가정으로 생성 자체 약6~23시간이다. 검수·재생성·연결을 포함해3~5근무일을 예상한다. 대상3종만의 표본이므로 전체 실패율 예측의 신뢰도는 제한적이다. 실패율은 위 첫 후보8.33%/후보11.63%를 구분해 사용하고, 각 줄 최대3회 재생성을 유지한다.

## 8. 다음 순서

1. **사용자 확인 대기**: comparison.gif와3종 SE/NE 접촉 시트에서 정체성·동작·화면 크기를 확인한다.
2. 헤드가 파일럿 수용 여부와54종 묶음 제작 시작을 결정한다. 자동 추가 생성·출시 없음.
3. 복귀가 필요하면 해당 종 enabled만false로 바꾸고 관련 검사 후 새 커밋한다. 원작 자료/시트는 보존돼 있다.

## 9. 종료 상태

- v131 기존 미추적 `assets/ui/kit/surface.gdshader.uid` 보존. art의 기존 `assets/fonts/NotoSansCJKkr-Regular.otf.import` 변경 보존, 커밋에 섞지 않았다.
- 결과: `tmp/v131_redraw/pilot2/`의 GIF·접촉 시트·로그·JSON·격리 프로젝트·EXE. tmp/build 산출물 커밋 없음.
- 모든 엔진/EXE는 이 작업 안에서 직렬1개. 검증 종료 시 이 작업 소유 엔진/EXE 0개. 다른 작업트리 프로세스는 제어하지 않는다.
- 사용자 APPDATA/LOCALAPPDATA 대신 tmp 하위 격리 프로필, `MAWANG_DISABLE_STEAM=1`. 사용자 저장 파일 접근/수정 없음.
- 원격 push/fetch/PR/태그/main·Steam 조작0. 문서 종료 커밋 후 정책·상태를 확인한다.

## 10. 종료 체크

- [x] 승인 바이블·공통 규격·전 애니 제작·게임 연결
- [x] 잘림 방지·알파 감사·원본/출처·원작 복귀 수단
- [x] 직접/관련 회귀·실제 EXE 비교·고정 전투시간 측정
- [x] 관련 없는 기존 변경 보존·로컬 영어 커밋
- [x] 전체 검수 NOT_REQUESTED·사용자 확인 대기
- [x] 최종 정책/종료 상태 기록

## 11. 최종 확인

최초 인계 커밋 `47259e53` 이후 `ValidateRepositoryPolicy.ps1 -BaseRef 0031361f6452540a25307df854601c19ed05b71f -HeadRef codex/v131`가 **PASS (163 final files, 10 commits inspected)**다. 실제 SOURCE 필드 검사를 포함하며 출처 오류0이다. 검증 SHA `1caaee984232f19d547573291c604b9d2287dce9` 이후 제품/도구/자산 변경은 없다.

종료 시 Godot/비교 EXE 전체 프로세스0개를 확인했다. v131은 기존 미추적 shader UID만 남았고, art는 기존 font import 변경만 남았다. 빌드·GIF·접촉 시트·로그는 로컬 tmp에 있으며 커밋하지 않았다. [사용자 검토 안내](../../tmp/v131_redraw/pilot2/REVIEW.md)에 비교 GIF와6개 접촉 시트를 모았다. 이 최종 확인은 영어 로컬 문서 커밋으로만 추가한다.

**사용자 확인 대기.**
