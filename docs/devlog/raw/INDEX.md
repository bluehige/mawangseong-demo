# 마왕성 개발기 원본 자료 창고 (`docs/devlog/raw/`)

> **목적**: 이 폴더는 유튜브(YouTube)뿐 아니라 **쓰레드(Threads)·인스타그램(Instagram) 카드뉴스/릴스** 등 어떤 포맷으로든 쉽게 재가공할 수 있도록, 5개월(`2026-07-01` ~ `2026-12-07`, 73활성일 · 1,227+커밋 · 112 PR · 4대 플랫폼)의 **1차 원문·수치·발언·버그·비포/애프터 스크린샷**을 압축 없이 보존한 마스터 원본 창고입니다.

---

## 1. 원본 파일 9종 한눈에 보기

| 파일 | 분량·성격 | 핵심 내용 | 가장 잘 맞는 채널 |
|---|---|---|---|
| [TIMELINE_FULL_COMMITS.md](TIMELINE_FULL_COMMITS.md) | **전체 연표 원장** | 73 활성 개발일 · 1,227+커밋 일별 로그, 월별 밀도, 최다 커밋일 TOP 10(`11/11` 101커밋!), 전체 릴리스 태그, PR #1~#112 전수 목록 | 유튜브 타임라인 · 쓰레드 "개발 N일차" |
| [FEEDBACK_AND_QUOTES_RAW.md](FEEDBACK_AND_QUOTES_RAW.md) | **실제 발언·피드백 29선** | `"이게 무슨 승급이야"`, `"1.4.0에서만 고쳐"`, `"자원 압박으로 복원"` 등 실제 개발자/플레이어 발언 → 조치 → 수치 결과 + SNS 한 줄 컷 팩 | 쓰레드 1줄 훅 · 인스타 인용 카드 |
| [DIALOGUE_COMEDY_SAMPLES_RAW.md](DIALOGUE_COMEDY_SAMPLES_RAW.md) | **코미디 대사 원문집** | v1.3.1 파일럿 **한국어 20줄(원문→1차→A→B + 개그 해설)** + 영어 B 5줄 + 간체 B 5줄 전량 원문 + 실물 명대사 3선 | 인스타 Before/After 캐러셀 · 쓰레드 |
| [ART_AND_UI_EVOLUTION_RAW.md](ART_AND_UI_EVOLUTION_RAW.md) | **아트·UI 7세대 변천사** | 2026-07-02 Day 2 와이어프레임 → 2층 수비 → Color B 432장 기각 → 57유닛 3면도 → 50,754노드 폰트 → 4종 아이콘 → 32승급 전체 표 → UI 5단계 타이포 → E18 2F→1F 교체 | 인스타 비포/애프터 · 유튜브 타임랩스 |
| [BUGS_AND_FAILURES_RAW.md](BUGS_AND_FAILURES_RAW.md) | **28대 버그·삽질 대백과** | `BUG-01`(웹 한글 전멸)부터 `BUG-28`(`GH013`·Android 드롭다운)까지 `발단 → 실패 시도 → 근본 원인 → 수치 증거 → 해결 → 교훈` 전수 해부 | 쓰레드 썰 · 유튜브 "삽질 TOP 10" |
| [BALANCE_AND_DATA_EXPERIMENTS_RAW.md](BALANCE_AND_DATA_EXPERIMENTS_RAW.md) | **밸런스·성능 실측 수치집** | x3 배속, 교전률 `0→83.3%`, RTX 3060 Ti `144.37 FPS`, S23 Ultra AAB 용량, v1.4.0 `0190a~g`·`0192a~b` 7차 실험표 & 나비효과, v1.5.0 쉬움 78% 역전 버그, v1.5.2 Arm B A/B 실측 | 유튜브 그래프 · 인스타 인포그래픽 |
| [PLATFORM_RELEASE_SAGA_RAW.md](PLATFORM_RELEASE_SAGA_RAW.md) | **4대 플랫폼 출시 연대기** | Web Demo(179 MiB LFS), Steam(App `5267750`, 7줄 P1, SC 자형 1,800자), Google Play(NDK 29/DPAPI/`BundletoolEnv.java`/Alpha 54명/프로덕션), STOVE(빌드 `55629` DRM) | 유튜브 플랫폼 비교 · 쓰레드 출시 팁 |
| [AI_MULTI_AGENT_OPS_RAW.md](AI_MULTI_AGENT_OPS_RAW.md) | **멀티 AI 실전 운영기** | Claude 헤드 × Codex `_orchestra` × Antigravity × `.game-wiki` 실전 분업, AI 사고 6건(거짓 PASS·11~16h 슬립·문자 그대로 함정·헤드 `0190g` 자책골), 로컬 인계 29커밋 최초 공개 | 쓰레드 AI 개발기 · 유튜브 핫토픽 |
| [STORY_CARDS_DATABASE.json](STORY_CARDS_DATABASE.json) | **구조화 콘텐츠 DB (32카드)** | 32개 독립 에피소드를 `id / date / category / channels / hook / facts / metrics / quotes / screenshots / source_docs` JSON으로 정리 (AI/스크립트 자동 가공용) | 쓰레드·인스타·유튜브 대량 가공 |

---

## 2. 채널별 "바로 꺼내 쓰기" 추천 지도

### 쓰레드 (Threads) — 짧은 훅 · 반전 썰 · 1인 개발 공감
1. **자동 검사 1,363,848건 PASS 5분 만에 사람이 버그 2개 잡은 썰** → [BUGS #25](BUGS_AND_FAILURES_RAW.md#bug-25-1363848검사-pass-5분-뒤-터진-실플레이-2대-결함--카드-무반응--pc-277600-프레임-깜빡임-2026-11-17--v140-0193a) + [3프레임 증거](../screenshots/v140_flicker_evidence_3frames.png)
2. **AI에게 "원래 모습 유지하며 승급 그려줘" 했더니 벌어진 참사 (167장 전량 폐기)** → [BUGS #21](BUGS_AND_FAILURES_RAW.md#bug-21-이게-무슨-승급이야--167-png-승급-파일럿-전량-반려-2026-11-10--v140)
3. **AI 헤드가 옛 지시서 잘못 넣어서 며칠 만든 밸런스를 AI 일꾼이 초기화해버린 실화** → [AI 운영기 #6](AI_MULTI_AGENT_OPS_RAW.md#2-ai-협업-중-실제로-터진-6대-리얼-사고-미화-없음)
4. **Steam Cloud 버그인 줄 알고 식은땀 흘렸는데 알고 보니 로컬 코드 7줄이었던 P1** → [BUGS #10](BUGS_AND_FAILURES_RAW.md#bug-10-steam-첫-정상-승리-v5-저장-실패-p1--cloud-장애가-아닌-코드-7줄-2026-10-13--v1211)
5. **디펜스 게임에서 적들이 몬스터 코앞을 무시하고 산책한 이유 (교전률 0.0%)** → [BUGS #12](BUGS_AND_FAILURES_RAW.md#bug-12-교전률-00-사건-몬스터-코앞을-무시하고-왕좌로-직행한-적군-2026-10-19--v130)
6. **도둑 1명이 200초 동안 188번 왕복 춤을 추며 전투를 안 끝내주던 이유** → [BUGS #22](BUGS_AND_FAILURES_RAW.md#bug-22-day-16-도둑-188회-왕복-무한루프--80px-교전-반경과-우회-도로의-늪-2026-11-13--v140-0190d)
7. **쉬움 난이도 적이 보통보다 78% 더 단단해진 황당한 이유 (`0.600 vs 0.3375`)** → [BUGS #27](BUGS_AND_FAILURES_RAW.md#bug-27-쉬움easy-적이-보통normal보다-78-더-단단하던-후반-체력-역전-버그-2026-11-29--v150)

### 인스타그램 (Instagram) — 카드뉴스 · 비포/애프터 캐러셀 · 투표형 게시물
1. **캐러셀 1: 5개월 그래픽 변천사** — [Day 2 와이어프레임](screenshots/day02_prototype_2026-07-02_web_fontfix.jpg) → [2층 구버전](../../design/v1213_uiux/audit/117_multifloor_valid.jpg) → [v1.3.0 1층](../screenshots/v130_01_free_placement.jpg) → [v1.5.2 장식/함정](screenshots/v152_management_filter_traps.jpg) → [v1.5.3 전투](../screenshots/v153_battle_fixed_hp_pc.jpg)
2. **캐러셀 2: 건조한 대사를 개그로 바꾸는 법** — [코미디 대사 20줄 원문](DIALOGUE_COMEDY_SAMPLES_RAW.md) + [바티 팩트폭격 샷](../../qa/0181_android_before_after.jpg)
3. **캐러셀 3: 실기기 버그 모음집 (웃픈 편)** — [레온 얼굴 가린 식량 팝업](../../qa/0179_before_s23.jpg) → [금테 뚫은 대화창](../../qa/0181_android_before_after.jpg) → [3프레임 깜빡임](../screenshots/v140_flicker_evidence_3frames.png) → [Android 커스텀 드롭다운](../screenshots/v153_android_touch_dropdown.jpg)
4. **투표형 게시물: 당신이라면 어떤 앱 아이콘을 고르겠나요?** — [4종 아이콘 512/96/48px 비교](../../qa/0180_icon_candidates.png)
5. **비포/애프터 2장 컷: 2층 계단 엔딩 → 1층 대홀 엔딩 리메이크** — [구 E18](../../art_archive/ending_two_floors_one_throne_legacy_v141.png) vs [신 E18](../../../assets/ui/endings/update4/ending_two_floors_one_throne.png)

### 유튜브 (YouTube) — 롱폼 개발기 · 쇼츠
- 요약 챕터 가이드([`docs/devlog/README.md`](../README.md) 및 `01~06`편)로 큰 줄기를 잡고, 본 `raw/` 문서의 **정확한 날짜·커밋 수·수치 표·실제 발언·실물 캡처**를 자막과 인서트 자료로 결합해 사용하세요.

---

## 3. 본 폴더 신규 추가 원본 스크린샷 17종 카탈로그 (`raw/screenshots/`)

> 기존 [`docs/devlog/screenshots/`](../screenshots/) 34종과 **단 1장도 중복되지 않는** 추가 역사·상세 화면 17종입니다.

| 파일명 | 시점 / 버전 | 화면 설명 |
|---|---|---|
| [day02_prototype_2026-07-02_web_fontfix.jpg](screenshots/day02_prototype_2026-07-02_web_fontfix.jpg) | 2026-07-02 / v0.1 | 개발 2일차 웹 데모 한글 폰트 수정 직후(보라 와이어프레임·`spike_corridor` 원문 노출) |
| [pre_v130_crown6_sprites_sheet.jpg](screenshots/pre_v130_crown6_sprites_sheet.jpg) | 2026-08~09 / v1.2.x | 초기 왕관 승급 6종 런타임 시트(v1.4.0 32형태 재설계의 기준선) |
| [v140_growth_review_day20.jpg](screenshots/v140_growth_review_day20.jpg) | 2026-11-15 / v1.4.0 | DAY 20 성장 돌아보기 3통계 카드 + LEVEL UP 동료 묶음 |
| [v140_memory_dialogue_slime.jpg](screenshots/v140_memory_dialogue_slime.jpg) | 2026-11-15 / v1.4.0 | 슬라임(푸딩) 유대 추억 대사 실물 화면 |
| [v140_personal_records_and_care.jpg](screenshots/v140_personal_records_and_care.jpg) | 2026-11-15 / v1.4.0 | 몬스터 식구 탭(가로 3 돌보기 카드 + 별명 + 개인 전적 2열 표) |
| [v140_difficulty_lower_modal.jpg](screenshots/v140_difficulty_lower_modal.jpg) | 2026-11-15 / v1.4.0 | 진행 중 난이도 낮추기 경고 모달(`유지하기` 기본 포커스) |
| [v140_facility_upgrade_barracks.jpg](screenshots/v140_facility_upgrade_barracks.jpg) | 2026-11-15 / v1.4.0 | 시설 강화 상세창(`병영 Lv1→Lv2`, 초록 비교, 하단 비용·확인 고정) |
| [v140_facility_synergy_decoy_spike.jpg](screenshots/v140_facility_synergy_decoy_spike.jpg) | 2026-11-15 / v1.4.0 | 시설 연계 미리보기(`미끼·가시` 칩 강조) |
| [v140_result_bond_up.jpg](screenshots/v140_result_bond_up.jpg) | 2026-11-15 / v1.4.0 | 결산 유대 상승(`동료 → 식구`) & 새 추억 바로 보기 버튼 |
| [v152_management_filter_traps.jpg](screenshots/v152_management_filter_traps.jpg) | 2026-12-05 / v1.5.2 | 관리 화면 `전체/시설/함정` 필터 + 밀치기 발판·폭발 지뢰 트레이 |
| [v152_decor_tray_pc.jpg](screenshots/v152_decor_tray_pc.jpg) | 2026-12-05 / v1.5.2 | 장식 6종 전투 보너스 트레이 (PC 1280×720) |
| [v152_decor_tray_android.jpg](screenshots/v152_decor_tray_android.jpg) | 2026-12-05 / v1.5.2 | 장식 6종 전투 보너스 트레이 (Android 1920×1080 터치 UI) |
| [v152_mode_select_ngplus.jpg](screenshots/v152_mode_select_ngplus.jpg) | 2026-12-05 / v1.5.2 | 2회차 다음 30일 모드 선택(`전선 연대기` vs `마왕 의회 회차`) |
| [v152_front_select_ngplus.jpg](screenshots/v152_front_select_ngplus.jpg) | 2026-12-05 / v1.5.2 | 2회차 작전 전선 선택(`용사의 서약 / 성광 정화 / 길드 회수`) |
| [v152_council_region_select.jpg](screenshots/v152_council_region_select.jpg) | 2026-12-05 / v1.5.2 | 마계 의회 5개 지역 선택 카드 |
| [v152_chronicle_archive.jpg](screenshots/v152_chronicle_archive.jpg) | 2026-12-05 / v1.5.2 | 기록실 · 연대기 4탭 화면 |
| [v152_duo_skill_loadout.jpg](screenshots/v152_duo_skill_loadout.jpg) | 2026-12-05 / v1.5.2 | 합동기 편성 화면(`포자 젤리 피난처`·`유령 이사 대작전`) |

### 저장소 내 바로 연결된 추가 역사·QA 이미지 (중복 복사 없이 원위치 링크)
- 2층 구버전 UI 감사: [`docs/design/v1213_uiux/audit/117_multifloor_valid.jpg`](../../design/v1213_uiux/audit/117_multifloor_valid.jpg)
- v1.2.13 UI 키트 비교: [`kit_A_ornate_gold.png`](../../design/v1213_uiux/kit/kit_A_ornate_gold.png) · [`kit_B_cute_dark.png`](../../design/v1213_uiux/kit/kit_B_cute_dark.png)
- S23 실기기 버그 & 수정 전후: [`0179_before_s23.jpg`](../../qa/0179_before_s23.jpg) · [`0181_android_before_after.jpg`](../../qa/0181_android_before_after.jpg)
- 앱 아이콘 4종 비교: [`0180_icon_candidates.png`](../../qa/0180_icon_candidates.png)
- E18 엔딩 2F→1F 일러스트 교체: [구버전 2F](../../art_archive/ending_two_floors_one_throne_legacy_v141.png) · [신버전 1F](../../../assets/ui/endings/update4/ending_two_floors_one_throne.png)
