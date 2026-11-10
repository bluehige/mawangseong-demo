# Android 0172f — S23 Ultra 실기기 성능 측정 / 사용자 확인 대기

## 1. 메타데이터

- 작성일: 2026-10-23 KST. WORKSTREAM_ID: `V131_ANDROID_0172F_DEVICE` (0172b/0172c 재개).
- 목표 버전: 1.3.1 Android. 브랜치: `codex/v131-android2`.
- 시작/마지막 제품 커밋 SHA: `e23a871ca7b93b6335e16a6161afa4fd19a207d3`. 제품 소스 변경 없음.
- 종료 문서 커밋: `git log -1 --format=%H`로 확인하는 본 브랜치의 로컬 커밋. 커밋 메시지는 영어다.
- 로컬 main/origin/main: 모두 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`. v1.2.5: `f757ffa9f9e962158f2123856c8568a3163ecb6c`.
- main의 AGENTS.md·CURRENT.md 및 기존 0172/0172b 인계를 읽었다. 원격 조회·fetch가 없어 원격 최신성은 미확정이다.
- 사용자 승인: 10/23 17:14 「2번가자」 및 이번 0172f 실기기 측정 요청.
- 결과: **TARGETED_PASS / 측정 실행 종료코드 0**. **사용자 확인 대기.**

## 2. 이번 세션 목표

- 실제 개인 폰에서 기기 정보·첫 실행·DAY1/DAY27급 각 30초 이상 FPS·p95·PSS/RSS·홈 복귀·10분 부하와 온도를 측정한다.
- 앱 화면 4장과 핀치 확대·길게 누르기 설명을 확인하고 DAY27 FPS 기준으로 성능 작업 필요 여부를 판정한다.
- 서명키 생성·Play Console·최적화 구현·원본 자산·PC판·Steam-1.3.1-Ready·push·태그·main 변경은 제외한다.

## 3. 완료한 작업과 측정 방법

- 5039 포트를 먼저 확인했을 때 기기 없음. 5043/PID12852에서 지정 serial `R3CW10TRNGK`가 `unauthorized`로 발견됐다. 20:21:17 KST부터 60초 간격으로 확인했고, 20:24경 5043에서 사라진 뒤 5039/PID22412에서 정상 인증된 기기를 발견했다. 이후 기기 대상 명령은 모두 `adb -P 5039 -s R3CW10TRNGK ...`다.
- 어떤 adb 서버도 종료·재시작하지 않았다. 5037은 리스너가 없었으며 새 서버를 띄우지 않았다. 다른 작업·프로세스·에뮬레이터는 조작하지 않았다. 포트 이동 후 이 세션이 띄운 대기용 Python 프로세스 하나만 종료했다.
- 기존 일반/probe APK의 arm64-v8a 포함과 SHA256 일치를 재확인했다. 재빌드·Godot 실행은 0회다. 기존 0172c 격리 probe를 재사용했다.
- `install -r`로 일반 APK와 probe를 설치했다. 삭제·데이터 초기화는 하지 않았다. 측정 후 일반 APK를 복구 설치하고 앱 실행을 종료했다: 일반 APK 복구 Success, 최종 앱 PID 없음.
- 임시 실행기의 포트 고정과 Android 16 전면 앱 확인을 보완했다. 첫 시도는 `dumpsys window windows`에 포커스 행이 없어 캡처를 거부하고 exit1로 종료했다. 실제 앱은 정상 전면이었다. `dumpsys window` 대체 확인을 추가한 뒤 재실행했다. 거부된 시도에서 캡처한 화면은 없다.
- probe는 기존 Android0172PerfTest의 합법 편성·실제 DAY27 웨이브·AI·스킬·렌더링을 사용한다. DAY1 F지도/6명, DAY27급 C지도/16명, 시드130401, 컷씬·컷인 off, Compatibility 렌더러·상한60FPS·물리60Hz다. 캠페인 정상 완주 검증은 아니다.
- 앱 내부 probe 경로는 `files/0172b_sandbox/`이며 캠페인 저장을 끈 기존 격리 사본이다. 개인 사진·연락처·다른 앱 파일은 접근하지 않았다. 원본 소스·스토리·데이터·밸런스·자산은 변경하지 않았다.

### 기기 정보

| 항목 | 실측/조회 값 |
|---|---|
| 모델 | Samsung S23 Ultra 국내형 `SM-S918N` |
| Android | 16 / API36 |
| SoC | QTI `SM8550`, `qcom` |
| RAM | MemTotal 11,309,752KiB = 10.79GiB (OS가 보고한 사용 가능 총량) |
| 화면 | 설정 해상도 1080×2316, 앱 가로 창 2316×1080, 조회 시 mode8/120Hz |
| 패널 표시 모드 | dumpsys에 1440×3088 등 지원 모드도 존재. OS 해상도·주사율 변경 없음 |
| 시작 배터리 | 최초 설치 전 29.1°C, USB 충전 중, 잔량68% |

### 로딩과 성능

첫 설치 직후 일반 APK의 Android Activity 시작은 **1.121초**였다. 이 값은 타이틀 리소스 로딩 완료 시간이 아니다. 전면 확인 보완 후 재실행한 probe의 엔진 시작→타이틀 준비는 **6.172초**다. 일반 APK 타이틀 캡처까지는 고정12초 대기가 들어간 **15.828초 상한 관측**으로, 정확한 로딩 시간으로 쓰지 않는다. OS 캐시·기존 앱 데이터를 비우지 않았으므로 공장 초기 상태의 최초 설치 성능으로 해석하지 않는다.

| 구간 | 활성 전투 시간 | 평균 FPS | p95 프레임 시간 | 중앙 그리기 호출/프레임 |
|---|---:|---:|---:|---:|
| DAY1 | 30.014초 | 60.07 | 21.11ms | 1444 |
| DAY27급 | 30.007초 | 59.09 | 20.78ms | 1490 |
| DAY27급 10분 부하 전체 | 600.029초 | 50.22 | 31.23ms | 1746 |
| 10분 부하 후 DAY27급 | 30.012초 | 34.75 | 40.37ms | 2083 |

FPS는 호스트 시간이 아닌 Godot의 실제 process_frame 간격으로 계산했다. p95는 프레임 시간의 95백분위 값이다. 엔진 FPS 모니터·추정 VRAM·정적 메모리도 JSON에 함께 저장했다.

**10분 부하는 DAY27급 전투를 15초 구간으로 반복해 활성 전투 600.029초를 누적한 시험이다.** 단일 웨이브를 10분 유지한 시험은 아니다. 초기 DAY1/DAY27·부하 후30초 샘플은 매 전투4초 예열, 10분 부하는 예열0초다. 각 전투 재진입 구간은 FPS에서 제외한다. 10분 부하 전체 경과 675.895초 중 재진입 75.866초/재시작 40회이며, 이 조건을 연속 캠페인 플레이로 확대하지 않는다.

| 메모리 시점 | PSS MiB | RSS MiB |
|---|---:|---:|
| 일반 APK 타이틀 | 994.44 | 1090.02 |
| probe 타이틀 | 989.88 | 1081.61 |
| 배치 | 1242.63 | 1336.38 |
| DAY1 직후 | 1506.95 | 1586.00 |
| DAY27급 직후 | 1940.98 | 1993.08 |
| 홈3초 후 | 1873.75 | 1926.53 |
| 앱 복귀 후 | 1932.52 | 1985.48 |
| 10분 부하 후 | 2215.23 | 2253.21 |

PSS는 공유 메모리를 분담해 계산한 점유량, RSS는 실제 상주 메모리 합이다. 전투 구간 직후 일시정지한 시점의 `dumpsys meminfo` 값이며, 홈3초→앱 복귀2초 뒤 재측정했다. 엔진 추정 VRAM과 OS 메모리를 합산하지 않는다.

- 온도: 설치 전 **29.1°C**, 10분 부하 시작 **31.9°C**, 부하 종료 **37.3°C**, 최종 **37.3°C**. USB 연결·충전 조건이며 실내 온도·화면 밝기는 변경하거나 통제하지 않았다.
- 열 상태: 부하 초반 `dumpsys thermalservice`의 `Thermal Status: 0`, `IsStatusOverride: false`. 측정 종료·일반 APK 복구 직후 조회 상태 **1**.
- 앱 종료 후 자연 냉각 상태를 다시 조회했을 때는0으로 돌아왔다. 최초 종료 조회의1은 첫 finalizer 콘솔 출력에 남아 있으며 `thermalservice_end_first_observation.json`에 출처를 명시했다. 문서 재생성 때 원래 raw dump가 후속0 조회로 덮였으므로 최초 raw 보존은 제한 사항이다. 후속0 원문은 `thermalservice_cooldown.txt`에 보존했다.
- 발열 해석: 부하 후 평균 34.75FPS, 초기 DAY27 대비 -41.18%. 변화량과 OS 열 상태를 함께 기록했으며, 온도만으로 원인을 단정하지 않는다.
- `gfxinfo`: Total frames rendered: 117; Janky frames: 101 (86.32%); 50th percentile: 10ms; 95th percentile: 18ms. 통계는117개 UI 프레임만 집계해 실제 전투 수만 프레임을 대표하지 않는다. 표시된 jank 비율을 게임 전투 지연율로 해석하지 않고 Godot 엔진 프레임 측정을 판정 기준으로 삼는다.

## 4. 변경 파일과 산출물

| 경로 | 내용 | Git |
|---|---|---|
| `docs/handoff/ANDROID_0172b_DEVICE_2026-10-23.md` | 0172b/c 대기 기록을 이번 0172f 실측으로 갱신 | 로컬 커밋 |
| `docs/handoff/CURRENT.md` | 이번 실측·판정·제한 진입점 | 로컬 커밋 |
| `tmp/android_0172b_device/` | 포트/USB 증거·수정 실행기·측정 JSON·meminfo·gfxinfo·캡처4장 | 커밋 제외 |

일반 APK: `tmp/android_0172/mawangcastle-1.3.1-0172-after_debug.apk`, 471,237,026 bytes, SHA256 `0bfa34f97a9e3ad7b79e1ec69e4195ab8de51c3cbe5216fda5af9b63848f90dc`.

재사용 probe: `tmp/android_0172b_device/mawangcastle-1.3.1-0172b-device_probe.apk`, 471,254,180 bytes, SHA256 `521ef914bd91e666bb419d1f4a07b8181b195cc0f1bd9105a536c840d3461ba8`.

## 5. 그래픽·오디오와 실제 화면

- 신규 생성·교체·최적화0. 기존 준비 검사에서 일반/probe의 자산·native·지도·데이터 2,492항목 동일이며 이번에 두 APK 해시 불변을 재확인했다. debug 인증서 기존 SHA256 `f774ce90b95dc458b61e22ca68fb4ae1955a8f0a817565195f3c441093de9e80`, 새 키 생성 없음.
- 실제 폰 화면 캡처4장: [타이틀](../../tmp/android_0172b_device/title.png), [배치](../../tmp/android_0172b_device/placement.png), [DAY27급 핀치 확대](../../tmp/android_0172b_device/day27_pinch.png), [길게 누르기 설명](../../tmp/android_0172b_device/long_press.png).
- 모두 adb exec-out screencap으로 앱 전면 여부를 전후 확인해 저장했다. 원래2316×1080을960×448로 축소했고 직접 이미지 열람 **4/15장**, 전부 긴 변960px 이하다.
- 핀치 확대·길게 누르기는 실제 Android 앱 안에서 화면 터치 이벤트를 자동 주입한 시험이다. 사람이 손가락으로 조작한 검증은 아니다.
- 길게 누르기에서 `held=true`, `tooltip_visible=true`이며 캡처에 집결 명령의 설명이 실제 표시된다. 0171의 캡처 미표시 문제는 이번 조건에서 재현되지 않았다. 작은 하단 설명의 가독성·화면 취향은 사용자 확인 대기다.
- 독립 DAY27 fixture의 상단 고정 지갑에는 `DAY1·F등급`이 남지만 전투 HUD는 DAY27이며 실제 C지도/16명/DAY27 웨이브를 사용한다. 캡처의 상단 표기만으로 캠페인 DAY27 정상 도달을 주장하지 않는다.

## 6. 테스트와 검수

| 검사 | 결과 | 근거 (`tmp/android_0172b_device/`) |
|---|---|---|
| 브랜치·SHA·정책·USB·포트 확인 | 요청 기준 일치, 5039 실기기 인증 | `adb_ports_0172f.json`, `device_wait_0172f.json`, `selected_device.json` |
| 두 APK arm64·해시 재확인 | PASS / 재빌드 불필요 | `apk_preflight_0172f.json` |
| Python 구문 검사 | PASS | `python -m py_compile .../measure_device.py .../wait_0172f.py` |
| 첫 전면 확인 시도 | exit1 / 캡처 거부, 원인 보완 후 재시도 | `measurement_0172f_focus_refused.json` |
| 최종 설치·측정·복귀·10분·종료 | TARGETED_PASS / exit0 | `measurement.json`, `device_info.json`, `*_meminfo.txt` |
| 실제 앱 화면4장·설명창 | 4장 직접 확인 / tooltip 표시 | `title.png`, `placement.png`, `day27_pinch.png`, `long_press.png` |
| 열 상태·gfxinfo 병행 | 조회 완료, 최초 열 상태 raw 보존 제한 | `thermalservice_early.json`, `thermalservice_end_first_observation.json`, `thermalservice_cooldown.txt`, `gfxinfo_live.txt` |
| 전체 회귀·전체 플레이·별도 검수 에이전트 | NOT_REQUESTED | 실행0 |

- Review task ID: NOT_REQUESTED
- Reviewed SHA: e23a871ca7b93b6335e16a6161afa4fd19a207d3
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..e23a871ca7b93b6335e16a6161afa4fd19a207d3
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 7. 판정과 제한

**초기 DAY27급 59.09FPS → 「성능 작업 불필요」, 10분 부하 후 34.75FPS → 「가벼운 최적화 권장」. 지속 부하를 포함한 최종 권고는 「가벼운 최적화 권장」다.** 사용자 기준은 50 이상/30 이상50 미만/30 미만이다. 초기 성능만으로 성능 작업이 불필요하다고 결론 내리지 않는다. 에뮬레이터의 DAY1 33.86/DAY27 20.73FPS를 실기기 성능으로 대체하지 않았으며, 이번 실기기 결과로 판정했다.

- 부하 후 초기 대비 평균 FPS **41.18% 감소**, OS 열 상태0→1이 관찰돼 발열에 따른 성능 제한 가능성이 있다. 배터리 온도는 칩 접합 온도가 아니며, 이 값만으로 열 제한을 확정하지 않는다.
- 동시에 그리기 호출 중앙값 **1490→2083(+39.80%)**, 엔진 추정 VRAM **1486.35→1667.48MiB**, PSS **1940.98→2215.23MiB**로 늘었다. 짧은 전투를40회 재시작하는 fixture의 객체·효과·렌더 자원 잔류 가능성도 있어, 성능 하락 전부를 기기 발열로 단정할 수 없다. 원인 분리는 후속 표적 조사 대상이며 이번에 제품 코드는 수정하지 않았다.
- 읽기 전용 확인에서 fixture가 쓰는 `StartFlow.abandon_battle()`은 실행 중 Tween·유닛을 정리하지만, 정상 결과 경로 `ApprovedBattleController.call_deferred_result()`의 `skill_presentation.dispose()`·`combat_effects.dispose()` 호출은 그 함수 안에 없다. 반복 중단 경로의 정리 차이가 조사 후보이며, 이것만으로 누수를 확정하지 않는다.

- 최종 필수 검증 미해결 없음. 첫 전면 조회 실패는 보완 후 재실행으로 해결됐다.
- 최적화 원인 상위5개·예상 효과 제시는 DAY27 실기기30FPS 미만일 때만 요구되므로 이번 구간에서는 작성하지 않는다. 성능 최적화 코드도 추가하지 않았다.
- 단일 기기·단일 반복 시험이다. 낮은 사양 폰·배터리 방전 상태·다른 실내 온도·OS 캐시 초기화·캠페인 장기 진행·전체 전투/엔딩은 검증하지 않았다.
- 메모리 수치는 이 fixture에서의 실측이며 전체 캠페인의 누수 부재를 증명하지 않는다. 0173·AAB·release 서명·Play Console은 시작하지 않는다.

## 8. 다음 작업

1. 사용자에게 FPS·메모리·온도·4장 화면을 전달하고 **사용자 확인 대기**.
2. 사용자가 별도 요청하면 사람 손가락 입력/하단 설명 가독성·다른 기기·다른 온도 조건을 추가 검증한다.
3. 이번 요청으로 공개 배포·스토어·차기 작업을 자동 시작하지 않는다.

## 9. 작업 트리와 보호 상태

- 이 세션 시작 때 기존 CURRENT.md 수정과 미추적 본 인계가 있었다. 같은 0172b/c 작업의 준비 내용을 보존해 최신 실측으로 통합했다. 이전 준비 문서 원문 사본은 `tmp/android_0172b_device/handoff_before_0172f.md`다.
- 명시적으로 스테이징할 파일은 본 인계와 CURRENT.md 두 개뿐이다. tmp/APK/캡처/로그는 제외한다. 종료 커밋 후 상태는 최종 응답과 `git status --short --branch`로 확인한다.
- 원본 자산·PC판·Steam-1.3.1-Ready·main·태그·원격 변경0. adb kill-server/서버 종료0, 타 작업/에뮬레이터 종료0.
- 이번 세션 Godot 실행0/최종 소유 Godot0. 앱은 일반 APK가 설치된 채로 실행 종료 상태다. 폰의 다른 앱·설정·파일 변경0, uninstall/pm clear0.

## 10. 종료 체크리스트

- [x] 지정 실기기·포트·브랜치·기준 SHA 확인
- [x] arm64 일반/probe APK 재사용과 데이터 삭제 없는 설치
- [x] 필수 FPS/p95/메모리/복귀/10분/온도 수집
- [x] 앱 화면4장과 길게 누르기 설명 직접 확인
- [x] 일반 APK 복구·앱 종료·비정상 종료 없는 최종 측정
- [x] 사용자 범위 밖 코드·자산·PC·원격·키·Play 변경 없음
- [x] CURRENT 갱신·대상 문서만 영어 로컬 커밋

**사용자 확인 대기.**
