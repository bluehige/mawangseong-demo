# 0183c — 14종28형태 / 2단계(과감) 콘셉트

행동은 고유 스킬에서 재설계했다. 기존 AI 재사용 제한은 폐기했다. 2단계 강도는 사용자2026-11-10 결정이며 이번28개 개별 시안은 **사용자 확인 대기**다. 모리·벙벙은 concept2의 선택된2단계4개를 그대로 참조한다. 3단계4개는 미선택·재사용 금지·삭제 금지.

- 원본 생성33회 = 최초28 + 재생성5. 불합격 원본도 보존했다. 최대70회/형태별 재생성2회 한도 준수.
- 최종28/28: 실제 알파0~255, 발232, 경계접촉0, 기본형보다 불투명 실루엣 면적1.17~2.12배.
- 모든 원본을 바이트 그대로 복사하고 SHA256을 기록했다. 파생256셀에 균등 크기조정·배치·알파1~8 정리만 적용했다.
- 직접 열람15장(모두960px 이하): 기준/기본형 합본6장 + 중간1장 + 최종128/실루엣 합본5장 + 전체보기3장.
- 생성 날짜는KST2026-11-10~11-11. SOURCE.md의 최초 생성일과 각 attempt QA/생성이력에 실제 원본 파일의 날짜를 기록했다.
- GPT internal image generation / 네이티브 투명. Runtime image path=N/A, 런타임 연결 없음. 현 정책 검사기는 source-only 출처를 지원하지 않으며 이 작업은 정책CI PASS를 주장하지 않는다.
- 애니메이션·초상·Godot·런타임assets·scripts·scenes·기존data JSON·CURRENT·push·태그·main 수정 없음.

## 시안 목록

| 형태ID | 이름 | 선택 원본 | 구현 |
|---|---|---|---|
| `kobold_scout_expedition_captain` | 원정 선장 로로 | `attempt1.png` | (다) |
| `kobold_scout_thousand_tracks` | 천 발자국 로로 | `attempt1.png` | (다) |
| `stone_sentinel_wall_colossus` | 성벽 거인 돌콩 | `attempt1.png` | (다) |
| `stone_sentinel_rolling_boulder` | 구름바위 돌콩 | `attempt1.png` | (다) |
| `war_drummer_marching_maestro` | 행진 악단장 두둠 | `attempt1.png` | (다) |
| `war_drummer_thunder_drum` | 천둥 북 두둠 | `attempt1.png` | (나) |
| `moon_tracker_full_moon_sniper` | 보름달 저격수 루미 | `attempt1.png` | (나) |
| `moon_tracker_constellation_guide` | 별무리 인도자 루미 | `attempt1.png` | (다) |
| `mimic_porter_golden_vault` | 황금 금고 미미 | `attempt1.png` | (나) |
| `mimic_porter_surprise_box` | 깜짝 상자 미미 | `attempt2.png` | (다) |
| `rat_union_cheese_knights` | 치즈 기사단 | `attempt1.png` | (다) |
| `rat_union_grand_union` | 대왕 쥐 연합 | `attempt1.png` | (나) |
| `crumpled_map_labyrinth_blueprint` | 미궁 설계도 꼬깃 | `attempt1.png` | (나) |
| `crumpled_map_paper_crane_flight` | 종이학 편대 꼬깃 | `attempt3.png` | (다) |
| `river_frog_pond_king` | 연못 대왕 퐁당 | `attempt1.png` | (나) |
| `river_frog_monsoon_singer` | 장맛비 가수 퐁당 | `attempt1.png` | (다) |
| `glue_snail_castle_snail` | 성채 달팽이 느릿 | `attempt1.png` | (나) |
| `glue_snail_rainbow_trail` | 무지개 점액 느릿 | `attempt1.png` | (다) |
| `under_bed_shadow_nightmare_captain` | 악몽 대장 쉿 | `attempt1.png` | (다) |
| `under_bed_shadow_shadow_assassin` | 그림자 자객 쉿 | `attempt2.png` | (다) |
| `candle_wisp_chandelier` | 샹들리에 녹녹 | `attempt1.png` | (나) |
| `candle_wisp_blue_soulflame` | 푸른 혼불 녹녹 | `attempt1.png` | (다) |
| `curse_doll_curse_seamstress` | 저주 재봉사 누비 | `attempt1.png` | (다) |
| `curse_doll_plush_guardian` | 봉제 수호 거인 누비 | `attempt1.png` | (다) |
| `mole_digger_drill_foreman` | 굴착 대장 파파 | `attempt1.png` | (나) |
| `mole_digger_tunnel_railway` | 땅굴 철도 파파 | `attempt1.png` | (다) |
| `hollow_armor_throne_paladin` | 옥좌의 성기사 텅텅 | `attempt1.png` | (나) |
| `hollow_armor_ghost_swordmaster` | 유령 검호 텅텅 | `attempt2.png` | (다) |

## 재생성 이력

| 형태 | 미달 | 최종 |
|---|---|---|
| 깜짝 상자 미미 | attempt1: Opaque silhouette area below1.1x base | attempt2 PASS |
| 종이학 편대 꼬깃 | attempt1: Opaque silhouette area below1.1x base / attempt2: Opaque silhouette area below1.1x base | attempt3 PASS |
| 그림자 자객 쉿 | attempt1: Opaque silhouette area below1.1x base | attempt2 PASS |
| 유령 검호 텅텅 | attempt1: Opaque silhouette area below1.1x base | attempt2 PASS |

## 근거/재확인

`generation-calls.json` 실제33개 원본·해시·날짜, `qa-summary.json` 최종28개 검사, `verification.json` 범위/초안/출처 점검, `visual-review.json` 실제15장 열람 기록. 각 폴더의 SOURCE.md는 원본과 파생셀을 정확히 한 번씩 소유한다. 프롬프트의 정확한 원문은 exact-prompts.json, 파생셀 처리는 assembled/*.processing.txt에 있다.

`python tools/run_v140_promotion_concept3.py verify`는 생성 없이 관련 요구사항만 확인한다. `finish`는 출처/프로필/비교판을 조립하며 시각확인 상태를 PENDING으로 다시 설정하므로 과거 열람 기록과 구별해야 한다. 이전 concept2 도구의 finish/update-design은 역사 제작용으로 재실행하지 않는다.

비교판은 `tmp/v140_promotion/concept3/REVIEW.md`. 종별14장과32형태 전체보기3장이 있다. tmp는Git 제외이며 .gdignore를 유지한다. 다음: **사용자 시안 확인 대기**.
