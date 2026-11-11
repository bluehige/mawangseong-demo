# 1.4.0 승급 설계·그림 파일럿 / 0183

**최신 상태: 0183f 2묶음 success / 사용자 확인 대기.** 계약4종8형태의 바이블8·SE/NE 시트16(448프레임)·초상24와 QA/일관성 검사를 완료했다. pilot2 4+batch1 20+batch2 8로 **승급32형태 전체128px 보기2장**도 만들었다. 최신 집계·비교 안내는15절, 이전1묶음은14절, 모리·벙벙 파일럿은13절에 보존했다. 0183 미채택/0183b3단계 미선택 그림의 재사용 금지는 유지한다. 아래1~14절은 각 작업 당시의 역사 기록이며 게임 연결·출시 승인은 아니다.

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

## 11. 0183b — 미채택 후 과감한 승급 시안 재제작

**STATUS: success / 사용자 시안 선택 대기.** 이번 작업은 SE 전신 콘셉트8장만 제작했다. 전체 애니메이션과 새 초상·게임 연결은 하지 않았다.

### 메타데이터와 사용자 결정

- 작업일: 2026-11-10 KST / 목표 버전1.4.0 / WORKSTREAM_ID: V140_PROMOTION_CONCEPT2_0183B
- 브랜치/작업트리: codex/v140-art / worktrees/v140-art만 사용
- 시작 SHA: 63d33861b8b536284c19e3e98b3aeb03eaf4159d
- 최종 산출물·검증 SHA: f18e35d9ae941c535f72f523dc4e7db3e7e4b104
- 산출물 커밋: Replace conservative promotion art with dramatic concept variants
- 이후에는 본 인계만 영어 로컬 커밋한다. 종료 문서의 실제 SHA는 git log -1과 최종 대화 보고로 확인한다.
- main/origin/main은 시작 시 모두 d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67. 원격 조회·fetch 없이 서버 최신성은 미확정이다.
- 사용자 미채택 사유: “이게 무슨 승급이야 좀 드라마틱하게 변해야지” — 0183 지시의 실루엣1~2개·원래 모습 대부분 유지라는 제한이 보수적이었다.
- 그 제한을 폐기하고 기존 게임의 승급6종과 같거나 그 이상의 변화 폭을 새 기준으로 삼았다. 기본형은 대표 모티프·주조색·얼굴형2~3개만 정체성 앵커로 사용한다.
- 사용자 제안의4방향을 유지했다. 3단계에서 약제탑·이중 성소 지붕·성탑 견갑·후방 석조 아치 등을 더 키웠고 방향 자체의 변경은 없다.

### 새 외형 기준과 문서·데이터

설계 문서 맨 위에 외형 기준7개를 기록했다. 머리·의상·도구·등/어깨·마법 소품 중4개 이상, 한 단계 큰 점유, 상위 재질과 발광, 성장한 태도, 정체성2~3개, 분기별 보조색/실루엣 축 구분, 귀엽고 따뜻한0147 화풍·채도·횃불 광원을 적용한다.

- 모리·벙벙4형태의 외형 지시문을 새 방향으로 교체했다.
- 나머지28형태는 “기준 미달 — 다음 작업에서 재작성” 표시만 했다. 지금 다시 설계하거나 그리지 않았다.
- 기존32형태의 행동·스킬·비용·성장 수치는 그대로다. 변경 전 JSON과 외형/상태 필드를 제외한 값32/32 일치를 확인했다.
- 기존 프로필은 rejected/reuse_allowed=false/enabled=false로 표시했다. 새 concept_candidates8개는 비활성이며 사용자 선택 대기다.
- scale 초안: 모리2단계1.20/3단계1.30, 벙벙2단계1.15/3단계1.22. 256칸·발232를 유지하는 표시용 초안이고 실제 엔진 scale 검증은 아니다.
- 2·3단계는 변화 강도 선택지이며 게임의 2차/3차 승급을 뜻하지 않는다.

### 시안 목록

모든 아래 경로는 assets/source/imagegen/v140_promotion/concept2 기준이며, 각 폴더에 원본·정확한 프롬프트·알파/배치 QA·SOURCE.md·assembled 컬러 시안이 있다.

| 형태 | 2단계 폴더 | 3단계 폴더 | 방향 |
|---|---|---|---|
| 모리 A | spore_healer_rescue_lantern_tier2 | spore_healer_rescue_lantern_tier3 | 흰색·금색 야간 구조대장 |
| 모리 B | spore_healer_shelter_cap_tier2 | spore_healer_shelter_cap_tier3 | 청록·연두 발광 버섯 성소 |
| 벙벙 A | bridge_troll_queue_plank_tier2 | bridge_troll_queue_plank_tier3 | 쇠·주황 발광 관문지기 |
| 벙벙 B | bridge_troll_shelter_plank_tier2 | bridge_troll_shelter_plank_tier3 | 붉은 망토·푸른 수정 수호 석상 |

### 실제 생성·알파·조립

- GPT internal image generation만 총9회: 시안8 + 모리 A 3단계 재생성1. 외부 생성기·유료 API·CLI 전환 없음.
- 모든 호출 transparent_background=true. 선택8개 모두 실제 RGBA 알파 min0/max255다. 생성 원본9개 SHA가 복사 후 동일함을 검증했다.
- 모리 A 3단계 첫 후보는 원본 가장자리 효과 접촉으로 미채택했다. 알파 자체는 있었지만 잘린 바깥 픽셀을 복원한 것으로 주장하지 않았다. 두 번째 후보가 통과했고 첫 후보도 보존했다.
- 원본9개 + 파생 셀8개 = PNG17개를8개 SOURCE.md에서 각각 정확히1회 연결했다. exact-prompts.json은 실제9호출의 job 프롬프트와 일치했다.
- 후처리는 균등 Lanczos 축소·배치·알파1~8 정리만 했다. 벙벙 B 3단계는 축소 후 생긴 접지점1px 차이를 위로1px 배치해 맞추고 기록했다.
- 선택8개 전부 최종 발232·셀 경계0. 기본형 대비 불투명 면적은1.26~2.01배다. 검은 실루엣 비교는 검토판에만 표시하며 원본·컬러 셀에는 검게 칠하지 않았다.
- 원본 재채색·형태 보정 필터·로컬 배경 제거 없음. 이번 콘셉트의 떠다니는 포자·수정·발광은 의도한 요소이며 과거 애니메이션의 단일 연결성 규칙을 강요하지 않았다.
- Runtime image path: N/A. 현 정책의 source-only 미지원은 그대로이며 정책 PASS로 보고하지 않는다.

### 비교 화면3장과 시각 확인

- [모리 기본형/0183 미채택/새 A·B 2·3단계](../../tmp/v140_promotion/concept2/spore_healer-concept-comparison.png)
- [벙벙 기본형/0183 미채택/새 A·B 2·3단계](../../tmp/v140_promotion/concept2/bridge_troll-concept-comparison.png)
- [기존 승급6종 기본형→승급 기준선](../../tmp/v140_promotion/concept2/existing-six-before-after.png)
- [선택 안내](../../tmp/v140_promotion/concept2/REVIEW.md)

종별 비교판은 기본형 | 0183 미채택 A | 0183 미채택 B | A2 | A3 | B2 | B3 순서다. 아래에 같은 순서의128px 셀과 검은 실루엣을 뒀다. 기존 승급 기준선은 실제 기존 시트의 첫 칸을 크롭·균등 배치했으며 새로 그리지 않았다. 원본 초상 아틀라스와6개 전투 시트도 먼저 열어 확인했다.

직접 이미지 열람은0183b에서 총12장, 모두 최대960px다. 참고5장 + 2단계 묶음2장 + 3단계 묶음2장 + 최종 비교3장. 기본형과의 실루엣 차이, 상위 재질·발광·표정, 2→3단계 변화 증가와 분기 구별을 확인했다. 사용자 취향 판단은 대기다.

### 변경 파일과 검증

| 경로/검사 | 결과 |
|---|---|
| docs/design/v140/V140_PROMOTION_DESIGN.md | 새 외형 기준·4지시 교체·28개 재작성 표시 |
| data/v140/evolution_rules_new.draft.json | 외형·상태만 갱신, 행동/밸런스32/32 동일 |
| data/v140/unit_visual_profiles_new.draft.json | 기존 자산 재사용 금지·새 scale/후보8개 비활성 |
| assets/source/imagegen/v140_promotion/README.md 및 기존4개 SOURCE.md | 사용자 미채택·재사용 금지 표시 |
| assets/source/imagegen/v140_promotion/concept2/ | 시안·출처8개·호출9개·선택/QA/시각 기록 |
| tools/run_v140_promotion_concept2.py | 콘셉트 준비·배치·비교·출처·범위 검증 |
| python tools/run_v140_promotion_concept2.py prepare/review/finish | 실행 PASS |
| python tools/run_v140_promotion_concept2.py verify | 8시안/9원본/17이미지 단일 출처/비활성 프로필/범위 PASS |
| Git 차이·스테이징 공백 검사 | PASS. 기존0183 PNG 변경·삭제0, 금지 경로 변경0 |
| Godot·실제 UI·빌드·전체 애니메이션·새 초상 | NOT_RUN / 요청 범위 밖 또는 금지 |
| 전체 회귀·전체 플레이·별도 검수 에이전트 | NOT_REQUESTED |

이번 작업에는 하위 에이전트를 사용하지 않았다. 검증은 콘셉트 파일·문서·금지 경로에 한정한다. 기존0183 기술 QA 재실행이나 게임 연결 검수는 하지 않았다.

- Review task ID: NOT_REQUESTED
- Reviewed SHA: f18e35d9ae941c535f72f523dc4e7db3e7e4b104
- Review range: 63d33861b8b536284c19e3e98b3aeb03eaf4159d..f18e35d9ae941c535f72f523dc4e7db3e7e4b104
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

### 보존·종료·다음 작업

기존0183 PNG167개는 변경/삭제0이며 역사적 바이블·시트·초상을 보존했다. 원래 README의 깨진 한글 상태는 이번 요청의 미채택 설명으로 UTF-8 재작성했다. 옛 파일럿 도구로 미채택 자산을 다시 등록해서는 안 된다.

시작 clean, 산출물 커밋 후 clean 확인. tmp 비교판·참조·job은 ignore 상태이고 tmp/.gdignore를 확인했다. 다른 v140 작업트리·런타임 assets·scripts·scenes·기존 루트 data/*.json·CURRENT.md 변경 없음. push·PR·태그·main 변경 없음. 종료 인계만 영어 로컬 커밋한다.

**NEXT: 사용자 시안 선택 대기.** 각 분기에서2단계 또는3단계의 변화 강도를 고른 뒤 다음 작업에서 애니메이션을 제작한다. 남은28형태 외형은 새 기준으로 다시 작성해야 하며 이번에 선행 생성하지 않는다.

## 12. 0183c — 나머지14종28형태 재설계·2단계 콘셉트

**STATUS: success / NEXT: 사용자 시안 확인 대기.** 강도는2단계(과감)로 선택 완료이며 이번 개별28형태의 외형/행동은 사용자 확인 대기다. 애니메이션·초상·게임 연결은 진행하지 않았다.

### 12.1 메타데이터·이번 목표

- 작업일:2026-11-10~11 KST / 사용자 결정일2026-11-10 / 목표 버전1.4.0
- WORKSTREAM_ID: V140_PROMOTION_CONCEPT3_0183C
- 브랜치/작업트리: `codex/v140-art` / `worktrees/v140-art`만 사용
- 시작 SHA: `fd9b7ec4f264f25e82798c5ea95eb1bf8977e662`
- 마지막 산출물·표적 검증 SHA: `a79214bcfa8f2af38700b08bfbfb3fe2820149c4`
- 산출물 커밋: `a79214bc` Redesign remaining monster promotions and add bold concept art
- 그 이후에는 본 인계 문서만 수정·영어 로컬 커밋한다. 종료 문서 커밋의 실제 SHA는 `git log -1`과 최종 대화 보고로 확인한다.
- 시작 시 main/origin/main은 모두 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`. 서버 조회/fetch 없이 원격 최신성은 미확정이다. v1.2.5는 `f757ffa9f9e962158f2123856c8568a3163ecb6c` 유지.
- 요청:기존 AI 재사용 제한 폐기, 고유 스킬에서28형태 행동/외형 재설계,32형태 문서/초안 동기화,28개 SE 한 컷과 종별/전체 비교,3단계 미선택 기록.
- 완료 조건:32형태 설계·기존 스킬/기준 수치·구현 등급,28콘셉트의 원본/프롬프트/SOURCE,17비교판,알파·발·경계 검사.
- 제외:Godot,런타임 assets(source 제외),scripts,scenes,기존 data JSON,CURRENT,다른 v140 작업트리,애니메이션,초상,push,PR,태그,main 변경.

### 12.2 완료한 설계·데이터·스토리·밸런스

32형태의3언어 이름·행동·강화할 소유 스킬 하나·실제 기준/변경 수치·최소 규칙2~3줄·능력치·비용·해금·새 외형 기준을 문서/초안에 맞췄다. 모리·벙벙의0183b행동/외형/스킬·비용은 유지하고 선택2단계·구현 등급만 명확히 했다. 나머지28개는 의미에 맞는 새 snake_case ID로 교체했다. 런타임에서 읽히는 파일은 수정하지 않았다. 스토리 변경 없음.

- 근거: `data/monsters.json`, `skills.json`, `v130r/monsters_new.json`, `skills_new.json`, `specializations.json`, `v130r/specializations_new.json`. 실제 상수는 기존 전투 코드도 읽기 전용으로 확인했다.
- 각 `skill_upgrade`에 정확한 소유 skill_id/이름, baseline_data 원문 사본, 기준/수치 초안과 필요한 확장을 기록했다. 공식 명칭은 **석맥 파동**이다.
- 구현 규모는 AI뿐 아니라 상태/경로/전투/원정 연동을 기준으로 분류했다. NEW_PROMOTION_RULES_REQUIRED는 실행 가능한 기존 AI 이름이 아니라 미구현 표시다.
- 모든 능력치·비용·날짜·scale은 **초안**. 최대2능력치/1.04~1.20,금화100~140/마나40~100/악명20,Lv3,실제 합류일+4와12 중 큰 값,종당 최대1분기 유대25를 확인했다.
- 실제 계약 합류일은 후속 연결 때 우선한다. 명목일은 초안 대체값이다. 기존 v130r의 design_only 표기는 역사 데이터이며 실제 코드 존재 여부와 구별했다.
- 로로A는 소문 부풀리기의 원정 결산 확장:기본 금화+12%·생환 동행 경험치+15%,기존 원정 특화의 악명/위험과 구별. 방어 부재 기간에는 전투 시트 불필요. B의 다중 가짜 경로는 방어 복귀용이며 후속 전투 시트 필요.
- 찍찍단A는 원금100% 회수를 더 올리는 대신 생존 도둑 조기 압수로 구체화했다. 원금 중복 반환은 막고 금고 지부의 기존20% 별도 보너스 지급 시점도 기록했다.
- 돌콩A/텅텅A/파파A/녹녹A의 복합 효과는 강화 ID 하나의 조건부 부가 규칙이며 다른 스킬의 상시 수치/CD는 바꾸지 않는다.
- 쉿A는 기존 악몽 특화의 적중 중심 광역과 구별하도록3초 잠복 뒤 **은신 해제 시 자기 중심·적중 없는 공포**로 구체화했다. 퐁당A는 면역 보스에게 약한 대체 둔화만 적용하며 긴 속박을 보장하지 않는다.

| 구현 등급 | 형태 수 | 의미 |
|---|---:|---|
| (가) | 0 | 기존 스킬 수치만 변경 |
| (나) | 14 | 기존 조건/대상/효과 로직 소폭 확장 |
| (다) | 18 | 신규 상태·경로·원정 결산·연결 로직 |
| 합계 | 32 | 전부 미구현 초안 |

행동 문장의 완전 중복은0개. 공통 행동은 가짜 목표/경로,아군 운송,적 밀기,둔화 지대,위급 아군 접근,집단 유인/도발의6묶음이 각2형태·2종이고 나머지20축은 각1형태·1종이다. 각 묶음 안에서도 트리거/결과가 다르다. 문서 끝 점검표와 QA JSON에 기록했다.

### 12.3 그래픽 제작·보존·실제 생성 횟수

- 모델: **GPT internal image generation**만 사용.33호출 전부 `transparent_background=true`, 기본형 바이블/현행 SE·NE 시트와 기존6승급/선택된2단계4컷을 참조했다.
- 실제 생성 **33회 = 최초28 + 재생성5**. 총70회 이하,형태별 재생성 최대2회 준수. API/CLI/외부 생성기 전환 없음.
- 원본33개 + 파생256셀33개 = PNG66개. 선택된 원본/셀은 각28개,미달 원본/셀5쌍도 삭제하지 않았다.28개 SOURCE.md가66개 이미지를 각각 정확히1회 소유한다.
- 원본은 바이트 그대로 복사하고 SHA256 동일성을 확인했다. 실제 원본 파일 생성 날짜는 KST11/10에23개,11/11에10개. SOURCE의 최초 생성일과 각 attempt QA/Generation history에 실제 날짜를 남겼다.
- 후처리는 균등 Lanczos 크기조정·셀 배치·알파1~8 미세 정리만. 원본 재채색/형태 보정 필터/로컬 배경 제거 없음. 검은 실루엣은 비교판에만 만든 표시다.
- 원본/프롬프트/SOURCE/검사는 `assets/source/imagegen/v140_promotion/concept3/<형태id>/`,파생셀은 각 `assembled/`에만 있다. 런타임 경로에는 넣지 않았다.
- 모리·벙벙2단계4컷을 재생성하지 않았다. 기존3단계4개 SOURCE와 README/manifest/비활성 프로필에 **미선택(사용자 2026-11-10: 2단계 선택)·재사용 금지** 표시,PNG 변경/삭제0.
- 0183의 미채택167PNG도 변경/삭제0. 옛 제작 도구로 미채택 자산을 재등록하면 안 된다.
- Native source-only 출처의 Runtime image path는 N/A다. 현 repository-policy 검사기의 source-only 미지원은 그대로이며 정책 CI PASS를 주장하지 않는다.

| 재생성 형태 | 미달 후보 | 최종 |
|---|---|---|
| 미미B 깜짝 상자 | attempt1 불투명 면적1.04배 | attempt2 1.28배 PASS |
| 꼬깃B 종이학 편대 | attempt1 0.99배 / attempt2 0.99배,종이 새 형태 약함 | attempt3 1.47배 PASS |
| 쉿B 그림자 자객 | attempt1 0.86배 | attempt2 1.27배 PASS |
| 텅텅B 유령 검호 | attempt1 0.95배 | attempt2 1.17배 PASS |

미달 최종 목록: **없음**. 불투명 실루엣 면적 기본형 대비1.10배 이상을 크기 상승 보조 게이트로 사용했다. 형상 구별은 사람이 비교판에서도 확인했다.

시안 세부 조정과 이유:로로B는 큰 두건을 챙 넓은 환술사 모자+후드 망토로 해석해 선장A와 구별했다. 꼬깃B는 허용된 종이용형 접기로 몸통/날개 면적과 설계도A와의 차이를 키웠다. 누비B는 허용된 곰 내부 탑승형으로 읽어 작은 외부 승객을 줄이고128px 단추 얼굴·곰·하트를 살렸다. 행동 축과2단계 강도는 유지했으며 설계/초안에도 기록했다.

### 12.4 UI/시각 비교·프로필 초안

- `tmp/v140_promotion/concept3/<species>-comparison.png`14장:기본형/A/B 큰 컬러,128px 컬러/검은 실루엣,한국어 이름/행동/구현 등급.
- 전체32형태(모리·벙벙 포함): [전체보기1](../../tmp/v140_promotion/concept3/overview-1.png), [전체보기2](../../tmp/v140_promotion/concept3/overview-2.png), [전체보기3](../../tmp/v140_promotion/concept3/overview-3.png).
- [종별/전체 보기 안내](../../tmp/v140_promotion/concept3/REVIEW.md). tmp는Git 제외이며 `tmp/.gdignore`를 확인했다.
- 직접 이미지 열람 **15장**:기본형/기준/선택2단계 참고6장,중간 크기판1장,최종28형태128/검은 실루엣 합본5장,전체보기3장. 모두960px 이하. 추가 직접 열람 없음.
- 실제 확인:기본형 대비 등급 변화,각 A/B의 실루엣/보조색/장비 차이,128px 가독성,귀엽고 따뜻한 톤,한국어 라벨과 줄바꿈. 상세 파일·해시는 `visual-review.json`에 기록했다. 주관적 사용자 승인은 대기다.
- 프로필32개 모두 enabled=false/runtime_connection=false. 셀256·pivot[128,232],기본 크기 등급 유지. 모리1.20/벙벙1.15는0183b선택값 유지,새 SMALL1.23/LARGE1.18은 초안. 셀 자체가 커졌으므로 실제 엔진 연결 때 scale을 중복 확대하지 않도록 다시 판단해야 한다.

### 12.5 변경 파일

| 경로 | 변경 |
|---|---|
| `docs/design/v140/V140_PROMOTION_DESIGN.md` | 32형태 새 행동·외형·근거/특화 대조·구현등급·중복점검 |
| `data/v140/evolution_rules_new.draft.json` | 32형태 동기화,새28ID,기존 스킬 원문/초안/최소규칙 |
| `data/v140/unit_visual_profiles_new.draft.json` | 32비활성 프로필·선택/미선택 상태·scale/소스 |
| `assets/source/imagegen/v140_promotion/concept3/` | 28시안/33호출/66PNG/출처/프롬프트/검사/README |
| `assets/source/imagegen/v140_promotion/README.md` 및 `concept2/README.md`, `manifest.json`,8개 SOURCE | 2단계선택·3단계미선택/재사용금지,역사 보존 |
| `tools/run_v140_promotion_concept3.py` | 오프라인 설계·배치·비교·출처·관련 검증,생성기는 호출하지 않음 |
| 본 인계12절/최신상태 | 0183c완료·검증·후속 경계 |
| `tmp/v140_promotion/concept3/` | 비교17장·참고/QA합본·jobs,로컬 전용/Git 미포함 |

### 12.6 관련 검사·표적 확인

| 검사/명령 | 결과 |
|---|---|
| 실제 GPT 내부 생성 |33회,상한70/형태별 재생성2 이하 |
| 최종28 원본 실제 알파 |28/28 min0,max255 |
| `sprite_sheet_qa.inspect` 기반 셀 검사 |28/28 발232,경계접촉0 |
| 원본 SHA/정확 프롬프트/출처 단일 소유 |33/33 원본해시,33프롬프트,66/66 이미지매핑 PASS |
| `python tools/run_v140_promotion_concept3.py verify` |32설계·28선택·17비교·범위/보존/비활성 프로필 PASS |
| `python -m py_compile tools/run_v140_promotion_concept3.py` |PASS |
| `git diff --cached --check` |PASS |
| 근거 JSON/실행 상수 표적 조사 |스킬ID/이름/원문·특화 상호작용 수정/확인,구현 등급0/14/18 |
| 행동 중복 |완전중복0,공통 묶음 최대2종 |
| 직접 시각 확인 |15장 전부960px 이하,28형태 컬러/실루엣 및32형태 전체보기 |
| 보존/금지 경로 |기존PNG 변경0,런타임·scripts·scenes·기존data·CURRENT 변경0 |
| Godot·빌드·실제 게임UI·애니메이션/초상 |NOT_RUN / 금지 또는 범위 밖 |
| 전체 회귀/전체 플레이/별도 전체 검수 |NOT_REQUESTED |

`skill_audit` 하위 에이전트는 단일 작업트리에서 스킬/특화 근거의 읽기 전용 조사와 해당 문구 재확인만 수행했다. 파일 writer는 루트1명이며 별도 전체 검수 작업을 실행한 것이 아니다. 해당 조사에서 두둠B 기준 반경/공격간격,루미/미미/꼬깃/느릿/녹녹 특화 설명,퐁당 보스 둔화,쥐 원금/보너스 문구를 바로잡았다.

- Review task ID: NOT_REQUESTED
- Reviewed SHA: a79214bcfa8f2af38700b08bfbfb3fe2820149c4
- Review range: fd9b7ec4f264f25e82798c5ea95eb1bf8977e662..a79214bcfa8f2af38700b08bfbfb3fe2820149c4
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

### 12.7 미해결·종료·다음

필수 산출물/기술 QA 미달 없음. 구현·밸런스는 모두 초안이며 실제 게임 사용성은 이번에 검증하지 않았다. source-only 정책 CI 미지원도 해결 범위 밖이다. 작업 시작 clean,산출물 커밋 후 clean 확인. 이 SHA 이후에는 인계만 변경한다. 비교판/tmp와 Codex 기본 생성 갤러리 사본은 로컬 전용으로 보존한다. 원격 push/fetch/PR/태그/main/CURRENT 변경 없음.

1. **사용자 시안 확인 대기** — 전체보기3장과 원하는 종별 비교를 보고 행동/외형을 확인한다.
2. 사용자 확인 뒤 헤드가 애니메이션·초상 제작 범위를 별도 투입한다. 이번 세션에서 선행 생성하지 않는다.
3. 게임 연결·신규 로직·밸런스 확정은 다른 작업이며 이 콘셉트를 자동 런타임 등록하지 않는다.

## 13. 0183d — 선택2단계4형태 전체 애니메이션·초상 (2026-11-11)

**STATUS: success. 필수 QA 미달 목록 없음. 사용자 확인 대기.** 선택 시안의 큰 갓·문짝·방패·왕관·망토와 발광을 유지한224프레임,바이블4장,초상12장을 source 전용으로 완성했다. 결과물의 주관적 채택과 실제 게임 재생은 아직 확인하지 않았다.

### 13.1 메타데이터·목표·작업 경계

- 작성일:2026-11-11 KST / 목표 버전:1.4.0 / WORKSTREAM_ID:V140_PROMOTION_ART_PILOT_0183D
- 브랜치:`codex/v140-art`. 선택한 단일 작업트리 `worktrees/v140-art`만 사용했다.
- 시작 SHA:`5209bdef5314e3678af142511291b8583c8c533f`.
- 마지막 산출물·표적 검증 SHA:`4f2e4d07ddc46a01d4105df1e0b2ca86e6d8e549`.
- 산출물 로컬 커밋:`4f2e4d07` Add selected promotion animation and portrait pilot. 이 SHA 이후에는 이 인계 문서만 변경한다. 종료 문서 커밋 SHA는 `git log -1`과 최종 보고로 확인한다.
- main/origin/main 로컬 포인터는 모두 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`,v1.2.5는 `f757ffa9f9e962158f2123856c8568a3163ecb6c`로 시작/종료 모두 유지. 서버 조회/fetch를 하지 않아 원격 최신성은 미확정이다.
- 요청:0183b의 선택2단계4시안으로 바이블·56프레임/형태·초상3종/형태를 만들고,프레임 일관성과 시안 강도 유지 여부를 판단한다.
- 범위 제외:Godot,런타임 assets(source 제외),scripts,scenes,기존 data JSON,CURRENT,다른 작업트리,나머지28형태 애니메이션/초상,게임 연결,push,PR,태그,main 수정.
- 전체 회귀/전체 플레이/별도 전체 검수는 NOT_REQUESTED. `skill_audit` 하위 에이전트는 읽기 전용 파이프라인 조사와 수치/코드 표적 확인만 수행했다. writer는 루트1명이며 하위 에이전트의 이미지 직접 열람은0장이다.

### 13.2 완료한 작업·데이터·밸런스·호환성

- 바이블4장:선택 시안과 기본형 참조,정면/SE/NE,7색 견본,주요 장비 목록,크기 등급. NE 뒤쪽을 별도 참조 크롭으로 유지했다.
- 각 형태 SE/NE에 idle4·move6·attack6·skill6·hit2·death4,합계56프레임. 전체48줄·224프레임,조립 시트8장. 칸256·발기준232·경계접촉0. 공격 예비2/타격1/후딜3,F3 접촉,시간초안 `[.08,.08,.06,.06,.06,.08]`.
- 초상 기본/승리/부상 각1장,합계12장. 기존 승급 초상 참조의512×512 투명 구도이며 부상은 피/잔혹 묘사 없이 피로·작은 붕대로 표현했다.
- `data/v140/unit_visual_profiles_pilot2.draft.json`4개 모두 enabled=false/runtime_connection=false. source-only 시트/초상 경로와 scale 초안(모리1.20,벙벙1.15)을 기록했다. 기존 프로필의 표시높이/이름/HP 오프셋을 계승했지만 실제 엔진 확대값을 검증하지 않았다.
- 스토리/기존 스킬/밸런스/행동 설계/저장 형식/런타임 UI 변경 없음. 기존32형태 설계와0183c 콘셉트는 유지했다.

### 13.3 그래픽 출처·생성 횟수·후처리

- 생성 모델:**GPT internal image generation**만 사용. 실제87호출 전부 `transparent_background=true`,네이티브 투명 요구와 시안/바이블 참조를 전달했다. 외부 생성기·API·CLI 전환 없음.
- **87회 = 바이블4 + 애니 줄71 + 초상12 = 기본64 + 재생성23.** 총200 이하. 동일 줄 최대4attempt(초기1+재생성3)이며 버섯 성소 모리 NE attack만4attempt를 썼다.
- 선택64원본(4+48+12)은 모두 실제 알파 min0. max255는60개,max254는 피격 줄4개이며 네이티브 투명 판정64/64 통과. 불투명 후보3개는 미채택 보존했고 로컬 배경 제거로 복구하지 않았다.
- 원본87PNG는 GPT 생성 갤러리 파일을 바이트 그대로 복사했고 SHA256을 대조했다. 원본+파생 PNG162개를4개 SOURCE.md에 각각 정확히1회 연결했다. 실제 생성일2026-11-11,대상1.4.0,Generation model 고정값,Source image path,Runtime image path N/A를 `tools/write_imagegen_source.py`로 기록했다.
- 모든 결과는 `assets/source/imagegen/v140_promotion/pilot2/<형태id>/` 아래에 있다. 시트/초상은 각 `assembled/`에만 있으며 runtime image 없음. source-only 출처를 지원하지 않는 기존 정책 CI의 PASS를 주장하지 않는다.
- 조립은0147 연결 알파 분할을 기반으로 가시 연결영역 전체의 소유권을 보강했다. 본체가 연결되거나 입자 소유권이 모호하면 재생성했다. 각 줄 전체에 같은 균등 배율을 적용하고 개별 프레임의 발을232로 평행이동했다. 프레임별 크기 보정/재채색/형태 필터/로컬 배경 제거 없음.
- 허용 후처리:균등 Lanczos 리사이즈,알파1~8 미세 잡음 정리,셀 배치. 각 파생 파일의 processing.txt와 assembly-audit.json에 기록했다.
- 작은 덩굴 잎·자수·등불/포자 개수를 줄이고 발광을 몸 가까이 제한했다. 큰 갓/종/문짝/왕관/쌍방패/망토/랜턴은 유지했다. 다만 작은 잎·무늬·입자 수와 옷주름의 완벽한 프레임 고정은 보장하지 않는다. NE의 앞쪽 소품 가림은 방향에 따른 정상 가림으로 구별했다.
- 초회18/48줄(37.5%) 미달:기술15줄·사람확인3줄. 전체 거절 후보23개에는 사람이 발광/공격 동작 약함으로 거절한4개가 포함된다. 거절 원본/프롬프트/이유는 보존했다.

### 13.4 QA·일관성 수치·시각 확인

| 형태 | 선택 줄/프레임 | 실제 호출 | 대기·이동 면적spread 최대 | 면적CV 최대 | 평균RGB 거리 최대 | 장비위치 보조지표 최대 | 최종 |
|---|---:|---:|---:|---:|---:|---:|---|
| 야간 구조대장 모리 |12/56|20|6.55%|2.64%|5.38|9.75px|PASS|
| 버섯 성소 모리 |12/56|24|3.44%|1.27%|3.24|5.07px|PASS|
| 관문지기 벙벙 |12/56|20|4.71%|1.69%|5.54|9.35px|PASS|
| 수호 석상 벙벙 |12/56|23|4.66%|1.54%|5.48|9.92px|PASS|

수치 정의:면적spread=(최대−최소)/평균,CV=표준편차/평균. 평균RGB 거리는 alpha≥128 몸체의 알파 가중 평균색 사이 유클리드 거리다. 주요 장비는 지정 색+영역의 픽셀 수·면적비·중심이동을 보조지표로 쓰며 의미 인식 검사는 아니다. 모든 줄의 면적/색/장비 수치를 저장했다. 장비위치 게이트10/18px는 대기/이동에만 적용했고 공격·스킬·피격의 의도된 장비 이동과 사망 붕괴는 보고값+사람확인으로 판단했다. 전 동작의 평균RGB 거리 최대는 모리A28.06/B36.76,벙벙A22.45/B16.61이다.

기존 `sprite_sheet_qa.py`의 높이 편차 idle/move4%·attack12%,발오차≤3px,경계/외곽저알파0,7색 최근접 RGB거리75를 적용했다. 실제224프레임은 발오차0,경계접촉0,저알파 외곽잡음0. 추가 면적spread 게이트는 idle18/move30/attack50/skill70/hit40%,death N/A. RGB거리 게이트는22/25/38/55/35/60이다. 이 파일럿의 검사선이며 확정 게임 규격/밸런스 수치가 아니다.

선택 시안 대비 SE대기 불투명 면적비는 모리A1.19/B0.90,벙벙A0.92/B1.05. 원근·자세 차이가 있어 면적비만으로 디자인 유지 여부를 판정하지 않고 합본에서 큰 장비와128px 실루엣을 확인했다. 스킬 F3/F4의 밝은 포화색 비율은 방향별 대기 대비1.13~1.93배다. 발광의 증명은 아닌 보조지표이며 실제 국소 광원 강화도 사람이 확인했다.

| 검사/명령 | 결과 | 근거 |
|---|---|---|
| `python tools/run_v140_promotion_pilot2.py verify` |PASS,4형태/48줄/224프레임/87호출/162이미지매핑/6필수비교|`pilot2/verification.json`|
| `python -m unittest discover -s tools -p test_v140_promotion_pilot2_consistency.py -v` |6/6 PASS|면적/색 분리,동일 프레임,의도된 사망 변화,연결 장식의 소유권 검증|
| `python -m py_compile tools/run_v140_promotion_pilot2.py tools/test_v140_promotion_pilot2_consistency.py` |PASS|두 파일 구문 검사|
| `git diff --cached --check` |PASS|산출물/인계 각각 커밋 전 확인|
| 실제 알파/해시/정확 프롬프트/출처 단일소유 |64선택원본 투명,87원본 해시,162이미지매핑 PASS|`generation-calls.json`,`completion-checks.json`,4개SOURCE|
| 일관성 검사/사람확인 |48선택줄 PASS|`consistency-metrics.csv`,`unit-summary.json`,`visual-review.json`|
| 이미지 직접 열람 |15장,모두960px 이하|`visual-review-history.json`,`visual-review.json`|
| 보존/금지 경로 |기존PNG 변경0,금지경로 변경0|`verification.json`|
| Godot·빌드·게임 UI/실제 애니메이션 재생 |NOT_RUN|사용자 금지/런타임 연결 제외|
| 전체 회귀/전체 플레이/별도 전체 검수 |NOT_REQUESTED|표적 검사만 수행|

인간 검수용 방향별 전체8판과 줄별48판을 만들었다. 직접 열람15장은 참고2+바이블합본1+중간대기합본1+방향별전체8+초상합본1+시안대비합본1+수정4줄합본1이다. 교체 전 실제 열람판 해시는 역사 JSON과 로컬 view-history에 보존했다. 그 뒤 교체된4줄은 별도 수정합본에서 확인했다.

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 4f2e4d07ddc46a01d4105df1e0b2ca86e6d8e549
- Review range: 5209bdef5314e3678af142511291b8583c8c533f..4f2e4d07ddc46a01d4105df1e0b2ca86e6d8e549
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

### 13.5 변경 파일·사용자 비교 화면

| 경로 | 목적/상태 |
|---|---|
| `assets/source/imagegen/v140_promotion/pilot2/` |4형태 원본87·파생·출처4·정확프롬프트·QA·일관성·시각검사·README,완료|
| `assets/source/imagegen/v140_promotion/README.md` |최신0183d 안내,기존 미채택/미선택 규칙 유지|
| `data/v140/unit_visual_profiles_pilot2.draft.json` |비활성4프로필,scale/8시트/12초상 초안|
| `tools/run_v140_promotion_pilot2.py` |참조·프롬프트 준비/오프라인 분할·조립·QA·비교·출처·범위검증,이미지 생성기 호출 없음|
| `tools/test_v140_promotion_pilot2_consistency.py` |일관성 수치와 연결영역 소유권6검사|
| 본 인계13절/최신상태 |결과/제약/나머지28형태 제작 판단|
| `tmp/v140_promotion/pilot2/` |비교 화면/QA판/로컬jobs,Git제외|

필수 비교6장과 안내:

- [모리 시안→SE대기](../../tmp/v140_promotion/pilot2/spore_healer-concept-vs-idle.png),[벙벙 시안→SE대기](../../tmp/v140_promotion/pilot2/bridge_troll-concept-vs-idle.png)
- [모리 SE전체 줄](../../tmp/v140_promotion/pilot2/spore_healer-SE-animations.png),[벙벙 SE전체 줄](../../tmp/v140_promotion/pilot2/bridge_troll-SE-animations.png)
- [기본형/A/B128px](../../tmp/v140_promotion/pilot2/half-size-comparison.png),[초상12합본](../../tmp/v140_promotion/pilot2/portraits-twelve.png)
- [4형태 시안대비 합본](../../tmp/v140_promotion/pilot2/concept-vs-idle-all-four.png),[검수 안내](../../tmp/v140_promotion/pilot2/REVIEW.md)

모든 비교PNG는960px 이하·한국어 라벨이다. tmp는Git제외이며 `tmp/.gdignore`가 있다. 비교 파일은 로컬 보존,커밋하지 않았다.

### 13.6 솔직한 판단·남은 제한

**이 강도의 디자인은 애니메이션에서도 유지할 수 있으나,한 번의 생성으로 안정적이라고 보기는 어렵다.** 큰 갓·문짝·쌍방패·왕관·망토와 발광은224프레임에서 유지했다. 다만 초회18/48줄(37.5%)이 기술 또는 시각 기준에 미달했고 기본64회에23회 재생성이 더 필요했다. 특히 몸에서 먼 발광이 이웃 프레임과 연결되거나 종의 공격 동작·스킬 발광 대비가 약했다. 작은 잎·자수·등불/입자 수를 단순화하고,원본에서 캐릭터를 작게 배치하는 넓은 gutter(프레임 사이 빈 공간),몸 가까운 발광,제한된 공격 폭을 써야 했다. 나머지28형태는 이 조건을 첫 호출부터 적용하고 바이블→대기→공격/스킬 순서로 소묶음 검증하는 조건부 제작을 권한다. 작은 장식의 완벽한 고정과 실제 게임 재생 안정성까지 입증한 것은 아니다.

추가 주의:재현용 `finish`는 그림 생성 없이 재조립하지만 시각 승인 상태를PENDING으로 초기화하므로,자동 재실행 후 기존 사람확인을 그대로 주장하면 안 된다. 원본/파생/프롬프트/SOURCE와 QA 수치는 커밋되어 있고,직접 확인한 이미지 해시도 기록했다. source-only 정책 CI 미지원은 기존 제약이며 런타임 등록으로 우회하지 않았다.

### 13.7 종료 상태·다음 순서

- 작업 시작 clean,산출물 커밋 후 clean 확인. 그 이후 변경은 이 인계 문서뿐이며 종료 시 영어 로컬 문서 커밋으로 정리한다. 의도하지 않은 변경/스태시/별도 작업공간 없음.
- push/fetch/PR/태그/main/CURRENT 변경 없음. Godot/런타임 assets/scripts/scenes/기존data 변경 없음.
- 인계/출처/관련 검사/완료 조건 대조 완료. 전체 검수는 요청되지 않아 수행하지 않았다. CURRENT는 사용자의 명시적 수정 금지에 따라 갱신하지 않았다.

1. **사용자 확인 대기** — 시안대비/SE전체 줄/128px/초상합본을 확인해 이 제작 강도를 채택할지 결정한다.
2. 사용자 확인 뒤 헤드가 나머지28형태의 애니메이션 제작 범위와 작은 장식 단순화 원칙을 별도 투입한다. 이번 작업에서 선행 생성하지 않았다.
3. 게임 연결·실제 재생·scale 최종값 검증은 별도 작업이다. 비활성 초안을 자동 런타임 등록하지 않는다.

## 14. 0183h / 0183g — 1묶음 10종20형태 완료 (2026-11-11)

- 버전1.4.0, `codex/v140-art` 단일 작업트리. 전체 작업 시작045f3926, 0183h 재개9a7285ce; 0단계 재작업 없음. 누비의 기존 통과 원본을 보존하고 미달 SE이동1줄만 재생성한 뒤 파파·텅텅을 제작했다.
- 마지막 산출물·검증 SHA: `2325fa470c3a2ebc6cb805cd97e11d481c6e0dcb`. 이후 변경은 이 인계 문서뿐이며 종료 문서 커밋은 `git log -1`로 확인한다.
- main `9201b526` / origin/main `d0e9436f` 차이는 헤드가 승인한 로컬1.3.3 병합 상태로 보존했다. 원격 최신성 미조회, push/fetch/태그/main/CURRENT 변경 없음.
- 결과: 바이블20·시트40·240줄/1,120프레임·512초상60·SOURCE20·비활성 프로필20·필수 비교25장, 최종 미달0. 아래 각 형태는12줄/56프레임·초상3종 모두 PASS이며 숫자는 실제 생성 수다.

| 종 | 분기A — QA / 생성 | 분기B — QA / 생성 |
|---|---|---|
| 로로 | 원정 선장 PASS / 20 | 천 발자국 PASS / 16 |
| 찍찍단 | 치즈 기사단 PASS / 21 | 대왕 쥐 연합 PASS / 20 |
| 꼬깃 | 미궁 설계도 PASS / 16 | 종이학 편대 PASS / 20 |
| 퐁당 | 연못 대왕 PASS / 19 | 장맛비 가수 PASS / 21 |
| 느릿 | 성채 달팽이 PASS / 18 | 무지개 점액 PASS / 19 |
| 쉿 | 악몽 대장 PASS / 16 | 그림자 자객 PASS / 22 |
| 녹녹 | 샹들리에 PASS / 22 | 푸른 혼불 PASS / 22 |
| 누비 | 저주 재봉사 PASS / 17 | 봉제 수호 거인 PASS / 17 |
| 파파 | 굴착 대장 PASS / 18 | 땅굴 철도 PASS / 18 |
| 텅텅 | 옥좌의 성기사 PASS / 17 | 유령 검호 PASS / 18 |

- 실제 반환 원본377장=선택320+거절57. 0183h 추가72/150회, 약54분 내 제작·검사 완료(330분 이내). 이전 출력 미반환2시도까지 보수적으로 누적379/550회. 원본·정확프롬프트·실제알파·해시·거절 이유 보존.
- 초회 애니메이션 미달42/240줄=17.5%(사람확인 포함). 0183d 37.5%보다 낮지만 대상 구성이 달라 직접 품질 향상의 증명은 아니다. 미달 목록: 없음.
- 선택 원본320/320 실제 알파 통과. 1,120프레임 발오차 최대2px/허용3, 경계·외곽잡음0, 팔레트 거리58.92/허용75. 대기·이동 면적spread8.73%·CV3.78%·평균RGB거리6.75·장비색 중심이동12.82px 최대, 동작별 기존 게이트 유지.
- 원본/조립/출처/QA/진행: `assets/source/imagegen/v140_promotion/batch1/`; 색상표 `PALETTE_PLAN.md`, 집계 `completion-checks.json`, 수치 `consistency-metrics.csv`, 사람확인 원본/비교판 해시 `visual-review.json`.
- 변경: 위 source와 상위README, `data/v140/unit_visual_profiles_batch1.draft.json`(enabled=false/scale초안), `tools/run_v140_promotion_batch1.py`, 공용 `run_v140_promotion_pilot2.py`, 관련 batch 테스트. 기존 PNG·런타임 assets/scripts/scenes/기존data 변경0.
- [비교 안내](../../tmp/v140_promotion/batch1/REVIEW.md): 종별 시안→SE대기10+SE전체줄10+128px전체2+초상합본3, 모두960px 이하·한국어. tmp/.gdignore 유지, 로컬 비교는Git 미포함. 최종 전체/초상5판 직접 확인.
- `python tools/run_v140_promotion_batch1.py verify`: PASS(20프로필/1,120프레임/미달0), 내부 `sprite_sheet_qa.py` 재검사·해시/정확프롬프트/출처 단일소유·범위검증 통과. 관련 unittest 9+6=15 PASS, py_compile·git diff --check PASS.
- 판단/다음 묶음 조언: 큰 변신은 유지되지만 흰 전체 후광·뒷방향 도구 좌우·전체 재질 발광이 반복 실패 요인이다. 첫 호출부터 작은 장식/입자와 공격 폭을 줄이고 넓은 여백, 국소 발광, 명시적 뒷방향 좌우를 유지한다. 무리/탈것은 같은 칸의 몸체 그룹을 통째로 조립한다.
- 한계: 장비색 영역은 의미 인식이 아닌 보조지표로 합본 확인을 병행했다. 고글·단추 눈·빈 투구 등 일부 표정 차이는 작으며 작은 무늬의 완전 고정은 보장하지 않는다. Godot/실제 게임 재생 NOT_RUN, 전체 검수 NOT_REQUESTED, 기존 source-only 정책CI 미지원은 런타임 등록으로 우회하지 않았다.
- Review task ID: NOT_REQUESTED
- Reviewed SHA: 2325fa470c3a2ebc6cb805cd97e11d481c6e0dcb
- Review range: 29990e4cec982e14584637c311e718d63e0ce540..2325fa470c3a2ebc6cb805cd97e11d481c6e0dcb
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS
- 각 종 완료마다 영어 로컬 커밋+PROGRESS 한 줄 기록, 산출물 커밋 뒤 clean 확인. 종료 시 이 인계만 영어 로컬 커밋하며 미커밋 파일 없이 마친다. 다음: **사용자 확인 대기**; 게임 연결·scale 확정·남은4종8형태 제작은 별도 작업.

## 15. 0183f — 계약4종8형태·전체32형태 보기 완료 (2026-11-11)

- 버전1.4.0 / `codex/v140-art`, 시작 `893d847c76ac45c96e5486912a1427146961fb70`. 산출물·검증 SHA `2b9dfc0b7aa4f9ec744cd9a8e5519fd2457de7b4`; 이후 변경은 이 인계 문서뿐이다.
- main `9201b526` / origin/main `d0e9436f` 승인된 차이 보존, 원격 최신성 미조회. push/fetch/태그/main/CURRENT·Godot·런타임 assets/scripts/scenes/기존data 변경 없음.
- 결과: 바이블8·시트16·96줄/448프레임·512초상24·SOURCE8·비활성 프로필8, 최종 미달0. 각 형태12줄/56프레임·초상3종 모두 PASS, 숫자는 생성 횟수다.

| 종 | 분기A — QA / 생성 | 분기B — QA / 생성 |
|---|---|---|
| 돌콩 | 성벽 거인 PASS / 18 | 구름바위 PASS / 16 |
| 두둠 | 행진 악단장 PASS / 21 | 천둥 북 PASS / 19 |
| 루미 | 보름달 저격수 PASS / 17 | 별무리 인도자 PASS / 19 |
| 미미 | 황금 금고 PASS / 18 | 깜짝 상자 PASS / 21 |

- 실제 GPT 내부 생성149/230회=선택128+거절21, 출력 미반환 없음. 초회 애니메이션 미달16/96줄=16.7%(사람확인 포함), 약122분에 최종 집계(430분 이내). 미달 목록: 없음.
- 선택128원본 모두 실제 알파 통과. 448프레임 발오차 최대1px/허용3, 경계·외곽잡음0, 팔레트 거리66.97/허용75. 대기·이동 최대 면적spread9.49%·CV3.09%·평균RGB거리5.55·장비색 중심이동12.91px, 기존 동작별 게이트 유지.
- 원본·프롬프트·SOURCE·QA·receipts·진행은 `assets/source/imagegen/v140_promotion/batch2/`, 집계 `completion-checks.json`, 일관성CSV·사람확인 원본 SHA·방향잠금 JSON 동반. 이전20형태 표에 pilot4+신규8을 더해32형태 색상표 확장, 기존 PNG 수정0.
- 도구는 `run_v140_promotion_batch2.py`가 기존 batch1/pilot2 검사·조립을 재사용하고 경로/한도만 분리했다. 새 `data/v140/unit_visual_profiles_batch2.draft.json`은 enabled=false·scale초안이며 게임 미연결이다.
- [2묶음 비교 안내](../../tmp/v140_promotion/batch2/REVIEW.md): 시안→SE대기4+SE전체줄4+128px보기1+초상합본2=11장. [전체32 보기1](../../tmp/v140_promotion/all32-overview-1.png)·[보기2](../../tmp/v140_promotion/all32-overview-2.png)는 pilot2 4+batch1 20+batch2 8, 각칸128px·한국어·960px 이하. 최종5합본 직접 확인, tmp/.gdignore 유지·Git 미포함.
- `python tools/run_v140_promotion_batch2.py verify`: PASS(8프로필/448프레임/미달0), 내부 sprite_sheet_qa·일관성·해시·정확프롬프트·출처 단일소유·범위검사 통과. `complete`: PASS(전체32 포함). 관련 unittest9+6=15·py_compile·git diff --check PASS.
- 모든 호출 native transparent_background=true, 원본 바이트 보존. 균등 Lanczos 리사이즈/배치·alpha1~8 잡음 정리만 사용; 로컬 배경 제거·재채색·형태 필터·외부 생성기 없음. 색 미달은 GPT native 재생성으로 해결했다.
- 교훈: 북 묶음·번개 고리·활 조준의 뒷방향 좌우까지 명시하고, 별/깃털/용수철의 위쪽 윤곽을 고정해야 했다. 큰 형태를 줄이지 않고 여백·국소 발광·짧은 공격으로 수정했으며 검사선은 낮추지 않았다.
- 한계: 작은 장식/미세 표정 완전 고정은 보장하지 않는다. 구름바위 이동은 짧은 기울임·전진이며 완전한 한 바퀴 회전은 제작하지 않았다. 실제 Godot 재생·runtime scale은 미검증, 전체 검수 NOT_REQUESTED, source-only 정책CI 미지원은 런타임 등록으로 우회하지 않았다.
- Review task ID: NOT_REQUESTED
- Reviewed SHA: 2b9dfc0b7aa4f9ec744cd9a8e5519fd2457de7b4
- Review range: 29990e4cec982e14584637c311e718d63e0ce540..2b9dfc0b7aa4f9ec744cd9a8e5519fd2457de7b4
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS
- 종별 영어 로컬 커밋 `999fae3d` / `24c91d40` / `4cf052b1` / `b0aefcc3`, PROGRESS4행 기록. 산출물 커밋 뒤 clean 확인, 종료 시 이 인계만 로컬 커밋한다. 다음: **사용자 확인 대기**; 게임 연결·scale 확정은 별도 작업.
