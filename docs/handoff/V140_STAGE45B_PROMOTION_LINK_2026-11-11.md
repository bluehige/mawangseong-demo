# 0189b / 1.4.0 승급 연결 뒤 절반·4.5단계 마감 — TARGETED_PASS

## 1. 메타데이터·범위
- 작성2026-11-11 / WORKSTREAM_ID0189b / `codex/v140`, `worktrees/v140`.
- 기준 `2f45a6217ad529225876799356b035d6d07557ac`(0189a clean). 마지막 구현·검사·QA `83f3b754e2eccb04bea2c5dcd9c68b9ca6524d00`; 이후는 인계/CURRENT뿐.
- main9201b526·origin/main d0e9436f 승인된 차이 유지·원격 최신성 미조회. 영어 로컬 커밋만, fetch/push/태그/main 수정·merge/rebase/배포0.
- 계약5종10행동·全32형태 검증·짧은 전투 비교 완료. 0189a 미완료1회차 종0. D3~D6/수치 조정/새 그림·소리/전체 회귀·플레이 제외.

## 2. 완료·파일·저장
- 모리 구조 이동/고정 정화, 돌콩 우회 가능한 성벽/실제 굴림1타, 두둠 공유4박/대체 충격파, 루미 단일 저격/팀 별 표식, 미미 확장 유인/일반 적 일시 격리를 종별5커밋으로 구현.
- native 준비·재검증·마나·효과·CD·특화 경로 유지. 보스 강제 행동/단계 취소0, 고정/비행/문 앞 우회·소유자 사망·지연 투사체·큰 delta 경계 검사.
- 신규32 모두 implemented(나14/다18), `pending_0189b`0. 16종 양 분기의 선택·그림·이름·연출·실제 행동을 전수 검사. 기본6까지 총38선택/비용/스킵 검사.
- [32형태 완료표·10형태 최소 규칙·전체 변경 경로·명령·가정](../qa/V140_STAGE45B_PROMOTION_LINK_2026-11-11.md). 주 변경은 계약 combat helper/controller/unit·특화·등록 도구·직접 시험/전투 probe.
- 초안 능력치/비용/해금·기존 그림160개/프로필/scale/SOURCE/효과음 변경0. 기존 승급 연출과 스킬 효과 재사용, 새 생성/GUI 렌더 확인0.
- 저장 필드 추가0, 기존 promotion_id만 저장. 성벽/굴림/박자/표식/격리는 전투 한정. 신규32 재로드·구6형식·원본v5/v6 이어하기 PASS, 옛 저장에 승급 임의 부여0.

## 3. 검증
- 모두 `python tools/run_v140_stage1.py <Scene>` 직렬·격리 APPDATA·headless. `V140Stage45BTest`938 / `V140Stage45ATest`805 PASS·전수32 실제 행동 증거.
- `V140Stage1Test`556 / `V140Stage2ATest`325 / `V140Stage2BTest`1208 / `V140Stage3Test`1387 / `V140Stage4Test`693 PASS.
- `BasicSupportRecoveryTest`262 / `SkillRuntimeConnectionTest`126 / `V130RStep4BattleTest`385 / `V140PromotionLegacyUITest`34 / `GrowthSupportFeedbackTest -- --growth-runtime`80 / `V122SaveProgressionTest` PASS.
- 저장 진행의 고의 손상 JSON 진단3개는 기존 예상 출력. 그 외 stderr0. 난이도597 중589 PASS/기존 EN 단일행·가로 넘침 가정8건 동일·새 실패0, 필터 추가0.
- Python 그림/데이터 파일별2+9+6=17 PASS·py_compile·등록 재실행 바이트 동일·git diff --check PASS. 기존 도구의 단일 프로세스 import 간섭은 QA에 기록, 파일별 명령으로 검증.
- PC Godot 관측 최대3·소유1·각 종료0. 타 프로젝트 조작0, GUI/캡처/Sweep/export0. 원문 증거 `tmp/v140_stage1/`(미추적).
- 전체 회귀/전체 플레이/별도 종합 검수 NOT_REQUESTED. 읽기 전용 에이전트는 설계/기준선 조사만, 구현 writer1명.

## 4. DAY12~20 비교·남은 관찰
- 기록 진입 상태·실제 웨이브를 복원한 독립3날짜 off/on6전6승(off27/on36검사 PASS). 같은 지갑·배치·시드, 신규 승급만1/3/5마리 추가(기본 포함2/4/6).
- DAY12 왕좌1200·344.75→344.75초 / DAY16 1390·73.40→74.55초 / DAY20 1351·129.45→130.25초. 왕좌 변화0, 시간0/+1.15/+0.80초.
- 1.3.3 원기록 참고 시간111.00/75.80/146.55초. 전체 RNG/진행 플래그가 없어 완전 재현 아님; 승급 영향은 현재 off/on만 비교. 구매 비용 미차감 효과 비교, 비용은 별도 시험.
- 필수 미완료0. DAY12 원기록 대비 지연은 승급 off에서도 동일하므로5단계 원인 분리 관찰 항목. 자연 계약 영입/전체 캠페인/GUI 취향 검수는 미실행.
- 돌콩 굴림 속도 초안이 없어 기존 move_speed 사용. 길 점유1칸/몸 폭 최대1.5칸·연결 보존. 다음5단계 D3~D6·3난이도 실측/수치 조정,32형태 모두1.4.0 유지.

## 5. 정책·작업트리
- Review task ID: NOT_REQUESTED
- Reviewed SHA: 83f3b754e2eccb04bea2c5dcd9c68b9ca6524d00
- Review range: 29990e4cec982e14584637c311e718d63e0ce540..83f3b754e2eccb04bea2c5dcd9c68b9ca6524d00
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS
- 인계 커밋 뒤 clean·소유 Godot0 확인. 미의도 변경/스태시/새 작업공간0, 빌드 산출물 커밋0·원격 푸시0. 최종 인계 커밋 SHA는 git log로 확인.

## 6. 나중에 화면으로 확인할 순서
1. 계약5종의 실제 합류+4일·Lv3·분기 조건을 맞추고 관리에서 두 승급 이름/설명/그림을 본다.
2. 각 분기를 선택해 이전→새 모습 연출과 스킵을 보고 저장·재로드 후 형태를 확인한다.
3. 모리 구조/정화·돌콩 성벽/굴림·두둠 박자/충격파를 QA 최소 규칙과 비교한다.
4. 루미 저격/팀 표식·미미 확장 유인/깜짝 격리·배출을 보고 보스 예외도 확인한다.
5. 나머지11종 양 분기와 DAY12/16/20/24 팀 한도는0189a 표를 함께 따라 확인한다.
