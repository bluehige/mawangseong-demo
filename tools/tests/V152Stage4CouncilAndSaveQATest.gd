extends "res://tools/tests/V140Stage4Test.gd"

const CampaignModeScript = preload("res://scripts/systems/campaign/CampaignModeService.gd")
const FrontServiceScript = preload("res://scripts/systems/fronts/FrontCampaignService.gd")
const CastleHeartScript = preload("res://scripts/systems/hearts/CastleHeartService.gd")
const RegionRouteScript = preload("res://scripts/systems/regions/RegionRouteService.gd")
const OutpostServiceScript = preload("res://scripts/systems/outpost/OutpostService.gd")
const ExpansionServiceScript = preload("res://scripts/systems/council/CouncilExpansionService.gd")
const DecorRules = preload("res://scripts/map_builder/PlotDecorationRules.gd")
const Grade = preload("res://scripts/map_builder/ApprovedGradeProgression.gd")
const Members = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")

var suite := "pc720"
var orig_lang: Dictionary = {}
var orig_ui: Dictionary = {}
var orig_history: Dictionary = {}


func _has_hangul(s: String) -> bool:
	for i in range(s.length()):
		var c := s.unicode_at(i)
		if (c >= 0xAC00 and c <= 0xD7A3) or (c >= 0x3130 and c <= 0x318F):
			return true
	return false


func _rendered_text(node: Node, raw: String) -> String:
	if raw == "":
		return ""
	if node.has_method("can_auto_translate") and node.can_auto_translate():
		var translated := str(node.tr(raw))
		if translated != raw:
			return translated
	return LanguageSettings.ui_text(raw)


func _inside_scroll(node: Node, stop_at: Node) -> bool:
	var cur := node.get_parent()
	while cur != null and cur != stop_at:
		if cur is ScrollContainer:
			return true
		cur = cur.get_parent()
	return false


func _check_screen_tree(root: Control, tag: String, loc: String) -> void:
	expect(root != null and is_instance_valid(root) and root.is_visible_in_tree(), tag + " visible")
	if root == null or not is_instance_valid(root):
		return
	var vp := get_viewport().get_visible_rect()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for child in n.get_children():
			stack.append(child)
		if not (n is Control):
			continue
		var ctrl := n as Control
		if not ctrl.is_visible_in_tree():
			continue
		var raw_text := ""
		if ctrl is Label:
			raw_text = (ctrl as Label).text
		elif ctrl is Button:
			raw_text = (ctrl as Button).text
		elif ctrl is RichTextLabel:
			raw_text = (ctrl as RichTextLabel).text
		if raw_text != "":
			var rendered := _rendered_text(ctrl, raw_text).replace("한국어", "")
			if loc != "ko":
				expect(not _has_hangul(rendered), "%s no Hangul leak in %s (%s): %s" % [tag, loc, ctrl.name, rendered])
			if UISettings.is_mobile_input():
				expect(not rendered.contains("ESC") and not rendered.contains("[H]") and not rendered.contains("[1]"),
					"%s no PC key hint on mobile (%s): %s" % [tag, ctrl.name, rendered])
		if ctrl is BaseButton and not _inside_scroll(ctrl, root):
			var gr := ctrl.get_global_rect()
			if gr.size.x > 0.0 and gr.size.y > 0.0:
				expect(vp.grow(4.0).encloses(gr), "%s button inside viewport (%s %s in %s)" % [tag, ctrl.name, str(gr), str(vp)])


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

	await _test_multi_cycle_extension_screens()
	await _test_castle_heart_combat_activation()
	await _test_ending_catalog_and_archive_hints()
	await _test_v5_legacy_migrations_and_v152_roundtrip()

	TutorialGuidanceHistory.apply_snapshot(orig_history, false)
	UISettings.apply_snapshot(orig_ui, false)
	LanguageSettings.apply_snapshot(orig_lang, false)
	await release()

	write_json("res://tmp/v152_stage4/stage4_qa_%s.json" % suite, {
		"suite": suite,
		"mobile": UISettings.is_mobile_input(),
		"checks": checks,
		"failures": failures,
	})
	print("V152_STAGE4 ", suite, " checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)


func _seed_cycle2_front_state() -> void:
	quiet_new_game()
	game.campaign_cycle_index = 2
	GameState.day = 4
	game.update3_profile = FrontServiceScript.default_update3_profile()
	game.update3_profile["fronts"]["unlocked"] = [FrontServiceScript.HERO_FRONT_ID, FrontServiceScript.HOLY_FRONT_ID]
	game.update3_profile["fronts"]["invitation_pending"] = false
	game.update3_profile["duo_links"]["unlocked"] = DataRegistry.update3_duo_links.keys()
	game.update3_active_run = FrontServiceScript.new_cycle_active_run(2)
	var front_res := FrontServiceScript.select_front(game.update3_profile, game.update3_active_run, FrontServiceScript.HERO_FRONT_ID, DataRegistry.update3_fronts)
	game.update3_profile = front_res.get("profile", game.update3_profile).duplicate(true)
	game.update3_active_run = front_res.get("active_run", game.update3_active_run).duplicate(true)
	var heart_res := CastleHeartScript.select_heart(game.update3_profile, game.update3_active_run, "heart_stonebone", DataRegistry.update3_castle_hearts)
	game.update3_profile = heart_res.get("profile", game.update3_profile).duplicate(true)
	game.update3_active_run = heart_res.get("active_run", game.update3_active_run).duplicate(true)
	game.update4_profile = CampaignModeScript.default_profile()
	game.update4_profile["campaign_modes"]["update3_any_front_cleared"] = true
	game.update4_profile["campaign_modes"]["council_season_unlocked"] = true
	game.update4_active_run = CampaignModeScript.new_cycle_active_run()


func _seed_cycle3_council_state() -> void:
	_seed_cycle2_front_state()
	game.campaign_cycle_index = 3
	GameState.day = 4
	var mode_res := CampaignModeScript.select_mode(game.update4_profile, game.update4_active_run, CampaignModeScript.COUNCIL_MODE_ID, DataRegistry.update4_campaign_modes)
	game.update4_profile = mode_res.get("profile", game.update4_profile).duplicate(true)
	game.update4_active_run = mode_res.get("active_run", game.update4_active_run).duplicate(true)
	var reg_res := RegionRouteScript.select_region(game.update4_profile, game.update4_active_run, "region_ironbell_ravine", 4, DataRegistry.update4_regions)
	game.update4_profile = reg_res.get("profile", game.update4_profile).duplicate(true)
	game.update4_active_run = reg_res.get("active_run", game.update4_active_run).duplicate(true)
	var out_res := OutpostServiceScript.build(game.update4_profile, game.update4_active_run, "outpost_watch_nest", 4, DataRegistry.update4_outpost_types)
	game.update4_profile = out_res.get("profile", game.update4_profile).duplicate(true)
	game.update4_active_run = out_res.get("active_run", game.update4_active_run).duplicate(true)
	var exp_state: Dictionary = game.update4_active_run.get("expansion", {}).duplicate(true)
	exp_state["unlocked"] = true
	exp_state["temporary"] = false
	exp_state["rooms"] = {"crown_sanctum": "crown_sanctum", "seal_vault": "seal_vault"}
	exp_state["objective_hp"] = {"crown_sanctum": 650, "seal_vault": 500}
	game.update4_active_run["expansion"] = exp_state


func _test_multi_cycle_extension_screens() -> void:
	var scales := [1.0, 1.2] if UISettings.is_mobile_input() else [1.0]
	for loc in ["ko", "en", "zh_CN"]:
		LanguageSettings.set_locale(loc, false)
		for scale_val in scales:
			UISettings.set_text_scale(scale_val, false)
			var tag_prefix := "%s_%s_s%.1f" % [suite, loc, scale_val]

			_seed_cycle2_front_state()
			game._set_screen(Constants.SCREEN_CAMPAIGN_MODE, false)
			await settle(2)
			var mode_screen := game.ui_layer.find_child("CampaignModeSelectionScreen", true, false) as Control
			_check_screen_tree(mode_screen, tag_prefix + "_mode", loc)

			game._set_screen(Constants.SCREEN_FRONT_SELECTION, false)
			await settle(2)
			var front_screen := game.ui_layer.find_child("FrontSelectionScreen", true, false) as Control
			_check_screen_tree(front_screen, tag_prefix + "_front", loc)

			game._set_screen(Constants.SCREEN_HEART_SELECTION, false)
			await settle(2)
			var heart_screen := game.ui_layer.find_child("HeartSelectionScreen", true, false) as Control
			_check_screen_tree(heart_screen, tag_prefix + "_heart", loc)

			game._set_screen(Constants.SCREEN_DUO_LINK_LOADOUT, false)
			await settle(2)
			var duo_screen := game.ui_layer.find_child("DuoLinkLoadoutScreen", true, false) as Control
			_check_screen_tree(duo_screen, tag_prefix + "_duo", loc)

			_seed_cycle3_council_state()
			game._set_screen(Constants.SCREEN_REGION_SELECTION, false)
			await settle(2)
			var region_screen := game.ui_layer.find_child("RegionSelectionScreen", true, false) as Control
			_check_screen_tree(region_screen, tag_prefix + "_region", loc)

			game._set_screen(Constants.SCREEN_OUTPOST_MANAGEMENT, false)
			await settle(2)
			var outpost_screen := game.ui_layer.find_child("OutpostManagementScreen", true, false) as Control
			_check_screen_tree(outpost_screen, tag_prefix + "_outpost", loc)

			game._set_screen(Constants.SCREEN_EXPANSION, false)
			await settle(2)
			var exp_screen := game.ui_layer.find_child("ExpansionObjectivesScreen", true, false) as Control
			_check_screen_tree(exp_screen, tag_prefix + "_expansion", loc)

			game.records_chronicle_tab = 0
			game._set_screen(Constants.SCREEN_CHRONICLE, false)
			await settle(2)
			var chronicle := game.ui_layer.find_child("ChronicleScreen", true, false) as Control
			_check_screen_tree(chronicle, tag_prefix + "_chronicle0", loc)
			if chronicle != null and chronicle.has_method("_select_tab"):
				for tab_idx in [1, 2]:
					chronicle._select_tab(tab_idx)
					await settle(2)
					_check_screen_tree(chronicle, tag_prefix + "_chronicle%d" % tab_idx, loc)


func _test_castle_heart_combat_activation() -> void:
	LanguageSettings.set_locale("ko", false)
	UISettings.set_text_scale(1.0, false)
	TutorialGuidanceHistory.reset(false)
	_seed_cycle2_front_state()
	GameState.day = 5
	GameState.mana = 60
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
	game._set_screen(Constants.SCREEN_MANAGEMENT, false)
	await settle(3)
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	expect(view != null, "management view ready for Castle Heart battle check")
	if view == null:
		return
	view.set_physics_process(false)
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

	var heart_panel: Control = view.battle_ui.heart_panel
	var heart_button: Button = view.battle_ui.heart_button
	expect(heart_panel != null and heart_panel.is_visible_in_tree(), suite + " CastleHeartPanel visible in battle HUD")
	expect(heart_button != null and heart_button.is_visible_in_tree() and not heart_button.disabled, suite + " CombatHeartActivate ready at 100% charge")
	var vp := get_viewport().get_visible_rect()
	var hrect: Rect2 = heart_panel.get_global_rect()
	expect(vp.grow(2.0).encloses(hrect), suite + " CastleHeartPanel enclosed in viewport")
	for hud_name in ["ResourceHUD", "Minimap", "DemonPowerBar", "BattleCommandBar"]:
		var other := view.chrome.find_child(hud_name, true, false) as Control
		if other != null and other.is_visible_in_tree():
			expect(not hrect.grow(-2.0).intersects(other.get_global_rect().grow(-2.0)), suite + " CastleHeartPanel clear of " + hud_name)
	if UISettings.is_mobile_input():
		expect(heart_button.get_global_rect().size.y >= 48.0, suite + " mobile heart button touch height adequate")
		heart_button.pressed.emit()
		await settle(1)
		expect(bool(game.update3_active_run.heart.get("active_used_this_battle", false)), "mobile heart button tap activates Castle Heart")
	else:
		var key_h := InputEventKey.new()
		key_h.keycode = KEY_H
		key_h.pressed = true
		var handled: bool = view.handle_key(key_h)
		await settle(1)
		expect(handled and bool(game.update3_active_run.heart.get("active_used_this_battle", false)), "PC H hotkey activates Castle Heart")

	view.battle.finish_combat(true, "Stage4 Heart QA")
	await settle(20)
	game.combat_scene = original_controller


func _test_ending_catalog_and_archive_hints() -> void:
	quiet_new_game()
	var ids: Array[String] = game._ending_catalog_ids()
	expect(ids.size() == 23, "ending catalog has all 23 endings E00~E22 (got %d)" % ids.size())
	var seen_codes := {}
	for eid in ids:
		var code := str(DataRegistry.ending_rule(eid).get("catalog_code", ""))
		seen_codes[code] = eid
	for i in range(23):
		var expected_code := "E%02d" % i
		expect(seen_codes.has(expected_code), "ending catalog includes " + expected_code)

	var e00_id := str(seen_codes.get("E00", ""))
	game.campaign_profile["ending_archive"] = {
		e00_id: {"first_seen_cycle": 1, "seen_count": 1, "last_seen_cycle": 1},
		"ending_two_floors_one_throne": {"first_seen_cycle": 3, "seen_count": 1, "last_seen_cycle": 3},
	}

	for loc in ["ko", "en", "zh_CN"]:
		LanguageSettings.set_locale(loc, false)
		game._set_screen(Constants.SCREEN_ENDING_ARCHIVE, false)
		await settle(2)
		var notice := game.ui_layer.find_child("CampaignActionNotice", true, false) as Label
		expect(notice != null and notice.text.contains("2 / 23"), "ending archive notice shows 2 / 23 in " + loc)
		_check_screen_tree(game.ui_layer.find_child("CampaignWorkspace", true, false) as Control, "%s_%s_archive" % [suite, loc], loc)

		var ws = game.secondary_workspace
		expect(ws != null, "CampaignWorkspaceUI active for archive")
		if ws != null:
			for sample_code in ["E01", "E06", "E13", "E19"]:
				var locked_id := str(seen_codes.get(sample_code, ""))
				expect(locked_id != "", "found ending id for " + sample_code)
				ws.select(locked_id)
				await settle(1)
				var hint_text := ""
				for lbl in (game.ui_layer.find_child("CampaignChoiceDetail", true, false)).find_children("*", "Label", true, false):
					hint_text += " " + (lbl as Label).text
				expect(hint_text.strip_edges().length() > 10, "%s %s hint populated" % [loc, sample_code])
				if loc != "ko":
					expect(not _has_hangul(hint_text), "%s %s hint has no Hangul leak: %s" % [loc, sample_code, hint_text])
			ws.select("ending_two_floors_one_throne")
			await settle(1)
			var title_lbl := game.ui_layer.find_child("EndingDetailTitle", true, false) as Label
			var art := game.ui_layer.find_child("EndingDetailArt", true, false) as TextureRect
			expect(title_lbl != null and title_lbl.text.contains("E18"), "E18 detail title renders in " + loc)
			expect(art != null and art.texture != null and art.texture.resource_path.ends_with("ending_two_floors_one_throne.png"), "E18 detail illustration renders in " + loc)


func _test_v5_legacy_migrations_and_v152_roundtrip() -> void:
	LanguageSettings.set_locale("ko", false)
	UISettings.set_text_scale(1.0, false)
	var folder := "user://v152_stage4_save_%s/" % suite
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))

	# Fixture A: 1.4.0/1.4.1 Stage 02+ DAY 16 save without stage_two_upgrade_paid or decorations
	quiet_new_game()
	use_paths(folder)
	GameState.onboarding_complete = true
	game.onboarding_enabled = false
	GameState.player_name = "Stage4Legacy"
	GameState.day = 15
	game.campaign_chapter_one_clear = true
	game.campaign_stage_two_prepared = true
	game.campaign_chapter_two_started = true
	game.campaign_stage_two_unlock_ready = true
	game.campaign_stage_two_upgrade_funded = true
	game._apply_castle_evolution_for_day(15)
	game._set_screen(Constants.SCREEN_MANAGEMENT, false)
	await settle(2)
	GameState.gold = 750
	GameState.infamy = 750
	var payload_a: Dictionary = game._campaign_save_payload(Constants.SCREEN_MANAGEMENT)
	payload_a.campaign.erase("stage_two_upgrade_paid")
	if payload_a.world.has("plot_state") and payload_a.world.plot_state is Dictionary and payload_a.world.plot_state.get("layout_source") is Dictionary:
		payload_a.world.plot_state.layout_source.erase("decorations")
	game.campaign_stage_two_upgrade_paid = false
	TutorialGuidanceHistory.reset(false)
	expect(game._restore_campaign_payload(payload_a), "v1.4.0/1.4.1 DAY 15 Stage 02 payload loads cleanly")
	expect(game.campaign_stage_two_upgrade_paid and GameState.gold == 750 and GameState.infamy == 750, "legacy Stage 02 save avoids retroactive 720 charge")

	game._set_screen(Constants.SCREEN_MANAGEMENT, false)
	await settle(2)
	var view_a = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	expect(view_a != null, "Fixture A management opens")
	if view_a != null:
		view_a.set_physics_process(false)
		view_a.set_build_filter("decor")
		view_a.set_build_filter("all")
		view_a.monster_ui.set_mode("place")
		await settle(1)
		expect(not is_instance_valid(view_a.feature_guide_toast) or not view_a.feature_guide_toast.visible, "DAY 15 legacy save triggers 0 Stage 2 popup spam")

	# Fixture B: 1.4.1 excess decorations (5 torches) preserved without deletion and clamped to cap
	var snap_b: Dictionary = Facilities.snapshot(Facilities.initial(game, "F"))
	var five_torches := []
	for i in range(5):
		five_torches.append({"id": "torch", "cell": [i, 0]})
	snap_b["decorations"] = five_torches
	var restored_b: Dictionary = Facilities.restore(snap_b, Facilities.initial(game, "F"))
	expect(bool(restored_b.get("ok", false)), "v1.4.1 excess decoration snapshot restores cleanly")
	Grade.stash(game, restored_b, {})
	var session_b: Dictionary = Grade.load_session(game)
	var restored_decor_count: int = session_b.layout.get("decorations", []).size()
	var bon := DecorRules.combat_bonuses(session_b.layout.get("decorations", []))
	expect(restored_decor_count == 5, "5 legacy torches preserved without forced deletion (got %d)" % restored_decor_count)
	expect(is_equal_approx(float(bon.crit_bonus), 0.09), "excess legacy torches clamp crit_bonus to 0.09")

	# Fixture C: 1.5.1 (10501) Cycle 2 DAY 5 save -> perform v1.5.2 features -> save -> reload
	_seed_cycle2_front_state()
	var front_mode := CampaignModeScript.select_mode(game.update4_profile, game.update4_active_run, CampaignModeScript.FRONT_MODE_ID, DataRegistry.update4_campaign_modes)
	game.update4_profile = front_mode.get("profile", game.update4_profile).duplicate(true)
	game.update4_active_run = front_mode.get("active_run", game.update4_active_run).duplicate(true)
	var contract_keys: Array = DataRegistry.update2_contracts.keys()
	contract_keys.sort()
	if contract_keys.size() >= 2:
		game.selected_contract_ids.assign([str(contract_keys[0]), str(contract_keys[1])])
	game.update3_active_run["duo_link_loadout_confirmed"] = true
	game.campaign_profile["active_doctrine_id"] = str(DataRegistry.cycle_doctrine_ids()[0])
	game.campaign_profile["active_decree_id"] = str(DataRegistry.cycle_decree_ids()[0])
	game.campaign_profile["active_challenge_seal_id"] = str(DataRegistry.challenge_seal_ids()[0])
	GameState.onboarding_complete = true
	game.onboarding_enabled = false
	GameState.player_name = "Stage4Cycle2"
	GameState.day = 5
	GameState.gold = 900
	GameState.mana = 200
	game.campaign_stage_two_upgrade_paid = false
	game._set_screen(Constants.SCREEN_MANAGEMENT, false)
	await settle(3)
	var view_c = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	expect(view_c != null, "Cycle 2 management ready for 1.5.1 -> 1.5.2 round-trip")
	if view_c == null:
		return
	view_c.set_physics_process(false)
	view_c.placement.resources.gold = 900
	view_c.placement.resources.mana = 200

	# 1) Road placement via ApprovedMonsterPlacement.put
	var valid_roads: Array = Members.valid_road_cells(view_c.placement)
	var placed_road := false
	var road_target := {}
	if not valid_roads.is_empty():
		road_target = {"road": [valid_roads[0].x, valid_roads[0].y]}
		var put_res: Dictionary = Members.put(view_c.placement, view_c.monster_ui.assignments, "mon_core_pudding", road_target, Members.roster(game), view_c.monster_ui.unlocked())
		if bool(put_res.get("ok", false)):
			view_c.monster_ui.assignments = put_res.assignments
			placed_road = Members.is_road_target(view_c.monster_ui.assignments.get("mon_core_pudding", {}))
	expect(placed_road, "Cycle 2 defender placed on road cell")

	# 2) Build new trap (push_pad) on a different dry road cell
	var trap_built := false
	var road_cells: Array = view_c.placement.road_cells.keys()
	for rc in road_cells:
		if not valid_roads.is_empty() and rc == valid_roads[0]:
			continue
		if not view_c.placement.water.has(rc):
			var build_res: Dictionary = Facilities.preview(view_c.placement, "push_pad", rc)
			if bool(build_res.get("ok", false)):
				view_c.placement = build_res
				trap_built = true
				break
	expect(trap_built, "push_pad trap built on road cell")

	# 3) Place decorations (torch & statue)
	var decor_placed := 0
	for did in ["torch", "statue"]:
		var dims: Vector2i = Facilities.dimensions(view_c.placement)
		var placed_one := false
		for y in range(dims.y):
			for x in range(dims.x):
				var cell := Vector2i(x, y)
				var dres: Dictionary = Facilities.place_decoration(view_c.placement, did, cell)
				if bool(dres.get("ok", false)):
					view_c.placement = dres
					decor_placed += 1
					placed_one = true
					break
			if placed_one:
				break
	expect(decor_placed == 2, "placed torch and statue decorations (count=%d)" % decor_placed)
	view_c.update_wallet()
	GameState.gold = int(view_c.placement.resources.gold)
	GameState.mana = int(view_c.placement.resources.mana)
	Grade.stash(game, view_c.placement, view_c.monster_ui.assignments)

	# 4) Cast Demon Power in battle and finish cleanly
	var original_controller = game.combat_scene
	game.combat_paused = false
	view_c.monster_ui.set_mode("battle")
	view_c.monster_ui.unit_layer.hide()
	view_c.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view_c.battle.begin(view_c)
	view_c.show_battle_controls()
	await settle(2)
	view_c.battle.spawn_enemy("thief")
	expect(not game.enemy_units.is_empty(), "thief spawned for Cycle 2 Demon Power cast")
	if not game.enemy_units.is_empty():
		var enemy: Node = game.enemy_units[-1]
		enemy.set_physics_process(false)
		var mp_before: int = GameState.mana
		var cast_ok: bool = view_c.battle.demon_powers.cast("dark_shockwave", enemy.global_position)
		expect(cast_ok and GameState.mana < mp_before, "dark_shockwave cast spends mana in Cycle 2 battle")
	view_c.battle.finish_combat(true, "Stage4 v152 roundtrip battle")
	await settle(20)
	game.combat_scene = original_controller
	game._set_screen(Constants.SCREEN_MANAGEMENT, false)
	await settle(2)

	var mgmt_c = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	var expected_traps: int = mgmt_c.placement.get("traps", []).filter(func(t): return str(t.get("kind", "")) == "push_pad").size()
	var expected_decor: int = mgmt_c.placement.get("decorations", []).size()
	Grade.stash(game, mgmt_c.placement, mgmt_c.monster_ui.assignments)
	var expected_heart: String = str(game.update3_active_run.get("heart", {}).get("heart_id", ""))
	var expected_front: String = str(game.update3_active_run.get("front_id", ""))
	game.campaign_save_enabled = true
	game._schedule_campaign_autosave(Constants.SCREEN_MANAGEMENT)
	var saved_ok: bool = game._flush_campaign_autosave()
	expect(saved_ok, "v1.5.2 autosave flushed cleanly")
	game.campaign_save_enabled = false

	# Close and reload from fresh GameRoot
	await release()
	await spawn()
	game.set_process(false)
	game.set_physics_process(false)
	if game.start_flow != null:
		game.start_flow.set_process(false)
	use_paths(folder)
	expect(game.campaign_save_status == "valid", "reloaded v1.5.2 save valid: " + game.campaign_save_error)
	game._continue_campaign_save()
	await settle(5)
	expect(game.campaign_cycle_index == 2, "reloaded cycle remains 2")
	expect(str(game.update3_active_run.get("front_id", "")) == expected_front, "reloaded front preserved")
	expect(str(game.update3_active_run.get("heart", {}).get("heart_id", "")) == expected_heart, "reloaded heart preserved")
	var reloaded_view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	expect(reloaded_view != null, "reloaded management view ready (screen=%s, status=%s, err=%s)" % [game.current_screen, game.campaign_save_status, game.campaign_save_error])
	if reloaded_view != null:
		var got_traps: int = reloaded_view.placement.get("traps", []).filter(func(t): return str(t.get("kind", "")) == "push_pad").size()
		var got_decor: int = reloaded_view.placement.get("decorations", []).size()
		var reloaded_road := Members.is_road_target(reloaded_view.monster_ui.assignments.get("mon_core_pudding", {}))
		expect(reloaded_road, "reloaded road defender assignment preserved")
		expect(got_traps == expected_traps and got_traps >= 1, "reloaded push_pad trap preserved (%d)" % got_traps)
		expect(got_decor == expected_decor and got_decor >= 2, "reloaded decorations preserved (%d)" % got_decor)
