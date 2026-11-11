# 0183f — 계약4종8형태 제작

돌콩·두둠·루미·미미의 승인된 concept3 2단계 시안을 제작한다. [PROGRESS.md](PROGRESS.md)는 종별 완료·생성·미달·재생성·남은 종 기록이며, [PALETTE_PLAN.md](PALETTE_PLAN.md)는 첫 생성 전 색상/단순화 계획이다. [32형태 전체 색상표](../batch1/PALETTE_PLAN.md)는 기존 그림 재채색 없이 분포를 대조한다.

GPT internal image generation만 이 작업자가 호출하며 모든 호출은 native transparent_background=true다. 실제 알파0/불투명 몸체를 검사하고 원본은 바이트 그대로 보존한다. 원본/정확 프롬프트/SHA/QA/거절 사유/receipts와 SOURCE.md를 동반한다. SOURCE는 tools/write_imagegen_source.py를 재사용하며 Runtime image path는 N/A다.

0183d/0183g와 같은 칸256, 발232, SE/NE 대기4·이동6·공격6(예비2/타격1/후딜3)·스킬6·피격2·퇴장4, 초상512 기본/승리/부상이다. 바이블→대기→공격/스킬→나머지 순서로 큰 실루엣을 고정한다. 작은 장식/입자와 공격 폭을 줄이고 원본의 넓은 여백·국소 발광·명시적 뒷방향 장비 좌우를 첫 호출부터 요구한다. 스킬 F3/F4에서는 기존 발광점만 강화한다.

공용 tools/run_v140_promotion_batch1.py 및 run_v140_promotion_pilot2.py의 연결 알파 소유권·같은 줄 공통 배율·일관성 검사선을 그대로 사용한다. 허용 후처리는 균등 Lanczos 리사이즈/배치와 alpha1~8 미세 잡음 정리뿐이다. 로컬 배경 제거·재채색·형태 필터 없음. 장비색 영역은 의미 인식이 아닌 보조지표라 프레임 합본을 사람이 확인하고 원본 SHA와 함께 기록한다.

총230회, 줄당 최초+재생성3회 한도다.430분 이후 새 종을 시작하지 않고 진행 중인 종을 마무리해 partial로 보고한다. 종마다 영어 로컬 커밋을 남긴다. 프로필은 data/v140/unit_visual_profiles_batch2.draft.json의 enabled=false 초안이며 게임 연결/Godot 실행은 하지 않는다. 기존 source-only 정책CI 미지원은 런타임 등록으로 우회하지 않는다.

비교 화면은 로컬 tmp/v140_promotion/batch2/REVIEW.md, 완료 후 전체32형태128px 보기는 tmp/v140_promotion/all32-overview-*.png에 둔다. 모든 직접 확인/비교판은960px 이하, tmp/.gdignore 유지, Git 미포함이다.

```powershell
python tools/run_v140_promotion_batch2.py next --species stone_sentinel --stage bible
python tools/run_v140_promotion_batch2.py finish --species stone_sentinel
python tools/run_v140_promotion_batch2.py verify
python tools/run_v140_promotion_batch2.py complete
```

이 도구는 이미지 생성기를 호출하지 않는다. 현재 단계에서 통과하지 않았고4attempt 미만인 항목만 next로 준비하며, 이미 통과한 원본은 다시 만들지 않는다. 비활성 초안과 최종 assembled 시트/초상은 source 아래에만 저장한다.
