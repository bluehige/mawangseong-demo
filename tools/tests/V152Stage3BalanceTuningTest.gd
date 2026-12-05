extends "res://tools/tests/V150Stage7BalanceExperimentTest.gd"

const DecorRules = preload("res://scripts/map_builder/PlotDecorationRules.gd")
const AB_DAYS := [5, 10, 12, 14, 15, 18, 23, 30]

var ab_report: Dictionary = {"unit_checks": {}, "hard_ab": {}}


func _has_hangul(s: String) -> bool:
	for i in range(s.length()):
		var c := s.unicode_at(i)
		if (c >= 0xAC00 and c <= 0xD7A3) or (c >= 0x3130 and c <= 0x318F):
			return true
	return false


func run() -> void:
	for flag in ["1", "2", "5", "6", "7", "10"]:
		ProjectSettings.set_setting("debug/approved_map_step" + flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	UISettings.set_skill_cutscene_policy("off", false)
	UISettings.set_reduce_combat_effects(true, false)
	await spawn()
	game.set_process(false)
	game.set_physics_process(false)
	quiet_new_game()
	game._set_screen("management", false)
	await settle(2)
	_shared_view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	if _shared_view != null:
		_shared_view.set_physics_process(false)

	await check_stage3_tuning_units()
	await run_hard_ab_experiment()

	_shared_view = null
	game._set_screen("title", false)
	await settle(6)
	await release()
	write_json("res://tmp/v152_stage3/ab_experiment.json", ab_report)
	print("V152_STAGE3 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)


func check_stage3_tuning_units() -> void:
	quiet_new_game()
	GameState.day = 7
	var original_controller = game.combat_scene
	game._set_screen("management", false)
	await settle()
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	view.placement = Facilities.initial(game, "F")
	view.placement.day = 7
	view.placement.resources.mana = 320
	view.placement = Facilities.rebuild(view.placement)
	view.monster_ui.set_mode("place")
	view.monster_ui.auto_place()
	view.battle = FastBattle.new()
	view.battle.combat_feel_enabled = false
	view.battle.begin(view)
	game.combat_paused = true
	for u in game.monster_units:
		u.set_physics_process(false)

	var dp = view.battle.demon_powers
	expect(dp.cost("binding_veil") == 40, "binding_veil mana reduced to 40")
	expect(is_equal_approx(float(dp.definition("binding_veil").get("damage_taken_bonus", 0.0)), 0.25), "binding_veil damage_taken_bonus tuned to 0.25")
	expect(dp.cost("throne_aegis") == 50, "throne_aegis mana reduced to 50")
	expect(is_equal_approx(float(dp.definition("throne_aegis").get("ally_shield_ratio", 0.0)), 0.24), "throne_aegis ally_shield_ratio tuned to 0.24")
	view.placement.stage = 3
	expect(dp.cast("throne_aegis"), "throne_aegis casts cleanly at Stage 3")
	expect(is_equal_approx(dp.throne_damage_multiplier(), 0.5), "throne_aegis keeps 0.50 throne multiplier")

	# Check no Hangul leaks in en/zh_CN power descriptions
	for pid in dp.order():
		var desc: Dictionary = dp.definition(str(pid)).get("desc", {})
		for loc in ["en", "zh_CN"]:
			expect(not _has_hangul(str(desc.get(loc, ""))), "no Hangul leak in %s desc (%s)" % [str(pid), loc])

	# Shockwave scaling across Stages 1..4 on 1000 HP ordinary vs 1000 HP boss
	view.battle.spawn_enemy("explorer")
	var ord_enemy: Node = game.enemy_units[-1]
	ord_enemy.set_physics_process(false)
	ord_enemy.max_hp = 1000
	ord_enemy.hp = 1000

	view.battle.spawn_enemy("official_hero_leon")
	var boss_enemy: Node = game.enemy_units[-1]
	boss_enemy.set_physics_process(false)
	boss_enemy.max_hp = 1000
	boss_enemy.hp = 1000

	var ord_damages: Array = []
	var boss_damages: Array = []
	for st in [1, 2, 3, 4]:
		view.placement.stage = st
		var od: int = dp.shockwave_damage(ord_enemy)
		var bd: int = dp.shockwave_damage(boss_enemy)
		ord_damages.append(od)
		boss_damages.append(bd)
		expect(od > bd, "Stage %d ordinary shockwave damage (%d) > boss (%d) at 1000 HP" % [st, od, bd])
		if st > 1:
			expect(od > int(ord_damages[st - 2]), "shockwave damage scales strictly upward at Stage %d" % st)

	expect(Facilities.Effects.blast_damage(1) == 42 and Facilities.Effects.blast_damage(2) == 59 and Facilities.Effects.blast_damage(3) == 78 and Facilities.Effects.blast_damage(4) == 99, "blast_mine stage damages match [42, 59, 78, 99]")
	expect(int(Facilities.Effects.catalog.traps.fear_statue.gold) == 70, "fear_statue gold reduced to 70")
	expect(int(DecorRules.cost("statue").get("gold", 0)) == 50 and int(DecorRules.cost("brazier").get("gold", 0)) == 45, "statue (50G) and brazier (45G) costs tuned")

	ab_report.unit_checks = {
		"shockwave_ordinary_1000hp": ord_damages,
		"shockwave_boss_1000hp": boss_damages,
		"blast_damage_stages": [
			Facilities.Effects.blast_damage(1),
			Facilities.Effects.blast_damage(2),
			Facilities.Effects.blast_damage(3),
			Facilities.Effects.blast_damage(4),
		],
	}

	var unit_b = view.battle
	unit_b.finish_combat(true, "Stage 3 unit check cleanup")
	await settle(15)
	unit_b.dispose_mobile_presentation()
	if is_instance_valid(unit_b.effects_home) and game.effect_root.get_parent() != unit_b.effects_home:
		game.effect_root.reparent(unit_b.effects_home, false)
		game.effect_root.position = Vector2.ZERO
	for tw in unit_b.active_combat_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	unit_b.active_combat_tweens.clear()
	game.combat_scene = original_controller
	game.graph = unit_b.original_graph
	game.rooms = unit_b.original_rooms
	game.monster_units.clear()
	game.enemy_units.clear()
	game.selected_unit = null
	view.battle = null
	view.finish_pending = false
	game._set_screen("management", false)
	await settle(2)
	_shared_view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	if _shared_view != null:
		_shared_view.set_physics_process(false)


func _free_decor_cell(s: Dictionary) -> Vector2i:
	var dims: Vector2i = Facilities.dimensions(s)
	for y in range(dims.y):
		for x in range(dims.x):
			var c := Vector2i(x, y)
			if s.water.has(c) or s.road_cells.has(c):
				continue
			var blocked := false
			for b in s.buildings:
				if b.rect.has_point(c):
					blocked = true
					break
			if not blocked:
				for d in s.get("decorations", []):
					if d is Dictionary and d.get("cell") is Array and d.cell.size() == 2 and Vector2i(int(d.cell[0]), int(d.cell[1])) == c:
						blocked = true
						break
			if not blocked:
				return c
	return Vector2i(-1, -1)


func _prepare_strategic_hard_layout(day: int) -> Dictionary:
	var s := _layout_for_day(day).duplicate(true)
	s.resources.gold = 3000
	s.resources.mana = 320

	# Place balanced decorations (2 of each of the 6 types = 12 total)
	for dec_id in ["torch", "banner", "skulls", "crystal", "statue", "brazier"]:
		for _i in range(2):
			var dc := _free_decor_cell(s)
			if dc != Vector2i(-1, -1):
				var next_s := Facilities.place_decoration(s, dec_id, dc)
				if next_s.get("ok", false):
					s = next_s

	# Place choke traps along dry enemy route cells (adjacent synergies where possible)
	var route_dict: Dictionary = Facilities.Effects.enemy_route_cells(s)
	var route_cells: Array[Vector2i] = []
	var existing_traps := {}
	for t in s.get("traps", []):
		if t is Dictionary and t.get("cell") is Array and t.cell.size() == 2:
			existing_traps[Vector2i(int(t.cell[0]), int(t.cell[1]))] = true
	var ent_cell: Vector2i = s.doors.entrance.front[0]
	var thr_cell: Vector2i = s.doors.throne.front[0]
	for c in route_dict.keys():
		if not s.road_cells.has(c) or s.water.has(c) or existing_traps.has(c):
			continue
		if c == ent_cell or c == thr_cell:
			continue
		route_cells.append(c)
	route_cells.sort_custom(func(a, b): return Vector2(a).distance_squared_to(Vector2(ent_cell)) < Vector2(b).distance_squared_to(Vector2(ent_cell)))

	if route_cells.size() >= 6:
		var mid_start := clampi(route_cells.size() / 4, 1, maxi(1, route_cells.size() - 6))
		var planned_traps: Array = []
		var c1 := route_cells[mid_start]
		planned_traps.append({"cell": c1, "kind": "push_pad"})
		# Find adjacent route cell for spikes or sticky+blast_mine
		var used_c := {c1: true}
		var trap_sequence := ["spikes", "sticky", "blast_mine", "fear_statue"]
		var prev := c1
		for t_kind in trap_sequence:
			var picked := Vector2i(-1, -1)
			for cand in route_cells:
				if used_c.has(cand):
					continue
				if absi(cand.x - prev.x) + absi(cand.y - prev.y) == 1:
					picked = cand
					break
			if picked == Vector2i(-1, -1):
				for cand in route_cells:
					if not used_c.has(cand) and route_cells.find(cand) >= mid_start:
						picked = cand
						break
			if picked != Vector2i(-1, -1):
				planned_traps.append({"cell": picked, "kind": t_kind})
				used_c[picked] = true
				prev = picked
		for item in planned_traps:
			var ts := Facilities.preview(s, str(item.kind), item.cell)
			if ts.get("ok", false):
				s = ts
	return s


func _tick_tactical_demon_powers(b) -> bool:
	var dp = b.demon_powers
	if dp == null:
		return false
	var alive_enemies: Array = []
	for e in game.enemy_units:
		if is_instance_valid(e) and e.is_alive():
			alive_enemies.append(e)
	if alive_enemies.is_empty():
		return false

	# 1. Counter active enemy telegraph with dark_shockwave
	if dp.can_cast("dark_shockwave"):
		for e in alive_enemies:
			if b.telegraphs != null and b.telegraphs.is_casting(e):
				return dp.cast("dark_shockwave", e.position)

	# 2. Cluster dark_shockwave or binding_veil on >= 2 enemies (or boss for veil)
	var best_cluster_pos := Vector2.ZERO
	var best_cluster_count := 0
	var boss_pos := Vector2.ZERO
	var has_boss := false
	for e in alive_enemies:
		if str(e.unit_id) in ["official_hero_leon", "selen_trainee_paladin", "roman", "trainee_hero"]:
			boss_pos = e.position
			has_boss = true
		var cnt := 0
		var sum_pos := Vector2.ZERO
		for other in alive_enemies:
			if e.position.distance_to(other.position) <= 170.0:
				cnt += 1
				sum_pos += other.position
		if cnt > best_cluster_count:
			best_cluster_count = cnt
			best_cluster_pos = sum_pos / float(cnt)

	if dp.can_cast("binding_veil") and (best_cluster_count >= 2 or has_boss):
		return dp.cast("binding_veil", best_cluster_pos if best_cluster_count >= 2 else boss_pos)

	if dp.can_cast("dark_shockwave") and best_cluster_count >= 2:
		return dp.cast("dark_shockwave", best_cluster_pos)

	# 3. Cast throne_aegis when throne took damage or an ally is injured
	if dp.can_cast("throne_aegis"):
		var injured := GameState.demon_lord_hp < 1500
		if not injured:
			for m in game.monster_units:
				if is_instance_valid(m) and m.is_alive() and float(m.hp) <= float(m.max_hp) * 0.65:
					injured = true
					break
		if injured:
			return dp.cast("throne_aegis")

	# 4. Cast demon_rally when multiple enemies are active and engaging
	if dp.can_cast("demon_rally") and alive_enemies.size() >= 2:
		return dp.cast("demon_rally")
	return false


func _simulate_hard_arm(day: int, s_val: int, strategic: bool) -> Dictionary:
	seed(s_val)
	_configure_campaign_for_day(day, "hard")
	var view := _shared_view
	view.placement = _prepare_strategic_hard_layout(day) if strategic else _layout_for_day(day)
	view.monster_ui.joined = Recruits.eligible(game, view.monster_ui.members, day)
	view.monster_ui.food_income = GameState.effective_food_income(day)
	view.monster_ui.assignments = _assignments_for_pattern(view, "road_free_placement" if strategic else "default_building", day)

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
	var ai_timer := 0.0
	var power_casts := 0
	while b.running and game.combat_time < 200.0 and steps < 2100:
		steps += 1
		b.physics_process(0.1)
		for u in game.monster_units + game.enemy_units:
			if is_instance_valid(u) and u.is_alive() and u.is_inside_tree():
				u._physics_process(0.1)
		if strategic and b.running:
			ai_timer += 0.1
			if ai_timer >= 0.4:
				ai_timer = 0.0
				if _tick_tactical_demon_powers(b):
					power_casts += 1

	var unfinished: bool = b.running
	var won := false
	var dur: float = float(game.combat_time)
	var gold_stolen: int = int(game.treasure_gold_stolen_this_battle)
	var disables: int = int(game.facility_disables_this_battle)
	var throne_dmg := hp_start - GameState.demon_lord_hp
	var trap_dmg := int(game.facility_effect_stats.get("trap_damage", 0))
	var counters := int(b.telegraphs.counter_count) if b.telegraphs != null else 0

	if unfinished:
		b.finish_combat(false, "timeout")
	else:
		won = bool(b.last_result.get("win", false))

	b.dispose_mobile_presentation()
	if is_instance_valid(b.effects_home) and game.effect_root.get_parent() != b.effects_home:
		game.effect_root.reparent(b.effects_home, false)
		game.effect_root.position = Vector2.ZERO
	for tw in b.active_combat_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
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

	return {
		"win": won,
		"unfinished": unfinished,
		"duration": dur,
		"throne_damage": throne_dmg,
		"gold_stolen": gold_stolen,
		"facility_disables": disables,
		"trap_damage": trap_dmg,
		"power_casts": power_casts,
		"counters": counters,
	}


func run_hard_ab_experiment() -> void:
	for day in AB_DAYS:
		var t0 := Time.get_ticks_msec()
		var day_ab := {}
		for arm_name in ["hard_no_extras", "hard_strategic"]:
			var strategic: bool = (str(arm_name) == "hard_strategic")
			var wins := 0
			var unfinished := 0
			var sum_dur := 0.0
			var sum_dmg := 0.0
			var sum_disables := 0.0
			var sum_trap := 0.0
			var sum_casts := 0.0
			var sum_counters := 0.0
			for sv in SEEDS:
				var res: Dictionary = await _simulate_hard_arm(day, sv, strategic)
				if res.win:
					wins += 1
				if res.unfinished:
					unfinished += 1
				sum_dur += float(res.duration)
				sum_dmg += float(res.throne_damage)
				sum_disables += float(res.facility_disables)
				sum_trap += float(res.trap_damage)
				sum_casts += float(res.power_casts)
				sum_counters += float(res.counters)
			var n := float(SEEDS.size())
			day_ab[arm_name] = {
				"win_rate": wins / n,
				"avg_duration": sum_dur / n,
				"avg_throne_damage": sum_dmg / n,
				"avg_disables": sum_disables / n,
				"avg_trap_damage": sum_trap / n,
				"avg_power_casts": sum_casts / n,
				"avg_counters": sum_counters / n,
				"unfinished": unfinished,
			}
			expect(unfinished == 0, "DAY %d %s finished cleanly within 200s" % [day, arm_name])

		ab_report.hard_ab["day_%d" % day] = day_ab
		write_json("res://tmp/v152_stage3/ab_experiment.json", ab_report)
		var arm_a: Dictionary = day_ab.hard_no_extras
		var arm_b: Dictionary = day_ab.hard_strategic
		if day in [15, 23, 30]:
			expect(float(arm_b.win_rate) + 0.001 >= float(arm_a.win_rate), "DAY %d strategic arm win_rate (%.2f) >= no_extras (%.2f)" % [day, float(arm_b.win_rate), float(arm_a.win_rate)])
		if day == 30:
			expect(float(arm_b.win_rate) >= 0.66, "DAY 30 hard strategic arm win_rate >= 0.66 (%.2f)" % float(arm_b.win_rate))
		print("HARD_AB DAY ", day, " (", Time.get_ticks_msec() - t0, "ms) ", JSON.stringify(day_ab))
