# 0180b / Steam 1.3.3 로컬 준비

- 날짜: 2026-11-02 KST. 브랜치: `codex/v133`.
- 시작 SHA: `cee6c58a63c9afe3fc02e2e3a3b8e195b9a50ae8`; 제품·패키지 도구 및 빌드 SHA: `5d79175e9e2c8c48f2f1485ed8fde10a7f1328a3`.
- 마지막 문서 커밋은 `git log -1 --format=%H -- docs/handoff/V133_STEAM_READY.md`로 확인한다. 로컬 main과 origin/main은 시작 시 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`로 일치하며 원격 최신성은 조회하지 않았다.
- 결과: `release/Steam-1.3.3-Ready/`. Content, manifest, VerifyContent, ZIP, AppBuild, Upload, 안내, 업적 준비 자료, SteamAssets와 Evidence를 생성했다. 1.3.2는 미업로드 상태이며 1.3.3으로 대체한다.
- 코드·데이터·스토리·밸런스 변경 없음. 기존 0180c 선택 3번 아이콘과 정식 앱 이름을 사용했다. 패키징 도구의 1.3.3 허용과 3언어 공지·안내 템플릿을 추가했다.

## 검증

- Windows Steam export exit 0, 오류 0, 리소스 UID/import 관련 경고 158개. EXE 실행 시 기존 ExpansionObjectivesScreen UID 경고 1개는 텍스트 경로로 대체됐다.
- 새 게임 쉬움·보통·어려움 각 DAY3까지 51검사 PASS. 1.3.1·1.3.2의 기존 QA 저장 사본 각각 6종, 42검사 PASS. 일반 사용자 저장은 열거나 수정하지 않았다.
- 대화 및 검사 대상 주요 UI의 ko/en/zh_CN, 세 글자 크기, 1280×720 및 1920×1080: 132,480검사, 342조건, 넘침 0, 오류 0. 전체 UI의 모든 화면을 전수 검사했다는 뜻은 아니다.
- 업적 100·스탯 20 및 3언어 CSV·아이콘 로컬 대조 PASS. 서버 상태는 확인하지 않았다.
- Content 10파일·PE 1.3.3.0·공식 DLL·PCK 5,368항목·ZIP 전체 해시 PASS. ZIP SHA-256 `4d65d44b13fb352fcbf8bcc0843519e4e30a409ed174e4fac38b07998c5853c4`.
- 격리 APPDATA/LOCALAPPDATA, `MAWANG_DISABLE_STEAM=1`에서 배포 EXE headless 부팅 PASS. 실제 EXE 창 1280×720과 전체화면에서 제목 화면·정식 제목을 직접 확인했고 창 제목 표시줄의 아이콘을 확인했다. 이 화면 확인은 타이틀 스모크이며 전체 플레이 검수가 아니다. 화면 캡처 파일은 별도 저장하지 않았다.
- Steam 1.3.0/1.3.1/1.3.2 및 Android-* 1,248파일 전후 SHA-256 일치. SteamAssets의 184×184 ICO/JPG와 다중 크기 클라이언트 ICO를 검사했다.
- `python -m unittest discover -s tools/release/steam_ready -p test_verify_content.py`: 7/7 PASS. 전체 회귀·전체 플레이·별도 검수 에이전트 NOT_REQUESTED.

## 정책 및 다음 작업

- Review task ID: NOT_REQUESTED
- Reviewed SHA: `5d79175e9e2c8c48f2f1485ed8fde10a7f1328a3`
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS (사용자가 지정한 축소 검증 범위)
- Steam 로그인·업로드·Steamworks 조작, push, 태그, main 변경 없음. 기존 미커밋 `docs/handoff/V132_STEAM_READY_2026-10-30.md`와 `docs/qa/0180c_launcher.png` 보존.
- 사용자가 업로드 여부를 결정하고 SteamAssets의 라이브러리·클라이언트 아이콘을 직접 적용한다. 새 작업 소유 Godot/EXE는 종료했다. 0180의 Android ARM64 실행 제한은 별도 인계에서 확인한다.
