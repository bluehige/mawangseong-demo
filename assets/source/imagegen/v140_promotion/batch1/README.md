# 0183g — 승급 제작 1묶음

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
