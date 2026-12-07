# 0180 / 1.3.3 귀여운 앱 아이콘·정식 이름·AAB / PARTIAL

## 1. 메타데이터

- 작성일: 2026-11-01 KST
- WORKSTREAM_ID: V133-ICON-NAME-AAB-0180
- 목표 버전: 1.3.3 / Android 10303 / Windows PE 1.3.3.0
- 작업 브랜치: `codex/v133`
- 시작 SHA: `1221c45daf31c6c1f2110f74d7a5909087ba78e6`
- 마지막 제품·QA 커밋 SHA: `bd7a7cc39b5a035f7e0b189becba2706bc3f0226` (구현 `f02671bc181f778aac0a07028656b64cd1aa7099`, SOURCE 공백 정리 `bd7a7cc3`). 이 인계·CURRENT는 후속 문서 전용 커밋이다.
- 로컬 main / origin/main: `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67` 일치. 원격 조회/fetch 미실행으로 원격 최신성은 확정하지 않는다.
- 불변 v1.2.5: `f757ffa9f9e962158f2123856c8568a3163ecb6c`
- 원격 푸시·PR·태그·main·Steam·Play 접속/업로드: 0

## 2. 목표와 완료 판정

0179 정산·텍스트·카드 트레이와 0179b 글자 확대·설정을 1.3.3으로 묶고, 귀여운 새 아이콘·정식 앱 이름·업로드 키 서명 AAB·3언어 노트를 준비한다. 앱 아이콘은 악명 UI 자산과 분리한다.

**아이콘·이름·버전·서명 산출물과 Windows/x86 Android 기능 시험은 완료. 실제 ARM64 AAB의 에뮬레이터 DAY1 배치에서 네이티브 충돌이 발생해 전체 작업은 PARTIAL이다.** 실제 ARM64 실행 검수 완료 또는 정식 출시 PASS로 기록하지 않는다.

## 3. 완료한 작업

- GPT image_gen만 4회 사용. 왕관 푸딩이 작은 성을 안은 **후보 2**를 추천·적용했다. 48px에서 둥근 파란 실루엣과 표정이 가장 잘 읽힌다. 네 원본을 후보 폴더에 보관했다.
- 프로젝트 앱 PNG, Windows 3개 프리셋 ICO, Android 일반/적응형 아이콘, Play 512 RGBA를 연결했다. 악명 `ui_icon_infamy.png` 원본은 바이트 동일.
- Android 이름을 `마왕님, 마왕성은 누가 지켜요?`로 변경. en/zh 정식 이름도 등록했다. Godot 템플릿의 `values-zh`에 맞춰 `zh`/`zh_CN`을 함께 지정했다.
- Windows 제품명·파일 설명·창 제목·QA 바로가기를 확인했다. 바로가기 파일명의 `?`만 Windows 파일명 제한에 따라 전각 `？`로 썼다.
- 프로젝트/Android/PE 버전, 게임 내 업데이트 ID·3언어 표시를 1.3.3으로 정리했다. Play 노트는 ko 211 / en 348 / zh-CN 131자, Steam 노트도 3언어 초안.
- 기존 안전 서명 도구를 사용해 새 unsigned export → jarsigner → bundletool → 분할 APK 서명 검증을 완료했다. DPAPI 비밀번호는 프로세스 메모리·환경 변수에만 전달했다.
- 스토리 의미·밸런스·세이브 형식·사용자 저장 경로 변경 없음. 일반 본문의 ‘마왕성’은 유지했다.

## 4. 변경 파일

| 경로 | 내용 |
|---|---|
| `project.godot` | 1.3.3, 앱 PNG, 3언어 정식 이름 |
| `export_presets.cfg` | Windows 3개 ICO/PE 버전·설명, Android 이름/10303/런처 3종 |
| `scripts/ui/PlayerContinuityUI.gd` | 업데이트 확인 ID·노트 1.3.3 |
| `assets/branding/app_icon.png`, `app_icon.ico` | 앱 아이콘 |
| `assets/branding/android_launcher_192.png`, `android_foreground_432.png`, `android_background_432.png` 및 PNG import 4개 | 런처·안전영역 |
| `assets/branding/icon_candidates/.gdignore`, `candidate_01.png`~`candidate_04.png` | 4개 원본 보관·미사용 export 제외 |
| `assets/source/imagegen/v133_app_icon_0180/SOURCE.md`, `candidate_01.png`~`candidate_04.png` | 정책 필드·프롬프트·바이트 동일 원본 사본 |
| `tools/prepare_branding_0180.py` | 원본 보존·크기/인코딩·비교판 재현 도구 |
| `tools/tests/V133Brand0180Test.gd`, `.gd.uid`, `.tscn` | 격리 프로필·신규 게임→DAY1→정산→글자 설정 직접 시험 |
| `docs/store/v1.3.3/release_notes_ko-en-zh-CN.txt`, `steam_patch_notes.md` | 3언어 노트 |
| `docs/qa/ICON_NAME_AAB_0180.md`, `0180_icon_candidates.png`, `0180_launcher.png`, `0180_windows_icon.png`, `0180_android_battle.png`, `0180_android_settlement_settings.png` | 결과·실제 OS 캡처 |
| 이 문서, 날짜별 인계, `CURRENT.md` | 상태와 다음 작업 |

## 5. 그래픽·오디오

- 모델: **GPT internal image generation**, 네이티브 투명 출력. 외부 서비스·코드 드로잉·미술 필터·배경 제거 없음.
- [프롬프트·출처·경로·가공 내역](../../assets/source/imagegen/v133_app_icon_0180/SOURCE.md). 4개 원본은 1254×1254 RGBA/알파 0..255.
- 크기 조정·투명 여백 크롭·크림색 배경 합성·ICO 인코딩만 했다. 적응형 주요 형태 반경 127px < 안전 원 132px.
- 이미지 직접 열람 15회, 전부 가로·세로 960px 이하 사본. 생성 원본 전체를 직접 열람하지 않았다.
- 오디오 변경 없음.

## 6. 검증과 산출물

[상세 QA·크기·해시·단계별 구분](../qa/ICON_NAME_AAB_0180.md).

| 검증 | 최종 결과 |
|---|---|
| SDK/NDK preflight / AAB 도구 unittest / 텍스트 검사기 | PASS / 6/6 / 9/9 |
| AAB export / CRC / jarsigner / bundletool / APK split 서명 | PASS |
| JKS 공개 인증서와 AAB 인증서 SHA-256 대조 | 동일, `cc29af5c2a59b1eec1da2e031d6ea4ed20c4ca33e001dfea48aa61296aa232fc` |
| bundletool manifest·resources | 1.3.3/10303, 기존 package, 3언어 정식 이름·192/432 아이콘 확인 |
| Windows QA 실제 EXE | 정상 타이틀·정식 창 제목·PE 1.3.3.0·창/작업표시줄 새 아이콘 확인 |
| 실제 Windows export PCK / 같은 엔진 4.6.3 | 30/30 PASS, DAY1 자연 승리·정산 열기·글자 설정 적용/재읽기 |
| 실제 AAB / ARM64 native bridge 에뮬레이터 | 런처·타이틀·새 게임·DAY1 관리까지 확인, 배치 조작 SIGSEGV / FAIL |
| 동일 소스 x86_64 QA APK / 별도 debug 패키지 | 30/30 PASS, 런타임 오류 0, 실제 OS 캡처 4단계 |
| PNG/ICO/알파/안전영역/출처·노트 문자수 / Python 구문 / diff 공백 | PASS, SOURCE 끝 공백은 후속 로컬 커밋으로 정리 |
| 전체 회귀·전체 플레이·전체 검수 에이전트 | NOT_REQUESTED |

Windows template EXE는 외부 장면 override를 지원하지 않는다. 따라서 정상 EXE 부팅과, 동일 export PCK를 개발용 엔진에서 읽은 기능 시험을 구분했다. 기존 ExpansionObjectivesScreen UID 경고 1종은 텍스트 경로 fallback으로 처리되고 기능 시험 오류는 0이다. 시험 초반의 경로 override·타입·난이도 선택/스토리 비동기 대기 문제는 시험 도구에서 보완해 최종 30/30만 위 표에 기록했다.

x86_64 Android QA는 `com.dklee.mawangcastle.qa0180`, 최종 AAB는 `com.dklee.mawangcastle`/arm64 전용이다. 전자는 소스 흐름을 확인하는 비교 대상이며 **후자의 실행 검수를 대신하지 않는다**. 이 차이를 Evidence와 외부 VALIDATION_STATUS에도 명시했다. 정산/설정 캡처에는 순간적인 전투 반응·업적 알림 겹침이 남아 있어 전체 시각 검수 PASS를 주장하지 않는다.

최종 외부 결과 폴더:

`C:/Users/blueh/Desktop/진행중인프로젝트/codex/마왕성/release/Android-1.3.3-Test/`

- `mawangcastle-1.3.3-10303-release.aab`: 417,069,887 bytes
- SHA-256: `6437054e674a50125f7dfea289f40bdd591e55dc7d0287aeb1d2b6ef37fe5f92`
- `release_notes_ko-en-zh-CN.txt`, `store_icon_512.png` (512×512/32bit PNG), `steam_patch_notes.md`, `VALIDATION_STATUS_KO.txt`
- `Evidence/verification_0180.json`, 서명·리소스·인증서, `android_crash.log`, `android_qa_result.json`, `windows_pck_result.json`, `delivery_audit.json`
- Windows: 별도 `release/Windows-1.3.3-QA/`, 정식 제목 바로가기 포함.

- Review task ID: NOT_REQUESTED
- Reviewed SHA: bd7a7cc39b5a035f7e0b189becba2706bc3f0226
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..bd7a7cc39b5a035f7e0b189becba2706bc3f0226
- Remaining P1/P2: N/A
- Final review result: PARTIAL

관련 필수 실행 검수 실패가 남았으므로 정책의 PASS/TARGETED_PASS로 서명하지 않았다. 정책 CI·PR·main 승격 대상이 아니다.

## 7. 미해결 문제

실제 AAB를 Android 16 x86_64 AVD의 arm64 번역 환경에서 실행할 때 GLThread에서 null pointer / SIGSEGV가 발생했다. `libgodot_android.so`와 native bridge 스택을 보존했다. 같은 소스 x86_64 APK는 완전한 DAY1 흐름을 통과했다. **ARM 번역 환경 문제라는 것은 아직 가설이며 원인을 확정하지 않았다.**

실제 S23은 연결되지 않았다. 지정 `adb -P 5039 -s R3CW10TRNGK get-state` 읽기만 시도했고 폰 설치·삭제·pm clear·세이브 조작은 0이다. 사용자/헤드가 실제 ARM64 기기에서 최종 AAB 또는 Play 내부 테스트를 확인해야 한다.

## 8. 다음 작업

1. 헤드가 실제 ARM64 실행 또는 충돌 원인 해소를 진행한다. 확인 전 이 AAB를 플레이 검수 PASS/출시 준비 완료로 취급하지 않는다.
2. 필요하면 순간 알림과 정산/설정의 겹침을 별도 UI 보완 범위로 정한다.
3. 사용자/헤드가 Play 내부 테스트 업로드·Steam 게시를 직접 진행한다. 이 세션은 접속하지 않았다.
4. 아이콘 취향 변경 시 원본 후보 1/3/4를 `prepare_branding_0180.py --selected N --release <새 결과 폴더>`로 패키징하고 SOURCE 선택 기록·빌드를 함께 갱신한다.

## 9. 작업 트리·실행 상태

- 시작부터 있던 `docs/handoff/V132_STEAM_READY_2026-10-30.md`의 12줄 미커밋 변경은 보존·스테이징 제외했다.
- Godot import가 만든 무관한 기존 `.import` 2,243개의 상태/줄바꿈 변경과 신규 UID/import sidecar 162개를 이 세션 생성분으로 확인해 원상태로 정리했다. 사용자 변경은 되돌리지 않았다.
- build/import/export는 직렬 최대 1개로 계측됐다. 실제 EXE→PCK 시험 전환의 순간 상한은 별도 계측하지 못했으며, 종료 전 이 작업 소유 프로세스를 모두 확인·정리한다.
- 전용 AVD `Mawang0180` / `emulator-5590` / ADB 5053만 설치·조작했다. 기존 DK 작업·프로세스는 조작하지 않았다.
- 읽기 전용 제목 조사 에이전트 `01a195de-5f08-7793-9244-a2fff2f4e9ea`는 종료했다. 전체 검수 에이전트가 아니다.
- Git에 AAB/APK/PCK/EXE·키·DPAPI·로그를 추가하지 않았다. 원격 조치 0.
- 종료 확인: 이 작업 소유 게임/엔진/Java **0**, 전용 에뮬레이터 **0**. 전용 ADB5053을 종료했고, get-state 읽기 시 새로 시작됐던 ADB5039도 종료해 시작 전 상태로 되돌렸다. S23은 끝까지 미연결. `Evidence/final_processes.json`에 남겼다.

## 10. 종료 기준

아이콘·정식 이름·버전·서명 결과물과 요청한 직접 검사 증거를 인계한다. **실제 ARM64 AAB 배치 충돌이 미해결이므로 작업 전체는 PARTIAL**이며 추가 실행 검수가 남았다. 검증 SHA 이후 저장소 변경은 handoff 문서만 한다.
