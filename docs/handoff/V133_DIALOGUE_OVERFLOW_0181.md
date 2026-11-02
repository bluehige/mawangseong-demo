# V133 대화창 넘침 0181r — 2026-11-02

## 1. 메타데이터

- 목표 버전: Android/PC **1.3.3**, Android versionCode **10304** / versionName **1.3.3**.
- 작업 브랜치: `codex/v133`. 시작 SHA: `bae526bb2e51dae8af602a2bab093133bbfe3d51` (`cee6c58a` 이후).
- 제품·검사·QA 커밋: `5bd264fb1b6ef5f0f9493d583be979e72ab0d609`.
- 마지막 커밋: 위 제품 커밋 뒤 이 인계/CURRENT만 문서 커밋. 실제 문서 SHA는 `git log -1 --format=%H -- docs/handoff/V133_DIALOGUE_OVERFLOW_0181.md`로 확인한다.
- 시작 로컬 main=origin/main=`d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`. 원격 최신성은 조회하지 않았다. 정책/CURRENT는 `git show main:...`로 확인했다.
- push·PR·태그·main 변경 없음. Play Console·Steam 접속/로그인/업로드 없음.
- 결과: **STATUS success / TARGETED_PASS**, 요청한 로컬 수정·검사·두 플랫폼 패키지 갱신 완료.

## 2. 목표와 원인

사용자 S23의 `정확히는 부하 셋이…` 대사에서 본문·바티 이름이 프레임 왼쪽 장식과 겹치고 자동 라벨이 두 줄로 깨진 문제를 재현·수정한다. 모든 대화 표면의 공통 여백/장문 접근을 유지하고 네 해상도·세 언어·세 글자 크기를 검증한 뒤 로컬 AAB/Steam 패키지만 갱신한다.

**원인:** 전투 정산으로 대화창을 만든 뒤 `ApprovedPlacementView.show_battle_result()`가 실행한 `ApprovedBattleUI.prepare_result_controls()`가 대화창 전용 프레임·48/80px 여백을 일반 12px 여백으로 덮어썼다. 기존 검사는 이 마지막 변환을 빼고 측정해 놓쳤다. Android safe area의 좌표 분리가 원인은 아니다. 아이콘 폭에 맞춘 일반 Label 줄바꿈도 자동 라벨을 분리했다.

**0172h·0179·0179b·0180b의 기존 대화창 ‘넘침 0’ 판정은 무효다.** 당시 다른 기능의 검증까지 무효화하는 뜻은 아니다. 옛 Python/GDScript `after` 경로는 새 실제 렌더 검사로 전환했다.

## 3. 구현 완료

- `DialogueStrip`이 프레임과 여백을 소유하고, 정산의 반복 스타일 적용도 같은 프레임 함수를 호출한다. PC 좌우64/모바일80·상하32, 실제 장식 끝+좌우32px 이상을 확보한다. 화자는 안쪽 상단에 유지한다.
- 공통 스토리/레거시/전투 프리젠터의 손실 없는 페이지 나눔과 탭/자동 진행을 유지한다. 원문·번역을 삭제하거나 줄이지 않았다.
- 대화·튜토리얼 본문 공통 팩토리, 짧은 전투 반응, 정산 상세와 업적 이름의 좌우 여백을 보완했다. 긴 보조 본문은 기존 줄바꿈/스크롤로 전체를 읽는다.
- `자동 끔/켬`, `Auto Off/On`, `自动关/开`. 로그/넘기기/메뉴를 포함해 도구 라벨 전체를 한 줄로 배치한다.
- Android code10304, name1.3.3 유지. Play·Steam 3언어 출시노트에 요청한 수정 한 줄을 추가했다.
- 게임 데이터/스토리/밸런스/새 그래픽/오디오/사용자 세이브 변경 없음.

## 4. 변경 파일

| 경로 | 목적 |
|---|---|
| `scripts/story/DialogueStrip.gd`, `StoryDialoguePresenter.gd` | 프레임 소유·클립·이름/본문·한 줄 도구 라벨 |
| `scripts/ui/ApprovedBattleUI.gd`, `DialogueLayout.gd`, `HUDController.gd` | 정산 재스타일링 보호·공통 안전 여백 |
| `scripts/ui/FoodSettlementToast.gd`, `scripts/achievements/AchievementToast.gd` | 정산/업적 테두리 여백 |
| `export_presets.cfg` | Android10304 |
| `tools/run_dialogue_rendered_0181.py`, `tools/tests/V133DialogueRendered0181.gd`, `.tscn` | 격리 프로필·전용 AVD·실제 렌더 검사 |
| `tools/run_dialogue_overflow.py`, `tools/tests/DialogueOverflowTest.gd` | 잘못된 과거 검사 전환 |
| `tools/finish_dialogue_0181.py` | 작은 QA 증거 모음·필수 결과 검증 |
| `docs/qa/0181_*` | 원인·원본/전후·4조건 JSON·자연 경로·요약 |
| `docs/store/v1.3.3/{release_notes_ko-en-zh-CN.txt,steam_patch_notes.md}` | Play/Steam 3언어 수정 노트 |
| `tools/release/steam_ready/v133/PATCH_NOTES_{KO,EN,ZH_CN}.txt` | PC 패키지용 수정 노트 |
| 이 인계, `CURRENT.md` | 최종 결과·다음 작업 |

## 5. 자산과 화면

신규 이미지 생성 없음. 기존 프레임 원본은 수정하지 않았다. 사용자 스크린샷 원본은 실제2316×1080이며 960px 이하로 축소해 보존했다. 전후 비교도 네이티브 Android 캡처다. 모든 QA 그림은 최대960px. 직접 열람 **7장/15장**(같은 경로의 실패/정상 재열람을 각각 포함) 이내.

- [Android 전후](../qa/0181_android_before_after.jpg)
- [QHD+ 수정 후](../qa/0181_after-android-3088x1440-600.png)
- [상세 방법/전체 증거](../qa/0181_DIALOGUE_RENDER.md)

## 6. 검사

| 조건 | 실제 검사 수 | 결과 |
|---|---:|---|
| Windows1280×720, ko/en/zh_CN×3크기 | 294,388 | PASS |
| Windows1920×1080, ko/en/zh_CN×3크기 | 294,388 | PASS |
| Android2316×1080, density450, ko/en/zh_CN×3크기 | 346,500 | PASS |
| Android3088×1440, density600, ko/en/zh_CN×3크기 | 346,500 | PASS |
| 격리 새 게임→3명 배치→DAY1 자연 승리→바티/종료 대사 | 139 | PASS |
| 최종 격리 프로필 가드·1280×720 렌더 스모크 | 67 | PASS |
| Python 문법·패키지 검증기 단위검사 | 3도구/7검사 | PASS |

합계 렌더 행렬 **1,281,776건**, 실패/오류0. 모든 대사 데이터·인라인 134개 원본/14,517필드를 현지화·중복 제거한 ko5,345/en5,350/zh5,351문자열을 공통 전체/전투 대화창에 전수 적용했다. 화자 이름/최대12자도 검사했다. 실제 튜토리얼·정산·100개 업적 팩토리도 세 언어·세 크기로 확인했다. 검사 중 폰트·박스 여백/높이를 고치는 방식은 제거했다.

대표 장면은 렌더된 본문/화자만 숨긴 두 프레임의 픽셀 차분으로 장식 경계+32px와 비교했다. 네 조건 모두 **글자 픽셀 침범0**. 전수 반복은 실제 최종 RichTextLabel의 콘텐츠 폭/높이와 페이지 문자 보존을 측정했다. 실제 그리기 전의 visible-line 캐시를 전수 검사에 오용하지 않았다. QHD+ 내부 렌더 텍스처2560×1440과 물리3088×1440의 검은 여백도 구분했다.

초기 AVD는 NVIDIA host 드라이버 종료, SwiftShader의 빈 화면/셰이더 링크 실패를 겪었다. 이 시도들은 승인 증거에서 제외했다. 최종은 host GPU·Vulkan 비활성화, 앱 셰이더 캐시 보존/분리 후 오류0이다. 제품 렌더러 설정은 바꾸지 않았다. 자연 경로 검사 초안의 안내 단계 대기/노드 이름 조회 오류도 고친 최종 실행만 위에 기록했다.

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 5bd264fb1b6ef5f0f9493d583be979e72ab0d609
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..5bd264fb1b6ef5f0f9493d583be979e72ab0d609
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

전체 회귀/전체 캠페인/별도 전체 검수 에이전트 NOT_REQUESTED. Reviewed SHA 뒤에는 인계 문서만 변경한다.

## 7. 로컬 산출물

모든 경로의 `release/`는 작업트리 밖 `C:/Users/blueh/Desktop/진행중인프로젝트/codex/마왕성/release/`다.

### Android

- `Android-1.3.3-Test/mawangcastle-1.3.3-10304-release.aab`: **417,018,529bytes**, SHA256 `f4da39135080d812262ec4690192878304059e69c74b020decde756eceaf5cb6`.
- `tools/build_android_release.ps1 -Mode Release` exit0. 기존 업로드 JKS와 DPAPI 메모리 서명 규칙 유지. manifest 실제 **10304/1.3.3**, ZIP CRC·jarsigner·bundletool validate·7개 분할 APK 서명 PASS.
- 업로드 인증서 SHA256 `CC:29:AF:5C:2A:59:B1:EE:C1:DA:2E:03:1D:6E:A4:ED:20:C4:CA:33:E0:01:DF:EA:48:AA:61:29:6A:A2:32:FC`; 이전10303 AAB와 직접 비교해 일치했다.
- 이전10303 AAB 및 Evidence/노트/검증 안내를 `_10303_backup/`에 보존했다. 기존 `_icon2_backup/`도 그대로다. 새 3언어 노트·manifest·서명·용량 근거는 새 Evidence에 저장했다.
- bundletool 용량 추정은 기존 도구의420dpi 가정이며 실기기 조회가 아니다. **실제 렌더 검사는 별도로450/600dpi**에서 완료했다. 캡처는 전용 x86_64 QA 앱이고 비교 그림의10304 표기는 수정 후 목표 제품을 가리킨다. 최종 ARM64 AAB의 실기기 설치/실행은 하지 않았다.

### PC / Steam

- 기존 전체 폴더를 `Steam-1.3.3-Ready_0181_backup/`에 먼저 보존한 뒤 `Steam-1.3.3-Ready/`를 새로 생성했다. 기존 SteamAssets도 보존·반영했다.
- Windows Steam export exit0/오류0, 기존 UID/import 경고156개. Content10파일, PE **1.3.3.0**, 공식 Steam DLL, PCK5,368항목·소스/QA/임시 파일 제외, ZIP 전체 엔트리 해시 PASS.
- ZIP `MawangCastle-v1.3.3-SteamContent-5bd264fb1b6e.zip`: **976,599,094bytes**, SHA256 `3148895686d9af68628e194ba254f4ee99e47fbe76c78f040f40c60d93a2e99f`.
- 실제 배포 EXE의1280×720/1920×1080 창 부팅을 각각 격리 APPDATA/LOCALAPPDATA와 `MAWANG_DISABLE_STEAM=1`에서 확인했다. 두 실행 exit0/오류0; 기존 ExpansionObjectivesScreen UID 경고1개씩은 텍스트 경로로 대체됐다. 이것은 타이틀 부팅 스모크이며 배포 EXE 전체 플레이 검수가 아니다. 대화 장면 실제 렌더와 DAY1 자연 진행은 위 동일 소스 실행으로 검증했다.
- export가 바꾼 import/UID 메타데이터를 복원했으며, 루트 참조 PNG의3개 `.import`도 시작 때 깨끗했던 기준 바이트로 복원했다. 제품 소스 추가 변경 없음.
- 패키지 검증기7/7 PASS. `Evidence/package-checks.json`, `pck-paths.json`, `0181_summary.json`, `release-status.json`과 EXE 실행 기록에 증거를 남겼다. Steam 접속/업로드 없음.

## 8. 남은 제한과 다음 작업

S23 지정5039/시리얼은 시작 시 미연결. 설치·삭제·pm clear·입력·사용자 저장 접근0이며 실기기 수정 후 확인은 NOT_RUN이다. Android 검사는 전용 x86_64 AVD로 수행했고 ARM64 AAB 실실행 검수로 표현하지 않는다. 이전0180 ARM64 SIGSEGV를 해결했다고 판정하지 않는다.

최종 로컬 패키지를 사용자/헤드가 검토한다. 공개 업로드는 별도 사용자 작업이며 이 세션은 Play/Steam에 접속하지 않는다. 원격 최신성도 미조회다.

## 9. 보존과 종료

기존 미커밋 `docs/handoff/V132_STEAM_READY_2026-10-30.md`, `docs/qa/0180c_launcher.png`, `tools/run_dialogue_0181.py`, `tools/tests/V133Dialogue0181Test.{gd,tscn}`는 수정/커밋하지 않았다. 초안 사본은 `tmp/v133_0181/draft_*`에 보존했고 기존 원본과 동일하다. 다른 worktree·동급생(dk-) 변경 없음.

소유 Godot는 직렬 최대1개. 최종 소유 Godot/배포 EXE/전용 AVD/자식 프로세스0을 확인했다. 전용 ADB5055도0이며 기존 ADB5039 PID28772/다른 프로젝트 프로세스는 보존했다. 원래 혼합 변경5개만 남기고 이번 인계/CURRENT를 별도 커밋한다. 로컬 영어 커밋만이며 stash/브랜치 전환/push/main/태그 변경 없음.

## 10. 종료 체크

- 구현/실제 렌더/관련 행렬/세이브 보호 확인 완료.
- Android/PC 재빌드·기존 산출물 백업 완료. 최종 프로세스와 Git 상태는 `tmp/v133_0181/final_processes.json`에 기록한다.
