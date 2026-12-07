# Steam 1.3.2 로컬 준비 패키지

사용자 확인 대기. App5267750 / Depot5267751. Steam 로그인·업로드·Steamworks 조작은 실행하지 않았습니다.

1. `Evidence/release-status.json`과 `V132_STEAM_READY_2026-10-30.md`에서 실제 검증과 남은 항목을 확인합니다. Computer Use가 미완료이면 공개 전 실제 EXE 검증이 필요합니다.
2. `python VerifyContent.py`로 Content·manifest·소스 SHA·PE1.3.2.0 무결성을 검사합니다. ZIP에는 Content 전체만 들어 있습니다.
3. 사용자가 업로드를 결정한 경우에만 `Upload_1.3.2.cmd` 또는 `HTTP_UPLOAD_1.3.2_KO.md`를 사용합니다. 두 경로를 동시에 실행하지 마세요. default 변경·공지는 별도 절차입니다.
4. 업로드 후 BuildID·Manifest·서버 파일을 `Evidence/expected-server-files.json`과 대조합니다. 업적100·스탯20의 이번 검증은 로컬 대조이며 서버 검증은 아닙니다.

공지 초안은 `PATCH_NOTES_KO.txt`, `PATCH_NOTES_EN.txt`, `PATCH_NOTES_ZH_CN.txt`입니다. Android 지인 피드백은 이후1.3.3 범위입니다.
일반 Content EXE 실행은 사용자 저장을 쓸 수 있습니다. 시험은 새 APPDATA·LOCALAPPDATA와 `MAWANG_DISABLE_STEAM=1`로 격리합니다.
Steam-1.3.0-Ready·Steam-1.3.1-Ready·Android-*와 사용자 원본 저장은 변경하지 않았으며 `Evidence/protection-check.json`에 전후 해시 대조를 기록합니다.
