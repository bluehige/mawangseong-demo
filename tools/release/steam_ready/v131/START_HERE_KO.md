# Steam 1.3.1 로컬 준비 패키지

**사용자 확인 대기.** App5267750 / Depot5267751. 이 폴더 생성 작업에서는 Steam 로그인·업로드·Steamworks 조작·공개 적용·공지를 실행하지 않습니다.

먼저 `Evidence/release-status.json`과 소스 저장소의 `docs/handoff/V131_STEAM_READY_2026-10-20.md`에서 실제 검사 결과와 미완료 항목을 확인하세요. 패키지 무결성 통과와 출시 승인 여부는 구분됩니다. 보통 난이도 목표 곡선 미달, 실제 출시 저장 출처 및 실계정 업적 증빙은 별도 확인이 필요합니다.

1. `python VerifyContent.py`로 Content 전체 파일·SHA256·PE 버전과 소스 SHA를 확인합니다. `Scripts/package_identity.json`, VDF의 Desc, ZIP 이름은 같은 소스를 가리킵니다. ZIP은 Content의 파일만 포함합니다.
2. 업로드를 별도로 결정한 후 Steamworks의 기존 업적100개·스탯20개와 게시 상태를 확인합니다. `Achievements/` 자료는 게임과 API 이름을 대조한 로컬 자료이며, 서버 등록·게시·실계정 해제를 확인했다는 의미가 아닙니다. 기존 항목을 중복 생성하지 마세요.
3. 빌드를 올리기로 결정한 경우에만 `Upload_1.3.1.cmd`를 사용합니다. Python3와 `Scripts/package_identity.json`에 적힌 기존 SteamCMD를 사용하며 default를 변경하지 않습니다. 로그인 정보는 공식 콘솔에 직접 입력합니다. 대안은 `HTTP_UPLOAD_1.3.1_KO.md`와 동봉 ZIP이며 두 경로를 동시에 실행하지 마세요.
4. 업로드 뒤 새 BuildID·Manifest 및 서버 파일을 `Evidence/expected-server-files.json`과 비교합니다. 같은 Desc의 완료 빌드가 있거나 결과가 불명확하면 재업로드 전에 Builds부터 확인합니다. 공개 적용·공지는 별도 결정 후 진행합니다. 공지 초안은 `PATCH_NOTES_KO.txt`, `PATCH_NOTES_EN.txt`, `PATCH_NOTES_ZH_CN.txt`입니다.

`Content/MawangCastle.exe`를 일반 실행하면 사용자 세이브 경로를 사용할 수 있습니다. 추가 테스트는 Evidence의 실행 환경을 따라 새 APPDATA·LOCALAPPDATA 및 `MAWANG_DISABLE_STEAM=1`로 격리하세요. 테스트 프로필·캡처·로그는 Content에 포함하지 않습니다.

`Steam-1.3.0-Ready`는 이 작업의 수정 대상이 아니며 그대로 보존합니다.
