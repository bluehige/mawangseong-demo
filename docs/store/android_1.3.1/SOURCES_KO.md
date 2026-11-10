# Android 0174 출처·제작 기록

- 작성일: 2026-10-23. 목표 버전: 1.3.1. 브랜치: codex/v131-android2. 작업 시작 SHA: 88a2f1aa6632292c09de20b9095f9d3f38b17625.
- 소개문: `steam/store/store_copy_bilingual.json`, `store_copy_schinese_candidate.json`, `STORE_PAGE_COPY.md`, `CONTENT_SURVEY_DRAFT.md`; 외부 `release/Steam-1.3.1-Ready/PATCH_NOTES_KO.txt`, `PATCH_NOTES_EN.txt`, `PATCH_NOTES_ZH_CN.txt`; `release/Stove-1.3.0-Ready/CONTENT_CHANGE_KO.md`와 패치노트. 기존 파일 수정0.
- 기존 Steam 중국어 JSON의 “미공개1.2.9” 문구는 역사적 상태다. 현재 `LanguageSettings.gd`의 ko/en/zh_CN과 0172h 3언어 검증 기록을 기준으로 새 Android 문구를 작성했다. 중국어 원어민 검토는 미실행.
- 현재 소스·기존 최종 APK 정적 조사: 권한0·백업false·런타임 통신/광고/결제/외부분석 미발견. SDK가 전혀 없다는 뜻이 아니다. 조사 APK SHA-256: `19faac3474f6dd970e329e92ef5b0b9e83fc0a5dfa2d2e213fc4fbdebec66f35`, 471241122bytes. 최신 release AAB는 미생성.
- 스크린샷: 0172h 제품 코드·현재 `scripts/data/scenes`를 복사한 격리 촬영 사본. Android 전용 텍스처 최적화/import를 재사용했다. 런타임 제품 변경0. 전용 AVD `Mawang0174_API36`, API36/x86_64, 촬영 전용 패키지 `com.dklee.mawangcastle.store0174`. 공개 제품 패키지가 아니다. 실기기 사용0·기존 게임 저장 접근0.
- 촬영 장면은 기존0172 성능 fixture의 초기 상태 준비를 재사용한다. DAY1/DAY27의 실제 배치·게임 UI·AI·전투 렌더이며, 연속 캠페인 진행으로 얻은 저장 상태가 아니다. DAY27 자원1200골드/600마나와 성장값은 fixture 설정이다. 스토리 문구는 `data/story/v122_main/day_01.json` 첫 장면 세 번째 cue 원문을 게임의 번역·표시기로 렌더한다. 새 스토리·가짜 번역·꾸며낸 게임 화면을 그리지 않았다.
- 휴대전화 원본2340×1080 → 중앙1920×1080 crop(x210,y0,x2130,y1080), PNG RGB. 태블릿 원본2560×1600 → RGB PNG 그대로. 등록용 스크린샷에 그림·텍스트·기기 테두리 합성0. NEXON MapleStory Bold/Light는 기존 제품 자산이며 변경0; 중국어용 기존 Noto fallback 변경0.
- 최초 후반 장면에서 촬영 fixture의 상단 GradeDayLabel이 DAY1로 남은 것을 발견했다. 제품 코드가 아닌 fixture를 수정하여 제품 `set_preview_day(day)`로 정상 날짜/등급 전환 후 지도·전투6장을 재촬영했다. 최초 미채택6장은 `Sources/rejected_header_fixture/`에 보존하며 등록용이 아니다. UI 글자를 이미지 편집으로 바꾸지 않았다.
- 최초 영어 대화 캡처는 fixture가 한국어 원문을 번역 처리 없이 넣어 본문이 한국어로 나왔다. 제품 번역함수 `LanguageSettings.story_text`와 기존 카탈로그의 실제 영어 문장을 사용하도록 fixture만 수정하고 영어 대화1장을 재촬영했다. 미채택 원본은 `Sources/rejected_story_fixture/`에 보존한다. 새로운 번역을 만들어 캡처에 덧씌우지 않았다.
- 최종 영어 대화는 카탈로그 값·실제 RichTextLabel 문자열이 `The drops on the ceiling appear to be trembling first.`로 일치했고,960px 사본 OCR도 동일 문장을 인식했다. 최종 태블릿에는 제품의16:9 유지에 따른 상하 여백이 원본 그대로 있다. 영어 상단 HUD의 등급과 자원 텍스트 간격이 좁은 기존 표시도 제품 그대로 보존했다.
- 이미지 직접 열람은 참조2·생성 최종2·휴대전화9·태블릿2, 합계15장, 모두 긴 변960px 이하. 미채택 최초 한국어 전투와 영어 대화 각1장도15장에 포함했다. 수정한 영어 대화는 추가 열람 없이 표시 문자열·OCR로, 수정한 한국어 전투는 같은 날짜 전환 함수와 영어/태블릿 대표 화면으로 확인했다. 모든 최종 파일을 사람이 직접 열었다고 주장하지 않는다.
- 직접 이미지 열람·최종 캡처 결과는 날짜별 핸드오프에 확정 기록한다. 원본은 직접 열지 않고960px 이하 사본만 검토한다. 촬영 helper·실제 fixture와 로그는 이 작업트리 `tmp/android_0174/`, 사본은 외부 패키지 `Evidence/capture_scripts/`에 보관한다. 이 helper는 스토어 이미지 제작용이며 제품 코드·CI 테스트가 아니다.

## 생성 그림

내부 `image_gen` 2호출(아이콘1·피처1), 외부 생성 서비스·API·코드로 그림 생성0. 생성 원본은 사용자 지정 외부 패키지의 `Sources/imagegen/`에 보관한다. 게임 런타임에는 연결하지 않으며 이 자료 폴더의 `Graphics/common/`만 등록용이다. 생성기 기본 원본도 삭제하지 않았다.

### 아이콘

Generation model: GPT internal image generation
Generated date: 2026-10-23
Target version: 1.3.1
Source image path: Sources/imagegen/app_icon_raw.png
Runtime image path: Graphics/common/app_icon.png

위 Runtime 필드는 이 패키지에서 사용하는 최종 **스토어용** 파일을 뜻하며 게임 런타임 추가를 뜻하지 않는다. 편집 참조: `assets/sprites/ui/ui_icon_infamy.png`(128×128), 같은 파일의 사본 `Sources/imagegen/icon_reference.png`. 불투명 출력 요청, 새 검은 자주색 배경으로 기존 마젠타 배경을 대체. 생성 원본1254×1254 → Lanczos512×512·RGBA PNG. 알파는 전부255인 불투명 파일로 검사한다.

프롬프트 원문:

> Use case: identity-preserve. Asset: Google Play 512x512 app icon, square output. Faithfully refine the reference game's existing circular demon seal emblem: obsidian and purple magic outer seal, gold small points, red central embossed demon face, dark fantasy painted 2D game asset. Remove the flat hot magenta/chroma background and replace with a subtle full-bleed near-black plum background. Preserve the identity, silhouette, relative arrangement, red face and purple/gold palette of this exact emblem. Make the emblem crisply readable at icon size, centered and occupying 85% of canvas. Do not add characters, letters, text, logos, badges, rounded square corners, drop shadow outside canvas or unrelated art. Solid opaque square, no transparency. Deliver the icon only.

### 피처 그래픽

Generation model: GPT internal image generation
Generated date: 2026-10-23
Target version: 1.3.1
Source image path: Sources/imagegen/feature_graphic_raw.png
Runtime image path: Graphics/common/feature_graphic.png

편집 참조: `assets/ui/v1213/title_monster_court.png`, 사본 `Sources/imagegen/title_reference.png`. 생성 원본1794×877 → 중앙 비율 맞춤 크롭·Lanczos1024×500·RGB PNG. 투명 출력 요청하지 않음. 문구가 없어 새 글꼴 합성0. 기존 등장인물·타이틀 회랑 키아트의 재구성이며 게임 화면 스크린샷으로 사용하지 않는다. 최종 외관은 사용자 확인 대기다.

프롬프트 원문:

> Use case: compositing, ads-marketing. Asset: Google Play feature graphic for the existing game Who Guards the Demon Castle? Landscape composition exactly 1024:500 aspect ratio. Adapt this reference key art faithfully into a wide banner: preserve the same youthful male demon lord seated on his purple/gold throne at top center and the recognizable cute monster companions from this image, blue shield slime, goblin, little imp/dragon, mushroom and skeleton musicians, arranged along the left and right bottom edges; warm candlelit ornate purple gothic throne hall, gold details. Preserve illustrated painterly 2D game style and actual character designs; do not introduce new characters. Strong throne centered slightly above midpoint, companions toward side margins; balanced hierarchy, legible silhouettes, crop safe. Text: none. No words, fake game UI, slogans, device frames, store badges, ranks, price, launch claims or watermarks. Full-bleed opaque promotional key art only, not a gameplay screenshot.
