# 0183g — 승급 제작 1묶음

**0183h 재개 후 완료 — 10종20형태, 바이블20·SE/NE 시트40·1,120프레임·512px 초상60. 최종 미달0, 사용자 확인 대기.** 실제 반환 원본377장 중320장을 선택했고57후보는 미채택으로 보존했다. 초회 애니메이션 미달은42/240줄(17.5%); 최초 파일럿0183d의18/48줄(37.5%)과 대상 구성이 달라 직접적인 품질 개선의 증명으로 보지는 않는다. 0183h 추가72회/150회, 중단 전 출력 미반환2시도를 포함해도 누적379회/550회다. 집계·알파·발·경계·색·비교25장 해시는 [completion-checks.json](completion-checks.json), 형태별 결과는 [qa-summary.json](qa-summary.json)에 있다.

0183h는 누비 작업 중 비정상 종료된 상태를 보존해 재개했다. 기존 통과 원본/줄을 다시 생성하지 않았으며 누비의 미달 SE이동1줄만 교체한 뒤 파파·텅텅을 제작했다. 각 종 완료마다 영어 로컬 커밋을 남겼다. 메타데이터의 원래0183g 식별자와 시작일은 역사 기록으로 유지하고 재개 한도/시각은 manifest의 `resume_sessions`에 추가했다.

최종1,120프레임의 발오차 최대2px(허용3), 경계/외곽저알파 잡음0, 팔레트 거리 최대58.92(허용75). 대기·이동 면적spread 최대8.73%, CV3.78%, 평균RGB거리6.75, 장비색 영역 중심이동12.82px(동작별10/18px 게이트 적용)다. 자세·원근에 따른 방향별 크기 차이와 소품의 정상 가림은 합본에서 확인했다. 고글·단추 눈·빈 투구 등은 표정 변화가 작아 입·자세·빛·부상 표시를 함께 사용한다. 작은 문양/옷주름까지 완전 고정하거나 실제 게임 재생을 검증한 결과는 아니다.

다음 묶음 조언: 큰 실루엣을 먼저 바이블/대기로 고정하고, 뒷방향 도구의 화면 좌우를 첫 호출부터 명시한다. 흰 전체 후광과 재질 전체의 발광색 변화는 국소 광원으로 제한해 재생성한다. 무리·광차·곰은 한 칸의 연결 그룹으로 조립하고 초상은 얼굴 중심으로 자른다. 기존2단계 선택과 미채택/미선택 재사용 금지는 유지한다.

대상은10종20형태이며0183c의 승인된2단계 시안을 기준으로 한다. 진행 상태와 완료 종은 [PROGRESS.md](PROGRESS.md), 생성 전 색상/단순화 계획은 [PALETTE_PLAN.md](PALETTE_PLAN.md)에 있다. 완료하지 않은 종을 완료로 간주하지 않는다.

GPT internal image generation만 사용하며 모든 호출에 네이티브 투명을 요구한다. 원본·정확 프롬프트·실제 생성일·SHA256·실제 알파·거절 이유는 `generation-calls.json`,형태별 attempt QA와 `exact-prompts.json`에 보존한다. 중단 전에 반환되지 않은2개 시도는 manifest의 `interrupted_before_output`으로 별도 기록하고 호출 한도에서 보수적으로 예약한다.

0183d와 같은256칸/발232,SE·NE,대기4·이동6·공격6·스킬6·피격2·사망4,512초상3종이다. 큰 장비/분기 실루엣과 스킬의 국소 발광을 유지하고 작은 문양/입자를 단순화한다. 바이블→대기→공격·스킬→나머지 순서로 검증한다.

조립은0147/0183d의 연결 알파 영역 소유권과 줄 전체 공통 배율을 사용한다. 무리·탈것은 같은 원본 bay 안의 실체 seed를 묶되 픽셀을 자르거나 재채색하지 않는다. 연결된 이웃 프레임/모호한 입자/경계 접촉은 거절한다. 허용 후처리는 균등 Lanczos 리사이즈·배치·알파1~8 잡음 정리뿐이다. 로컬 배경 제거·형태 필터·색 보정 없음.

`sprite_sheet_qa.py`와0183d의 면적/평균색/장비위치 검사선을 재사용한다. 장비는 형태별 색상 영역의 보조지표이고 의미 인식이 아니므로 줄별 합본을 사람이 확인한다. 색상의 가장 가까운 팔레트 항목만으로 장비를 고르면 짙은 그림자가 누락되어,0183d의 넓은 재질 마스크와 같은 고정 색상 근방을 사용한다. 수치와 QA는 `qa-summary.json`,`consistency-metrics.csv`,사람확인 원본/비교판 해시는 `visual-review.json`에 있다.

최종 시트·초상과 파생 줄은 각 형태의 `assembled/`에만 둔다. `SOURCE.md`는 `tools/write_imagegen_source.py`로 생성하며 Runtime image path는 N/A다. 기존 source-only 정책 CI 미지원은 그대로이며 정책 CI PASS를 주장하지 않는다. `data/v140/unit_visual_profiles_batch1.draft.json`은 비활성 초안이고 런타임 연결은 하지 않는다.

비교/검수 화면과 안내는 로컬 `tmp/v140_promotion/batch1/REVIEW.md`에 있다. PNG는960px 이하,`tmp/.gdignore` 유지,Git 미포함이다. 실제 게임/Godot 재생은 사용자 금지로 검증하지 않는다.

```powershell
python tools/run_v140_promotion_batch1.py verify
python -m unittest discover -s tools -p test_v140_promotion_batch1.py -v
python -m unittest discover -s tools -p test_v140_promotion_pilot2_consistency.py -v
```

`finish --species <종>`은 그림 생성 없이 해당 종을 재조립한다. `next --species <종> --stage bible|idle|combat|rest`는 아직 통과하지 않았고4attempt 미만인 작업만 반환한다. 그림 호출은 이 스크립트가 아닌 동일 작업자가 GPT 내부 도구로 수행한다. SOURCE/QA는 미채택 후보도 보존하며 기존0183/0183b/0183c/0183d 이미지를 덮어쓰지 않는다.
