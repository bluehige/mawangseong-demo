extends "res://tools/tests/V140Stage4Test.gd"

var suite := "pc720"
var shots: Array[String] = []
var orig_lang: Dictionary = {}
var orig_ui: Dictionary = {}
var orig_history: Dictionary = {}


func _has_hangul(s: String) -> bool:
	for i in range(s.length()):
		var c := s.unicode_at(i)
		if (c >= 0xAC00 and c <= 0xD7A3) or (c >= 0x3130 and c <= 0x318F):
			return true
	return false


func _save_shot(shot_name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await settle(2)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var qa_out := OS.get_environment("MAWANG_QA_OUTPUT")
	if qa_out.is_empty():
		qa_out = "tmp/v152_stage2_qa"
	var path := "res://%s/shots/%s.png" % [qa_out, shot_name]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := img.save_png(path)
	expect(err == OK, "saved Stage 2 screenshot " + shot_name)
	shots.append(path)


func _check_toast_geometry(view: Control, tag: String, loc: String) -> void:
	var toast = view.get("feature_guide_toast")
	expect(toast != null and is_instance_valid(toast) and toast.is_visible_in_tree(), tag + " toast visible")
	if toast == null or not is_instance_valid(toast):
		return
	expect(toast.mouse_filter == Control.MOUSE_FILTER_IGNORE, tag + " toast ignores mouse")
	var vp := get_viewport().get_visible_rect()
	var tr: Rect2 = toast.get_global_rect()
	expect(vp.grow(2.0).encloses(tr), tag + " toast inside viewport " + str(tr))
	expect(tr.size.y <= 220.0, tag + " toast height compact: " + str(tr.size.y))
	for hud_name in ["ResourceHUD", "Minimap", "BuildBar"]:
		var node := view.chrome.find_child(hud_name, true, false) as Control
		if node != null and node.is_visible_in_tree():
			expect(not tr.grow(-1.0).intersects(node.get_global_rect().grow(-1.0)), tag + " toast clear of " + hud_name)
	var title_lbl := toast.find_child("FeatureGuideTitle", true, false) as Label
	var body_lbl := toast.find_child("FeatureGuideBody", true, false) as Label
	for lbl in [title_lbl, body_lbl]:
		expect(lbl != null and lbl.mouse_filter == Control.MOUSE_FILTER_IGNORE, tag + " label non-blocking")
		if lbl != null:
			expect(lbl.text.strip_edges() != "", tag + " non-empty label text")
			expect(tr.grow(1.0).encloses(lbl.get_global_rect()), tag + " toast encloses " + lbl.name)
			if loc != "ko":
				expect(not _has_hangul(lbl.text), tag + " no Hangul leak in " + loc + ": " + lbl.text)
			if UISettings.is_mobile_input():
				expect(not lbl.text.contains("ESC") and not lbl.text.contains("[H]") and not lbl.text.contains("[1]"), tag + " no PC shortcuts on mobile: " + lbl.text)
			var needed_h: float = float(lbl.get_line_count() * lbl.get_line_height())
			expect(needed_h <= lbl.size.y + 4.0, tag + " label height fits (%s %.1f <= %.1f)" % [lbl.name, needed_h, lbl.size.y])


func run() -> void:
	orig_lang = LanguageSettings.snapshot()
	orig_ui = UISettings.snapshot()
	orig_history = TutorialGuidanceHistory.snapshot()

	var requested_size := Vector2i(1280, 720)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("size="):
			var parts := arg.trim_prefix("size=").split("x")
			requested_size = Vector2i(int(parts[0]), int(parts[1]))
		elif arg.begins_with("suite="):
			suite = arg.trim_prefix("suite=")

	for flag in ["1", "2", "5", "6", "7", "10"]:
		ProjectSettings.set_setting("debug/approved_map_step" + flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)

	await spawn()
	if is_instance_valid(AchievementService.toast):
		AchievementService.toast.hide()
	if DisplayServer.get_name() != "headless":
		get_window().mode = Window.MODE_WINDOWED
		get_window().size = requested_size
		await settle(3)
	game.set_process(false)
	game.set_physics_process(false)
	if game.start_flow != null:
		game.start_flow.set_process(false)

	LanguageSettings.set_locale(LanguageSettings.LOCALE_KOREAN, false)
	UISettings.set_text_scale(1.0, false)
	UISettings.set_tutorial_guidance_level(UISettings.TUTORIAL_GUIDANCE_FULL, false)
	TutorialGuidanceHistory.reset(false)

	await _test_fresh_day2_guides_and_decorations()
	await _test_cycle2_castle_heart_and_hotkey()
	await _test_legacy_and_guidance_off_suppression()
	await _test_locales_and_scales_matrix()

	TutorialGuidanceHistory.apply_snapshot(orig_history, false)
	UISettings.apply_snapshot(orig_ui, false)
	LanguageSettings.apply_snapshot(orig_lang, false)
	await release()

	write_json("res://tmp/v152_stage2/checks_%s.json" % suite, {
		"suite": suite,
		"mobile": UISettings.is_mobile_input(),
		"checks": checks,
		"failures": failures,
		"shots": shots,
	})
	print("V152_STAGE2 ", suite, " checks=", checks, " failures=", failures, " shots=", shots.size())
	get_tree().quit(0 if failures.is_empty() else 1)


func _open_clean_management(day_val: int, cycle_val: int, gold_val: int = 500, mana_val: int = 120) -> Control:
	quiet_new_game()
	GameState.day = day_val
	GameState.gold = gold_val
	GameState.mana = mana_val
	game.campaign_cycle_index = cycle_val
	if game.start_flow != null:
		game.start_flow.fresh = false
		game.start_flow.guide_step = 5
		game.start_flow.command_seen = true
	game._set_screen("management", false)
	await settle(3)
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	view.placement.day = day_val
	view.placement.resources.gold = gold_val
	view.placement.resources.mana = mana_val
	view.update_wallet()
	await settle(2)
	return view


func _test_fresh_day2_guides_and_decorations() -> void:
	var view := await _open_clean_management(2, 1, 500, 120)
	expect(view != null, "management view ready on DAY 2")
	if view == null:
		return

	# StartFlow mobile vs PC command hint branch
	var cmd_copy: String = game.start_flow._commands_guide_text()
	if UISettings.is_mobile_input():
		expect(not cmd_copy.contains("ESC"), "StartFlow mobile command hint omits ESC")
	else:
		expect(cmd_copy.contains("ESC"), "StartFlow PC command hint retains ESC")

	# 1. Free road placement 1-shot guide
	view.monster_ui.set_mode("place")
	await settle(2)
	expect(TutorialGuidanceHistory.has_dismissed(TutorialGuidanceHistory.GUIDE_ROAD_PLACEMENT), "road guide marked dismissed")
	_check_toast_geometry(view, "guide_road_" + suite, "ko")
	await _save_shot("guide_road_" + suite)

	# Verify non-repeat
	if is_instance_valid(view.feature_guide_toast):
		view.feature_guide_toast.free()
		view.feature_guide_toast = null
	view.monster_ui.set_mode("build")
	view.monster_ui.set_mode("place")
	await settle(1)
	expect(not is_instance_valid(view.feature_guide_toast), "road guide never repeats")
	view.monster_ui.set_mode("build")
	await settle(1)

	# 2. Trap synergy 1-shot guide (push_pad / blast_mine / fear_statue)
	view.begin_build("push_pad")
	await settle(2)
	expect(TutorialGuidanceHistory.has_dismissed(TutorialGuidanceHistory.GUIDE_TRAP_SYNERGY), "trap synergy guide dismissed on push_pad")
	_check_toast_geometry(view, "guide_trap_" + suite, "ko")
	view.cancel_build()
	if is_instance_valid(view.feature_guide_toast):
		view.feature_guide_toast.free()
		view.feature_guide_toast = null
	view.begin_build("blast_mine")
	await settle(1)
	expect(not is_instance_valid(view.feature_guide_toast), "trap synergy guide never repeats on blast_mine")
	view.cancel_build()

	# 5B. Decorations filter tab + guide + placement/removal
	var decor_tab := view.build_filter_buttons.get("decor") as Button
	expect(decor_tab != null, "BuildFilter_decor button exists")
	view.set_build_filter("decor")
	await settle(2)
	expect(TutorialGuidanceHistory.has_dismissed(TutorialGuidanceHistory.GUIDE_DECORATIONS), "decorations guide dismissed once")
	_check_toast_geometry(view, "guide_decor_" + suite, "ko")
	for did in ["torch", "banner", "skulls", "crystal", "statue", "brazier"]:
		expect(view.decor_buttons.has(did) and view.decor_buttons[did].visible, "decor card visible: " + did)
	await _save_shot("decor_tray_" + suite)

	var gold_before := int(view.placement.resources.gold)
	view.begin_decor("torch")
	await settle(1)
	expect(view.valid_decor_cells.size() > 0, "valid decor floor cells exist")
	var target_cell: Vector2i = view.valid_decor_cells[0]
	view.update_decor_preview(view.screen_cell(Vector2(target_cell) + Vector2(0.5, 0.5)))
	expect(view.decor_preview_ok, "torch decor preview ok at " + str(target_cell))
	view.commit_decor_preview()
	await settle(2)
	expect(int(view.placement.resources.gold) == gold_before - 35, "placing torch spends 35G")
	expect(view.decor_counts["torch"].text == "1/3", "torch count badge reads 1/3")
	var rendered_torch := false
	for child in view.world.get_children():
		if str(child.get_meta("map_decor_id", "")) == "torch":
			rendered_torch = true
			break
	expect(rendered_torch, "placed torch rendered on map world")
	var removed: bool = view.try_remove_decoration_at(target_cell)
	await settle(2)
	expect(removed and int(view.placement.resources.gold) == gold_before - 35 + 17, "removing torch refunds 50% (17G)")
	expect(view.decor_counts["torch"].text == "0/3", "torch count badge resets to 0/3")

	view.set_build_filter("all")
	await settle(1)
	var visible_palette := 0
	for k in view.palette_buttons:
		if view.palette_buttons[k].visible:
			visible_palette += 1
	expect(visible_palette == 10, "BuildFilter_all restores 10 facility+trap cards")
	for did in view.decor_buttons:
		expect(not view.decor_buttons[did].visible, "BuildFilter_all hides decor cards: " + did)

	# 4. Demon Power guide + 3. Telegraph Counter guide in combat without pausing
	if is_instance_valid(view.feature_guide_toast):
		view.feature_guide_toast.free()
		view.feature_guide_toast = null
	view.monster_ui.set_mode("place")
	view.monster_ui.auto_place()
	await settle(1)
	var original_controller = game.combat_scene
	game.combat_paused = false
	view.monster_ui.set_mode("battle")
	view.monster_ui.unit_layer.hide()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view)
	view.show_battle_controls()
	await settle(2)

	expect(TutorialGuidanceHistory.has_dismissed(TutorialGuidanceHistory.GUIDE_DEMON_POWERS), "demon powers guide shown when mana >= 35")
	_check_toast_geometry(view, "guide_powers_" + suite, "ko")
	var power_body := (view.feature_guide_toast.find_child("FeatureGuideBody", true, false) as Label).text
	if UISettings.is_mobile_input():
		expect(not power_body.contains("ESC") and not power_body.contains("[1]"), "mobile power guide omits PC keys")
	else:
		expect(power_body.contains("[1]") and power_body.contains("ESC"), "PC power guide includes keys + ESC")

	view.battle.spawn_enemy("thief")
	var thief: Node = game.enemy_units[-1]
	thief.set_physics_process(false)
	if is_instance_valid(view.feature_guide_toast):
		view.feature_guide_toast.free()
		view.feature_guide_toast = null
	expect(view.battle.telegraphs.start_cast(thief, "thief_steal", Callable()), "thief telegraph cast starts")
	await settle(1)
	expect(TutorialGuidanceHistory.has_dismissed(TutorialGuidanceHistory.GUIDE_COUNTER_TELEGRAPH), "counter guide shown on telegraph cast")
	expect(not game.combat_paused, "counter guide never pauses combat")
	_check_toast_geometry(view, "guide_counter_" + suite, "ko")

	view.battle.finish_combat(true, "Stage2 onboarding battle A")
	await settle(20)
	game.combat_scene = original_controller


func _test_cycle2_castle_heart_and_hotkey() -> void:
	var view := await _open_clean_management(5, 2, 500, 20)
	game.update3_active_run["heart"] = {
		"heart_id": "heart_stonebone",
		"awakened": true,
		"charge": 100,
		"chamber_spawned": true,
		"chamber_max_hp": 420,
		"chamber_hp": 420,
		"active_used_this_battle": false,
		"disabled_this_battle": false,
		"active_remaining": 0.0,
		"active_locked_remaining": 0.0,
		"debt_disabled_remaining": 0.0,
	}
	view.monster_ui.set_mode("place")
	view.monster_ui.auto_place()
	await settle(1)
	var original_controller = game.combat_scene
	game.combat_paused = false
	view.monster_ui.set_mode("battle")
	view.monster_ui.unit_layer.hide()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view)
	view.show_battle_controls()
	await settle(2)

	expect(TutorialGuidanceHistory.has_dismissed(TutorialGuidanceHistory.GUIDE_CASTLE_HEART), "castle heart guide fires on Cycle 2+ even on DAY 5")
	_check_toast_geometry(view, "guide_heart_" + suite, "ko")
	var heart_body := (view.feature_guide_toast.find_child("FeatureGuideBody", true, false) as Label).text
	if UISettings.is_mobile_input():
		expect(not heart_body.contains("[H]") and not heart_body.contains("ESC"), "mobile heart guide omits [H]")
	else:
		expect(heart_body.contains("[H]"), "PC heart guide mentions [H]")
	expect(view.battle_ui.heart_button.find_child("TutorialButtonGlow", false, false) != null, "heart button highlights once on guide")
	await _save_shot("guide_heart_" + suite)

	# Verify H hotkey triggers awakened heart activation cleanly
	var key_h := InputEventKey.new()
	key_h.keycode = KEY_H
	key_h.pressed = true
	var handled: bool = view.handle_key(key_h)
	await settle(1)
	expect(handled and bool(game.update3_active_run.heart.get("active_used_this_battle", false)), "H hotkey activates awakened Castle Heart at 100% charge")

	view.battle.finish_combat(true, "Stage2 onboarding battle Heart")
	await settle(20)
	game.combat_scene = original_controller


func _test_legacy_and_guidance_off_suppression() -> void:
	# 1. Veteran save DAY 12 Cycle 1 should receive zero Stage 2 popups even with fresh settings
	TutorialGuidanceHistory.reset(false)
	UISettings.set_tutorial_guidance_level(UISettings.TUTORIAL_GUIDANCE_FULL, false)
	var view := await _open_clean_management(12, 1, 500, 120)
	view.monster_ui.set_mode("place")
	view.begin_build("push_pad")
	view.cancel_build()
	view.set_build_filter("decor")
	view.set_build_filter("all")
	view.monster_ui.set_mode("place")
	view.monster_ui.auto_place()
	var original_controller = game.combat_scene
	game.combat_paused = false
	view.monster_ui.set_mode("battle")
	view.monster_ui.unit_layer.hide()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view)
	view.show_battle_controls()
	view.battle.spawn_enemy("thief")
	view.battle.telegraphs.start_cast(game.enemy_units[-1], "thief_steal", Callable())
	await settle(2)
	expect(TutorialGuidanceHistory.dismissed_count() == 0 and not is_instance_valid(view.feature_guide_toast), "DAY 12 veteran save gets zero unexpected feature guides")
	view.battle.finish_combat(true, "Stage2 veteran silence")
	await settle(20)
	game.combat_scene = original_controller

	# 2. TUTORIAL_GUIDANCE_OFF blocks all 6 guides even on DAY 2 / Cycle 2 Heart
	TutorialGuidanceHistory.reset(false)
	UISettings.set_tutorial_guidance_level(UISettings.TUTORIAL_GUIDANCE_OFF, false)
	view = await _open_clean_management(2, 1, 500, 120)
	view.monster_ui.set_mode("place")
	view.begin_build("fear_statue")
	view.cancel_build()
	view.set_build_filter("decor")
	view.set_build_filter("all")
	game.campaign_cycle_index = 2
	game.update3_active_run["heart"] = {"heart_id": "heart_stonebone", "awakened": true, "charge": 100}
	view.monster_ui.set_mode("place")
	view.monster_ui.auto_place()
	view.monster_ui.set_mode("battle")
	view.monster_ui.unit_layer.hide()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view)
	view.show_battle_controls()
	view.battle.spawn_enemy("thief")
	view.battle.telegraphs.start_cast(game.enemy_units[-1], "thief_steal", Callable())
	await settle(2)
	expect(TutorialGuidanceHistory.dismissed_count() == 0 and not is_instance_valid(view.feature_guide_toast), "TUTORIAL_GUIDANCE_OFF suppresses all 6 guides")
	view.battle.finish_combat(true, "Stage2 guidance off")
	await settle(20)
	game.combat_scene = original_controller

	# 3. Reset check
	TutorialGuidanceHistory.dismiss_help(TutorialGuidanceHistory.GUIDE_ROAD_PLACEMENT, false)
	expect(TutorialGuidanceHistory.has_dismissed(TutorialGuidanceHistory.GUIDE_ROAD_PLACEMENT), "history records dismissal")
	TutorialGuidanceHistory.reset(false)
	expect(TutorialGuidanceHistory.dismissed_count() == 0, "TutorialGuidanceHistory.reset clears all Stage 2 guide keys")


func _test_locales_and_scales_matrix() -> void:
	UISettings.set_tutorial_guidance_level(UISettings.TUTORIAL_GUIDANCE_FULL, false)
	var view := await _open_clean_management(2, 1, 500, 120)
	for loc in ["ko", "en", "zh_CN"]:
		LanguageSettings.set_locale(loc, false)
		for sc in [1.0, 1.3]:
			UISettings.set_text_scale(sc, false)
			view.resize_workspace()
			await settle(2)
			var tag := "%s_%s_%.1f" % [suite, loc, sc]
			var sample_guides := [
				[
					TutorialGuidanceHistory.GUIDE_ROAD_PLACEMENT,
					view.root.continuity.localized("길목 자유 배치", "Free Road Deployment", "道路自由布置"),
					view.root.continuity.localized("몬스터를 길목에도 직접 세울 수 있습니다. 제외 3구역: 입구 앞 안전 2칸 · 함정 칸 · 물가.", "Deploy monsters on roads too. Excluded: 2 entrance tiles, trap tiles, and water.", "怪物也可直接布置在道路上。禁止区域：入口前安全2格、陷阱格、水域。"),
					false,
				],
				[
					TutorialGuidanceHistory.GUIDE_TRAP_SYNERGY,
					view.root.continuity.localized("함정 시너지 미리보기", "Trap Synergy Preview", "陷阱联动预览"),
					view.root.continuity.localized("배치 미리보기 중 황금 연결선이 뜨면 인접 함정·시설과 시너지가 발동합니다. (밀치기·폭발 지뢰·공포 석상)", "Gold link lines during placement show active trap & facility synergies (Push Pad, Blast Mine, Fear Statue).", "放置预览出现金色连线时，即触发与邻近陷阱或设施的联动（弹射踏板·爆炸地雷·恐惧石像）。"),
					false,
				],
				[
					TutorialGuidanceHistory.GUIDE_COUNTER_TELEGRAPH,
					view.root.continuity.localized("특수 행동 저지 (COUNTER!)", "Interrupt Warning (COUNTER!)", "打断特殊行动（拦截成功！）"),
					view.root.continuity.localized("적 머리 위 경고 시 집중 공격 · 넉백/스턴 · 어둠 충격파 · 폭발 지뢰로 저지하면 기절과 추가 마력을 얻습니다.", "When a warning bar appears, interrupt with Focus Attack, knockback/stun, Dark Shockwave, or Blast Mine for stun + bonus Mana.", "敌方头顶出现蓄力警告时，用集火、击退/眩晕、暗影冲击波或爆炸地雷打断，可造成眩晕并获得额外魔力。"),
					false,
				],
				[
					TutorialGuidanceHistory.GUIDE_DEMON_POWERS,
					view.root.continuity.localized("마왕 권능 사용법", "Using Demon Powers", "魔王权能用法"),
					view.root.continuity.localized("남은 마력으로 권능을 발동할 수 있습니다. 아이콘 터치 후 목표 위치 탭 · 취소 버튼으로 해제.", "Spend Mana to cast Demon Powers. Tap an icon, then tap a target · use Cancel to clear.", "消耗魔力可施放魔王权能。点击图标后再点目标位置 · 点击取消按钮退出。") if UISettings.is_mobile_input() else view.root.continuity.localized("남은 마력으로 권능 4종을 발동할 수 있습니다. [1]~[4] 단축키 · ESC 취소.", "Spend Mana to cast Demon Powers. Keys [1]–[4] to cast · ESC to cancel.", "消耗魔力可施放4种魔王权能。快捷键 [1]～[4] · ESC 取消。"),
					false,
				],
				[
					TutorialGuidanceHistory.GUIDE_CASTLE_HEART,
					view.root.continuity.localized("성의 심장 전투 발동", "Castle Heart Activation", "城之心战斗发动"),
					view.root.continuity.localized("게이지가 100% 차면 좌하단 성의 심장 버튼을 터치해 전투 중 1회 발동할 수 있습니다.", "At 100% charge, tap the Castle Heart button on the lower left to activate once per battle.", "充能满100%后，点击左下角城之心按钮即可每场战斗发动1次。") if UISettings.is_mobile_input() else view.root.continuity.localized("게이지가 100% 차면 좌하단 심장 버튼 클릭 또는 [H] 키로 전투 중 1회 발동할 수 있습니다.", "At 100% charge, click the Heart button or press [H] to activate once per battle.", "充能满100%后，点击左下角城之心按钮或按 [H] 键即可每场战斗发动1次。"),
					true,
				],
				[
					TutorialGuidanceHistory.GUIDE_DECORATIONS,
					view.root.continuity.localized("장식 6종 전투 보너스", "6 Decorations · Combat Bonuses", "6种装饰 · 战斗加成"),
					view.root.continuity.localized("장식 6종은 치명타·공격·둔화·마력·옥좌 방어·함정 피해를 소폭 올립니다(종류별 최대 3개 · 철거 시 50% 환급 · 무장식 클리어 가능).", "6 decorations grant small crit, ATK, slow, Mana, Throne guard, or trap buffs (max 3 each · 50% refund · optional to clear).", "6种装饰可小幅提升暴击、攻击、减速、魔力、王座减伤与陷阱伤害（每种上限3个 · 拆除返还50% · 无装饰也可通关）。"),
					false,
				],
			]
			for row in sample_guides:
				TutorialGuidanceHistory.reset(false)
				expect(view.show_feature_guide(str(row[0]), str(row[1]), str(row[2]), bool(row[3])), tag + " shows " + str(row[0]))
				await settle(1)
				_check_toast_geometry(view, tag + "_" + str(row[0]), loc)
			# Check decor filter button fits cleanly without clipping BuildBar
			var dbtn := view.build_filter_buttons.get("decor") as Button
			var bbar := view.chrome.find_child("BuildBar", true, false) as Control
			if dbtn != null and bbar != null:
				expect(bbar.get_global_rect().grow(1.0).encloses(dbtn.get_global_rect()), tag + " BuildFilter_decor inside BuildBar")
	LanguageSettings.set_locale("ko", false)
	UISettings.set_text_scale(1.0, false)
