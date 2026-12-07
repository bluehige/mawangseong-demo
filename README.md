# 마왕님, 마왕성은 누가 지켜요? (`v1.5.3`)

Godot 4.6.3 기반 2D 쿼터뷰 마왕성 방어·육성 전략 게임입니다.

![v1.5.3 최신 전투 화면 (고정 2열 HP 현황판 · 마왕 권능 · 길목 배치)](docs/devlog/screenshots/v153_battle_fixed_hp_pc.jpg)

## 🎬 마왕성 개발기 (YouTube 제작용 전체 아카이브)

`2026-07-01` 첫 커밋부터 `v1.5.3` 3대 플랫폼(Steam · Google Play · STOVE) 동시 출격까지 **159일간 1,224+ 커밋의 업데이트·삽질·피드백·비포/애프터 증거 스크린샷 55+장**을 시간순으로 상세히 정리했습니다.

- **전체 허브 & 유튜브 8부작 기획표**: [`docs/devlog/README.md`](docs/devlog/README.md)
- **01장**: [프로토타입부터 스팀 정식 심사 통과까지 (`v0.1` → `v1.2.10`)](docs/devlog/01_PROTOTYPE_TO_V1210.md)
- **02장**: [1층 맵 대개편과 아트·대사·안드로이드 3대 삽질기 (`v1.3.0` → `v1.3.1`)](docs/devlog/02_V130_MAP_OVERHAUL_AND_V131_ART_DIALOGUE_SAGA.md)
- **03장**: [모바일 UX 대수술과 실기기 현실 점검 (`v1.3.2` → `v1.3.3`)](docs/devlog/03_V132_V133_MOBILE_UX_AND_REAL_DEVICE_REALITY.md)
- **04장**: [함께 자라는 마왕성과 '136만 건 PASS의 배신' (`v1.4.0`)](docs/devlog/04_V140_GROWTH_DIFFICULTY_AND_136M_TEST_PARADOX.md)
- **05장**: [내 식구 만들기, 전략 혁명, 그리고 3대 플랫폼 동시 출격 (`v1.4.1` → `v1.5.3`)](docs/devlog/05_V141_TO_V153_STRATEGY_REVOLUTION_AND_3PLATFORM_LAUNCH.md)
- **06장**: [AI 협업 삽질 실록 · 피드백 원문집 · 유튜브 대본 팩트 키트](docs/devlog/06_AI_WORKFLOW_FAILURES_AND_YOUTUBE_SCRIPT_KIT.md)
- **쓰레드·인스타·유튜브 가공용 1차 원본 창고 (`docs/devlog/raw/`)**: [원본 인덱스](docs/devlog/raw/INDEX.md) · [73일 1,227+커밋 전체 연표](docs/devlog/raw/TIMELINE_FULL_COMMITS.md) · [28대 버그·삽질 대백과](docs/devlog/raw/BUGS_AND_FAILURES_RAW.md) · [코미디 대사 원문](docs/devlog/raw/DIALOGUE_COMEDY_SAMPLES_RAW.md) · [멀티 AI 운영기](docs/devlog/raw/AI_MULTI_AGENT_OPS_RAW.md) · [32카드 JSON DB](docs/devlog/raw/STORY_CARDS_DATABASE.json)

## 최신 버전 현황 (`v1.5.3` / Android `10503`)

- **지원 언어**: 한국어 · English · 简体中文 (게임 내 설정에서 즉시 전환)
- **저장 호환**: 저장 스키마 `v5` 하위 호환 유지 (`1.3.3`~`1.5.2` 기존 저장 안전 이어하기 지원)
- **배포 현황 (`2026-12-06` 기준)**:
  - **Steam (`1.5.3`)**: 빌드 업로드 및 3개 언어 공지 게시 완료
  - **Google Play (`1.5.3` / `10503`)**: 서명 AAB 업로드 및 프로덕션 전체 출시 심사 요청 완료
  - **STOVE (`1.5.3` / 빌드 `55629`)**: 비스팀 패키지 업로드 및 내용 수정신고 심사 진행 중
- **최신 패치 노트**: [`docs/release/V153_PATCH_NOTES.md`](docs/release/V153_PATCH_NOTES.md) · [`V152`](docs/release/V152_PATCH_NOTES.md) · [`V150`](docs/release/V150_PATCH_NOTES.md) · [`V141`](docs/release/V141_PATCH_NOTES.md) · [`V140`](docs/release/V140_PATCH_NOTES.md)
- **웹 체험판 (구 데모)**: <https://bluehige.github.io/mawangseong-demo/web_Demo/>
- **GitHub Releases**: <https://github.com/bluehige/mawangseong-demo/releases>

## 현재 포함 범위 (`v1.5.3`)

- **캠페인 & 다회차**: DAY 1~3 온보딩, DAY 4~30 정규 캠페인, 3개 전선(용사의 서약·성광 정화·길드 회수), 2~3회차 의회·전초기지·지역 선택, 성의 심장 3종, 연대기와 엔딩 `E00~E22`
- **1층 자유 배치 & 전략 전투**: F→E→D→C 마왕성 부지 확장, 길목 자유 배치, 시설 강화 & 연계 3종, 전략 함정 5종(가시·끈끈이·충격 발판·폭발 지뢰·공포 석상), 장식 6종 전투 보너스
- **전투 조작 & 마왕 권능**: 4종 전술 명령(`모여!/공격!/지켜!/후퇴!`), 정예·보스 텔래그래프 & `COUNTER!` 저지, 마왕 권능 4종, 좌측 2열 고정 아군·적군 HP 현황판 & 머리 위 단순 HP바, 1~3배속
- **몬스터 육성 & 애착**: 24종 몬스터, Lv 3·5·8 특성 선택, 32가지 신규 승급 분기(외형·행동), 별명·전적·지도 위 즉시 쓰다듬기/특식 돌보기·성 안 자율 배회와 말풍선 수다, 1회차 합동기 해금
- **PC & 모바일 UX**: 공통 드래그 카드 트레이, 글자 크기 3단계(Android 추가 확대), 4단계 방해 없는 온보딩 배너, 안드로이드 터치 전용 드롭다운 오버레이(`TouchOptionPopupOverlay`)

## 저장소 작업 규칙

- 에이전트 필수 규칙: [`AGENTS.md`](AGENTS.md)
- 제품 버전 체계: [`docs/PRODUCT_VERSIONING.md`](docs/PRODUCT_VERSIONING.md)
- 브랜치, 태그, 버전 및 빌드 운영: [`docs/GIT_VERSIONING_WORKFLOW.md`](docs/GIT_VERSIONING_WORKFLOW.md)
- 다음 세션 시작점: [`docs/handoff/CURRENT.md`](docs/handoff/CURRENT.md)
- 마스터 로드맵 (`2.0.0` DLC #1 / `3.0.0` DLC #2): [`docs/design/plans/MASTER_RELEASE_ROADMAP_2026-11-28.md`](docs/design/plans/MASTER_RELEASE_ROADMAP_2026-11-28.md)

## 실행

Godot 4.6.3에서 이 폴더의 `project.godot`를 열거나:

```powershell
godot --path .
```

## 자동 검증 예시

```powershell
# 핵심 스모크 테스트
godot --headless --path . --scene res://tools/DemoSmokeTest.tscn

# v1.5.3 핫픽스 회귀 (PC / 모바일)
python tools/run_v140_stage1.py V153HotfixTest size=1280x720 suite=pc720

# 실제 입력(432사례) & Forward+ 창 모드 렌더링(600프레임 깜빡임 0)
python tools/run_v140_stage6f.py input language=ko
python tools/run_v140_stage6f.py render
```
