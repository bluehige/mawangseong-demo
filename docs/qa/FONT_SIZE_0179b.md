# 0179b 글자 크기 전수 조사와 검증

기준: `a20fc6bf471ed7ff2e87a59d40a1fa3edb8c8dde` / `codex/v133`. 제품 버전은 1.3.2 그대로이며 1.3.3 준비 작업이다.

크기는 실제 상속 테마와 최종 Canvas 변환을 읽고 1920×1080 기준으로 정규화한 px다. `font_px`는 글꼴 설정값, `reference_px`는 노드·부모 배율을 반영한 값이다. 창 축소는 기준 해상도로 환산한다. 글꼴 em 크기를 측정하며 보이는 획의 높이와 구분한다.

기본 보조 22px / 일반 본문·숫자·버튼 26px. 공통 공장은 보통 26px 이상을 사용한다. 크게 1.15× / 아주 크게 1.3×; Android 추가 1.15×. 대화 본문 PC 40px, Android 56px 이상으로 이전 40/54px를 유지·확대했다. 화자 이름은 PC 32px / Android 40px 이상이다. 한국어·영어는 굵은 글꼴, 중국어는 기존 CJK 대체 글꼴을 사용한다.

소스 전수 목록과 실제 실행 측정을 구분한다. 소스 목록은 scripts/·scenes/·assets/ui/의 글꼴·테마·배율 식 및 Label/RichTextLabel/Button 생성 위치를 빠짐없이 열거한다. 조건부 생성 노드의 실행되지 않은 모든 상태에 실효 px를 추측해 채우지 않는다. 아래 화면 행은 실제 생성한 노드다.

- [소스·테마 전체 위치 CSV](0179b_font_source_inventory.csv): 2,578행 (수정 전/후 별도).
- [실제 노드·3언어·3크기·플랫폼 전체 CSV](0179b_font_runtime_inventory.csv): 50,754행, 숨김/스크롤 상태 포함.

## 분포 (ko, 보통, 1920×1080, 표시 중 노드)

| 기준 px | 전 | 후 |
|---:|---:|---:|
| 8.76 | 12 | 0 |
| 15.01 | 12 | 0 |
| 18 | 42 | 0 |
| 20 | 55 | 0 |
| 21 | 32 | 0 |
| 22 | 31 | 3 |
| 23 | 3 | 0 |
| 24 | 96 | 0 |
| 25 | 4 | 0 |
| 26 | 30 | 263 |
| 28 | 12 | 25 |
| 30 | 47 | 32 |
| 32 | 13 | 14 |
| 32.52 | 0 | 10 |
| 40 | 3 | 3 |
| 42 | 2 | 7 |
| 44 | 2 | 2 |
| 52 | 5 | 0 |

## 실행 조합과 결과

| 실행 | OS / 크기 | 조건 | 검사 | 실패 |
|---|---|---|---:|---:|
| after-1920x1080/result.json | Windows / (1920, 1080) | 9 | 52,512 | 0 |
| after-1280x720/result.json | Windows / (1280, 720) | 9 | 52,512 | 0 |
| android_result.json | Android / (2340, 1080) | 9 | 50,691 | 0 |

검사는 실제 문자열 폭·줄높이·잘림, 스크롤 끝 접근, 표시 중 텍스트 간 교차, 설정 3단계·격리 cfg 저장/재로드, 긴 툴팁 스크롤을 포함한다. 실제 창은 기본 OpenGL 렌더러, Android는 별도 QA 앱·전용 AVD다. 사람의 전체 플레이·기기 터치 사용성 검수와 구분한다.

## 화면·노드별 전/후 (ko 보통)

| 화면 | 노드 | 표시 문구 | 전 px | 후 px |
|---|---|---|---:|---:|
| build | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/GradeDayLabel | DAY 1  ·  F등급 | 18.0 | 26.0 |
| build | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/goldNumber | 1245 | 18.0 | 28.0 |
| build | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/manaNumber | 320 | 18.0 | 28.0 |
| build | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/foodNumber | 18/30 (−0/일) | 18.0 | 28.0 |
| build | /HUD/ApprovedMapManagement/MapControls/PhasePanel/BuildTab | 건설 | 30.0 | 26.0 |
| build | /HUD/ApprovedMapManagement/MapControls/PhasePanel/PlaceTab | 배치 | 30.0 | 26.0 |
| build | /HUD/ApprovedMapManagement/MapControls/PhasePanel/CombatStep | 전투 | 30.0 | 26.0 |
| build | /HUD/ApprovedMapManagement/MapControls/PhasePanel/ApprovedDayAction | 다음: 몬스터 배치 ▶ | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/PhasePanel/@Label@ | 시설 3개 건설됨 | 20.0 | 26.0 |
| build | /HUD/ApprovedMapManagement/MapControls/ApprovedCampaign_records | 기록실 | 20.0 | 26.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/@Label@ | 끌어다 놓거나, 눌러서 고른 뒤 바닥을 누르세요 | 22.0 | 26.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/barracks/@Label@ | 병영 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/barracks/@Control@/goldNumber | 100 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/recovery_nest/@Label@ | 회복 둥지 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/recovery_nest/@Control@/manaNumber | 80 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/ward_core/@Label@ | 결계핵 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/ward_core/@Control@/goldNumber | 180 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/ward_core/@Control@/manaNumber | 140 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/watchtower/@Label@ | 감시탑 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/watchtower/@Control@/goldNumber | 100 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/watchtower/@Control@/manaNumber | 50 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/bait_treasure/@Label@ | 미끼보물실 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/bait_treasure/@Control@/goldNumber | 120 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/spikes/@Label@ | 가시 함정 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/spikes/@Control@/goldNumber | 40 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/sticky/@Label@ | 끈끈이 함정 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/BuildBar/CardTray/Cards/sticky/@Control@/goldNumber | 60 | 30.0 | 30.0 |
| build | /HUD/ApprovedMapManagement/MapControls/Minimap/@Label@ | 미니맵 | 18.0 | 26.0 |
| build | /HUD/ApprovedMapManagement/MapControls/@Label@ | 수입 +15/일 · 대기 0 · 창고 30 | 18.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/GradeDayLabel | DAY 1  ·  F등급 | 18.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/goldNumber | 1245 | 18.0 | 28.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/manaNumber | 320 | 18.0 | 28.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/foodNumber | 18/30 (−0/일) | 18.0 | 28.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/PhasePanel/BuildTab | 건설 | 30.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/PhasePanel/PlaceTab | 배치 | 30.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/PhasePanel/CombatStep | 전투 | 30.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/PhasePanel/ApprovedDayAction | 전투 시작 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/PhasePanel/@Label@ | 몬스터 0/15 | 20.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/ApprovedCampaign_records | 기록실 | 20.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/Minimap/@Label@ | 미니맵 | 18.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/@Label@ | 수입 +15/일 · 대기 0 · 창고 30 | 18.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/@Label@ | 끌어다 놓거나, 눌러서 고른 뒤 바닥을 누르세요 | 22.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_core_pudding/@Label@ | 1 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_core_pudding/@Label@ | 푸딩 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_core_gob/@Label@ | 1 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_core_gob/@Label@ | 곱 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_core_pynn/@Label@ | 1 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_core_pynn/@Label@ | 핀 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_core_rolo/@Label@ | 1 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_core_rolo/@Label@ | 로로 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_contract_mori/@Label@ | 2 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_contract_mori/@Label@ | 모리 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_contract_dolkong/@Label@ | 3 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_contract_dolkong/@Label@ | 돌콩 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_contract_dudum/@Label@ | 2 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardTray/Cards/mon_contract_dudum/@Label@ | 두둠 | 30.0 | 30.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/@Label@ | 자동 | 20.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/@Label@ | 전부 해제 | 18.0 | 26.0 |
| deploy | /HUD/ApprovedMapManagement/MapControls/MonsterRoster/CardScrollHints/NextCards | › | 42.0 | 42.0 |
| battle | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 푸딩 | 22.0 | 32.52 |
| battle | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 핀 | 30.0 | 32.52 |
| battle | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 곱 | 30.0 | 32.52 |
| battle | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 탐험가 | 15.01 | 32.52 |
| battle | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/GradeDayLabel | DAY 1  ·  F등급 | 18.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/goldNumber | 1245 | 18.0 | 28.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/manaNumber | 320 | 18.0 | 28.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/foodNumber | 18/30 (−3/일) | 18.0 | 28.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/Minimap/@Label@ | 미니맵 | 18.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/@Label@ | 수입 +15/일 · 대기 0 · 창고 30 | 18.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Label@ | 대상 = 누른 뒤 지도에서 고르기 · 즉시 = 바로 발동 · 6초 | 21.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_rally/CommandMode | 대상 | 미측정/문구 정리 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_rally/CommandName | 모여! | 32.0 | 32.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_rally/CommandDescription | 집결 · 길 선택 | 20.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_focus_attack/CommandMode | 대상 | 미측정/문구 정리 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_focus_attack/CommandName | 공격! | 32.0 | 32.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_focus_attack/CommandDescription | 집중 · 적 선택 | 20.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandMode | 즉시 | 미측정/문구 정리 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandName | 지켜! | 32.0 | 32.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandDescription | 사수 · 제자리 | 20.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_emergency_retreat/CommandMode | 즉시 | 미측정/문구 정리 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_emergency_retreat/CommandName | 후퇴! | 32.0 | 32.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_emergency_retreat/CommandDescription | 회복 둥지로 | 20.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Label@ | 속도 | 22.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 정지 | 21.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 1배 | 21.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 2배 | 21.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 3배 | 21.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/@Label@ | DAY 1 · 웨이브 1/4 · 남은 적 1 | 20.0 | 26.0 |
| battle | /HUD/ApprovedMapManagement/MapControls/@Label@ | 옥좌 1500/1500  ·  금고 손실 0  ·  ×1  0.3초 | 미측정/문구 정리 | 22.0 |
| battle | /HUD/@Panel@/@Label@ | 푸딩 | 22.0 | 26.0 |
| battle | /HUD/@Panel@/@Label@ | 푸딩 자리! 말랑한 벽 세웠다! | 23.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 푸딩 | 22.0 | 32.52 |
| battle_timer | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 곱 | 30.0 | 32.52 |
| battle_timer | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 탐험가 | 15.01 | 32.52 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/GradeDayLabel | DAY 1  ·  F등급 | 18.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/goldNumber | 1245 | 18.0 | 28.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/manaNumber | 320 | 18.0 | 28.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/foodNumber | 18/30 (−3/일) | 18.0 | 28.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/Minimap/@Label@ | 미니맵 | 18.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/@Label@ | 수입 +15/일 · 대기 0 · 창고 30 | 18.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Label@ | 대상 = 누른 뒤 지도에서 고르기 · 즉시 = 바로 발동 · 6초 | 21.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_rally/CommandMode | 대상 | 미측정/문구 정리 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_rally/CommandName | 모여! | 32.0 | 32.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_rally/CommandDescription | 집결 · 길 선택 | 20.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_focus_attack/CommandMode | 대상 | 미측정/문구 정리 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_focus_attack/CommandName | 공격! | 32.0 | 32.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_focus_attack/CommandDescription | 집중 · 적 선택 | 20.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandMode | 즉시 | 미측정/문구 정리 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandName | 지켜! | 32.0 | 32.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandDescription | 사수 · 제자리 | 20.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandRemaining | 6.0s | 18.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_emergency_retreat/CommandMode | 즉시 | 미측정/문구 정리 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_emergency_retreat/CommandName | 후퇴! | 32.0 | 32.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_emergency_retreat/CommandDescription | 회복 둥지로 | 20.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Label@ | 속도 | 22.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 정지 | 21.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 1배 | 21.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 2배 | 21.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 3배 | 21.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/@Label@ | 사수! 6초 | 28.0 | 28.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/@Label@ | DAY 1 · 웨이브 1/4 · 남은 적 1 | 20.0 | 26.0 |
| battle_timer | /HUD/ApprovedMapManagement/MapControls/@Label@ | 옥좌 1500/1500  ·  금고 손실 0  ·  ×1  0.3초 | 미측정/문구 정리 | 22.0 |
| battle_timer | /HUD/@Panel@/@Label@ | 푸딩 | 22.0 | 26.0 |
| battle_timer | /HUD/@Panel@/@Label@ | 푸딩 자리! 말랑한 벽 세웠다! | 23.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 푸딩 | 22.0 | 32.52 |
| battle_target | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 곱 | 30.0 | 32.52 |
| battle_target | /HUD/ApprovedMapManagement/DynamicApprovedPieces/LiveBattleActors/@Node2D@/@TextureProgressBar@/@Label@ | 탐험가 | 15.01 | 32.52 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/GradeDayLabel | DAY 1  ·  F등급 | 18.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/goldNumber | 1245 | 18.0 | 28.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/manaNumber | 320 | 18.0 | 28.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/ResourceHUD/@Control@/foodNumber | 18/30 (−3/일) | 18.0 | 28.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/Minimap/@Label@ | 미니맵 | 18.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/@Label@ | 수입 +15/일 · 대기 0 · 창고 30 | 18.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Label@ | 대상 = 누른 뒤 지도에서 고르기 · 즉시 = 바로 발동 · 6초 | 21.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_rally/CommandMode | 대상 | 미측정/문구 정리 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_rally/CommandName | 모여! | 32.0 | 32.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_rally/CommandDescription | 집결 · 길 선택 | 20.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_focus_attack/CommandMode | 대상 | 미측정/문구 정리 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_focus_attack/CommandName | 공격! | 32.0 | 32.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_focus_attack/CommandDescription | 집중 · 적 선택 | 20.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandMode | 즉시 | 미측정/문구 정리 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandName | 지켜! | 32.0 | 32.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandDescription | 사수 · 제자리 | 20.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_hold_ground/CommandRemaining | 6.0s | 18.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_emergency_retreat/CommandMode | 즉시 | 미측정/문구 정리 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_emergency_retreat/CommandName | 후퇴! | 32.0 | 32.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/Command_emergency_retreat/CommandDescription | 회복 둥지로 | 20.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Label@ | 속도 | 22.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 정지 | 21.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 1배 | 21.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 2배 | 21.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/BattleCommandBar/@Button@/SpeedName | 3배 | 21.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/CommandTargetBanner/@Label@ | 공격할 적을 누르세요 | 28.0 | 28.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/CommandTargetBanner/CancelTarget | × 취소 | 26.0 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/@Label@ | DAY 1 · 웨이브 1/4 · 남은 적 1 | 미측정/문구 정리 | 26.0 |
| battle_target | /HUD/ApprovedMapManagement/MapControls/@Label@ | 옥좌 1500/1500  ·  금고 손실 0  ·  ×1  0.3초 | 미측정/문구 정리 | 22.0 |
| battle_target | /HUD/@Panel@/@Label@ | 푸딩 | 22.0 | 26.0 |
| battle_target | /HUD/@Panel@/@Label@ | 푸딩 자리! 말랑한 벽 세웠다! | 23.0 | 26.0 |
| dialogue | /HUD/LegacyDialogueScreen/DialogueTextPanel/Content/@HBoxContainer@/DialogueSpeakerLabel | 견습 용사 레온 | 28.0 | 32.0 |
| dialogue | /HUD/LegacyDialogueScreen/DialogueTextPanel/Content/@HBoxContainer@/DialogueText | 졌다. 다음엔 매뉴얼에 너희 마왕성 항목을 새로 만들어서 오겠다. | 40.0 | 40.0 |
| dialogue | /HUD/LegacyDialogueScreen/DialogueToolbar/@HBoxContainer@/@VBoxContainer@/DialogueBacklogButtonCaption | 로그 | 24.0 | 26.0 |
| dialogue | /HUD/LegacyDialogueScreen/DialogueToolbar/@HBoxContainer@/@VBoxContainer@/LegacyStoryAutoButtonCaption | 자동 · 꺼짐 | 24.0 | 26.0 |
| dialogue | /HUD/LegacyDialogueScreen/DialogueToolbar/@HBoxContainer@/@VBoxContainer@/LegacyStorySkipButtonCaption | 넘기기 | 24.0 | 26.0 |
| dialogue | /HUD/LegacyDialogueScreen/DialogueToolbar/@HBoxContainer@/@VBoxContainer@/DialogueMenuButtonCaption | 메뉴 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/SettingsHeading | 환경 설정 | 52.0 | 42.0 |
| settings_display | /HUD/SettingsWorkspace/SettingsInstalledVersionLabel | v1.3.2 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/SettingsDifficultyLabel | 난이도 · 보통 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/@Control@/SettingsCategory_display | 화면 | 26.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/@Control@/SettingsCategory_audio | 소리 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/@Control@/SettingsCategory_accessibility | 조작·접근성 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/@Control@/SettingsCategory_general | 대화·안내 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/@Control@/SettingsCategory_combat | 전투 연출 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/ResetSettingsCategoryButton | 이 항목 기본값 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/SettingsGameMenuButton | 게임 메뉴 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/CancelSettingsButton | 취소 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsWorkspace/ApplySettingsButton | 적용 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 화면 | 26.0 | 26.0 |
| settings_display | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 레이아웃과 글자 크기는 즉시 미리보기되며 적용할 때 저장됩니다. | 20.0 | 26.0 |
| settings_display | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 글자 크기 | 20.0 | 26.0 |
| settings_display | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/TextSizePresetOption | 보통 | 20.0 | 26.0 |
| settings_display | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 기본 글자도 더 크게 · Android 추가 15% | 미측정/문구 정리 | 26.0 |
| settings_display | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 화면 레이아웃 | 20.0 | 26.0 |
| settings_display | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/LayoutModeOption | 자동 | 20.0 | 26.0 |
| settings_display | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 1440px 미만에서는 Compact를 자동 적용합니다. | 20.0 | 26.0 |
| settings_display | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/WindowModeOption | 창모드 | 20.0 | 26.0 |
| settings_display | /HUD/SettingsPreviewPanel/Copy | 미리보기 | 26.0 | 26.0 |
| settings_display | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/Copy | 변경 미리보기 | 24.0 | 26.0 |
| settings_display | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/SettingsPreviewText | 몬스터를 배치해 침입 경로를 지키세요. | 24.0 | 26.0 |
| settings_display | /HUD/SettingsPreviewPanel/@Label@ | 현재 글자 크기  100% | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/SettingsHeading | 환경 설정 | 52.0 | 42.0 |
| settings_general | /HUD/SettingsWorkspace/SettingsInstalledVersionLabel | v1.3.2 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/SettingsDifficultyLabel | 난이도 · 보통 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/@Control@/SettingsCategory_display | 화면 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/@Control@/SettingsCategory_audio | 소리 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/@Control@/SettingsCategory_accessibility | 조작·접근성 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/@Control@/SettingsCategory_general | 대화·안내 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/@Control@/SettingsCategory_combat | 전투 연출 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/ResetSettingsCategoryButton | 이 항목 기본값 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/SettingsGameMenuButton | 게임 메뉴 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/CancelSettingsButton | 취소 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsWorkspace/ApplySettingsButton | 적용 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 일반 | 26.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 언어와 안내 수준을 바꿔도 스토리 이벤트와 필수 선택은 그대로 유지됩니다. | 20.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 언어 | 20.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/SettingsLanguage_ko | 한국어 | 20.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/SettingsLanguage_en | English | 20.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/SettingsLanguage_zh_CN | 简体中文 | 20.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 화면 문구는 즉시 미리보기되며 적용할 때 저장됩니다. | 20.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 튜토리얼 안내 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/TutorialGuidanceLevelOption | 전체 | 20.0 | 26.0 |
| settings_general | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 필수 조작, 선택 대상, 자동전투 관찰 설명을 모두 표시합니다. | 20.0 | 26.0 |
| settings_general | /HUD/SettingsPreviewPanel/Copy | 미리보기 | 26.0 | 26.0 |
| settings_general | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/Copy | 튜토리얼 안내 | 24.0 | 26.0 |
| settings_general | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/SettingsPreviewText | 필수 조작과 선택 대상을 표시합니다. / 자동전투 관찰 설명도 함께 표시합니다. /  / 새 게임 후 캠페인 접근성을 조절할 수 있습니다. | 24.0 | 26.0 |
| settings_general | /HUD/SettingsPreviewPanel/@Label@ | 현재 안내 수준  전체 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/SettingsHeading | 환경 설정 | 52.0 | 42.0 |
| settings_combat | /HUD/SettingsWorkspace/SettingsInstalledVersionLabel | v1.3.2 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/SettingsDifficultyLabel | 난이도 · 보통 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/@Control@/SettingsCategory_display | 화면 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/@Control@/SettingsCategory_audio | 소리 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/@Control@/SettingsCategory_accessibility | 조작·접근성 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/@Control@/SettingsCategory_general | 대화·안내 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/@Control@/SettingsCategory_combat | 전투 연출 | 26.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/ResetSettingsCategoryButton | 이 항목 기본값 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/SettingsGameMenuButton | 게임 메뉴 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/CancelSettingsButton | 취소 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsWorkspace/ApplySettingsButton | 적용 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 전투 연출 | 26.0 | 26.0 |
| settings_combat | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 캐릭터 액션이 약 1초 동안 전투를 멈춥니다. 표시 방식을 언제든 바꿀 수 있습니다. | 20.0 | 26.0 |
| settings_combat | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 스킬 컷씬 | 22.0 | 26.0 |
| settings_combat | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/SkillCutscenePolicyOption | 한번만 보기 | 20.0 | 26.0 |
| settings_combat | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 한번만: 첫 완료 기억 · 계속: 매번 표시 / 끄기: 숫자와 기본 타격 효과 유지 | 20.0 | 26.0 |
| settings_combat | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/SkillCutsceneHistoryResetButton | 본 기록 초기화 | 20.0 | 26.0 |
| settings_combat | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 기억한 스킬: 0 | 18.0 | 26.0 |
| settings_combat | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 번쩍임·흔들림 줄이기 | 22.0 | 26.0 |
| settings_combat | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/CombatReducedEffectsOption | 끄기 | 20.0 | 26.0 |
| settings_combat | /HUD/SettingsPreviewPanel/Copy | 미리보기 | 26.0 | 26.0 |
| settings_combat | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/Copy | 변경 미리보기 | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/SettingsPreviewText | 적용하면 변경한 값을 저장합니다. 취소하면 열기 전의 값으로 돌아갑니다. | 24.0 | 26.0 |
| settings_combat | /HUD/SettingsPreviewPanel/@Label@ | 현재 글자 크기  100% | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/SettingsHeading | 환경 설정 | 52.0 | 42.0 |
| settings_audio | /HUD/SettingsWorkspace/SettingsInstalledVersionLabel | v1.3.2 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/SettingsDifficultyLabel | 난이도 · 보통 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/@Control@/SettingsCategory_display | 화면 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/@Control@/SettingsCategory_audio | 소리 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/@Control@/SettingsCategory_accessibility | 조작·접근성 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/@Control@/SettingsCategory_general | 대화·안내 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/@Control@/SettingsCategory_combat | 전투 연출 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/ResetSettingsCategoryButton | 이 항목 기본값 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/SettingsGameMenuButton | 게임 메뉴 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/CancelSettingsButton | 취소 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsWorkspace/ApplySettingsButton | 적용 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 오디오 | 26.0 | 26.0 |
| settings_audio | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 조절 중 바로 들을 수 있으며 적용할 때 저장됩니다. | 20.0 | 26.0 |
| settings_audio | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 마스터 음량 | 22.0 | 26.0 |
| settings_audio | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 85% | 20.0 | 26.0 |
| settings_audio | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 음악 | 22.0 | 26.0 |
| settings_audio | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 55% | 20.0 | 26.0 |
| settings_audio | /HUD/SettingsPreviewPanel/Copy | 미리보기 | 26.0 | 26.0 |
| settings_audio | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/Copy | 변경 미리보기 | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/SettingsPreviewText | 적용하면 변경한 값을 저장합니다. 취소하면 열기 전의 값으로 돌아갑니다. /  / 새 게임 후 캠페인 접근성을 조절할 수 있습니다. | 24.0 | 26.0 |
| settings_audio | /HUD/SettingsPreviewPanel/@Label@ | 현재 글자 크기  100% | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/SettingsHeading | 환경 설정 | 52.0 | 42.0 |
| settings_accessibility | /HUD/SettingsWorkspace/SettingsInstalledVersionLabel | v1.3.2 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/SettingsDifficultyLabel | 난이도 · 보통 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/@Control@/SettingsCategory_display | 화면 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/@Control@/SettingsCategory_audio | 소리 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/@Control@/SettingsCategory_accessibility | 조작·접근성 | 26.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/@Control@/SettingsCategory_general | 대화·안내 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/@Control@/SettingsCategory_combat | 전투 연출 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/ResetSettingsCategoryButton | 이 항목 기본값 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/SettingsGameMenuButton | 게임 메뉴 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/CancelSettingsButton | 취소 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsWorkspace/ApplySettingsButton | 적용 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 조작·접근성 | 26.0 | 26.0 |
| settings_accessibility | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/@Label@ | 입력 방식: 키보드·마우스 | 20.0 | 26.0 |
| settings_accessibility | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/HighContrastIconsToggle | 고대비 위험 아이콘 | 26.0 | 26.0 |
| settings_accessibility | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/ObjectiveSummaryToggle | 화면 밖 목표 경보 요약 | 26.0 | 26.0 |
| settings_accessibility | /HUD/SettingsFieldsPanel/SettingsFieldsScroll/SettingsFields/RegionDetailsToggle | 지역 추가 정보 | 26.0 | 26.0 |
| settings_accessibility | /HUD/SettingsPreviewPanel/Copy | 미리보기 | 26.0 | 26.0 |
| settings_accessibility | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/Copy | 변경 미리보기 | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsPreviewPanel/SettingsPreviewCard/SettingsPreviewScroll/@VBoxContainer@/SettingsPreviewText | 적용하면 변경한 값을 저장합니다. 취소하면 열기 전의 값으로 돌아갑니다. /  / 새 게임 후 캠페인 접근성을 조절할 수 있습니다. | 24.0 | 26.0 |
| settings_accessibility | /HUD/SettingsPreviewPanel/@Label@ | 현재 글자 크기  100% | 24.0 | 26.0 |
| codex | /HUD/MonsterResourceRail/MonsterResource_gold | 1245 | 28.0 | 28.0 |
| codex | /HUD/MonsterResourceRail/MonsterResource_mana | 320 | 28.0 | 28.0 |
| codex | /HUD/MonsterResourceRail/MonsterResource_food | 18 | 28.0 | 28.0 |
| codex | /HUD/MonsterResourceRail/MonsterResource_infamy | 620 | 28.0 | 28.0 |
| codex | /HUD/MonsterResourceRail/Copy | DAY 01 | 28.0 | 28.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/Copy | 동료 | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterListScopes/MonsterScope_owned | 보유 | 28.0 | 28.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterListScopes/MonsterScope_codex | 도감 | 28.0 | 28.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_slime/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/Copy | 푸딩 | 42.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_slime/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/@Label@ | Lv.1 · 출전 | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_goblin/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/Copy | 곱 | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_goblin/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/@Label@ | Lv.1 · 출전 | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_imp/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/Copy | 핀 | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_imp/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/@Label@ | Lv.1 · 출전 | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_spore_healer/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/Copy | ??? | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_spore_healer/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/@Label@ | 다음 회차 | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_stone_sentinel/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/Copy | ??? | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterRosterScroll/@VBoxContainer@/MonsterRoster_stone_sentinel/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@VBoxContainer@/@Label@ | 다음 회차 | 24.0 | 26.0 |
| codex | /HUD/MonsterRosterPanel/@MarginContainer@/@VBoxContainer@/MonsterBackButton | 관리로 | 28.0 | 28.0 |
| codex | /HUD/MonsterCodex/@MarginContainer@/@VBoxContainer@/Copy | 동료 도감 | 24.0 | 26.0 |
| codex | /HUD/MonsterCodex/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/CodexIdentityCard/@VBoxContainer@/CodexIdentity | 푸딩 | 42.0 | 42.0 |
| codex | /HUD/MonsterCodex/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/CodexIdentityCard/@VBoxContainer@/CodexRoleChip/@VBoxContainer@/@HBoxContainer@/CodexRole | 근접 탱커 | 24.0 | 26.0 |
| codex | /HUD/MonsterCodex/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/CodexIdentityCard/@VBoxContainer@/CodexConditionChip/@VBoxContainer@/@HBoxContainer@/CodexCondition | 이미 만난 동료 | 24.0 | 26.0 |
| codex | /HUD/MonsterCodex/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/CodexIdentityCard/@VBoxContainer@/Copy | 다음 회차에서도 새 동료를 만나 보세요. | 24.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@Label@ | 도전과제 | 44.0 | 44.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/AchievementBack | 돌아가기  ·  ESC | 25.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@Button@ | 한국어 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@Button@ | English | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@Button@ | 简体中文 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@Label@ | 전체 진행   0 / 100 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/AchievementCollectionsScroll/@VBoxContainer@/@Button@ | 기본 캠페인 / 0 / 14 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/AchievementCollectionsScroll/@VBoxContainer@/@Button@ | 마왕성 건축 / 0 / 12 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/AchievementCollectionsScroll/@VBoxContainer@/@Button@ | 몬스터 식구 / 0 / 13 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/AchievementCollectionsScroll/@VBoxContainer@/@Button@ | 몬스터 개성 / 0 / 14 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/AchievementCollectionsScroll/@VBoxContainer@/@Button@ | 도전·숨김 / 0 / 15 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/AchievementCollectionsScroll/@VBoxContainer@/@Button@ | 본편 결말 / 0 / 12 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/AchievementCollectionsScroll/@VBoxContainer@/@Button@ | 3차 업데이트 전선 / 0 / 8 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/AchievementCollectionsScroll/@VBoxContainer@/@Button@ | 4차 업데이트 의회 / 0 / 12 | 22.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_FIRST_NIGHT/@HBoxContainer@/@VBoxContainer@/AchievementName | 축축한 원룸의 첫 손님 | 26.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_FIRST_NIGHT/@HBoxContainer@/@VBoxContainer@/AchievementDescription | DAY 1 방어에 성공한다. | 21.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_FIRST_NIGHT/@HBoxContainer@/@VBoxContainer@/@Label@ | 잠김 | 18.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_THIEF_DENIED/@HBoxContainer@/@VBoxContainer@/AchievementName | 개업 첫 도난은 사절 | 26.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_THIEF_DENIED/@HBoxContainer@/@VBoxContainer@/AchievementDescription | 도둑이 나오는 날 금고 손실 없이 승리한다. | 21.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_THIEF_DENIED/@HBoxContainer@/@VBoxContainer@/@Label@ | 잠김 | 18.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_HERO_TRAINEE/@HBoxContainer@/@VBoxContainer@/AchievementName | 견습 용사 돌려보내기 | 26.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_HERO_TRAINEE/@HBoxContainer@/@VBoxContainer@/AchievementDescription | DAY 3 수련생 용사를 막아낸다. | 21.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_HERO_TRAINEE/@HBoxContainer@/@VBoxContainer@/@Label@ | 잠김 | 18.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_GRADE_E/@HBoxContainer@/@VBoxContainer@/AchievementName | 동굴이 아니라 마왕성 | 26.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_GRADE_E/@HBoxContainer@/@VBoxContainer@/AchievementDescription | DAY 15에 소마왕성(E등급)으로 승급한다. | 21.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_GRADE_E/@HBoxContainer@/@VBoxContainer@/@Label@ | 잠김 | 18.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_GRADE_D/@HBoxContainer@/@VBoxContainer@/AchievementName | 갈림길의 요새 | 26.0 | 26.0 |
| achievements | /root/V133Font0179bTest/@CanvasLayer@/AchievementPage/@MarginContainer@/@VBoxContainer@/@HBoxContainer@/@ScrollContainer@/@VBoxContainer@/ACH_GRADE_D/@HBoxContainer@/@VBoxContainer@/AchievementDescription | DAY 20에 요새 마왕성(D등급)으로 승급한다. | 21.0 | 26.0 |
| tooltip | /HUD/@RichTextLabel@ | 설명 · 긴 도움말을 스크롤하여 읽습니다. 설명 · 긴 도움말을 스크롤하여 읽습니다. 설명 · 긴 도움말을 스크롤하여 읽습니다. 설명 · 긴 도움말을 스크롤하여 읽습니다. 설명 · 긴 도움말을 스크 | 22.0 | 26.0 |
| name_entry | /HUD/NameEntryScreen/NameEntryKicker | 새로운 마왕의 첫날 | 40.0 | 40.0 |
| name_entry | /HUD/NameEntryScreen/@Panel@/@Label@ | 바티 | 24.0 | 26.0 |
| name_entry | /HUD/NameEntryScreen/@Panel@/NameEntryFeedbackScroll/NameEntryFeedback | 왕국이 떨며 부를 이름으로 정하시죠. 너무 길면 서류가 먼저 떱니다. 열두 자 안으로 부탁드립니다. | 24.0 | 26.0 |
| name_entry | /HUD/NameEntryScreen/NameEntryForm/NameEntryTitle | 마왕의 이름 | 40.0 | 40.0 |
| name_entry | /HUD/NameEntryScreen/NameEntryForm/NameEntryPrompt | 언젠가 왕국이 떨며 부를 이름을 지어 주세요. | 26.0 | 26.0 |
| name_entry | /HUD/NameEntryScreen/NameEntryForm/NameLengthHint | 1~12자 · < > : { } [ ] / \ \| " * ? 및 제어 문자 사용 불가 | 22.0 | 26.0 |
| name_entry | /HUD/NameEntryScreen/NameEntryForm/RandomNameButton | 기본 이름 제안 | 22.0 | 26.0 |
| name_entry | /HUD/NameEntryScreen/NameEntryForm/ConfirmNameButton | 이 이름으로 시작 | 22.0 | 26.0 |
| name_entry | /HUD/NameEntryScreen/NameEntryForm/NameEntryKeys | Enter · 이름 확정     Tab · 다음 항목 | 20.0 | 26.0 |
| title | /HUD/TitleWorkspace/@CenterContainer@/TitleMenu/TitleStartButton | 시작 | 32.0 | 32.0 |
| title | /HUD/TitleWorkspace/TitleLanguages/@HBoxContainer@/TitleLanguage_ko | 한국어 | 26.0 | 26.0 |
| title | /HUD/TitleWorkspace/TitleLanguages/@HBoxContainer@/TitleLanguage_en | English | 26.0 | 26.0 |
| title | /HUD/TitleWorkspace/TitleLanguages/@HBoxContainer@/TitleLanguage_zh_CN | 简体中文 | 26.0 | 26.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/DifficultyHeading | 난이도 선택 | 44.0 | 44.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/Difficulty_easy | 쉬움 | 26.0 | 26.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/DifficultyDescription_easy | 약한 적과 넉넉한 자원 | 25.0 | 26.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/Difficulty_normal | 보통 | 26.0 | 26.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/DifficultyDescription_normal | 기본 전투와 자원 | 25.0 | 26.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/Difficulty_hard | 어려움 | 26.0 | 26.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/DifficultyDescription_hard | 강한 적과 빠른 공세 | 25.0 | 26.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/DifficultyLockedHint | 시작 후 변경할 수 없습니다. 모든 난이도에서 업적을 획득할 수 있습니다. | 24.0 | 26.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/DifficultyCancelButton | 돌아가기 | 26.0 | 26.0 |
| difficulty | /HUD/DifficultySelection/DifficultyPanel/DifficultyStartButton | 이 난이도로 시작 | 26.0 | 26.0 |

## 확대 시 정보와 배치

- HUD: DAY/등급과 자원 숫자 행을 분리하고 수입·창고는 아래 줄에 표시. 큰 숫자 폭을 실측한다.
- 카드·단계·명령 바: 선택 배율과 함께 영역 확대. 긴 카드명·명령 보조설명은 줄바꿈한다. 중복된 대상/즉시 기호는 제거하고 의미 라벨은 보존한다.
- 전투: HUD와 반응 대사 구역 분리, 전투 중 비활성 단계 탭 숨김. 이름표 폭은 번역문 실측. 초소형 레벨 배지는 숨기고, 레벨은 동료 목록·성장 상세에서 확인한다.
- 대비: 어두운 회색 글자를 따뜻한 밝은 색으로 보정, 그림자 추가. 잠금/비용 부족 그림의 흐림은 유지하되 글자에는 역보정을 적용한다.
- 설정: 각 행의 실제 높이에 맞춰 아래 행 이동. 긴 본문·설정 목록·도감 목록·업적·툴팁은 스크롤. 대화는 원문을 보존하는 페이지 나눔.

## 아주 크게에서 줄바꿈/스크롤로 처리하는 화면

| 화면 | 처리 |
|---|---|
| 설정 5분류 | 전체 필드·미리보기 스크롤, 짧은 선택지+별도 설명 |
| 튜토리얼·첫 전투 안내 | 고정 영역 안에서 본문 스크롤 |
| 사건 선택 | 본문·선택 목록 스크롤, 긴 선택 버튼 줄바꿈 |
| 이름 입력 | 긴 피드백을 패널 안에서 스크롤 |
| 도감/성장 | 동료 목록·성장 본문 스크롤, 카드 본문 줄바꿈 |
| 업적 | 항목 목록 스크롤, 번역 제목/본문 줄바꿈 |
| 툴팁/대화 로그 | 높이 상한 초과 시 스크롤 |
| 건설/배치 카드 | 가로 스크롤, 이름 2줄 이상 허용 |
| 대화 | 글자 축소 없이 페이지 분할 |

## 대사 의미 조사

`8967e674 → f05fb477 → a20fc6bf`의 스토리 데이터 의미 변경은 **0건**. 레온 `STORY_D03_RESULT_WIN_001` 원문 및 영어·중국어 번역은 동일했다. 짧아진 문구는 `tools/tests/V133TextPopup0179Test.gd`의 합성 캡처 대사 1항목(3언어)에만 있었고 원문 의미로 복원했다. 실제 대사 데이터 수정 0건.

| 파일/항목 | 전 | 후 |
|---|---|---|
| 시험 장면 ko | 졌다. 다음엔 마왕성 항목을 새로 만들어 오겠다. | 졌다. 다음엔 매뉴얼에 너희 마왕성 항목을 새로 만들어서 오겠다. |
| 시험 장면 en | I lost. Next time, I will bring a new entry for the Demon Castle. | I lost. Next time, I'll add a whole entry about your castle to the manual. |
| 시험 장면 zh | 我输了。下次我会为魔王城重新建立档案。 | 我输了。下次我会在手册里给你们的魔王城单开一条。 |

0179의 식량 UI 문구 9개·정산 접힘 이름 3개 추가·꾸밈 상한 안내는 대사가 아니다. 원래 수식 오류를 다시 만들거나 UI 정리를 대사 복원으로 확대하지 않았다.

## 비교 캡처

같은 격리 장면의 수정 전/후. 모든 파일은 가로·세로 모두 960px 이하.

- [build 전/후](0179b_compare_build.png)
- [battle 전/후](0179b_compare_battle.png)
- [dialogue 전/후](0179b_compare_dialogue.png)
- [settings_display 전/후](0179b_compare_settings_display.png)
- [codex 전/후](0179b_compare_codex.png)
- [실제 Android OS / English / 아주 크게](0179b_android_largest.png)

기존 대사 배치 검사 재사용: **342조건 / 132,480검사 / 넘침 0 / 실패 0**. 새 최소 크기와 3단계를 적용했다. 튜토리얼·사건 본문은 실제 RichTextLabel 스크롤 정책, 선택은 실제 버튼 줄바꿈 정책으로 측정한다. 일반 UI·스킬 설명·패치노트는 전투 대사로 오분류하지 않는다.

0179 정산·업적·입력 회귀: **3,471검사 / 실패 0**, 3언어×3단계. 실제 식량·꾸밈 수식 180개. Python 텍스트 검사기 fixture 9/9 PASS.

배치 비교는 글꼴 측정·정수 반올림을 위한 최대 2px 허용 오차를 사용한다. 숨김·스크롤 바깥 노드는 화면 교차 판정에서 제외하고, 활성 텍스트의 글자 크기·내부 폭/높이는 별도로 검사한다.

## 남은 한계

소스 선언 전수 목록은 모든 조건부 화면·모든 게임 진행 상태의 실제 실행 검증을 뜻하지 않는다. UI 행렬 검증 범위는 위 실행 노드 CSV에 명시한다. 모든 진행·모든 동적 알림의 조합을 플레이한 전체 게임 회귀는 NOT_REQUESTED. 실기기 S23는 미연결, 설치·삭제·입력·저장 변경 없음.
