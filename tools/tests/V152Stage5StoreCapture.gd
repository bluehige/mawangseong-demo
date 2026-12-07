extends "res://tools/tests/V140Stage4Test.gd"

const CampaignModeScript = preload("res://scripts/systems/campaign/CampaignModeService.gd")
const FrontServiceScript = preload("res://scripts/systems/fronts/FrontCampaignService.gd")
const CastleHeartScript = preload("res://scripts/systems/hearts/CastleHeartService.gd")
const Members = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")
const Grade = preload("res://scripts/map_builder/ApprovedGradeProgression.gd")

var capture_locale := "ko"
var capture_platform := "pc"
var out_dir := "res://tmp/v152_stage5_capture"
var orig_lang: Dictionary = {}
var orig_ui: Dictionary = {}
var orig_history: Dictionary = {}
var saved_shots: Array[String] = []


func _save_shot(filename: String) -> void:
	await settle(4)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if img.get_size() != Vector2i(1920, 1080):
		img.resize(1920, 1080, Image.INTERPOLATE_LANCZOS)
	var target_path := out_dir.path_join(filename)
	var abs_dir := ProjectSettings.globalize_path(target_path.get_base_dir()) if target_path.begins_with("res://") or target_path.begins_with("user://") else target_path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var save_path := ProjectSettings.globalize_path(target_path) if target_path.begins_with("res://") or target_path.begins_with("user://") else target_path
	var err := img.save_png(save_path)
	expect(err == OK, "saved store shot %s (%s)" % [filename, save_path])
	saved_shots.append(save_path)


func run() -> void:
	orig_lang = LanguageSettings.snapshot()
	orig_ui = UISettings.snapshot()
	orig_history = TutorialGuidanceHistory.snapshot()

	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("locale="):
			capture_locale = arg.trim_prefix("locale=")
		elif arg.begins_with("platform="):
			capture_platform = arg.trim_prefix("platform=")
		elif arg.begins_with("out_dir="):
			out_dir = arg.trim_prefix("out_dir=")

	for flag in ["1", "2", "5", "6", "7", "10"]:
		ProjectSettings.set_setting("debug/approved_map_step" + flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)

	await spawn()
	if is_instance_valid(AchievementService.toast):
		AchievementService.toast.hide()

	var win := get_window()
	win.mode = Window.MODE_WINDOWED
	win.borderless = true
	win.position = Vector2i(0, 0)
	win.size = Vector2i(1920, 1080)
	await settle(5)

	game.set_process(false)
	game.set_physics_process(false)
	if game.start_flow != null:
		game.start_flow.set_process(false)

	LanguageSettings.set_locale(capture_locale, false)
	UISettings.set_text_scale(1.0, false)
	UISettings.set_tutorial_guidance_level(UISettings.TUTORIAL_GUIDANCE_OFF, false)
	UISettings.set_castle_chatter_enabled(true, false)

	await _capture_01_demon_powers_battle()
	await _capture_02_telegraph_counter()
	await _capture_03_road_traps_synergy()
	await _capture_04_castle_life_decorations()
	await _capture_05_endings_archive_e18()
	await _capture_06_cycle_hearts_extension()

	TutorialGuidanceHistory.apply_snapshot(orig_history, false)
	UISettings.apply_snapshot(orig_ui, false)
	LanguageSettings.apply_snapshot(orig_lang, false)
	await release()

	print("V152_STORE_CAPTURE locale=%s platform=%s checks=%d failures=%s shots=%d" % [capture_locale, capture_platform, checks, str(failures), saved_shots.size()])
	get_tree().quit(0 if failures.is_empty() and saved_shots.size() == 6 else 1)


func _prepare_grade_e_cycle2_management(day_val: int = 15, gold_val: int = 2400, mana_val: int = 340) -> Control:
	quiet_new_game()
	GameState.onboarding_complete = true
	game.onboarding_enabled = false
	GameState.day = day_val
	GameState.gold = gold_val
	GameState.infamy = 1400
	GameState.mana = mana_val
	GameState.food = 18
	game.campaign_cycle_index = 2
	game.first_promotion_completed = true
	game.campaign_chapter_one_clear = true
	game.campaign_stage_two_prepared = true
	game.campaign_chapter_two_started = true
	game.campaign_stage_two_unlock_ready = true
	game.campaign_stage_two_upgrade_funded = true
	game.campaign_stage_two_upgrade_paid = true

	game.update3_profile = FrontServiceScript.default_update3_profile()
	game.update3_profile["fronts"]["unlocked"] = [FrontServiceScript.HERO_FRONT_ID, FrontServiceScript.HOLY_FRONT_ID, FrontServiceScript.GUILD_FRONT_ID]
	game.update3_profile["fronts"]["invitation_pending"] = false
	game.update3_profile["duo_links"]["unlocked"] = DataRegistry.update3_duo_links.keys()
	game.update3_active_run = FrontServiceScript.new_cycle_active_run(2)
	var fr := FrontServiceScript.select_front(game.update3_profile, game.update3_active_run, FrontServiceScript.HERO_FRONT_ID, DataRegistry.update3_fronts)
	game.update3_profile = fr.get("profile", game.update3_profile).duplicate(true)
	game.update3_active_run = fr.get("active_run", game.update3_active_run).duplicate(true)
	var hr := CastleHeartScript.select_heart(game.update3_profile, game.update3_active_run, "heart_stonebone", DataRegistry.update3_castle_hearts)
	game.update3_profile = hr.get("profile", game.update3_profile).duplicate(true)
	game.update3_active_run = hr.get("active_run", game.update3_active_run).duplicate(true)
	game.update3_active_run["heart"]["awakened"] = true
	game.update3_active_run["heart"]["charge"] = 100
	game.update3_active_run["heart"]["chamber_spawned"] = true
	game.update3_active_run["heart"]["chamber_max_hp"] = 420
	game.update3_active_run["heart"]["chamber_hp"] = 420
	game.update3_active_run["equipped_duo_links"] = ["duo_slime_goblin"]
	game.update3_active_run["duo_link_loadout_confirmed"] = true

	game.update4_profile = CampaignModeScript.default_profile()
	game.update4_profile["campaign_modes"]["update3_any_front_cleared"] = true
	game.update4_profile["campaign_modes"]["council_season_unlocked"] = true
	game.update4_active_run = CampaignModeScript.new_cycle_active_run()

	for sp in ["slime", "goblin", "imp", "kobold_scout", "spore_healer"]:
		if game.monster_roster.has(sp):
			game.monster_roster[sp]["level"] = 7
			game.monster_roster[sp]["bond"] = 60

	if game.start_flow != null:
		game.start_flow.fresh = false
		game.start_flow.guide_step = 5
		game.start_flow.command_seen = true

	game._set_screen(Constants.SCREEN_MANAGEMENT, false)
	await settle(3)
	var ev_overlay: Node = game.ui_layer.get_node_or_null("Update3EventChoiceOverlay")
	if ev_overlay != null:
		ev_overlay.queue_free()
		await settle(1)
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	var layout := Facilities.initial(game, "E")
	layout.day = day_val
	layout.stage = 2
	layout.resources = {"gold": gold_val, "mana": mana_val, "food": 18}
	layout["food_state"] = GameState.food_state.duplicate(true)
	view.placement = Facilities.rebuild(layout)
	view.render_map()
	view.update_wallet()
	return view


func _main_route_cells(view) -> Array:
	var ent: Vector2i = view.placement.doors.entrance.front[0]
	var throne: Dictionary = Facilities.building(view.placement, "throne")
	var thr_cell: Vector2i = throne.rect.position + Vector2i(1, 1)
	if not view.placement.defense_points.get("throne", []).is_empty():
		thr_cell = view.placement.defense_points["throne"][0]
	var valid: Array = Members.valid_road_cells(view.placement)
	var valid_set := {}
	for c in valid:
		valid_set[c] = true
	var out: Array = []
	for c in view.placement.road_cells:
		if valid_set.has(c):
			out.append(c)
	out.sort_custom(func(a: Vector2i, b: Vector2i):
		var da := absi(a.x - ent.x) + absi(a.y - ent.y)
		var db := absi(b.x - ent.x) + absi(b.y - ent.y)
		if da != db:
			return da < db
		return a.y < b.y)
	return out


func _place_mixed_defenders_and_props(view) -> void:
	var roads := _main_route_cells(view)
	var members := Members.roster(game)
	var unlocked: Array = view.monster_ui.unlocked()
	var assigns: Dictionary = {}
	var built: Dictionary = view.placement.duplicate(true)
	# Add a recovery nest + watchtower if slots allow, plus traps & decorations
	for site in [Vector2i(8, 0), Vector2i(13, 0)]:
		var p1 := Facilities.preview(built, "recovery_nest", site)
		if bool(p1.get("ok", false)):
			built = p1
			break
	for site in [Vector2i(1, 8), Vector2i(2, 10), Vector2i(14, 10)]:
		var p2 := Facilities.preview(built, "watchtower", site)
		if bool(p2.get("ok", false)):
			built = p2
			break
	# Traps along road
	if roads.size() >= 10:
		for pair in [[roads[1], "sticky"], [roads[3], "push_pad"], [roads[5], "spikes"], [roads[7], "blast_mine"], [roads[9], "fear_statue"]]:
			var tp := Facilities.preview(built, str(pair[1]), pair[0])
			if bool(tp.get("ok", false)):
				built = tp
	# Decorations across floor
	var decor_ids := ["torch", "banner", "skulls", "crystal", "statue", "brazier"]
	var dims: Vector2i = Facilities.dimensions(built)
	var d_idx := 0
	for y in range(2, dims.y - 1):
		for x in range(2, dims.x - 1):
			if d_idx >= decor_ids.size() * 2:
				break
			var cell := Vector2i(x, y)
			var did: String = decor_ids[d_idx % decor_ids.size()]
			var dr := Facilities.place_decoration(built, did, cell)
			if bool(dr.get("ok", false)):
				built = dr
				d_idx += 1
	view.placement = Facilities.rebuild(built)
	view.render_map()

	# Place defenders on road and buildings
	var post_roads := _main_route_cells(view)
	var assigned_ids := []
	if post_roads.size() >= 6 and unlocked.size() >= 3:
		for i in range(mini(3, unlocked.size())):
			var mid: String = str(unlocked[i])
			var target := {"road": [post_roads[mini(post_roads.size() - 1, 2 + i * 2)].x, post_roads[mini(post_roads.size() - 1, 2 + i * 2)].y]}
			var pr := Members.put(view.placement, assigns, mid, target, members, unlocked)
			if bool(pr.get("ok", false)):
				assigns = pr.assignments
				assigned_ids.append(mid)
	for mid in unlocked:
		if assigned_ids.has(mid):
			continue
		for b in view.placement.buildings:
			var bid := str(b.id)
			var pts: Array = view.placement.defense_points.get(bid, [])
			var placed := false
			for slot_idx in range(pts.size()):
				var pr := Members.put(view.placement, assigns, str(mid), {"building": bid, "slot": slot_idx}, members, unlocked)
				if bool(pr.get("ok", false)):
					assigns = pr.assignments
					assigned_ids.append(mid)
					placed = true
					break
			if placed:
				break
	view.monster_ui.assignments = assigns
	view.monster_ui.set_mode("place")
	view.monster_ui.refresh()


func _capture_01_demon_powers_battle() -> void:
	var view = await _prepare_grade_e_cycle2_management(15, 2400, 340)
	_place_mixed_defenders_and_props(view)
	var original_controller = game.combat_scene
	game.combat_paused = false
	view.monster_ui.set_mode("battle")
	view.monster_ui.unit_layer.hide()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view)
	view.show_battle_controls()
	await settle(2)

	for u in game.monster_units:
		u.set_physics_process(false)
	var ent: Vector2i = view.battle.map.layout.doors.entrance.front[0]
	var thr: Vector2i = view.battle.map.cell(view.battle.map.center("throne"))
	var route: Array = view.battle.map.path_cells(ent, thr)
	var enemy_specs := ["explorer", "shieldbearer", "thief", "explorer"]
	for i in range(enemy_specs.size()):
		view.battle.spawn_enemy(enemy_specs[i])
		var e: Node = game.enemy_units[-1]
		e.set_physics_process(false)
		var idx := clampi(int(route.size() * (0.45 + 0.08 * i)), 1, maxi(1, route.size() - 2))
		e.position = view.battle.map.world(route[idx])
	var focus_pos: Vector2 = game.enemy_units[1].position if game.enemy_units.size() > 1 else view.battle.map.world(route[int(route.size() * 0.5)])
	view.battle.demon_powers.cast("throne_aegis")
	view.battle.demon_powers.cast("demon_rally")
	view.battle.demon_powers.cast("dark_shockwave", focus_pos)
	await _save_shot("01_demon_powers_battle.png")

	view.battle.finish_combat(true, "Store capture 01")
	await settle(15)
	game.combat_scene = original_controller


func _capture_02_telegraph_counter() -> void:
	var view = await _prepare_grade_e_cycle2_management(15, 2400, 260)
	_place_mixed_defenders_and_props(view)
	var original_controller = game.combat_scene
	game.combat_paused = false
	view.monster_ui.set_mode("battle")
	view.monster_ui.unit_layer.hide()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view)
	view.show_battle_controls()
	await settle(2)

	for u in game.monster_units:
		u.set_physics_process(false)
	var ent: Vector2i = view.battle.map.layout.doors.entrance.front[0]
	var thr: Vector2i = view.battle.map.cell(view.battle.map.center("throne"))
	var route: Array = view.battle.map.path_cells(ent, thr)

	view.battle.spawn_enemy("explorer")
	var e_cast: Node = game.enemy_units[-1]
	e_cast.set_physics_process(false)
	e_cast.position = view.battle.map.world(route[clampi(int(route.size() * 0.42), 1, route.size() - 2)])
	view.battle.telegraphs.start_cast(e_cast, "elite_surge", Callable())
	view.battle.telegraphs.tick(1.1)
	if e_cast.health != null:
		e_cast.health.sync(0.1)

	view.battle.spawn_enemy("thief")
	var e_ctr: Node = game.enemy_units[-1]
	e_ctr.set_physics_process(false)
	e_ctr.position = view.battle.map.world(route[clampi(int(route.size() * 0.56), 1, route.size() - 2)])
	view.battle.telegraphs.start_cast(e_ctr, "thief_steal", Callable())
	view.battle.telegraphs.try_counter(e_ctr, "capture_counter")

	await _save_shot("02_telegraph_counter.png")

	view.battle.finish_combat(true, "Store capture 02")
	await settle(15)
	game.combat_scene = original_controller


func _capture_03_road_traps_synergy() -> void:
	var view = await _prepare_grade_e_cycle2_management(15, 2400, 260)
	_place_mixed_defenders_and_props(view)
	view.monster_ui.set_mode("build")
	view.set_build_filter("trap")
	await settle(2)

	# Find sticky trap and place blast_mine preview on an adjacent valid dry road cell
	var sticky_cell := Vector2i(-1, -1)
	for t in view.placement.traps:
		if str(t.get("kind", "")) == "sticky":
			sticky_cell = Vector2i(int(t.cell[0]), int(t.cell[1]))
			break
	var preview_cell := Vector2i(-1, -1)
	if sticky_cell != Vector2i(-1, -1):
		for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var cand: Vector2i = sticky_cell + dir
			var res := Facilities.preview(view.placement, "blast_mine", cand)
			if bool(res.get("ok", false)):
				preview_cell = cand
				break
	if preview_cell != Vector2i(-1, -1):
		view.begin_build("blast_mine")
		view.update_preview(view.screen_cell(Vector2(preview_cell) + Vector2(0.5, 0.5)))
	await _save_shot("03_road_traps_synergy.png")
	view.cancel_build()


func _capture_04_castle_life_decorations() -> void:
	var view = await _prepare_grade_e_cycle2_management(15, 2400, 260)
	_place_mixed_defenders_and_props(view)
	view.monster_ui.set_mode("build")
	view.set_build_filter("decor")
	await settle(2)
	var mui = view.monster_ui
	for _i in range(24):
		mui.step_castle_life(0.1)
	var keys: Array = mui.units.keys()
	keys.sort()
	if keys.size() >= 1:
		mui.spawn_chatter_for_test(str(keys[0]))
	if keys.size() >= 3:
		mui.spawn_chatter_for_test(str(keys[2]))
	elif keys.size() >= 2:
		mui.spawn_chatter_for_test(str(keys[1]))
	await _save_shot("04_castle_life_decorations.png")


func _capture_05_endings_archive_e18() -> void:
	quiet_new_game()
	var ids: Array[String] = game._ending_catalog_ids()
	var archive := {}
	for code in ["E00", "E05", "E12", "E18"]:
		for eid in ids:
			if str(DataRegistry.ending_rule(eid).get("catalog_code", "")) == code:
				archive[eid] = {"first_seen_cycle": 3 if code == "E18" else 1, "seen_count": 1, "last_seen_cycle": 3 if code == "E18" else 1}
	game.campaign_profile["ending_archive"] = archive
	game._set_screen(Constants.SCREEN_ENDING_ARCHIVE, false)
	await settle(3)
	if game.secondary_workspace != null:
		game.secondary_workspace.select("ending_two_floors_one_throne")
	await _save_shot("05_endings_archive_e18.png")


func _capture_06_cycle_hearts_extension() -> void:
	await _prepare_grade_e_cycle2_management(4, 500, 120)
	game._set_screen(Constants.SCREEN_HEART_SELECTION, false)
	await _save_shot("06_cycle_hearts_extension.png")
