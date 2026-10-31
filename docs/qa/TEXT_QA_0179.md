# 0179 다국어 텍스트 자동 검수

명령: `python -X utf8 tools/text_qa.py --runtime-json tmp/v133_0179/1280x720/result.json --report docs/qa/TEXT_QA_0179.md`

문자열 54,320개 / 258파일 / 언어 {'ko': 17727, 'en': 18297, 'zh_CN': 18296}. 확정 오류 0건, 판단 후보 1432건.

동적 수식 렌더: PASS: 180 actual formatter samples. 식량과 꾸밈 평가 외 골드·보석 등에서 등호·산술 연산을 함께 쓰는 포맷 문자열은 전수 검색에서 발견되지 않았다.

전체 JSON 표시문·대사·UI·튜토리얼·알림, GDScript 내 ko/en/zh 직접 문구, 업적 CSV를 수집한다. 메타데이터도 보수적으로 포함한다. 번역 키·형식 토큰의 일치는 기존 전수 검사와 함께 검증한다. 숫자식은 정적 식 검사와 실제 MonsterFoodService 렌더 검사를 병행한다. `%s` 등 올바른 런타임 토큰 자체는 잔여 오류가 아니다.

맞춤법·자유문 조사·문체·번역 자연스러움은 규칙 기반 후보 탐지이며 완전한 언어학적 교정 보증이 아니다. 긴 문구는 실제 줄바꿈·페이지·스크롤 검증과 구분한다. 말투와 의도적인 반복은 자동 수정하지 않는다.

| 항목 | 위치 | 전 | 후/판정 |
|---|---|---|---|
| 정산식·3언어 | MonsterFoodService.lines / v130r_map_ui | 30 + 15 − 3 = 30 / 창고 30 | 30 + 15 − 3 = 42 → 창고 한도 30 · 보관 30 / 12 버려짐 |
| 식량 용어·3언어 | 같은 패널의 초과 안내 | 초과 소실 / lost / 损失 | 버려짐 / discarded / 丢弃; 유지비·upkeep·维护费 유지 |
| 꾸밈 평가식·3언어 | PlotDecorationSession.appraisal_text | 성장 20 + 꾸밈 2/10 | 성장 20 + 꾸밈 2 (최대 10); 점수를 나누는 식으로 오독 방지 |

## 자동 탐지 결과 — 문체 판단은 미수정

| 항목 | 위치 | 전 | 후/판정 |
|---|---|---|---|
| 중복 문장부호 | data/dungeon_quarter/wall_asset_catalog.json:/structural_wall_sets/cave_v2_boundary_v3/edge_segments/S/alias_reason [ko] | N怨?S??媛숈? ?붾㈃ 異?蹂몄껜瑜?怨듭쑀?섍퀬 ?욊?由??⑹꽦痢듬쭔 ?ㅻⅤ?? | 사용자 판단 |
| 원문/한자 혼입 | data/dungeon_quarter/wall_asset_catalog.json:/structural_wall_sets/cave_v2_boundary_v3/edge_segments/S/alias_reason [ko] | N怨?S??媛숈? ?붾㈃ 異?蹂몄껜瑜?怨듭쑀?섍퀬 ?욊?由??⑹꽦痢듬쭔 ?ㅻⅤ?? | 사용자 판단 |
| 중복 문장부호 | data/dungeon_quarter/wall_asset_catalog.json:/structural_wall_sets/cave_v2_boundary_v3/edge_segments/W/alias_reason [ko] | E? W??媛숈? ?붾㈃ 異?蹂몄껜瑜?怨듭쑀?섍퀬 ?욊?由??⑹꽦痢듬쭔 ?ㅻⅤ?? | 사용자 판단 |
| 원문/한자 혼입 | data/dungeon_quarter/wall_asset_catalog.json:/structural_wall_sets/cave_v2_boundary_v3/edge_segments/W/alias_reason [ko] | E? W??媛숈? ?붾㈃ 異?蹂몄껜瑜?怨듭쑀?섍퀬 ?욊?由??⑹꽦痢듬쭔 ?ㅻⅤ?? | 사용자 판단 |
| 중복 문장부호 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/connected_portal_frames/reason [ko] | ?怨뚭퍙 ??ъ쨮??疫꿸퀡???怨밴묶???袁⑹읈 ?⑤벉媛???? ?猿딇뀑 ?얜챸??? 筌뤿굞???????삵닏??븍뱜揶쎛 ??덈뮉 筌띾벊肉??뺤춸 癰귢쑬猷??癒?텦??곗쨮 ??됱뒠??뺣뼄. | 사용자 판단 |
| 원문/한자 혼입 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/connected_portal_frames/reason [ko] | ?怨뚭퍙 ??ъ쨮??疫꿸퀡???怨밴묶???袁⑹읈 ?⑤벉媛???? ?猿딇뀑 ?얜챸??? 筌뤿굞???????삵닏??븍뱜揶쎛 ??덈뮉 筌띾벊肉??뺤춸 癰귢쑬猷??癒?텦??곗쨮 ??됱뒠??뺣뼄. | 사용자 판단 |
| 중복 문장부호 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/socket_placeholder_pillars/reason [ko] | ?紐껋쨮 ??뱄폒 ??????닌듼쒑린?꾨궢 ?얜떯????關?뉓눧?깆뵠筌???ъ쨮 ??븍궦??繹먥뫀?嚥??怨???甕?鈺곌퀡??癒?퐣 ??뽰뇚??뺣뼄. | 사용자 판단 |
| 원문/한자 혼입 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/socket_placeholder_pillars/reason [ko] | ?紐껋쨮 ??뱄폒 ??????닌듼쒑린?꾨궢 ?얜떯????關?뉓눧?깆뵠筌???ъ쨮 ??븍궦??繹먥뫀?嚥??怨???甕?鈺곌퀡??癒?퐣 ??뽰뇚??뺣뼄. | 사용자 판단 |
| 중복 문장부호 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/freestanding_wall_objects/reason [ko] | ??끸뵲 獄쏅뗀??癒?궢 ?ル굝??疫꿸퀡維????釉???袁⑷쉐???關?뉓눧?깆뵠??獄쏆꼶??鈺곌퀡???닌듼쒑린?뚯몵嚥??????????용뼄. | 사용자 판단 |
| 원문/한자 혼입 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/freestanding_wall_objects/reason [ko] | ??끸뵲 獄쏅뗀??癒?궢 ?ル굝??疫꿸퀡維????釉???袁⑷쉐???關?뉓눧?깆뵠??獄쏆꼶??鈺곌퀡???닌듼쒑린?뚯몵嚥??????????용뼄. | 사용자 판단 |
| 중복 문장부호 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/closed_emblem_panels/reason [ko] | ?얜챷堉????釉???袁⑷쉐??甕곗????흭 ?닌듼??怨뚭퍙?봔揶쎛 ?袁⑤빍?? | 사용자 판단 |
| 원문/한자 혼입 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/closed_emblem_panels/reason [ko] | ?얜챷堉????釉???袁⑷쉐??甕곗????흭 ?닌듼??怨뚭퍙?봔揶쎛 ?袁⑤빍?? | 사용자 판단 |
| 중복 문장부호 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/temporary_wall_masks/reason [ko] | mask 00~15揶쎛 ??쇱젫 獄쎻뫚堉?퉪?癰궰?類ㅼ뵠 ?袁⑤빒 揶쏆늿? ?袁⑸뻻 ???筌왖??獄쏆꼶???뺣뼄. | 사용자 판단 |
| 원문/한자 혼입 | data/dungeon_quarter/wall_asset_catalog.json:/quarantined_legacy_groups/temporary_wall_masks/reason [ko] | mask 00~15揶쎛 ??쇱젫 獄쎻뫚堉?퉪?癰궰?類ㅼ뵠 ?袁⑤빒 揶쏆늿? ?袁⑸뻻 ???筌왖??獄쏆꼶???뺣뼄. | 사용자 판단 |
| 중복 문장부호 | data/localization/ui_en.json:/messages/%s을(를) Lv.%d로 강화했습니다. 체력 +80, 배치 한도 +1. [en] | Upgraded %s to Lv.%d. HP +80, deployment limit +1. | 사용자 판단 |
| 중복 문장부호 | data/localization/ui_en.json:/messages/• ???<br>  잠김 · %s [en] | • ???<br>  Locked · %s | 사용자 판단 |
| 중복 문장부호 | data/localization/ui_zh_cn.json:/messages/• ???<br>  잠김 · %s [zh_CN] | • ???<br>  未解锁 · %s | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v122_stage10_ui.json:/locales/ko/settings.preview.current_text_size [ko] | 현재 글자 크기  {{percent}}% | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v122_stage10_ui.json:/locales/ko/tutorial.practice.progress [ko] | {{current}} / {{total}} 단계 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.castle_management_grade_e_32_18_map_preview_1 [ko] | 성 관리  ·  E등급 32×18  ·  맵 반영 1단계 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.drag_pan_wheel_zoom_shift_wheel_horizontal_ctrl_wheel_vertical_f_full_ [ko] | 드래그: 화면 이동   ·   휠: 확대/축소   ·   Shift+휠: 좌우 이동   ·   Ctrl+휠: 상하 이동   ·   F: 전체   ·   2: 기본   \|   칸 %d×%d | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.drag_cards_to_glowing_posts_drop_to_swap_drag_out_to_remove [ko] | 카드 → 빛나는 수비 칸  ·  겹치면 교체  ·  밖으로 끌면 해제 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.deployed_d_d_recruited_d [ko] | 배치 %d / %d  ·  합류 %d | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.food_d_d_day [ko] | 식량 %d (−%d/일) | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.hp_d_atk_d_def_d [ko] | 체력 %d   공격 %d   방어 %d | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.day_d_grade_s [ko] | DAY %d  ·  %s등급 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.start_day_d_with_the_current_deployment [ko] | 현재 배치로 DAY %d 전투 시작 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.area_of_effect_s_tile_radius [ko] | 영향 범위  반경 %s칸 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.area_of_effect_inside_facility [ko] | 영향 범위  시설 내부 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.area_of_effect_entire_castle [ko] | 영향 범위  성 전체 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.day_d_wave_d_d_enemies_d [ko] | DAY %d · 웨이브 %d/%d · 남은 적 %d | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.throne_d_d_gold_stolen_d_s [ko] | 옥좌 %d/%d  ·  금고 손실 %d  ·  %s | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.d_1fs [ko] | ×%d  %.1f초 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.food_d_income_d_upkeep_d_d_storage_d [ko] | 식량 %d + 수입 %d − 유지비 %d = %d<br>→ 창고 한도 %d · 보관 %d | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.unpaid_d_hungry_next_battle_atk_20_no_recovery_nest_healing [ko] | 미지급 %d · 굶주림: 다음 전투 공격 −20%% / 회복 둥지 회복 불가 | 사용자 판단 |
| 띄어쓰기 후보 | data/localization/v130r_map_ui.json:/locales/ko/map.d_food_lost_beyond_storage_capacity [ko] | 창고 한도 초과: 식량 %d 버려짐 | 사용자 판단 |
| 띄어쓰기 후보 | data/regular_version/update3/events.json:/eve_leon_oath_front/day_info_overrides/compact_management_summary [ko] | 레온 결전 전야 · {{heart_name}} · {{duo_name}} · {{operation_name}} 점검. | 사용자 판단 |
| 띄어쓰기 후보 | data/regular_version/update3/events.json:/eve_leon_oath_front/dialogue_templates/7/text [ko] | {{operation_name}}의 결과로 {{operation_result}} 효과가 예약됐습니다. 장부와 배치에 모두 반영했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | data/regular_version/update3/events.json:/eve_selen_purification_front/day_info_overrides/compact_management_summary [ko] | 셀렌 결전 전야 · {{heart_name}} · {{duo_name}} · {{operation_name}} 점검. | 사용자 판단 |
| 띄어쓰기 후보 | data/regular_version/update3/events.json:/eve_selen_purification_front/dialogue_templates/7/text [ko] | {{operation_name}}의 결과로 {{operation_result}} 효과가 예약됐습니다. 최종 점검표에도 반영될 겁니다. | 사용자 판단 |
| 띄어쓰기 후보 | data/regular_version/update3/events.json:/eve_roman_repossession_front/day_info_overrides/compact_management_summary [ko] | 로만 결전 전야 · {{heart_name}} · {{duo_name}} · {{operation_name}} 결산. | 사용자 판단 |
| 띄어쓰기 후보 | data/regular_version/update3/events.json:/eve_roman_repossession_front/dialogue_templates/7/text [ko] | {{operation_name}}의 결과로 {{operation_result}} 효과가 예약됐습니다. 최종 비용 계산에도 반영했습니다. | 사용자 판단 |
| 식량 용어 통일 | data/story/v122_main/day_30.json:/scenes/12/cues/14/text_ko [ko] | 받습니다. 그리고 식비도 냅니다. | 사용자 판단 |
| 식량 용어 통일 | data/story/v122_main/day_30.json:/scenes/12/cues/15/text_ko [ko] | 식비가 더 크면 어떡해? | 사용자 판단 |
| 알 수 없는 플레이스홀더 | data/v130r/start_flow.json:/ko/name_rules [ko] | 1~12자 · < > : { } [ ] / \ \| " * ? 및 제어 문자 사용 불가 | 사용자 판단 |
| 띄어쓰기 후보 | data/v130r/start_flow.json:/ko/name_keys [ko] | Enter · 이름 확정     Tab · 다음 항목 | 사용자 판단 |
| 알 수 없는 플레이스홀더 | data/v130r/start_flow.json:/en/name_rules [en] | 1–12 characters · No < > : { } [ ] / \ \| " * ? or control characters | 사용자 판단 |
| 알 수 없는 플레이스홀더 | data/v130r/start_flow.json:/zh_CN/name_rules [zh_CN] | 1～12个字符 · 禁用 < > : { } [ ] / \ \| " * ? 及控制字符 | 사용자 판단 |
| 식량 용어 통일 | data/v130r/story/join_scenes.json:/scenes/32/cues/3/text [ko] | 목걸이 뼈는 식비에서 공제해도 됩니까? | 사용자 판단 |
| 식량 용어 통일 | data/v130r/story/join_scenes.json:/scenes/32/cues/3/line [ko] | [골딘\|계산]: 목걸이 뼈는 식비에서 공제해도 됩니까? | 사용자 판단 |
| 띄어쓰기 후보 | scripts/achievements/AchievementScreen.gd:line:66 [ko] | 돌아가기  ·  ESC | 사용자 판단 |
| 띄어쓰기 후보 | scripts/combat/CrownCommandRuntime.gd:line:42 [ko] | 왕명 표식 · %s (%s). | 사용자 판단 |
| 띄어쓰기 후보 | scripts/combat/CrownFacilityRuntime.gd:line:57 [ko] | 수리 %d · 방호 8초 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/combat/CrownFacilityRuntime.gd:line:54 [ko] | 왕성 긴급 판금: %s HP %d 수리 · 8초 피해감소30%%, 톡톡5초 이동-25%%. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/combat/CrownFlameRuntime.gd:line:103 [ko] | 삼색 마왕화 · %s · 마나 %d · %d명 · 전투 %d/2회 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/combat/CrownMobilityRuntime.gd:line:178 [ko] | 왕관 긴급전령 실제 도착 · %s 6초 이동·공격·상태 저항 지원. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/combat/NativeObjectiveRuntime.gd:line:242 [ko] | 1층 의회 금고 · %s %d 손실%s. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/combat/NativeObjectiveRuntime.gd:line:364 [ko] | 전령 가방 실제 도달 · %s %d 회수, 같은 손실 재환불 없음. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/combat/RoyalSupportRuntime.gd:line:79 [ko] | 우산 구조: %s 쓰러짐 1회 방지 · HP 1 유지(원피해 %d 무효). | 사용자 판단 |
| 띄어쓰기 후보 | scripts/combat/SingleFloorSupportRuntime.gd:line:91 [ko] | 거미실 통과: %s · %.0f%% 둔화 %.0f초. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/core/CampaignSaveBundleGuard.gd:line:10 [ko] | 기존 저장 파일을 읽을 수 없습니다: %s (오류 %d) | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:53 [ko] | 吏?먰븯吏 ?딅뒗 wall catalog schema_version?낅땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:60 [ko] | assets??Dictionary?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:63 [ko] | join_profiles??Dictionary?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:66 [ko] | structural_wall_sets??Dictionary?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:69 [ko] | boundary_marker_sets??Dictionary?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:80 [ko] | V2 ?곌껐遺???꾩쟾 怨듬갚?대ŉ 援ы삎 portal/socket marker ?명듃瑜??쒖꽦?뷀븷 ???놁뒿?덈떎. | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:80 [ko] | V2 ?곌껐遺???꾩쟾 怨듬갚?대ŉ 援ы삎 portal/socket marker ?명듃瑜??쒖꽦?뷀븷 ???놁뒿?덈떎. | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:85 [ko] | ?쒖꽦 援ъ“踰??명듃媛 ?놁뒿?덈떎: %s | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:85 [ko] | ?쒖꽦 援ъ“踰??명듃媛 ?놁뒿?덈떎: %s | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:91 [ko] | 援ъ“踰??명듃媛 ?섎굹 ?댁긽 ?꾩슂?⑸땲?? | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:91 [ko] | 援ъ“踰??명듃媛 ?섎굹 ?댁긽 ?꾩슂?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:107 [ko] | %s ?명듃??Dictionary?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:112 [ko] | %s??join profile???놁뒿?덈떎: %s | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:121 [ko] | %s??decorative_fallback=false?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:123 [ko] | %s??connected opening? empty?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:125 [ko] | %s??marker_set??媛吏????놁뒿?덈떎. | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:125 [ko] | %s??marker_set??媛吏????놁뒿?덈떎. | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:127 [ko] | %s??臾명?? 留듭씠 紐낆떆??蹂꾨룄 ?먯궛留??덉슜?⑸땲?? | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:127 [ko] | %s??臾명?? 留듭씠 紐낆떆??蹂꾨룄 ?먯궛留??덉슜?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:134 [ko] | %s??edge_segments??Dictionary?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:148 [ko] | %s??vertices??Dictionary?ъ빞 ?⑸땲?? | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:202 [ko] | %s/%s 援ъ“ edge媛 ?놁뒿?덈떎. | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:207 [ko] | %s/%s媛 李몄“?섎뒗 ?먯궛???놁뒿?덈떎: %s | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:207 [ko] | %s/%s媛 李몄“?섎뒗 ?먯궛???놁뒿?덈떎: %s | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:213 [ko] | %s/%s???욌뮘 layer媛 ?섎せ?섏뿀?듬땲?? | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:213 [ko] | %s/%s???욌뮘 layer媛 ?섎せ?섏뿀?듬땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:216 [ko] | %s ?먯궛? Dictionary?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:221 [ko] | %s/%s??edge_segment?ъ빞 ?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:223 [ko] | %s??%s 諛⑺뼢 異??먯궛???꾨떃?덈떎. | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:223 [ko] | %s??%s 諛⑺뼢 異??먯궛???꾨떃?덈떎. | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:225 [ko] | %s???붾㈃ 異뺤씠 %s 諛⑺뼢怨?留욎? ?딆뒿?덈떎. | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:225 [ko] | %s???붾㈃ 異뺤씠 %s 諛⑺뼢怨?留욎? ?딆뒿?덈떎. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:225 [ko] | %s???붾㈃ 異뺤씠 %s 諛⑺뼢怨?留욎? ?딆뒿?덈떎. | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:247 [ko] | %s?먯꽌 %s瑜?怨듭쑀?섎뒗 諛⑺뼢? 湲곗? ?섎굹? 紐낆떆??alias媛 ?꾩슂?⑸땲?? | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:247 [ko] | %s?먯꽌 %s瑜?怨듭쑀?섎뒗 諛⑺뼢? 湲곗? ?섎굹? 紐낆떆??alias媛 ?꾩슂?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:255 [ko] | %s/%s alias ?좎뼵???섎せ?섏뿀?듬땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:270 [ko] | %s??%s 諛⑺뼢蹂?vertex ?щ’???놁뒿?덈떎. | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:270 [ko] | %s??%s 諛⑺뼢蹂?vertex ?щ’???놁뒿?덈떎. | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:278 [ko] | %s/%s/%s vertex ?먯궛???놁뒿?덈떎. | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:287 [ko] | %s/%s/%s??vertex ??븷???섎せ?섏뿀?듬땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:289 [ko] | %s orientation_key媛 ?щ’怨??ㅻ쫭?덈떎. | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:289 [ko] | %s orientation_key媛 ?щ’怨??ㅻ쫭?덈떎. | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:291 [ko] | %s???곌껐 諛⑺뼢???щ’怨??ㅻ쫭?덈떎. | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:291 [ko] | %s???곌껐 諛⑺뼢???щ’怨??ㅻ쫭?덈떎. | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:294 [ko] | %s/%s???????녿뒗 諛⑺뼢 ?щ’???덉뒿?덈떎: %s | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:294 [ko] | %s/%s???????녿뒗 諛⑺뼢 ?щ’???덉뒿?덈떎: %s | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:400 [ko] | %s edge?먮뒗 connector? anchor媛 ?꾩슂?⑸땲?? | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:400 [ko] | %s edge?먮뒗 connector? anchor媛 ?꾩슂?⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:406 [ko] | %s edge anchor????connector???뺥솗??以묒젏?댁뼱???⑸땲?? | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:406 [ko] | %s edge anchor????connector???뺥솗??以묒젏?댁뼱???⑸땲?? | 사용자 판단 |
| 중복 문장부호 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:409 [ko] | %s edge connector 湲몄씠媛 0?낅땲?? | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:409 [ko] | %s edge connector 湲몄씠媛 0?낅땲?? | 사용자 판단 |
| 원문/한자 혼입 | scripts/dungeon_quarter/WallAssetCatalog.gd:line:413 [ko] | %s edge connector媛 2:1 ?깃컖 異뺢낵 留욎? ?딆뒿?덈떎. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:543 [ko] | DAY %d 침입이 시작되었습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:986 [ko] | %s 준비: 전장의 노란 %s 표시를 클릭하면 즉시 발동합니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:1194 [ko] | 전술 명령: %s · 대상 %s. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:1717 [ko] | %s의 %s 발동: %s. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:1756 [ko] | 카운터 조합 상한으로 %s 증원을 보류했습니다: %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:2066 [ko] | 검수 완료: %s 기능이 5초간 멈춥니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:2315 [ko] | 자산 동결 예고: %s · 1초 안에 로만에게 피해 50을 주세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:2333 [ko] | 자산 동결 완료: %s 기능이 5초간 멈춥니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:2403 [ko] | 긴급 예산: 보호막 %d · 주변 길드 병력 HP 12 회복. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:2454 [ko] | 조합 threat %.2f가 상한 %.2f 초과 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:2827 [ko] | 전투 연금술사가 %s 위치에 0.8초 산성 용액 예고를 표시했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:3206 [ko] | %s 부채 %d/%d · %s 사용. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:3221 [ko] | %s 부채 3중첩 폭주: 방 피해 %d · %.1f초 무력화%s. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:3232 [ko] | %s의 부채 표식이 %s 정화로 해제됐습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:3383 [ko] | %s의 야전 응급처치: %s의 체력을 %d 회복했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:4742 [ko] | 레온 기술: 최후의 맹세 %d회 · 회복 %d · 방어막 %.1f초 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:4747 [ko] | 로만 기술: 보급 지휘 %d회 · 회복 %d · 방어 보급 %d회 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:5185 [ko] | %s가 마왕성 심장실에 %d 피해. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:5608 [ko] | %s가 %s에게 %d 피해. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:5668 [ko] | 레온의 정화 파동: %d명의 회복과 보호막 효율을 %.0f%% 낮춥니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:5728 [ko] | 레온의 결투 반격이 %s에게 %d 피해. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:5735 [ko] | 레온 적응: %s · 전술 발동 %d회 · 반격 피해 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6031 [ko] | DAY %d 방어 성공. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6107 [ko] | 격퇴한 적: %d / 탈출: %d / 스폰: %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6109 [ko] | 잔여 전력: HP %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6119 [ko] | 마왕성 체력: %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6609 [ko] | 고블린이 날붙이 베기로 %d 피해. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6699 [ko] | 모리의 포자가 %s의 체력을 %d 회복했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6781 [ko] | 루미가 %s에게 달빛 표식을 남겨 %d 피해를 줬습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6794 [ko] | 루미가 달향을 쫓아 %s에게 %d 피해를 줬습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6930 [ko] | 실키 응급 실밥 · %s · 보호막 %d%s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:6971 [ko] | 왕관 젤 방호 · 같은 방 %d명 · %.0f초 피해 감소 %.0f%% · 푸딩 대신 흡수 %.0f%% | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:7375 [ko] | 톡톡의 갑각 돌진: %s에게 %d 피해, 방어력 -%d(%.1f초). | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:7410 [ko] | 톡톡이 %s을(를) %d 수리했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/CombatSceneController.gd:line:7673 [ko] | 화염구가 %s에게 %d 피해. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:2189 [ko] | 포식 심장 액티브: %s 방을 5초 동안 삼킵니다. 왕좌 HP -35. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:2693 [ko] | 포식 심장: 충전 %d/100 · 파동 %d/3 · 보너스 악명 %d/9 · 파동 피해 %d · 왕좌 소모 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:2698 [ko] | 몽등 심장: 충전 %d/100 · 목표 변경 %d · 원래 목표 복귀 %d · 경로 재생성 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:2702 [ko] | 석골 심장: 충전 %d/100 · 액티브 %s · 피해 감소 %d · 수리 추가 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:2901 [ko] | 통로 %s 양끝 연결 %d개. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:2943 [ko] | 목표 후보 %d/%d 선택: %s -> %s. 통로 배치로 확정하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3126 [ko] | %s - %s 연결을 끊었습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3130 [ko] | %s - %s 연결 해제. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3135 [ko] | %s와 %s 사이에 끊을 직접 연결이 없습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3153 [ko] | %s - %s 사이 통로를 삭제했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3157 [ko] | %s - %s 통로 삭제. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3258 [ko] | %s와 %s 사이에 통로 후보를 만들었지만 연결을 확인해야 합니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3263 [ko] | %s -> %s 연결 완료. 이어서 다음 방을 클릭하거나 저장하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3268 [ko] | %s -> %s 연결됨. 저장 전 표시된 오류를 확인하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3310 [ko] | 수동 통로 %s 배치: %s -> %s. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3337 [ko] | 통로 %s 삭제. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:3435 [ko] | %d/%d: %s -> %s, 위치 %d,%d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:5193 [ko] | DAY %02d / %02d · 마왕성 %d/4 %s · %s<br>%d회차 · 발견 엔딩 %d/%d · %s · 자동 저장 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:6211 [ko] | 지역 사건 · %s: %s → %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:6399 [ko] | 깃발 HP %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:6401 [ko] | 방어 보상  금화 %d · 식량 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:6416 [ko] | DAY %d 전초기지 방어전 결산: %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:6447 [ko] | 3차 첫 진입 초대장으로 %s 전선을 해금했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:7883 [ko] | %d회차 대응 교리 확정: %s · %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:7901 [ko] | %d회차 마왕 칙령 확정: %s · %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:8006 [ko] | 도전 인장 달성: %s · 악명 +%d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:8419 [ko] | 의회 표결 확정 · %s · %s · %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:8520 [ko] | DAY %d 전투 전에 의회 지역을 선택하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:8531 [ko] | DAY %d 전투 전에 의회 필수 결정을 확정하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:8671 [ko] | 마왕성 진화: %d단계 %s · 구역 %d · 시설 Lv.%d · 신규 %d곳 (castle_evolution_stage_%02d) | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:8748 [ko] | 구역 %d · 시설 Lv.%d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:8817 [ko] | DAY %d 전투 전에 원정 계획 하나를 확정하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:9050 [ko] | 결전 전야 · 심장 %s · 합동기 %s · 작전 %s · %s 관계 %d. %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:9503 [ko] | 지역 헌장 정산 · %s · %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:9614 [ko] | DAY %d 결산 전에 의회 지역을 선택하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:9625 [ko] | DAY %d 의회 필수 결정을 먼저 확정하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:9663 [ko] | DAY %d 최종 준비를 확정했습니다. 전투 없이 결산으로 이동합니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:10052 [ko] | DAY %d 최종 공성전 완료 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:10070 [ko] | 계승: %s 변경 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:10315 [ko] | DAY %d 최종 공성전을 다시 준비합니다. 왕좌 체력을 완전히 복구했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:10850 [ko] | DAY %02d 방어 적용 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:11573 [ko] | %s은(는) DAY 1 튜토리얼에서 %s 고정입니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:12349 [ko] | DAY %d 일정은 Stage 04 대마왕성 강화를 완료한 뒤 진행할 수 있습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:12353 [ko] | DAY %d 최종 공성전은 DAY 29의 배치·시설·지침 점검을 확정한 뒤 시작할 수 있습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:12363 [ko] | DAY %d 방어 일정이 없습니다. 관리 화면에서 현재 일정을 확인하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:12370 [ko] | DAY %d 전투 전에 몬스터 한 명의 전술 특화를 선택하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:12374 [ko] | DAY %d 전투는 첫 승급을 완료한 뒤 시작할 수 있습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:12378 [ko] | DAY %d 전투는 Stage 02 심사에 필요한 금화 720·악명 720을 보유한 뒤 시작할 수 있습니다. 심사 시 차감되지 않습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:12709 [ko] | 달빛 냄새 추격 발동 · 표식 대상에게 합계 %d 피해를 주고 방어를 낮췄습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:13262 [ko] | DAY %d 해금 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:13273 [ko] | 유대 %d 필요 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:13301 [ko] | %s 후보 / %s / %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:13868 [ko] | DAY %d 방어전을 다시 준비합니다. 왕좌 체력을 완전히 복구했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:14276 [ko] | %s에 %s 미리보기. 경로 영향을 확인한 뒤 건설 확정을 누르세요. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:14532 [ko] |  기존 %s 위치는 빈 슬롯으로 바뀌었습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:14657 [ko] | 체력 %d / 몬스터 %d명 배치. 이 방에 배치된 아군은 인접 방 방어 중에도 공격 +%d%%, 받는 피해 -%d%%. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:14674 [ko] | 체력 %d / 몬스터 %d명 배치. 도둑은 이 방을 목표로 이동합니다. 5초 방치되면 금화 100을 잃습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:14692 [ko] | 체력 %d / 몬스터 %d명 배치. 내부 초당 %.1f, 배치 아군이 인접 방에서 싸울 때 초당 %.1f 회복합니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:14709 [ko] | 체력 %d / 몬스터 %d명 배치. 이 방과 영향 범위의 적 이동 -%d%%, 해당 적에게 아군 피해 +%d%%. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:14726 [ko] | 체력 %d / 몬스터 %d명 배치. 현재 성 단계에서 모든 아군이 받는 피해 -%d%%. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:15038 [ko] | 이 방에는 %s 지침을 적용할 수 없습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:15061 [ko] | %s · %s 적용 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:16168 [ko] | 왕국 공병이 %s 기능을 %.0f초간 무력화했습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:16322 [ko] | %s: 내부 초당 %.1f·인접 방 초당 %.1f 회복 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:16544 [ko] | %s → %s · %s %d명 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/GameRoot.gd:line:16612 [ko] | %s · %s 배치 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/ManagementSceneController.gd:line:34 [ko] | DAY %02d · 침입 정보 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/ManagementSceneController.gd:line:65 [ko] | DAY %02d · 침입 %d명 · 배치 변경 잠금 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/ManagementSceneController.gd:line:167 [ko] | 예비 %d · 지원 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/ManagementSceneController.gd:line:446 [ko] | 이점: %s · 대가: %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/ManagementSceneController.gd:line:458 [ko] | %s · %s 예상<br>찬 %d · 수 %d · 반 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/ManagementSceneController.gd:line:539 [ko] | 체력 %s · 배치 %d/%d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/ManagementSceneController.gd:line:631 [ko] | 연결로 · DAY %02d 해금 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/game/ManagementSceneController.gd:line:1251 [ko] | 최종 진화 완료  ·  %s  \|  %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/DefenseGrayboxView.gd:line:137 [ko] | 성 관리  /  회색 박스 2차 · 방어선과 건물 크기 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/DefenseGrayboxView.gd:line:138 [ko] | 1.3.0  ·  사용자 확인 대기 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/DefenseGrayboxView.gd:line:142 [ko] | %s  \|  등급 E  \|  %d × %d칸  \|  요청 8개 / 배치 %d개 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/DefenseGrayboxView.gd:line:143 [ko] | 몬스터 1마리 = 1칸   ·   길 / 다리 폭 2칸 = 2마리 나란히   ·   용암 수로 폭 2칸 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/DefenseGrayboxView.gd:line:145 [ko] | 드래그: 같은 구역 안에서 이동    ESC: 취소    A: (가)    B: (나)    수로·고정 다리·주 도로를 막는 배치는 거부 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/DefenseGrayboxView.gd:line:210 [ko] | 다리2a → 옥좌  /  다리2b → 금고 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/DefenseGrayboxView.gd:line:210 [ko] | 배치된 문 %d / %d 연결 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/DefenseGrayboxView.gd:line:210 [ko] | 수로 위 건물·길 0  /  떨어진 길 0 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/PlotDecorationSession.gd:line:120 [ko] | %s<br>평가 %d = 성장 %d + 꾸밈 %d (최대 10)<br>전투 효과 없음 · 부지 확장은 기존 승급 조건 유지 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/map_builder/PlotDecorationSession.gd:line:126 [ko] | 성 등급 %s · 위압감 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/campaign/Update2SeededCampaignService.gd:line:91 [ko] | DAY %d 웨이브 후보가 2개 미만입니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/chronicle/ChronicleService.gd:line:147 [ko] | 유대 각 %d · 개인 기억 각 %d · %d일 동시 출전 · 역할 합동 %d회 · 합동 기억 확인 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/crown/SupportMasteryRuntime.gd:line:86 [ko] | 왕관 숙련 %d · 필요 2 · %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/endings/EndingConditionEvaluator.gd:line:144 [ko] | %s의 %s 조건은 비어 있지 않은 배열이어야 합니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/hearts/HeartAutoProfilePolicy.gd:line:20 [ko] | %s: %s 값이 없습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/monsters/GrowthSupportFeedbackRuntime.gd:line:40 [ko] | 다음 회차의 다른 선택: %s · %s. DAY12/LV3%s 조건과 기존 비용을 유지합니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/monsters/MonsterInstanceValidator.gd:line:26 [ko] | 몬스터 개체 %s의 %s 값이 숫자가 아닙니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/monsters/MonsterInstanceValidator.gd:line:33 [ko] | 몬스터 개체 %s의 %s 값이 배열이 아닙니다. | 사용자 판단 |
| 중복 단어 | scripts/systems/save/SaveV4ToV5Migrator.gd:line:294 [ko] | 보조 목표 목표 HP는 0 이상이어야 합니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/tutorial/FirstPlayObservationRecorder.gd:line:284 [ko] | \| %s \| %s \| %.2f초 \| %d \| %s \| | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/tutorial/FirstPlayObservationSummary.gd:line:181 [ko] | - 세션: %d개 (완료 %d / 미완료 %d) | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/tutorial/FirstPlayObservationSummary.gd:line:185 [ko] | - 파일 정리: 유효 %d / 중복 제외 %d / 형식 오류 제외 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/tutorial/FirstPlayObservationSummary.gd:line:192 [ko] | \| %s \| %d \| %.2f초 \| %.2f초 \| %d \| %d \| | 사용자 판단 |
| 띄어쓰기 후보 | scripts/systems/tutorial/FirstPlayObservationSummary.gd:line:285 [ko] | DAY %d %s 첫 선택이 %s에 %.0f%% 집중됐습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/CampaignWorkspaceUI.gd:line:265 [ko] | 선택 %d / 2 · 확정 뒤 계약 상대는 회차가 끝날 때까지 유지됩니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/CampaignWorkspaceUI.gd:line:280 [ko] | 출전 %d / 최대 %d명 · 예비 %d명 · 지원 %d명 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/CombatWorkspaceUI.gd:line:291 [ko] | 공격 %d · 방어 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/CombatWorkspaceUI.gd:line:320 [ko] | 왕관실 HP %d · 절도 %d회 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/CombatWorkspaceUI.gd:line:327 [ko] | 명령 %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/FacilityEffectText.gd:line:20 [ko] | 초당 %.1f 회복 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/HUDController.gd:line:140 [ko] | DAY %02d  밤 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/HUDController.gd:line:142 [ko] | 마왕성 체력  %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/HUDController.gd:line:317 [ko] | 위협 · %s%s → %s · %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/HUDController.gd:line:477 [ko] | 체력 %d / 배치 %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/HUDController.gd:line:589 [ko] | %s · 공격 %d · 방어 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/HUDController.gd:line:1000 [ko] | 집중 준비 · %s \| %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/ManagementWorkspaceUI.gd:line:254 [ko] | 설치 %d / 열린 구역 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/ManagementWorkspaceUI.gd:line:436 [ko] | 시설 HP %d → %d<br>시설 정원 %d → %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/ManagementWorkspaceUI.gd:line:505 [ko] | 배치 %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/ManagementWorkspaceUI.gd:line:417 [ko] | 체력 %d · 수비대 %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/MonsterWorkspaceUI.gd:line:342 [ko] | Lv.%d · 유대 %d · 성장 단계 %d · 특화 · 1차 진화 · 의회 인장 또는 대체 자원 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/MonsterWorkspaceUI.gd:line:351 [ko] | 마력 %d · 재사용 %s초 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/MonsterWorkspaceUI.gd:line:442 [ko] | 유대 %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/PlayerContinuityUI.gd:line:37 [ko] | 승급 빠른 베기 · 실제 피해 %d · 이번 전투 누적 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/RaidWorkspaceUI.gd:line:19 [ko] | 위험 · %s / %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/ResultWorkspaceUI.gd:line:250 [ko] | 금화 %+d / 마력 %+d | 사용자 판단 |
| 중복 단어 | scripts/ui/UIStandard.gd:line:76 [en] | Close<br>Close this window and return to the previous screen. | 사용자 판단 |
| 중복 단어 | scripts/ui/UIStandard.gd:line:78 [en] | Save<br>Save progress at a safe checkpoint. Mid-battle saves are unavailable. | 사용자 판단 |
| 중복 단어 | scripts/ui/UIStandard.gd:line:81 [ko] | 종료<br>종료 선택을 확인한 뒤 게임을 닫습니다. | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/Update4CouncilDecisionOverlay.gd:line:48 [ko] | DAY %02d · 마계 의회 필수 결정 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/Update4CouncilDecisionOverlay.gd:line:80 [ko] | 이점: %s  ·  대가: %s | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/Update4CouncilDecisionOverlay.gd:line:89 [ko] | %s  ·  %s 예상  (%d/%d/%d) | 사용자 판단 |
| 띄어쓰기 후보 | scripts/ui/Update4CouncilDecisionOverlay.gd:line:102 [ko] | 의회 인장 %d · 대체 인장 %d | 사용자 판단 |
| 띄어쓰기 후보 | scripts/units/Unit.gd:line:1311 [ko] | 추적: %s 냄새 고정 %.1f초 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/units/Unit.gd:line:1315 [ko] | 추적: 현상금 표적 %s %.1f초 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/units/Unit.gd:line:1319 [ko] | 판금 보호막 %d · %.1f초 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/v122/ui/V122CombatResultViewModel.gd:line:285 [ko] | 피해 %d 흡수 | 사용자 판단 |
| 띄어쓰기 후보 | scripts/v122/ui/V122CombatResultViewModel.gd:line:558 [ko] | 회복실 · 실제 회복 %d HP | 사용자 판단 |
| 띄어쓰기 후보 | scenes/outpost/OutpostBattleRoot.gd:line:95 [ko] | DAY %02d · %s · 자동 방어 | 사용자 판단 |
| 띄어쓰기 후보 | scenes/outpost/OutpostBattleRoot.gd:line:197 [ko] | 깃발  %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scenes/outpost/OutpostBattleRoot.gd:line:249 [ko] | 전투 시간  %.1f초   ·   깃발 HP  %d / %d | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/hud/DuoLinkCombatHUD.gd:line:137 [ko] | 준비 완료 · %s 또는 버튼으로 발동 | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/ChronicleScreen.gd:line:297 [ko] | • %d회차 · %s %s<br>  지역 %s · 전초 %s/%s · 구역 %s<br>  대표 %s · 관계 %s<br>  왕관 %s · 인장 %d · 표 %d · 독립 %d<br>  DAY30 %.1f초 · 본성 생존 %d/확장 생존 %d · 구역 피해 %s | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/DuoLinkLoadoutScreen.gd:line:121 [ko] | 슬롯 %d · %s | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/DuoLinkLoadoutScreen.gd:line:226 [ko] | 프리셋 %d 불러오기 | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/FrontSelectionScreen.gd:line:90 [ko] | 작전 지도  /  최종 라이벌 루트 | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/FrontSelectionScreen.gd:line:125 [ko] | 첫 진입 초대장  ·  대체 전선 하나를 즉시 해금하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/OutpostManagementScreen.gd:line:95 [ko] | DAY %02d · 유형별 효과를 살펴보고 수비대를 배치하세요. | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/OutpostManagementScreen.gd:line:106 [ko] | 수비대 %d / %d명 | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/OutpostManagementScreen.gd:line:161 [ko] | 강화 후 최대 HP %d → %d | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/OutpostManagementScreen.gd:line:161 [ko] | 유형 기본 HP %d · Lv.2 %d | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/OutpostManagementScreen.gd:line:167 [ko] | HP %d / %d · Lv.%d · 다음 습격 %s | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/RegionSelectionScreen.gd:line:93 [ko] | DAY %02d · %d번째 지역을 선택하세요 | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/RegionSelectionScreen.gd:line:97 [ko] | 현재 경로  ·  %s | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/RegionSelectionScreen.gd:line:158 [ko] | <br>숙련 Lv.%d 추가 정보 · %s · %s | 사용자 판단 |
| 띄어쓰기 후보 | scenes/ui/screens/RegionSelectionScreen.gd:line:208 [ko] | 숙련 Lv.%d  ·  인장  ·  %s | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:6 [ko] | 식량 0 + 수입 15 − 유지비 15 = 0<br>→ 창고 한도 30 · 보관 0<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 1/2 굶주림 · 두둠 0/2 굶주림 · 벙벙 0/3 굶주림 · 녹녹 0/2 굶주림 · 루미 0/3 굶주림 · 미미 0/3 굶주림 · 누비 0/2 굶주림 · 파파 0/2 굶주림 · 실키 0/2 굶주림 · 포포 0/2 굶주림 · 텅텅 0/3 굶주림 · 베베 0/2 굶주림 · 코코 0/3 굶주림 · 톡톡 0/3 굶주림<br>미지급 33 · 굶주림: 다음 전투 공격 −20% / 회복 둥지 회복 불가 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:7 [en] | Food 0 + income 15 − upkeep 15 = 0<br>→ Storage limit 30 · stored 0<br>Upkeep paid: Pudding 1/1 · Gob 1/1 · Pynn 1/1 · Rolo 1/1 · Jjikjjik Union 1/1 · Kkogit 1/1 · Pongdang 2/2 · Mori 2/2 · Neurit 1/1 · Dolkong 3/3 · Shh 1/2 Hungry · Dudum 0/2 Hungry · Beongbeong 0/3 Hungry · Noknok 0/2 Hungry · Lumi 0/3 Hungry · Mimi 0/3 Hungry · Nubi 0/2 Hungry · Papa 0/2 Hungry · Silky 0/2 Hungry · Popo 0/2 Hungry · Teongteong 0/3 Hungry · Bebe 0/2 Hungry · Koko 0/3 Hungry · Toktok 0/3 Hungry<br>Unpaid 33 · Hungry: next battle ATK −20% / no Recovery Nest healing | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:8 [zh_CN] | 食物0 + 收入15 − 维护费15 = 0<br>→ 仓库上限30 · 储存0<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 1/2 饥饿 · 咚咚 0/2 饥饿 · 懵懵 0/3 饥饿 · 蜡诺诺 0/2 饥饿 · 露米 0/3 饥饿 · 咪咪 0/3 饥饿 · 缝妮 0/2 饥饿 · 帕帕 0/2 饥饿 · 丝琪 0/2 饥饿 · 波波 0/2 饥饿 · 空空 0/3 饥饿 · 贝贝 0/2 饥饿 · 可可 0/3 饥饿 · 托克托克 0/3 饥饿<br>未支付33 · 饥饿：下场战斗攻击−20% / 无法在恢复巢穴治疗 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:15 [ko] | 식량 3 + 수입 15 − 유지비 18 = 0<br>→ 창고 한도 30 · 보관 0<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 0/3 굶주림 · 녹녹 0/2 굶주림 · 루미 0/3 굶주림 · 미미 0/3 굶주림 · 누비 0/2 굶주림 · 파파 0/2 굶주림 · 실키 0/2 굶주림 · 포포 0/2 굶주림 · 텅텅 0/3 굶주림 · 베베 0/2 굶주림 · 코코 0/3 굶주림 · 톡톡 0/3 굶주림<br>미지급 30 · 굶주림: 다음 전투 공격 −20% / 회복 둥지 회복 불가 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:17 [zh_CN] | 食物3 + 收入15 − 维护费18 = 0<br>→ 仓库上限30 · 储存0<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 0/3 饥饿 · 蜡诺诺 0/2 饥饿 · 露米 0/3 饥饿 · 咪咪 0/3 饥饿 · 缝妮 0/2 饥饿 · 帕帕 0/2 饥饿 · 丝琪 0/2 饥饿 · 波波 0/2 饥饿 · 空空 0/3 饥饿 · 贝贝 0/2 饥饿 · 可可 0/3 饥饿 · 托克托克 0/3 饥饿<br>未支付30 · 饥饿：下场战斗攻击−20% / 无法在恢复巢穴治疗 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:24 [ko] | 식량 30 + 수입 15 − 유지비 45 = 0<br>→ 창고 한도 30 · 보관 0<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 2/2 · 포포 2/2 · 텅텅 3/3 · 베베 2/2 · 코코 3/3 · 톡톡 0/3 굶주림<br>미지급 3 · 굶주림: 다음 전투 공격 −20% / 회복 둥지 회복 불가 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:26 [zh_CN] | 食物30 + 收入15 − 维护费45 = 0<br>→ 仓库上限30 · 储存0<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 2/2 · 波波 2/2 · 空空 3/3 · 贝贝 2/2 · 可可 3/3 · 托克托克 0/3 饥饿<br>未支付3 · 饥饿：下场战斗攻击−20% / 无法在恢复巢穴治疗 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:33 [ko] | 식량 75 + 수입 15 − 유지비 48 = 42<br>→ 창고 한도 30 · 보관 30<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 2/2 · 포포 2/2 · 텅텅 3/3 · 베베 2/2 · 코코 3/3 · 톡톡 3/3<br>창고 한도 초과: 식량 12 버려짐 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:35 [zh_CN] | 食物75 + 收入15 − 维护费48 = 42<br>→ 仓库上限30 · 储存30<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 2/2 · 波波 2/2 · 空空 3/3 · 贝贝 2/2 · 可可 3/3 · 托克托克 3/3<br>超出仓库上限：丢弃12食物 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:42 [ko] | 식량 0 + 수입 23 − 유지비 23 = 0<br>→ 창고 한도 45 · 보관 0<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 0/3 굶주림 · 미미 0/3 굶주림 · 누비 0/2 굶주림 · 파파 0/2 굶주림 · 실키 0/2 굶주림 · 포포 0/2 굶주림 · 텅텅 0/3 굶주림 · 베베 0/2 굶주림 · 코코 0/3 굶주림 · 톡톡 0/3 굶주림<br>미지급 25 · 굶주림: 다음 전투 공격 −20% / 회복 둥지 회복 불가 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:44 [zh_CN] | 食物0 + 收入23 − 维护费23 = 0<br>→ 仓库上限45 · 储存0<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 0/3 饥饿 · 咪咪 0/3 饥饿 · 缝妮 0/2 饥饿 · 帕帕 0/2 饥饿 · 丝琪 0/2 饥饿 · 波波 0/2 饥饿 · 空空 0/3 饥饿 · 贝贝 0/2 饥饿 · 可可 0/3 饥饿 · 托克托克 0/3 饥饿<br>未支付25 · 饥饿：下场战斗攻击−20% / 无法在恢复巢穴治疗 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:51 [ko] | 식량 3 + 수입 23 − 유지비 26 = 0<br>→ 창고 한도 45 · 보관 0<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 0/3 굶주림 · 누비 0/2 굶주림 · 파파 0/2 굶주림 · 실키 0/2 굶주림 · 포포 0/2 굶주림 · 텅텅 0/3 굶주림 · 베베 0/2 굶주림 · 코코 0/3 굶주림 · 톡톡 0/3 굶주림<br>미지급 22 · 굶주림: 다음 전투 공격 −20% / 회복 둥지 회복 불가 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:53 [zh_CN] | 食物3 + 收入23 − 维护费26 = 0<br>→ 仓库上限45 · 储存0<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 0/3 饥饿 · 缝妮 0/2 饥饿 · 帕帕 0/2 饥饿 · 丝琪 0/2 饥饿 · 波波 0/2 饥饿 · 空空 0/3 饥饿 · 贝贝 0/2 饥饿 · 可可 0/3 饥饿 · 托克托克 0/3 饥饿<br>未支付22 · 饥饿：下场战斗攻击−20% / 无法在恢复巢穴治疗 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:60 [ko] | 식량 30 + 수입 23 − 유지비 48 = 5<br>→ 창고 한도 45 · 보관 5<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 2/2 · 포포 2/2 · 텅텅 3/3 · 베베 2/2 · 코코 3/3 · 톡톡 3/3 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:62 [zh_CN] | 食物30 + 收入23 − 维护费48 = 5<br>→ 仓库上限45 · 储存5<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 2/2 · 波波 2/2 · 空空 3/3 · 贝贝 2/2 · 可可 3/3 · 托克托克 3/3 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:69 [ko] | 식량 75 + 수입 23 − 유지비 48 = 50<br>→ 창고 한도 45 · 보관 45<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 2/2 · 포포 2/2 · 텅텅 3/3 · 베베 2/2 · 코코 3/3 · 톡톡 3/3<br>창고 한도 초과: 식량 5 버려짐 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:71 [zh_CN] | 食物75 + 收入23 − 维护费48 = 50<br>→ 仓库上限45 · 储存45<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 2/2 · 波波 2/2 · 空空 3/3 · 贝贝 2/2 · 可可 3/3 · 托克托克 3/3<br>超出仓库上限：丢弃5食物 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:78 [ko] | 식량 0 + 수입 30 − 유지비 30 = 0<br>→ 창고 한도 60 · 보관 0<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 1/2 굶주림 · 파파 0/2 굶주림 · 실키 0/2 굶주림 · 포포 0/2 굶주림 · 텅텅 0/3 굶주림 · 베베 0/2 굶주림 · 코코 0/3 굶주림 · 톡톡 0/3 굶주림<br>미지급 18 · 굶주림: 다음 전투 공격 −20% / 회복 둥지 회복 불가 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:80 [zh_CN] | 食物0 + 收入30 − 维护费30 = 0<br>→ 仓库上限60 · 储存0<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 1/2 饥饿 · 帕帕 0/2 饥饿 · 丝琪 0/2 饥饿 · 波波 0/2 饥饿 · 空空 0/3 饥饿 · 贝贝 0/2 饥饿 · 可可 0/3 饥饿 · 托克托克 0/3 饥饿<br>未支付18 · 饥饿：下场战斗攻击−20% / 无法在恢复巢穴治疗 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:87 [ko] | 식량 3 + 수입 30 − 유지비 33 = 0<br>→ 창고 한도 60 · 보관 0<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 0/2 굶주림 · 포포 0/2 굶주림 · 텅텅 0/3 굶주림 · 베베 0/2 굶주림 · 코코 0/3 굶주림 · 톡톡 0/3 굶주림<br>미지급 15 · 굶주림: 다음 전투 공격 −20% / 회복 둥지 회복 불가 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:89 [zh_CN] | 食物3 + 收入30 − 维护费33 = 0<br>→ 仓库上限60 · 储存0<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 0/2 饥饿 · 波波 0/2 饥饿 · 空空 0/3 饥饿 · 贝贝 0/2 饥饿 · 可可 0/3 饥饿 · 托克托克 0/3 饥饿<br>未支付15 · 饥饿：下场战斗攻击−20% / 无法在恢复巢穴治疗 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:96 [ko] | 식량 30 + 수입 30 − 유지비 48 = 12<br>→ 창고 한도 60 · 보관 12<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 2/2 · 포포 2/2 · 텅텅 3/3 · 베베 2/2 · 코코 3/3 · 톡톡 3/3 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:98 [zh_CN] | 食物30 + 收入30 − 维护费48 = 12<br>→ 仓库上限60 · 储存12<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 2/2 · 波波 2/2 · 空空 3/3 · 贝贝 2/2 · 可可 3/3 · 托克托克 3/3 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:105 [ko] | 식량 75 + 수입 30 − 유지비 48 = 57<br>→ 창고 한도 60 · 보관 57<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 2/2 · 포포 2/2 · 텅텅 3/3 · 베베 2/2 · 코코 3/3 · 톡톡 3/3 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:107 [zh_CN] | 食物75 + 收入30 − 维护费48 = 57<br>→ 仓库上限60 · 储存57<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 2/2 · 波波 2/2 · 空空 3/3 · 贝贝 2/2 · 可可 3/3 · 托克托克 3/3 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:114 [ko] | 식량 0 + 수입 34 − 유지비 34 = 0<br>→ 창고 한도 75 · 보관 0<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 1/2 굶주림 · 포포 0/2 굶주림 · 텅텅 0/3 굶주림 · 베베 0/2 굶주림 · 코코 0/3 굶주림 · 톡톡 0/3 굶주림<br>미지급 14 · 굶주림: 다음 전투 공격 −20% / 회복 둥지 회복 불가 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:116 [zh_CN] | 食物0 + 收入34 − 维护费34 = 0<br>→ 仓库上限75 · 储存0<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 1/2 饥饿 · 波波 0/2 饥饿 · 空空 0/3 饥饿 · 贝贝 0/2 饥饿 · 可可 0/3 饥饿 · 托克托克 0/3 饥饿<br>未支付14 · 饥饿：下场战斗攻击−20% / 无法在恢复巢穴治疗 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:123 [ko] | 식량 3 + 수입 34 − 유지비 37 = 0<br>→ 창고 한도 75 · 보관 0<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 2/2 · 포포 2/2 · 텅텅 0/3 굶주림 · 베베 0/2 굶주림 · 코코 0/3 굶주림 · 톡톡 0/3 굶주림<br>미지급 11 · 굶주림: 다음 전투 공격 −20% / 회복 둥지 회복 불가 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:125 [zh_CN] | 食物3 + 收入34 − 维护费37 = 0<br>→ 仓库上限75 · 储存0<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 2/2 · 波波 2/2 · 空空 0/3 饥饿 · 贝贝 0/2 饥饿 · 可可 0/3 饥饿 · 托克托克 0/3 饥饿<br>未支付11 · 饥饿：下场战斗攻击−20% / 无法在恢复巢穴治疗 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:132 [ko] | 식량 30 + 수입 34 − 유지비 48 = 16<br>→ 창고 한도 75 · 보관 16<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 2/2 · 포포 2/2 · 텅텅 3/3 · 베베 2/2 · 코코 3/3 · 톡톡 3/3 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:134 [zh_CN] | 食物30 + 收入34 − 维护费48 = 16<br>→ 仓库上限75 · 储存16<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 2/2 · 波波 2/2 · 空空 3/3 · 贝贝 2/2 · 可可 3/3 · 托克托克 3/3 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:141 [ko] | 식량 75 + 수입 34 − 유지비 48 = 61<br>→ 창고 한도 75 · 보관 61<br>유지비 지급: 푸딩 1/1 · 곱 1/1 · 핀 1/1 · 로로 1/1 · 찍찍단 1/1 · 꼬깃 1/1 · 퐁당 2/2 · 모리 2/2 · 느릿 1/1 · 돌콩 3/3 · 쉿 2/2 · 두둠 2/2 · 벙벙 3/3 · 녹녹 2/2 · 루미 3/3 · 미미 3/3 · 누비 2/2 · 파파 2/2 · 실키 2/2 · 포포 2/2 · 텅텅 3/3 · 베베 2/2 · 코코 3/3 · 톡톡 3/3 | 사용자 판단 |
| 긴 문자열·실제 박스 확인 | scripts/systems/MonsterFoodService.gd:runtime:143 [zh_CN] | 食物75 + 收入34 − 维护费48 = 61<br>→ 仓库上限75 · 储存61<br>维护费支付：布丁 1/1 · 戈布 1/1 · 皮恩 1/1 · 罗罗 1/1 · 吱吱团 1/1 · 皱吉 1/1 · 噗咚 2/2 · 莫里 2/2 · 慢栗 1/1 · 石豆 3/3 · 嘘嘘 2/2 · 咚咚 2/2 · 懵懵 3/3 · 蜡诺诺 2/2 · 露米 3/3 · 咪咪 3/3 · 缝妮 2/2 · 帕帕 2/2 · 丝琪 2/2 · 波波 2/2 · 空空 3/3 · 贝贝 2/2 · 可可 3/3 · 托克托克 3/3 | 사용자 판단 |
| article_review | data/localization/story_en.json:/cues/STORY_D20_COMBAT_01_003 [en] | Fill out a usage request before touching our facilities! | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/기존 핵심 몬스터 변환이 누락되었습니다: %s [en] | An existing core monster was not converted: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/저장 v1에 변환 규칙이 없는 몬스터가 있습니다: %s [en] | The v1 save contains a monster with no conversion rule: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/저장 v1의 몬스터 자료가 사전 형식이 아닙니다: %s [en] | The v1 save's monster data is not a Dictionary: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/같은 몬스터가 출전과 예비 로스터에 동시에 있습니다: %s [en] | The same monster appears in both the active and reserve rosters: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/로스터가 존재하지 않는 몬스터 개체를 참조합니다: %s [en] | The roster references a nonexistent monster instance: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/다음 방어 적별 효과 형식이 올바르지 않습니다: %s [en] | Invalid next-defense per-enemy effect format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/집중 성장 요약 문구 형식이 올바르지 않습니다: %s [en] | Invalid focused growth summary text format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/집중 성장 요약 수치 형식이 올바르지 않습니다: %s [en] | Invalid focused growth summary value format: %s | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/assets??Dictionary?ъ빞 ?⑸땲?? [en] | assets must be a Dictionary. | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/join_profiles??Dictionary?ъ빞 ?⑸땲?? [en] | join_profiles must be a Dictionary. | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/structural_wall_sets??Dictionary?ъ빞 ?⑸땲?? [en] | structural_wall_sets must be a Dictionary. | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/boundary_marker_sets??Dictionary?ъ빞 ?⑸땲?? [en] | boundary_marker_sets must be a Dictionary. | 사용자 판단 |
| article_review | data/localization/ui_en.json:/messages/%s는 순수 N~1W 벽이므로 앞가림 자산을 가져서는 안 됩니다. [en] | %s is an N/W-only wall and must not have a front occluder asset. | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/놓아서 위치 검토 · 확정 전 비용 사용 없음 · ESC로 취소 [en] | Place to review position · No cost until confirmed · ESC to cancel | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/대응: 곱·코코 선제 공격 ~1 푸딩 도발 ~1 베베 빗자루 중단 ~1 모리 정화 [en] | Counters: Gob/Koko preemptive strike / Pudding taunt / Bebe broom interrupt / Mori cleanse | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/카운터 조합 상한으로 %s 증원을 보류했습니다: %s [en] | %s reinforcements withheld due to the counter lineup cap: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌 지휘: 진군 강화 %.1f초 · 지휘 %d회 · %s [en] | Selen's Command: march buff %.1fs · %d commands · %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/레온 기술: 용기의 외침 %d회 · 누적 %d명 강화 · %.1f초 유지 [en] | Leon's Skill: Rallying Cry used %d times · %d total units buffed · Lasted %.1fs | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕국 대응군: 전술 %d회 · 영향 %d명 · 야전 회복 %d [en] | Kingdom Counterforce: %d tactics used · %d units affected · %d field healing | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/레온 기술: 용사의 돌진 %d회 · 누적 피해 %d [en] | Leon's Skill: Hero's Charge used %d times · %d total damage | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/레온 기술: 최후의 맹세 %d회 · 회복 %d · 방어막 %.1f초 [en] | Leon's Skill: Final Oath used %d times · %d healing · %.1fs barrier | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/로만 기술: 보급 지휘 %d회 · 회복 %d · 방어 보급 %d회 [en] | Roman's Skill: Supply Command used %d times · %d healing · %d defense supplies | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/레온 적응: %s · 전술 발동 %d회 · 반격 피해 %d [en] | Leon's Adaptation: %s · %d tactics activated · %d counterattack damage | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/격퇴한 적: %d ~1 탈출: %d ~1 스폰: %d [en] | Enemies defeated: %d / Escaped: %d / Spawned: %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전투 시간: %.1f초 ~1 생존 몬스터: %d~1%d [en] | Battle time: %.1fs / Surviving monsters: %d/%d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/자동 저장에 실패했습니다. 이전 저장은 유지됩니다.<br>%s [en] | Autosave failed. Your previous save is preserved.<br>%s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/자동 저장 본문은 기록했지만 v5 저장을 완성하지 못했습니다.<br>%s [en] | Autosave contents were written, but the v5 save could not be completed.<br>%s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/Update 4 VFX ID를 런타임 카탈로그에서 찾지 못했습니다: %s [en] | Update 4 VFX ID not found in the runtime catalog: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/포식 심장: 충전 %d~1100 · 파동 %d~13 · 보너스 악명 %d~19 · 파동 피해 %d · 왕좌 소모 %d [en] | Devouring Heart: Charge %d/100 · Pulses %d/3 · Bonus Infamy %d/9 · Pulse damage %d · Throne cost %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/몽등 심장: 충전 %d~1100 · 목표 변경 %d · 원래 목표 복귀 %d · 경로 재생성 %d [en] | Dream Lantern Heart: Charge %d/100 · Target changes %d · Original target returns %d · Path rebuilds %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/석골 심장: 충전 %d~1100 · 액티브 %s · 피해 감소 %d · 수리 추가 %d [en] | Stonebone Heart: Charge %d/100 · Active %s · Damage reduced %d · Extra repairs %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/입구→왕좌 주 경로 고정 · 방을 끌어 확장 연결 [en] | Entrance→Throne main path locked · Drag rooms to add connections | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/%s 실패: 입구-왕좌 필수 경로를 복구할 수 없습니다. %s [en] | %s failed: cannot restore the required entrance-to-Throne path. %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY %02d ~1 %02d · 마왕성 %d~14 %s · %s<br>%d회차 · 발견 엔딩 %d~1%d · %s · 자동 저장 [en] | DAY %02d / %02d · Demon Castle %d/4 %s · %s<br>Run %d · Endings found %d/%d · %s · Autosaved | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/방어 보상  금화 %d · 식량 %d [en] | Defense Rewards  Gold %d · Food %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 24 레온 분석 · DAY 30 최종 공성 재등장 대비 · %s: %s [en] | DAY 24 Leon Analysis · Prepare for his return in the DAY 30 Final Siege · %s: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 30 최종 공성 대응 약점 예고: %s [en] | DAY 30 Final Siege counter weakness preview: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕관 대체 보상을 선택하지 못했습니다: %s [en] | Failed to select the alternative Crown reward: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕관을 쓰지 않고 대체 보상을 확정했습니다: %s [en] | Chose the alternative reward without wearing the Crown: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보안 평가 D: 도둑 %d명 침입 ~1 %d명 약탈 후 탈출 [en] | Security Grade D: %d thieves infiltrated / %d escaped after looting | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보안 평가 C: 도둑 %d명 침입 ~1 보물 회수 전 격퇴 [en] | Security Grade C: %d thieves infiltrated / Defeated before retrieving the treasure | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보안 평가 A: 도둑 %d명 침입 ~1 약탈 전에 저지 [en] | Security Grade A: %d thieves infiltrated / Stopped before looting | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보안 평가 S: 도둑 %d명 모두 보물 방 진입 전 격퇴 [en] | Security Grade S: all %d thieves defeated before entering the Treasury | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/결전 전야 · 심장 %s · 합동기 %s · 작전 %s · %s 관계 %d. %s [en] | Eve of Battle · Heart %s · Team Skill %s · Operation %s · %s Relationship %d. %s | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/화면 아래 두 번째 줄 [en] | the second row at the bottom of the screen | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/화면 오른쪽 아래 [en] | the bottom right of the screen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/설치할 위치를 클릭하거나 끌어다 놓으세요 · ESC 취소 [en] | Click a location or drag and drop to install · ESC cancels | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/배치할 위치를 클릭하거나 끌어다 놓으세요 · ESC 취소 [en] | Click a location or drag and drop to deploy · ESC cancels | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/승급  %s [en] | Promotion  %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/%s 선택 중입니다.<br>보라색 방~1슬롯 클릭은 미리보기입니다.<br>비용: %s [en] | Selecting %s.<br>Click a purple room/slot to preview.<br>Cost: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/경로: 주요 침입로 위, 입구에서 %d번째 지점 [en] | Route: On the main invasion path, point %d from the entrance | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/경로: 주요 침입로 바로 옆, %s와 연결 [en] | Route: Beside the main invasion path, connected to %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/경로: 주요 침입로 밖, 보조~1보관 역할에 적합 [en] | Route: Off the main invasion path; suited to support/storage | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/체력이 낮으면 회복 시설로 이탈 · 피해 감소와 생존 우선 [en] | Fall back to a healing facility at low HP · Prioritize damage reduction and survival | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/배치 방과 이웃 방까지만 교전 · 저체력 방어막과 방어선 복귀 [en] | Engage only in the assigned room and adjacent rooms · Gain a shield at low HP and return to the defense line | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공병 대응: 시설 도달 %d~1%d명 · 무력화 %d회 · 지켜낸 시설 %d곳 [en] | Sapper response: %d/%d reached facilities · %d disables · %d facilities protected | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/총공격 추가 피해 +%d·추가 피격 %d [en] | All-Out Attack bonus damage +%d · Extra damage taken %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/%s: 배치 아군이 인접 방까지 공격 +%d%%, 받는 피해 -%d%% [en] | %s: Assigned allies gain +%d%% attack and take -%d%% damage, including in adjacent rooms | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/%s: 영향 범위 적 이동 -%d%%, 받는 피해 +%d%% [en] | %s: Enemies in range have -%d%% movement and take +%d%% damage | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/%s: 내부 초당 %.1f·인접 방 초당 %.1f 회복 [en] | %s: Heals %.1f/s inside and %.1f/s in adjacent rooms | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/%s: 전 성역 아군 받는 피해 -%d%% [en] | %s: Allies throughout the castle take -%d%% damage | 사용자 판단 |
| article_review | data/localization/ui_en.json:/messages/고정 방의 고유 시설은 옮길 수 없습니다. [en] | A unique facility in a fixed room cannot be moved. | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/고유 시설 이동: %s은(는) 빈 슬롯으로 변경 [en] | Move unique facility: %s becomes an empty slot | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/수용 인원·역할에 맞지 않는 수비대는 기존 규칙으로 재배치 [en] | Garrisons that exceed capacity or do not fit the role are reassigned under existing rules | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY %02d · 침입 %d명 · 배치 변경 잠금 [en] | DAY %02d · %d invaders · Deployment changes locked | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/%s · %s 예상<br>찬 %d · 수 %d · 반 %d [en] | %s · %s expected<br>Approve %d · Amend %d · Reject %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/총공격 · 전장 전체 추격 [en] | All-Out Attack · Pursue Across the Battlefield | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보물 보관실과 같은 전선 · 감시 초소 추천 [en] | Same front as Treasury · Watch Post recommended | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/몬스터는 맵 위에서 드래그<br>또는 오른쪽 패널 이름 클릭 [en] | Drag monsters on the map<br>or click a name in the right panel | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방에서 방으로 드래그<br>연결된 길은 드래그로 해제 [en] | Drag from room to room<br>Drag between connected rooms to disconnect | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/%s<br>왼쪽에서 건설 확정<br>ESC 취소 [en] | %s<br>Confirm construction on the left<br>ESC to cancel | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/현재 선택  %s [en] | Current Selection  %s | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/시작 방  %s [en] | Starting Room  %s | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/추천  %s [en] | Recommended  %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방어 성공 · 대마왕성 완성 [en] | Defense Successful · Grand Demon Castle Complete | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/최종 진화 완료  ·  %s  \|  %s [en] | Final Evolution Complete  ·  %s  \|  %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공유 EXP + 개별 활약 EXP · 집중 성장 1명 선택 [en] | Shared EXP + Individual Performance EXP · Choose 1 for Focused Growth | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/성장 확인 완료 · 공유 EXP + 개별 활약 EXP [en] | Growth Confirmed · Shared EXP + Individual Performance EXP | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/스토리 저장에는 대사 본문이나 대사 큐를 포함할 수 없습니다: %s [en] | Story saves cannot contain dialogue text or dialogue queues: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/의회 DAY 번호가 중복되거나 범위를 벗어났습니다: %s [en] | Duplicate or out-of-range council DAY number: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/관리 전용 DAY와 빈 웨이브 계약이 충돌합니다: %s [en] | A management-only DAY conflicts with the empty-wave contract: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/레온 자세 분석 기준이 중복되거나 올바르지 않습니다: %s [en] | Duplicate or invalid Leon stance analysis criterion: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/웨이브 변형 수치가 1.10 상한을 넘습니다: %s~1%s [en] | Wave variation value exceeds the 1.10 cap: %s/%s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌 관계 45 · 관련 엔딩~1교리 격파 · 첫 초대장 중 하나 [en] | Selen Relationship 45, a related ending or doctrine victory, or the first invitation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/로만 관계 45 · 관련 엔딩~1교리 격파 · 첫 초대장 중 하나 [en] | Roman Relationship 45, a related ending or doctrine victory, or the first invitation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/유대 각 %d · 개인 기억 각 %d · %d일 동시 출전 · 역할 합동 %d회 · 합동 기억 확인 [en] | Bond %d each · %d personal memories each · Fielded together for %d days · %d role combos · Team memory viewed | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/관계 단계와 의회 결말 기록 필요 [en] | Requires relationship milestones and council ending records | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕관 진화를 실제로 선택하면 기록 [en] | Recorded when a Crown Evolution is actually chosen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/사건 도감·지역 장식 · 선택 전 추가 정보 [en] | Event Codex · Regional Decor · Extra Information Before Choosing | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전체 기록 · 대체 의회 수정안·후일담 [en] | Full Records · Alternate Council Amendments/Epilogues | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/같은 몬스터를 중복 출전시킬 수 없습니다: %s [en] | Cannot field the same monster more than once: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/경쟁 마왕 관계는 -100~0100이어야 합니다: %s [en] | Rival Demon Lord relationship must be -100~100: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/한 몬스터는 두 합동기에 동시에 참여할 수 없습니다: %s [en] | A monster cannot participate in two team skills at once: %s | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/contains는 배열, 사전, 문자열에만 사용할 수 있습니다. [en] | contains can only be used with arrays, Dictionaries, or strings. | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌 관계 45 또는 관련 엔딩·초대장 필요 [en] | Requires Selen Relationship 45 or a related ending/invitation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/로만 관계 45 또는 관련 엔딩·소환장 필요 [en] | Requires Roman Relationship 45 or a related ending/summons | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/몬스터 개체 키와 instance_id가 일치하지 않습니다: %s [en] | Monster instance key and instance_id do not match: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/몬스터 개체 %s의 species_id를 찾을 수 없습니다: %s [en] | Cannot find species_id for monster instance %s: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/몬스터 개체 %s의 character_id를 찾을 수 없습니다: %s [en] | Cannot find character_id for monster instance %s: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/몬스터 개체 %s의 장착 스킬을 찾을 수 없습니다: %s [en] | Cannot find equipped skill for monster instance %s: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/몬스터 개체 %s의 진화를 찾을 수 없습니다: %s [en] | Cannot find evolution for monster instance %s: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전초기지 배치 monster instance가 올바르지 않습니다: %s [en] | Invalid monster instance in outpost deployment: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/등록되지 않은 지역이 선택 기록에 있습니다: %s [en] | Selection history contains an unregistered region: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/저장 v4 현재 회차 영역 형식이 올바르지 않습니다: %s [en] | Invalid save v4 current run section format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/포식 심장 상태 수치 형식이 올바르지 않습니다: %s [en] | Invalid Devouring Heart state value format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/3차 프로필 누적값 형식이 올바르지 않습니다: %s [en] | Invalid Update 3 profile cumulative value format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/동일 monster instance가 두 합동기에 중복됩니다: %s [en] | The same monster instance appears in two team skills: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/경쟁 마왕 DAY 30 대표 격퇴 기록이 올바르지 않습니다: %s [en] | Invalid rival Demon Lord DAY 30 representative defeat record: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/Update 4 접근성 토글 형식이 올바르지 않습니다: %s [en] | Invalid Update 4 accessibility toggle format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/저장 v5 현재 회차 영역 형식이 올바르지 않습니다: %s [en] | Invalid save v5 current run section format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/의회 대표·지원 ID 형식이 올바르지 않습니다: %s [en] | Invalid council representative/support ID format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/등록되지 않은 전초기지 배치 monster instance입니다: %s [en] | Unregistered monster instance in outpost deployment: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/등록되지 않은 왕관 대상 monster instance입니다: %s [en] | Unregistered crown target monster instance: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/플레이어 이름과 자유 입력문은 기록하지 않음 [en] | Player names and free-text input are not recorded | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 플레이 관찰 기록 폴더를 만들지 못했습니다: %s [en] | Could not create the first-play observation log folder: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 플레이 관찰 기록을 저장하지 못했습니다: %s [en] | Could not save the first-play observation log: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/- 파일 정리: 유효 %d ~1 중복 제외 %d ~1 형식 오류 제외 %d [en] | - File filtering: %d valid / %d duplicates excluded / %d invalid formats excluded | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/발견 %d회 · 최초 %d회차 · 최근 %d회차 [en] | Discovered %d times · First: Run %d · Latest: Run %d | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/DAY %02d  밤 [en] | DAY %02d  Night | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/마왕성 체력  %d ~1 %d [en] | Demon Castle HP  %d / %d | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/연결 방  %s [en] | Connected Rooms  %s | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/비용  %s [en] | Cost  %s | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/공격력   %d [en] | Attack   %d | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/방어력   %d [en] | Defense   %d | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/지능     %d [en] | Intelligence     %d | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/충성도   %d [en] | Loyalty   %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/명령 %d~1%d · 명령 선택 → 노란 대상 클릭 [en] | Commands %d/%d · Select command → Click yellow target | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/%s 준비 · 노란 %s 클릭 · ESC~1우클릭 취소 [en] | %s ready · Click yellow %s · ESC/Right-click to cancel | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전장의 노란 %s 표시를 클릭하면 즉시 발동 · CP %d [en] | Click the yellow %s marker on the battlefield to activate immediately · CP %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/생존 · 회복과 이탈 우선 [en] | Survival First · Prioritize Healing and Disengaging | 사용자 판단 |
| article_review | data/localization/ui_en.json:/messages/전장의 유닛을 선택하면 상태가 표시됩니다. [en] | Select a unit on the battlefield to view its status. | 사용자 판단 |
| article_review | data/localization/ui_en.json:/messages/유닛을 클릭해 선택하세요. [en] | Click a unit to select it. | 사용자 판단 |
| article_review | data/localization/ui_en.json:/messages/유닛을 탭하면 상태를 확인할 수 있습니다 [en] | Tap a unit to view its status | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/이동·공격·스킬은 지시에 따라 자동 [en] | Movement, attacks, and skills follow directives automatically | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/효과  %s<br>추천  %s<br>주의  %s [en] | Effect  %s<br>Recommended  %s<br>Caution  %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/휠로 확대·축소 · 휠 버튼을 누른 채 끌어 이동 [en] | Scroll to zoom · Hold the mouse wheel and drag to pan | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/오늘은 관리일 · 필수 준비를 마치면 다음 날로 진행 [en] | Management day · Complete required preparations to advance to the next day | 사용자 판단 |
| spacing_review / sentence_end_review | data/localization/ui_en.json:/messages/건물을 끌어 놓기  →  비용·효과 검토  →  확정    \|    클릭·방향키로도 배치 [en] | Drag building into place  →  Review cost and effects  →  Confirm    \|    Also place with clicks or arrow keys | 사용자 판단 |
| spacing_review / sentence_end_review | data/localization/ui_en.json:/messages/지도 · 출전 동료만 표시    \|    카드 끌기 또는 Enter → 방 클릭 [en] | Map · Active companions only    \|    Drag a card or Enter → Click room | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/건설 비용   [en] | Build Cost   | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/기억을 선택해 읽기 · Tab으로 목록 이동 [en] | Select a memory to read · Tab to navigate the list | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/금화 %d · EXP +%d  ~1  하루 2회 [en] | Gold %d · EXP +%d  /  2 times daily | 사용자 판단 |
| spacing_review / sentence_end_review | data/localization/ui_en.json:/messages/체력 %d → %d    공격 %d → %d    방어 %d → %d [en] | HP %d → %d    Attack %d → %d    Defense %d → %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/마왕명 · 앞뒤 공백을 제외하고 1~012자 [en] | Demon Lord Name · 1–12 characters, excluding leading and trailing spaces | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/Enter · 이름 확정     Tab · 다음 항목 [en] | Enter · Confirm name     Tab · Next item | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/DAY %02d  ~1  방어 기록 [en] | DAY %02d  /  Defense Record | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/다음 방어를 준비할 한 명 · 집중 성장 선택 [en] | One Companion for the Next Defense · Choose Focused Growth | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/이점: %s  ·  대가: %s [en] | Benefit: %s  ·  Cost: %s | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/%s  ·  %s 예상  (%d~1%d~1%d) [en] | %s  ·  %s projected  (%d/%d/%d) | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/위험: 부채 표식 %.1f초 · 시전자 처치로 차단 [en] | Danger: Debt Mark %.1fs · Kill the caster to stop it | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/위험: 정화 성가 %.1f초 · 빗자루로 중단 가능 [en] | Danger: Purifying Hymn %.1fs · Can be interrupted with the broom | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/위험: 봉인 사슬 예고 %.1f초 · 빗자루로 중단 가능 [en] | Danger: Seal Chain warning %.1fs · Can be interrupted with the broom | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/entries가 비어 있거나 Dictionary가 아닙니다. [en] | entries is empty or is not a Dictionary. | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/v1.2.2 마지막 확정 배치 목록이 올바르지 않습니다: %s [en] | Invalid v1.2.2 last confirmed placement list: %s | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/v1.2.2 초기 명령 포인트가 최대치를 초과합니다. [en] | v1.2.2 initial command points exceed the maximum. | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/v1.2.2 battle plan 선택 목록 형식이 올바르지 않습니다: %s [en] | Invalid v1.2.2 battle plan selection list format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/v1.2.2 battle plan 선택 사전 형식이 올바르지 않습니다: %s [en] | Invalid v1.2.2 battle plan selection dictionary format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/v1.2.2 시설 배치 식별자 형식이 올바르지 않습니다: %s [en] | Invalid v1.2.2 facility placement identifier format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/v1.2.2 몬스터 배치 식별자 형식이 올바르지 않습니다: %s [en] | Invalid v1.2.2 monster placement identifier format: %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/로로는 방어전 배치 전까지 원정~1정찰 지원으로 제한 [en] | Rolo is limited to expedition/scouting support until ready for defense placement | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕국 조사 분위기 보조 [en] | Reinforcing the Kingdom Investigation Atmosphere | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/조사 보고 후속 압박 [en] | Follow-Up Pressure from the Investigation Report | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/조사관과 후속 전열 정리 [en] | Clear the investigator and following frontline enemies | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕국 경고문 정찰 보고. 방어 배치는 계속 보류 [en] | Scouting report on the royal warning. Defense placement remains deferred | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공식 토벌 전 사전 확인대 [en] | Advance Survey Team Before Official Subjugation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/성문 방벽 푸딩은 DAY12 기준선 승급. 전열 안정화와 입구 지연 담당 [en] | Gate Bulwark Pudding is the baseline DAY12 promotion, stabilizing the front line and delaying enemies at the entrance | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/매복대장 고브는 도둑 대응 승급. 보물 방 압박을 줄이는 선택지 [en] | Ambush Captain Gob is the anti-thief promotion, offering a way to ease Treasury pressure | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/화염 숙련자 핀은 조사관~1탐험가 정리 승급. 전열 대체가 아닌 화력 보조 [en] | Flame Adept Pynn is the promotion for clearing investigators/explorers: fire support, not a frontline replacement | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/로로는 승급 재료 단서만 제공하고 방어 배치는 계속 보류 [en] | Rolo only provides clues to promotion materials; defense placement remains deferred | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/승급 전열 체감용 기본 압박 [en] | Basic Pressure to Demonstrate the Promoted Front Line | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/고브 승급 선택지도 의미 있게 만드는 보물 방 압박 [en] | Treasury pressure that also makes Gob's promotion a meaningful choice | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/승급 1명 체감 검증용 약한 후반 압박 [en] | Light late pressure to assess the impact of 1 promoted monster | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방패병을 막아 세우되 단독 장기전 의존은 위험하다는 기준선 [en] | Baseline: hold shieldbearers, but relying on a prolonged solo fight is risky | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/느린 방패병 사이로 도둑을 끊는 추격 선택지 [en] | Pursuit option: intercept thieves among the slow shieldbearers | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방패병 뒤 기본 적을 빠르게 정리하는 화력 선택지 [en] | Firepower option: quickly clear basic enemies behind shieldbearers | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방패병 대응과 승급 제한 안내 [en] | Guide to Shieldbearer Counters and Promotion Limits | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕국이 첫 승급을 분석했다는 절차형 압박 [en] | Procedural pressure showing that the kingdom analyzed the first promotion | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방패병에 시선이 묶인 상태에서 보물 압박 [en] | Treasure pressure while attention is tied up by the shieldbearer | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전열이 무너지면 보물 방으로 압박이 새는 기준선 [en] | Baseline: a collapsed front line lets pressure spill into the Treasury | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/도둑 2명 압박에서 보물 손실을 줄이는 추격 선택지 [en] | Pursuit option: reduce treasure losses under pressure from 2 thieves | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/탐험가와 조사관을 빠르게 줄여 도둑 대응 시간을 만드는 화력 선택지 [en] | Firepower option: clear explorers and investigators quickly to make time for thieves | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/Stage 02 심사 필요 보유 자원 계산 [en] | Calculating the Stage 02 Required Resource Holdings | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 15 승리 뒤 성 외형 전환과 보안 우선순위 안내 [en] | Guide to the castle visual transition after DAY 15 victory and security priorities | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/심사 전 왕국 기록 압박 [en] | Royal Recordkeeping Pressure Before Inspection | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY13 방패병을 1회만 재사용해 전열 시간을 늘림 [en] | Reuse the DAY13 shieldbearer only 1 time to prolong the frontline engagement | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/업그레이드 비용 보유 상태에서 보물 손실 압박 [en] | Treasure loss pressure while holding upgrade funds | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/성문 방벽 푸딩 선택지는 방패병과 셀렌을 오래 붙잡는 기준선 [en] | Gate Bulwark Pudding is the baseline choice for holding the shieldbearer and Selen longer | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/매복대장 고브 선택지는 중반 도둑 1명을 끊고 셀렌 마무리에 합류 [en] | Ambush Captain Gob intercepts 1 mid-battle thief, then joins the final push against Selen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/화염 숙련자 핀 선택지는 탐험가~1조사관을 빨리 정리해 보스 교전 시간을 확보 [en] | Flame Adept Pynn quickly clears explorers/investigators to make time for the boss engagement | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/심사 게이트와 승급 제한 안내 [en] | Guide to Inspection Requirements and Promotion Limits | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/레온이 보고서를 읽고 있다는 장기 라이벌 암시 [en] | Hint at a long-term rivalry: Leon is reading the reports | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌 전 보스 전열 시간을 늘리는 방패병 [en] | Shieldbearer prolonging the frontline fight before Selen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보스 전 도중 보물 방 집중력 점검 [en] | Testing Treasury awareness during the boss battle | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/2장 보스. 점검표 심사를 들고 왕좌로 진입 [en] | Chapter 2 boss. Approaches the Throne with a checklist inspection | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/로로가 두 보급로 계획의 실제 결과를 설명하고 원정대를 이끈다 [en] | Rolo explains the actual outcomes of the two supply route plans and leads the expedition | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/추격해 온 도둑을 끊는 선택 가치가 드러난다 [en] | Reveals the value of choosing to intercept pursuing thieves | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/늦게 도착하는 적을 입구에서 차례로 붙잡는다 [en] | Hold delayed enemies at the entrance one by one | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/급습 보상과 추격 비용 비교 [en] | Comparing Raid Rewards and the Cost of Pursuit | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/정찰 계획을 고르면 우회하는 기록 담당 [en] | Recordkeeper who detours if the scouting plan is chosen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/급습 계획을 고르면 한 명이 추가되는 추격대 [en] | Pursuit squad gains one member if the raid plan is chosen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 번의 침투를 추격해 보물 방 진입을 끊는다 [en] | Pursue both infiltrations to prevent entry into the Treasury | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/입구 전열을 붙잡아 고블린이 도둑 추격에 집중하게 한다 [en] | Hold the front line at the entrance so goblins can focus on chasing thieves | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 침투 사이에 수비 시선을 붙잡는 지원대 [en] | Support squad draws defenders' attention between infiltrations | 사용자 판단 |
| article_review | data/localization/ui_en.json:/messages/니아: 첫 번째는 예고편이야. 두 번째까지 막으면 S를 줄게. [en] | Nia: The first one's a preview. Stop the second too, and I'll give you an S. | 사용자 판단 |
| article_review | data/localization/ui_en.json:/messages/니아: 어제는 S였지. 내 도둑 둘을 그대로 두고 조사관만 속여도 버틸 자신 있어? [en] | Nia: You got an S yesterday. Confident you can leave my two thieves in play and just fool the investigator? | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/가짜 장부 작전에서 남는 도둑 둘을 추격한다 [en] | Pursue the two thieves left by the false ledger operation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/갱도 봉쇄 작전에서 늘어나는 방패병 전열을 붙잡는다 [en] | Hold the reinforced shieldbearer front line from the tunnel blockade operation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/도둑 추격 또는 방패병 집중 공격을 지원한다 [en] | Support thief pursuit or focus fire on shieldbearers | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/지난 보안 등급을 짚고 선택의 위험을 설명 [en] | Review the previous security grade and explain the risks of each choice | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/둘 중 하나의 위협만 남기는 대응 작전 지휘 [en] | Command the response operation that leaves only one of two threats | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/가짜 장부와 밀수 갱도 작전 실행 [en] | Executing the False Ledger and Smuggling Tunnel Operations | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/가짜 장부 작전에서 그대로 남는 보물 방 압박 [en] | Treasury pressure left unchanged by the false ledger operation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/가짜 장부 작전에서 우회하는 지휘 지원 [en] | Command support diverted by the false ledger operation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/갱도 봉쇄 작전에서 한 명 늘어나는 정면 압박 [en] | Frontal pressure gains one unit under the tunnel blockade operation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/출현: 조사관 2 + 회수 도둑 + 회수대장 [en] | Enemies: 2 Investigators + Retrieval Thief + Retrieval Captain | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/출현: 방패병 2 + 회수 도둑 + 회수대장 [en] | Enemies: 2 Shieldbearers + Retrieval Thief + Retrieval Captain | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/조사관 또는 방패병 둘을 한곳에 붙잡는다 [en] | Hold the two investigators or shieldbearers in one place | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전열을 돌아 명령서를 노리는 도둑을 추격한다 [en] | Chase the thief circling the front line to steal the orders | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/수련생 용사가 전열에 합류하기 전에 집중 공격한다 [en] | Focus fire on the trainee hero before they join the front line | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/가짜 장부 선택의 후속 추적 지휘 [en] | Commanding the follow-up pursuit after the false ledger choice | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/회수 도둑 예고와 보안 평가 [en] | Retrieval Thief Warning and Security Evaluation | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/가짜 장부 선택 시 둘로 늘어나는 빠른 선발대 [en] | Fast vanguard increases to two with the false ledger choice | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/갱도 봉쇄 선택 시 둘로 늘어나는 정문 전열 [en] | Front gate line increases to two with the tunnel blockade choice | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보물 방의 봉쇄 명령서를 노리는 공통 회수 요원 [en] | Shared retrieval agent targeting the blockade orders in the Treasury | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/회수 요원을 뒤따르는 공통 후반 대장 [en] | Shared late captain following the retrieval agent | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/출현: 탐험가 2 · 왕국 공병 2 · 방패병 1 · 조사관 1 · 보급 책임자 로만 1 [en] | Enemies: 2 Explorers · 2 Kingdom Sappers · 1 Shieldbearer · 1 Investigator · 1 Quartermaster Roman | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공병의 시설 진입로를 막아 교란 시간을 번다 [en] | Block the engineer's route to the facility to buy time before disruption | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/목표 시설이 바뀌면 빠르게 추격 대상을 전환한다 [en] | Quickly switch pursuit targets when the target facility changes | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전열을 우회하는 공병에게 집중 화력을 사용한다 [en] | Focus fire on engineers bypassing the front line | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공병의 시설 목표와 대응 순서를 지휘 [en] | Direct the response order based on engineers' facility targets | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕국이 전투 대신 시설 기능을 분석하기 시작했음을 알림 [en] | Announce that the kingdom has begun analyzing facility functions instead of combat | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/규정과 보급표로 전열을 유지하는 3장 최종 지휘관 [en] | Chapter 3's final commander, sustaining the front line with regulations and supply charts | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 공병의 진입로를 여는 선두 정찰대 [en] | Lead scouts opening the first engineer's entry route | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/가장 가까운 작동 중 시설을 10초간 무력화 [en] | Disable the nearest active facility for 10 seconds | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 공병 대응 뒤 흐트러진 전열을 붙잡는다 [en] | Tie up the front line disrupted by the first engineer response | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 번째 시설 교란 뒤 남은 수비 상태를 압박한다 [en] | Pressure the remaining defenses after the second facility disruption | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/실제 보급 지휘로 생존 왕국군을 회복·보호해 장기전을 강요한다 [en] | Force a prolonged battle by healing and protecting surviving royal troops through functional supply command | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/출현: 탐험가 3 · 지휘관 셀렌 1 · 방패병 1 · 조사관 1 [en] | Enemies: 3 Explorers · 1 Commander Selen · 1 Shieldbearer · 1 Investigator | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/빨라진 선발대가 왕좌로 밀려들지 못하게 전열을 유지 [en] | Hold the front line so the faster vanguard cannot push through to the Throne | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 클리어·액티브 10회·심장실 무력화 없이 클리어 [en] | First clear · Use active skill 10 times · Clear without the Heart Chamber being disabled | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/성광 사건에서 셀렌 관계 45 [en] | Reach 45 relationship with Selen in Holy events | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/길드 사건에서 로만 관계 45 [en] | Reach 45 relationship with Roman in Guild events | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/고기동 몬스터·구조 스킬 봉인 [en] | Seals high-mobility monsters and rescue skills | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/마법·상태 이상 저항 오라 전열 [en] | Frontline with a magic and status resistance aura | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/상태 정화·심장 충전 억제 [en] | Cleanses status effects and suppresses Heart charge | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/활약도가 높은 몬스터·계승 몬스터 집중 압박 [en] | Focuses pressure on high-performing and inherited monsters | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방어·수리 조합 효율 억제 [en] | Reduces the effectiveness of defense and repair teams | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/예산을 모아 시설 동결·용병 호출·긴급 보호막을 집행하는 길드 보스 [en] | Guild boss that accumulates budget to freeze facilities, summon mercenaries, and deploy emergency shields | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/시설 검수·축성 진군·최종 방벽을 운용하는 성정화 전선 보스 [en] | Holy Purification front boss using Facility Inspection, Consecrated March, and Final Barrier | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/스킬 사용·심장 액티브 준비 압박 [en] | Pressures skill use and Heart active readiness | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/위험을 인정하고 관리를 약속 [en] | Acknowledge the danger and promise to manage it | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/레온과 서로의 이름으로 맺는 다음 결투 [en] | The Next Duel with Leon, Pledged in Your Own Names | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 29 레온과 서로의 이름으로 맺는 결투 [en] | DAY 29: A Duel with Leon, Pledged in Your Own Names | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/오늘 침입 없음 · DAY 30 최종 라이벌 정식 용사 레온 [en] | No invasion today · DAY 30 final rival: Full-Fledged Hero Leon | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/레온과 성의 식구들 · 결전 전야 [en] | Leon and the castle family · Eve of the final battle | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 29 셀렌과 살아 있는 성의 권리 [en] | DAY 29: Selen and the Rights of a Living Castle | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/오늘 침입 없음 · DAY 30 최종 라이벌 정식 성기사 셀렌 [en] | No invasion today · DAY 30 final rival: Full-Fledged Paladin Selen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌과 성의 식구들 · 결전 전야 [en] | Selen and the castle family · Eve of the final battle | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/로만과 마왕성 독립 비용 [en] | Roman and the Price of Demon Castle Independence | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 29 로만과 마왕성 독립 비용 [en] | DAY 29: Roman and the Price of Demon Castle Independence | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/오늘 침입 없음 · DAY 30 최종 라이벌 길드 총감사관 로만 [en] | No invasion today · DAY 30 final rival: Guild Chief Auditor Roman | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/로만과 성의 식구들 · 결전 전야 [en] | Roman and the castle family · Eve of the final battle | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 29 · 마왕성 독립 비용 [en] | DAY 29 · The Price of Demon Castle Independence | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/서로의 성장을 읽은 마왕과 레온의 재결 [en] | A rematch between the Demon Lord and Leon, each aware of the other's growth | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/살아 있는 성을 확인·봉인하려는 정화대의 절차 [en] | The Purifiers' procedure for inspecting and sealing a living castle | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/회수 가능한 자산으로 분류된 마왕성의 독립 협상 [en] | Independence negotiations for a Demon Castle classified as a repossessable asset | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/총감사관 승진 전 긴급 회수 [en] | Emergency Repossession Before Promotion to Grand Auditor | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/마왕성 독립 비용 계산 [en] | Calculating the Price of Demon Castle Independence | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/길드 총감사관 로만의 최종 회수 보고 [en] | Guild Chief Auditor Roman's Final Repossession Report | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/부상자 구조·안전 재배치·시설 보조 [en] | Wounded Ally Rescue · Safe Repositioning · Facility Support | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/위험 대상 추적·핵심 활약 몬스터 보호·빠른 복귀 [en] | Threat Tracking · Key Contributor Protection · Quick Return | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방어력 파괴·시설 긴급 수리·느린 전열 지원 [en] | Armor Break · Emergency Facility Repair · Slow Frontline Support | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/레온·셀렌·로만 전선과 마왕성 심장, 합동 기억을 잇는 기존 회차 [en] | The existing run linking Leon, Selen, and Roman's fronts with the Castle Heart and team memories | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/세 지역의 표와 인장을 모아 경쟁 마왕을 상대하는 신규 30일 회차 [en] | A new 30-day run gathering votes and seals from three regions to face a rival Demon Lord | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/브라사·베스퍼·미렐라 첫 소개 [en] | First Introduction to Brassa, Vesper, and Mirella | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/이동 속도 -8% · 방을 자주 바꾸는 전투에 불리 [en] | Movement speed -8% · Weak in battles requiring frequent room changes | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕관 스킬 종료 후 4초 동안 방어 -15% [en] | Defense -15% for 4 seconds after the crown skill ends | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/같은 불씨 모드 반복 시 마나 비용 +20% [en] | Mana cost +20% when repeating the same ember mode | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/기본 공격 피해 -20% · 스킬 후 6초 회복량 -15% [en] | Basic attack damage -20% · Healing -15% for 6 seconds after a skill | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕관 스킬 사용 후 이동 속도 -25% 5초 [en] | Movement speed -25% for 5 seconds after using the crown skill | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/다음 본성 웨이브 변형 2개 공개 [en] | Reveals 2 modifiers for the next main castle wave | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/시설 무력화 2회 이하로 지역 챕터 완료 [en] | Complete the regional chapter with facilities disabled no more than 2 times | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/높은 방어 · 시설 충돌 · 느린 전열 [en] | High Defense · Facility Collisions · Slow Frontline | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전투 불능 합계 2명 이하 [en] | No more than 2 monsters incapacitated in total | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/회복 구역 · 둔화 · 방 입구 봉쇄 [en] | Healing Zones · Slow · Room Entrance Blockades | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/사기 피해와 회복 효과 +15% · 전투 불능 신호 강화 [en] | Morale damage and recovery effects +15% · Stronger incapacitation signals | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/합동 기억 파편 · 추억 사건 가중치 [en] | Duo Memory Fragments · Increased Memory Event Weight | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/사기 변화 · 가짜 전투 불능 · 후열 혼란 [en] | Morale Shifts · Feigned Incapacitation · Backline Confusion | 사용자 판단 |
| article_review / sentence_end_review | data/localization/ui_en.json:/messages/누적 보물 손실 0 또는 보안 A 이상 [en] | 0 cumulative treasure loss or Security A or higher | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/금화 · 계약 할인권 · 의회 표결권 [en] | Gold · Contract Discount Vouchers · Council Voting Rights | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보물 목표 · 계약 비용 · 빠른 절도 [en] | Treasure Targets · Contract Costs · Fast Theft | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/거미실 둔화 40%·내구 +1 ~1 구조 보호막 -3%p [en] | Web slow 40% · Durability +1 / Rescue shield -3%p | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/중계 이동 +20%·공격 간격 -14% ~1 회수 보류 -1초 [en] | Relay movement +20% · Attack interval -14% / Recovery delay -1 second | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/광역 공격에 목표가 함께 노출됨 [en] | Area attacks expose multiple objectives at once | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕관실과 금고 목표를 양쪽으로 분산 [en] | Splits Crown Chamber and vault objectives between two sides | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/수비 몬스터도 양쪽으로 나뉨 [en] | Defending monsters must also split between both sides | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/긴 이동 경로로 왕관실 진입 지연 [en] | Long travel route delays entry to the Crown Chamber | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/도발 최대 3명 ~1 도발 중 피해 -12% ~1 표식 피해 추가 제거 [en] | Taunt up to 3 enemies / Damage taken while taunting -12% / Removes bonus mark damage | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/시설 수리 +18 ~1 보호막 +10 ~1 돌진 거리 -25px [en] | Facility repair +18 / Shield +10 / Charge distance -25px | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/화염구 사거리 ~1 단일 피해 강화 [en] | Fireball Range / Enhanced Single-Target Damage | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/도둑 재등장·보물 손실을 관리 화면에서 사전 고지 [en] | Warn in advance on the management screen about returning thieves and treasure loss | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/고블린 보물 경로·슬라임 입구·임프 복도 [en] | Goblin on treasure route · Slime at entrance · Imp in corridor | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕좌 후방 집중으로 보물 무방비 [en] | Concentrating behind the Throne leaves treasure undefended | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/강화 시설의 체력·배치 한도 상승을 전투 전에 비교 표시 [en] | Compare upgraded facility HP and deployment capacity before battle | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/Lv.2 병영 전열·보물 경로 분담 [en] | Lv.2 Barracks frontline · Share treasure route duties | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/Lv.2 감시~1병영 예고와 탐험가 선처리 [en] | Lv.2 Watch/Barracks warning and eliminate explorers first | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/강화 시설을 비우고 왕좌 후방 배치 [en] | Leave upgraded facilities empty and deploy behind the Throne | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 보물 담당 한 슬롯을 복도로 이동 [en] | From A, move one treasure guard slot to the corridor | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/후반 단일 도둑 도착 시각과 성장 예고를 분리 표시 [en] | Show the late lone thief's arrival time separately from the growth preview | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/입구 저지 후 보물 담당 유지 [en] | Block the entrance, then retain a treasure guard | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/성장 수치만 믿고 보물 경로 미배치 [en] | Rely on growth stats alone and leave the treasure route unguarded | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 보물 담당 한 슬롯을 회복실로 이동 [en] | From A, move one treasure guard slot to the recovery room | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/조사관 1명·후반 도둑 2명의 목표와 도착 순서를 표시 [en] | Show the targets and arrival order of 1 inspector and 2 late thieves | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/조사관 집중 후 보물 경로 복귀 [en] | Focus the inspector, then return to the treasure route | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/조사관만 추격해 보물 경로 붕괴 [en] | Chasing only the inspector leaves the treasure route exposed | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 보물 담당 한 슬롯을 조사관 경로로 이동 [en] | From A, move one treasure guard slot to the inspector's route | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/탐험가→조사관→도둑→수련생 용사 순서를 전부 사전 표시 [en] | Preview the full order: Explorer → Investigator → Thief → Trainee Hero | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/함정 유도 후 후열 화력 보존 [en] | Lure into traps, then preserve backline firepower | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 무리에 전 병력·명령 소모 [en] | Spend all forces and commands on the first group | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/조사관 1명과 도둑 2명의 도착 순서를 왕국 경고문에 표시 [en] | Show the arrival order of 1 inspector and 2 thieves in the Kingdom warning | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/입구 저지·보물 경로 분담·조사관 집중 [en] | Block the entrance · Share treasure route duties · Focus the inspector | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/감시 지연과 방어 지시로 후반 보존 [en] | Preserve forces for later with watch delays and defense orders | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/도둑 예고를 무시하고 전열에 전원 배치 [en] | Ignore the thief warning and deploy everyone on the frontline | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 보물 담당 한 슬롯을 입구로 이동 [en] | From A, move one treasure guard slot to the entrance | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/승급 역할과 후반 수련생 용사 도착을 준비 화면에서 함께 비교 [en] | Compare promoted roles and the late Trainee Hero arrival together on the preparation screen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/승급 슬라임 전열·후열 분담 [en] | Split promoted Slimes between frontline and backline | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/승급 고블린~1임프의 역할 화력 집중 [en] | Focus damage according to promoted Goblin/Imp roles | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 승급 몬스터 한 슬롯을 후방으로 이동 [en] | From A, move one promoted monster slot to the rear | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방패병 전열과 후반 도둑을 서로 다른 경로 색으로 예고 [en] | Preview frontline Shieldbearers and the late thief with different route colors | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/승급 슬라임 고정·임프 후열 화력 [en] | Anchor with a promoted Slime · Imp backline firepower | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/근접 화력만 방패병 정면에 집중 [en] | Concentrate only melee damage directly in front of Shieldbearers | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/성 업그레이드 비용과 도둑 도착을 같은 자원 요약에 표시 [en] | Show castle upgrade costs and thief arrivals in the same resource summary | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보물 경로 유지·방패병 후열 처리 [en] | Hold the treasure route · Handle the Shieldbearers' backline | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/업그레이드 비용만 보고 보물 경로 비움 [en] | Focus only on upgrade costs and leave the treasure route empty | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 보물 담당 한 슬롯을 방패병 경로로 이동 [en] | From A, move one treasure guard slot to the Shieldbearer route | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/48초 선발대 뒤 셀렌 도착·집중 명령 창을 보스 배너로 예고 [en] | Use a boss banner to preview Selen's arrival after the vanguard at 48 seconds and the focus-command window | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/선발대 분담 후 셀렌 집중 [en] | Split duties against the vanguard, then focus Selen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/승급 역할로 전열 유지·후열 보스 화력 [en] | Hold the frontline with promoted roles · Backline damage on the boss | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/선발대에 명령을 소모해 셀렌 창을 놓침 [en] | Spend commands on the vanguard and miss Selen's window | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 보스 담당 한 슬롯을 보물 경로로 이동 [en] | From A, move one boss-duty slot to the treasure route | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/정찰 경로로 도착 지연 후 역할별 차단 [en] | Delay arrivals via the scouting route, then block by role | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/급습 보상 후 보물 경로 추가 방어 [en] | After raid rewards, add treasure route defenses | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/원정 선택을 확정하지 않고 전투 진입 시도 [en] | Attempt to enter battle without confirming the expedition choice | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 보물 담당 한 슬롯을 외곽으로 이동 [en] | From A, move one treasure guard slot to the outskirts | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/10초·34초 도둑 침투와 보안 평가를 분리 표시 [en] | Show thief infiltrations at 10 and 34 seconds separately from the security rating | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 침투 사이 보물 담당 유지 [en] | Keep a treasure guard between the two infiltrations | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 도둑 집중 뒤 감시 지연 재사용 [en] | Focus the first thief, then reuse the watch delay | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 침투 뒤 보물 경로를 완전히 비움 [en] | Completely empty the treasure route after the first infiltration | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/가짜 장부는 도둑, 밀수 터널은 방패병 압력으로 선택 전에 표시 [en] | Before selection, show that the fake ledger brings thief pressure and the smuggling tunnel brings Shieldbearer pressure | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/선택한 적 역할과 반대 배치를 사용 [en] | Use a deployment mismatched to the chosen enemy role | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 추격 담당 한 슬롯을 전열로 이동 [en] | From A, move one pursuit-duty slot to the frontline | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전날 선택의 초반 역할 변화와 공통 후반 회수대를 표시 [en] | Show early role changes from the previous day's choice and the shared late repossession squad | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전날 가짜 장부 대응을 그대로 계승 [en] | Carry over the previous day's fake ledger response | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전날 선택을 잊고 반대 역할 배치 [en] | Forget the previous day's choice and deploy the wrong roles | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 후반 용사 담당 한 슬롯을 전열로 이동 [en] | From A, move one late-hero-duty slot to the frontline | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 공병의 서로 다른 시설 목표와 56초 로만 도착을 표시 [en] | Show the two Sappers' different facility targets and Roman's arrival at 56 seconds | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공병 차단 명령과 후열 화력 보존 [en] | Use commands to block Sappers and preserve backline firepower | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕좌에 전원 집결해 시설 교란 방치 [en] | Gather everyone at the Throne and leave facility disruption unchecked | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 시설 담당 한 슬롯을 로만 경로로 이동 [en] | From A, move one facility-duty slot to Roman's route | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌 생존 중 강화되는 일반 적과 셀렌 우선 처치를 예고 [en] | Warn that normal enemies are empowered while Selen lives and that Selen should be defeated first | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌 우선 집중 후 일반 적 정리 [en] | Focus Selen first, then clean up normal enemies | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/수호핵 유지·지휘 종료 확인 뒤 전진 [en] | Hold the Ward Core · Advance after confirming command has ended | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/강화 일반 적만 추격해 지휘 지속 [en] | Chase only empowered normal enemies, allowing command to continue | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 셀렌 담당 한 슬롯을 수호핵으로 이동 [en] | From A, move one Selen-duty slot to the Ward Core | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/조사관·공병·도둑의 세 목표와 도착 순서를 감시탑 정보로 표시 [en] | Show the Investigator, Sapper, and Thief's three targets and arrival order in watchtower intel | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/감시 정보에 따라 시설·보물 분담 [en] | Split facility and treasure duties according to watch intel | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕좌 경로만 방어해 두 보조 목표 방치 [en] | Defend only the Throne route and neglect both secondary objectives | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 시설 담당 한 슬롯을 왕좌로 이동 [en] | From A, move one facility-duty slot to the Throne | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 번째 승급 역할과 넓어진 도착 간격을 준비 화면에 표시 [en] | Show the second promotion role and wider arrival intervals on the preparation screen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 승급 역할을 서로 다른 목표에 배치 [en] | Assign the two promoted roles to different objectives | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/수호핵 지연과 후열 화력 분담 [en] | Share Ward Core delay and backline damage duties | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 승급을 같은 후방 슬롯에 고립 [en] | Isolate both promoted units in the same rear slot | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 두 번째 승급 한 슬롯을 왕좌로 이동 [en] | From A, move one second-promotion slot to the Throne | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 방패병과 공병의 서로 다른 도착 창을 레온의 지도에 표시 [en] | Show separate arrival windows for two Shieldbearers and a Sapper on Leon's map | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 전열 창 사이 후열 화력 재배치 [en] | Reposition backline firepower between the two frontline windows | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/시설 방어 후 두 번째 방패병 집중 [en] | Defend facilities, then focus the second Shieldbearer | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 방패병에 모든 화력·명령 소모 [en] | Spend all firepower and commands on the first Shieldbearer | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 두 번째 전열 담당 한 슬롯을 시설로 이동 [en] | From A, move one second-frontline-duty slot to a facility | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/13초 레온 진입, 돌진·함성 창과 공병 시설 목표를 표시 [en] | Show Leon's entry at 13 seconds, charge and shout windows, and the Sapper's facility target | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/방어 지시로 함성 피해를 버티고 레온 집중 [en] | Withstand shout damage with defense orders, then focus Leon | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전열 유지·공병 차단 후 레온 추격 [en] | Hold the frontline · Block the Sapper, then pursue Leon | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/총공격으로 함성 중첩을 정면 교환 [en] | Use an all-out attack to trade blows head-on through stacked shouts | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌 지휘와 공병 시설 목표를 분리 표시하고 셀렌 집중 종료 조건을 예고 [en] | Show Selen's command and the Sapper's facility target separately, and preview when to stop focusing Selen | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌 우선 집중 후 공병 시설 경로 복귀 [en] | Focus Selen first, then return to the Sapper's facility route | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/시설 담당 유지와 지휘 중단 명령 분담 [en] | Split duties between guarding facilities and interrupting command | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/강화 일반 적만 추격해 지휘와 시설 압력 방치 [en] | Chase only empowered normal enemies, neglecting command and facility pressure | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 셀렌 담당 한 슬롯을 시설 후방으로 이동 [en] | From A, move one Selen-duty slot behind a facility | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 공병의 시설 목표와 조사관·방패병 도착 창을 성채 승급 조건과 함께 표시 [en] | Show the two Sappers' facility targets and the Investigator/Shieldbearer arrival windows alongside fortress promotion requirements | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/시설별 담당 분리 후 방패병 후열 화력 [en] | Split facility duties, then use backline damage against Shieldbearers | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/성채 보상만 보고 시설 경로를 비움 [en] | Focus only on fortress rewards and leave facility routes empty | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 두 번째 시설 담당 한 슬롯을 왕좌로 이동 [en] | From A, move one second-facility-duty slot to the Throne | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공성로 정찰과 공병 보급 교란의 DAY 30 편대 변화를 수치로 비교 [en] | Compare DAY 30 formation changes numerically for Siege Route Scouting and Sapper Supply Sabotage | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공성로 정찰로 조사관 경로를 제거 [en] | Use Siege Route Scouting to remove the inspector route | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공병 보급 교란으로 시설 압력을 완화 [en] | Use Sapper Supply Sabotage to ease facility pressure | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/정찰 선택 후 담당 경로를 반대로 배치 [en] | Choose scouting, then deploy to the wrong routes | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/A에서 조사관 경로 담당 한 슬롯을 시설로 이동 [en] | From A, move one inspector-route-duty slot to a facility | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 28 경로 선택, 최종 배치, 업그레이드 준비 여부를 전투 없이 확인 [en] | Check the DAY 28 route choice, final deployment, and upgrade readiness without combat | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/직전 계획을 불러와 차이를 확인 [en] | Load the previous plan and compare differences | 사용자 판단 |
| article_review | data/localization/ui_en.json:/messages/A에서 한 슬롯만 변경하고 재확인 [en] | Change only one slot from A and check again | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/0초 선발대, 54초 레온 진입, 왕실 지휘·돌진·함성·최후의 맹세 창을 모두 표시 [en] | Show the vanguard at 0 seconds, Leon's entry at 54 seconds, and all Royal Command, charge, shout, and Final Oath windows | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공성로 정찰 결과로 조사관을 제거하고 레온 집중 [en] | Remove the inspector through Siege Route Scouting and focus Leon | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/공병 보급 교란으로 시설 압력을 감수하며 최종전 유지 [en] | Sustain the final battle while handling facility pressure with Sapper Supply Sabotage | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/최종 계획을 미확인하고 함성 창에 총공격 유지 [en] | Leave the final plan unchecked and keep all-out attack active during the shout window | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 26 정식 마왕성 등록 심사 [en] | DAY 26 Official Demon Castle Registration Review | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/적 8명 · 조사~1방패~1공병 각 2 [en] | Enemies: 8 · Investigator/Shieldbearer/Sapper: 2 each | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/원정 확정 후 정찰 방어 [en] | Confirm Expedition, Then Defend Against Scouts | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/오늘 침입 없음 · DAY 30 선발대 → 셀렌~1공병대 → 정식 용사 레온 [en] | No invasion today · DAY 30 Vanguard → Selen/Sappers → Full-Fledged Hero Leon | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 30 진짜 마왕과 정식 용사 레온 [en] | DAY 30 The True Demon Lord and Full-Fledged Hero Leon | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/2단계 · 셀렌 지휘와 공병 교란 [en] | Phase 2 · Selen's Command and Sapper Disruption | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/관리 시작~13단계~1승패 결말 [en] | Management start/Phase 3/Victory and defeat endings | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/관리 시작~1전투~1승패 결말 [en] | Management start/Battle/Victory and defeat endings | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/셀렌의 점검을 버텨낸 첫 번째 성 [en] | The first castle to withstand Selen's inspection | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/왕국의 보급 총공세를 꺾고 각성한 전투 요새 [en] | A Battle Fortress awakened after defeating the Kingdom's all-out supply offensive | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/최종 결전을 지배하는 마계의 성채 [en] | A demon-realm citadel that commands the final battle | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/마왕 칙령: 숙적 대응 규약 [en] | Demon Lord's Decree: Nemesis Response Protocol | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/mask 00~015揶쎛 ??쇱젫 獄쎻뫚堉?퉪?癰궰?類ㅼ뵠 ?袁⑤빒 揶쏆늿? ?袁⑸뻻 ???筌왖??獄쏆꼶???뺣뼄. [en] | mask 00~15 repeat the same temporary image rather than actual directional variants. | 사용자 판단 |
| agreement_review | data/localization/ui_en.json:/messages/집은 한 장소가 아니야. 너에게 돌아오는 길 전부가 집이야. [en] | Home isn't one place. Every path back to you is home. | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/게임 실행부터 DAY 03 초반 수련 완료 및 DAY 04 악명 원정 진입까지 [en] | From game launch through completion of DAY 03 early training and entry into the DAY 04 Infamy Expedition | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/마왕명 저장, OP_FLAG_NAME_CONFIRMED true [en] | Save Demon Lord name, OP_FLAG_NAME_CONFIRMED true | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/초반 수련 완료 ~1 정규 캠페인 연결 [en] | Early Training Complete / Main Campaign Transition | 사용자 판단 |
| article_review | data/localization/ui_en.json:/messages/그곳에 오늘, 한 명의 F급 신입 마왕이 입주했다. [en] | Today, an F-Rank rookie Demon Lord moved in. | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/보급 상자에 마왕성 도장 찍기 [en] | Stamp Supply Crates with the Demon Castle Seal | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/마무리 공격마다 hunger +1 [en] | hunger +1 per finishing blow | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/hunger 5마다 교전 방 전체에 피해 12·사기 피해 8 [en] | Every 5 hunger: 12 damage and 8 Morale damage throughout the engaged room | 사용자 판단 |
| capitalization_review | data/localization/ui_en.json:/messages/hunger 파동: +8 [en] | hunger Pulse: +8 | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/같은 적 두 번째 이후 제어 지속 보너스 없음 [en] | No control-duration bonus from the second application on the same enemy onward | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/깃발  %d ~1 %d [en] | Flag  %d / %d | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/전투 시간  %.1f초   ·   깃발 HP  %d ~1 %d [en] | Battle Time  %.1f sec   ·   Flag HP  %d / %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/준비 완료 · %s 또는 버튼으로 발동 [en] | Ready · Press %s or click the button to activate | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/심장실 무력화 · 패시브와 액티브 정지 [en] | Heart Chamber Disabled · Passive and Active Effects Suspended | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/피해·마무리·포식 파동으로 충전 [en] | Charges from damage, finishing blows, and Devouring Waves | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/기술·회복·첫 제어·목표 변경으로 충전 [en] | Charges from skills, healing, first crowd control, and target changes | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/피해 흡수·시설 피해·수리로 충전 [en] | Charges from absorbed damage, facility damage, and repairs | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/%s  %s · 적 %d명 [en] | %s  %s · Enemies %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/E16 · 세 전선 대휴전 엔딩을 완수한 기록 명패 [en] | E16 · Commemorative nameplate for completing the Three-Front Grand Truce ending | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/• %d회차 · %s<br>  %s %s [en] | • Run %d · %s<br>  %s %s | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/• ???<br>  잠김 · %s [en] | • ???<br>  Locked · %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/해금 힌트<br>유대 %d · 개인 기억 각 %d개<br>함께 출전 %d일 · 역할 조합 %d회 [en] | Unlock Hint<br>Bond %d · Personal Memories: %d each<br>Deployed Together: %d days · Role Combos: %d | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/6초 등대 ~1 일반 적 최대 2명 유인 ~1 확인한 적 표식 [en] | 6-sec beacon / Lures up to 2 normal enemies / Marks spotted enemies | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/반경 190 보호막 40 ~1 5초간 초당 회복 3 ~1 정화 1개 [en] | Radius 190: Shield 40 / For 5 sec: Heal 3 per sec / Cleanse 1 effect | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/주의 · %s은(는) 멤버 미출전으로 비활성 예정입니다: %s [en] | Warning · %s will be inactive because these members are not deployed: %s | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/작전 지도  ~1  최종 라이벌 루트 [en] | Operations Map  /  Final Rival Route | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/첫 진입 초대장  ·  대체 전선 하나를 즉시 해금하세요. [en] | First-Visit Invitation  ·  Instantly unlock an alternate front. | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/현재 경로  ·  %s [en] | Current Route  ·  %s | 사용자 판단 |
| spacing_review | data/localization/ui_en.json:/messages/숙련 Lv.%d  ·  인장  ·  %s [en] | Mastery Lv.%d  ·  Seals  ·  %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/선택 지역 규칙 소개; 본성 통로와 암반 조사 예고 [en] | Learn the first region; scout the main passages and rock edge | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/안건 효과와 표결일 공개; 공사 예산·안전 규정 연결 [en] | Preview the first agenda; construction budget and safety rules | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전초기지 강화; 본성 목표 진입 정찰 준비 [en] | Upgrade the outpost; scout approaches to castle objectives | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/첫 공개 표결; 확장 공사에 적용될 규정 선택 [en] | First public vote; regulations for expansion construction | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/라이벌 지원 또는 방해; 공사 점검~1간섭 [en] | Rival support or interference; construction inspection | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/성 등급 확장으로 암반을 파낼 계획; 왕관실·금고·왕관 진화 예고 [en] | Plan rock excavation through castle grades; preview the Crown Chamber, vault, and evolution | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/성 등급으로 열린 1층 구역 검수; 왕관실·금고 자유 배치와 자동 길 학습 [en] | Inspect the unlocked first-floor district; free placement and automatic paths to crown and vault | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/확장 구역 보조 목표 첫 방어; 의회 기록을 노리는 절도 [en] | Defend expansion objectives against theft of council records | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/같은 1층의 본성·확장 구역 사이 지원 이동 학습 [en] | Learn support movement between the original castle and expansion on the same first floor | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/전초기지 2차 습격 예고; 내부 시설과 외부 경비 책임 병존 [en] | Second outpost raid preview; defend internal facilities and external guards | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/두 번째 공개 표결; 배송·공방·검역의 확장 구역 적용 [en] | Second public vote; delivery, workshops, and quarantine in the expansion | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/진화 또는 인장 대체; 확장 왕관실의 성장 회수 [en] | Crown evolution or seal replacement in the expansion Crown Chamber | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/DAY 30 상대와 지원 세력 공개; 새 구역을 포함한 방어 준비 [en] | Final representative and support revealed; prepare the expanded castle | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/마지막 공개 표결; 인장 감사·왕관 권리·자치·독립 [en] | Final public vote; seal audit, crown rights, autonomy, and independence | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/Stage04 확장 구역 시설 종합 시험 [en] | Stage 04 expansion facility comprehensive trial | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/관계·지역·전초기지·확장 구역 회수와 최종 준비 [en] | Review relationships, regions, outpost, and expansion; final preparations | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/경쟁 마왕 최종전과 엔딩; 왕좌와 확장 시설의 공동 방어 결산 [en] | Final rival battle and joint defense of throne and expansion facilities | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/시설·확장 구역 목표 응급 보강 [en] | Emergency reinforcement for facilities and expansion objectives | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/문턱·연결 통로 제어, 아군 구조 보조 [en] | Doorway and passage control, ally rescue support | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/문턱·연결 통로 제어와 저체력 아군 구조 [en] | Doorway and passage control, low-HP ally rescue | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/구역 간 기동·위험 예고·인장 회수 [en] | Zone mobility · Threat warnings · Seal recovery | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/확장 구역 목표를 노리는 적의 진입 위치 공개 [en] | Reveals entry points of enemies targeting expansion objectives | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/messages/빠른 목표 전환 · 인장 절도 · 다른 방 기습 [en] | Fast target switching · Seal theft · Room ambush | 사용자 판단 |
| spacing_review / sentence_end_review | data/localization/ui_en.json:/messages/• %d회차 · %s %s<br>  지역 %s · 전초 %s~1%s · 구역 %s<br>  대표 %s · 관계 %s<br>  왕관 %s · 인장 %d · 표 %d · 독립 %d<br>  DAY30 %.1f초 · 본성 생존 %d~1확장 생존 %d · 구역 피해 %s [en] | • Run %d · %s %s<br>  Regions %s · Outpost %s/%s · District %s<br>  Representative %s · Relations %s<br>  Crown %s · Seals %d · Votes %d · Independence %d<br>  DAY30 %.1f sec · Original survivors %d/Expansion survivors %d · Zone damage %s | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/supplemental_messages/감시초소 · 추가 피해 +%d ~1 둔화 적용 %d회 [en] | Watch Post · Bonus damage +%d / Slow applied %d times | 사용자 판단 |
| sentence_end_review | data/localization/ui_en.json:/supplemental_messages/병영 · 추가 피해 +%d ~1 피해 감소 %d [en] | Barracks · Bonus damage +%d / Damage reduced %d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/프로필 버전 또는 ID가 올바르지 않습니다. [zh_CN] | 档案版本或 ID 无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/2회차 교리 ID 형식이 올바르지 않습니다. [zh_CN] | 二周目教义 ID 格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/2회차 선택 ID 형식이 올바르지 않습니다: %s [zh_CN] | 二周目选择 ID 格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/저장 v3 프로필 ID 형식이 올바르지 않습니다: %s [zh_CN] | v3 存档的档案 ID 格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/레온 적응 ID 형식이 올바르지 않습니다: %s [zh_CN] | 里昂适应 ID 格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/마왕 체력 수치가 올바르지 않습니다. [zh_CN] | 魔王 HP 数值无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/저장 v2 JSON 형식이 올바르지 않습니다. [zh_CN] | v2 存档 JSON 格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/저장 v3 JSON 형식이 올바르지 않습니다. [zh_CN] | v3 存档 JSON 格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/언어 카탈로그에 locales가 없습니다: %s [zh_CN] | 语言目录缺少 locales：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/UI 설정을 저장하지 못했습니다: %s [zh_CN] | 无法保存 UI 设置：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/JSON 파싱 실패: %s [zh_CN] | JSON 解析失败：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/최상위 값은 Dictionary여야 합니다: %s [zh_CN] | 根值必须为 Dictionary：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/吏?먰븯吏 ?딅뒗 wall catalog schema_version?낅땲?? [zh_CN] | 不支持此墙体目录 schema_version。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/assets??Dictionary?ъ빞 ?⑸땲?? [zh_CN] | assets 必须为 Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/join_profiles??Dictionary?ъ빞 ?⑸땲?? [zh_CN] | join_profiles 必须为 Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/structural_wall_sets??Dictionary?ъ빞 ?⑸땲?? [zh_CN] | structural_wall_sets 必须为 Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/boundary_marker_sets??Dictionary?ъ빞 ?⑸땲?? [zh_CN] | boundary_marker_sets 必须为 Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/V2 ?곌껐遺???꾩쟾 怨듬갚?대ŉ 援ы삎 portal~1socket marker ?명듃瑜??쒖꽦?뷀븷 ???놁뒿?덈떎. [zh_CN] | V2 连接处必须完全留空，不能启用旧版 portal/socket 标记集。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s ?명듃??Dictionary?ъ빞 ?⑸땲?? [zh_CN] | %s 组必须为 Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s??decorative_fallback=false?ъ빞 ?⑸땲?? [zh_CN] | %s 必须设置 decorative_fallback=false。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s??marker_set??媛吏????놁뒿?덈떎. [zh_CN] | %s 不能包含 marker_set。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s는 긴 정점 원본을 중복 합성하지 않는 edge_overlap 정책이어야 합니다. [zh_CN] | %s 必须使用 edge_overlap 策略，不得重复合成长顶点原图。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s??edge_segments??Dictionary?ъ빞 ?⑸땲?? [zh_CN] | %s 的 edge_segments 必须为 Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s??vertices??Dictionary?ъ빞 ?⑸땲?? [zh_CN] | %s 的 vertices 必须为 Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s join profile은 Dictionary여야 합니다. [zh_CN] | %s 的连接配置必须为 Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s canvas_px는 256x256이어야 합니다. [zh_CN] | %s 的 canvas_px 必须为 256x256。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s vertex_anchor_px가 필요합니다. [zh_CN] | %s 需要 vertex_anchor_px。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s는 soot_charcoal_gray 팔레트를 사용해야 합니다. [zh_CN] | %s 必须使用 soot_charcoal_gray 调色板。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s ?먯궛? Dictionary?ъ빞 ?⑸땲?? [zh_CN] | %s 资源必须为 Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s~1%s??edge_segment?ъ빞 ?⑸땲?? [zh_CN] | %s/%s 必须为 edge_segment。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s orientation_key媛 ?щ’怨??ㅻ쫭?덈떎. [zh_CN] | %s 的 orientation_key 与槽位不符。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s는 structural_boundary 자산이어야 합니다. [zh_CN] | %s 必须为 structural_boundary 资源。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s는 runtime 상태여야 합니다. [zh_CN] | %s 必须处于 runtime 状态。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s content_bbox_px가 유효하지 않습니다. [zh_CN] | %s 的 content_bbox_px 无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s runtime PNG가 없습니다: %s [zh_CN] | 缺少 %s 的运行时 PNG：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s runtime PNG를 읽을 수 없습니다. [zh_CN] | 无法读取 %s 的运行时 PNG。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s 실제 PNG가 256x256이 아닙니다. [zh_CN] | %s 的实际 PNG 尺寸不是 256x256。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s source_doc가 없습니다: %s [zh_CN] | 缺少 %s 的 source_doc：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s 앞가림 PNG가 없습니다: %s [zh_CN] | 缺少 %s 的前景遮挡 PNG：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s 앞가림 bbox가 유효하지 않습니다. [zh_CN] | %s 的前景遮挡 bbox 无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s 앞가림 PNG는 본체와 같은 256x256이어야 합니다. [zh_CN] | %s 的前景遮挡 PNG 必须与主体一样为 256x256。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s 앞가림 alpha가 본체 밖으로 나갔습니다. [zh_CN] | %s 的前景遮挡 alpha 超出了主体范围。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s source_anchor_extent_px가 실제 bbox와 다릅니다. [zh_CN] | %s 的 source_anchor_extent_px 与实际 bbox 不符。 | 사용자 판단 |
| punctuation_review | data/localization/ui_zh_cn.json:/messages/%s edge connector媛 2:1 ?깃컖 異뺢낵 留욎? ?딆뒿?덈떎. [zh_CN] | %s 的边连接点不符合 2:1 等距轴。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/놓아서 위치 검토 · 확정 전 비용 사용 없음 · ESC로 취소 [zh_CN] | 放下以检查位置 · 确认前不消耗资源 · ESC 取消 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/다른 건설 구역을 고르거나 ESC로 취소하세요. [zh_CN] | 请选择其他建造区域，或按 ESC 取消。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/긴급 예산: 보호막 %d · 주변 길드 병력 HP 12 회복. [zh_CN] | 紧急预算：护盾 %d · 附近公会部队恢复 12 HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/산성 장판이 5초 동안 생성되었습니다. 내부 몬스터 DEF -2·수리 -40%·초당 피해 2. [zh_CN] | 酸液区域生成，持续 5 秒。区域内魔物 DEF -2 · 维修 -40% · 每秒受到 2 点伤害。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s의 야전 응급처치: %s의 체력을 %d 회복했습니다. [zh_CN] | %s 的战地急救：为 %s 恢复了 %d HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 회복 · 피해 감소 [zh_CN] | 恢复 HP · 伤害减免 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s의 최후의 맹세: 체력을 회복하고 방어막을 전개합니다. [zh_CN] | %s 发动最后的誓言：恢复 HP 并展开屏障。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s의 보급 지휘: %s의 체력을 회복하고 방어막을 보급합니다. [zh_CN] | %s 的补给指挥：恢复 %s 的 HP 并提供屏障。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/마왕성 체력이 0이 되었습니다. [zh_CN] | 魔王城 HP 降至 0。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/잔여 전력: HP %d ~1 %d [zh_CN] | 剩余战力：HP %d / %d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/마왕성 체력: %d ~1 %d [zh_CN] | 魔王城 HP：%d / %d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/마왕성 체력: [zh_CN] | 魔王城 HP： | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/모리의 포자가 %s의 체력을 46 회복했습니다. [zh_CN] | 莫里的孢子为 %s 恢复了 46 HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/두둠의 버팀 박자가 같은 방 아군 %d명을 회복했습니다. [zh_CN] | 咚咚的坚守节拍恢复了同一房间 %d 名友军的 HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/미미가 %s을 금고 뒤로 빼내고 체력을 30 회복했습니다. [zh_CN] | 咪咪将 %s 拉到金库后方，并恢复了 30 HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/런타임 VFX 카탈로그에 없는 ID입니다: %s [zh_CN] | 运行时 VFX 目录中没有此 ID：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/HP+24 · 방어+1 [zh_CN] | HP+24 · 防御+1 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/다음 방어 최대 HP +24 · 방어력 +1 [zh_CN] | 下次防御最大 HP +24 · 防御力 +1 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/포식 심장 액티브: %s 방을 5초 동안 삼킵니다. 왕좌 HP -35. [zh_CN] | 吞噬之心主动技能：吞下 %s 房间 5 秒。王座 HP -35。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/포식 파동: 교전 중인 적 %d명에게 체력 피해 %d, 사기 피해 %d. [zh_CN] | 吞噬波动：对交战中的 %d 名敌人造成 %d 点 HP 伤害、%d 点士气伤害。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/Update 4 VFX ID를 런타임 카탈로그에서 찾지 못했습니다: %s [zh_CN] | 运行时目录中找不到 Update 4 VFX ID：%s | 사용자 판단 |
| punctuation_review | data/localization/ui_zh_cn.json:/messages/%d~1%d: %s -> %s, 위치 %d,%d [zh_CN] | %d/%d：%s -> %s，位置 %d,%d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/VFX 카탈로그 오류: %s [zh_CN] | VFX 目录错误：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/깃발 HP %d ~1 %d [zh_CN] | 旗帜 HP %d / %d | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/방어 보상  금화 %d · 식량 %d [zh_CN] | 防御奖励  金币 %d · 粮食 %d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/마왕성 진화: %d단계 %s · 구역 %d · 시설 Lv.%d · 신규 %d곳 (castle_evolution_stage_%02d) [zh_CN] | 魔王城进化：第 %d 阶段 %s · 区域 %d · 设施 %d级 · 新增 %d 处（castle_evolution_stage_%02d） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/니아: 금화도 챙겼고 퇴로도 열렸네. 보안 평가는 D야. (nia_security_review_d) [zh_CN] | 妮娅：金币拿到了，退路也畅通。安保评级 D。（nia_security_review_d） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/니아: 보물은 만졌지만 나가지는 못했네. 보안 평가는 C. (nia_security_review_c) [zh_CN] | 妮娅：摸到宝物了，却没能出去。安保评级 C。（nia_security_review_c） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/니아: 보물 방까지는 갔지만 손은 못 댔어. 보안 평가는 A. (nia_security_review_a) [zh_CN] | 妮娅：到了宝库，却没能碰到宝物。安保评级 A。（nia_security_review_a） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/니아: 이번엔 보물 방 문도 못 봤네. 보안 평가 S, 인정할게. (nia_security_review_s) [zh_CN] | 妮娅：这次连宝库的门都没看到。安保评级 S，我服了。（nia_security_review_s） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/성 업그레이드 심사: Stage 02 비용 마련 완료. (stage_two_upgrade_funded) [zh_CN] | 城堡升级审查：第02阶段 所需资金已备齐。（stage_two_upgrade_funded） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/성 업그레이드 심사: 비용 부족. 필요: %s. (stage_two_upgrade_unfunded) [zh_CN] | 城堡升级审查：资金不足。需要：%s。（stage_two_upgrade_unfunded） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/Stage 02 해금: 비용 심사와 셀렌 점검을 통과해 다음 성 단계 적용 준비가 끝났다. (stage_two_unlock_ready) [zh_CN] | 第02阶段 解锁：已通过费用审查和瑟伦检查，下一城堡阶段准备就绪。（stage_two_unlock_ready） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/Stage 02 해금 보류: 심사 필요 보유 자원을 다시 확보해야 한다. 필요: %s. (stage_two_unlock_blocked) [zh_CN] | 第02阶段 暂缓解锁：需重新筹齐审查所需持有资源。需要：%s。（stage_two_unlock_blocked） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/DAY %d 최종 공성전을 다시 준비합니다. 왕좌 체력을 완전히 복구했습니다. [zh_CN] | 重新准备 第%d天 最终攻城战。王座 HP 已完全恢复。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/노란색으로 표시된 유효 대상을 클릭하세요. ESC 또는 우클릭으로 취소할 수 있습니다. [zh_CN] | 请点击黄色标出的有效目标。可按 ESC 或右键取消。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/방 ID 표시 %s. [zh_CN] | 房间 ID 显示 %s。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/설치할 위치를 클릭하거나 끌어다 놓으세요 · ESC 취소 [zh_CN] | 点击安装位置或拖拽放下 · ESC取消 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/배치할 위치를 클릭하거나 끌어다 놓으세요 · ESC 취소 [zh_CN] | 点击部署位置或拖拽放下 · ESC取消 | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/승급  %s [zh_CN] | 晋升  %s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s 집중 성장: EXP +%d, %s. [zh_CN] | %s 重点培养：EXP +%d，%s。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/DAY %d 방어전을 다시 준비합니다. 왕좌 체력을 완전히 복구했습니다. [zh_CN] | 重新准备 第%d天 防御战。王座 HP 已完全恢复。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s을(를) 바꾸는 중입니다.<br>하단 건설 도구함에서 시설을 고르면 미리보기만 표시됩니다.<br>ESC로 취소할 수 있습니다. [zh_CN] | 正在更换 %s。<br>从下方建造工具箱选择设施时，仅显示预览。<br>可按 ESC 取消。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/효과: 이 방의 아군을 전투 중 조금씩 회복합니다. [zh_CN] | 效果：战斗中逐渐恢复本房间友军的 HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s을(를) Lv.%d로 강화했습니다. 체력 +80, 배치 한도 +1. [zh_CN] | 已将 %s 强化至 %d级。HP +80，部署上限 +1。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 %d ~1 몬스터 %d명 배치. 이 방에 배치된 아군은 인접 방 방어 중에도 공격 +%d%%, 받는 피해 -%d%%. [zh_CN] | HP %d / 可部署 %d 名魔物。部署于此的友军即使防守相邻房间，仍获得攻击 +%d%%、受到伤害 -%d%%。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 %d ~1 몬스터 %d명 배치. 도둑은 이 방을 목표로 이동합니다. 5초 방치되면 금화 100을 잃습니다. [zh_CN] | HP %d / 可部署 %d 名魔物。盗贼会前往此房间。放任 5 秒将损失 100 金币。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 %d ~1 몬스터 %d명 배치. 내부 초당 %.1f, 배치 아군이 인접 방에서 싸울 때 초당 %.1f 회복합니다. [zh_CN] | HP %d / 可部署 %d 名魔物。内部每秒恢复 %.1f，部署友军在相邻房间作战时每秒恢复 %.1f。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 %d ~1 몬스터 %d명 배치. 이 방과 영향 범위의 적 이동 -%d%%, 해당 적에게 아군 피해 +%d%%. [zh_CN] | HP %d / 可部署 %d 名魔物。本房间及影响范围内敌人移动 -%d%%，友军对这些敌人的伤害 +%d%%。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 %d ~1 몬스터 %d명 배치. 현재 성 단계에서 모든 아군이 받는 피해 -%d%%. [zh_CN] | HP %d / 可部署 %d 名魔物。当前城堡阶段下，所有友军受到的伤害 -%d%%。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력이 낮으면 회복 시설로 이탈 · 피해 감소와 생존 우선 [zh_CN] | HP 较低时前往恢复设施 · 优先减伤与生存 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/배치 방과 이웃 방까지만 교전 · 저체력 방어막과 방어선 복귀 [zh_CN] | 仅在部署房间及相邻房间交战 · 低 HP 时获得护盾并返回防线 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/보스 체력 50%: 임프 화염구와 후퇴선을 활용해 남은 전투를 버티세요. [zh_CN] | 首领 HP 50%：利用小恶魔火球和撤退线，撑过剩余战斗。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력  [zh_CN] | HP  | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/ESC · 배치 화면으로 이동 [zh_CN] | ESC · 前往部署界面 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/ESC로도 취소할 수 있습니다. [zh_CN] | 也可按ESC取消。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s · %s<br>원하는 방으로 끌어 배치합니다. 짧게 누르거나 Enter로 선택한 뒤 방을 클릭할 수도 있습니다. [zh_CN] | %s · %s<br>拖到目标房间即可部署。也可单击或按Enter选择，再点击房间。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 %s · 배치 %d~1%d [zh_CN] | HP %s · 驻守 %d/%d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/생존 · 체력 우선 후퇴 [zh_CN] | 生存优先 · 优先保存HP并撤退 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/ESC · 현재 드래그 취소 [zh_CN] | ESC · 取消当前拖动 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s<br>왼쪽에서 건설 확정<br>ESC 취소 [zh_CN] | %s<br>在左侧确认建造<br>ESC取消 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s<br>맵에서 대상 클릭<br>ESC 취소 [zh_CN] | %s<br>点击地图上的目标<br>ESC取消 | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/현재 선택  %s [zh_CN] | 当前选择  %s | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/시작 방  %s [zh_CN] | 起始房间  %s | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/추천  %s [zh_CN] | 推荐  %s | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/최종 진화 완료  ·  %s  \|  %s [zh_CN] | 最终进化完成  ·  %s  \|  %s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/공유 EXP + 개별 활약 EXP [zh_CN] | 共享EXP + 个人表现EXP | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/공유 EXP + 개별 활약 EXP · 집중 성장 1명 선택 [zh_CN] | 共享EXP + 个人表现EXP · 选择1名集中成长 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/성장 확인 완료 · 공유 EXP + 개별 활약 EXP [zh_CN] | 成长已确认 · 共享EXP + 个人表现EXP | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/EXP와 다음 방어 준비 효과를 받을 한 명을 고르세요. [zh_CN] | 请选择一名魔物，获得EXP与下次防御准备效果。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/스토리 저장 schema가 올바르지 않습니다. [zh_CN] | 剧情存档schema无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/스토리 cue 위치가 올바르지 않습니다. [zh_CN] | 剧情cue位置无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/스토리 Auto 설정 형식이 올바르지 않습니다. [zh_CN] | 剧情Auto设置格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/비활성 스토리 저장에 진행 중인 cue 정보가 남아 있습니다. [zh_CN] | 未激活的剧情存档仍含有进行中的cue数据。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/진행 중인 스토리에 현재 cue ID가 없습니다. [zh_CN] | 进行中的剧情缺少当前cue ID。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/의회 DAY 항목은 Dictionary여야 합니다: %s [zh_CN] | 议会天数条目必须是Dictionary：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/레온 자세 자료가 사전 형식이 아닙니다: %s [zh_CN] | 里昂架势数据不是Dictionary：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/존재하지 않는 계약 ID입니다: %s [zh_CN] | 契约ID不存在：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/의회 표결 회차 상태가 Dictionary가 아닙니다. [zh_CN] | 议会表决周目状态不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/경쟁 마왕 회차 상태가 Dictionary가 아닙니다. [zh_CN] | 竞争魔王周目状态不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/엔딩 %s의 규칙이 사전 형식이 아닙니다. [zh_CN] | 结局%s的规则不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/엔딩 키와 id가 일치하지 않습니다: %s [zh_CN] | 结局键与id不符：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/엔딩 %s의 점수 가중치가 사전 형식이 아닙니다. [zh_CN] | 结局%s的评分权重不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/fallback 엔딩은 정확히 하나여야 합니다. 현재 %d개입니다. [zh_CN] | fallback结局必须恰有一个，当前有%d个。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/조건이 사전 형식이 아닙니다. [zh_CN] | 条件不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/all 조건은 배열이어야 합니다. [zh_CN] | all条件必须是数组。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/any 조건은 배열이어야 합니다. [zh_CN] | any条件必须是数组。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/fallback 엔딩이 없습니다. [zh_CN] | 缺少fallback结局。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s의 조건이 사전 형식이 아닙니다. [zh_CN] | %s的条件不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s의 조건 조합은 all~1any~1not 중 하나만 사용할 수 있습니다. [zh_CN] | %s的条件组合只能使用all/any/not中的一种。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/contains는 배열, 사전, 문자열에만 사용할 수 있습니다. [zh_CN] | contains仅可用于数组、Dictionary或字符串。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/지표 %s의 정의가 사전 형식이 아닙니다. [zh_CN] | 指标%s的定义不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/잘못된 전선 ID입니다: %s [zh_CN] | 战线ID无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/존재하지 않는 마왕성 심장 ID입니다: %s [zh_CN] | 魔王城心脏ID不存在：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/왕좌 HP가 36 미만이라 포식 복도를 사용할 수 없습니다. [zh_CN] | 王座HP低于36，无法使用吞噬走廊。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/몬스터 개체 %s의 자료가 사전 형식이 아닙니다. [zh_CN] | 魔物个体%s的数据不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/몬스터 개체 키와 instance_id가 일치하지 않습니다: %s [zh_CN] | 魔物个体键与instance_id不符：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/몬스터 개체 %s의 species_id를 찾을 수 없습니다: %s [zh_CN] | 找不到魔物个体%s的species_id：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/몬스터 개체 %s의 character_id를 찾을 수 없습니다: %s [zh_CN] | 找不到魔物个体%s的character_id：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/배치 목록은 Array여야 합니다. [zh_CN] | 部署列表必须是Array。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/배치 몬스터는 중복 없는 instance ID여야 합니다. [zh_CN] | 部署魔物的instance ID不得重复。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/전초기지 회차 상태가 Dictionary가 아닙니다. [zh_CN] | 前哨站周目状态不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/전초기지 HP가 0~0최대 HP 범위를 벗어났습니다. [zh_CN] | 前哨站HP超出0~最大HP范围。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/지역 경로 회차 상태가 Dictionary가 아닙니다. [zh_CN] | 地区路线周目状态不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/저장 v4 JSON 형식이 올바르지 않습니다. [zh_CN] | v4存档JSON格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/저장 v5 JSON 형식이 올바르지 않습니다. [zh_CN] | v5存档JSON格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/저장 v4 현재 회차 ID 형식이 올바르지 않습니다: %s [zh_CN] | v4存档当前周目ID格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/심장 사건 후보 ID 형식이 올바르지 않습니다. [zh_CN] | 心脏事件候选ID格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/심장 ID 형식이 올바르지 않습니다. [zh_CN] | 心脏ID格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/심장실 체력 형식이 올바르지 않습니다: %s [zh_CN] | 心脏室HP格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/심장실 체력이 0~0최대 체력 범위를 벗어났습니다. [zh_CN] | 心脏室HP超出0~最大HP范围。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/배치된 심장실은 최대 체력이 1 이상이어야 합니다. [zh_CN] | 已部署心脏室的最大HP必须至少为1。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/배치되지 않은 심장실의 체력은 0이어야 합니다. [zh_CN] | 未部署心脏室的HP必须为0。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/몽등 심장 최대 HP 상태가 올바르지 않습니다: %s [zh_CN] | 梦灯之心最大HP状态无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/Stage 02 이상 3차 회차에는 heart_chamber 배치가 필요합니다. [zh_CN] | 第02阶段及以上的第3次更新周目需要部署heart_chamber。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/DAY 30 라이벌과 front_id가 일치하지 않습니다. [zh_CN] | 第30天宿敌与front_id不符。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/전선만 선택한 Phase 3 회차에는 심장·심장방을 넣을 수 없습니다. [zh_CN] | 仅选择战线的Phase 3周目不得包含心脏或心脏室。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/전선만 선택한 Phase 3 회차에는 합동기를 넣을 수 없습니다. [zh_CN] | 仅选择战线的Phase 3周目不得包含合击技。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/Update 4 접근성 설정 형식이 올바르지 않습니다. [zh_CN] | Update 4无障碍设置格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/Update 4 접근성 토글 형식이 올바르지 않습니다: %s [zh_CN] | Update 4无障碍开关格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/Update 4 엔딩 목록 형식이 올바르지 않습니다. [zh_CN] | Update 4结局列表格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/등록되지 않은 Update 4 엔딩입니다: %s [zh_CN] | 未登记的Update 4结局：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/의회 대표·지원 ID 형식이 올바르지 않습니다: %s [zh_CN] | 议会代表·支援ID格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/왕관 상태 ID 형식이 올바르지 않습니다: %s [zh_CN] | 王冠状态ID格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/진행 중 v4 레거시 회차에는 Update 4 상태를 삽입할 수 없습니다. [zh_CN] | 无法向进行中的旧版v4周目插入Update 4状态。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/등록되지 않은 Update 4 참조입니다: %s~1%s [zh_CN] | 未登记的Update 4引用：%s/%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/보스 체력 대응 [zh_CN] | 应对首领HP | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/선택 지우기 · ESC [zh_CN] | 清除选择 · ESC | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/목록을 스크롤하거나 Tab으로 이동해 결말을 선택하세요. [zh_CN] | 滚动列表或按Tab移动，选择结局。 | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/DAY %02d  밤 [zh_CN] | 第%02d天  夜晚 | 사용자 판단 |
| spacing_review / latin_review | data/localization/ui_zh_cn.json:/messages/마왕성 체력  %d ~1 %d [zh_CN] | 魔王城HP  %d / %d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 [zh_CN] | HP | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/연결 방  %s [zh_CN] | 连接房间  %s | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/비용  %s [zh_CN] | 费用  %s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 %d ~1 배치 %s [zh_CN] | HP %d / 部署 %s | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/공격력   %d [zh_CN] | 攻击力   %d | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/방어력   %d [zh_CN] | 防御力   %d | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/지능     %d [zh_CN] | 智力     %d | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/충성도   %d [zh_CN] | 忠诚度   %d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s 준비 · 노란 %s 클릭 · ESC~1우클릭 취소 [zh_CN] | %s就绪 · 点击黄色%s · ESC/右键取消 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/전장의 노란 %s 표시를 클릭하면 즉시 발동 · CP %d [zh_CN] | 点击战场上的黄色%s标记立即发动 · CP %d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/ · 체력 위험 [zh_CN] |  · HP危急 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s 대상 · CP %d [zh_CN] | %s目标 · CP %d | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/효과  %s<br>추천  %s<br>주의  %s [zh_CN] | 效果  %s<br>推荐  %s<br>注意  %s | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/건물을 끌어 놓기  →  비용·효과 검토  →  확정    \|    클릭·방향키로도 배치 [zh_CN] | 拖放建筑  →  查看费用·效果  →  确认    \|    也可点击或使用方向键部署 | 사용자 판단 |
| spacing_review / latin_review | data/localization/ui_zh_cn.json:/messages/지도 · 출전 동료만 표시    \|    카드 끌기 또는 Enter → 방 클릭 [zh_CN] | 地图 · 仅显示出战伙伴    \|    拖动卡片，或按Enter → 点击房间 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/취소 · ESC [zh_CN] | 取消 · ESC | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력 %d · 수비대 %d ~1 %d [zh_CN] | HP %d · 守军 %d / %d | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/건설 비용   [zh_CN] | 建造费用   | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/기억을 선택해 읽기 · Tab으로 목록 이동 [zh_CN] | 选择记忆阅读 · Tab移动列表 | 사용자 판단 |
| spacing_review / latin_review | data/localization/ui_zh_cn.json:/messages/금화 %d · EXP +%d  ~1  하루 2회 [zh_CN] | 金币%d · EXP +%d  /  每日2次 | 사용자 판단 |
| spacing_review / latin_review | data/localization/ui_zh_cn.json:/messages/체력 %d → %d    공격 %d → %d    방어 %d → %d [zh_CN] | HP %d → %d    攻击%d → %d    防御%d → %d | 사용자 판단 |
| spacing_review / latin_review | data/localization/ui_zh_cn.json:/messages/Enter · 이름 확정     Tab · 다음 항목 [zh_CN] | Enter · 确认名字     Tab · 下一项 | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/DAY %02d  ~1  방어 기록 [zh_CN] | 第%02d天  /  防御记录 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/모든 동료를 스크롤하거나 Tab으로 선택할 수 있습니다. [zh_CN] | 可滚动查看所有伙伴，或按Tab选择。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/QA · 빠른 시작 [zh_CN] | QA · 快速开始 | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/이점: %s  ·  대가: %s [zh_CN] | 收益：%s  ·  代价：%s | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/%s  ·  %s 예상  (%d~1%d~1%d) [zh_CN] | %s  ·  预计%s  （%d/%d/%d） | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/산성 · DEF -%d [zh_CN] | 酸液 · DEF -%d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/카탈로그 최상위 값은 Dictionary여야 합니다: %s [zh_CN] | 目录顶层值必须是Dictionary：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/entries가 비어 있거나 Dictionary가 아닙니다. [zh_CN] | entries为空或不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s: 항목이 Dictionary가 아닙니다. [zh_CN] | %s：条目不是Dictionary。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s: anchor가 잘못되었습니다: %s [zh_CN] | %s：anchor无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s: depth가 잘못되었습니다: %s [zh_CN] | %s：depth无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s: intensity가 잘못되었습니다: %s [zh_CN] | %s：intensity无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s: fps는 0보다 커야 합니다. [zh_CN] | %s：fps必须大于0。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s: loop는 bool이어야 합니다. [zh_CN] | %s：loop必须是bool。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/%s: reduce_flash는 bool이어야 합니다. [zh_CN] | %s：reduce_flash必须是bool。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/활성 VFX ID가 카탈로그에 없습니다: %s [zh_CN] | 目录中缺少活跃VFX ID：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/v1.2.2 전투 계획 schema가 올바르지 않습니다. [zh_CN] | v1.2.2战斗计划schema无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/v1.2.2 마지막 확정 배치 fingerprint가 올바르지 않습니다. [zh_CN] | v1.2.2最后确认部署fingerprint无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/v1.2.2 retry 날짜가 올바르지 않습니다. [zh_CN] | v1.2.2 retry日期无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/v1.2.2 retry 문구 형식이 올바르지 않습니다: %s [zh_CN] | v1.2.2 retry文本格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/v1.2.2 retry 지침 형식이 올바르지 않습니다. [zh_CN] | v1.2.2 retry指令格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/v1.2.2 retry 배치 형식이 올바르지 않습니다: %s [zh_CN] | v1.2.2 retry部署格式无效：%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/v1.2.2 UI 상태 형식이 올바르지 않습니다. [zh_CN] | v1.2.2 UI状态格式无效。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/v1.2.2 UI 접기 상태가 올바르지 않습니다: %s [zh_CN] | v1.2.2 UI折叠状态无效：%s | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/깃발  %d ~1 %d [zh_CN] | 旗帜  %d / %d | 사용자 판단 |
| spacing_review / latin_review | data/localization/ui_zh_cn.json:/messages/전투 시간  %.1f초   ·   깃발 HP  %d ~1 %d [zh_CN] | 战斗时间  %.1f秒   ·   旗帜HP  %d / %d | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/%s  %s · 적 %d명 [zh_CN] | %s  %s · 敌人%d名 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/HP %d · 왕관 기능 보호 [zh_CN] | HP %d · 保护王冠功能 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/<br>숙련 보상은 문패·기록 카드 같은 꾸미기와 이야기뿐이며, 공격력·체력 같은 전투 수치는 오르지 않습니다. [zh_CN] | <br>熟练奖励仅包含门牌、记录卡等装饰与故事，不会提升攻击力、HP等战斗属性。 | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/• %d회차 · %s<br>  %s %s [zh_CN] | • 第%d周目 · %s<br>  %s %s | 사용자 판단 |
| spacing_review / punctuation_review | data/localization/ui_zh_cn.json:/messages/• ???<br>  잠김 · %s [zh_CN] | • ???<br>  未解锁 · %s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/관리 화면으로 · ESC [zh_CN] | 返回管理界面 · ESC | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/강화 후 최대 HP %d → %d [zh_CN] | 强化后最大HP %d → %d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/유형 기본 HP %d · Lv.2 %d [zh_CN] | 类型基础HP %d · 2级 %d | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/방어 통계 %d전 %d승 · 평균 잔여 HP %.0f%% [zh_CN] | 防御统计：%d战%d胜 · 平均剩余HP %.0f%% | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/HP %d ~1 %d · Lv.%d · 다음 습격 %s [zh_CN] | HP %d / %d · %d级 · 下次袭击 %s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/골딘과 바티가 시설 1개를 강화하라고 권합니다. 선택한 시설은 Lv.2가 되어 체력과 배치 한도가 오릅니다. [zh_CN] | 戈尔丁和巴蒂建议强化1座设施。选定的设施将升至2级，提高HP和部署上限。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/성장 예고: 푸딩, 고브, 핀의 다음 역할을 확인했다. (growth_preview) [zh_CN] | 成长预告：已确认布丁、戈布、皮恩的下一阶段职责。(growth_preview) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/신규 적 확인: 왕국 조사관은 왕좌를 목표로 움직이며 탐험가보다 오래 버틴다. (investigator_class) [zh_CN] | 新敌人确认：王国调查官以王座为目标移动，比探险者更耐打。(investigator_class) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/1장 클리어: 마왕성의 이름이 길드 게시판에 올랐다. (chapter_one_clear) [zh_CN] | 第1章通关：魔王城的名字登上了公会公告板。(chapter_one_clear) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/2장 시작: 왕국은 마왕성을 공식 위협 후보로 기록했다. (chapter_two_started) [zh_CN] | 第2章开始：王国将魔王城列为正式威胁候选。(chapter_two_started) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/진화 계획표의 첫 플레이어블 범위다. 2장에서는 승급 1명을 기대하고, 적은 HP만 올리지 않고 조사관~1도둑~1수련생 용사를 섞어 역할 대응을 확인한다. [zh_CN] | 进化计划表中首个可游玩的范围。第2章预期有1名晋升魔物；不单纯提高敌人HP，而是混合调查官、盗贼和见习勇者，检验职责应对。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/첫 승급 해금: 몬스터 승급은 1단계 역할 강화로 시작한다. (first_promotion) [zh_CN] | 首次晋升解锁：魔物晋升从第1阶段的职责强化开始。(first_promotion) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/신규 적 확인: 왕국 방패병은 느리고 단단한 전열 카운터다. (shieldbearer_class) [zh_CN] | 新敌人确认：王国盾兵是缓慢而结实的前线克制单位。(shieldbearer_class) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/승급 기록: 두 번째 승급은 DAY23 계획까지 보류하고, 2장 초반은 승급 1명 기준으로 조정한다. (second_promotion_deferred) [zh_CN] | 晋升记录：第二次晋升按计划暂缓至第23天，第2章前期以1名晋升魔物为基准调整。(second_promotion_deferred) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/Stage 02 준비: 심사 필요 보유 자원을 지켰다. DAY 15 셀렌 점검을 통과하면 성 외형이 실제로 전환된다. (stage_two_transition_armed) [zh_CN] | 第02阶段准备：已守住所需持有资源。通过第15天瑟伦检查后，城堡外观将实际切换。(stage_two_transition_armed) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/운영 기준: DAY14는 두 번째 승급 없이 첫 승급 1명과 시설 배치로 비용을 지키는 날이다. (stage_two_review_day) [zh_CN] | 经营基准：第14天不开放第二次晋升，依靠首位晋升魔物与设施部署守住资金。(stage_two_review_day) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/2장 보스 격퇴: 성기사 견습 셀렌의 Stage 02 점검을 통과했다. (selen_boss_clear) [zh_CN] | 击退第2章首领：通过见习圣骑士瑟伦的第02阶段检查。(selen_boss_clear) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/성 진화 승인: 신생 마굴이 소마왕성으로 확장되며 모든 기본 방의 외형이 교체된다. (stage_two_visual_enabled) [zh_CN] | 城堡进化获批：新生魔窟扩展为小魔王城，所有基础房间的外观均会更换。(stage_two_visual_enabled) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/3장 시작: 보급로 원정 선택이 실제 방어 구성에 반영됐다. (chapter_three_supply_route) [zh_CN] | 第3章开始：补给线远征选择已影响实际防御战配置。(chapter_three_supply_route) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/소마왕성 가동: Stage 02 방 외형과 보급로 작전이 함께 적용됐다. (stage_two_visual_active) [zh_CN] | 小魔王城运转：第02阶段房间外观与补给线作战均已生效。(stage_two_visual_active) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/DAY 06에서 배운 보물 방 방어가 DAY 17에도 이어지는지 확인한다. 적 체력 상승 대신 두 번의 침투 시점과 보안 평가로 긴장과 재도전 가치를 만든다. [zh_CN] | 确认第06天学到的宝库防守是否延续至第17天。以两次渗透时机和安保评级营造紧张感与重玩价值，而非提升敌人HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/니아의 재평가 완료: 실제 침투와 약탈 기록으로 등급을 판정했다. (day17_security_review_complete) [zh_CN] | 妮娅复评完成：根据实际渗透与掠夺记录判定评级。(day17_security_review_complete) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력이나 공격력 상승 대신 도둑 압박과 방패병 압박 중 하나를 플레이어가 선택한다. 고블린 추격 조합과 슬라임 전열 조합이 서로 다른 답을 갖게 한다. [zh_CN] | 让玩家在盗贼压力与盾兵压力中选择，而非提高HP或攻击力。哥布林追击组合与史莱姆前线组合应有不同应对方式。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/봉쇄선 돌파: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 왕국 보급 추적을 끊었다. (day18_blockade_broken) [zh_CN] | 突破封锁线：按所选敌人的职责调整防守组合，切断了王国的补给追踪。(day18_blockade_broken) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/가짜 장부 후속전: 역추적 조사관과 명령서 회수대를 모두 격퇴했다. (day19_manifest_aftermath) [zh_CN] | 假账本后续战：已击退反向追踪的调查官与命令回收队。(day19_manifest_aftermath) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/갱도 봉쇄 후속전: 정문 방패대와 명령서 회수대를 모두 격퇴했다. (day19_tunnel_aftermath) [zh_CN] | 封锁矿道后续战：已击退正门盾兵队与命令回收队。(day19_tunnel_aftermath) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/봉쇄 명령서 수호: 전날 작전의 후속대를 막고 왕국의 추적 경로를 끊었다. (day19_recovery_team_defeated) [zh_CN] | 守护封锁命令：拦住前一天作战引来的后续部队，切断了王国的追踪路线。(day19_recovery_team_defeated) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/왕국 공병 격퇴: 시설 교란 부대를 막고 방어 기능을 복구했다. (day20_engineers_repulsed) [zh_CN] | 击退王国工兵：拦住设施干扰部队，恢复了防御功能。(day20_engineers_repulsed) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/보급 지휘 격파: 로만의 회복·방호 명령을 끊고 장기전 계획을 무너뜨렸다. (day20_roman_supply_broken) [zh_CN] | 击破补给指挥：切断罗曼的治疗与防护命令，瓦解了持久战计划。(day20_roman_supply_broken) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/3장 클리어: 왕국은 마왕성을 전투 요새로 재분류했다. (chapter_three_clear) [zh_CN] | 第3章通关：王国将魔王城重新归类为战斗要塞。(chapter_three_clear) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/대격변: 성역 확장과 시설 진화로 Stage 03 요새가 각성했다. (day20_castle_upheaval) [zh_CN] | 大变革：城堡领地扩展、设施进化，第03阶段要塞觉醒。(day20_castle_upheaval) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/셀렌의 현장 지휘 저지: 공병 실패를 보완한 왕국 선발대의 진군 체계를 끊었다. (day21_selen_rally_stopped) [zh_CN] | 阻止瑟伦现场指挥：切断了王国先遣队为弥补工兵失败而建立的进军体系。(day21_selen_rally_stopped) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/감시탑 정보전 승리: 왕국 정찰대가 마왕성의 교대 시간을 기록하지 못했다. (day22_watchtower_intel_secured) [zh_CN] | 监视塔情报战胜利：阻止王国侦察队记录魔王城的换岗时间。(day22_watchtower_intel_secured) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/성장 보고: 두 번째 승급 심사에 필요한 전투 기록이 준비됐다. (day23_second_promotion_preview) [zh_CN] | 成长报告：第二次晋升审查所需的战斗记录已备齐。(day23_second_promotion_preview) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/두 번째 승급 운용 개시: 승급 몬스터를 총 2명까지 배치할 수 있게 됐다. (day23_second_promotion_unlocked) [zh_CN] | 第二次晋升运用开始：现在总共可部署2名晋升魔物。(day23_second_promotion_unlocked) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/역할 조합 검증: 왕좌·시설·보물실의 세 갈래 압박을 막았다. (day23_growth_pair_proven) [zh_CN] | 职责组合验证：挡住了王座、设施与宝库的三路压力。(day23_growth_pair_proven) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/레온의 전초 지도 무효화: 기록된 짧은 경로를 방어 배치로 막아냈다. (day24_leon_route_countered) [zh_CN] | 化解里昂的前哨地图：以防御部署挡住了记录中的短路线。(day24_leon_route_countered) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/라이벌전 예고: 레온의 정식 재도전이 DAY 25로 확정됐다. (day25_leon_rematch_ready) [zh_CN] | 宿敌战预告：里昂的正式再次挑战定于第25天。(day25_leon_rematch_ready) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/DAY 03과 같은 레온 자산을 사용하되 실제 hero_dash와 brave_shout 기술, 완전한 이동·공격·스킬 애니메이션으로 성장한 재전을 만든다. [zh_CN] | 使用与第03天相同的里昂素材，但通过实际生效的hero_dash、brave_shout技能及完整移动、攻击、技能动画，展现成长后的再战。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/hero_dash와 brave_shout를 실제 사용하는 레온 2차전 보스 [zh_CN] | 实际使用hero_dash与brave_shout的里昂第2战首领 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/레온의 두 번째 도전 격퇴: 돌진과 용기의 외침을 갖춘 라이벌을 정면으로 이겼다. (day25_leon_rematch_won) [zh_CN] | 击退里昂的第二次挑战：正面战胜了掌握突进与勇气呐喊的宿敌。(day25_leon_rematch_won) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/레온: 다음에는 견습이라는 말 없이 돌아오겠습니다. 당신도 그때까지 이 성을 지켜주세요. (leon_mutual_recognition) [zh_CN] | 里昂：下次回来，我不会再带着“见习”二字。在那之前，也请你守住这座城。(leon_mutual_recognition) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/4장 클리어: 왕국은 마왕성을 공식 위협으로 다룰 준비에 들어갔다. (chapter_four_clear) [zh_CN] | 第4章通关：王国开始准备将魔王城视为正式威胁。(chapter_four_clear) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/정식 대응 격퇴: 왕국의 첫 공식 마왕성 심사대를 물리쳤다. (day26_official_response_repulsed) [zh_CN] | 击退正式行动：击败王国首支正式魔王城审查队。(day26_official_response_repulsed) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/최종장 개방: 성채 심장 가동 심사가 DAY 27로 확정됐다. (final_chapter_unlocked) [zh_CN] | 最终章开放：城堡之心启动审查定于第27天。(final_chapter_unlocked) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/DAY 20에서 배운 시설 방어를 최종 성 진화 조건으로 되돌린다. 단순 체력 상승보다 두 공병의 서로 다른 시설 목표와 후반 조사관 압박이 핵심이다. [zh_CN] | 将第20天学到的设施防守重新用作最终城堡进化条件。重点是两名工兵各自不同的设施目标与后期调查官压力，而非单纯提高HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/성채 심장 방어 성공: 왕국 공병대의 최종 시설 교란을 막았다. (day27_citadel_heart_secured) [zh_CN] | 城堡之心防御成功：阻止王国工兵队最后的设施干扰。(day27_citadel_heart_secured) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/최종 강화 준비 완료: Stage 04 대마왕성 전환 조건을 충족했다. (final_upgrade_ready) [zh_CN] | 最终强化准备完成：已满足第04阶段大魔王城的切换条件。(final_upgrade_ready) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/대격변: 구역 확장과 기존·보조 건물의 최종 진화가 시작된다. (day27_castle_upheaval) [zh_CN] | 大变革：区域扩展与现有、辅助建筑的最终进化开始。(day27_castle_upheaval) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/최종 공성 정찰 격퇴: Stage 04의 열한 구역과 네 시설 역할을 지켜냈다. (day28_citadel_facilities_proven) [zh_CN] | 击退最终攻城侦察队：守住第04阶段十一处区域与四种设施职责。(day28_citadel_facilities_proven) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/마지막 원정 확정: 선택한 작전 효과가 DAY 30 최종 공성전에 예약됐다. (day28_final_expedition_locked) [zh_CN] | 最后远征确认：所选作战的效果已安排在第30天最终攻城战生效。(day28_final_expedition_locked) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/최종 준비 확정: Stage 04 열한 구역의 배치·시설·지침을 DAY 30 상태로 고정했다. (day29_final_preparation_confirmed) [zh_CN] | 最终准备确认：已将第04阶段十一处区域的部署、设施与指令锁定为第30天状态。(day29_final_preparation_confirmed) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/결전 전야 완료: 마왕성의 모두가 각자의 자리와 지난 약속을 확인했다. (day29_finale_eve_complete) [zh_CN] | 决战前夜完成：魔王城的每个人都确认了自己的位置与过去的约定。(day29_finale_eve_complete) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/최종 공성 방어 성공: 왕국 선발대와 지휘·공병대를 넘어 정식 용사 레온을 격퇴했다. (day30_final_siege_won) [zh_CN] | 最终攻城防御成功：突破王国先遣队、指挥与工兵队，击退正式勇者里昂。(day30_final_siege_won) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/메인 스토리 클리어: 진짜 마왕과 진짜 용사가 서로의 이름과 성장을 인정했다. (campaign_main_story_cleared) [zh_CN] | 主线故事通关：真正的魔王与真正的勇者，认可了彼此的名字与成长。(campaign_main_story_cleared) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/DAY 30 승리 시 마왕성 체력을 최대치로 유지합니다. [zh_CN] | 在第30天获胜时，魔王城HP保持满值。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/즉시 식량 +10 · 매일 식량 +4 · 최대 체력 +5% [zh_CN] | 立即粮食+10 · 每日粮食+4 · 最大HP+5% | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/모든 몬스터 유대 +5 · 최대 체력 +8% [zh_CN] | 所有魔物羁绊+5 · 最大HP+8% | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/마왕성 최대 체력 +100 · 몬스터 최대 체력 +5% [zh_CN] | 魔王城最大HP+100 · 魔物最大HP+5% | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/1차 승급 기준선. HP +18%, 방어 +10%, 공격 +1로 DAY12 전열 압박만 완화한다. [zh_CN] | 第1次晋升基准：HP+18%、防御+10%、攻击+1，仅缓解第12天前线压力。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/유대 25가 필요한 동료 구조 분기. 순수 체력 대신 공격과 방어막 균형을 얻는다. [zh_CN] | 需要羁绊25的伙伴救援分支。以攻击与护盾的平衡取代单纯堆叠HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/NEW_GAME_SELECTED 이벤트 발생 [zh_CN] | 触发NEW_GAME_SELECTED事件 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/마왕명 저장, OP_FLAG_NAME_CONFIRMED true [zh_CN] | 保存魔王名，OP_FLAG_NAME_CONFIRMED设为true | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/왕좌의 방 HP 개념 노출, DAY 01 관리 화면 해금 [zh_CN] | 介绍王座室HP概念，解锁第01天管理界面 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/레온 50% HP 대사 확인 [zh_CN] | 确认里昂HP 50%时的对话 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/DAY 04 원정 예고 뒤 RAID_DAY_04 또는 관리 화면으로 진입한다. [zh_CN] | 第04天远征预告后，进入RAID_DAY_04或管理界面。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/왕좌 HP [zh_CN] | 王座HP | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/MVP 몬스터 [zh_CN] | MVP魔物 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/최종 방어 목표. HP 0이면 패배 [zh_CN] | 最终防御目标。HP为0时败北 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/왕좌의 방 HP가 0이 되면 패배합니다. 마왕의 체면보다 먼저 지켜야 합니다. [zh_CN] | 王座室HP降为0时会败北。保护它，比保护魔王的面子更重要。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/고블린의 기본 AI는 도둑을 먼저 쫓습니다. 이 자동 추격은 명령이 없을 때의 기준 행동이며, 집중 명령을 쓰면 선택한 적이 더 높은 우선순위가 됩니다. [zh_CN] | 哥布林的默认AI优先追击盗贼。这是没有命令时的基础行为；使用集火命令后，选定敌人的优先级会更高。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/보스는 체력 구간마다 대사가 발생하고 행동이 바뀔 수 있습니다. [zh_CN] | 首领在不同HP阶段会触发对话，行为也可能改变。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/중요 안내입니다. 왕좌의 방 HP가 0이 되면 패배합니다. 체면도 함께 손상됩니다. [zh_CN] | 重要提示。王座室HP降为0时会败北，您的面子也会一起受损。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/왕좌의 방 HP가 0이 되었습니다. 마왕성은 첫날부터 부동산 분쟁 상태입니다. [zh_CN] | 王座房间的 HP 已降为 0。魔王城第一天就陷入了房产纠纷。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/보스 체력 75%. 아직 방어선이 유지되고 있습니다. [zh_CN] | 首领 HP 75%。防线仍在维持。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/정찰 결과: 조사관을 우회시키고 적의 도착을 늦춰 보급로 지도를 확보했다. (day16_recon_result) [zh_CN] | 侦察结果：引开调查官，延缓敌人抵达，取得了补给路线地图。(day16_recon_result) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/급습 결과: 큰 전리품을 확보하고 추격 도둑까지 막아 보급로에 마왕성 깃발을 남겼다. (day16_ambush_result) [zh_CN] | 突袭结果：取得丰厚战利品，拦下追击盗贼，在补给路线上留下魔王城旗帜。(day16_ambush_result) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/가짜 장부 결과: 조사관을 빈 창고로 보내고 두 차례 도둑 침투를 추격해 막았다. (day18_manifest_result) [zh_CN] | 假账本结果：把调查官引向空仓库，并追击阻止了两次盗贼潜入。(day18_manifest_result) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/갱도 봉쇄 결과: 도둑 침투를 줄이고 증원된 방패병 전열을 정면에서 무너뜨렸다. (day18_tunnel_result) [zh_CN] | 矿道封锁结果：减少盗贼潜入，并从正面击溃增援后的盾兵阵线。(day18_tunnel_result) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/공성로 정찰 결과: 조사관 하나를 우회시키고 최종 공성대의 모든 단계 도착을 늦췄다. (day28_siege_route_recon_result) [zh_CN] | 攻城路线侦察结果：引开一名调查官，延缓最终攻城部队各阶段的抵达时间。(day28_siege_route_recon_result) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/공병 보급 교란 결과: 최종 공성의 시설 교란 인원을 한 명 줄이고 대담한 원정 보상을 확보했다. (day28_engineer_supply_disruption_result) [zh_CN] | 工兵补给扰乱结果：减少最终攻城战的一名设施破坏者，并取得大胆远征的奖励。(day28_engineer_supply_disruption_result) | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/배치 방·인접 방 DEF +1 [zh_CN] | 部署房间·相邻房间 DEF +1 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/왕좌 최대 HP -10% [zh_CN] | 王座最大 HP -10% | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/심장실 최대 HP -15% [zh_CN] | 心脏室最大 HP -15% | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/J 키 또는 HUD 버튼으로 발동 [zh_CN] | 按 J 或 HUD 按钮发动 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/전초기지 HP 증가 [zh_CN] | 前哨站 HP 增加 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/최대 HP -8% · 포획~1봉인 지속시간 +15% [zh_CN] | 最大 HP -8% · 捕获/封印持续时间 +15% | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/매우 낮은 체력 [zh_CN] | HP 极低 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/다음 본성 첫 웨이브 threat -8% [zh_CN] | 主城下次首波 threat -8% | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/HP 35% 이하 아군을 안전 방향으로 당기고 최대 HP 10% 보호막을 부여합니다. [zh_CN] | 将 HP 不高于 35% 的伙伴拉向安全方向，赋予最大 HP 10% 的护盾。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/가장 강한 임시 버프 하나를 제거하는 대신 대상 HP를 15% 회복합니다. [zh_CN] | 移除最强的一项临时增益，代价是为目标恢复 15% HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/쓰러진 포자 인형 하나를 최대 HP 30%로 한 번 재생성합니다. [zh_CN] | 使一只倒下的孢子人偶以最大 HP 的 30% 重生，仅一次。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/1층에서 같은 방 또는 닿을 수 있는 가까운 손상 시설 중 HP 비율이 가장 낮은 시설을 최대 HP 30% 수리하고, 8초 동안 받는 피해를 30% 줄입니다. [zh_CN] | 在同一房间或附近可达的一楼受损设施中，选择 HP 比例最低的设施，最多修复其最大 HP 的 30%，并在 8 秒内使其受到的伤害减少 30%。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/가장 다친 아군의 체력을 46 회복합니다. [zh_CN] | 为伤势最重的伙伴恢复 46 HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/같은 방 아군을 24 회복하고 둔화를 해제합니다. [zh_CN] | 为同房伙伴恢复 24 HP，并解除减速。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/같은 방 아군의 체력을 18 회복합니다. [zh_CN] | 为同房伙伴恢复 18 HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/HP 비율이 가장 낮은 아군을 안전 셀로 이동시키고 보호막 20을 부여합니다. [zh_CN] | 将 HP 比例最低的伙伴移到安全格子，赋予 20 护盾。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/전방 최대 110px를 돌진해 처음 부딪힌 적에게 피해를 주고, 일반 적은 방어력 -2(5초), 보스는 -1(4초)를 적용합니다. 감소는 중첩되지 않고 시간만 갱신됩니다. [zh_CN] | 向前冲锋最多 110px，对第一个撞到的敌人造成伤害。普通敌人防御 -2（5 秒），首领防御 -1（4 秒）。减益不叠加，仅刷新持续时间。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/왕좌 HP 35를 소모해 선택한 방을 5초 동안 포식합니다. 적에게 초당 피해 6과 이동 속도 감소를 적용합니다. [zh_CN] | 消耗王座 35 HP，吞噬所选房间 5 秒。对敌人每秒造成 6 伤害，并降低其移动速度。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/남은 예산을 보호막으로 전환하고 주변 길드 병력의 체력을 12 회복합니다. 예산이 0이어도 보호막 18을 얻습니다. [zh_CN] | 将剩余预算转为护盾，并为周围公会兵力恢复 12 HP。即使预算为 0，也能获得 18 护盾。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력이 낮은 아군 쪽으로 이동해 적의 추격을 받아 냅니다. [zh_CN] | 移向低 HP 伙伴，挡下敌人的追击。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/체력이 가장 낮은 적을 노려 수적 우위를 빠르게 만듭니다. [zh_CN] | 瞄准 HP 最低的敌人，迅速取得数量优势。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/시설 수리 +18 ~1 보호막 +10 ~1 돌진 거리 -25px [zh_CN] | 设施修理 +18 / 护盾 +10 / 冲锋距离 -25px | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/아군의 체력을 회복하고 이동 방해를 정화하는 온화한 포자술사입니다. [zh_CN] | 温和的孢子术师，为伙伴恢复 HP，并净化移动妨碍。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/가장 다친 왕국군을 최대 체력의 22%만큼 회복하고 둔화를 정화합니다. [zh_CN] | 为伤势最重的王国士兵恢复最大 HP 的 22%，并净化减速。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/강화 시설의 체력·배치 한도 상승을 전투 전에 비교 표시 [zh_CN] | 战斗前对比显示强化设施的 HP 与部署上限提升 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/연결 방어 구역의 아군을 초당 8 회복합니다. [zh_CN] | 为连接防御区域的伙伴每秒恢复 8 HP。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/mask 00~015揶쎛 ??쇱젫 獄쎻뫚堉?퉪?癰궰?類ㅼ뵠 ?袁⑤빒 揶쏆늿? ?袁⑸뻻 ???筌왖??獄쏆꼶???뺣뼄. [zh_CN] | mask 00~15 重复使用同一张临时图像，并非实际的方向变体。 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/문턱·연결 통로 제어와 저체력 아군 구조 [zh_CN] | 控制门槛·连接通道，救援低HP伙伴 | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/messages/1층의 유효 아군 전체를 정화하고 5초 동안 초당 HP 3 재생하며 가장 낮은 체력비 아군의 전투 불능을 HP 1로 한 번 막습니다. 종료 후 모리 회복량은 6초 동안 15% 감소합니다. [zh_CN] | 净化一层所有有效友军，持续5秒每秒恢复3 HP，并以1 HP阻止体力比例最低的友军失去战斗能力一次。结束后茉莉治疗量在6秒内降低15%。 | 사용자 판단 |
| spacing_review | data/localization/ui_zh_cn.json:/messages/• %d회차 · %s %s<br>  지역 %s · 전초 %s~1%s · 구역 %s<br>  대표 %s · 관계 %s<br>  왕관 %s · 인장 %d · 표 %d · 독립 %d<br>  DAY30 %.1f초 · 본성 생존 %d~1확장 생존 %d · 구역 피해 %s [zh_CN] | • 第%d周目 · %s %s<br>  地区%s · 前哨站%s/%s · 区域%s<br>  代表%s · 关系%s<br>  王冠%s · 印章%d · 票数%d · 独立度%d<br>  第30天 %.1f秒 · 本城存活%d/扩展区存活%d · 区域伤害%s | 사용자 판단 |
| latin_review | data/localization/ui_zh_cn.json:/supplemental_messages/회복실 · 실제 회복 %d HP [zh_CN] | 恢复室 · 实际恢复 %d HP | 사용자 판단 |
| spacing_review | data/localization/v122_stage10_ui.json:/locales/en/settings.preview.current_guidance [en] | Current guidance  {{level}} | 사용자 판단 |
| spacing_review | data/localization/v122_stage10_ui.json:/locales/en/settings.preview.current_text_size [en] | Current text size  {{percent}}% | 사용자 판단 |
| spacing_review | data/localization/v122_stage10_ui.json:/locales/en/settings.preview.current_layout [en] | Current layout  {{layout}} | 사용자 판단 |
| spacing_review | data/localization/v122_stage10_ui.json:/locales/en/settings.preview.current_language [en] | Current language  {{language}} | 사용자 판단 |
| latin_review | data/localization/v122_stage10_ui.json:/locales/zh_CN/settings.display.window_mode_help [zh_CN] | 按 Alt+Enter 切换模式。点击应用后，下次启动仍会保留此设置。 | 사용자 판단 |
| latin_review | data/localization/v122_stage10_ui.json:/locales/zh_CN/settings.display.layout_help_auto [zh_CN] | 窗口宽度小于 1440px 时自动使用紧凑布局。 | 사용자 판단 |
| spacing_review | data/localization/v122_stage10_ui.json:/locales/zh_CN/settings.preview.current_guidance [zh_CN] | 当前引导级别  {{level}} | 사용자 판단 |
| spacing_review | data/localization/v122_stage10_ui.json:/locales/zh_CN/settings.preview.current_text_size [zh_CN] | 当前字号  {{percent}}% | 사용자 판단 |
| spacing_review | data/localization/v122_stage10_ui.json:/locales/zh_CN/settings.preview.current_layout [zh_CN] | 当前布局  {{layout}} | 사용자 판단 |
| spacing_review | data/localization/v122_stage10_ui.json:/locales/zh_CN/settings.preview.current_language [zh_CN] | 当前语言  {{language}} | 사용자 판단 |
| latin_review | data/localization/v122_stage10_ui.json:/locales/zh_CN/tutorial.step.TUT_130_GOBLIN_CONTROL [zh_CN] | 哥布林的默认 AI 会优先追击盗贼。这是没有命令时的默认行为；使用集火命令后，所选敌人的优先级会更高。 | 사용자 판단 |
| latin_review | data/localization/v122_stage10_ui.json:/locales/zh_CN/tutorial.heading.TUT_130_GOBLIN_CONTROL [zh_CN] | 哥布林 AI 的默认行为 | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.required_fixed_facility_missing_during_expansion [en] | Required fixed facility missing during expansion | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.drag_pan_wheel_zoom_shift_wheel_horizontal_ctrl_wheel_vertical_f_full_ [en] | Drag: pan · Wheel: zoom · Shift+wheel: horizontal · Ctrl+wheel: vertical · F: full · 2: default \| Tile %d×%d | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.drag_cards_to_glowing_posts_drop_to_swap_drag_out_to_remove [en] | Drag cards to glowing posts · Drop to swap · Drag out to remove | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.auto_deploy_suggested_roles_within_food_income [en] | Auto-deploy · Suggested roles, within food income | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.food_income_d_day_reserves_cost_0_income_upkeep_storage [en] | Food income %d/day · Reserves cost 0 · Income → upkeep → storage | 사용자 판단 |
| spacing_review | data/localization/v130r_map_ui.json:/locales/en/map.hp_d_atk_d_def_d [en] | HP %d   ATK %d   DEF %d | 사용자 판단 |
| capitalization_review | data/localization/v130r_map_ui.json:/locales/en/map.building_s_area_of_effect [en] | building's area of effect | 사용자 판단 |
| capitalization_review | data/localization/v130r_map_ui.json:/locales/en/map.inside_the_room [en] | inside the room | 사용자 판단 |
| capitalization_review | data/localization/v130r_map_ui.json:/locales/en/map.within_the_building_s_area_of_effect [en] | within the building's area of effect | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.specialization_unlocks_day_2_permanent_choice [en] | Specialization · Unlocks Day 2 · Permanent choice | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.main_route_from_gate_to_throne_or_vault_blocked [en] | Main route from gate to throne or vault blocked | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.wheel_zoom_drag_pan_f_full_2_start_esc_cancel [en] | Wheel: zoom · Drag: pan · F: full · 2: start · Esc: cancel | 사용자 판단 |
| spacing_review | data/localization/v130r_map_ui.json:/locales/en/map.defender_capacity [en] | Defender capacity   | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.slows_enemies_and_boosts_allied_damage_in_range [en] | Slows enemies and boosts allied damage in range | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.clear_the_required_front_or_earn_its_ending_reward [en] | Clear the required front or earn its ending reward | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.hungry_atk_20_ncannot_heal_at_recovery_nests [en] | Hungry · ATK −20%<br>Cannot heal at Recovery Nests | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.direct_control_right_click_a_road_to_move_click_again_for_auto_defense [en] | Direct control · Right-click a road to move; click again for auto-defense | 사용자 판단 |
| spacing_review | data/localization/v130r_map_ui.json:/locales/en/map.d_1fs [en] | ×%d  %.1fs | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.food_d_income_d_upkeep_d_d_storage_d [en] | Food %d + income %d − upkeep %d = %d<br>→ Storage limit %d · stored %d | 사용자 판단 |
| sentence_end_review | data/localization/v130r_map_ui.json:/locales/en/map.unpaid_d_hungry_next_battle_atk_20_no_recovery_nest_healing [en] | Unpaid %d · Hungry: next battle ATK −20%% / no Recovery Nest healing | 사용자 판단 |
| capitalization_review | data/localization/v130r_map_ui.json:/locales/en/map.current_room [en] | current room | 사용자 판단 |
| latin_review | data/localization/v130r_map_ui.json:/locales/zh_CN/map.drag_pan_wheel_zoom_shift_wheel_horizontal_ctrl_wheel_vertical_f_full_ [zh_CN] | 拖动：平移 · 滚轮：缩放 · Shift+滚轮：水平 · Ctrl+滚轮：垂直 · F：全图 · 2：默认 \| 格子%d×%d | 사용자 판단 |
| spacing_review | data/localization/v130r_map_ui.json:/locales/zh_CN/map.hp_d_atk_d_def_d [zh_CN] | 生命%d   攻击%d   防御%d | 사용자 판단 |
| latin_review | data/localization/v130r_map_ui.json:/locales/zh_CN/map.wheel_zoom_drag_pan_f_full_2_start_esc_cancel [zh_CN] | 滚轮：缩放 · 拖动：平移 · F：全图 · 2：初始 · Esc：取消 | 사용자 판단 |
| spacing_review | data/localization/v130r_map_ui.json:/locales/zh_CN/map.defender_capacity [zh_CN] | 守军容量   | 사용자 판단 |
| spacing_review | data/localization/v130r_map_ui.json:/locales/zh_CN/map.d_1fs [zh_CN] | ×%d  %.1f秒 | 사용자 판단 |
| sentence_end_review | data/v130r/localization_en.json:/messages/1차 방어선 · 다리 옆 물가 칸 [en] | First defense line · waterside spot beside a bridge | 사용자 판단 |
| sentence_end_review | data/v130r/localization_en.json:/messages/원거리 불꽃·은신 탐지·성기사 대응 [en] | Ranged fire, stealth detection and holy-knight counter | 사용자 판단 |
| sentence_end_review | data/v130r/localization_en.json:/messages/방어선 사이 기동·공병 대응 [en] | Mobility between defense lines and engineer counter | 사용자 판단 |
| article_review | data/v130r/localization_en.json:/messages/[마왕\|당황]: 마왕성에 노조가 생겼다고? [en] | [Demon Lord\|Flustered]: My castle has a union now? | 사용자 판단 |
| latin_review | data/v130r/localization_zh_cn.json:/messages/기존 계약 시스템에 합류 조건이 이미 있으면 그쪽 우선, 없으면 이 DAY로. [zh_CN] | 已有契约系统加入条件时优先沿用；没有则按此DAY加入。 | 사용자 판단 |
| sentence_end_review | data/v130r/start_flow.json:/en/name_rules [en] | 1–12 characters · No < > : { } [ ] / \ \| " * ? or control characters | 사용자 판단 |
| spacing_review | data/v130r/start_flow.json:/en/name_keys [en] | Enter · Confirm name     Tab · Next field | 사용자 판단 |
| article_review | data/v130r/start_flow.json:/en/prologue/3 [en] | An F-rank Demon Lord, freshly licensed, had made a home there. | 사용자 판단 |
| punctuation_review | data/v130r/start_flow.json:/zh_CN/name_rules [zh_CN] | 1～12个字符 · 禁用 < > : { } [ ] / \ \| " * ? 及控制字符 | 사용자 판단 |
| latin_review | data/v130r/start_flow.json:/zh_CN/name_confirm [zh_CN] | {name}魔王大人，登记完毕。王国要颤抖的名字又多了一个。 | 사용자 판단 |
| latin_review | data/v130r/start_flow.json:/zh_CN/commands [zh_CN] | 战斗已暂停。共有集合！、攻击！、坚守！、撤退！四种命令。目标：按下后在地图选择道路或敌人；即时：立即生效。命令持续6秒。点击空白处、取消、ESC或返回键可取消目标选择。确认后继续战斗。 | 사용자 판단 |
| article_review | data/v130r/story/localization_story_en.json:/documents/join_scenes.json/scenes/16/cues/2/text [en] | My castle has a union now? | 사용자 판단 |
| agreement_review | data/v130r/story/localization_story_en.json:/documents/join_scenes.json/scenes/16/cues/4/text [en] | Which of you is the representative? | 사용자 판단 |
| agreement_review | data/v130r/story/localization_story_en.json:/documents/join_scenes.json/scenes/16/cues/4/line [en] | [Bati\|Dry]: Which of you is the representative? | 사용자 판단 |
| capitalization_review | data/v130r/story/localization_story_en.json:/documents/bond_scenes.json/scenes/0/context [en] | memory_recollection | 사용자 판단 |
| agreement_review | data/v130r/story/localization_story_en.json:/documents/bond_scenes.json/scenes/62/cues/1/line [en] | [Koko\|Checking]: Home isn't one place. Every path back to you is home. | 사용자 판단 |
| capitalization_review | data/v130r/story/localization_story_en.json:/documents/duo_scenes.json/scenes/0/implementation_status [en] | runtime_connected | 사용자 판단 |
| latin_review | data/v130r/story/localization_story_zh_cn.json:/documents/bond_scenes.json/scenes/0/context [zh_CN] | memory_recollection | 사용자 판단 |
| latin_review | data/v130r/story/localization_story_zh_cn.json:/documents/duo_scenes.json/scenes/0/implementation_status [zh_CN] | runtime_connected | 사용자 판단 |
| sentence_end_review | scripts/combat/CouncilObjectiveRuntime.gd:line:46 [en] | Crown Chamber disabled · crown powers suppressed this battle | 사용자 판단 |
| sentence_end_review | scripts/game/ManagementSceneController.gd:line:150 [en] | Card → room or drag to deploy / Capacity shown on map | 사용자 판단 |
| latin_review | scripts/game/ManagementSceneController.gd:line:171 [zh_CN] | 取消选择 · ESC | 사용자 판단 |
| sentence_end_review | scripts/map_builder/PlotDecorationSession.gd:line:120 [en] | %s<br>Appraisal %d = growth %d + decor %d (max 10)<br>No combat effects · Land uses existing evolution gates | 사용자 판단 |
| sentence_end_review | scripts/map_builder/PlotDecorationSession.gd:line:142 [en] | %s · Dread +%d<br>Click or tap empty land to place / ESC cancels<br>No combat effects | 사용자 판단 |
| latin_review | scripts/map_builder/PlotDecorationSession.gd:line:142 [zh_CN] | %s · 威慑 +%d<br>点击或触摸空地放置 / ESC取消<br>不影响战斗 | 사용자 판단 |
| sentence_end_review | scripts/map_builder/PlotPlacementSession.gd:line:113 [en] | Check spacing, plot bounds and entrance–throne road | 사용자 판단 |
| sentence_end_review | scripts/story/StoryDialoguePresenter.gd:line:520 [en] | Auto · currently %s<br>Click to toggle · stops at the final line | 사용자 판단 |
| sentence_end_review | scripts/story/StoryDialoguePresenter.gd:line:526 [en] | Auto · currently Off · unavailable<br>Available for long opening/management/precombat/victory groups | 사용자 판단 |
| latin_review | scripts/systems/monsters/GrowthSupportFeedbackRuntime.gd:line:30 [zh_CN] | 实际治疗HP %d | 사용자 판단 |
| latin_review | scripts/systems/monsters/GrowthSupportFeedbackRuntime.gd:line:30 [zh_CN] | 代受HP伤害%d | 사용자 판단 |
| capitalization_review | scripts/systems/monsters/GrowthSupportFeedbackRuntime.gd:line:39 [en] | protect wounded allies | 사용자 판단 |
| capitalization_review | scripts/systems/monsters/GrowthSupportFeedbackRuntime.gd:line:39 [en] | hold the entry line | 사용자 판단 |
| capitalization_review | scripts/systems/monsters/GrowthSupportFeedbackRuntime.gd:line:60 [en] | met | 사용자 판단 |
| capitalization_review | scripts/systems/monsters/GrowthSupportFeedbackRuntime.gd:line:60 [en] | not met | 사용자 판단 |
| capitalization_review | scripts/ui/HUDController.gd:line:829 [en] | unavailable | 사용자 판단 |
| latin_review | scripts/ui/ManagementWorkspaceUI.gd:line:276 [zh_CN] | 点击或放下立即安装 / ESC取消 | 사용자 판단 |
| sentence_end_review | scripts/ui/ManagementWorkspaceUI.gd:line:315 [en] | Restore the last construction or placement and resources | 사용자 판단 |
| sentence_end_review | scripts/ui/ManagementWorkspaceUI.gd:line:524 [en] | Facility count / Existing unique limit or open construction areas | 사용자 판단 |
| latin_review | scripts/ui/ManagementWorkspaceUI.gd:line:529 [zh_CN] | 点击或放下立即确认 / ESC取消 | 사용자 판단 |
| sentence_end_review | scripts/ui/MemoryArchiveUI.gd:line:24 [en] | Memory fragments · Bond / Cycle inheritance / Duo memories | 사용자 판단 |
| latin_review | scripts/ui/MemoryArchiveUI.gd:line:28 [zh_CN] | 共同防御与远征提升羁绊；阶段提升后保存解锁记忆ID。阅读不重复发奖，也不是装备。 | 사용자 판단 |
| sentence_end_review | scripts/ui/MonsterWorkspaceUI.gd:line:282 [en] | Both values include the same active preparation | 사용자 판단 |
| latin_review | scripts/ui/MonsterWorkspaceUI.gd:line:289 [zh_CN] | 永久成长 · EXP +%d | 사용자 판단 |
| latin_review | scripts/ui/MonsterWorkspaceUI.gd:line:292 [zh_CN] | 训练：付费 EXP +20。集中成长：胜利后选择1名伙伴，免费 EXP +8。经验跨日保留。 | 사용자 판단 |
| latin_review | scripts/ui/MonsterWorkspaceUI.gd:line:299 [zh_CN] | 训练提升EXP · 集中成长免费+8 | 사용자 판단 |
| latin_review | scripts/ui/MonsterWorkspaceUI.gd:line:302 [zh_CN] | 本次训练完成 · EXP +%d · %d级 → %d级 | 사용자 판단 |
| sentence_end_review | scripts/ui/MonsterWorkspaceUI.gd:line:326 [en] | Automatic use in combat · Manual availability on combat buttons | 사용자 판단 |
| sentence_end_review | scripts/ui/MonsterWorkspaceUI.gd:line:342 [en] | Lv.%d · Bond %d · Growth stage %d · Specialization · First evolution · Council seals or alternative resource | 사용자 판단 |
| sentence_end_review | scripts/ui/MonsterWorkspaceUI.gd:line:354 [en] | Specialization · Team %d/%d · Permanent choice | 사용자 판단 |
| sentence_end_review | scripts/ui/MonsterWorkspaceUI.gd:line:402 [en] | Promotion · Existing evolution · Permanent choice | 사용자 판단 |
| sentence_end_review | scripts/ui/MonsterWorkspaceUI.gd:line:460 [en] | Editing: cycle 2+ · After loadout confirmation · Outside postgame | 사용자 판단 |
| sentence_end_review | scripts/ui/MonsterWorkspaceUI.gd:line:490 [en] | Encounter condition · Select from next cycle contracts | 사용자 판단 |
| sentence_end_review | scripts/ui/PlayerContinuityUI.gd:line:37 [en] | Promoted Quick Slash · damage %d · battle total %d | 사용자 판단 |
| sentence_end_review | scripts/ui/PlayerContinuityUI.gd:line:44 [en] | Ambush Captain · first upgraded slash!<br>Base 1.90 → promoted 2.15 multiplier · damage %d | 사용자 판단 |
| latin_review | scripts/ui/PlayerContinuityUI.gd:line:296 [zh_CN] | • 优化阶段按钮、卡牌托盘，以及拖放或点击部署。<br><br>• 战斗指令：集合、攻击、坚守、撤退。鼠标右键或ESC可取消集合与攻击的目标选择。<br><br>• 点击屏幕任意位置推进对白，调整对白文字边距。<br><br>• 指令提示现随所选语言切换。 | 사용자 판단 |
| sentence_end_review | scripts/ui/ResultWorkspaceUI.gd:line:74 [en] | Companion details, placement, facilities and net resource changes | 사용자 판단 |
| latin_review | scripts/ui/ResultWorkspaceUI.gd:line:132 [zh_CN] | 共享EXP +%d · 表现EXP +%d | 사용자 판단 |
| sentence_end_review | scripts/ui/ResultWorkspaceUI.gd:line:144 [en] | Companion performance · One free focus growth +8 after victory · Details in records | 사용자 판단 |
| latin_review | scripts/ui/ResultWorkspaceUI.gd:line:186 [zh_CN] | 永久EXP +%d | 사용자 판단 |
| sentence_end_review | scripts/ui/ResultWorkspaceUI.gd:line:222 [en] | Read-only preview · Next DAY dialogue / required prep → Monsters → Same companion training | 사용자 판단 |
| latin_review | scripts/ui/SkillActionPresentation.gd:line:242 [zh_CN] | 跳过 · Space | 사용자 판단 |
| repeated_word | scripts/ui/UIStandard.gd:line:76 [en] | Close<br>Close this window and return to the previous screen. | 사용자 판단 |
| repeated_word | scripts/ui/UIStandard.gd:line:78 [en] | Save<br>Save progress at a safe checkpoint. Mid-battle saves are unavailable. | 사용자 판단 |
| sentence_end_review | scenes/ui/screens/DuoLinkLoadoutScreen.gd:line:152 [en] | Duo memory pending · Unlock through the existing event after requirements | 사용자 판단 |

원시 위치별 전체 결과: `tmp/v133_0179/text/findings.json`. 실제 해상도·폰트 검증은 [0179 인계](../handoff/V133_TEXT_POPUP_0179.md)에 기록한다.

## 전후 비교 캡처

모두 최대 960px. 수정 후 화면은 격리된 재현 장면이며 S23 수정판 실측으로 표기하지 않는다. 창고 한도를 넘는 3인 정산은 스크롤 없이 보이며, 긴 전체 명부에는 스크롤을 제공한다.

| 화면 | 근거 |
|---|---|
| 수정 전 S23 | [얼굴을 덮는 기존 패널](0179_before_s23.jpg) |
| 수정 후 Windows 1920×1080 | [두 초상 사이 접힌 정산 버튼](0179_after_dialogue_windows.png) |
| 수정 후 Windows 전체화면 | [트레이 페이드·이동 화살표](0179_after_pc_tray.png) |
| 수정 후 Android OS 2340×1080 | [확장한 정산·계산·초과분](0179_after_android_details.png) |
