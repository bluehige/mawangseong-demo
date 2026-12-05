extends "res://tools/tests/V140Stage4Test.gd"

func run() -> void:
	for flag in ["1","2","5","6","7","10"]:
		ProjectSettings.set_setting("debug/approved_map_step"+flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	check_new_traps_catalog_and_save()
	check_new_trap_synergies()
	await check_new_traps_battle()
	await release()
	write_json("res://tmp/v150_stage2/checks.json", {"checks": checks, "failures": failures})
	print("V150_STAGE2 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_new_traps_catalog_and_save() -> void:
	var s := Facilities.initial(game, "E")
	for kind in ["push_pad", "blast_mine", "fear_statue"]:
		expect(s.catalog.has(kind), "catalog includes " + kind)
		for locale in ["ko", "en", "ja", "zh_CN"]:
			expect(not Facilities.Effects.card_text(s, kind).is_empty(), kind + " card_text non-empty " + locale)
	var roads := []
	for c in s.road_cells:
		if not s.water.has(c):
			var busy := false
			for t in s.traps:
				if Vector2i(int(t.cell[0]), int(t.cell[1])) == c:
					busy = true; break
			if not busy:
				roads.append(c)
			if roads.size() >= 3:
				break
	expect(roads.size() == 3, "found 3 free dry road cells for new traps")
	s.resources.gold = 999
	s = Facilities.preview(s, "push_pad", roads[0])
	expect(s.ok, "build push_pad ok")
	s = Facilities.preview(s, "blast_mine", roads[1])
	expect(s.ok, "build blast_mine ok")
	s = Facilities.preview(s, "fear_statue", roads[2])
	expect(s.ok, "build fear_statue ok")
	var snap := Facilities.snapshot(s)
	var restored := Facilities.restore(snap, Facilities.initial(game, "E"))
	expect(restored.ok and restored.traps.size() == s.traps.size(), "new traps restore cleanly from snapshot")

func check_new_trap_synergies() -> void:
	var s := Facilities.initial(game, "F")
	var c := Vector2i(7, 10)
	var adj := Vector2i(7, 11)
	s.traps.append({"cell": [c.x, c.y], "kind": "sticky"})
	var sb := Facilities.Effects.synergy_links(s, {}, adj, "blast_mine")
	expect(sb.any(func(r): return r.id == "sticky_blast" and r.target_cell == c), "sticky + blast_mine synergy detected")
	s.traps[-1] = {"cell": [c.x, c.y], "kind": "spikes"}
	var ps := Facilities.Effects.synergy_links(s, {}, adj, "push_pad")
	expect(ps.any(func(r): return r.id == "push_spike" and r.target_cell == c), "push_pad + spikes synergy detected")
	var wt := Facilities.building(s, "watchtower")
	if not wt.is_empty():
		var aura_cells: Array = s.influence.get(wt.id, [])
		var in_watch := Vector2i(-999, -999)
		for rc in s.road_cells:
			if rc in aura_cells:
				in_watch = rc; break
		expect(in_watch != Vector2i(-999, -999), "found road cell in watchtower aura")
		if in_watch != Vector2i(-999, -999):
			var wf := Facilities.Effects.synergy_links(s, {}, in_watch, "fear_statue")
			expect(wf.any(func(r): return r.id == "watch_fear"), "watchtower + fear_statue synergy detected")

func check_new_traps_battle() -> void:
	quiet_new_game(); GameState.day = 7
	var original_controller = game.combat_scene
	game._set_screen("management", false); await settle()
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	view.placement = Facilities.initial(game, "F")
	view.placement.day = 7
	view.monster_ui.set_mode("place"); view.monster_ui.auto_place()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view); game.combat_paused = true
	for u in game.monster_units:
		u.set_physics_process(false)
	var ent: Vector2i = view.placement.doors.entrance.front[0]
	var thr: Vector2i = view.placement.doors.throne.front[0]
	var route: Array = view.battle.map.path_cells(ent, thr)
	expect(route.size() >= 8, "F route long enough for trap checks")
	var c_push: Vector2i = route[4]
	var c_spike: Vector2i = route[3]
	var c_blast: Vector2i = route[5]
	var c_fear: Vector2i = route[6]
	view.battle.map.trap_cells[c_push] = "push_pad"
	view.battle.map.trap_cells[c_spike] = "spikes"
	view.battle.map.trap_cells[c_blast] = "blast_mine"
	view.battle.map.trap_cells[c_fear] = "fear_statue"
	# Also verify sticky+blast adjacency bonus
	view.placement.traps.append({"cell": [route[5].x, route[5].y - 1], "kind": "sticky"})
	# 1. Push pad pushes enemy back toward entrance
	view.battle.spawn_enemy("explorer")
	var e1: Node = game.enemy_units[-1]; e1.set_physics_process(false)
	e1.position = view.battle.map.world(c_push)
	var dist_before: float = e1.position.distance_to(view.battle.map.world(ent))
	view.battle.trap_next_hits = {}
	view.battle.apply_cell_traps(e1)
	var dist_after: float = e1.position.distance_to(view.battle.map.world(ent))
	expect(dist_after < dist_before and e1.action_interrupt_timer > 0.0, "push_pad knocks explorer toward entrance and interrupts")
	# Boss push limit max 1 cell
	view.battle.spawn_enemy("official_hero_leon")
	var boss: Node = game.enemy_units[-1]; boss.set_physics_process(false)
	boss.position = view.battle.map.world(c_push)
	var boss_steps_before: int = view.battle.map.path_cells(c_push, ent).size()
	view.battle.trap_next_hits = {}
	view.battle.apply_cell_traps(boss)
	var boss_cell_after: Vector2i = view.battle.map.cell(boss.position)
	var boss_steps_after: int = view.battle.map.path_cells(boss_cell_after, ent).size()
	var ok_boss_push: bool = boss_steps_after == boss_steps_before - 1 and absi(boss_cell_after.x - c_push.x) + absi(boss_cell_after.y - c_push.y) == 1
	expect(ok_boss_push, "boss push_pad limited to 1 cell back")
	# 2. Blast mine deals AoE damage + consumes max_charges
	view.battle.spawn_enemy("explorer")
	var e2: Node = game.enemy_units[-1]; e2.set_physics_process(false)
	e2.position = view.battle.map.world(c_blast); e2.hp = 500; e2.max_hp = 500
	e2.apply_slow(3.0, 0.5)
	view.battle.trap_next_hits = {}
	view.battle.apply_cell_traps(e2)
	var expected_blast := roundi(float(Facilities.Effects.blast_damage(int(view.placement.stage))) * float(Facilities.Effects.catalog.synergies.sticky_blast_bonus))
	expect(500 - int(e2.hp) == expected_blast, "blast_mine deals sticky-boosted AoE damage")
	for _i in range(2):
		view.battle.trap_next_hits = {}
		view.battle.apply_cell_traps(e2)
	var hp_after_3: int = int(e2.hp)
	view.battle.trap_next_hits = {}
	view.battle.apply_cell_traps(e2)
	expect(int(e2.hp) == hp_after_3, "blast_mine stops firing after max_charges exhausted")
	# 3. Fear statue fears explorer and respects boss scale & immunity cooldown
	view.battle.spawn_enemy("explorer")
	var e3: Node = game.enemy_units[-1]; e3.set_physics_process(false)
	e3.position = view.battle.map.world(c_fear)
	boss.position = view.battle.map.world(c_fear); boss.fear_timer = 0.0; boss.fear_immunity_timer = 0.0
	view.battle.trap_next_hits = {}
	view.battle.apply_cell_traps(e3)
	expect(e3.fear_timer >= 1.9, "fear_statue applies fear to explorer")
	expect(boss.fear_timer > 0.0 and boss.fear_timer < e3.fear_timer, "fear_statue duration reduced on boss")
	e3.fear_timer = 0.0
	view.battle.trap_next_hits = {}
	view.battle.apply_cell_traps(e3)
	expect(e3.fear_timer == 0.0, "fear_immunity_timer prevents immediate re-fear")
	view.battle.finish_combat(true, "Stage2 new traps test")
	await settle(); await settle()
	game.combat_scene = original_controller
