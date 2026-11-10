# Steam 1.3.3 로컬 준비 패키지

App 5267750 / Depot 5267751. **1.3.2 패키지는 아직 업로드되지 않았으며, 이 1.3.3 패키지가 이를 대체합니다.**

1. `Evidence/release-status.json`을 읽고 미완료 검증을 확인합니다.
2. `python VerifyContent.py`로 Content, manifest, 소스 SHA와 PE 버전을 검증합니다.
3. 업로드는 사용자가 `Upload_1.3.3.cmd` 또는 HTTP 안내 중 한 경로를 직접 선택합니다. Steam 로그인, 업로드, Steamworks 조작은 이 패키지 준비 과정에서 실행하지 않았습니다.
4. `SteamAssets/`의 새 아이콘은 사용자가 Steamworks에서 별도로 적용합니다. 업적 100개와 스탯 20개는 로컬 대조 결과이며 서버 대조가 아닙니다.

검증 시 사용자 저장 보호를 위해 APPDATA와 LOCALAPPDATA를 별도 폴더로 설정하고 `MAWANG_DISABLE_STEAM=1`을 사용합니다. 일반 실행은 사용자 저장을 사용할 수 있습니다.
