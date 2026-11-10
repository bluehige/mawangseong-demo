# 0180 / 1.3.3 앱 아이콘·이름·서명 빌드

작성일: 2026-11-01 KST. 시작 `codex/v133 / 1221c45daf31c6c1f2110f74d7a5909087ba78e6`.
0179 정산·문구·카드 트레이와 0179b 글자 확대·크기 설정을 포함한다.

## 아이콘

[4개 후보 및 512/96/48px 비교](0180_icon_candidates.png)에서 **2번, 왕관 푸딩과 작은 성**을 채택했다. 가장 둥글고 밝은 파란 덩어리와 표정이 작은 크기에서도 구분된다. 다른 후보의 원본도 `assets/branding/icon_candidates/candidate_01.png`~`candidate_04.png`에 보존했다.

- GPT 내부 image_gen 4회, 모두 `transparent_background=true`. 실제 원본 1254×1254 RGBA, 알파 0..255 확인.
- [생성 프롬프트·원본·가공 기록](../../assets/source/imagegen/v133_app_icon_0180/SOURCE.md). 원본 보존 사본은 바이트가 같다.
- 그림을 코드로 그리거나 필터·배경 제거를 적용하지 않았다. 크기 조정, 투명 여백 크롭, 크림색 배경 합성, ICO 인코딩만 수행했다.
- 앱 PNG 512, ICO 16/24/32/48/64/128/256, Android 일반 192 및 적응형 foreground/background 432.
- foreground에서 알파 16 이상인 주요 형태의 중심 반경 127px, 안전 원 반경 132px 이내. 생성 알파는 보존했다.
- Play 아이콘은 PNG IHDR 512×512, 8bit RGBA = 32bit, 292,638 bytes.
- 게임 내 악명 `assets/sprites/ui/ui_icon_infamy.png`는 시작 HEAD와 바이트 동일하다. 미사용 후보는 `.gdignore`로 export에서 제외한다.

## 이름·버전

| 항목 | 결과 |
|---|---|
| ko 기본 앱·창 제목 | 마왕님, 마왕성은 누가 지켜요? |
| en | Who Guards the Demon Castle? |
| zh / zh_CN | 谁来守护魔王城？ |
| 프로젝트 / Android / PE | 1.3.3 / 10303 / 1.3.3.0 |
| Windows EXE 설명 | 마왕님, 마왕성은 누가 지켜요? v1.3.3 QA |
| 새 QA 바로가기 | 마왕님, 마왕성은 누가 지켜요？.lnk |

Windows 파일명에서 ASCII `?`를 사용할 수 없어 바로가기 파일명만 전각 `？`를 사용했다. 설명·창 제목·제품명은 정식 표기를 유지한다. 기존 Desktop 관련 바로가기는 발견되지 않았다.

HEAD에서 축약 제품명이 있던 곳은 Android `package/name="마왕성"` 한 곳이며 수정했다. 게임의 한국어·영어·중국어 타이틀 로고를 직접 확인했고 모두 정식 제목이다. 메뉴·창 제목의 텍스트 검색에서도 축약 제품명은 추가 발견되지 않았다. 본문·성 등급·대사의 일반 명사 ‘마왕성’은 변경하지 않았다.

Godot 4.6 Android 템플릿은 `values-zh`를 사용하므로 `config/name_localized`에 `zh` 별칭을 함께 등록했다. 설정 항목은 [공식 Android export 문서](https://docs.godotengine.org/en/4.6/classes/class_editorexportplatformandroid.html), 이름 생성 동작은 [4.6.3 소스](https://github.com/godotengine/godot/blob/4.6.3-stable/platform/android/export/gradle_export_util.cpp)로 확인했다.

## 산출물과 무결성

폴더: `C:/Users/blueh/Desktop/진행중인프로젝트/codex/마왕성/release/Android-1.3.3-Test/`

- `mawangcastle-1.3.3-10303-release.aab`: **417,069,887 bytes**
- SHA-256: `6437054e674a50125f7dfea289f40bdd591e55dc7d0287aeb1d2b6ef37fe5f92`
- `release_notes_ko-en-zh-CN.txt`, `store_icon_512.png`, `Evidence/verification_0180.json`.
- 업로드 인증서 SHA-256: `cc29af5c2a59b1eec1da2e031d6ea4ed20c4ca33e001dfea48aa61296aa232fc`. 이번에 실제 JKS에서 읽은 공개 인증서 및 0173b/0177과 동일.
- DPAPI 비밀번호는 서명 프로세스의 메모리·환경 변수로만 전달했다. 인자·파일·로그·커밋에 평문 저장하지 않았다.
- 기존 `tools/build_android_release.ps1`의 무서명 export → jarsigner → bundletool → 분할 APK 서명 검증 경로를 사용했다. 내부 1.3.1 파일명은 유지하고 manifest 검증 후 최종 이름으로 복사했다.
- base ZIP 26,098,933 bytes, base 다운로드 26,138,300, install-time 자산 추정 388,671,832, 전체 다운로드 추정 414,810,132. 기존 분리 구성 유지.
- Windows QA는 별도 `release/Windows-1.3.3-QA/`. Steam Ready·Android 1.3.1/1.3.2 폴더는 변경하지 않았다.

## 검증

| 검증 | 결과 |
|---|---|
| Android SDK/NDK preflight | PASS, 추가 설치 없음 |
| AAB 도구 unittest / 텍스트 검사기 | 6/6 / 9/9 PASS |
| 최종 AAB CRC / jarsigner / bundletool validate / 분할 APK 서명 | PASS |
| bundletool manifest·resources | 1.3.3/10303, 기존 package, 3언어 이름, 일반·적응형 아이콘 확인 |
| Windows QA export·PE 정보·EXE 타이틀 부팅 | PASS |
| Windows 창·작업표시줄 아이콘 | [실제 OS 캡처](0180_windows_icon.png). 추출 EXE 아이콘과 작업표시줄 24px 패턴 일치도 0.932 |
| Windows 실제 export PCK 기능 시험 | 30/30 PASS. 새 게임·보통 난이도·세 동료 수동 배치·DAY1 자연 승리·정산 열기·글자 크기 적용/재읽기 |
| 최종 AAB를 분할 APK로 에뮬레이터에 설치 | PASS, [런처 캡처](0180_launcher.png), 3언어 정식 이름 리소스 확인 |
| 실제 AAB ARM64 실행 | **FAIL / 미해결**: 타이틀·새 게임·DAY1 관리까지 확인 후 배치 조작에서 SIGSEGV |
| x86_64 검증 APK 기능 시험 | **30/30 PASS, 런타임 오류 0**. [DAY1 실제 OS 화면](0180_android_battle.png), [정산 상세·글자 크기 화면](0180_android_settlement_settings.png) |
| 실제 S23 | 미연결. `adb -P 5039 -s R3CW10TRNGK get-state` 읽기만, 폰 설치·삭제·데이터 초기화 없음 |
| 전체 회귀·전체 플레이·별도 전체 검수 | NOT_REQUESTED |

Windows 기능 시험은 배포한 PCK를 같은 버전의 개발용 엔진으로 읽어 시험 장면을 실행했다. 별도로 실제 QA EXE의 정상 진입·제목·아이콘을 확인했다. 정식 template EXE는 외부 장면 경로 override를 지원하지 않아 이 둘을 구분한다. 기존 ExpansionObjectivesScreen UID 경고는 텍스트 경로로 대체되며 최종 기능 시험의 런타임 오류는 0이다.

ARM64 실패 환경: Android 16 x86_64 AVD `Mawang0180`, arm64 native bridge, OpenGL ES Translator. GLThread의 null pointer / SIGSEGV, APK에 포함된 `libgodot_android.so` 스택. **번역 환경 문제인지 제품/엔진 문제인지는 확정하지 않았다.** AAB 서명·이름·아이콘 검증 통과와 플레이 통과를 혼동하지 않는다. 실기기 검증 없이 정식 실행 검수 완료로 판정하지 않는다.

x86_64 검증 APK는 같은 최종 Android 소스·자산에서 별도 debug 패키지 `com.dklee.mawangcastle.qa0180`와 시험 진입점으로 만들었다. 실제 AAB와 바이너리가 다르므로 ARM64 AAB 검수를 대체하지 않는다. DAY1 자연 승리(26.78초, 왕좌 1500/1500) 뒤 실제 정산 상세·글자 크기 1.3 적용/재읽기를 확인했다. 캡처 시점의 짧은 전투 반응/업적 알림이 상세/설정 일부와 겹친 모습도 그대로 보관했다. 이 캡처를 전 화면 시각 검수 PASS로 해석하지 않는다.

직접 이미지 열람은 사본/비교판 포함 **15회**, 모두 가로·세로 960px 이하. 추가 이미지 열람은 수행하지 않는다. 텍스트·알파·크기·리소스 검사와 실제 화면 열람을 구분했다.

Play 출시 노트는 ko 211자 / en 348자 / zh-CN 131자. [Steam용 3언어 초안](../store/v1.3.3/steam_patch_notes.md)과 게임 내 업데이트 표시도 1.3.3 내용으로 정리했다. 상점 게시·업로드는 수행하지 않았다.
