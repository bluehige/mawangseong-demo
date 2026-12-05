extends "res://tools/tests/V140Stage2ATest.gd"

const Placements = preload("res://scripts/map_builder/ApprovedPlacement.gd")
const Members = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")
const GradeProg = preload("res://scripts/map_builder/ApprovedGradeProgression.gd")
const FacilityGrowth = preload("res://scripts/systems/FacilityGrowth.gd")

func run() -> void:
	for flag in ["1", "2", "5", "6", "7", "10"]:
		ProjectSettings.set_setting("debug/approved_map_step" + flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	GameState.reset()
	check_valid_road_cells()
	check_road_put_and_save()
	check_grade_progression()
	check_facility_preview()
	await check_battle_road_and_leash()
	await release()
	write_json("res://tmp/v150_stage1/checks.json", {"checks": checks, "failures": failures})
	print("V150_STAGE1 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_valid_road_cells() -> void:
	for grade in ["F", "E", "D", "C"]:
		var layout := Placements.initial(game, grade)
		var roads := Members.valid_road_cells(layout)
		expect(roads.size() > 0, "valid road cells exist on grade " + grade)
		var front: Array = layout.doors.entrance.front
		for c in roads:
			expect(layout.road_cells.has(c), grade + " road cell is on road")
			expect(not layout.water.has(c), grade + " road cell excludes water")
			expect(not Members.is_building_defense_cell(layout, c), grade + " road cell excludes building slot")
			for t in layout.traps:
				expect(Vector2i(int(t.cell[0]), int(t.cell[1])) != c, grade + " road cell excludes trap")
			for f in front:
				expect(absi(c.x - f.x) + absi(c.y - f.y) > Members.ENTRANCE_ROAD_SAFE_DISTANCE, grade + " road cell excludes entrance safe zone")

func check_road_put_and_save() -> void:
	var layout := Placements.initial(game, "E")
	var roads := Members.valid_road_cells(layout)
	expect(roads.size() >= 2, "at least two road cells on E")
	var members := Members.roster(game)
	var unlocked := ["mon_core_pudding", "mon_core_gob", "mon_core_pynn"]
	var assignments := {}
	var r1 := {"road": [roads[0].x, roads[0].y]}
	var r2 := {"road": [roads[1].x, roads[1].y]}
	var res := Members.put(layout, assignments, "mon_core_pudding", r1, members, unlocked)
	expect(res.ok and Members.is_road_target(res.assignments["mon_core_pudding"]), "put road target succeeds")
	res = Members.put(layout, res.assignments, "mon_core_gob", {"building": "barracks", "slot": 0}, members, unlocked)
	expect(res.ok, "coexist road and building assignments")
	# Swapping onto occupied road cell swaps positions
	res = Members.put(layout, res.assignments, "mon_core_gob", r1, members, unlocked)
	expect(res.ok and Members.same_target(res.assignments["mon_core_gob"], r1) and res.assignments["mon_core_pudding"] == {"building": "barracks", "slot": 0}, "swap between road and building slot")
	# Forbidden entrance safe zone rejected
	var ent_front: Vector2i = layout.doors.entrance.front[0]
	var bad := Members.put(layout, res.assignments, "mon_core_pynn", {"road": [ent_front.x, ent_front.y]}, members, unlocked)
	expect(not bad.ok, "entrance safe zone road placement rejected")
	# Forbidden trap cell rejected
	if not layout.traps.is_empty():
		var tc: Array = layout.traps[0].cell
		var bad_trap := Members.put(layout, res.assignments, "mon_core_pynn", {"road": [int(tc[0]), int(tc[1])]}, members, unlocked)
		expect(not bad_trap.ok, "trap cell road placement rejected")
	# Save and reload roundtrip
	var save_path := "res://tmp/v150_stage1/placement_roundtrip.json"
	expect(Members.save_copy(layout, res.assignments, save_path) == OK, "save_copy road+building ok")
	var loaded := Members.load_copy(layout, members, save_path)
	expect(Members.same_target(loaded.defenders.get("mon_core_gob", {}), r1), "loaded road assignment matches")
	expect(loaded.defenders.get("mon_core_pudding", {}) == {"building": "barracks", "slot": 0}, "loaded building assignment matches")
	# Place second road defender and check sanitize
	var res2 := Members.put(layout, res.assignments, "mon_core_pynn", r2, members, unlocked)
	var sanitized := Members.sanitize(layout, res2.assignments, members)
	expect(sanitized.size() == 3 and Members.same_target(sanitized["mon_core_pynn"], r2), "sanitize keeps road targets")

func check_grade_progression() -> void:
	var f_layout := Placements.initial(game, "F")
	var f_roads := Members.valid_road_cells(f_layout)
	var defenders := {
		"mon_core_pudding": {"road": [f_roads[0].x, f_roads[0].y]},
		"mon_core_gob": {"building": "barracks", "slot": 0},
	}
	for target_day in [7, 20, 27]:
		var res := GradeProg.advance(game, f_layout, defenders, target_day)
		expect(res.ok, "grade advance with road defender day " + str(target_day) + " errors=" + str(res.get("errors", [])))
		expect(Members.is_road_target(res.defenders.get("mon_core_pudding", {})), "road defender preserved after advance day " + str(target_day))

func check_facility_preview() -> void:
	var layout := Placements.initial(game, "E")
	var valid_roads := Members.valid_road_cells(layout)
	var chosen_building := {}
	var road_in_aura := Vector2i(-999, -999)
	for b in layout.buildings:
		var aura_cells: Array = layout.influence.get(b.id, [])
		for c in valid_roads:
			if c in aura_cells:
				chosen_building = b
				road_in_aura = c
				break
		if not chosen_building.is_empty():
			break
	expect(not chosen_building.is_empty() and road_in_aura != Vector2i(-999, -999), "found valid road cell inside a facility aura")
	if not chosen_building.is_empty():
		var preview := FacilityGrowth.preview_model(layout, chosen_building, {"mon_core_pudding": {"road": [road_in_aura.x, road_in_aura.y]}}, Vector2i(-999, -999))
		expect(preview.affected == 1, "preview_model counts road-deployed defender inside aura")

func check_battle_road_and_leash() -> void:
	quiet_new_game(); GameState.day = 7
	var original_controller = game.combat_scene
	game._set_screen("management", false); await settle()
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	view.placement = Placements.initial(game, "E")
	view.placement.day = 7
	var roads := Members.valid_road_cells(view.placement)
	view.monster_ui.set_mode("place")
	view.monster_ui.assignments = {
		"mon_core_pudding": {"road": [roads[0].x, roads[0].y]},
		"mon_core_pynn": {"building": "watchtower", "slot": 0},
	}
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view); game.combat_paused = true
	for u in game.monster_units:
		u.set_physics_process(false)
	var slime_unit: Node = null
	var imp_unit: Node = null
	for u in game.monster_units:
		if u.unit_id == "slime": slime_unit = u
		elif u.unit_id == "imp": imp_unit = u
	expect(slime_unit != null and imp_unit != null, "road and building units spawned")
	expect(bool(slime_unit.get_meta("road_deployed", false)) == true, "slime has road_deployed meta true")
	expect(bool(imp_unit.get_meta("road_deployed", false)) == false, "imp has road_deployed meta false")
	var expected_pos: Vector2 = view.battle.map.world(roads[0])
	expect(slime_unit.position.distance_to(expected_pos) < 1.0, "road defender spawns at exact road cell world center")
	var base_cell := 71.554175
	expect(is_equal_approx(view.battle.leash_radius(imp_unit), 4.0 * base_cell), "ranged building unit leash is 4.0 cells")
	expect(is_equal_approx(view.battle.leash_radius(slime_unit), 5.0 * base_cell), "melee road unit leash is 5.0 cells")
	view.battle.command = "focus_attack"
	view.battle.command_until = game.combat_time + 5.0
	expect(is_equal_approx(view.battle.leash_radius(slime_unit), 7.5 * base_cell), "focus_attack extends leash by +2.5 cells")
	view.battle.finish_combat(true, "Stage1 road placement test")
	await settle(); await settle()
	game.combat_scene = original_controller
