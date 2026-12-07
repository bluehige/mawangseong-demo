# Android 1.3.1 데이터 보안 답안 초안

작성 2026-10-23. 패키지 `com.dklee.mawangcastle`. **사용자 확인 대기 / 미제출.** 개발자 서버로 전송되는 정보가 없다는 현재 소스·기존 최종 debug APK의 정적 조사에 근거한다. 아직 존재하지 않는 release AAB의 검증 결과가 아니다.

| 양식 질문 | 예상 답안 | 근거·입력 주의 |
|---|---|---|
| 앱이 필수 공개 대상 사용자 데이터를 수집하거나 공유합니까? | 아니요 | 기기 밖 전송·다른 앱으로의 공유 코드 미발견. 로컬 저장은 존재함 |
| 수집하는 데이터 유형 | 없음 | 아래 모든 범주에 수집/공유 표시를 하지 않음 |
| 공유하는 데이터 유형 | 없음 | 앱의 자동 전송·제3자 제공 기능 미발견 |
| 전송 중 암호화 | 해당 없음 / 질문이 생략되면 입력하지 않음 | 전송 자체가 없다는 뜻. 임의로 TLS 사용을 보증하지 않음 |
| 계정 생성 방법 | 앱에서 계정을 만들 수 없음 | 마왕 이름은 게임 속 이름이며 서비스 계정이 아님 |
| 계정 삭제 URL | 해당 없음 | 계정 기능 없음. 사용자 데이터 삭제 질문이 별도로 나오면 아래 로컬 삭제 설명을 사용 |
| 데이터 삭제 요청 | 서버 보관 데이터 없음; 로컬 데이터는 기기에서 관리 | 존재하지 않는 서버 삭제 기능이나 URL을 입력하지 않음 |
| 독립적 보안 검토 | 아니요 | 해당 인증을 받은 사실 없음 |
| Families 정책 준수 배지 | 선택하지 않음 | 대상 연령 초안은 13세 이상, 아동 대상 출시 결정 아님 |
| 개인정보처리방침 | 사용자가 공개한 한/영 방침의 HTTPS URL | 로컬 경로·빈 자리표시자를 붙여넣지 않음 |

데이터 범주 점검: 위치, 개인정보, 금융정보, 건강·피트니스, 메시지, 사진·동영상, 오디오 파일, 파일·문서, 캘린더, 연락처, 앱 활동, 웹 탐색, 앱 정보·성능, 기기·기타 ID 모두 **개발자의 수집/공유 없음** 초안이다. 조작 관찰·이름·저장 데이터가 기기에서만 처리되는 점과 구분한다.

## 실제 근거

- `export_presets.cfg:118–119`: `user_data_backup/allow=false`, `permissions/internet=false`.
- `tmp/android_0172h/mawangcastle-1.3.1-0172h-debug.apk`: 설치된 SDK의 `aapt2 dump xmltree --file AndroidManifest.xml`로 병합 manifest 확인. uses-permission 선언 **0개**, `allowBackup=false`. 조사 APK는 471,241,122 bytes. 최종 release AAB는 0173 NDK 누락으로 미생성.
- `scripts/`, `scenes/`, `data/`, `addons/`의 HTTPRequest·HTTPClient·WebSocket·TCP/UDP/ENet·URL 호출·광고·결제·분석 연동 정적 검색에서 실제 런타임 송신 구현 미발견. APK DEX에서 대표 Firebase·AdMob·Billing·분석 SDK 흔적 미발견. 네트워크 패킷 실측은 하지 않았다.
- APK에는 Godot·AndroidX·Kotlin 및 Google 구형 라이선스/확장파일 다운로드 클래스가 존재한다. **“제3자 SDK가 없다”라고 쓰지 않는다.** 포함된 클래스와 활성 송신·권한은 별개다.
- `scripts/achievements/SteamAchievementBridge.gd:21`: Steam 초기화는 Windows만 허용. Android APK에 Steam 확장 없음. PC Steam Cloud 방침을 Android에 복사하지 않았다.
- `scripts/systems/save/CampaignSaveV6Store.gd:6,31`: 기기 내 진행·복구 파일. `scripts/core/GameState.gd:73`: 플레이어가 입력한 마왕 이름이 저장 상태에 포함됨.
- `scripts/systems/tutorial/FirstPlayObservationRecorder.gd:157`: 첫 플레이 화면 이동·필수 조작·선택·소요시간 등을 로컬 파일에 기록. 서버 자동 전송 없음. “분석 기록 자체가 없다”는 표현은 사용하지 않는다.

## 사용자 최종 확인

출시 AAB가 준비되면 병합 manifest·포함 SDK·실제 동작이 이 초안과 일치하는지 확인한다. 별도 서버, 광고, 결제, 오류 수집, 클라우드 저장 기능이 추가되면 답안과 방침을 함께 바꾼다. 지원 이메일로 사용자가 직접 보내는 문의는 앱의 자동 수집과 별개이며 운영자가 실제 처리 방식을 방침에 확정해야 한다.

Google의 정의상 기기 내에서만 처리하고 외부로 전송하지 않는 데이터는 이 양식의 수집 대상에서 제외된다. 미수집 앱도 방침 URL이 필요하다. 내부 테스트에만 활성화된 앱의 양식 예외는 출시 전체에 대한 면제가 아니다. [Google 공식 데이터 보안 안내](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en).
