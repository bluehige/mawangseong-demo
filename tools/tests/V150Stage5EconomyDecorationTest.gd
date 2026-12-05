extends "res://tools/tests/V140Stage4Test.gd"

const DecorRules = preload("res://scripts/map_builder/PlotDecorationRules.gd")

func run() -> void:
	for flag in ["1","2","5","6","7","10"]:
		ProjectSettings.set_setting("debug/approved_map_step"+flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	await check_stage_two_720_spending()
	await check_decorations_and_combat()
	await release()
	write_json("res://tmp/v150_stage5/checks.json", {"checks": checks, "failures": failures})
	print("V150_STAGE5 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_stage_two_720_spending() -> void:
	quiet_new_game()
	GameState.onboarding_complete = true
	game.onboarding_enabled = false
	game.first_promotion_completed = true
	game.campaign_chapter_one_clear = true
	game.campaign_stage_two_prepared = true
	game.campaign_chapter_two_started = true

	# 1. Confirming Stage 02 unlock deducts 720 gold & 720 infamy once (no double charge)
	GameState.day = 15
	GameState.gold = 1000
	GameState.infamy = 900
	game.campaign_stage_two_upgrade_funded = true
	game.campaign_stage_two_upgrade_paid = false
	game.campaign_stage_two_unlock_ready = false
	expect(game._stage_two_upgrade_budget_ready(), "Stage 02 budget ready when holding >= 720 gold & 720 infamy")
	game._apply_council_plot_progression(true)
	expect(game.campaign_stage_two_upgrade_paid and game.campaign_stage_two_unlock_ready, "Stage 02 promotion marks paid and unlock_ready")
	expect(GameState.gold == 280 and GameState.infamy == 180, "Stage 02 promotion deducts 720 gold and 720 infamy once")
	game._apply_council_plot_progression(true)
	expect(GameState.gold == 280 and GameState.infamy == 180, "Second confirmation does not double-charge 720")

	# 2. Defeat rollback after paying restores gold, infamy, and paid flag
	quiet_new_game()
	GameState.onboarding_complete = true
	game.onboarding_enabled = false
	GameState.day = 15
	GameState.gold = 1000
	GameState.infamy = 900
	game.campaign_chapter_two_started = true
	game.campaign_stage_two_upgrade_funded = true
	game._capture_battle_growth_start()
	expect(game._pay_stage_two_upgrade_if_needed(), "pay helper succeeds before defeat rollback")
	expect(GameState.gold == 280 and GameState.infamy == 180 and game.campaign_stage_two_upgrade_paid, "720 deducted before defeat")
	game._commit_or_rollback_battle_progress(false)
	expect(GameState.gold == 1000 and GameState.infamy == 900 and not game.campaign_stage_two_upgrade_paid, "defeat rollback restores gold, infamy, and paid flag")

	# 3. Delayed council unlock (DAY 14 insufficient -> DAY 16 sufficient) pays once on DAY 16
	quiet_new_game()
	GameState.onboarding_complete = true
	game.onboarding_enabled = false
	GameState.day = 14
	GameState.gold = 500
	GameState.infamy = 500
	game._apply_council_plot_progression(true)
	expect(not game.campaign_stage_two_upgrade_funded and not game.campaign_stage_two_upgrade_paid, "DAY 14 insufficient resources stays unfunded")
	GameState.day = 16
	GameState.gold = 800
	GameState.infamy = 820
	game._apply_council_plot_progression(true)
	expect(game.campaign_stage_two_upgrade_paid and game.campaign_stage_two_unlock_ready, "DAY 16 delayed unlock pays once and unlocks")
	expect(GameState.gold == 80 and GameState.infamy == 100, "DAY 16 delayed unlock deducts 720 gold and 720 infamy once")

	# 4. Legacy save compatibility: Stage >= 2 without stage_two_upgrade_paid does NOT retroactively charge
	GameState.player_name = "TestLord"
	GameState.day = 15
	game.campaign_chapter_one_clear = true
	game.campaign_stage_two_prepared = true
	game.campaign_chapter_two_started = true
	game.campaign_stage_two_unlock_ready = true
	game.campaign_stage_two_upgrade_funded = true
	game._apply_castle_evolution_for_day(15)
	game._set_screen("management", false); await settle()
	GameState.gold = 750; GameState.infamy = 750
	var payload: Dictionary = game._campaign_save_payload("management")
	payload.campaign.erase("stage_two_upgrade_paid")
	game.campaign_stage_two_upgrade_paid = false
	expect(game._restore_campaign_payload(payload), "legacy Stage 02 save without stage_two_upgrade_paid loads cleanly")
	expect(game.campaign_stage_two_upgrade_paid and GameState.gold == 750 and GameState.infamy == 750, "legacy Stage 02 save marks paid without retroactive deduction")

func _free_decor_cell(s: Dictionary, occupied_extra: Dictionary = {}) -> Vector2i:
	var dims: Vector2i = Facilities.dimensions(s)
	for y in range(dims.y):
		for x in range(dims.x):
			var c := Vector2i(x, y)
			if s.water.has(c) or s.road_cells.has(c) or occupied_extra.has(c): continue
			var blocked := false
			for b in s.buildings:
				if b.rect.has_point(c):
					blocked = true; break
			if not blocked:
				for d in s.get("decorations", []):
					if Vector2i(int(d.cell[0]), int(d.cell[1])) == c:
						blocked = true; break
			if not blocked:
				return c
	return Vector2i(-1, -1)

func check_decorations_and_combat() -> void:
	quiet_new_game(); GameState.day = 7
	var original_controller = game.combat_scene
	game._set_screen("management", false); await settle()
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)

	# 1. Placement cost, refund, per-kind cap (3), total cap (18)
	var s := Facilities.initial(game, "F")
	s.resources.gold = 2000
	s = Facilities.rebuild(s)
	for i in range(3):
		var cell := _free_decor_cell(s)
		expect(cell != Vector2i(-1, -1), "free decor cell %d found" % i)
		s = Facilities.place_decoration(s, "torch", cell)
		expect(s.ok, "place torch %d succeeds" % i)
	expect(int(s.resources.gold) == 2000 - 3 * 35, "3 torches cost 3x35 gold")
	var cell4 := _free_decor_cell(s)
	var over_kind := Facilities.place_decoration(s, "torch", cell4)
	expect(not over_kind.ok, "4th torch rejected by per-kind cap 3")
	var first_cell := Vector2i(int(s.decorations[0].cell[0]), int(s.decorations[0].cell[1]))
	s = Facilities.remove_decoration(s, first_cell)
	expect(s.ok and int(s.resources.gold) == 2000 - 3 * 35 + 17, "dismantling torch refunds 50 percent (17g)")

	# Total cap 18 check across all 6 types (3 each = 18)
	s = Facilities.initial(game, "F")
	s.resources.gold = 5000
	s = Facilities.rebuild(s)
	for kind in ["torch", "banner", "skulls", "crystal", "statue", "brazier"]:
		for _i in range(3):
			var c := _free_decor_cell(s)
			s = Facilities.place_decoration(s, kind, c)
			expect(s.ok, "fill cap %s succeeds" % kind)
	expect(s.decorations.size() == 18, "all 18 decorations placed cleanly")
	var bon: Dictionary = DecorRules.combat_bonuses(s.decorations)
	expect(is_equal_approx(float(bon.crit_bonus), 0.09) and is_equal_approx(float(bon.attack_bonus), 0.12) and is_equal_approx(float(bon.enemy_slow_bonus), 0.09) and int(bon.mana_bonus) == 24 and is_equal_approx(float(bon.throne_reduction), 0.12) and is_equal_approx(float(bon.trap_damage_bonus), 0.15), "maxed 6-type combat_bonuses hit exact caps")

	# Legacy excess save (20 torches) preserves entries but clamps bonus to cap (0.09)
	var legacy_excess := []
	for i in range(20):
		legacy_excess.append({"id": "torch", "cell": [i % 20, 0]})
	var clamped_bon: Dictionary = DecorRules.combat_bonuses(legacy_excess)
	expect(is_equal_approx(float(clamped_bon.crit_bonus), 0.09), "20 legacy torches clamp crit_bonus to 0.09 cap")

	# Legacy snapshot/restore without decorations key
	var snap: Dictionary = Facilities.snapshot(s)
	snap.erase("decorations")
	var restored_legacy := Facilities.restore(snap, Facilities.initial(game, "F"))
	expect(restored_legacy.ok and restored_legacy.get("decorations", ["bad"]).is_empty(), "ApprovedPlacement.restore handles legacy snapshot without decorations")

	# 2. Combat application of maxed decorations vs decoration-free default
	view.placement = s
	view.placement.resources.mana = 100
	view.monster_ui.set_mode("place"); view.monster_ui.auto_place()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view); game.combat_paused = true
	expect(view.battle.demon_powers.available_mana() == 124, "crystal decorations grant +24 bonus mana in battle")
	var m: Node = game.monster_units[0]
	view.battle.spawn_enemy("explorer")
	var e: Node = game.enemy_units[-1]; e.set_physics_process(false)
	expect(view.battle._facility_attack_multiplier(m, e) > 1.15, "banner+torch decorations boost monster attack multiplier")
	var throne_before: int = GameState.demon_lord_hp
	view.battle._finish_throne_hit(e, 100)
	expect(throne_before - GameState.demon_lord_hp == 88, "statue decorations reduce throne damage by 12 percent")
	view.battle.update_room_effects(0.01)
	expect(float(e.get_meta("facility_move_factor", 1.0)) <= 0.9101, "skulls decorations slow enemy movement factor to <= 0.91")
	# Trap damage amplification via brazier
	var trap_cell := Vector2i(int(view.placement.traps[0].cell[0]), int(view.placement.traps[0].cell[1]))
	view.battle.map.trap_cells[trap_cell] = "spikes"
	e.position = view.battle.map.world(trap_cell)
	var e_hp_before: int = int(e.hp)
	view.battle.apply_cell_traps(e)
	var trap_dmg: int = e_hp_before - int(e.hp)
	view.battle.finish_combat(true, "Decor test combat 1")
	await settle(20)

	# Decoration-free default battle
	game._set_screen("management", false); await settle()
	view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	var base_s := Facilities.initial(game, "F")
	base_s.resources.mana = 100
	base_s = Facilities.rebuild(base_s)
	view.placement = base_s
	view.monster_ui.set_mode("place"); view.monster_ui.auto_place()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view); game.combat_paused = true
	expect(view.battle.demon_powers.available_mana() == 100, "zero decorations yield zero bonus mana")
	view.battle.spawn_enemy("explorer")
	var e_base: Node = game.enemy_units[-1]; e_base.set_physics_process(false)
	var base_throne: int = GameState.demon_lord_hp
	view.battle._finish_throne_hit(e_base, 100)
	expect(base_throne - GameState.demon_lord_hp == 100, "zero decorations yield full unreduced throne damage")
	view.battle.map.trap_cells[trap_cell] = "spikes"
	e_base.position = view.battle.map.world(trap_cell)
	var e_base_hp: int = int(e_base.hp)
	view.battle.apply_cell_traps(e_base)
	var base_trap_dmg: int = e_base_hp - int(e_base.hp)
	expect(trap_dmg > base_trap_dmg, "brazier decorations increase spike trap damage (%d > %d)" % [trap_dmg, base_trap_dmg])
	view.battle.finish_combat(true, "Decor test combat 2")
	await settle(20)
	game.combat_scene = original_controller
