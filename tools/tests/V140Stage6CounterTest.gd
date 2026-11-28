extends "res://tools/tests/V140Stage45ATest.gd"

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false)
	await begin_kernel(); clear_kernel(); game._reset_engineer_combat_state()
	GameState.difficulty="hard"
	var hp: int=GameState.demon_lord_hp
	var time: float=game.combat_time
	seed(6191)
	battle.spawn_enemy("engineer",{"target_room_id":"barracks"})
	var first: Node=game.enemy_units[-1]
	expect(game.engineers_spawned_this_battle==1,"approved spawn contributes to engineer denominator")
	expect(first.goal_room=="barracks" and game.engineer_targeted_facility_rooms.has("barracks"),"real targeted facility is recorded")
	first.position=battle.goal_point(first); first.attack_cooldown=0; first.action_interrupt_timer=1
	battle.update_room_effects(.1)
	expect(game.facility_disables_this_battle==0,"interrupted action contributes no disable")
	first.action_interrupt_timer=0; battle.update_room_effects(.1); battle.telegraphs.tick(2.6)
	expect(game.engineers_reached_facility_this_battle==1 and game.facility_disables_this_battle==1,"completed action increments actual counters once")
	expect(is_equal_approx(float(battle.map.rooms.barracks.disabled_until)-time,12.5),"reporting preserves actual hard disable duration")
	expect(first.goal_room=="throne","reporting preserves existing post-action objective")
	battle.update_room_effects(.1)
	expect(game.facility_disables_this_battle==1,"next frame does not recount completed action")
	battle.spawn_enemy("engineer",{"target_room_id":"barracks"})
	var second: Node=game.enemy_units[-1]
	second.position=battle.goal_point(second); second.attack_cooldown=0
	battle.update_room_effects(.1); battle.telegraphs.tick(2.6)
	expect(game.engineers_spawned_this_battle==2 and game.engineers_reached_facility_this_battle==2,"overlapping arrivals have independent denominators")
	expect(game.facility_disables_this_battle==2 and game.engineer_disabled_facility_rooms.size()==1,"two actual actions on one facility remain two actions and one unique room")
	expect(game._engineer_facilities_saved_count()==0,"disabled target is not incorrectly reported as saved")
	expect(game._engineer_result_lines().size()==1 and game._engineer_result_lines()[0].contains("2/2") and game._engineer_result_lines()[0].contains("2회"),"daily result line reports actual sabotage count")
	expect(GameState.demon_lord_hp==hp and is_equal_approx(game.combat_time,time),"count collection adds no throne damage or combat time")
	battle.finish_combat(true,"counter fixture settlement"); await settle()
	expect(game.result_summary.metrics.engineers_spawned==2 and game.result_summary.metrics.engineers_reached_facility==2 and game.result_summary.metrics.facility_disables==2,"combat summary exposes actual counters")
	expect(game.result_summary.metrics.engineer_targeted_facilities==1 and game.result_summary.metrics.facilities_saved==0,"combat summary retains unique facility counts")
	game._reset_engineer_combat_state()
	expect(game.engineers_spawned_this_battle==0 and game.engineers_reached_facility_this_battle==0 and game.facility_disables_this_battle==0,"next battle starts with zero reporting counters")
	game.combat_scene=old_controller; await release()
	write_json("res://tmp/stage6/counters.json",{"checks":checks,"failures":failures})
	print("V140Stage6CounterTest checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
