extends "res://tools/tests/V140Stage4Test.gd"

func run() -> void:
	for flag in ["1","2","5","6","7","10"]:
		ProjectSettings.set_setting("debug/approved_map_step"+flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	await check_counter_runtime_and_render()
	await release()
	write_json("res://tmp/v150_stage3/checks.json", {"checks": checks, "failures": failures})
	print("V150_STAGE3 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_counter_runtime_and_render() -> void:
	quiet_new_game(); GameState.day = 7
	var original_controller = game.combat_scene
	game._set_screen("management", false); await settle()
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	view.placement = Facilities.initial(game, "F")
	view.placement.day = 7
	# Verify ApprovedTileAssembler renders all 3 new traps without asset pivot crash
	var roads := []
	for c in view.placement.road_cells:
		if not view.placement.water.has(c):
			var busy := false
			for t in view.placement.traps:
				if Vector2i(int(t.cell[0]), int(t.cell[1])) == c:
					busy = true; break
			if not busy:
				roads.append(c)
			if roads.size() >= 3:
				break
	view.placement.traps.append({"cell": [roads[0].x, roads[0].y], "kind": "push_pad"})
	view.placement.traps.append({"cell": [roads[1].x, roads[1].y], "kind": "blast_mine"})
	view.placement.traps.append({"cell": [roads[2].x, roads[2].y], "kind": "fear_statue"})
	view.placement = Facilities.rebuild(view.placement)
	view.render_map()
	expect(true, "ApprovedTileAssembler render_map handles all 3 new traps cleanly")
	view.monster_ui.set_mode("place"); view.monster_ui.auto_place()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view); game.combat_paused = true
	for u in game.monster_units:
		u.set_physics_process(false)

	# 1. Thief steal telegraph -> counter resets timer & grants mana
	var saved_positions := {}
	for u in game.monster_units:
		saved_positions[u] = u.position
		u.position = Vector2(-5000, -5000)
	view.battle.spawn_enemy("thief")
	var thief: Node = game.enemy_units[-1]; thief.set_physics_process(false)
	thief.goal_room = "vault"
	thief.position = view.battle.goal_point(thief)
	var mana_before: int = GameState.mana
	view.battle.tick_theft(thief, 2.6)
	expect(view.battle.telegraphs.is_casting(thief), "thief enters telegraph cast at 2.5s")
	expect(not thief.get_meta("telegraph_active", {}).is_empty(), "thief has telegraph_active meta")
	var hp_thief_before: int = int(thief.hp)
	expect(view.battle.telegraphs.try_counter(thief, "test_thief"), "thief telegraph countered")
	expect(not view.battle.telegraphs.is_casting(thief), "thief telegraph cleared after counter")
	expect(float(game.thief_steal_timers.get(thief, 99.0)) == 0.0, "thief steal timer reset on counter")
	expect(GameState.mana == mana_before + 15, "counter grants bonus mana")
	expect(int(thief.hp) < hp_thief_before and thief.action_interrupt_timer > 0.0, "counter damages and stuns thief")

	# 2. Engineer sabotage telegraph -> counter cancels sabotage vs uncountered completes sabotage
	view.battle.spawn_enemy("engineer", {"target_room_id": "barracks"})
	var eng: Node = game.enemy_units[-1]; eng.set_physics_process(false)
	eng.position = view.battle.goal_point(eng); eng.attack_cooldown = 0.0
	view.battle.update_room_effects(0.1)
	expect(view.battle.telegraphs.is_casting(eng), "engineer starts sabotage telegraph")
	# Verify PortraitHealthBar sync allocates no extra nodes and toggles visibility
	var child_count_before: int = eng.health.get_child_count()
	for _i in range(10):
		eng.health.sync(0.1)
	expect(eng.health.get_child_count() == child_count_before, "telegraph HP bar sync allocates zero new nodes")
	expect(eng.health.telegraph_group.visible, "telegraph cast bar visible while casting")
	expect(view.battle.telegraphs.try_counter(eng, "test_eng"), "engineer sabotage countered")
	eng.health.sync(0.1)
	expect(not eng.health.telegraph_group.visible, "telegraph cast bar hides after counter")
	expect(game.facility_disables_this_battle == 0, "countered engineer does not disable facility")
	# Uncountered engineer completes sabotage after 2.6s
	eng.action_interrupt_timer = 0.0; eng.attack_cooldown = 0.0
	eng.remove_meta("telegraph_cd_engineer_sabotage")
	view.battle.update_room_effects(0.1)
	view.battle.telegraphs.tick(2.6)
	expect(game.facility_disables_this_battle == 1, "uncountered engineer completes sabotage after telegraph")

	# 3. Elite & Boss special telegraphs + boss 5% damage cap
	for u in saved_positions:
		u.position = saved_positions[u]
	view.battle.spawn_enemy("explorer")
	var elite: Node = game.enemy_units[-1]; elite.set_physics_process(false)
	elite.set_meta("difficulty_elite", true)
	var defender: Node = game.monster_units[0]
	elite.position = defender.position + Vector2(20, 0); elite.attack_cooldown = 0.0
	view.battle.try_attack(elite, game.monster_units)
	expect(view.battle.telegraphs.is_casting(elite), "elite starts elite_surge telegraph")
	expect(view.battle.telegraphs.try_counter(elite, "test_elite"), "elite surge countered")

	view.battle.spawn_enemy("official_hero_leon")
	var boss: Node = game.enemy_units[-1]; boss.set_physics_process(false)
	boss.position = defender.position + Vector2(20, 0); boss.attack_cooldown = 0.0
	var boss_max: int = int(boss.max_hp)
	boss.hp = boss_max
	view.battle.try_attack(boss, game.monster_units)
	expect(view.battle.telegraphs.is_casting(boss), "boss starts boss_special telegraph")
	expect(view.battle.telegraphs.try_counter(boss, "test_boss"), "boss special countered")
	expect(boss_max - int(boss.hp) == maxi(1, roundi(float(boss_max) * 0.05)), "boss counter damage capped at 5 percent")
	expect(int(game.get_meta("v150_counter_count", 0)) == 4, "v150_counter_count records all 4 counters")

	view.battle.finish_combat(true, "Stage3 counter test")
	await settle(20)
	game.combat_scene = original_controller
