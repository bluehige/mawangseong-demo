extends "res://tools/tests/V140Stage6UITest.gd"
## Regression and acceptance tests for v1.5.3 hotfixes:
## 1) Touch UI OptionButton dropdown selection & dismissal (including Android Back/ESC)
## 2) Batty naming talk screen tap/click anywhere to advance
## 3) Fixed left-side Ally/Enemy battle HP panel + simple thick overhead HP bars


func run() -> void:
	var languages: Array = ["ko", "en", "zh_CN"]
	var scales: Array = [1.0, 1.15, 1.3]
	var requested_size := Vector2i(1920, 1080)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("size="):
			var parts := arg.trim_prefix("size=").split("x")
			requested_size = Vector2i(int(parts[0]), int(parts[1]))
			get_window().size = requested_size
		if arg.begins_with("suite="):
			suite = arg.trim_prefix("suite=")
		if arg.begins_with("language="):
			languages = [arg.trim_prefix("language=")]
		if arg.begins_with("scale="):
			scales = [float(arg.trim_prefix("scale="))]
	for flag in ["1", "2", "5", "6", "7", "10"]:
		ProjectSettings.set_setting("debug/approved_map_step" + flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	await spawn()
	game.set_process(false)
	game.set_physics_process(false)
	game.start_flow.set_process(false)
	quiet_new_game()
	await settle()

	game.start_flow.fresh = false
	game.start_flow.guide_step = 5
	game.start_flow.command_seen = true
	GameState.onboarding_complete = true
	GameState.gold = 99999
	GameState.mana = 99999
	GameState.food = 999

	await _test_naming_talk_tap()
	if UISettings.is_touch_ui():
		await _test_touch_option_dropdowns()
	await _test_battle_fixed_hp_panel(languages, scales)

	await release()
	write_json("res://tmp/v153_hotfix/" + suite + "_summary.json", {"suite": suite, "checks": checks, "failures": failures})
	print("V153HotfixTest ", suite, " checks=", checks, " failures=", failures.size())
	get_tree().quit(0 if failures.is_empty() else 1)


func _tap_point(point: Vector2) -> void:
	var touch_ui: Node = game.get_node_or_null("MobileTouchUI")
	if is_instance_valid(touch_ui):
		for pressed in [true, false]:
			var ev := InputEventScreenTouch.new()
			ev.index = 0
			ev.position = point
			ev.pressed = pressed
			get_viewport().push_input(ev, true)
		await settle(2)
	else:
		var motion := InputEventMouseMotion.new()
		motion.position = point
		motion.global_position = point
		get_viewport().push_input(motion, true)
		for pressed in [true, false]:
			var mb := InputEventMouseButton.new()
			mb.position = point
			mb.global_position = point
			mb.button_index = MOUSE_BUTTON_LEFT
			mb.pressed = pressed
			get_viewport().push_input(mb, true)
		await settle(2)


func _tap_control(ctrl: Control) -> void:
	await _tap_point(ctrl.get_global_transform_with_canvas() * (ctrl.size * 0.5))


func _test_naming_talk_tap() -> void:
	game.start_flow.begin_naming()
	await settle(2)
	var conv: Control = game.ui_layer.find_child("NamingConversation", true, false)
	ui_expect(conv != null, "naming conversation opens")
	ui_expect(game.start_flow.naming_turn == 0, "naming starts at turn 0")
	if conv != null:
		await _tap_point(conv.get_global_transform_with_canvas() * Vector2(280, 260))
	ui_expect(game.start_flow.naming_turn == 1, "tapping background advances naming turn 0 -> 1")
	if conv != null and is_instance_valid(conv):
		await _tap_point(conv.get_global_transform_with_canvas() * Vector2(280, 260))
	ui_expect(game.start_flow.naming_turn == 2, "tapping background advances naming turn 1 -> 2")
	ui_expect(game.ui_layer.find_child("NameEntryScreen", true, false) != null, "name entry form appears after turn 2")

	game.start_flow.begin_naming()
	await settle(2)
	var next_btn: Button = game.ui_layer.find_child("NamingNext", true, false)
	ui_expect(next_btn != null, "naming next button exists")
	if next_btn != null:
		await _tap_control(next_btn)
	ui_expect(game.start_flow.naming_turn == 1, "tapping NamingNext advances exactly one turn")


func _test_touch_option_dropdowns() -> void:
	var orig_policy := UISettings.skill_cutscene_policy
	var orig_layout := UISettings.layout_mode
	var orig_scale := UISettings.text_scale
	game.settings_category = "combat"
	game._set_screen("settings", false)
	await settle(3)

	var opt: OptionButton = game.ui_layer.find_child("SkillCutscenePolicyOption", true, false)
	ui_expect(opt != null, "combat settings exposes SkillCutscenePolicyOption")
	if opt != null:
		await _tap_control(opt)
		await settle(2)
		var overlay: Control = game.ui_layer.find_child("TouchOptionPopupOverlay", true, false)
		ui_expect(overlay != null and overlay.is_visible_in_tree(), "touch tap opens TouchOptionPopupOverlay")
		ui_expect(not opt.get_popup().visible, "native PopupMenu stays hidden in touch mode")
		var item1: Button = overlay.find_child("TouchOptionItem_1", true, false) if overlay != null else null
		ui_expect(item1 != null, "touch dropdown populates option buttons")
		if item1 != null:
			await _tap_control(item1)
			await settle(3)
			ui_expect(UISettings.skill_cutscene_policy == "always", "tapping touch option updates setting value")
			ui_expect(game.ui_layer.find_child("TouchOptionPopupOverlay", true, false) == null, "selecting option closes overlay")

		# Re-open and cancel by tapping backdrop
		opt = game.ui_layer.find_child("SkillCutscenePolicyOption", true, false)
		await _tap_control(opt)
		await settle(2)
		overlay = game.ui_layer.find_child("TouchOptionPopupOverlay", true, false)
		ui_expect(overlay != null, "touch dropdown re-opens")
		if overlay != null:
			await _tap_point(overlay.get_global_transform_with_canvas() * Vector2(80, 80))
			await settle(2)
		ui_expect(game.ui_layer.find_child("TouchOptionPopupOverlay", true, false) == null, "tapping outside closes touch dropdown")
		ui_expect(game.current_screen == "settings", "backdrop dismiss keeps settings open")

		# Re-open and cancel by Android Back (KEY_ESCAPE)
		opt = game.ui_layer.find_child("SkillCutscenePolicyOption", true, false)
		await _tap_control(opt)
		await settle(2)
		ui_expect(game.ui_layer.find_child("TouchOptionPopupOverlay", true, false) != null, "touch dropdown opens before ESC")
		for pressed in [true, false]:
			var esc := InputEventKey.new()
			esc.keycode = KEY_ESCAPE
			esc.pressed = pressed
			get_viewport().push_input(esc, true)
		await settle(2)
		ui_expect(game.ui_layer.find_child("TouchOptionPopupOverlay", true, false) == null, "ESC/Back closes touch dropdown")
		ui_expect(game.current_screen == "settings", "ESC/Back on dropdown does not exit settings")

	# Test display category dropdowns (TextSize & LayoutMode)
	game._select_settings_category("display")
	await settle(3)
	var layout_opt: OptionButton = game.ui_layer.find_child("LayoutModeOption", true, false)
	ui_expect(layout_opt != null, "display settings exposes LayoutModeOption")
	if layout_opt != null:
		await _tap_control(layout_opt)
		await settle(2)
		var overlay2: Control = game.ui_layer.find_child("TouchOptionPopupOverlay", true, false)
		ui_expect(overlay2 != null, "display dropdown opens touch overlay")
		if overlay2 != null:
			await _tap_control(overlay2.find_child("TouchOptionItem_2", true, false))
			await settle(3)
			ui_expect(UISettings.layout_mode == UISettings.LAYOUT_COMPACT, "tapping layout option selects compact")

	UISettings.set_skill_cutscene_policy(orig_policy, false)
	UISettings.set_layout_mode(orig_layout, false)
	UISettings.set_text_scale(orig_scale, false)


func _test_battle_fixed_hp_panel(languages: Array, scales: Array) -> void:
	game._set_screen("management", false)
	await settle(3)
	var prepared: Node = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	ui_expect(prepared != null, "ApprovedMapManagement spawns")
	if prepared == null:
		return
	prepared.monster_ui.auto_place()
	await settle(2)
	prepared.start_battle()
	await settle(3)
	var battle = prepared.battle
	ui_expect(battle != null and battle.running, "battle starts cleanly")
	if battle == null:
		return

	# Spawn multiple enemies including a boss to exercise both columns & overflow behavior
	battle.spawn_enemy("swordsman", {"target_room_id": "throne"})
	battle.spawn_enemy("archer", {"target_room_id": "throne"})
	battle.spawn_enemy("official_hero_leon", {"target_room_id": "throne"})
	await settle(4)
	prepared.battle_ui.layout_vitals()

	var panel: Control = prepared.chrome.find_child("BattleFixedHPPanel", true, false)
	ui_expect(panel != null and panel.is_visible_in_tree(), "BattleFixedHPPanel visible during combat")

	if panel != null:
		var power_bar: Control = prepared.chrome.find_child("DemonPowerBar", true, false)
		var health_status: Label = prepared.battle_ui.health_status
		ui_expect(panel.position.y >= health_status.position.y + health_status.size.y - 1.0, "fixed HP panel sits below health status")
		if power_bar != null:
			ui_expect(panel.get_rect().end.y <= power_bar.position.y + 1.0, "fixed HP panel does not overlap DemonPowerBar")

		# Verify simple overhead HP bars on units (no vitals_link, simple_overhead active, fixed position)
		for u in game.monster_units + game.enemy_units:
			ui_expect(u.health.simple_overhead, "unit uses simple overhead HP bar")
			ui_expect(not u.vitals_link.visible, "overhead connector line stays hidden")
			ui_expect(not u.name_label.visible, "overhead floating name stays hidden")
			ui_expect(u.vitals.position.is_equal_approx(u.fixed_overhead_position()), "overhead HP bar anchored to fixed unit position")

		# Click/tap first ally row in BattleFixedHPPanel to select that monster
		var ally_row: Button = panel.find_child("FixedHPRow_ally_0", true, false)
		ui_expect(ally_row != null and ally_row.visible, "first ally row visible in fixed HP panel")
		if ally_row != null:
			await _tap_control(ally_row)
			await settle(2)
			ui_expect(is_instance_valid(prepared.battle_ui.selected) and prepared.battle_ui.selected == game.monster_units[0], "tapping ally row selects that monster")

		# Check typography / zero overlap / zero clipping across locales & scales
		for loc in languages:
			for sc in scales:
				current_locale = loc
				current_scale = sc
				LanguageSettings.set_locale(loc, false)
				UISettings.set_text_scale(sc, false)
				prepared.battle_ui.refresh()
				await settle(2)
				census(panel, "fixed_hp_%s_%s" % [loc, str(sc)])
				if power_bar != null:
					ui_expect(not panel.get_global_rect().grow(-1.0).intersects(power_bar.get_global_rect().grow(-1.0)), "no overlap with DemonPowerBar %s %s" % [loc, str(sc)])

	battle.finish_combat(true, "v153 hotfix verification")
	await settle(2)
