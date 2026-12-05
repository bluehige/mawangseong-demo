# 0189a / 1.4.0 승급 연결 앞 절반 — TARGETED_PASS

## 1. 메타데이터
- 작성2026-11-11 / WORKSTREAM_ID0189a / `codex/v140`, `worktrees/v140`.
- 기준 `d2b08e792804e6208de952e58e6a07ed488fd6ba`(0188). 마지막 구현·검사·QA `06153fdb6aa262ff0d812e9f5a9ff01fa1f1b6c0`; 이후 변경은 인계/CURRENT뿐.
- main9201b526·origin/main d0e9436f 승인된 차이 보존·원격 최신성 미조회. 영어 로컬 커밋만, fetch/push/태그/main 수정·병합/rebase/배포 없음.

## 2. 완료 내용
- 선행0188 clean/log·Stage4 693 PASS 후 진행. 그림 `d481eafc`를 로컬 merge commit `3bf71119`로 병합(충돌0), 직후 Stage1~4 전부 PASS.
- 채택32형태의 시트64·초상96, 실제 프로필/승급 데이터/3언어(ko/en/zh_CN)·조건·비용·선택·1.5초 스킵 연출·대사 초상을 연결. 초안 능력치/비용/해금일 유지.
- 팀 한도 데이터: DAY1~11 잠금 →12~15 2 →16~19 4 →20~23 6 →24 이후 무제한. DAY29 구멍 제거, UI 다음 확대일도 같은 데이터.
- 1회차11종22행동을 종별 영어 커밋으로 구현. 기존 스킬에서 확장, 실제 상태/피해/이동 증거22개·보스 예외 검증. [22형태 등급·검사표/scale/가정/변경 경로](../qa/V140_STAGE45A_PROMOTION_LINK_2026-11-11.md).
- 계약 모리·돌콩·두둠·루미·미미10형태는 선택·연출·능력치/기본 스킬 강화만, `pending_0189b`. 새 행동은0189b 범위.

## 3. 파일·데이터·저장
- `evolution_rules.json`38형태(기존6+신규32), `unit_visual_profiles.json`, `promotion_progression.json`, `promotion_asset_manifest.json`; 전투 `V140PromotionCombat.gd`와 기존 controller/unit/UI 연결.
- 전체 경로·명령은 위 QA. 연결/등록 Python 도구와 직접 Godot/Python 시험 추가, 기존 시험의 현재 화면/날짜/억제 필드 준비를 갱신.
- 저장에는 기존 `promotion_id`만 형태로 저장, 능력치는 재계산. 전투 상태는 저장하지 않음. 기존 `defense_enabled`, `growth_activity_ids`, 선택적 원정 결과 딕셔너리 재사용.
- 실제 합류일이 있으면 `max(12, joined_day+4)`, 없는 옛 저장만 초안 명목 합류일 사용. 32형태 양 분기·6형식/원본v5·v6 이어하기 PASS.

## 4. 그림·오디오
- 새 생성/재채색/형태 보정0. 채택160 PNG 바이트·픽셀·알파 동일,167,927,719bytes. 이미 최적화된 원본이라 추가 압축 이득0; SOURCE32개에 런타임5경로씩 단일 연결.
- 런타임 `assets/sprites/{monsters,portraits}/v140_promotion/`; 원본 `assets/source/imagegen/v140_promotion/{pilot2,batch1,batch2}/` 보존. 미채택 옛 draft 사용0.
- scale 초안 유지: 모리1.20/벙벙1.15/돌콩·텅텅1.18/그 외1.23. 활성 기본 가시 높이에만 곱함(161.28~190.11), 기존6승급134.4와 비교표 QA. 기존 효과음 재사용, GUI 취향 확인은 미실행.

## 5. 검증
- `python tools/run_v140_stage1.py <Scene>` 직렬·headless·격리 APPDATA. 직접805 PASS(별도 kernel427/save46); 최종 Stage1 556/2A325/2B1208/3 1387/4 693 PASS·stderr0.
- 기존 승인 전투385·지원 통합262·지원 연결126·성장 지원80(기본9)·성장/승급 기존 입력34·저장 진행 PASS. 기존 Stage2B6→38형태 순회로984→1208, 검사 축소0.
- 난이도597 중589 PASS/기존 EN 단일행 가정8건 동일·새 실패0. Python2+9+6=17 PASS, py_compile·git diff --check PASS.
- 새 PNG headless import는 엔진 종료0/기존 UID 재생성 경고를 기록했고 무관한 생성 메타데이터는 정리. 이후 기능 시험 진단0; 실패 필터 추가0. 원문 증거 `tmp/v140_stage1/`(미추적).
- PC Godot 관측 최대2·소유1·각 종료0. GUI/캡처/Sweep/export/새 효과음 없음. 전체 회귀/전체 플레이/별도 종합 검수 NOT_REQUESTED; 읽기 전용 에이전트는 설계/기존 코드 조사만.

## 6. 정책·미해결·다음
- Review task ID: NOT_REQUESTED
- Reviewed SHA: 06153fdb6aa262ff0d812e9f5a9ff01fa1f1b6c0
- Review range: 29990e4cec982e14584637c311e718d63e0ce540..06153fdb6aa262ff0d812e9f5a9ff01fa1f1b6c0
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS
- 0189a 미완료 없음. 인계 커밋 뒤 clean·소유 Godot0 확인. 그림 작업트리 수정0, 허용된 그림 브랜치 로컬 병합만 수행.
- 로로 동료 기존 원정EXP 기준이 없어 데이터60×추가15%=9만 지급(기본60 일괄 지급 아님), 난이도 성장 배율·결산1회 제한. 실제 원정은 전원 생환 구조. 자세한 최소 경계 QA.
- 다음0189b: 계약5종10행동 구현·4.5 마감 →5단계 난이도 실측. 32형태 모두1.4.0이며1.4.1 분할 없음. D3~D6/수치 맞추기/새 그림은 이번 범위 밖.

## 7. 나중에 화면으로 확인할 순서
1. DAY12 이후 Lv3·2장/유대 분기 조건을 맞춘 몬스터 관리에서 두 승급 이름·설명·비용·팀 남은 수를 본다.
2. 승급을 골라 기존→새 초상의1.5초 연출과 스킵을 보고, 대사/승리·부상 초상과 전투 SE/NE를 확인한다.
3. 11종 분기별 QA 행동 표를 따라 전투한다(로로A는 성공 원정 결산, 파파B는 아군 선택 후 입구 클릭).
4. DAY16/20/24/29 팀 한도와 늦게 합류한 종의 실제 합류+4일 조건을 확인한다.
5. 저장·재로드 후 형태가 유지되는지 본다. 계약10형태의 새 행동은0189b 완료 뒤 확인한다.
