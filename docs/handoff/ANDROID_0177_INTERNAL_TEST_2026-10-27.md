# Android 0177 — Play 내부 테스트 업데이트 AAB / TARGETED_PASS

## 1. 메타데이터

- 작성일: 2026-10-27 KST. WORKSTREAM_ID: `V132_ANDROID_0177`.
- 목표 버전: Android `1.3.2 / 10302` (기존 `10301`보다 큼).
- 브랜치/작업트리: `codex/v132-ux`, `worktrees/v131-android`.
- 시작 SHA: `8d78efe95674062abd5058127ddb2e4876230e4f` (0176c 이후, clean).
- 마지막 제품·검증 커밋: `521624235a59bf5bc02148a908885d190e219304`, `Prepare Android 1.3.2 internal test bundle metadata`.
- 최종 문서 커밋은 후속 영어 로컬 커밋이며 `git log -1 --format=%H`로 확인한다. 제품 검증 SHA 이후에는 handoff만 변경한다.
- 로컬 main/origin/main: `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`, 불변 v1.2.5: `f757ffa9f9e962158f2123856c8568a3163ecb6c`. main 정책/CURRENT와 0173b·0176c 인계 확인. 원격 조회/fetch 없이 최신성 미확정.
- 원격 푸시/PR/태그/main 변경 없음. Play Console 접속·업로드 없음.
- 사용자 결정: 10/27 05:52 「1. 하고」와 이번 0177 명세. 정식 업로드 키 AAB를 제공하고 사용자가 Play 내부 테스트에 업로드한다.

## 2. 이번 세션 목표

0176c 코드를 유지하면서 Android 버전만 올리고 0173b의 기존 PS1 절차로 release AAB를 만든다. 같은 업로드 인증서·서명·S23 규격 분할 크기와 3언어 출시 노트를 검증해 지정 외부 폴더에 제공한다. 폰은 사용자의 Play 업데이트로 진행하며 PC/Steam 버전·Steam-1.3.1-Ready·동급생 작업은 범위 밖이다.

## 3. 완료한 작업

- `export_presets.cfg`의 Android `version/name`, `version/code` 두 값만 변경했다. 다른 프리셋과 `project.godot`, 게임 scripts/scenes/data/assets는 시작 SHA 대비 동일하다.
- 기존 테스트의 고정 `1.3.1` 기대값 때문에 최초 5/6 통과·1실패했다. 무서명 사본이 현재 설정의 버전명/코드를 보존하는지 검사하도록 수정 후 6/6 통과했다.
- `tools/build_android_release.ps1 -Mode Release -BundletoolJar <기존 설치 JAR>`를 변경 없이 실행, exit0. 기존 도구의 내부 파일명 `1.3.1`은 그대로이며, manifest 검증 후 최종 파일을 `1.3.2-10302`로 복사했다. `-SkipExport` 없이 현재 소스로 새 export했다.
- JKS `C:/Users/blueh/Documents/MawangCastle-Signing/mawangcastle-upload.jks`와 기존 DPAPI 경로만 사용. 비밀번호는 기존 PS1의 프로세스 메모리/환경변수 전달 및 finally 정리 경로만 사용했고 로그·평문 파일·커밋에 기록하지 않았다. 키 복사·이동·재생성 없음.
- 한국어/영어/간체 출시 노트: 단계 버튼·카드 트레이·전투 명령 4개 개편, 드래그 개선, 언어 전환 알림 수정. 각 162/307/100자로 500자 이내.
- 게임 기능·스토리·밸런스·저장 형식 변경 없음. 기존 최적화는 Android 격리 사본에만 적용. scripts/scenes/data 749파일의 원본·사본 SHA-256 일치.

## 4. 변경 파일 및 산출물

| 경로 | 목적 |
|---|---|
| `export_presets.cfg` | Android 버전명/코드만 변경 |
| `tools/ci/test_android_aab.py` | 무서명 사본의 현재 버전 보존 검사 |
| `docs/store/android_1.3.2/release_notes_0177.txt` | Play 복사용 3언어 출시 노트 |
| 이 문서 / `docs/handoff/CURRENT.md` | 결과·증거·다음 작업 |

외부 폴더: `C:/Users/blueh/Desktop/진행중인프로젝트/codex/마왕성/release/Android-1.3.2-Test/`.

- **`mawangcastle-1.3.2-10302-release.aab`**: 416,901,346 bytes.
- AAB SHA-256: `da43fa9949a4e28595d83c0dfb6228e2e51e44e817929e077a515a7f8e922fec` (복사 전후 일치).
- `release_notes_ko-en-zh-CN.txt`, `START_HERE_KO.txt`.
- `Evidence/verification_0177.json`: manifest/CRC/서명/용량/소스 대조 통합 결과. 같은 폴더에 공개 인증서·jarsigner·분할 APK별 apksigner 로그·manifest·device-spec·sizes·Godot 개수 기록.
- 새 빌드/로그/분할 APK: Git 제외 `tmp/android_0173/`. 이전 폴더는 `tmp/android_0173_before0177/`로 보존했다. `tmp/verify_android_0177.py`는 이번 로컬 검증 전용, 커밋 제외.

## 5. 그래픽 및 오디오 자산

새 생성·원본 변경·후처리·SOURCE.md 변경 없음. 기존 자산과 PC/Steam 결과물 보존.

## 6. 테스트 및 검수

| 검증 | 결과 |
|---|---|
| 기존 AAB 단위 검사 | 수정 후 **6/6 PASS** (`python -m unittest discover -s tools/ci -p test_android_aab.py -v`) |
| SDK/NDK 사전 검사 | PASS, SDK36/build-tools36.1.0/NDK29.0.14206865, 자동 설치 없음 |
| Godot import/export·Gradle release | exit0, ERROR/SCRIPT ERROR 없음. 두 단계 직렬, 각 최대1·종료0 |
| jarsigner / bundletool validate | PASS |
| apksigner verify --verbose --print-certs | **7/7 PASS**, 전부 동일 업로드 인증서 |
| 업로드 인증서 SHA-256 | `cc29af5c2a59b1eec1da2e031d6ea4ed20c4ca33e001dfea48aa61296aa232fc`, **0173b와 동일** |
| AAB/APKS CRC·manifest | PASS, `com.dklee.mawangcastle`, 1.3.2/10302, min24/target36, arm64-v8a 전용, debuggable=false, install-time pack |
| S23 규격 | SM-S918N 대표값: API36/arm64/420dpi→xxhdpi/ko-KR,en-US,zh-CN. 기기 조회 없음 |
| base ZIP 압축 / base 다운로드 | 26,662,565 / **26,702,143 bytes**, 기존 기준500MB 미만 |
| install-time 자산팩 단독 추정 | **387,941,544 bytes**, 기존 기준1.5GB 미만 |
| 전체 다운로드 추정 | **414,643,687 bytes**, 기존 기준4GB 미만 (최종 값은 Play Console 권위) |
| 소스 범위·출시 노트·복사 SHA | PASS, 게임 변경0·사본749파일 일치·각 언어500자 이내 |
| `git diff --check` | PASS |
| S23 설치/저장 유지/실플레이 | NOT_RUN, 사용자의 Play 업데이트 후 확인 대상 |
| 전체 회귀·전체 플레이·별도 검수 에이전트 | NOT_REQUESTED |

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 521624235a59bf5bc02148a908885d190e219304
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..521624235a59bf5bc02148a908885d190e219304
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 7. 미해결 항목과 제한

Play Console 수락·실제 내부 테스트 제공·기기 지원·실기기 저장 유지·새 UX 동작은 이번 로컬 빌드 검증 대상 밖이며 미실행이다. 업로드 키 인증서는 Google Play 앱 서명 인증서와 별개다. 기존 앱 삭제나 로컬 APK 재설치로 우회하지 않았다.

## 8. 다음 작업 순서

1. 사용자가 지정 AAB와 출시 노트를 Play Console 내부 테스트에 업로드한다.
2. S23에서 기존 앱을 삭제하지 않고 Play 업데이트로 받아 버전·저장 유지·0176 UI를 확인한다.
3. 필요한 실기기 검증은 사용자/헤드의 후속 작업으로 진행한다. 이번 요청에 Play 접속 권한은 없다.

## 9. 작업 트리 및 프로세스 상태

시작 기존 변경0. 제품3파일은 영어 로컬 커밋, 이 문서/CURRENT는 별도 영어 로컬 커밋. 빌드·로그·키는 Git 제외. 의도한 파일만 명시적으로 스테이징한다. push/fetch/태그/main/Steam/Play/ADB 조작 없음.

빌드 소유 Godot·관찰한 Gradle/java/aapt2와 자식 PID는 종료를 확인했다. 작업트리 소유 Godot0. 도중 시작된 동급생 Godot은 다른 소유 작업으로 확인해 미조작했다. 시스템 전체 Godot0을 만들기 위해 다른 작업을 종료하지 않는다.

## 10. 종료 확인

요청한 AAB·3언어 출시 노트·서명/용량 증거 제공 완료, 로컬 표적 검증 TARGETED_PASS. 실기기 Play 업데이트 검증은 남는다. 최종 문서 커밋 후 clean 확인, 사용자에게 로컬 커밋 SHA와 결과 파일을 보고한다.
