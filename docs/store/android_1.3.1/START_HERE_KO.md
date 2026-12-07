# Play 등록 자료 — Android 1.3.1

**사용자 확인 대기. 등록 자료 초안이며 Play Console 로그인·입력·제출은 수행하지 않았습니다.** 0173b의 실제 AAB·서명·용량 검증 상태와 Play 업로드 순서는 `AAB/START_HERE_KO.md`에서 확인합니다.

## 사용자가 입력할 순서

1. **운영 정보 확정**: 운영자명, 지원 이메일, 실제 시행일, 문의 보관·삭제 기준, 대상 연령, 가격·판매국을 정합니다. 개인정보처리방침의 대괄호를 채워 `Privacy/PRIVACY_KO.md`, `Privacy/PRIVACY_EN.md` 내용을 공개 웹페이지로 게시하고 URL을 확보합니다. 게시·URL 운영은 사용자 몫입니다. 현재 앱 내부의 방침 표시·링크는 준비되지 않았으므로 출시 전 별도 연결이 필요합니다.
2. **앱 만들기/기존 앱 확인**: 기본 언어 한국어, 게임, 앱 이름을 확인합니다. 가격은 임의 지정하지 않았습니다. 패키지 `com.dklee.mawangcastle`, 예정 버전 `1.3.1 / 10301`입니다. 최초 업로드 뒤 패키지명이 고정되므로 촬영용 임시 APK를 업로드하지 않습니다.
3. **기본 스토어 등록정보**: `Listing/ko-KR/`의 `title.txt`, `short_description.txt`, `full_description.txt`를 각 필드에 복사합니다. 번역 추가에서 영어(미국) `en-US`, 중국어(간체) `zh-CN` 폴더를 같은 방식으로 입력합니다. JSON 원본은 `Listing/listing.json`입니다. Steam BBCode·PC 조작 문구는 제거했고, 순위·최고·가격·출시 등급 주장을 넣지 않았습니다.
4. **공통 그래픽**: 각 언어의 앱 아이콘은 `Graphics/common/app_icon.png`(512×512), 피처 그래픽은 `Graphics/common/feature_graphic.png`(1024×500)를 사용합니다. 피처는 문구 없는 키아트여서 3개 언어에 공용으로 사용할 수 있습니다. 생성 글꼴·광고 문구는 없고 게임 캡처의 기존 NEXON MapleStory 글꼴을 유지했습니다.
5. **휴대전화 스크린샷**: 한국어는 `Graphics/phone/ko/`, 영어는 `Graphics/phone/en/`의 각 6장입니다. 권장 업로드 순서는 `02_defense_plan → 05_battle → 03_companion → 04_castle_map → 06_story → 01_title`입니다. 중국어 전용 캡처는 이번에 만들지 않았습니다. 중국어 번역 등록정보의 그래픽은 기본 한국어 세트를 사용하는 초안이며, 중국어 화면 세트를 원하면 추가 촬영합니다.
6. **태블릿 스크린샷**: `Graphics/tablet/ko/04_castle_map.png`, `05_battle.png` 2장(2560×1600)을 사용합니다. 둘 다 전용 에뮬레이터 화면이며 실태블릿 촬영은 아닙니다. Console에 7인치·10인치 항목이 따로 나타나면 동일 에뮬레이터 자료임을 전제로 확인합니다. 서로 다른 실기기를 검증한 것으로 기록하지 않습니다.
7. **앱 콘텐츠**: `Forms/DATA_SAFETY_KO.md`의 수집·공유 없음 근거를 읽고 데이터 보안 답안을 입력합니다. `Forms/IARC_AND_AUDIENCE_KO.md`를 참고해 광고 없음, 계정 없이 접근 가능, 대상 연령 제안 13–15/16–17/18세 이상을 검토합니다. IARC에는 판타지 폭력·가벼운 욕설을 반영합니다. 예상 답안의 시각 확인 항목은 제출 전에 사용자가 확인합니다. STOVE의 기존 PC판 12세 등급을 Android IARC 결과로 복사하지 않습니다.
8. **빌드와 테스트**: `AAB/START_HERE_KO.md`에서 서명 종류, 인증서 SHA-256, 실제 분할 다운로드 용량과 검증 결과를 먼저 읽습니다. **release 업로드 키로 서명한 AAB만** Play 내부 테스트에 올립니다. debug 시험 AAB이거나 키 생성 대기이면 같은 문서의 짧은 재서명 명령을 먼저 실행합니다. `Sources/`의 캡처나 작업트리의 촬영 APK는 앱 배포 파일이 아닙니다. 자료 검증 PASS는 등급 발급·Play 심사 통과가 아닙니다. 내부 테스트·등록·제출·공개는 사용자가 별도로 진행합니다.

## 원본과 등록용 이미지

휴대전화 원본은 `Sources/screenshots/phone/`에 **2340×1080**으로 보관했습니다. 등록용은 이 중 좌우 210px씩의 여백을 잘라 **1920×1080**으로 만들었습니다. 게임 UI·그림·문구를 합성하거나 크기를 늘리지 않았습니다. 태블릿 등록용은 2560×1600 원본 그대로입니다. 원본 폴더를 등록용 대신 업로드하지 마세요.

촬영은 전용 API36 에뮬레이터의 독립 패키지에서 실제 게임 UI·번역·전투를 렌더했습니다. 스토어 장면 확보를 위한 테스트 시작 상태를 사용했으며 캠페인 완주나 S23 실기기 측정 증거로 세지 않습니다. DAY27 장면의 자원·성장은 촬영용 fixture이고, 스토리 문구는 본편 DAY1 원문과 게임 번역을 사용합니다. 세부 기록은 `Evidence/SOURCES_KO.md`와 `asset_manifest.json`에 있습니다.

## 폴더와 검증

`Listing/` 소개문 / `Graphics/` 등록용 PNG / `Forms/` 양식 초안 / `Privacy/` 한·영 방침 / `Sources/` 생성·캡처 원본 / `Evidence/` 출처·검증. Git에는 문서·검증 도구만 넣고 로컬 캡처·빌드는 넣지 않습니다.

소스 작업트리에서 `python tools/release/validate_android_store.py`로 글자 수·이미지 규격·장수·원본 크롭 일치·체크섬을 검증합니다. 결과는 `Evidence/validation.json`이며 실패 시 종료코드 1입니다. 이미지 직접 검토는 긴 변 960px 이하 사본, 총15장 이내로 제한합니다. 전체 회귀·전체 플레이 검수는 요청받지 않았습니다.

공식 기준 확인일: 2026-10-23. [스토어 입력·30/80/4000자](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en), [그래픽 규격](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en), [개인정보처리방침 정책](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en). 2340×1080 원본은 2:1 제한을 초과하므로 등록용을 따로 제공합니다. 방침은 공개 웹페이지와 앱 내부에 제공해야 하며, 이 작업에서는 앱 코드와 게시 URL을 변경하지 않았습니다.
