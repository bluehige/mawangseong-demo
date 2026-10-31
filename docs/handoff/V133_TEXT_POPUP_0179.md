# 0179 — 정산 텍스트·알림·카드 트레이 검수

## 1. 메타데이터

- 작성일: 2026-10-31 KST.
- 목표: 1.3.3 첫 피드백 작업. **제품 버전은 1.3.2 / Android 10302로 유지**. 1.3.3 묶음 빌드는 별도 작업이다.
- WORKSTREAM_ID: 0179-V133-TEXT-POPUP-S23.
- 작업 브랜치: `codex/v133`.
- 기준: 사용자 지정 `codex/v132-ux`, `8967e674cbea6295d0a4ff484e127fc93d2a9ed4`.
- 제품·도구·QA 커밋 / Reviewed SHA: `f05fb477a6a4ba1998d519091c7ae8d6630fbfbf`.
- 마지막 문서 커밋: `git log -1 --format=%H -- docs/handoff/V133_TEXT_POPUP_0179.md`로 확인한다.
- 정책·CURRENT: `main:AGENTS.md`, `main:docs/handoff/CURRENT.md`, 로컬 최신 0178/0178b 인계를 확인했다. 시작·종료 local main=origin/main=`d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`; **원격 최신성은 미조회**다. 불변 v1.2.5=`f757ffa9f9e962158f2123856c8568a3163ecb6c`.
- 사용자 명시 기준으로 v132 최신에서 새 브랜치를 만들었다. main에서 새 버전을 시작한다는 일반 규칙보다 이번 명시 지시를 우선했다.
- 영어 로컬 커밋만. push/fetch/PR/태그/main 갱신, Steam·Play 접속·배포 없음.

## 2. 목표와 완료 조건

- S23 제보의 틀려 보이는 식량 등식과 얼굴을 덮는 정산 패널을 수정한다.
- ko/en/zh 대사·UI·튜토리얼·정산·알림을 자동 수집·검사하고, 확정 오류와 문체 판단을 구분한다.
- PC 끝 카드가 잘린 상태를 가로 스크롤로 이해하고 마지막 카드까지 이동할 수 있게 한다.
- 실제 Windows 1280×720 / 1920×1080 전체화면과 Android OS 2340×1080에서 해당 UI를 확인한다. 3언어, 글자 배율 1.0/1.15를 검사한다.
- 범위 밖: 전체 게임 회귀·전체 캠페인·별도 검수 에이전트, 정식 Windows/APK/AAB 패키지 갱신, 스토어/Steam 작업, 사용자 저장 변경, 버전 인상.

## 3. 구현

- **정산식**: 기존 `30 + 15 − 3 = 30 / 창고 30` 대신 등호 뒤에 창고 한도 적용 전 **42**를 표시한다. 다음 줄에 창고 한도 30·보관 30, 같은 패널 안에 **12 버려짐**을 표시한다. 미지급이 있으면 실제 지급한 유지비로 계산한다. 정산 알고리즘·수입·유지비·창고 용량·세이브 형식은 변경하지 않았다.
- ko/en/zh 용어는 `유지비 / upkeep / 维护费`, `버려짐 / discarded / 丢弃`, `창고 한도 / storage limit / 仓库上限`으로 맞췄다.
- **다른 수식**: 골드·보석 등을 포함한 전수 검색에서 산술 기호와 등호를 함께 쓰는 포맷은 식량과 꾸밈 평가 2종×3언어뿐이었다. 꾸밈의 `성장 20 + 꾸밈 2/10`은 `성장 20 + 꾸밈 2 (최대 10)`으로 고쳐 나눗셈 오독을 없앴다. 두 포맷 모두 실제 서비스 값으로 렌더 검사한다.
- **정산 UI**: 대화에서는 두 초상 사이 상단의 작은 정산 버튼을 사용하고 6초 뒤 짧은 이름으로 접는다. 버튼을 누르면 상단 버튼 아래·대화창 위의 명시적 상세창을 연다. 상세창을 읽는 동안만 초상을 숨기고 자동 대사를 정지하며, 닫으면 복원한다. 열린 상세창의 마우스·터치·키 입력은 배경 대사를 넘기지 않는다. ESC로 닫을 수 있다.
- 본문은 기본 32 논리 픽셀, 모바일에서 기본 43 / 1.15배에서 50이다. 기존 본문 기준보다 크다. 줄 간격 10, 여백 32, 불투명한 어두운 배경·브론즈 테두리·금색 숫자를 사용한다. 긴 전체 식량 명부에는 스크롤을 제공하며 S23의 3인 정산은 스크롤 없이 표시된다.
- **업적 알림**: 대화·전투 대화·명령 대상 선택 중에는 현재 알림과 시간을 숨겨 보류하고 이후 이어 표시한다. 평상시 상단 중앙에 배치하고, 커진 제목·이름의 실제 줄 높이에 따라 패널을 늘린다. 영문 아포스트로피가 대체 글꼴을 호출할 때 늘어나는 줄 간격까지 계산한다.
- **카드 트레이**: 남은 방향에만 끝 페이드·금색 이동 화살표를 표시한다. PC 클릭·모바일 터치로 한 카드씩 이동하며 끝에서는 해당 화살표가 사라진다. 기존 휠·스와이프·관성·배치 드래그 로직은 유지한다. 마지막 카드 전체가 보이는 것을 검사했다.
- 신규 그림·오디오·스토리·밸런스 변경 없음. GPT 이미지 생성은 사용하지 않았다.

## 4. 변경 파일

| 경로 | 변경 목적 |
|---|---|
| `data/localization/v130r_map_ui.json` | 정산식·창고·초과분·접힌 버튼 3언어 |
| `scripts/systems/MonsterFoodService.gd` | 창고 적용 전 등식 결과 |
| `scripts/map_builder/PlotDecorationSession.gd` | 꾸밈 평가식·실제 formatter 검증 연결 |
| `scripts/ui/ApprovedBattleUI.gd` | 정산 패널을 새 UI에 연결 |
| `scripts/ui/FoodSettlementToast.gd` | 접힘·상세·초상/자동 재생 복원·대비·입력 |
| `scripts/ui/PlacementCardTray.gd` | 끝 페이드·방향 화살표 |
| `scripts/core/MobileTouchUI.gd` | 상세 정산의 터치 입력 분리 |
| `scripts/achievements/AchievementService.gd` | 알림의 현재 게임 약한 참조 |
| `scripts/achievements/AchievementToast.gd` | 알림 보류·배치·가변 높이 |
| `tools/text_qa.py` | 재사용 가능한 3언어 정적/실제 렌더 텍스트 검사 |
| `tools/run_text_popup_0179.py` | 격리 프로필·직렬 실행·소유 PID 종료 |
| `tools/tests/V133TextPopup0179Test.gd` | 실제 수식·입력·배치·업적100개×3언어×2배율 |
| `tools/tests/V133TextPopup0179Test.tscn` | 위 검사 실행 씬 |
| `tools/tests/test_text_qa.py` | 검사기가 오류를 검출하고 정상 문구를 보존하는 9개 fixture |
| `tools/tests/DialogueOverflowTest.gd` | 새 정산 구조·알림 보류에 맞춘 기존 검수 연결 |
| `docs/qa/TEXT_QA_0179.md` | 항목·위치·전/후·사용자 판단 표, 캡처 링크 |
| `docs/qa/0179_before_s23.jpg` | 사용자가 준 제보 화면의 960px 사본 |
| `docs/qa/0179_after_dialogue_windows.png` | 수정 후 Windows 대화 |
| `docs/qa/0179_after_pc_tray.png` | 수정 후 PC 전체화면 트레이 |
| `docs/qa/0179_after_android_details.png` | 실제 Android OS 상세 정산 |
| `docs/handoff/V133_TEXT_POPUP_0179.md` | 이번 인계 |
| `docs/handoff/CURRENT.md` | 다음 세션 진입점 |

기존 미커밋 `docs/handoff/V132_STEAM_READY_2026-10-30.md`는 바이트·SHA256을 보존하고 두 커밋 모두에서 제외했다.

## 5. 텍스트 전수 검사와 재실행

```powershell
python -X utf8 tools/run_text_popup_0179.py --resolution 1280x720
python -X utf8 tools/run_text_popup_0179.py --resolution 1920x1080 --fullscreen --capture
python -X utf8 tools/text_qa.py --runtime-json tmp/v133_0179/1280x720/result.json --report docs/qa/TEXT_QA_0179.md
python -X utf8 -m unittest discover -s tools/tests -p test_text_qa.py
```

- 258파일의 **54,320문자열**: ko 17,727 / en 18,297 / zh 18,296. JSON·GDScript 직접 문구·씬 텍스트·업적 CSV를 수집하며 메타데이터도 보수적으로 포함한다.
- 기존 전수 번역 검사의 24,549필드·17,288토큰 비교·본편 대사 1,741개·몬스터 표준명 24종을 함께 검사했다. 번역 누락 0·한국어 잔존 0·확정 기계 오류 0.
- 실제 식량 서비스의 4단계·잔액·0/3/24명 배치와 꾸밈 성장/상한을 조합한 **180개 렌더 수식**을 검사했다. 파일 지문으로 오래된 formatter 증거를 거부한다. 렌더 뒤 `%d/%s/{...}` 잔존도 검사한다.
- 맞춤법·띄어쓰기·명확한 인용명 조사·중복 단어/문장부호·빈 괄호·초안/TODO·플레이스홀더·언어 혼입·식량 용어·길이 후보를 탐지한다. **1,432개 위치별 판단 후보**는 표에서 같은 문구를 합쳐 `사용자 판단`으로 남겼다. 알려진 런타임 토큰과 문체를 임의로 고치지 않았다.
- 자유문 맞춤법·모든 조사·번역의 자연스러움을 완전히 판정하는 언어 교정기가 아니다. 긴 문구는 후보와 실제 박스 넘침을 구분한다. 이를 “전체 문장 무오류”로 보고하지 않는다.
- 정적 검사만 실행하면 `formatted_runtime: NOT_RUN`이 명시된다. 빌드 전에 위처럼 실제 렌더 결과를 전달한다.

## 6. 테스트와 화면 근거

| 검수 | 최종 결과 | 근거 |
|---|---|---|
| Python 검사기 fixture | 9/9 PASS | `tools/tests/test_text_qa.py` |
| 텍스트 전수·번역·실제 수식 | PASS, 확정 오류0·렌더180 | `tmp/v133_0179/text/summary.json` / `docs/qa/TEXT_QA_0179.md` |
| 기존 전체 대사·관련 UI 배치 | **117,432검사 / 228조건 / 넘침0·실패0** | `tmp/dialogue_overflow/after.json`, `tmp/v133_0179/full_text_layout_final_summary.json` |
| Windows 1280×720 창 | **2,535 PASS**, ko/en/zh×1.0/1.15, 실제 마우스 이벤트 | `tmp/v133_0179/1280x720/result.json` |
| Windows 1920×1080 전체화면 | **2,535 PASS**, 실제 해상도 확인·트레이 끝 도달 | `tmp/v133_0179/1920x1080-fullscreen/result.json` |
| Android OS 2340×1080 / 19.5:9 | **2,548 PASS**, 넘침0·런타임 오류0·OS 캡처 확인 | `tmp/v133_0179/android_result.json` / `android_runtime.log` |
| Android 시험용 APK export | exit0, 코드·버전 동결 | `tmp/v133_0179/android_export_final_summary.json`, `qa0179.apk` |
| 변경 런타임 9파일의 Android staging 대조 | 일치, 격리 `user://` 접두사만 제외 | 세션 최종 대조 / `tmp/v133_0179/android_stage/` |
| 캡처 | 4장, 모두 최대960px; 직접 열람5장/15장 | 아래 링크 |
| `git diff --check` / 버전 파일 비교 | PASS / 버전 변경0 | 세션 종료 점검 |
| 전체 게임 회귀·전체 플레이·별도 전체 검수 | NOT_REQUESTED | 이번 범위는 텍스트·직접 UI 검수 |

대사 배치 검사는 기존 `tools/run_dialogue_overflow.py prepare`로 현 소스를 수집한 뒤, 격리 runner에서 `DialogueOverflowTest.tscn --dialogue-phase=after`를 headless로 직렬 실행했다. 글꼴·UI 공장·페이지·스크롤을 사용한 측정이며 수동 전체 플레이를 뜻하지 않는다. Windows/Android 직접 UI 검사는 별도의 실제 렌더러에서 수행했다. 네이티브 사람 조작을 했다고 주장하지 않는다.

### 비교 캡처

- [제보 S23 수정 전](../qa/0179_before_s23.jpg)
- [Windows 대화 수정 후](../qa/0179_after_dialogue_windows.png)
- [PC 전체화면 카드 트레이](../qa/0179_after_pc_tray.png)
- [Android OS 상세 정산](../qa/0179_after_android_details.png)

수정 후 캡처는 격리된 재현 장면이다. S23 수정판 실기기 캡처로 오인하지 않는다. S23 지정 `adb -P 5039 -s R3CW10TRNGK get-state`는 시작·종료 모두 미연결이었다. 폰 설치·삭제·입력·pm clear·저장 접근 없음.

### 초기 실패와 해결

- 문서 종료 정리 중 PowerShell→Python 표준입력의 한글 손상을 발견했다. UTF-8 파일 스크립트로 새 CURRENT 문단과 Android 결과 행을 복원하고 새 문단의 물음표 치환0·기존 CURRENT 본문 바이트 보존을 확인했다. 제품·QA 결과와 기존0178b 인계는 영향없다.
- 최초 검사 fixture의 추론 타입·슬라임 ID를 바로잡았고 실제 `30+15−3=42` 제보값을 재현했다.
- 큰 글자에서 상세창이 툴바의 하단 1px과 만나는 문제, 중국어 본문 높이를 수정하고 실제 툴바·대화창 사이 공간으로 계산했다.
- 트레이 검사는 넘침 없는 건설 카드 대신 후기 실제 몬스터 명단으로 바꿔 마지막 카드 도달을 확인했다.
- 모든 업적 이름을 확대한 검사에서 영어 이름 2개가 1px 넘는 것을 발견했다. 아포스트로피의 대체 글꼴 줄 간격을 포함해 가변 높이를 계산한 후 통과했다.
- 첫 시험 APK export는 빈 상세 사유의 구성 오류였다. 시험 프로젝트에서 기존 성공 모바일의 ETC2/ASTC·비활성 플러그인 설정을 복원하고 전용 QA 패키지명을 확정한 뒤 성공했다. 여러 설정을 함께 복원했으므로 하나를 단독 원인으로 단정하지 않는다. 소스 export 설정은 바꾸지 않았다.
- 기존 QA 가상기기의 셰이더 캐시 헤더 오류4건은 해당 **전용 QA 패키지**의 캐시만 별도 보존하고 새 캐시로 재실행했다. Android 종료 직후 강제 종료를 없애 캐시 기록 시간을 확보했다. 사용자 저장·실기기·다른 앱 데이터와 관계없다. 최종 오류 수는 위 최종 결과에 기록한다.

### 정책 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: f05fb477a6a4ba1998d519091c7ae8d6630fbfbf
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..f05fb477a6a4ba1998d519091c7ae8d6630fbfbf
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

Reviewed SHA 뒤에는 `docs/handoff/`만 수정한다. 이번 결과는 정식 1.3.3 빌드·배포 승인이 아니다.

## 7. 보존·제한·종료 상태

- Steam-1.3.2-Ready와 Android-* 릴리스 폴더, 사용자 저장 원본, 동급생(dk-) 폴더·프로세스 수정 없음. Windows는 작업 전용 APPDATA/LOCALAPPDATA, Android는 새 작업 AVD·`com.dklee.mawangcastle.qa`·격리 저장 접두사를 사용했다.
- Godot는 직렬 최대1개. 소유 게임·Godot·전용 가상기기는 종료했다. 다른 프로젝트 프로세스 종료 없음.
- 기존 미커밋 0178b 인계1개만 남긴다. 신규 제품·도구·QA·인계는 로컬 커밋한다. 원격 푸시 없음.
- 사용자 판단 항목과 S23 수정판 실기기 확인은 남아 있다. 이번 요청에서 허용한 판단 보류·기기 미연결 제한이며 자동 교정 완료라고 과장하지 않는다.

## 8. 다음 작업

1. 헤드가 4장 비교 화면과 `TEXT_QA_0179.md`의 문체 판단 후보를 사용자에게 제시한다.
2. 추가 S23 피드백을 모은 뒤 별도 지시로 1.3.3 버전 인상·묶음 빌드를 진행한다.
3. 폰 연결 시 승인된 읽기·캡처 범위만 따른다. 이번 QA APK를 S23에 설치하거나 스토어·Steam 패키지를 자동 교체하지 않는다.

STATUS: success
