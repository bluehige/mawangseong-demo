extends "res://tools/tests/V140Stage4Test.gd"

func run() -> void:
	for flag in ["1","2","5","6","7","10"]:
		ProjectSettings.set_setting("debug/approved_map_step"+flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	check_chatter_catalog()
	await check_settings_toggle()
	await check_wandering_and_bubbles()
	await release()
	write_json("res://tmp/v150_stage6/checks.json", {"checks": checks, "failures": failures})
	print("V150_STAGE6 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_chatter_catalog() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v150_castle_chatter.json"))
	expect(not data.is_empty() and data.has("solo") and data.has("pairs"), "castle chatter JSON parses cleanly")
	var solo: Dictionary = data.get("solo", {})
	for sp in ["slime","goblin","imp","kobold_scout","spore_healer","stone_sentinel","war_drummer","moon_tracker","mimic_porter","_default"]:
		expect(solo.has(sp) and solo[sp] is Array and not solo[sp].is_empty(), "solo chatter exists for " + sp)
	for list in solo.values():
		for entry in list:
			expect(str(entry.get("ko","")).length() <= 34, "solo ko <= 34: " + str(entry.get("ko","")))
			expect(str(entry.get("en","")).length() <= 72, "solo en <= 72: " + str(entry.get("en","")))
			expect(str(entry.get("zh_CN","")).length() <= 34, "solo zh_CN <= 34: " + str(entry.get("zh_CN","")))
	expect(data.get("pairs", []).size() >= 5, "at least 5 duo chatter pairs authored")
	for pair_row in data.get("pairs", []):
		for entry in pair_row.get("lines", []):
			expect(str(entry.get("ko","")).length() <= 34, "pair ko <= 34")
			expect(str(entry.get("en","")).length() <= 72, "pair en <= 72")
			expect(str(entry.get("zh_CN","")).length() <= 34, "pair zh_CN <= 34")

func check_settings_toggle() -> void:
	expect(UISettings.castle_chatter_enabled == true, "castle_chatter_enabled defaults true")
	UISettings.set_castle_chatter_enabled(false, false)
	var snap := UISettings.snapshot()
	expect(bool(snap.get("castle_chatter_enabled", true)) == false, "snapshot records false")
	UISettings.set_castle_chatter_enabled(true, false)
	UISettings.apply_snapshot(snap, false)
	expect(UISettings.castle_chatter_enabled == false, "apply_snapshot restores false")
	UISettings.set_castle_chatter_enabled(true, false)

	quiet_new_game(); GameState.day = 7
	game._set_screen("management", false); await settle(3)
	game._open_settings_screen()
	await settle(4)
	var opt := game.ui_layer.find_child("CastleChatterOption", true, false) as OptionButton
	expect(opt != null and opt.is_visible_in_tree(), "Settings display category shows CastleChatterOption (found=%s visible=%s)" % [str(opt != null), str(opt.is_visible_in_tree() if opt != null else false)])
	if opt != null:
		opt.get_popup().id_pressed.emit(1)
		await settle(2)
		expect(UISettings.castle_chatter_enabled == false, "CastleChatterOption toggles off")
		game._reset_settings_category()
		await settle(2)
		expect(UISettings.castle_chatter_enabled == true, "Display reset restores castle chatter on")
	game._close_settings_screen(); await settle(2)

func check_wandering_and_bubbles() -> void:
	quiet_new_game(); GameState.day = 7
	UISettings.set_castle_chatter_enabled(true, false)
	game._set_screen("title", false); await settle(2)
	game._set_screen("management", false); await settle(4)
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	var mui = view.monster_ui
	mui.set_mode("place"); mui.auto_place(); await settle(3)
	var assign_before: Dictionary = mui.assignments.duplicate(true)
	expect(mui.units.size() >= 2, "management deploys defenders before wandering check")

	for _i in range(60):
		mui.step_castle_life(0.1)
	await settle(3)
	expect(mui.assignments == assign_before, "wandering never alters defender assignments")
	expect(mui._chatter_bubbles.size() <= 2, "at most 2 chatter bubbles active at once")
	var max_dist := 0.0
	for id in mui.units:
		var node: Node2D = mui.units[id]
		var home: Vector2 = mui._home_positions.get(id, node.position)
		max_dist = maxf(max_dist, node.position.distance_to(home))
	expect(max_dist <= 16.0 and max_dist > 0.5, "defenders wander gently within 16px (%f)" % max_dist)

	# Verify bubbles across all 3 locales keep MOUSE_FILTER_IGNORE and fit text height
	var first_id: String = str(mui.units.keys()[0])
	for loc in ["ko", "en", "zh_CN"]:
		LanguageSettings.set_locale(loc, false)
		var bubble: Control = mui.spawn_chatter_for_test(first_id)
		await settle(2)
		expect(bubble != null and bubble.mouse_filter == Control.MOUSE_FILTER_IGNORE, "bubble ignores mouse input " + loc)
		var lbl := bubble.get_node_or_null("ChatterText") as Label
		expect(lbl != null and lbl.mouse_filter == Control.MOUSE_FILTER_IGNORE, "bubble label ignores mouse input " + loc)
		if lbl != null:
			var lh: float = float(lbl.get_line_count() * lbl.get_line_height())
			expect(lh <= lbl.size.y + 4.0, "bubble label fits height " + loc)
	LanguageSettings.set_locale("ko", false)

	# Verify chatter hides when dragging or disabled
	mui.drag_id = first_id
	mui.step_castle_life(0.1)
	expect(mui._chatter_bubbles.is_empty(), "bubbles clear when starting defender drag")
	mui.drag_id = ""
	mui.spawn_chatter_for_test(first_id)
	UISettings.set_castle_chatter_enabled(false, false)
	mui.step_castle_life(0.1)
	expect(mui._chatter_bubbles.is_empty(), "bubbles clear when setting is off")
	UISettings.set_castle_chatter_enabled(true, false)
	await settle(15)
