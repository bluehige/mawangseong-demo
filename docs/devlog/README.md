# 🎬 마왕성 개발기 — YouTube 제작용 전체 아카이브 (v0.1 ~ v1.5.3)

> **게임 제목**: 마왕님, 마왕성은 누가 지켜요? (*Who Guards the Demon Castle?* / *谁来守护魔王城？*)
> **엔진**: Godot 4.6.3 (2D 쿼터뷰 / 아이소메트릭 마왕성 방어 게임)
> **개발 기간**: `2026-07-01` ~ `2026-12-06` (**159일**, 5개월 6일)
> **누적 규모**: 총 **1,224+ 커밋** · **111+ PR** · **3개 언어(한국어·영어·간체 중국어)** · **3대 플랫폼 동시 배포(Steam · Google Play · STOVE)**
> **개발 방식**: 1인 개발자 + AI 협업(Claude 헤드 기획·검증 × Codex/GPT 일꾼 `_orchestra` 큐 구현 × Antigravity 보조)
> **아카이브 기준일**: `2026-12-07` (제품 기준선 `v1.5.3` / Android `10503` / 태그 `v1.5.3 @ 1be15bd7`)

---

## 1. GitHub 비교 결과 — 무엇이 빠져 있었고 무엇을 올렸는가?

`2026-12-07` 기준 GitHub 공개 저장소(`bluehige/mawangseong-demo`)와 로컬 작업 공간을 전수 비교한 결과는 아래와 같습니다.

| 비교 항목 | 비교 전 GitHub 상태 | 로컬 최신 상태 | 차이(공백) | 이번 업로드 조치 |
|---|---|---|---|---|
| **기본 브랜치 (`main`)** | `d0e9436f` (**v1.3.0**, `2026-10-20`, PR #111) | `1be15bd7` (**v1.5.3**, `2026-12-05`) | **368커밋 지연** (`v1.3.1`~`v1.5.3` 전체 미반영, `GH013` 규칙 차단) | `repository-policy` 통과 PR로 `main`을 `v1.5.3` + 개발기 아카이브까지 완전 동기화 |
| **저장소 대문 (`README.md`)** | `# 마왕성 데모 1.2` / `현재 패치 후보는 1.3.0` | 정식 `v1.5.3` 3대 플랫폼 배포 완료 | 1.5개월 전 옛 설명 방치 | `v1.5.3` 최신 현황과 개발기 아카이브 바로가기로 전면 갱신 |
| **GitHub Releases** | `v1.2.7` (`2026-09-13`)에서 정지 | `v1.5.3` (`2026-12-06`) 태그까지 존재 | `v1.2.8`~`v1.5.3` 릴리스 노트 누락 | 기존 불변 태그(`v1.3.0`, `v1.5.1`, `v1.5.2`, `v1.5.3`)에 상세 릴리스 노트 등록 |
| **작업 내역·삽질·피드백 문서** | `docs/handoff/`·`docs/qa/`에 파편화, 작업 공간 루트 `HANDOFF_V140_HEAD.md`는 원격에 없음 | 6개월치 삽질·실험·실기기 피드백·자동화 실패 사례 보유 | 유튜브 제작용으로 한눈에 볼 수 있는 종합 기록 부재 | 본 **`docs/devlog/` 7개 종합 문서**로 시대순·사건별 완전 정리 |
| **증거 스크린샷 & 비교 이미지** | `tmp/`, `marketing/`, `mawangseong/tmp/` 등에 흩어져 있어 GitHub에 미업로드 | 3프레임 PC 깜빡임 증거, v1.4.0 19화면 오버뷰, v1.5.2 36장 공식 캡처, v1.5.3 고정 HP/터치 드롭다운 등 보유 | GitHub에서 핵심 비포/애프터 이미지를 볼 수 없음 | **신규 선별 34장(`docs/devlog/screenshots/`) + 기존 저장소 내 20+ 증거 이미지 직접 링크**로 총 55+장 완성 |
| **v1.5.0 이미지 출처 (`SOURCE.md`)** | 11개 이미지(함정 3종·마왕 권능 4종·E18 신일러스트)가 옛 정책 경로(`assets/source/imagegen/`)에 미등록 | `assets/maps/.../SOURCE.md` 등에만 기록 | `repository-policy` CI 실패 원인 | `assets/source/imagegen/v150_*/SOURCE.md` 정식 등록 + `Antigravity image-generator`·`source-only` 정책 정비 |

> **올리지 않은 비공개/제외 항목**: `private/`(서명 키·비밀 파일), Android 서명 원본(`Documents\MawangCastle-Signing`), 대용량 바이너리 빌드(`release/`, `.exe`/`.aab`/`.pck`), 작업 큐 원문 로그(`_orchestra/`)는 보안 및 저장소 정책에 따라 일절 업로드하지 않았습니다.

---

## 2. 한눈에 보는 전체 타임라인 (159일의 진화)

```mermaid
flowchart LR
    P1["2026-07-01~15\nv0.1~v0.5\n첫 프로토타입·쿼터뷰·웹데모"] --> P2["2026-07-16~10-13\nv1.2.0~v1.2.10\nUI 대개편·3개국어·스팀 승인"]
    P2 --> P3["2026-10-13~20\nv1.3.0\n2층→1층 자유배치 대개편\n(옛 origin/main 정지점)"]
    P3 --> P4["2026-10-20~24\nv1.3.1\n432전멸→57종 리드로우\n개그 대사·S23 10분 발열 사투"]
    P4 --> P5["2026-10-26~11-02\nv1.3.2~v1.3.3\n카드 트레이·폰트 5만노드\nS23 대사창 무효선언·Play Alpha"]
    P5 --> P6["2026-11-10~23\nv1.4.0\n승급 32형태 재도전·난이도 대삽질\n136만 검사 뚫은 PC 깜빡임"]
    P6 --> P7["2026-11-26~12-01\nv1.4.1~v1.5.1\n내 식구 만들기·95% 경량화\n길목배치·함정·카운터·마왕권능"]
    P7 --> P8["2026-12-05~06\nv1.5.2~v1.5.3\n온보딩·고정 HP판·안드로이드 드롭다운\nSteam·Play·STOVE 3대 플랫폼 접수"]
```

### 버전별 마일스톤 요약표

| 버전 | 기간 | 핵심 커밋/태그 | 출시 플랫폼 | 한 줄 요약 (업데이트 + 대표 삽질) | 상세 문서 |
|---|---|---|---|---|---|
| **v0.1 ~ v0.5** | `07-01 ~ 07-15` | `62ddd214` ~ `v0.2.3` / `v0.3.0` | GitHub Pages 웹 데모 | 2주 만에 30일 캠페인·쿼터뷰·의회·Lyria 음악 완성 / 장식 레이어 입력 가로채기 핫픽스 3연발 | [01장](01_PROTOTYPE_TO_V1210.md) |
| **v1.2.0 ~ v1.2.10** | `07-16 ~ 10-13` | `v1.2.0` ~ `v1.2.10` | Steam (KO/EN/ZH-CN) | 지시 전투·UI/UX U1~U5 전면 재설계·한국 등급분류·Valve 승인 / v1.2.9 첫 실행 방어 블로킹 긴급 수정 | [01장](01_PROTOTYPE_TO_V1210.md) |
| **v1.3.0** | `10-13 ~ 10-20` | `v1.3.0` (`d0e9436f`) | Steam · STOVE | **2층 방 연결 → 1층 평면 자유 배치** 대수술 · 도전과제 100종 · PR #110/#111 (이후 `origin/main` 정지) | [02장](02_V130_MAP_OVERHAUL_AND_V131_ART_DIALOGUE_SAGA.md) |
| **v1.3.1** | `10-20 ~ 10-24` | `codex/v131`, `v131-android2` | Steam 내부 · Android S23 | 색 조화 B **432/432 전멸** → 바이블·연결 알파 57종 리드로우 / 대사 개그 A/B·크레딧 중단 / S23 10분 34→57 FPS | [02장](02_V130_MAP_OVERHAUL_AND_V131_ART_DIALOGUE_SAGA.md) |
| **v1.3.2 ~ v1.3.3** | `10-26 ~ 11-02` | `codex/v133 @ 29990e4c` | Steam · Play Alpha(54명) | 하단 카드 트레이 · 폰트 50,754노드 대수술 · 아이콘 4종 후보 · **0181r S23 대사창 자동검사 무효 선언** | [03장](03_V132_V133_MOBILE_UX_AND_REAL_DEVICE_REALITY.md) |
| **v1.4.0** | `11-10 ~ 11-23` | `codex/v140 @ 5673d250` | (1.4.1에 통합) | 승급 32형태 **"이게 무슨 승급이야"** 167장 폐기→재도전 · 난이도 75분×수차례 대삽질 · **136만 건 PASS 후 1분 만에 걸린 카드 클릭 & PC 277프레임 깜빡임** | [04장](04_V140_GROWTH_DIFFICULTY_AND_136M_TEST_PARADOX.md) |
| **v1.4.1** | `11-26 ~ 11-28` | `codex/v141 @ db12cc25` | Steam (1.3.3→1.4.1 통합) | **내 식구 만들기**(지도 대기 모션·즉시 쓰다듬기·특식 +8%·1회차 합동기·4탭) · 프로필 JSON **24.78MB→1.03MB(-95.8%)** | [05장](05_V141_TO_V153_STRATEGY_REVOLUTION_AND_3PLATFORM_LAUNCH.md) |
| **v1.5.0 ~ v1.5.1** | `11-29 ~ 12-01` | `v1.5.1 @ 48cca693` | Steam · Play Alpha(`10501`) | 길목 자유 배치·신규 함정 3종·카운터·마왕 권능 4종·자율 수다·E18 1층 파노라마 교체 / **쉬움 적이 보통보다 78% 단단하던 역전 버그 수정** | [05장](05_V141_TO_V153_STRATEGY_REVOLUTION_AND_3PLATFORM_LAUNCH.md) |
| **v1.5.2** | `12-05` | `v1.5.2 @ a77cd5e3` | Steam · Play(`10502`) | 확장 UI 5종 통일 · 4단계 온보딩 · 마왕 권능 스케일링(DAY 23 전투 -66%) · 전초기지 한글 누락 수정 · 36장 1080p 스토어 캡처 | [05장](05_V141_TO_V153_STRATEGY_REVOLUTION_AND_3PLATFORM_LAUNCH.md) |
| **v1.5.3** | `12-05 ~ 12-06` | `v1.5.3 @ 1be15bd7` | **Steam · Google Play 프로덕션 · STOVE(`55629`)** | **좌측 고정 2열 HP 현황판** + 머리 위 단순 HP바 · **안드로이드 드롭다운 터치 먹통 오버레이 해결** · 이름 안내 대화 전체 터치 | [05장](05_V141_TO_V153_STRATEGY_REVOLUTION_AND_3PLATFORM_LAUNCH.md) |

---

## 3. 문서 구성 (챕터별 바로가기)

1. **[01장 — 프로토타입부터 스팀 정식 심사 통과까지 (`v0.1` → `v1.2.10`)](01_PROTOTYPE_TO_V1210.md)**
   첫 커밋, 2.5D/쿼터뷰 전환, 웹 데모 입력 가로채기 3연발, U1~U5 UI 대개편, 3개국어, 한국 등급분류, Steam 첫 실행 블로킹 핫픽스
2. **[02장 — 1층 맵 대개편과 아트·대사·안드로이드 3대 삽질기 (`v1.3.0` → `v1.3.1`)](02_V130_MAP_OVERHAUL_AND_V131_ART_DIALOGUE_SAGA.md)**
   2층→1층 자유 배치 전환, 색 조화 B 432/432 전멸과 57종 리드로우 파이프라인 탄생, "개그를 더 넣어봐" 대사 전면전, 갤럭시 S23 Ultra 10분 발열·프레임 사투
3. **[03장 — 모바일 UX 대수술과 실기기 현실 점검 (`v1.3.2` → `v1.3.3`)](03_V132_V133_MOBILE_UX_AND_REAL_DEVICE_REALITY.md)**
   드래그 카드 트레이, `30+15-3=30` 식량 오해 수식, 폰트 50,754노드 대수술, 앱 아이콘 4종 후보 & ARM64 SIGSEGV, S23 실기기 대사창 넘침 '기존 자동검사 무효 선언' 사건
4. **[04장 — 함께 자라는 마왕성과 '136만 건 PASS의 배신' (`v1.4.0`)](04_V140_GROWTH_DIFFICULTY_AND_136M_TEST_PARADOX.md)**
   "이게 무슨 승급이야" 167장 폐기 후 32형태 완성, DAY 12 435초·DAY 16 600초 무한루프·어려움 봇 역설, 그리고 136만 건 자동검사 통과 직후 1분 만에 터진 난이도 카드 무반응 & PC 277프레임 깜빡임 사건
5. **[05장 — 내 식구 만들기, 전략 혁명, 그리고 3대 플랫폼 동시 출격 (`v1.4.1` → `v1.5.3`)](05_V141_TO_V153_STRATEGY_REVOLUTION_AND_3PLATFORM_LAUNCH.md)**
   1.4.1 애착 패치 & JSON 95.8% 경량화, 1.5.0 길목 자유 배치·함정 3종·카운터·마왕 권능·쉬움 78% 역전 버그·E18 일러스트 교체, 1.5.1~1.5.2 출시 마감, 1.5.3 고정 HP 현황판·안드로이드 드롭다운 핫픽스
6. **[06장 — AI 협업 삽질 실록 · 피드백 원문집 · 유튜브 대본 팩트 키트](06_AI_WORKFLOW_FAILURES_AND_YOUTUBE_SCRIPT_KIT.md)**
   Claude(헤드) × Codex(일꾼) `_orchestra` 큐 운영에서 겪은 10대 함정, 개발자/사용자 실제 피드백 원문 모음, 유튜브 8~10부작 시리즈 기획표·썸네일 카피·B-roll 체크리스트
7. **[원본 자료 창고 (`raw/`) — 쓰레드·인스타·유튜브 가공용 1차 원문·수치·JSON DB](raw/INDEX.md)**
   압축 없는 1차 원본 9종: [73일·1,227+커밋 전체 연표](raw/TIMELINE_FULL_COMMITS.md) · [실제 발언 29선](raw/FEEDBACK_AND_QUOTES_RAW.md) · [코미디 대사 20줄+영/중 원문](raw/DIALOGUE_COMEDY_SAMPLES_RAW.md) · [아트·UI 7세대 변천사](raw/ART_AND_UI_EVOLUTION_RAW.md) · [28대 버그·삽질 대백과](raw/BUGS_AND_FAILURES_RAW.md) · [밸런스·성능 실측표](raw/BALANCE_AND_DATA_EXPERIMENTS_RAW.md) · [4대 플랫폼 출시 연대기](raw/PLATFORM_RELEASE_SAGA_RAW.md) · [멀티 AI 운영기 & 로컬 인계 29커밋](raw/AI_MULTI_AGENT_OPS_RAW.md) · [32개 구조화 스토리 카드 JSON](raw/STORY_CARDS_DATABASE.json) + 신규 원본 스크린샷 17종(`raw/screenshots/`)

---

## 4. 유튜브 시리즈 권장 에피소드 구성 (8부작 마스터 플랜)

| 화수 | 추천 제목 (훅) | 다루는 버전 | 핵심 갈등 (삽질) | 클라이맥스 / 반전 | 핵심 스크린샷 (B-roll) |
|---|---|---|---|---|---|
| **EP.01** | **"AI랑 15일 만에 게임을 만들었더니 벌어진 일"** | `v0.1 ~ v1.2.10` | 웹 데모 클릭 먹통, 스팀 첫 실행 블로킹, UI 5차례 전면 개편 | Valve 상점·빌드 승인, 한·영·중 3개국어 스팀 출시 | [`01_castle_management.png`](../../marketing/steam/screenshots/01_castle_management.png), [`04_management_garrison.png`](../design/v1213_uiux/u3/04_management_garrison.png) |
| **EP.02** | **"2층 성을 통째로 갈아엎고, 그림 432장을 전부 버린 이유"** | `v1.3.0 ~ v1.3.1` | 1층 자유 배치 전환 + GPT 스프라이트 재채색 **432/432 전멸(채택 0)** | 3방향 바이블 + 연결 알파 분할로 57종 전원 리드로우 성공, "푸딩 채도 낮춰!" | [`concept_build_mode.png`](../design/v20_map_builder/concept/concept_build_mode.png), [`v130_01_free_placement.jpg`](screenshots/v130_01_free_placement.jpg) |
| **EP.03** | **"개그를 더 넣어봐!" AI 대본 11,076줄 윤문과 크레딧 폭발** | `v1.3.1` | "자연스럽게 고쳤다는데 더 좋아진 줄 모르겠다" 직격탄 + 선불 크레딧 중단 + 한글 `???` 깨짐 | "회의부터 샌다 / 식은땀도 교대로 흘리시죠" 개그 B안 탄생 & Claude 전수 검수 | [`0181_natural_day1_bati.png`](../qa/0181_natural_day1_bati.png) |
| **EP.04** | **"갤럭시 S23이 불타올랐다 — 34 FPS에서 57 FPS까지 10분 발열 사투"** | `v1.3.1 ~ v1.3.3` | 10분 만에 -41% 프레임 급락, 빈 컷인 누수, `30+15-3=30` 식량 오해, S23 대사창 테두리 침범 | 기존 자동검사 4회 공식 무효 선언 → 실제 픽셀 차분 검사 + 폰트 5만 노드 대수술 + Play Alpha 통과 | [`0179_before_s23.jpg`](../qa/0179_before_s23.jpg), [`0181_android_before_after.jpg`](../qa/0181_android_before_after.jpg), [`0179b_compare_battle.png`](../qa/0179b_compare_battle.png), [`0180_icon_candidates.png`](../qa/0180_icon_candidates.png) |
| **EP.05** | **"'이게 무슨 승급이야!' 그림 167장 폐기하고 32종을 다시 그린 사연"** | `v1.4.0` | "원래 모습 유지" 지시했다가 소품만 붙은 밋밋한 시안 167장 전량 폐기 + 난이도 75분 측정×Godot 3개 쿼터 전쟁 | 2단계 과감한 변신으로 32형태 완성, DAY 12 435초·DAY 16 600초 무한루프 원인 추적 | [`v140_promotion_choice.jpg`](screenshots/v140_promotion_choice.jpg), [`v140_promotion_scene.jpg`](screenshots/v140_promotion_scene.jpg), [`v140_pc_overview_19screens.jpg`](screenshots/v140_pc_overview_19screens.jpg) |
| **EP.06** | **"자동 테스트 136만 건 통과! …근데 켜자마자 1분 만에 버그 2개 터짐"** | `v1.4.0` (`0193a`) | 헤드리스 1,360,959건 PASS 직후 "어려움이 안 눌려요" + "몬스터가 깜빡여요"(277/600프레임 소멸!) | 25일 전 모바일만 고친 복선 회수 + 연속 3프레임 증거 포착 → 실제 입력·Forward+ 실렌더 검사 신설 | [`v140_flicker_evidence_3frames.png`](screenshots/v140_flicker_evidence_3frames.png), [`v140_difficulty_cards.jpg`](screenshots/v140_difficulty_cards.jpg) |
| **EP.07** | **"쉬움 난이도가 보통보다 78% 더 어려웠다고?! 1.5.0 전략 대혁명"** | `v1.4.1 ~ v1.5.1` | 1.4.0 돌보기 `+0.25` 체감 제로, JSON 24.78MB 비대화, 쉬움 후반 적 체력 역전 버그, 2층 구도 E18 모순 | 내 식구 만들기 + 95.8% 경량화 + 길목 자유 배치·함정 3종·카운터·마왕 권능 + E18 1층 파노라마 교체 | [`ending_two_floors_one_throne_legacy_v141.png`](../art_archive/ending_two_floors_one_throne_legacy_v141.png), [`ending_two_floors_one_throne.png`](../../assets/ui/endings/update4/ending_two_floors_one_throne.png), [`v152_contact_pc_ko.jpg`](screenshots/v152_contact_pc_ko.jpg) |
| **EP.08** | **"출시 직전 터진 안드로이드 드롭다운 먹통 & 스팀·구글플레이·스토브 3대 플랫폼 출격"** | `v1.5.2 ~ v1.5.3` | 전투 유닛 몰리면 HP바가 날아다님 + 안드로이드 환경설정 드롭다운 터치 불가 + GitHub `main` 368커밋 지연 | 좌측 2열 고정 HP 현황판 + `TouchOptionPopupOverlay` 제작 → 3대 플랫폼 동시 배포 & 다음 목표 `2.0.0` DLC | [`v152_01_demon_powers_battle.jpg`](screenshots/v152_01_demon_powers_battle.jpg), [`v153_battle_fixed_hp_pc.jpg`](screenshots/v153_battle_fixed_hp_pc.jpg), [`v153_android_touch_dropdown.jpg`](screenshots/v153_android_touch_dropdown.jpg) |

---

## 5. 대표 변화 비포 & 애프터 한눈에 보기

| 초기 v1.2 방 연결 구조 (`2026-09`) | v1.3.0 1층 자유 배치 (`2026-10`) | v1.5.3 최신 전투 & 고정 2열 HP판 (`2026-12`) |
|---|---|---|
| ![v1.2 관리](../../marketing/steam/screenshots/01_castle_management.png) | ![v1.3.0 배치](screenshots/v130_01_free_placement.jpg) | ![v1.5.3 전투](screenshots/v153_battle_fixed_hp_pc.jpg) |
