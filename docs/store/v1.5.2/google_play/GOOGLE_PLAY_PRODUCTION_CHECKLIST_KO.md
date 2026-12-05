# Google Play 프로덕션 정식 출시 점검표 (`v1.5.2` / `versionCode 10502`)

작성일: `2026-12-05` · 패키지명: `com.dklee.mawangcastle`

---

## 1. 트랙 운영 및 버전 전략
- [x] 비공개 테스트(Alpha) 14일 요건 통과 및 **프로덕션 액세스 권한 승인 완료**
- [ ] **1단계 오픈(사용자 승인 후)**: 현재 Alpha에 게시된 `1.5.1 (10501)`을 프로덕션 트랙에 먼저 오픈하거나,
- [ ] **2단계 `1.5.2 (10502)` 업데이트(Stage 6 빌드 후)**: `release/Android-1.5.2-Ready/`의 서명된 AAB(`10502`)를 프로덕션에 업로드해 `10501 → 10502` 덮어쓰기 업데이트 진행
- [ ] **실기기 최종 스모크**: `10501 → 10502` 덮어쓰기·홈 버튼 복귀·길목 드래그·권능 조준 확인([V152_STAGE4_QA_REPORT.md](../../../design/reports/V152_STAGE4_QA_REPORT.md))

---

## 2. 스토어 등록정보 (`docs/store/v1.5.2/google_play/` & `marketing/v1.5.2/`)
- [ ] **앱 이름 / 간단한 설명(≤80자) / 자세한 설명(≤4,000자)**:
  - `ko-KR`: `google_play/ko-KR/` (`title.txt`, `short_description.txt`, `full_description.txt`)
  - `en-US`: `google_play/en-US/`
  - `zh-CN`: `google_play/zh-CN/`
- [ ] **출시 노트(≤500자)**: `google_play/release_notes_ko-en-zh-CN.txt` 입력
- [ ] **공통 그래픽**: 기존 `512×512` 앱 아이콘 & `1024×500` 피처 그래픽 유지(또는 필요 시 확인)
- [ ] **휴대전화 스크린샷 (한·영·중 3언어 각 6장, `1920×1080` RGB PNG)**:
  - `ko-KR`: `marketing/v1.5.2/screenshots/mobile/ko/01..06.png`
  - `en-US`: `marketing/v1.5.2/screenshots/mobile/en/01..06.png`
  - `zh-CN`: `marketing/v1.5.2/screenshots/mobile/zh_CN/01..06.png`
  - 권장 순서: `01_demon_powers_battle → 02_telegraph_counter → 03_road_traps_synergy → 04_castle_life_decorations → 05_endings_archive_e18 → 06_cycle_hearts_extension`

---

## 3. 국가 · 가격 · 등급 · 데이터 보안 · 개인정보처리방침
- [ ] **국가 / 가격**: 프로덕션 배포 국가 및 유료 가격(유료 매절형, 인앱 결제 없음 · 광고 없음) Play Console에서 최종 확인
- [ ] **콘텐츠 등급(IARC) & 대상 연령**: [IARC_AND_AUDIENCE_KO.md](../../android_1.3.1/IARC_AND_AUDIENCE_KO.md) 기준 재확인 (판타지 폭력 · 가벼운 욕설 · 대상 연령 13세 이상 · 아동 대상 아님 · 광고 없음)
- [ ] **데이터 보안(Data Safety)**: [DATA_SAFETY_KO.md](../../android_1.3.1/DATA_SAFETY_KO.md) 기준 유지 (`permissions/internet=false`, `user_data_backup/allow=false`, 외부 전송·공유 없음)
- [ ] **개인정보처리방침 URL**: 공개 웹페이지 `https://bluehige.github.io/mawangcastle/` 정상 접속 확인

---

## 4. Stage 6 빌드 산출물 분리 규칙 (출시 전 최종 확인)
- **Steam Windows 패키지**: `release/Steam-1.5.2-Ready/` (EXE/PCK + Steamworks VDF + `steam_v152_cover_*_800x450.png` & `steam_v152_header_*_1920x622.png`)
- **Google Play Android 패키지**: `release/Android-1.5.2-Ready/` (서명된 AAB `versionCode=10502` / `versionName="1.5.2"` + `release_notes_ko-en-zh-CN.txt`)
- Steam 전용 문구(`[h2]`, `[img]`, `Windows PC`, `ESC`)와 Android 문구가 서로 섞이지 않았는지 `validate_v152_store.py`로 자동 검증(`PASS`)합니다.
