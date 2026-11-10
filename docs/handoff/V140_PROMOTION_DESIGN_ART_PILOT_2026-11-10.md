# 1.4.0 승급 설계·그림 파일럿 / 0183

**STATUS: success. 사용자 확인 대기.** 16종 32형태 설계와 모리·벙벙 4형태의 source 전용 파일럿을 완성했다. 최종 48줄·224프레임과 초상12장이 오프라인 QA를 통과했다. 게임 연결·출시 승인이 아니다.

## 1. 메타데이터

- 작성일: 2026-11-10 KST
- 목표 버전: 1.4.0 / WORKSTREAM_ID: V140_PROMOTION_DESIGN_ART_PILOT_0183
- 작업 브랜치: `codex/v140-art`
- 작업트리: `C:/Users/blueh/Desktop/진행중인프로젝트/codex/마왕성/worktrees/v140-art`만 사용
- 기준 브랜치 및 SHA: 시작 `codex/v140-art`, `dcaacb131bdcebb3502b7b8b69533174fb7263e9`
- 마지막 산출물·검증 커밋 SHA: `f9be003c1d3bd809a808f283dbb529098b064d83`. 이후에는 본 docs/handoff 문서만 커밋한다. 종료 문서 커밋 SHA는 `git log -1`과 최종 대화 보고로 확인한다.
- 로컬 커밋: `46b4c574` Add v1.4 promotion drafts and four-form art pilot / `f9be003c` Preserve exact promotion prompts and normalize text whitespace
- main/origin/main: 둘 다 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67` 유지. 원격 서버 최신성은 조회하지 않아 미확정.
- v1.2.5: `f757ffa9f9e962158f2123856c8568a3163ecb6c`, 이동 없음
- 원격 푸시·fetch·PR·태그·main 변경: 없음

## 2. 이번 세션 목표

0183 사용자 요청에 따라 설계 문서·초안 데이터·그림 생성·조립·QA를 완료한다. 1.4.0 계획 A7/7절, main 정책·CURRENT, FUTURE_SPRITE_REDRAW_PLAN 1/4장, 지정 0147 인계4개와 성장 행동 원칙을 읽었다. 기존 자료의 바이블 승인 단계보다 이번 사용자 지시의 파일럿 전체 제작 범위를 우선했다.

범위 제외: Godot 실행, 런타임 assets(source 제외)·scripts·scenes·기존 data/*.json 변경, 다른 v140 작업트리, 코드 트랙0182b, 나머지28형태 그림, 게임 연결, push·태그·main. CURRENT.md는 사용자 지시대로 수정하지 않는다.

## 3. 완료한 작업

- 설계: 16종×2분기32형태. 상단 전체표, 한국어/영어/중국어 간체 이름, 행동·역할·기존 AI 재사용/최소 확장, 기존 스킬 하나 강화, 비용·해금·외형 지시문 작성.
- 초안 데이터: 모든 수치는 초안. 능력치 최대2개/1.04~1.20, 비용100~140G/40~100M/20악명, Lv3, 종당 최대1분기 유대25, max(12, 명목 합류+4). 실제 합류일 적용은 후속 코드 작업이다.
- AI: 문자열만 붙이면 되는 것으로 과장하지 않았다. 같은 방 호위 이동·일부 스킬 우선 표적에는 최소 규칙이 필요해27개 분기를 신규 AI 필요로 표시했다. 선택·이동의 기존 기본 AI/ally_guard/wounded_hunter/thief_hunter를 재사용하는 설계이며 이번에는 구현하지 않았다.
- 로로: 귀환 엄호/다음 방어 정보 지원을 구분. 지원 전용 기간에는 전투 시트가 필요하지 않다고 판단했고 복귀 계획·후속 제작 우선순위를 헤드 결정으로 남겼다.
- 그림: 모리 왕진 등불/쉼터 갓, 벙벙 줄서기 판자/등받이 방패. 바이블4장, 양방향 시트8장, 초상12장, 4개 SOURCE.md, 초안 프로필, 원본·프롬프트·QA·비교 화면5장.
- 스토리·밸런스·저장/호환성·런타임 UI: 변경 없음. source 전용 문서/데이터/자산과 보조 도구만 변경.

## 4. 변경 파일

| 경로 | 목적 | 상태 |
|---|---|---|
| docs/design/v140/V140_PROMOTION_DESIGN.md | 32형태 설계·행동·로로 판단 | 초안 완료 |
| data/v140/evolution_rules_new.draft.json | 런타임 미연결32형태 | 초안 완료 |
| data/v140/unit_visual_profiles_new.draft.json | 4형태/8방향 시트·초상 프로필 | enabled=false / runtime_connection=false |
| assets/source/imagegen/v140_promotion/ | 원본84개·파생83개·출처4개·모든 QA·원문 프롬프트 | 완료 |
| tools/run_v140_promotion_pilot.py | 0147 재사용 조립·참조/가이드·프로필·검토판 | 완료 |
| tools/verify_v140_promotion_pilot.py | 범위·32형태·원본해시·출처·선택 시트 검증 | 완료 |
| tools/write_imagegen_source.py | source_only 출처 기록 지원, 정책 통과와 구분 | 완료 |
| tools/tests/test_sprite_visual_tools.py | source-only가 런타임 소유권을 주장하지 않는 회귀 검사 | 완료 |
| 본 인계 | 종료 기록·다음 승인 경계 | 완료 |

## 5. 그래픽 및 오디오 자산

- GPT 내부 이미지 생성만 사용. Generation model: GPT internal image generation / Generated date: 2026-11-10 / Target version: 1.4.0.
- 실제 생성84회: 바이블4 + 애니 후보68 + 초상12. 사용자 한도 약190회 이내. 같은 줄 최대3후보(초기+재생성2회), 재생성3회 상한 이내.
- 최종 선택: 바이블4 + 애니48줄·224프레임 + 초상12. 미채택20개(기계6 + 방향 시각14)를 보존했다.
- 원본: `assets/source/imagegen/v140_promotion/<형태id>/`, 조립 결과: 각 `assembled/`에만 보관.
- SOURCE.md4개가 PNG167개를 실제 경로로 각각 정확히1회 소유한다. 원본84개 SHA와 실제 알파를 전수 기록했다. 불투명 후보는 미채택하며 로컬 제거로 고치지 않았다.
- 0147 연결 알파 몸체 분리·픽셀 단일 소유, 줄 공통 배율·Lanczos, 칸256/발232 정렬. 알파1~8→0만 정리하고 RGB 재채색·형태 보정·로컬 배경 제거·외부/유료 API 전환 없음.
- SMALL152/LARGE184는 실제 최종 0147 프로필 기준. 초기 계획의 LARGE208 대신 활성 기본형과 같은184를 썼다. 표시높이 초안은 기존 모리134.4/벙벙154.56 유지.
- idle4/move6/attack6/skill6/hit2/death4, SE/NE. 공격 F3(인덱스2), 예비2/타격1/후딜3, [.08,.08,.06,.06,.06,.08].
- NE의 앞면 노출/방향 모호 후보14줄을 시각 미채택하고 바이블의 NE 그림을 정확히 크롭한 참조로 재생성했다. 최종 두 NE 판은 뒷면 방향을 재확인했다.
- 프롬프트 끝 공백20파일은 텍스트만 정리했다. 실제84개 호출 원문은 형태별 exact-prompt-text.json으로 보존했으며 tmp 원래 job의 prompt와84/84 일치했다. 첫 커밋 뒤 발견 내용을 수정 커밋으로 바로잡았다. 이미지 바이트 변경 없음.
- 직접 이미지 열람: 총15장, 모두 최대960px. 기본 참조2/기존 승급 초상1/바이블 묶음1/가이드1 + 비교5 + 초기NE2 + 초상묶음1 + 최종NE2. 이후 추가 열람 없음.
- 오디오 변경 없음. Godot·실제 게임 렌더·공격 접촉 시각 검증은 NOT_RUN.

### 사용자 비교 화면5장 — tmp, 커밋하지 않음

- [모리 기본/A/B](../../tmp/v140_promotion/pilot/spore_healer-branches.png)
- [벙벙 기본/A/B](../../tmp/v140_promotion/pilot/bridge_troll-branches.png)
- [모리 SE 전체 줄](../../tmp/v140_promotion/pilot/spore_healer-SE-animations.png)
- [벙벙 SE 전체 줄](../../tmp/v140_promotion/pilot/bridge_troll-SE-animations.png)
- [50% 축소 비교](../../tmp/v140_promotion/pilot/half-size-comparison.png)

[검토 안내](../../tmp/v140_promotion/pilot/REVIEW.md). 축소 비교는 256→128px 오프라인 모사이고 실제 전투 캡처가 아니다. tmp/.gdignore와 assets/source/.gdignore를 확인했다.

## 6. 테스트 및 검수

| 형태 | SE/NE 통과 줄 | 프레임 | 최대 팔레트 거리(≤75) | 발/경계/저알파 외곽잡음 |
|---|---:|---:|---:|---|
| 왕진 등불 모리 | 6/6 | 56 | 30.541 | 0/0/0 |
| 쉼터 갓 모리 | 6/6 | 56 | 34.179 | 0/0/0 |
| 줄서기 판자 벙벙 | 6/6 | 56 | 37.994 | 0/0/0 |
| 등받이 방패 벙벙 | 6/6 | 56 | 37.108 | 0/0/0 |

높이 편차 idle/move≤4%, attack≤12%, 발 오차≤3px, 경계0, 저알파 외곽잡음0을 모두 만족한다. skill/hit/death의 의도된 높이 변화는 보고하며 높이 고정을 강요하지 않는다. 알파 경계 접촉0은 이미 잘린 바깥 픽셀을 복원했다는 뜻이 아니다.

| 검수 | 결과 | 근거 |
|---|---|---|
| sprite_sheet_qa.inspect + 0147 연결성분 조립 | 최종48줄/224프레임 PASS | 각 원본 -qa.json, assembled/SE·NE-qa.json, qa-summary.json |
| python tools/verify_v140_promotion_pilot.py | PASS | verification.json:32형태/84원본해시/167이미지 단일 소유/초상12/비교5/금지경로0 |
| python -m unittest tools.tests.test_sprite_visual_tools tools.tests.test_redraw_pilot_assembly | 13 PASS | 최초 cp949 reader 경고 뒤 PYTHONUTF8=1로 재실행13 PASS·경고 없이 완료 |
| python tools/run_v140_promotion_pilot.py prepare/finish | PASS | 참조 재현·시트8·프로필·출처·검토판 |
| 원문 프롬프트/시각 기록 별도 대조 | 84/84 PASS,15/15장 상한 준수 | exact-prompt-text.json / visual-review.json |
| git diff --cached --check 및 git diff --check 시작SHA | 수정 후 PASS | 공백20파일 원문 보존·정리 후 통과 |
| 전체 저장소 정책 | source-only 미지원, PASS 주장 안 함 | 현 검사기는 v접두사와 실제 runtime 경로를 요구함 |
| Godot·빌드·실제 전투·실제 UI | NOT_RUN / 사용자 금지 | 실행0 |
| 전체 회귀·전체 플레이·별도 전체 검수 | NOT_REQUESTED | 미실행 |

읽기 전용 에이전트1개는 데이터·기존 AI 조사와 이 설계32형태의 표적 대조에만 사용했다. 전체 검수 에이전트가 아니며 구현 writer는1명이다.

### 정책 CI용 최종 승인 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: f9be003c1d3bd809a808f283dbb529098b064d83
- Review range: dcaacb131bdcebb3502b7b8b69533174fb7263e9..f9be003c1d3bd809a808f283dbb529098b064d83
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

이 판정은 0183 설계·보관·오프라인 선택 자산 QA의 표적 결과다. 저장소 정책·사용자 취향·실제 게임 연결·전체 캠페인 PASS로 확대하지 않는다.

## 7. 미해결 항목과 위험

- 최종 선택 후보 미달 목록: 없음. 과거 미채택20개는 qa-summary/visual-review에 보존했다.
- 사용자 파일럿 취향·확인 대기. 나머지28형태 생성 없음.
- 설계 수치·27개 최소 AI 확장·스킬 매개변수 연결·실제 합류일 해금·팀 승급 상한은 후속 코드 트랙이다.
- source_only는 Runtime image path: N/A와 Target version: 1.4.0을 사실대로 기록한다. 현행 정책은 이를 지원하지 않아 PR/병합 가능으로 보고하지 않는다. 정책 파일·허위 런타임 소유권은 변경/추가하지 않았다.
- 실제 엔진의 방향 flip·표시크기·애니 속도·F3 피해 접촉·성능·밸런스는 미검증이다. 프로필은 비활성 초안이며 그대로 게임에 병합하면 안 된다.

## 8. 다음 작업 순서

1. **사용자 확인 대기**: 비교5장으로 정체성·분기 구별·채도·상대크기를 확인한다.
2. 확인 후 헤드가 남은28형태 제작을 별도 투입한다. 로로의 방어전 복귀/시트 필요 여부와 우선순위를 먼저 결정한다.
3. 코드 트랙에서 data/v140 초안의 AI·스킬·실제 해금을 구현하고 승인된 그림을 정식 런타임 경로로 복사·프로필 매핑한다. 이번 작업은 연결하지 않는다.

## 9. 작업 트리 상태

- 시작 clean, 검증 산출물 커밋 후 clean 확인.
- 미커밋 기존 파일: 없음. 다른 작업/작업트리 변경을 가져오지 않았다.
- 종료 시 본 인계만 추가 영어 로컬 커밋. 최종 대화에 해당 커밋 SHA와 clean 상태를 보고한다.
- tmp 비교/가이드/job/로그는 ignore 상태로 로컬 보관하고 커밋하지 않는다.
- 사용자 저장·APPDATA·다른 v140 작업트리·main·원격·태그 변경 없음.

## 10. 종료 체크리스트

- [x] 32형태 설계·초안 JSON
- [x] 4형태 바이블·양방향 시트·초상·SOURCE·QA
- [x] 비교 화면5장·15장/960px 열람 상한
- [x] 관련 직접 검사·금지 경로 무변경
- [x] 전체 검수 NOT_REQUESTED·Godot NOT_RUN
- [x] 최종 산출물 SHA·표적 결과 기록
- [x] CURRENT.md 미수정 사용자 지시 준수
- [x] 영어 로컬 커밋·push/태그/main 없음
- [ ] 사용자 파일럿 확인 / 나머지28형태 투입
