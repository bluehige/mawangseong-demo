extends "res://tools/tests/V140Stage4Test.gd"

const GradeProg = preload("res://scripts/map_builder/ApprovedGradeProgression.gd")
const Members = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")
const Recruits = preload("res://scripts/map_builder/ApprovedRecruitment.gd")

const SAMPLE_DAYS := [1, 7, 12, 15, 18, 23, 30]
const EXPERIMENT_DAYS := [12, 15, 18, 23, 30]
const SEEDS := [1501, 1502, 1503]

class FastBattle extends "res://scripts/game/ApprovedBattleController.gd":
	func call_deferred_result(_win: bool, _reason: String) -> void:
		pass

var report: Dictionary = {"matrix": {}, "economy": {}, "placement_experiment": {}}
var _layout_cache: Dictionary = {}
var _shared_view: Control

func run() -> void:
	for flag in ["1","2","5","6","7","10"]:
		ProjectSettings.set_setting("debug/approved_map_step"+flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	UISettings.set_skill_cutscene_policy("off", false)
	UISettings.set_reduce_combat_effects(true, false)
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	check_economy_curve()
	quiet_new_game(); game._set_screen("management", false); await settle(2)
	_shared_view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	if _shared_view != null:
		_shared_view.set_physics_process(false)
	if "diag=true" in OS.get_cmdline_user_args():
		var diag_log: Array = []
		for d in [23, 30]:
			var res: Dictionary = await _simulate_one_battle(d, "normal", 1501, "default_building", true, diag_log)
			diag_log.append({"summary_day": d, "result": res})
			print("DIAG_DONE DAY=", d, " ", JSON.stringify(res))
		write_json("res://tmp/v150_stage7/diag.json", {"events": diag_log})
		_shared_view = null
		game._set_screen("title", false); await settle(6)
		await release()
		get_tree().quit(0)
		return
	await run_difficulty_matrix()
	await run_placement_experiment()
	_shared_view = null
	game._set_screen("title", false); await settle(6)
	await release()
	write_json("res://tmp/v150_stage7/experiment.json", report)
	print("V150_STAGE7 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_economy_curve() -> void:
	var waves: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/waves.json"))
	for diff in ["easy", "normal", "hard"]:
		GameState.reset()
		GameState.difficulty = diff
		var g_start: int = Difficulty.amount(1245, diff, "starting_resources")
		var gold_cum := g_start
		var inf_cum: int = 620
		var typical_build_spend := 400
		for d in range(1, 16):
			gold_cum += Difficulty.amount(32, diff, "income")
			inf_cum += Difficulty.amount(15, diff, "income")
			var wlist: Array = waves.get("day_%d" % d, [])
			for grp in wlist:
				var eid := str(grp.get("enemy_id", "explorer"))
				var cnt := int(grp.get("count", 1))
				var e_def: Dictionary = DataRegistry.enemy(eid)
				inf_cum += int(e_def.get("infamy_reward", 6)) * cnt
				gold_cum += Difficulty.amount(18, diff, "kill_gold", d) * cnt
		var gold_net := gold_cum - typical_build_spend
		report.economy[diff] = {"day15_gross_gold": gold_cum, "day15_net_gold": gold_net, "day15_infamy": inf_cum}
		expect(gold_net >= 720 and inf_cum >= 720, "Stage 02 720 gold & infamy affordable by DAY 15 on " + diff + " (net_g=%d, inf=%d)" % [gold_net, inf_cum])

func _configure_campaign_for_day(day: int, diff: String) -> void:
	GameState.reset()
	GameState.difficulty = diff
	GameState.day = day
	GameState.onboarding_complete = true
	game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
	game.onboarding_enabled = false
	game.tutorial_gate_enabled = false
	game.tutorial_manager.active = false
	game.story_feature_enabled = false
	game.facility_disables_this_battle = 0
	game.treasure_gold_stolen_this_battle = 0
	game.thieves_spawned_this_battle = 0
	game.engineers_spawned_this_battle = 0
	game.engineer_targeted_facility_rooms.clear()
	game.battle_contribution_stats.clear()
	game.facility_effect_stats.clear()
	game.rewards_pending = {"gold": 0, "mana": 0, "food": 0, "infamy": 0}
	game.campaign_chapter_one_clear = day >= 12
	game.campaign_stage_two_prepared = day >= 14
	game.campaign_chapter_two_started = day >= 12
	game.campaign_stage_two_upgrade_funded = day >= 15
	game.campaign_stage_two_unlock_ready = day >= 15
	game.campaign_chapter_three_clear = day >= 20
	game.campaign_final_upgrade_ready = day >= 27
	game.first_promotion_completed = day >= 12
	game.monster_roster.clear()
	var lvl := clampi(1 + int(float(day) * 0.65), 1, 15)
	for sp in DataRegistry.monsters:
		game.monster_roster[sp] = {"level": lvl, "exp": 0, "bond": clampi(day * 4, 10, 100), "room": "barracks", "selected_traits": [], "promotion_id": "", "promotion_stage": 0, "unlocked_memory_ids": []}
	if day >= 6:
		for sp in ["slime", "goblin", "imp", "orc", "mimic_porter", "gargoyle"]:
			if not game.monster_roster.has(sp): continue
			var specs: Array = game._specializations_for_monster(sp)
			if not specs.is_empty():
				game._choose_early_specialization(sp, str(specs[0].get("id", "")), false)
	var promo_budget := 3 if day >= 25 else 2 if day >= 20 else 1 if day >= 12 else 0
	var promo_done := 0
	for sp in ["slime", "imp", "goblin", "orc"]:
		if promo_done >= promo_budget: break
		if not game.monster_roster.has(sp): continue
		for rule in game._evolution_rules_for_monster(sp):
			var rid := str(rule.get("id", ""))
			if rid != "" and int(rule.get("unlock_day", 99)) <= day:
				game.monster_roster[sp]["promotion_id"] = rid
				game.monster_roster[sp]["promotion_stage"] = int(rule.get("stage", 1))
				game.monster_roster[sp]["role_tag"] = str(rule.get("role_tag", ""))
				if rid == "kobold_scout_thousand_tracks": game.monster_roster[sp]["defense_enabled"] = true
				promo_done += 1
				break
	game._normalize_monster_roster_legacy_fields()

func _layout_for_day(day: int) -> Dictionary:
	if _layout_cache.has(day):
		return _layout_cache[day].duplicate(true)
	var base := Facilities.initial(game, "F")
	base.resources.gold = 3000
	base.resources.mana = 500
	base.resources.food = 40
	var adv := GradeProg.advance(game, base, {}, day)
	var layout: Dictionary = adv.layout if adv.get("ok", false) else base
	layout.day = day
	layout["decorations"] = []
	if not layout.has("food_state") or not (layout["food_state"] is Dictionary):
		layout["food_state"] = GameState.Food.migrate({}, day)
	if day >= 6:
		var sites: Array = Facilities.Layout.read(str(layout.grade)).buildings.duplicate(true)
		var priority := ["ward_core", "barracks", "recovery_nest", "watchtower", "bait_treasure"]
		sites.sort_custom(func(a, b): return priority.find(a.get("kind", a.id)) < priority.find(b.get("kind", b.id)))
		for hint in sites:
			if hint.fixed: continue
			var present := false
			for b in layout.buildings:
				if b.get("plan_site_id", b.id) == hint.id or (b.kind == hint.get("kind", hint.id) and b.rect.position == Vector2i(hint.rect[0], hint.rect[1])):
					present = true; break
			if present: continue
			var next := Facilities.preview(layout, hint.get("kind", hint.id), Vector2i(hint.rect[0], hint.rect[1]))
			if next.get("ok", false):
				layout = next
	var max_lvl := 3 if day >= 22 else 2 if day >= 12 else 1
	for target_lvl in range(2, max_lvl + 1):
		for b in layout.buildings.duplicate(true):
			if b.fixed or int(b.level) >= target_lvl: continue
			var up := Facilities.upgrade(layout, b.id)
			if up.get("ok", false):
				layout = up
	layout = Facilities.rebuild(layout)
	_layout_cache[day] = layout.duplicate(true)
	return layout

func _assignments_for_pattern(view, pattern: String, day: int) -> Dictionary:
	var s: Dictionary = view.placement
	var members: Dictionary = view.monster_ui.members
	var unlocked: Array = view.monster_ui.unlocked()
	var income: int = GameState.effective_food_income(day)
	if pattern == "default_building":
		return Members.recommend(s, members, unlocked, income, game.monster_roster)
	var sorted_ids: Array = unlocked.duplicate()
	sorted_ids.sort_custom(func(a, b): return int(members[a].upkeep) > int(members[b].upkeep))
	var ent: Vector2i = s.doors.entrance.front[0]
	var assignments := {}
	var budget := income
	var used_slots := {}
	if pattern == "front_close":
		var candidates: Array = []
		for r in Members.valid_road_cells(s):
			candidates.append({"target": {"road": [r.x, r.y]}, "cell": r})
		for b in s.buildings:
			for slot in range(s.defense_points[b.id].size()):
				candidates.append({"target": {"building": b.id, "slot": slot}, "cell": s.defense_points[b.id][slot]})
		candidates.sort_custom(func(a, b): return Vector2(a.cell).distance_squared_to(Vector2(ent)) < Vector2(b.cell).distance_squared_to(Vector2(ent)))
		var idx := 0
		for id in sorted_ids:
			var up := int(members[id].upkeep)
			if budget < up or idx >= candidates.size(): continue
			assignments[id] = candidates[idx].target
			budget -= up
			idx += 1
		return assignments
	# road_free_placement: frontline melee/tanks on mid-route road chokepoints, ranged/support in buildings
	var route_cells: Array = []
	var valid_roads := Members.valid_road_cells(s)
	var throne_cell: Vector2i = s.doors.throne.front[0]
	for r in valid_roads:
		route_cells.append(r)
	route_cells.sort_custom(func(a, b): return Vector2(a).distance_to(Vector2(ent)) < Vector2(b).distance_to(Vector2(ent)))
	var mid_idx := maxi(0, route_cells.size() / 3)
	var road_cursor := mid_idx
	var b_candidates: Array = []
	for b in s.buildings:
		if b.kind in ["entrance", "throne"]: continue
		for slot in range(s.defense_points[b.id].size()):
			b_candidates.append({"building": b.id, "slot": slot})
	var b_idx := 0
	for id in sorted_ids:
		var up := int(members[id].upkeep)
		if budget < up: continue
		var sp := str(members[id].species_id)
		var is_melee: bool = (sp in Members.TANKS or sp == "goblin" or sp == "kobold_scout" or sp == "mimic_porter")
		if is_melee and road_cursor < route_cells.size():
			var rc: Vector2i = route_cells[road_cursor]
			assignments[id] = {"road": [rc.x, rc.y]}
			road_cursor += 1
			budget -= up
		elif b_idx < b_candidates.size():
			assignments[id] = b_candidates[b_idx]
			b_idx += 1
			budget -= up
		elif road_cursor < route_cells.size():
			var rc2: Vector2i = route_cells[road_cursor]
			assignments[id] = {"road": [rc2.x, rc2.y]}
			road_cursor += 1
			budget -= up
	return assignments

func _simulate_one_battle(day: int, diff: String, s_val: int, pattern: String, diag: bool = false, diag_log: Array = []) -> Dictionary:
	seed(s_val)
	_configure_campaign_for_day(day, diff)
	var view := _shared_view
	view.placement = _layout_for_day(day)
	view.monster_ui.joined = Recruits.eligible(game, view.monster_ui.members, day)
	view.monster_ui.food_income = GameState.effective_food_income(day)
	view.monster_ui.assignments = _assignments_for_pattern(view, pattern, day)
	if diag:
		var asg_rows: Array = []
		var up_tot := 0
		for id in view.monster_ui.assignments:
			var m: Dictionary = view.monster_ui.members[id]
			up_tot += int(m.upkeep)
			var c: Vector2i = Members.cell(view.placement, view.monster_ui.assignments[id])
			asg_rows.append({"id": id, "species": m.species_id, "upkeep": m.upkeep, "target": view.monster_ui.assignments[id], "cell": [c.x, c.y]})
		diag_log.append({"day": day, "unlocked": view.monster_ui.unlocked().size(), "income": GameState.effective_food_income(day), "upkeep_spent": up_tot, "assignments": asg_rows})
	var b := FastBattle.new()
	b.combat_feel_enabled = false
	view.battle = b
	view.finish_pending = false
	b.begin(view)
	game.combat_paused = false
	game.combat_speed = 1.0
	for u in game.monster_units:
		u.set_physics_process(false)
	var hp_start := GameState.demon_lord_hp
	var steps := 0
	var next_snap := 15.0
	while b.running and game.combat_time < 200.0 and steps < 2100:
		steps += 1
		b.physics_process(0.1)
		for u in game.monster_units + game.enemy_units:
			if is_instance_valid(u) and u.is_alive() and u.is_inside_tree():
				u._physics_process(0.1)
		if diag and (game.combat_time >= next_snap or not b.running):
			next_snap += 15.0
			var ms: Array = []
			for u in game.monster_units:
				if is_instance_valid(u) and u.is_alive():
					var uc: Vector2i = b.map.cell(u.position)
					ms.append({"id": u.unit_id, "hp": u.hp, "cell": [uc.x, uc.y], "state": u.tactical_state})
			var es: Array = []
			for u in game.enemy_units:
				if is_instance_valid(u) and u.is_alive():
					var ec: Vector2i = b.map.cell(u.position)
					es.append({"id": u.unit_id, "hp": u.hp, "cell": [ec.x, ec.y], "goal": u.goal_room, "state": u.tactical_state})
			diag_log.append({"day": day, "t": snappedf(game.combat_time, 0.1), "throne_hp": GameState.demon_lord_hp, "alive_m": ms, "alive_e": es})
	var unfinished: bool = b.running
	var won := false
	var dur: float = float(game.combat_time)
	var gold_stolen: int = int(game.treasure_gold_stolen_this_battle)
	var disables: int = int(game.facility_disables_this_battle)
	var throne_dmg := hp_start - GameState.demon_lord_hp
	if unfinished:
		b.finish_combat(false, "timeout")
	else:
		won = bool(b.last_result.get("win", false))
	b.dispose_mobile_presentation()
	if is_instance_valid(b.effects_home) and game.effect_root.get_parent() != b.effects_home:
		game.effect_root.reparent(b.effects_home, false)
		game.effect_root.position = Vector2.ZERO
	for tw in b.active_combat_tweens:
		if tw != null and tw.is_valid(): tw.kill()
	b.active_combat_tweens.clear()
	game.combat_scene = b.original_controller
	game.graph = b.original_graph
	game.rooms = b.original_rooms
	game.monster_units.clear()
	game.enemy_units.clear()
	game.selected_unit = null
	game.current_screen = Constants.SCREEN_MANAGEMENT
	view.battle = null
	view.finish_pending = false
	await get_tree().process_frame
	return {"win": won, "unfinished": unfinished, "duration": dur, "throne_damage": throne_dmg, "throne_hp": GameState.demon_lord_hp, "gold_stolen": gold_stolen, "facility_disables": disables}

func run_difficulty_matrix() -> void:
	for day in SAMPLE_DAYS:
		var t0 := Time.get_ticks_msec()
		var day_row := {}
		for diff in ["easy", "normal", "hard"]:
			var wins := 0
			var unfinished := 0
			var sum_dur := 0.0
			var sum_hp := 0.0
			var sum_dmg := 0.0
			var sum_stolen := 0.0
			var sum_disables := 0.0
			for sv in SEEDS:
				var res: Dictionary = await _simulate_one_battle(day, diff, sv, "default_building")
				if res.win: wins += 1
				if res.unfinished: unfinished += 1
				sum_dur += float(res.duration)
				sum_hp += float(res.throne_hp)
				sum_dmg += float(res.throne_damage)
				sum_stolen += float(res.gold_stolen)
				sum_disables += float(res.facility_disables)
			var n := float(SEEDS.size())
			day_row[diff] = {"win_rate": wins / n, "avg_duration": sum_dur / n, "avg_throne_hp": sum_hp / n, "avg_throne_damage": sum_dmg / n, "avg_gold_stolen": sum_stolen / n, "avg_disables": sum_disables / n, "unfinished": unfinished}
			expect(unfinished == 0, "DAY %d %s finished cleanly within 200s" % [day, diff])
			report.matrix["day_%d" % day] = day_row
			write_json("res://tmp/v150_stage7/experiment.json", report)
		expect(float(day_row.normal.avg_duration) <= 120.0, "DAY %d normal avg duration <= 120s (%.1fs)" % [day, float(day_row.normal.avg_duration)])
		expect(float(day_row.normal.win_rate) >= 0.66, "DAY %d normal clearable without extras (win_rate=%.2f)" % [day, float(day_row.normal.win_rate)])
		expect(float(day_row.easy.win_rate) + 0.001 >= float(day_row.normal.win_rate) and float(day_row.normal.win_rate) + 0.001 >= float(day_row.hard.win_rate), "DAY %d difficulty win order easy >= normal >= hard" % day)
		print("MATRIX DAY ", day, " (", Time.get_ticks_msec() - t0, "ms) ", JSON.stringify(day_row))

func run_placement_experiment() -> void:
	for day in EXPERIMENT_DAYS:
		var t0 := Time.get_ticks_msec()
		var day_exp := {}
		var m_norm: Dictionary = report.matrix.get("day_%d" % day, {}).get("normal", {})
		for pattern in ["front_close", "default_building", "road_free_placement"]:
			if pattern == "default_building" and not m_norm.is_empty():
				day_exp[pattern] = {"win_rate": m_norm.win_rate, "avg_duration": m_norm.avg_duration, "avg_throne_damage": m_norm.avg_throne_damage, "avg_gold_stolen": m_norm.avg_gold_stolen, "avg_disables": m_norm.avg_disables}
				report.placement_experiment["day_%d" % day] = day_exp
				write_json("res://tmp/v150_stage7/experiment.json", report)
				continue
			var wins := 0
			var sum_dur := 0.0
			var sum_throne_dmg := 0.0
			var sum_stolen := 0.0
			var sum_disables := 0.0
			for sv in SEEDS:
				var res: Dictionary = await _simulate_one_battle(day, "normal", sv, pattern)
				if res.win: wins += 1
				sum_dur += float(res.duration)
				sum_throne_dmg += float(res.throne_damage)
				sum_stolen += float(res.gold_stolen)
				sum_disables += float(res.facility_disables)
			var n := float(SEEDS.size())
			day_exp[pattern] = {"win_rate": wins / n, "avg_duration": sum_dur / n, "avg_throne_damage": sum_throne_dmg / n, "avg_gold_stolen": sum_stolen / n, "avg_disables": sum_disables / n}
			report.placement_experiment["day_%d" % day] = day_exp
			write_json("res://tmp/v150_stage7/experiment.json", report)
		print("EXPERIMENT DAY ", day, " (", Time.get_ticks_msec() - t0, "ms) ", JSON.stringify(day_exp))
