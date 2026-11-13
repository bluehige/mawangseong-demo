extends "res://tools/tests/V130RStep4BattleTest.gd"
## A road pursuit must survive a temporary Euclidean range increase on a bend.
func direct() -> void:
	start();view.set_physics_process(false);battle.set_pause_state(true)
	battle.set_combat_feel_enabled(false)
	var defender: Node=game.monster_units[0]
	for other in game.monster_units:
		if other!=defender: other.down=true
	var origin: Vector2=defender.position
	battle.spawn_enemy("thief",{"objective_priority":false})
	var enemy: Node=game.enemy_units[-1]
	enemy.position=origin+Vector2(70,0)
	expect(battle.enemy_engagement_target(enemy)==defender,"ordinary thief acquires guard within 80px")
	battle.update_enemy_path(enemy)
	expect(not enemy.path_points.is_empty(),"real road pursuit starts toward defender")
	var route: Array=enemy.path_points.duplicate()
	enemy.position=origin+Vector2(90,0)
	expect(battle.enemy_engagement_target(enemy)==defender,"committed road pursuit survives 80px boundary")
	battle.update_enemy_path(enemy)
	expect(enemy.path_points==route,"pursuit does not switch back to vault and rewind")
	defender.down=true
	expect(battle.enemy_engagement_target(enemy)==null,"dead defender releases road pursuit")
	defender.down=false
	enemy.position=origin+Vector2(70,0);battle.update_enemy_path(enemy)
	enemy.position=origin+Vector2(90,0)
	enemy.set_tactical_state(Constants.UNIT_STATE_MOVE_TO_ROOM,"test")
	expect(battle.enemy_engagement_target(enemy)==null,"another movement order releases pursuit")
	enemy.position=origin+Vector2(70,0);battle.update_enemy_path(enemy)
	enemy.position=origin+Vector2(90,0)
	enemy.stop_navigation()
	expect(battle.enemy_engagement_target(enemy)==null,"finished route does not hold distant target")
	enemy.position=origin+Vector2(70,0);battle.update_enemy_path(enemy)
	enemy.position=origin+Vector2(90,0)
	defender.position=battle.map.world(battle.map.nearest_cell(origin)+Vector2i(2,0))
	expect(battle.enemy_engagement_target(enemy)==null,"target changing destination cell releases old pursuit")
	defender.position=origin
	enemy.position=origin+Vector2(70,0);battle.update_enemy_path(enemy)
	enemy.position=origin+Vector2(90,0)
	enemy.set_meta("objective_priority",true)
	expect(battle.enemy_engagement_target(enemy)==null,"authored objective priority still bypasses distant guard")
	enemy.set_meta("objective_priority",false)
	battle.set_pause_state(false)
	enemy.position=origin+Vector2(enemy.attack_range*.5,0);enemy.attack_cooldown=5
	battle.hold_enemy_contact(enemy)
	expect(enemy.path_points.is_empty(),"physical blocker stops travel during attack cooldown")
	enemy.position=origin-Vector2(90,0)
	battle.block_enemy_step(enemy,origin+Vector2(90,0))
	expect(enemy.position.x>=origin.x+battle.BODY_BLOCK_RADIUS-.1,"swept movement stays on approach side of body blocker")
func run() -> void:
	await boot();await direct();await stop()
	var output:=OS.get_environment("MAWANG_QA_OUTPUT")
	var folder: String="res://"+(output if output!="" else "tmp/v140_stage5d")+"/navigation_regression/"
	DirAccess.make_dir_recursive_absolute(folder)
	var file:=FileAccess.open(folder+"checks.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures},"\t"));file.close()
	print("V140Stage5DTest ",checks," checks / ",failures.size()," failures")
	get_tree().quit(0 if failures.is_empty() else 1)
