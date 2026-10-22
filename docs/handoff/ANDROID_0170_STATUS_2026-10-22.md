# Android 출시 준비 현황 — 0170

## 1. 메타데이터와 결론

- 작성일: 2026-10-22 KST. WORKSTREAM_ID: `V131_ANDROID_0170_STATUS`.
- 목표 버전: **1.3.1 기준 Android 준비 현황**. 정식 출시 후보 판정이 아니다.
- 브랜치/작업트리: `codex/v131-android2`, `C:/Users/blueh/Desktop/진행중인프로젝트/codex/마왕성/worktrees/v131-android`.
- 기준 브랜치/SHA 및 제품·검증 SHA: `codex/v131`, `61045eaf9f3f59bbf7cf2a4f58366f8d2ca5b745`. 종료 문서 커밋은 이 SHA 이후이며 최종 응답과 `git log -1 --format=%H`로 확인한다.
- 시작 tuple: HEAD 위 SHA, main/origin/main 모두 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`, v1.2.5 `f757ffa9f9e962158f2123856c8568a3163ecb6c`. main 정책/CURRENT를 먼저 읽었다. 원격 조회/fetch를 하지 않아 원격 최신성은 미확정이다. 사용자 지정대로 main이 아닌 최신 v131에서 분기했다.
- 사용자 10/22 10:13 결정: **보통 DAY27 실패 시드 수용, 추가 밸런스 조정 없음. Steam-1.3.1-Ready는 완성본이며 수정 금지.** 이전 0137의 DAY27 실패 기록은 역사적 측정값으로 보존한다.
- **점검 결과 PARTIAL / 종료코드 1.** debug APK/PCK 생성·서명·패키지 정적 검사는 성공했다. 기존 모바일 도구의 자산 수 검사가 실제로 실패하며, release 키·현재 실기기 사용성·정식 AAB는 준비 완료로 판정할 수 없다. 제품/테스트 기대값은 수정하지 않았다.
- 영어 로컬 문서 커밋만. push/PR/태그/main 변경·Steam/Play 로그인/업로드/제출·기기 설치 없음. **사용자 확인 대기.**

## 2. 목표와 기존 작업 조사

계획 원문: `C:/Users/blueh/Desktop/진행중인프로젝트/_orchestra/plans/V131_COMBAT_FEEL_PLAN.md`의 「갱신 2026-10-20 18:19 — 안드로이드 출시 편입」. 이번 범위는 기존 증거·환경·키·현재 debug 빌드·출시 점검표·후속 규모 산정이다. UI/밸런스/그래픽/저장 형식 수정과 0171 이후 구현은 제외했다.

| 근거 | 확인 결과 |
|---|---|
| `_orchestra/tasks/results/0063-android-touch-audit.md` | 34상태 측정 완료. 당시 버튼 457관측 중 448크기 미달, Label 486관측 중 101개 30px 미만. 같은 요소의 중복 관측이며 현재 1.3.1 재측정값이 아니다 |
| `0065-android-first-apk.md` | 당시 OGG 선행 조건 미확인으로 읽기 전용 중단, partial |
| `0065b-android-apk-go.md` 및 meta | 헤드 요청으로 중지, failed/exit -6. 이 작업 결과를 성공으로 바꾸지 않는다 |
| [후속 0065 빌드 인계](ANDROID_BUILD_V131_2026-10-15.md) | 이후 실제 APK 511,279,349 bytes, 무서명 AAB 508,466,477 bytes 생성·API36 에뮬레이터 부팅/복귀 성공 기록. 제품 SHA `1113dcc5`, 문서 `bd1b76af`/`8a3aa44e`. S23 실기기 미확인 |
| 옛 `action/tmp/android_build` 서명 로그 | 해당 원래 경로는 이번에 발견하지 못했다. 정리 후 보존본 `마왕성/archive/android-signing-preserved/aab_signature.log`에서 `no manifest.` / `jar is unsigned.` 확인. APK 로그의 인증서 지문은 현재 debug APK와 동일 |
| 보존된 실제 AAB | `마왕성/android/mawangcastle-1.3.0-test.aab` 508,466,477 bytes. ZIP 내부 서명 엔트리 0. `base` 압축 합 26,662,564 bytes, `assetPackInstallTime` 압축 합 480,650,309 bytes. 로그와 무서명 상태 일치 |

기존 Android 브랜치 `codex/v131-android` HEAD는 `8a3aa44e`이며 현재 제품의 조상이다(`git merge-base --is-ancestor` exit0). 관련 차이는 다음과 같다.

- `AndroidLifecycle.gd`, `BuildingPlacementController.gd`, `SpectatorCameraDirector.gd`, `InputSettings.gd`, `android_export.py`, `mobile_web_export.py`, `AndroidLifecycleTest.gd`는 기존 브랜치와 같다.
- Android 프리셋은 name/code `1.3.0/10300 → 1.3.1/10301`, 출력명 갱신 및 `steam_appid.txt`/`_mockup` 제외가 추가됐다. arm64 단독·mobile_touch_ui·패키지명·APK/비Gradle 기본 방식은 유지한다. release keystore/별칭 설정은 없다.
- 프로젝트에는 버전 1.3.1, AchievementService 자동 로드, graybox 비활성 설정이 추가됐다. Android FPS60·가로·GLES 설정은 유지한다.
- `UISettings.gd` +40줄, `ApprovedMapView.gd` +137줄, `ApprovedMonsterPlacementUI.gd` +380줄, `ApprovedPlacementView.gd` +1011줄이 있어 0063 당시 지도·UI 관측을 현재 값으로 재사용할 수 없다. 최신 게임/그림/대사도 현재 v131 전체를 따른다.
- 오래된 빌드 도구는 기대 일러스트 **173개**와 `1.3.0` 산출물명/README가 고정돼 있다. 현재 대상은 **201개**다. 0172/0173에서 수량 계약·버전명 갱신이 필요하며 이번에는 원본을 수정하지 않았다.

## 3. 빌드 환경·라이선스

| 항목 | 실제 확인 |
|---|---|
| Godot | shim이 가리키는 GUI 실행 파일 `D:/Godot_v4.6.3-stable_win64.exe/Godot_v4.6.3-stable_win64.exe`; `--version`: **4.6.3.stable.official.7d41c59c4**. 콘솔 보조 엔진 사용 안 함 |
| 템플릿 | `%APPDATA%/Godot/export_templates/4.6.3.stable/`: android_debug.apk 124,546,428 / android_release.apk 102,855,501 / android_source.zip 210,059,811 bytes. 실제 debug export 성공 |
| JDK | `C:/Users/blueh/AppData/Local/Programs/Temurin17/jdk-17.0.20.1+1`, java -version: Temurin **17.0.20.1+1**. 에디터 설정에도 등록됨 |
| SDK | `C:/Users/blueh/AppData/Local/Android/Sdk`. platform-tools37.0.0, cmdline-tools latest22.0. Platforms34/35/36/36.1/37.0/37.2; build-tools34.0.0/35.0.0/35.0.1/36.0.0/36.1.0/37.0.0. 에디터 경로 등록됨 |
| 실제 앱 SDK | min24 / compile36 / target36. 문서 권장 SDK35와 현재 템플릿 target36을 혼동하지 않는다 |
| 라이선스 | `licenses/android-sdk-license` 파일 존재. 비대화식 `sdkmanager --licenses`는 **8개 중 7개 미수락**, exit1. 새 CLI 전환 안내도 출력. 동의·설치하지 않았다. 이 결과를 설치된 모든 패키지의 개별 라이선스 미수락이라고 확대하지 않는다 |
| NDK/CMake | SDK 아래 두 폴더 없음. 이번 사전 빌드 템플릿 기반 APK에는 필요하지 않았으며 성공했다. 엔진/네이티브 플러그인 직접 컴파일 시 필요 여부를 별도 판단 |

이번 설치/다운로드는 0개다. 부족한 구성은 다음 방법만 남긴다. [Godot 4.6 공식 설정](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_android.html)은 JDK17·SDK 경로 등록과 NDK r28b/CMake3.10.2.4988404를 안내한다. 필요해지면 Android Studio SDK Manager에서 해당 버전을 설치하고, 현행 CLI `android sdk` 또는 SDK Manager로 필요한 패키지/라이선스를 사용자가 검토한다. 현재 고정 템플릿을 다른 SDK/엔진으로 임의 교체하지 않는다. Gradle/AAB 의존 캐시 완전성은 이번 debug 빌드만으로 검증되지 않는다.

## 4. 서명키 — 읽기만 수행

**조사 범위에 release keystore가 없다. 새로 만들어야 함 — 생성은 사용자 결정 뒤 사용자 몫.** Play Console은 열지 않았으므로 Play App Signing 등록 여부와 다른 보관 장소의 키 유무는 미확인이다. release 위치·별칭·인증서 지문은 모두 **없음/미확인**이며 debug 키로 대체하지 않는다.

조사 위치는 Android 프리셋, 에디터 release 경로 설정, release 환경변수의 설정 유무, 이 게임의 Android/signing·보존 archive 및 파일명 검색 결과, `%APPDATA%/Godot/keystores`, `%USERPROFILE%/.android`다. 키 파일 내용을 로그/문서에 덤프하지 않았다.

| 존재하는 debug 키 위치 | 파일 SHA-256 |
|---|---|
| `C:/Users/blueh/AppData/Roaming/Godot/keystores/debug.keystore` | `0dfd4c0bbb0e41ef8c2e1afd15c96c2a8698dd944f40e5e8da201dcbf0f66fdf` |
| `C:/Users/blueh/.android/debug.keystore` | `8ac3e410a9e13ea0c6687a83f745d0b6e7708231f78e4df2d6863b34dae7d888` |
| `마왕성/android/signing/02-0dfd4c0bbb0e-debug.keystore` | 위 `0dfd4c…66fdf`와 동일 |
| `마왕성/android/signing/01-8ac3e410a9e1-debug.keystore` | 위 `8ac3e4…7d888`과 동일 |

현재 Godot 키의 별칭은 비밀번호를 제공하지 않은 `keytool -list`로 **androiddebugkey** 확인. 실제 APK 인증서 SHA-256은 `f774ce90b95dc458b61e22ca68fb4ae1955a8f0a817565195f3c441093de9e80`(CN=Godot)이다. 인증서 지문과 keystore 파일 해시는 서로 다른 값이다. 두 활성 키의 작업 전/후 파일 해시가 같다. 키 복사·이동·삭제·재생성 및 비밀번호 입력/기록은 하지 않았다. archive에 있는 기존 사본도 손대지 않았다.

[Play App Signing 공식 설명](https://support.google.com/googleplay/android-developer/answer/9842756?hl=en)에 따라 **업로드 키**(개발자가 AAB 인증에 사용)와 **앱 서명 키**(Google이 사용자 배포 APK 서명에 사용)를 구분해 결정해야 한다. Play가 앱 서명 키를 관리하고 별도 업로드 키를 쓰는지, 기존 키를 보유하는지는 사용자가 확정한다.

## 5. 시험 빌드·용량·이미지

원본 제품은 그대로 두고 `tmp/android/stage`에 assets/data/scenes/scripts/project/export 설정만 복사했다. 생성 원본·Steam 플러그인·문서·도구는 제외했다. 기존 `prepare_stage`를 재사용하되 **그 프로세스 메모리에서만 기대 개수를 201로 지정**했다. 기존 정책 그대로 일러스트 201개의 임시 import에 긴 변1280/손실품질0.90을 적용하고 ETC2/ASTC 가져오기 플래그를 켰다. 추적 파일은 변경하지 않았다. APK만 만들었으며 AAB 생성/서명/설치/업로드는 하지 않았다.

| 산출물 (`tmp/android/`) | 크기 | SHA-256 |
|---|---:|---|
| `mawangcastle-1.3.1-debug.apk` | **796,266,544 bytes / 759.38MiB** | `a64080abcf16ac6077fb1c7d901521037861b75ed18df290e101c57180b5d26a` |
| `mawangcastle-1.3.1-debug.pck` | **780,126,072 bytes / 743.99MiB** | `789902d2cdaf27e941d8a40c62697f795357b638e5be0a14e177837dca1bfc6f` |

PCK는 같은 사본/Android 프리셋에서 `--export-pack`으로 만든 **별도 비교용 팩**이다. APK 안의 독립 PCK를 추출한 파일이 아니다. APK는 개별 `assets/` 항목을 포함하며 그 비압축 합은780,086,528 bytes, ZIP 압축 합766,025,295 bytes다. APK는 과거1.3.0보다284,987,195 bytes(271.78MiB) 크다. 서로 다른 제품/자산 집합의 비교이므로 이번 사본 최적화 전후 효과라고 부르지 않는다.

원본 런타임 폴더의 PNG/WebP/JPEG는 **2,109개 / 968,318,407 bytes(923.46MiB)**. 아래는 소스 이미지 상위 용량이다. assets/source는 제외했고 이미지 헤더의 규격만 읽었다. 동적 참조 가능성이 있으므로 오래된 지도처럼 보여도 미사용이라고 확정하거나 삭제하지 않았다.

| 경로 (`assets/` 기준) | bytes | 규격 |
|---|---:|---|
| maps/v130r_step10/floor_c_cells.png | 16,350,693 | 2080×4356 |
| maps/v130r_step10/floor_d_cells.png | 12,422,842 | 2080×3300 |
| maps/v130r_step2/road_cells.png | 10,973,877 | 2080×2376 |
| maps/v130r_step2/floor_cells.png | 9,748,658 | 2080×2376 |
| maps/v130r_step1/terrain/ground_unique_field.png | 7,772,860 | 3205×1605 |
| maps/v130r_step2/water_cells.png | 7,056,592 | 2080×2376 |
| ui/v1213/title_monster_court.png | 3,696,976 | 1920×1080 |
| ui/endings/update4/ending_council_dissolved.png | 3,532,029 | 1920×1080 |
| ui/endings/update4/ending_three_rivals_cosign.png | 3,452,708 | 1920×1080 |
| sprites/portraits/uiux_evolution/victory_alpha_v131.png | 3,252,294 | 1536×1024 |

APK 내부 상위6개 ctex(가져온 텍스처)도 floor_c12,022,730 / floor_d8,947,700 / road7,280,750 / floor6,728,514 / water5,668,008 / ground5,051,550 bytes였다. 전체 이미지의 RGBA8 단순 합은3.74GiB지만 **동시 메모리 사용량이 아니다**. 로딩 범위·압축·해제·기기 측정 없이 RAM 요구량으로 해석하지 않는다. 전체 목록 `images.csv`, `images_summary.json`, APK 텍스처 목록 `apk_inspection.json`은 로컬 임시 증거에 있다.

## 6. 출시 점검표

| 항목 | 현황과 다음 확인 |
|---|---|
| 터치 배치 | 최신 ApprovedPlacement/MonsterPlacement 및 BuildingPlacementController에 ScreenTouch/Drag 경로 있음. PC 드래그/스크롤과의 충돌·드래그 취소·카드→지도·확정/회전·명령 취소는 Android 실기기에서 아직 미검증 |
| 카메라 | SpectatorCameraDirector에 한 손가락 전투 이동과 탭 구분 있음. 전투 확대/축소는 휠 및 =/−에 의존하며 Android 두 손가락 핀치 구현을 발견하지 못함. ApprovedMapView의 Magnify/PanGesture 처리가 Android의 두 터치 핀치를 자동 보장하지 않음 |
| 작은 버튼/설명 | 0063 수치 미달은 역사적 증거. 최신 UI는 재측정 필요. 공통 길게 누르기 툴팁/확대 타깃 분기 미발견, hover 설명 대체가 필요. S23 가정밀도2.625에서48dp는126물리px로, 당시128px 기준과 유사 |
| 19.5:9 | viewport1920×1080, canvas_items/keep, 가로 userLandscape. 2340×1080이면 계산상 좌우210px 여백. 안전 영역·카메라 구멍·제스처/시스템 바 보정 공통 코드 미발견. 최신 Android 렌더 실측 아님 |
| 태블릿 | 2560×1600(16:10)은16:9 콘텐츠2560×1440/상하80px, 2048×1536(4:3)은2048×1152/상하192px인 계산값. 터치 좌표·배치·모달·키보드·가로 회전은 실제 기기에서 확인 필요 |
| 글자 | UISettings의 mobile_touch_ui 분기와 글자1.35배/일부 최소24 지원 있음. 모든 hardcoded 크기에 적용되는 보장은 없음. 한/영/간체·긴 대사·1.35배에서 줄넘침 및 폰 실제 가독성 점검 필요 |
| 저장 | user://campaign_save_v1~v6.json, settings.cfg, achievements_v130.json 사용. Android 앱 전용 내부 저장소에 대응하며 정확한 OS 경로는 이번 설치를 하지 않아 미측정. allowBackup=false. 앱 삭제 시 로컬 저장 소실. Windows 세이브 자동 공유/Steam Cloud 없음 |
| 중단/복귀/뒤로가기 | AndroidLifecycle은 Android에서만 생성, 백그라운드 전체 정지/안전 화면 동기 저장/ESC 경로 재사용/전투 화면 켜짐 제어 있음. 전투 도중 강제 종료 후에는 마지막 안전 체크포인트로 복원. 현 버전 Android 실기기 재검증 필요 |
| PC 전용 기능 | SteamAchievementBridge는 Windows에서만 초기화하고 Steam singleton 부재 시 반환. 앱에 DLL/EXE/addons 없음. 로컬 업적 서비스는 유지 가능. UISettings의 창 모드도 pc 한정. Android 업적 UI의 Steam 문구/키 안내/외부 키보드 없는 대체 조작은 후속 확인 |
| 성능 | Android FPS60/Compatibility renderer와 mobile 렌더 프로필 유지. 759MiB APK·큰 지도/시트·첫 import/자산 로드·발열·전투 후반 이펙트/대사 전환·앱 복귀 메모리가 위험. 최신 Android FPS/RAM/배터리/16KB 실기기 실행은 미측정 |
| 대상 API/64비트 | 실제 APK min24/target36/arm64-v8a. [현재 Google 요구](https://developer.android.com/google/play/requirements/target-sdk)는2026-08-31부터 신규/업데이트 API36 이상. [64비트 요구](https://developer.android.com/google/play/requirements/64-bit)도 정적 구성 충족 |
| 16KB 페이지 | libgodot_android.so와 libc++_shared.so의 ELF64 LOAD 정렬 전부16384, zipalign -c -P16 성공. [공식 호환 지침](https://developer.android.com/guide/practices/page-sizes)에 따른 정적 확인이며,16KB 환경 실행/정식 AAB 검사로 확대하지 않음 |
| AAB/크기 | [신규 앱 AAB/비debug 서명 필수](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_android.html). 현재 preset 기본은 APK이며 과거 AAB는 무서명. [최신 크기 전용 문서](https://support.google.com/googleplay/android-developer/answer/9859372?hl=en)의 base500MB/개별 asset pack1.5GB/설치 시 전체4GB 기준과 **분할 후 압축 다운로드 크기**를 확인해야 함. 오래된 일반 안내의200MB를 현재 하드 제한으로 적용하지 않는다. 과거 AAB는 install-time pack을 썼으므로 이번759MiB APK만으로 초과 판정 불가;0173에서 현재 AAB/bundletool 재산정 |
| 데이터 안전/개인정보 | APK manifest에 uses-permission 없음, INTERNET 없음, repo scripts의 HTTP/소켓 호출 검색 미발견. 최종 SDK/릴리스 manifest 재확인 전에는 무수집을 확정하지 않음. [데이터 안전 양식](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)은 무수집 앱도 작성·개인정보처리방침 URL 필요(내부 테스트만 활성인 경우 예외). 개인정보처리방침의 앱 내 접근도 준비 |
| 등급/대상 연령 | [IARC 등급 설문](https://support.google.com/googleplay/android-developer/answer/9859655?hl=en)과 대상 연령/광고 유무 선언 필요. 기존 Steam/STOVE12세 기록을 Play 확정 등급으로 이식하지 않는다. 폭력·표현·생성 이미지 등을 실제 내용에 맞춰 답하고 한국 배포 등급 표시/요건은 사용자가 Play 결과로 확인 |

## 7. 실행 검사와 제한

| 검사 | 이번 결과 | 근거 (`tmp/android/`) |
|---|---|---|
| 환경/키/선행기록 조사 | 완료. SDK 라이선스 조회는7/8 미수락/exit1, 자동 동의 없음 | 본문3~4절 |
| 임시 import | exit0 / ERROR·SCRIPT ERROR 0 / 66.0초 | import.log, import_result.json |
| debug APK export | exit0 / 오류0 / 54.0초 | apk.log, apk_result.json |
| 별도 PCK export | exit0 / 오류0 / 13.4초, GDPC 헤더 확인 | pck.log, pck_result.json |
| 최적화 규격 | 201/201 import: mode1, quality0.90, limit1280 | assets_0170.py와직접 메타데이터 대조 |
| 서명/manifest | apksigner verify exit0(v2/v3), aapt2 exit0. id/name/code/API/arm64/debug/가로/GLES3/allowBackup=false 확인 | 실제 APK, 본문5~6절 |
| 무결성/제외 경로 | ZIP CRC PASS, 5,448항목. DLL/EXE/keystore/JKS/source/addons/tools 혼입0. ELF64/16KB 및 zipalign exit0 | apk_inspection.json |
| 기존 모바일 정책 unittest | **3개 중2PASS/1FAIL**, 실제 Python exit1: `201 != 173`. 테스트 또는 제품 기대값 수정0 | `python -m unittest discover -s tools/ci -p test_mobile_web_export.py` |
| Git/문서 | diff 범위 및 diff --check, 키 해시 전후 대조, 최종 로컬 문서 커밋 확인 | 종료 확인 |
| UI/실기기/에뮬레이터 | NOT_RUN. 이번 변경은 문서뿐이며 설치/화면 점유 없음. 이미지 직접 열람 **0/15장** | 0063·0065는 과거 증거로만 인용 |
| 전체 회귀/전체 플레이/별도 검수 | NOT_REQUESTED | 추가 실행하지 않음 |

aapt2는 템플릿의 `mipmap/themed_icon` anydpi-v26 참조 파일 부재 경고1종을 출력했다. exit0이며 앱 아이콘 표시 성공을 검증한 것은 아니다. 0173에서 실제 런처 아이콘/단색 아이콘 확인이 필요하다.

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 61045eaf9f3f59bbf7cf2a4f58366f8d2ca5b745
- Review range: 61045eaf9f3f59bbf7cf2a4f58366f8d2ca5b745..61045eaf9f3f59bbf7cf2a4f58366f8d2ca5b745
- Remaining P1/P2: N/A
- Final review result: PARTIAL

기존 실패를 숨기거나 출시 PASS로 기록하지 않는다. 후속 구현은 사용자 확인 전 자동 진행하지 않는다.

## 8. 0171~0174 예상 작업량·사용자 할 일

1인,1일8시간 정도를 가정한 **초기 추정7~13작업일**이다. 실기기 확보·계정 확인·테스터 모집·심사 대기는 별도다. 범위/새 결함에 따라 달라진다.

| 단계 | 예상 작업/경로 | 규모·위험 | 완료 기준 |
|---|---|---|---|
| 0171 터치 UI/해상도 | scripts/ui, scripts/game/BuildingPlacementController, scripts/camera, scripts/map_builder, Android 직접 검사 | **3~5일 / 높음**. 포인터/멀티터치 중복·기존PC 조작 회귀·작은 버튼·툴팁·키보드/안전 영역 | 19.5:9폰/태블릿에서 배치·카메라줌·취소/회전·상세설명 접근·3언어 큰 글자 확인, 관련PC 보존 |
| 0172 성능/용량 | tools/android_export.py, tools/mobile_web_export.py, 모바일 격리 import/필요 자산 목록 | **2~4일 / 높음**. 수량173→201 계약/버전명, 큰 지도/시트의 실제 참조·메모리, 픽셀 품질 | 정상 도구 검사 통과, 기기 로딩/RAM/FPS/발열 전후 측정, 게임화면 품질·원본/Steam 보존. 미사용 추정만으로 삭제 금지 |
| 0173 AAB/내부 테스트 | Android 프리셋/도구, 로컬 Gradle 캐시, 사용자 확정 키 경로 | **1~2일 / 중~높음**. Gradle/라이선스·키·아이콘·asset pack·16KB/크기, 실제 기기 생명주기 | release AAB 비debug 서명/manifest/ABI/bundletool·크기 확인 후 사용자 내부 트랙 업로드·실기기 설치/복귀/저장. 에이전트 업로드 없음 |
| 0174 스토어3언어 | marketing/legal/별도스토어자료, 새 Android 화면 캡처 | **1~2일 / 중간**. 지원언어·설명·등급·프라이버시·계정/유료판매 설정 | 한/영/간체 자료, 아이콘/스크린샷/feature graphic, 연락처/방침URL/등급·연령·데이터 안전 초안 → 사용자가 확인/입력/제출 |

사용자가 준비/결정할 항목:

1. Play Console 계정 보유·유형(개인/조직)·생성일·신원/기기 인증 상태 확인. 로그인은 사용자 직접 수행. [공식 등록 안내](https://support.google.com/googleplay/android-developer/answer/6112435)에 따른 일회성 **US$25** 등록비 결제와 유료 판매 결제 프로필/수익 지급·세금 정보 처리.
2. 패키지 ID `com.dklee.mawangcastle`의 최종 소유·가용성 확인, 앱 이름·Android 출시 버전/가격/국가 결정. 과거5,000원 기록은 있으나 이번에 Console 가격을 설정하거나 새 확정값으로 간주하지 않음.
3. 다른 곳의 기존 release 키 보관 여부 확인 → 없으면 업로드 키 신규 생성과 Play App Signing의 앱 서명 키 관리 방식 결정. 키 생성/비밀정보 입력·보관은 사용자 수행. 이번에 새 키를 만들지 않음.
4. Galaxy S23와 태블릿 또는 동등 화면비 기기 준비, 저장 삭제 위험을 이해한 별도 테스트 앱/데이터로 사용자 검증. 기존 사용자 세이브를 테스트용으로 변경하지 않음.
5. 2023-11-13 이후 생성한 개인 계정이라면 [공식 요건](https://support.google.com/googleplay/android-developer/answer/14151465)에 따라 **12명 이상이14일 연속 참여하는 비공개 테스트** 후 프로덕션 접근 신청 필요. 내부 테스트 트랙만으로 대체되지 않음. 이 경우 최소14일 외부 일정이 추가됨.
6. 개인정보처리방침 공개 URL/연락처, 데이터 안전·대상 연령·광고 유무·등급 설문 사실 확인, 스토어 자료 최종 승인과 업로드/결제/심사 제출.

## 9. 변경 파일·작업트리·종료

| 파일 | 변경 |
|---|---|
| `docs/handoff/ANDROID_0170_STATUS_2026-10-22.md` | 이번 현황/실패/정책/후속 추정 인계 |
| `docs/handoff/CURRENT.md` | Android0170 진입 링크·최신 사용자 결정·사용자 확인 대기 추가 |

코드·데이터·스토리·밸런스·씬·그래픽/오디오·export_presets·프로젝트 설정 변경0. 이미지 생성/후처리/자산 연결 없음. 임시 스크립트4개·로그/JSON/CSV·APK/PCK/idsig·stage는 `tmp/android/`에만 있고 커밋 제외다. 새 작업트리는 처음 clean이며 기존 v131의 미추적 `assets/ui/kit/surface.gdshader.uid`는 그대로 보존했다.

Godot는 import → APK → PCK를 직렬 실행, 각 실행 전0/후0이고 이 작업이 띄운 엔진은 최대1개였다. 종료 시 **이 작업 소유0개**. 문서 커밋 뒤 최종 확인에서는 다른 작업 Godot2개가 관측됐으며 그대로 유지했다. PC 전체0개를 만들기 위해 다른 작업을 종료하지 않는다. 동급생 폴더/프로세스 변경·종료0, Computer Use0. 사용자 저장은 읽거나 수정하지 않았고 게임 자체를 실행하지 않았다. Steam Ready 패키지 작업0, main/origin/main/기존Android브랜치 변경0, 원격 작업0.

체크: 요청6항목 조사 및 산출물/크기 기록 완료, 실제 실패1개와 라이선스 제한 명시, 관련 체크 후 docs diff 확인·로컬 커밋. Android 출시 준비는 미완료이므로 **종료코드1 / PARTIAL / 사용자 확인 대기**로 인계한다.
