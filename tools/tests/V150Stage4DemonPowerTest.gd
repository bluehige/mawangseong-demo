extends "res://tools/tests/V140Stage4Test.gd"

func run() -> void:
	for flag in ["1","2","5","6","7","10"]:
		ProjectSettings.set_setting("debug/approved_map_step"+flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	await check_demon_powers()
	await release()
	write_json("res://tmp/v150_stage4/checks.json", {"checks": checks, "failures": failures})
	print("V150_STAGE4 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_demon_powers() -> void:
	quiet_new_game(); GameState.day = 7
	var original_controller = game.combat_scene
	game._set_screen("management", false); await settle()
	var view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	view.placement = Facilities.initial(game, "F")
	view.placement.day = 7
	view.placement.resources.mana = 320
	view.placement = Facilities.rebuild(view.placement)
	view.monster_ui.set_mode("place"); view.monster_ui.auto_place()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view); game.combat_paused = true
	view.show_battle_controls(); await settle(3)
	for u in game.monster_units:
		u.set_physics_process(false)
	var dp = view.battle.demon_powers

	# 1. Stage unlock progression
	view.placement.stage = 1
	expect(dp.unlocked("dark_shockwave") and dp.unlocked("demon_rally"), "Stage 1 unlocks dark_shockwave and demon_rally")
	expect(not dp.unlocked("binding_veil") and not dp.unlocked("throne_aegis"), "Stage 1 locks binding_veil and throne_aegis")
	view.placement.stage = 2
	expect(dp.unlocked("binding_veil") and not dp.unlocked("throne_aegis"), "Stage 2 unlocks binding_veil only")
	view.placement.stage = 3
	expect(dp.unlocked("throne_aegis"), "Stage 3 unlocks throne_aegis")

	# 2. dark_shockwave AoE damage, knockback, mana spend (no telegraph active first)
	view.battle.spawn_enemy("explorer")
	var e1: Node = game.enemy_units[-1]; e1.set_physics_process(false)
	var ent_cell: Vector2i = view.battle.map.layout.doors.entrance.front[0]
	var route: Array = view.battle.map.path_cells(ent_cell, view.battle.map.cell(view.battle.map.center("throne")))
	var target_cell: Vector2i = route[maxi(0, route.size() - 2)] if route.size() >= 2 else view.battle.map.cell(view.battle.map.center("throne"))
	e1.position = view.battle.map.world(target_cell)
	var pos_before: Vector2 = e1.position
	var hp_before: int = int(e1.hp)
	var mana_before: int = GameState.mana
	expect(dp.cast("dark_shockwave", pos_before), "dark_shockwave casts cleanly")
	expect(GameState.mana == mana_before - 35 and int(view.placement.resources.mana) == GameState.mana, "dark_shockwave spends 35 mana and syncs placement")
	expect(int(e1.hp) < hp_before and e1.action_interrupt_timer > 0.0, "dark_shockwave deals AoE damage and stuns")
	expect(e1.position.distance_to(pos_before) > 10.0, "dark_shockwave knocks enemy back along road")

	# Shockwave also counters an active enemy telegraph
	dp.cooldowns.erase("dark_shockwave")
	view.battle.spawn_enemy("explorer")
	var elite: Node = game.enemy_units[-1]; elite.set_physics_process(false)
	elite.position = view.battle.map.world(target_cell)
	view.battle.telegraphs.start_cast(elite, "elite_surge", Callable())
	expect(view.battle.telegraphs.is_casting(elite), "elite telegraph active before shockwave")
	var counter_before: int = int(game.get_meta("v150_counter_count", 0))
	expect(dp.cast("dark_shockwave", elite.position), "shockwave casts onto telegraphing elite")
	expect(not view.battle.telegraphs.is_casting(elite) and int(game.get_meta("v150_counter_count", 0)) == counter_before + 1, "dark_shockwave counters active telegraph")

	# 3. demon_rally heal + attack & speed multipliers
	var ally: Node = game.monster_units[0]
	ally.hp = maxi(1, int(ally.max_hp) - 20)
	var ally_hp_before: int = int(ally.hp)
	expect(dp.cast("demon_rally"), "demon_rally casts cleanly")
	expect(int(ally.hp) > ally_hp_before, "demon_rally heals injured ally")
	expect(dp.attack_bonus(ally) > 1.0 and dp.attack_speed_multiplier(ally) > 1.0, "demon_rally boosts ally attack and speed")

	# 4. binding_veil slows enemy & increases damage taken
	view.battle.spawn_enemy("explorer")
	var e2: Node = game.enemy_units[-1]; e2.set_physics_process(false)
	e2.position = view.battle.map.world(target_cell)
	expect(dp.cast("binding_veil", e2.position), "binding_veil casts cleanly")
	expect(dp.veil_zones.size() == 1 and e2.slow_timer > 0.0 and e2.slow_factor < 1.0, "binding_veil slows enemies inside zone")
	expect(dp.damage_taken_multiplier(e2) > 1.0, "binding_veil amplifies damage taken")

	# 5. throne_aegis halves throne damage & absorbs ally damage
	ally.position = view.battle.map.center("throne") + Vector2(24, 0)
	expect(dp.cast("throne_aegis"), "throne_aegis casts cleanly")
	expect(is_equal_approx(dp.throne_damage_multiplier(), 0.5), "throne_aegis halves throne damage multiplier")
	var throne_before: int = GameState.demon_lord_hp
	view.battle._finish_throne_hit(e2, 40)
	expect(throne_before - GameState.demon_lord_hp == 20, "throne hit takes 50 percent reduced damage during throne_aegis")
	var raw := 50
	var after_shield: int = view.battle._promotion_basic_damage(e2, ally, raw)
	expect(after_shield < raw, "throne_aegis shield absorbs ally incoming damage")

	# 6. Defeat rollback restores pre-battle GameState.mana AND placement.resources.mana
	var pre_battle_mana: int = int(game.battle_resource_start.get("mana", 320))
	expect(GameState.mana < pre_battle_mana, "mana spent during battle before defeat")
	var defeat_placement: Dictionary = view.placement
	view.battle.finish_combat(false, "throne_fallen")
	await settle(20)
	expect(GameState.mana == pre_battle_mana and int(defeat_placement.resources.mana) == pre_battle_mana, "defeat rolls back demon power mana in GameState and placement")

	# 7. Victory preserves post-spend mana
	game._set_screen("management", false); await settle()
	view = game.ui_layer.find_child("ApprovedMapManagement", true, false)
	view.set_physics_process(false)
	view.placement = Facilities.initial(game, "F")
	view.placement.stage = 3
	view.placement.day = 7
	view.placement.resources.mana = 300
	view.placement = Facilities.rebuild(view.placement)
	view.monster_ui.set_mode("place"); view.monster_ui.auto_place()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view); game.combat_paused = true
	view.show_battle_controls(); await settle(3)
	expect(view.battle_ui != null and view.battle_ui.power_bar != null and view.battle_ui.power_buttons.size() == 4, "ApprovedBattleUI renders DemonPowerBar with 4 buttons")
	if view.battle_ui != null and view.battle_ui.power_bar != null:
		var bar_rect: Rect2 = view.battle_ui.bar.get_global_rect()
		var pbar_rect: Rect2 = view.battle_ui.power_bar.get_global_rect()
		expect(not pbar_rect.intersects(bar_rect), "DemonPowerBar never overlaps BattleCommandBar")
		var ref_speed_btn: Button = view.battle_ui.speed_buttons["1"]
		for cid in view.battle_ui.command_buttons:
			var cbtn: Button = view.battle_ui.command_buttons[cid]
			expect(is_equal_approx(cbtn.position.y, ref_speed_btn.position.y) and is_equal_approx(cbtn.size.y, ref_speed_btn.size.y), "Command_%s matches speed button Y/height (%.1f==%.1f, %.1f==%.1f)" % [cid, cbtn.position.y, ref_speed_btn.position.y, cbtn.size.y, ref_speed_btn.size.y])
		for loc in ["ko", "en", "zh_CN"]:
			LanguageSettings.set_locale(loc, false)
			view.battle_ui.refresh(); await settle(2)
			for ctrl in view.battle_ui.power_bar.find_children("*", "Control", true, false):
				if not ctrl.is_visible_in_tree(): continue
				if ctrl is Button or ctrl == view.battle_ui.power_mana_label:
					expect(pbar_rect.grow(2).encloses(ctrl.get_global_rect()), "DemonPowerBar encloses %s (%s)" % [ctrl.name, loc])
				if ctrl is Label and not str(ctrl.text).strip_edges().is_empty():
					var lh: float = float(ctrl.get_line_count() * ctrl.get_line_height())
					expect(lh <= ctrl.size.y + 2.0, "DemonPowerBar label fits height %s (%s)" % [ctrl.name, loc])
			for ctrl in view.battle_ui.bar.find_children("*", "Control", true, false):
				if not ctrl.is_visible_in_tree(): continue
				if ctrl is Button:
					expect(bar_rect.grow(2).encloses(ctrl.get_global_rect()), "BattleCommandBar encloses %s (%s)" % [ctrl.name, loc])
				elif ctrl is Label and not str(ctrl.text).strip_edges().is_empty():
					var pbox: Control = ctrl.get_parent() as Control
					if pbox != null:
						expect(pbox.get_global_rect().grow(2).encloses(ctrl.get_global_rect()), "BattleCommandBar parent encloses %s (%s) child=%s parent=%s text=%s" % [ctrl.name, loc, str(ctrl.get_global_rect()), str(pbox.get_global_rect()), str(ctrl.text)])
					var blh: float = float(ctrl.get_line_count() * ctrl.get_line_height())
					expect(blh <= ctrl.size.y + 2.0, "BattleCommandBar label fits height %s (%s)" % [ctrl.name, loc])
		LanguageSettings.set_locale("ko", false)
		view.battle_ui.refresh(); await settle(2)

		# Verify Castle Heart HUD activation button stays hidden until awakened, then tracks charge and activates via press
		var hp_panel: Control = view.battle_ui.heart_panel
		var hbtn: Button = view.battle_ui.heart_button
		expect(hp_panel != null and hbtn != null and not hp_panel.visible, "CastleHeartPanel hidden in Cycle 1 without awakened heart")
		var saved_u3: Dictionary = game.update3_active_run.duplicate(true)
		var saved_u3_profile: Dictionary = game.update3_profile.duplicate(true)
		game.update3_active_run["update3_enabled"] = true
		game.update3_active_run["heart"] = {
			"heart_id": "heart_stonebone",
			"awakened": true,
			"charge": 50,
			"active_used_this_battle": false,
			"disabled_this_battle": false,
			"active_remaining": 0.0,
			"active_locked_remaining": 0.0,
			"debt_disabled_remaining": 0.0
		}
		var prev_paused: bool = game.combat_paused
		game.combat_paused = false
		view.battle_ui.refresh(); await settle(2)
		expect(hp_panel.visible and hbtn.disabled and view.battle_ui.heart_meta_label.text == "50%", "CastleHeartPanel shows 50% disabled state")
		expect(not hp_panel.get_global_rect().intersects(pbar_rect), "CastleHeartPanel never overlaps DemonPowerBar")
		game.update3_active_run["heart"]["charge"] = 100
		view.battle_ui.refresh(); await settle(2)
		expect(not hbtn.disabled and view.battle_ui.heart_meta_label.text == "발동!", "CombatHeartActivate enables at 100% charge")
		var uses_before: int = int(game.update3_active_run.get("run_metrics_update3", {}).get("heart_active_uses", 0))
		hbtn.pressed.emit(); await settle(2)
		expect(bool(game.update3_active_run.get("heart", {}).get("active_used_this_battle", false)), "CombatHeartActivate press activates Castle Heart")
		expect(int(game.update3_active_run.get("run_metrics_update3", {}).get("heart_active_uses", 0)) == uses_before + 1, "CombatHeartActivate increments heart_active_uses cleanly by 1 for E14")
		expect(hbtn.disabled and (view.battle_ui.heart_meta_label.text == "완료" or view.battle_ui.heart_meta_label.text.ends_with("s")), "CombatHeartActivate updates to used/countdown state")
		game.combat_paused = prev_paused
		game.update3_active_run = saved_u3
		game.update3_profile = saved_u3_profile
		view.battle_ui.refresh(); await settle(2)

		# Verify PC hotkeys 1..4 toggle targeting Demon Power and ESC cancels it
		prev_paused = game.combat_paused
		game.combat_paused = false
		var key1 := InputEventKey.new(); key1.keycode = KEY_1; key1.pressed = true
		expect(view.handle_key(key1) and view.battle_ui.pending_power == "dark_shockwave", "KEY_1 arms targeting Demon Power dark_shockwave")
		var key_esc := InputEventKey.new(); key_esc.keycode = KEY_ESCAPE; key_esc.pressed = true
		expect(view.handle_key(key_esc) and view.battle_ui.pending_power == "", "KEY_ESCAPE cancels pending Demon Power")
		game.combat_paused = prev_paused
	for u in game.monster_units:
		u.set_physics_process(false)
	expect(view.battle.demon_powers.cast("demon_rally"), "victory battle casts demon_rally (30 mana)")
	var post_spend_mana: int = GameState.mana
	expect(post_spend_mana == 270, "mana reduced to 270 before victory")
	var victory_placement: Dictionary = view.placement
	view.battle.finish_combat(true, "victory_test")
	await settle(20)
	expect(GameState.mana == post_spend_mana and int(victory_placement.resources.mana) == post_spend_mana, "victory preserves demon power mana expenditure")

	await settle(15)
	game.combat_scene = original_controller
