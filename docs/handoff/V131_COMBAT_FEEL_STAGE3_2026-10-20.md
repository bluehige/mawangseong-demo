# V131 타격감 단계3 — 시각 메타데이터 엔진 / 사용자 확인 대기

## 1. 메타데이터

- 작성일: 2026-10-20 KST. 목표 버전1.3.1, 표시 버전·manifest 변경 없음.
- WORKSTREAM_ID: `V131_COMBAT_FEEL_STAGE3_VISUAL_METADATA`.
- 작업 브랜치/작업트리: `codex/v131`, `task-2/mawangseong-v131`.
- 시작 SHA: `3119da15e8c7cc090bb246ada1ffd775368f9ba1`.
- 기준 브랜치/SHA: `codex/v130-final`, `f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`.
- 마지막 제품·도구·검증 커밋: `ff8553dde03610783b663ec257200b1c55a01bf9`.
- 이후 커밋은 본 인계/CURRENT 문서만이다. 최종 문서 SHA는 `git log -1`로 확인한다.
- local main/origin/main: `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`, v1.2.5: `f757ffa9f9e962158f2123856c8568a3163ecb6c` 유지. 원격 조회·fetch 없이 서버 최신성은 미확정이다.
- 영어 로컬 커밋만. push·PR·태그·main·Steam·사용자 세이브 수정0.

## 2. 이번 세션 목표

사용자10/20 15:39 결정의 `FUTURE_SPRITE_REDRAW_PLAN.md` 3장1~6과 단계3 엔진 준비를 구현한다.
15:45 결정에 따라 기존 공격 그림의 타격 프레임 판독·그림 다듬기·공격 모션 보강은 제외한다.
기존57종과0141s의1.4배·강화 A를 보존하고 가상 종으로 새 규격을 검증한다.
전체 캠페인·전체 플레이·별도 전체 검수·밸런스·난이도·출시 작업은 요청 범위에 없다.

## 3. 완료한 작업

- `data/unit_visual_profiles.json`: **57종·81방향·1,296프레임**. 시트·격자·프레임 목록·fps·반복·0기반 타격/발사 프레임·프레임별 시간·pivot·표시 높이·HP/이름 오프셋을 선언했다. SE/NE·256/192칸·idle4/move6/attack6/skill6/hit2/death4와 예비2/타격1/후딜3을 표현한다.
- `UnitVisualProfiles`에서 선언된 시트/개별 PNG 프레임을 만들고 Unit의 두 프레임 빌더에 연결했다. 미등록 종·승급 그림은 구4×4/개별 그림 규칙을 유지한다. 프로필 캐시와 레거시 캐시는 구분한다.
- `ApprovedBattleUnit`은 프로필의 표시 높이·프레임별 본체·외곽선·발 기준을 사용한다. 기존 압축 아틀라스의 region/margin과 모션 정보를 보존한다. 전투 크기1.4배·상대 큰 종/보스 배율·192상한은 불변이다.
- 기존 HP의 서브픽셀 배치까지 보존하기 위해 `head_coverage`를 사전 선언 자료로 저장했다. 프로필 경로는 텍스처 알파 경계를 다시 추출하지 않으며 선언 커버리지를 투영한다. 새 시트는 커버리지 없이 선언 본체 위쪽을 머리 기준으로 사용한다. 텍스처 알파 읽기/경계 추출은 미등록 종의 대체 경로에만 남는다.
- 선택 슬롯 hit/death/vanish 지원. 없으면 기존 피격 변형/down을 사용한다. 새 death→vanish 시계는 표시만 진행하며 아군의 회복 가능 상태·적 보상·전투 판정 시점을 바꾸지 않는다.
- 기존57종의160ms 타격·420ms 공격 창과120ms 투사체 도착을 유지했다. 타격 위치를 그림에서 새로 판독하지 않고 기존0141 선언값을 옮겼다. `projectile_frame`은 메타데이터/검수 선언이며 중복 발사를 추가하지 않는다. 새 가상6프레임 예제는10fps의600ms 창·200ms 타격 위치를 읽는 별도 합성 검사다.
- `sprite_sheet_qa.py`: 높이 편차·발 기준·셀 테두리/잘림 위험·저알파 잡음·팔레트 거리·타격 프레임 선언 표(Markdown/JSON)와 최대960px 접촉 시트를 출력한다. 선택적 알파 정리는1~32의 임계값에 해당하는 알파만0으로 쓰고 RGB/다른 알파는 보존한다. 원본 덮어쓰기는 거부한다.
- `write_imagegen_source.py`: 원본/정확한 프롬프트/런타임의 실제 경로·중복 소유를 확인하고 필수 정책 필드의 SOURCE.md를 만든다. 실제 생성 날짜가 필수이며 기본 미리보기·명시적 쓰기·기존 문서 덮어쓰기 거부다. 알파 정리 전후 JSON 기록을 포함할 수 있다. 제품 Git을 건드리지 않는 임시 저장소에서 **실제 정책 검사기**로 자가 검증한다.
- 스토리·능력치·데미지·쿨다운·저장 형식·게임 난수 변경 없음.

## 4. 변경 파일

아래20개 제품/도구/검증 경로는 `ff8553dd`에 고정했다. 종료 문서는 본 파일과 `CURRENT.md`다.

| 경로 | 변경 목적 |
|---|---|
| `data/unit_visual_profiles.json` | 57종의 선언형 메타데이터와 고정된 형상 자료 |
| `scripts/units/UnitVisualProfiles.gd` | 프로필·프레임·커버리지 로딩 |
| `scripts/units/UnitVisualProfiles.gd.uid` | Godot 리소스 식별자 |
| `scripts/units/Unit.gd` | 프로필 기반 빌더·하위 호환·슬롯 선택 |
| `scripts/units/ApprovedBattleUnit.gd` | 선언 크기·발/머리 기준·SE/NE·HP 위치 |
| `scripts/ui/PortraitHealthBar.gd` | 선언된 이름표 오프셋 |
| `scripts/combat/V131CombatFeel.gd` | 선언된 공격 프레임 시간과 타격 위치 |
| `scripts/combat/V131CombatEffects.gd` | 선택적 death/vanish 표시 시계 |
| `tools/sprite_sheet_qa.py` | 검수 표·접촉 시트·알파 정리 감사 |
| `tools/write_imagegen_source.py` | 출처 생성·실제 정책 자가 검증 |
| `tools/run_v131_stage3.py` | 격리 기준 추출/이관/직렬 검사/export/EXE/비교 |
| `tools/tests/V131VisualProfileInventory.gd` | 변경 전 형상·픽셀·자세 추출 |
| `tools/tests/V131VisualProfileInventory.tscn` | 기준 추출 진입점 |
| `tools/tests/V131VisualProfilesTest.gd` | 57종·새 규격·하위 호환·선택 슬롯 검사 |
| `tools/tests/V131VisualProfilesTest.tscn` | 직접 검사 진입점 |
| `tools/tests/V131VisualProfileExeProbe.gd` | 실제 Windows EXE 장면/앵커/FPS |
| `tools/tests/V131VisualProfileExeProbe.gd.uid` | Godot 리소스 식별자 |
| `tools/tests/fixtures/unit_visual_redraw_example.json` | 가상 종의 새192/256 규격 예제 |
| `tools/tests/test_sprite_visual_tools.py` | 측정·정리·출처/정책/CLI 검사 |
| `docs/design/v131/UNIT_VISUAL_PROFILES.md` | 스키마와 후속 제작·검수 사용법 |

## 5. 그래픽 및 오디오 자산

- 새 게임 이미지·오디오 생성0, image_gen 호출0, 기존 게임 그림 수정0. 이번 작업은 그림 없는 엔진 준비다.
- 새 게임 원본/프롬프트/SOURCE.md 대상은 없다. 기존 단계2 출처20개 path 필드는 보존했다.
- 허용된 미세 알파 정리는 QA 도구의 **합성 테스트 배열**에서만 실행했다. CLI 예제28개 저알파 픽셀의 전후 통계·해시는 `tmp/v131_feel/stage3/tool-cli/result/report.json`에 있다. 런타임 그림에는 적용하지 않았다.
- 접촉 시트는 QA 출력이며 게임 자산이 아니다. metadata의 커버리지는 기존 형상/HP 배치 선언 자료이며 신규 그림이 아니다.

## 6. 테스트 및 검수

| 검사 | 최종 결과 | 근거 |
|---|---|---|
| `python tools/run_v131_stage3.py inventory` / `migrate` | 변경 전 SHA의 격리 렌더러에서57종·12,960자세 추출, binary64 표시 높이 정밀도 보존 | `tmp/v131_feel/stage3/legacy-inventory.json` |
| `python tools/run_v131_stage3.py test` | **68,500 PASS**, 오류/경고0. 1,296프레임 이미지 바이트·선언 커버리지·fps/반복·160ms·12,960자세의 크기/회전/발/본체/머리·새192/256칸·death/vanish·미등록 대체 | `profile-test.json`, `v131_scale-V131VisualProfilesTest.{log,json}` |
| `python tools/run_v131_stage3.py related` | 교전244·저장212·B01 172·명령236·0141 572·1.4배70·단계2 812 = **2,318 PASS**, 최종 오류/경고0 | 같은 폴더의7개 회귀 로그/JSON; 원래 도구의 `tmp/v130r_engage/unit/checks.json`, `tmp/v130r_commands/stage3/checks.json` 등 |
| `python -m unittest discover -s tools/tests -p test_sprite_visual_tools.py` | **8 PASS**. 측정/빈 프레임/누락·잘못된 타격/알파·RGB 보존/경로·중복·버전/실제 정책의 정상·누락 출처/CLI 미리보기·쓰기·덮어쓰기 거부 | `python-tools-result.json` |
| QA CLI / `--clean-alpha 8` |28프레임 표/JSON/768×888 접촉 시트·원본 보존·전후 해시 생성 | `tool-cli/result/` |
| Windows release export | 전/후 종료0·오류0. 최종 후 export는 기존 `surface.gdshader` UID 캐시 재생성 경고1건 | `export-before.json`, `export-after.json` |
| 실제 Windows EXE | 전/후 각각124검사·종료0·오류/경고0. 실제 렌더 PNG2장과 별도10초 FPS | [전 캡처](../../tmp/v131_feel/stage3/before.png), [후 캡처](../../tmp/v131_feel/stage3/after.png), `exe-before.json`, `exe-after.json` |
| EXE 소스 일치 | 최종 QA 런타임7경로가 작업트리와 SHA-256 일치 | `export-source-match.json` |
| `python tools/run_v131_stage3.py report --pixel-tolerance 1` | **허용 오차 초과0픽셀·앵커22개 완전 일치** | `comparison.json` |
| Python 구문·Git 공백 | `py_compile`, `git diff --check` PASS | 실행 기록 |
| 지정 범위 정책 | **PASS·출처 오류0**. 최초 문서 커밋에서226 final files/23 commits 검사 | `tmp/v131_feel/stage3/policy.log` |
| 전체 회귀/전체 플레이/별도 전체 검수 | NOT_REQUESTED·미실행 | 요청한 관련 범위만 실행 |

### 화면 변화와 허용 오차

- 기존 프레임 이미지 바이트는1,296개 전부 일치한다. 12,960자세의 좌표 허용 오차는**0.0001px**, 관측 최대는**5.1159×10⁻¹³px**다.
- 실제 EXE 장면은 내부1920×1080·창900×506·캡처960×540, DAY30·시드130401·배속1·동일 카메라/보관된 QA 진입 복사본으로 비교했다. 캡처는79픽셀(518,400픽셀 중0.01524%)에 최대**1/255** 채널 차이가 있다. 원시 바이트 차이를0이라고 주장하지 않는다.
- 변경 전 **동일 EXE 재실행 대조**에도704픽셀·최대2/255 차이가 발생했다(`render-control.json`). 따라서 실제 전후 화면의 채널 허용 오차를**1/255**로 명시하고, 이를 초과하는 픽셀0으로 판정한다. 크기/발/머리 좌표와 렌더 원본 바이트 보존은 별도 검사했다. 화면상 변경0은 이 허용 오차 안에서의 결과다.
- 실제 EXE 앵커22개(시뮬레이션 위치·스케일·발/머리·HP)는 전후 동일하다. 실제 이미지는3회 직접 열람했고 모두 최대960px였다. Computer Use 조작 대신 실제 EXE의 viewport 캡처를 직접 확인했다.

### FPS와 타이밍

| 항목 | 전 | 최종 후 |
|---|---:|---:|
| 캡처 없는 별도10초 평균 FPS |60.174516|60.153151|
| p95 프레임 ms |23.830|17.122|
| 프레임 표본 |593|592|

RTX3060Ti/Vulkan Forward+, 같은 장면·창·배율이다. 평균 변화 약-0.036%이며 짧은 표본으로 모든 날/장비의60FPS를 보장하지 않는다. 기존57종160ms 타격/420ms 공격 창,120ms 투사체 도착·기존 피해/쿨다운 회귀는 불변으로 통과했다. 가상 새 규격의600ms/200ms는 테스트용이며 제품 종에는 적용하지 않았다.

### 검사 중 수정 및 경고

- 최초 기준 추출기의 테스트 해시 API/들여쓰기와 두 동적 bool 타입 선언 오류를 수정했다.
- 기준 추출기가 공격 자세에서 바뀐 실제 flip 대신 입력 flip을 기록한 문제를 발견해 **변경 전 렌더러**에서 재추출했다.
- 기존 회귀 도구의 격리 프로필 이름·결과 폴더 요구를 새 실행기에 맞췄다. 실행 중 소스 서명 변경으로 생긴 일시적 이전/새 스크립트 혼합 로딩은 종료 후 최종 고정 소스에서 전체 관련 범위를 직렬 재검증했다.
- 표시 높이 소수점 정밀도 보존 중 큰 종2개의 임시 이관 오류는 직접 검사에서 차단했고, 원래 렌더러가 기록한 값으로 전부 복원했다. 최종 migrate는 정확한17자리 표현에서 읽으며 종 이름으로 배율을 추정하지 않는다.
- 변경 전 기준 추출 종료에는 기존 ObjectDB 누수 경고1건이 있었다. 최종 직접/관련 검사와 실제 EXE에는0건이다.
- 최종 export의 기존 shader UID 경고는 캐시에서 자동 재생성돼 종료0이었다. 공유 자산 경로에 생긴 해당 untracked UID만 정리했으며 관련 없는 자산은 커밋하지 않았다.

### 정책 CI용 최종 승인 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: ff8553dde03610783b663ec257200b1c55a01bf9
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..ff8553dde03610783b663ec257200b1c55a01bf9
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

정책 기록: 최초 종료 문서 커밋 `2f17320a`에서 `tools/ci/ValidateRepositoryPolicy.ps1 -BaseRef codex/v130-final -HeadRef codex/v131` **PASS·출처 오류0**,226 final files/23 commits 검사. CURRENT 한국어 헤더가 PowerShell 파이프로 손실된 문제를 문서 전용 커밋에서 UTF-8로 정정했고, 지정 범위 정책을 다시 확인한다. 제품·도구·검증 코드에는 이후 변경이 없다.

## 7. 미해결 항목과 위험

- **사용자 확인 대기.** 프레임/앵커와 허용 오차를 검증했으나 새 그림의 품질·캐릭터 정체성·타격 포즈 적합성은 앞으로 재제작할 때 사람이 판단한다.
- 기존 HP 위치의 정확한 보존 자료 때문에 프로필 파일은22,300,162bytes다. 새 시트는 공통 선언 크기·pivot을 사용하고 이 구형 커버리지/프레임 형상을 생략할 수 있다. 장기적으로 재제작 시 자연스럽게 줄어든다.
- QA의 셀 경계 접촉은 잘림 **의심**이다. 이미 잘려 사라진 밖 픽셀은 시트만으로 증명할 수 없다. 반투명 발광/연기는 잡음 오탐 가능, 팔레트 수치는 색 배치/정체성 판정의 대체물이 아니다.
- 새 시트의 잡음 임계값·palette 허용치는 파일럿에서 확정한다. 이번 테스트의8은 합성 도구 검증용이며 기존 자산 채택 기준이 아니다.

## 8. 다음 작업 순서 및 계획서3장 완료 표시용 요약

1. 헤드는 다음 요약으로 외부 `FUTURE_SPRITE_REDRAW_PLAN.md` 3장 완료를 표시할 수 있다. 외부 계획서는 이 세션에서 수정하지 않았다.
   - [x] 3.1 종/방향별 시각 메타데이터 파일과 빌더 연결, 공격/발사 프레임 선언.
   - [x] 3.2 미등록 종/승급의 기존 규칙 하위 호환.
   - [x] 3.3 hit/death/vanish 선택 슬롯과 기존 동작 대체.
   - [x] 3.4 선언 크기·pivot·HP/이름 기준,57종 이관과 허용 오차 내 화면 보존·1.4배 유지.
   - [x] 3.5 검수 표/접촉 시트/허용된 미세 알파 정리 도구.
   - [x] 3.6 SOURCE.md 생성기와 실제 정책 검사기 자가 검증.
2. 실제 [전](../../tmp/v131_feel/stage3/before.png)/[후](../../tmp/v131_feel/stage3/after.png) 캡처와 수치의 **사용자 확인 대기**.
3. 이후 몬스터·적 전체 재제작은 별도 작업이다. 가상 예제와 [스키마/도구 사용법](../design/v131/UNIT_VISUAL_PROFILES.md)을 사용한다. 기존 그림 보강·추가 image_gen·결정타·밸런스·난이도·Steam은 자동 진행하지 않는다.

## 9. 작업 트리 상태

- 시작 clean. 제품20경로를 영어 로컬 커밋 `ff8553dd`에 고정했다. 종료 문서2경로 외 제품 변경 없음.
- 최종 문서 커밋·정책 실행 후 clean을 확인한다. push/fetch/PR/태그/main 변경0.
- 사용자 저장 경로를 열거나 수정하지 않았다. 모든 실행의 APPDATA/LOCALAPPDATA는 `tmp/v131_feel/stage3/profiles/` 하위, `MAWANG_DISABLE_STEAM=1`이다. 원래 회귀 결과는 각 도구의 기존 tmp 출력 폴더를 사용한다.
- 산출물: `tmp/v131_feel/stage3/`의 전후 PNG2장·접촉 시트·합성 정리 예제·기준/검사/비교 JSON·로그·격리 프로젝트·EXE. 커밋하지 않았다.
- Godot/EXE 직렬1개·검증 종료0개. 병렬 에이전트1명은 정책 규칙 읽기 전용 조사만 했고 파일/앱/이미지/Godot 조작은 하지 않았다. 전체 검수 에이전트로 계산하지 않는다.

## 10. 종료 체크리스트

- [x] 엔진 준비3장1~6 및 가상 새 규격 로딩.
- [x] 57종 이관·68,500 직접 검사·2,318 관련 회귀·8 Python 검사.
- [x] 실제 EXE2장·앵커·FPS·동일 EXE 대조·허용 오차와 원시 차이 기록.
- [x] 신규 그림/기존 그림 보강/밸런스/사용자 저장 수정 없음.
- [x] 제품 검증 SHA·NOT_REQUESTED/TARGETED_PASS·CURRENT/계획서 표시용 요약.
- [x] 영어 로컬 커밋만·사용자 확인 대기·Godot0.
- [x] 문서 커밋 뒤 지정 범위 정책 PASS·출처 오류0 기록.
