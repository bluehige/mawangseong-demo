# 0189a / 1.4.0 승급 연결 앞 절반

## 범위와 기준
- 시작 `d2b08e792804e6208de952e58e6a07ed488fd6ba`, 0188 시설693검사 재실행 PASS 후 진행. 실패 수정 없이 중단하는 선행 조건 충족.
- `codex/v140-art`의 `d481eafc171a8e353b4c10e0e2fc41e80af1ed1f`를 로컬 merge commit `3bf71119`로 병합. 충돌0, 그림 이력 보존.
- 병합 직후 Stage1 556 / Stage2A 325 / Stage2B 984 / Stage3 1387 / Stage4 693 PASS. 이후 승급 작업은 별도 영어 로컬 커밋, 행동은11종 각각 커밋.
- main9201b526·origin/main d0e9436f의 승인된 차이 유지. 원격 최신성 미조회, fetch/push/태그/main 수정·병합/rebase/배포 없음.
- 사용자 채택32형태 전부1.4.0. 계약5종10행동은0189b이며 이번 상태는 `pending_0189b`로 명시.

## 그림과 프로필
- 최종 pilot2 4 + batch1 20 + batch2 8 =32형태만 연결. 미채택 `unit_visual_profiles_new.draft.json`은 사용하지 않음.
- SE/NE64시트(1536×1536,256칸,발128/232) + 기본/승리/부상96초상(512×512) =160 PNG.
- 복사 전후160개 모두 바이트·픽셀·알파 동일. 총167,927,719bytes(160.15MiB). 원본이 이미 동일 PNG 최적화를 거쳐 추가 압축 이득0; 재채색·크기 조정·형태 보정·새 생성0.
- 각 형태 기존 SOURCE32개에 자기 런타임5경로를 정확히1회 추가. 원본·거절 후보·프롬프트·조립 기록은 보존. `promotion_asset_manifest.json`에160경로와 scale 근거.
- 기존 종 ID+정확한 시트 경로로 승급 프로필 조회. 다른 종의 그림을 빌릴 수 없음. 프레임별 알파 경계 추가, 저작 `death`4프레임을 몬스터 런타임 `down`에도 연결.
- 기존6승급의 현재 승인 지도 표시 높이는134.4. 새 형태는 이미지 칸 확대를 다시 곱하지 않고 활성 기본 프로필의 **가시 높이×설계 scale**만 적용, 최대192 제한.

| 대상(양쪽 분기, 별도 표시 제외) | 기준 가시 높이 | scale 초안 그대로 | 런타임 높이 |
|---|---:|---:|---:|
| 모리 |134.4|1.20|161.280|
| 벙벙 |154.56|1.15|177.744|
| 로로·찍찍단·꼬깃·퐁당·느릿·쉿·녹녹·파파·두둠·루미·미미·누비A |134.4|1.23|165.312|
| 돌콩·텅텅 |154.56|1.18|182.381|
| 누비B 봉제 수호 거인 |154.56(LARGE)|1.23|190.109|

누비B는 채택된 큰 곰 몸체와 초안 LARGE를 따라 기준을154.56으로 정했다(기본 누비134.4 대비+41.45%). 다른 일반형은+23%, 기존 큰 종은+15%/+18%. 실제 GUI 취향/겹침 판단은 하지 않았다.

## 데이터·해금·팀 제한
- 신규32개를 기존6개에 추가, 총38승급. 이름·설명은 설계서/기존 앱의 ko/en/zh_CN3개 언어를 공용 번역 경로에 연결.
- 초안 능력치 배율·금화/마나/악명·유대25 분기 조건·Lv3·2장 조건 그대로. 해금 `max(12, 실제 joined_day+4)`, 옛 저장에 합류 기록이 없으면 초안 명목 합류일 대체.
- 명목 해금: 로로·찍찍단·꼬깃·퐁당·느릿12, 쉿14, 벙벙17, 녹녹19, 누비22, 파파24, 텅텅29. 계약 모리12·돌콩13·두둠16·루미18·미미22.
- 계약10형태는 선택·연출·능력치와 기본 스킬 층만 적용(모리 기존 회복/정화 CD 보정 포함). 고유 행동은 실행 분기에서 차단,0189b에서 완성.

| 날짜 | 팀 승급 총한도 | 검사 |
|---|---:|---|
|1~11|승급 잠금|11/12 경계|
|12~15|2|12,15|
|16~19|4|16,19|
|20~23|6|20,23|
|24 이후|제한 없음(0)|24,29,30|

현재 한도·조건 충족 수·다음 확대일 안내는 같은 `promotion_progression.json`을 사용. DAY29의 누락 키 예외에 의존하지 않음.

## 22형태 구현·검사 근거
등급(나)9 / (다)13. 기존 스킬ID 유지, 새 상태는 전투 RefCounted/Unit 메타데이터에만 둔다. 아래는 실제 승인 지도 전투 객체를 쓴 결정적 상태/피해 검사이며 전체 실전 캠페인 검수는 아니다.

| 형태 | 등급 | 실제 관측/검사 |
|---|---|---|
|원정 선장 로로|다|기본 금화100→112, 명단 동료EXP+9, 중복 결산0|
|천 발자국 로로|다|`false_path`: 일반5명·서로 다른 합법3지점·3초 복원, 보스 제외|
|치즈 기사단|다|`living_thief_seizure`: 살아 있는 도둑3타 뒤1.5초 속박·도난금100→50|
|대왕 쥐 연합|나|`swarm_area`: 방어 적용3접촉×60%, 두 적HP 감소·범위 밖 불변|
|미궁 설계도 꼬깃|나|`expanded_wrong_way`: 탐험가 외 일반2명 추가·보스/강제도발 제외|
|종이학 편대 꼬깃|다|`crane_flight_arrived`: 합법2칸 이내·0.8초 실제 운반·피격 유지·불가 시 이동 버프|
|연못 대왕 퐁당|나|`waterside_bind`: 일반2.5초, 보스는 속박0/1초×0.8 둔화|
|장맛비 가수 퐁당|다|`temporary_waterside`: 중첩2→1→0·기존 지형 복원|
|성채 달팽이 느릿|나|`rear_shell_guard`: 뒤120도·두 아군·100→80, 앞 이동 시 영구 해제|
|무지개 점액 느릿|다|`travelled_puddle`: 실제 이동 칸·동시4개·정지 시 노드 증가0|
|악몽 대장 쉿|다|`reveal_fear`: 적중 없이 해제 공포·보스 제외·중복0·빈 방 CD 보류|
|그림자 자객 쉿|다|`charged_ambush`: AI4초 대기·치유사 우선·2.4배 단일·공포0|
|관문지기 벙벙|나|`gate_taunt`: 밀집 지점 이동·집단 도발·CD8|
|수호 석상 벙벙|나|`escort_taunt`: 같은 방 HP70% 미만 최저 아군 호위·CD9|
|샹들리에 녹녹|나|`wax_splash_reveal`: 여러 적 실제HP 감소·4초 노출 영역·CD10|
|푸른 혼불 녹녹|다|`soulflame_tick`: 정확히4틱·실제 성스러운 보호막8% 침식·동률 연소1개|
|저주 재봉사 누비|다|`curse_spread`: 1초 후2명 약한 저주·강한 기존 저주 보존|
|봉제 수호 거인 누비|다|`plush_stitched`: 3명×20%·전가 재귀 차단·실제손실25% 봉합·HP15% 즉시 종료|
|굴착 대장 파파|나|`drill_landing`: 실제 착지 공병2.5초 방해/방어−3, 보스 정지≤0.25초|
|땅굴 철도 파파|다|`railway_arrived`: 선택→1초·양방향·1명씩·개인4초·소유자/승객 사망·대기 취소|
|옥좌의 성기사 텅텅|나|`paladin_reassemble`: 2회·최소12초 간격·3회 거부·보스 강제도발0|
|유령 검호 텅텅|다|`duel_started`: 양쪽 실제 공격 대상 고정·가까운 잡몹 무시·타 아군 피해 허용·이탈 해제|

보스 결투는 비강제 위협만 추가하고 기존 스킬/단계 실행을 계속한다. 보스 강제 목표·면역·범위 공격을 지우지 않으며 무적 격리/일격 처치 없음. 설계서 행동 중복 점검표는 보존했다.

## 가정·세부 경계
- 기존 원정은 성공 결산에서 명단 전원이 생환하는 구조다. 동료는 기존 기본 원정EXP가 없어 로로 일반 원정 기준60을 데이터로 공유,15% 추가분9만 지급(자신 제외·난이도 성장 배율 적용). 60/69를 새로 일괄 지급하지 않는다.
- 종이학은 HP 우선이 아니라 적 밀집도→가까운 동료/짧은 합법 경로 순서. 착지 예약·점유 재검사, 공격/피해 무적 없음.
- 철도 입구는 합법 수비 지점, 파파가 출구를 점유하면 같은 입구의 인접 빈 도로에 안전 착지. 대기자는 사망/만료 시 원위치 취소, 이미 통과 중인 아군은 빈 도착점/원위치로 안전 마무리.
- 후방 보호는 발동 방향 고정·범위/정면 이탈 시 링크 제거. 저주는 효과별 만료 기록에서 최댓값만 사용. 연소는 대상별 강한 틱 하나, 동률은 시전자ID로 결정.
- 자동 쉿 공격은3/4초 잠복을 기다리며, 수동 조기 사용은 설계의 기존 효과 대체를 허용한다. 피해/발각으로 잠복이 깨지면 충전 시간 초기화.
- 새 형태·전투 상태를 파생 능력치로 저장하지 않음. 기존 `promotion_id`, `defense_enabled`, `growth_activity_ids`와 선택적인 기존 원정 결과 딕셔너리만 사용. 옛 저장 필드 추가 의무 없음.

## 검증
- 최종 명령/숫자는 종료 인계의 CHECKS를 기준으로 한다. 직접 `V140Stage45ATest`:32형태 프로필/SE·NE 프레임·대사 승리 초상의 실제 standing/비율 유지·선택·실비·교차 연출/스킵·22행동·팀 날짜 경계·합류일 보정·양쪽32형태 저장/재로드·구6형식/원본v5·v6 이어하기.
- 새 Python2 + 기존 그림9/6 =17 PASS.160 PNG 바이트/픽셀/알파·원본/런타임 단일 출처·초안 비용/배율/해금·3언어 키 검사.
- 새 PNG는 격리 프로필/동일 소유 한도로 headless import 후 검사. 초기 전처리는 기존 캐시에서 .uid 재생성 경고만 출력했고 엔진 종료0, 새 기능 테스트는 stderr0. 무관한 생성 UID/기존 import 변경은 정리했다.
- 초기 실패는 미가져온 PNG, 시험용 DAY30 성/부지/해금 이력 불일치, 실제 착지/점유 및 상태 경계였으며 관련 구현/시험 준비를 수정하고 재검증했다. 실패 필터로 숨기지 않았다.
- 기존 EN 단일행 가정8건 비교는 `V131DifficultyTest` 결과로 기록. 전체 회귀·전체 플레이·GUI/캡처/Sweep/export/새 그림·효과음은 미실행.
- 추가 실행한 옛 `SkillRuntimeConnectionTest`는 과거 이름 `계단 꿰매기`와 폐기된 `upper_floor.crown_suppressed` 때문에7건 실패했다. 실제 스킬 이름 데이터와 현행 `expansion.crown_suppressed`로 시험 준비를 고쳐 같은 효과/취소 검사를 유지했으며, 재실행126 PASS·stderr0. 현재 지원 통합은 별도 `BasicSupportRecoveryTest`262 PASS(기존253+0185 특성9검사)다.

모든 씬 명령은 `python tools/run_v140_stage1.py <Scene>`이며 한 번에 소유 Godot1개만 사용했다. `tmp/v140_stage1/<Scene>/<timestamp>/`에 원문 stdout/stderr/run.json, 각 씬 `latest.json`이 있다(미추적 로컬 증거). PC 관측 최대2·각 종료 소유0.

| Scene 또는 명령 | 결과 |
|---|---|
|`V140Stage45ATest`|805 PASS, stderr0; 별도 kernel427/save46 PASS|
|`V140Stage1Test` / `V140Stage2ATest`|556 / 325 PASS|
|`V140Stage2BTest` / `V140Stage3Test` / `V140Stage4Test`|1208 / 1387 / 693 PASS|
|`V140PromotionLegacyUITest`|34 PASS, 기존 성장/승급 입력 동작|
|`V130RStep4BattleTest`|385 PASS|
|`BasicSupportRecoveryTest` / `SkillRuntimeConnectionTest`|262 / 126 PASS|
|`GrowthSupportFeedbackTest -- --growth-runtime`|80 PASS; 기본 모드9 PASS|
|`V122SaveProgressionTest`|PASS, 고의 손상 JSON 진단3개·그 밖의 stderr0|
|`V131DifficultyTest`|597 중589 PASS, 기존 EN 단일행 가정8건 동일·새 실패0·stderr0|
|`python -m unittest discover -s tools -p test_v140_promotion_link.py -v`|2 PASS|
|같은 명령의 `test_v140_promotion_batch1.py` / `test_v140_promotion_pilot2_consistency.py`|9 / 6 PASS|
|`python -m py_compile`(연결/등록/runner/새 Python 시험), `git diff --check`|PASS|

기존 Stage2B는6→38형태를 모두 순회하도록 시험 준비만 확장되어984→1208검사가 됐다. 기존 기능 검사를 줄이지 않았다. headless의 capture 함수는 무동작이며 넓은 UI Audit/해상도 Sweep을 호출하지 않았다.

## 변경 경로
- 병합: `assets/source/imagegen/v140_promotion/`, `data/v140/*.draft.json`, 승급 설계/그림 인계·제작 도구(그림 트랙 이력 전체).
- 실제 자산: `assets/sprites/monsters/v140_promotion/`, `assets/sprites/portraits/v140_promotion/`(각 .import 포함),32개 SOURCE와 `data/v140/promotion_asset_manifest.json`.
- 데이터: `data/evolution_rules.json`, `data/unit_visual_profiles.json`, `data/promotion_progression.json`.
- 코드: `scripts/combat/V140PromotionCombat.gd`, `V130RMonsterSkills.gd`; `scripts/game/ApprovedBattleController.gd`, `GameRoot.gd`; `scripts/units/ApprovedBattleUnit.gd`, `Unit.gd`, `UnitVisualProfiles.gd`; `scripts/systems/monsters/PromotionRules.gd`; `scripts/systems/SpecializationEffects.gd`; `scripts/core/LanguageSettings.gd`; `scripts/ui/MonsterWorkspaceUI.gd`, `ApprovedBattleUI.gd`, `FontReadability.gd`.
- 도구/시험: `tools/link_v140_promotion_assets.py`, `register_v140_promotions.py`, `test_v140_promotion_link.py`, `run_v140_stage1.py`; `tools/tests/V140Stage45ATest.{gd,tscn}`, `V140PromotionLegacyUITest.{gd,tscn}`, `V140Stage2BTest.gd`, `V1213U5DTest.gd`(기존 성장 입력 동작만 재사용, 넓은 UI Audit/캡처 실행 안 함), `GrowthSupportFeedbackTest.gd`(옛 결산 노드 대신 현재 실제 회복 수치 셀), `SkillRuntimeConnectionTest.gd`(현행 스킬 이름·확장 억제 필드).
- 문서: 계획·승급 설계의 사용자 확정 결정, 본 QA, `docs/handoff/V140_STAGE45A_PROMOTION_LINK_2026-11-11.md`, `CURRENT.md`.
