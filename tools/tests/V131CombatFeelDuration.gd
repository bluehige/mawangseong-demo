extends "res://tools/tests/V130RB04Stacking.gd"
## Same archived entry, RNG and 60 Hz x1 clock on both sides. No balance edits.
func write_json(id: String, value) -> void:
	var f := FileAccess.open("user://"+id+".json",FileAccess.WRITE)
	f.store_string(JSON.stringify(value,"\t")); f.close()

func run() -> void:
	started=Time.get_ticks_msec(); stack_source="v13_final"
	var count := 10
	var full_raster := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("count="): count=int(arg.get_slice("=",1))
		if arg=="raster=full": full_raster=true
	if not full_raster:
		cosmetic_controller=load("res://tools/tests/V131CombatFeelTimingController.gd")
		cosmetic_controller.take_over_path("res://scripts/game/ApprovedBattleController.gd")
	await create_game(); base_controller=game.combat_scene
	for day in [1,10,20,30]:
		for trial in count:
			run_seed=130401+trial
			var path := "res://tmp/v130r_b04/v13_final/checkpoints/%d_%d.json" % [run_seed,day]
			if not FileAccess.file_exists(path):
				rows.append({"seed":run_seed,"day":day,"status":"MISSING_ENTRY"}); continue
			var snapshot: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
			if not await restore_entry(snapshot): await finish_duration(); return
			seed(run_seed+day*1000)
			var result := await battle_day()
			result.merge({"seed":run_seed,"day":day,"entry_sha256":FileAccess.get_sha256(path),"actor_raster":full_raster})
			rows.append(result); write_json("durations",rows)
			print("FEEL_DURATION ",run_seed," DAY",day," seconds=",result.get("duration",-1)," win=",result.get("win",false))
			if not failures.is_empty(): await finish_duration(); return
	await finish_duration()

func battle_day() -> Dictionary:
	var v := view()
	v.monster_ui.set_mode("place"); place_defenders(v); await frames(2)
	if game.start_flow.guide_step==1: game.start_flow.advance_guide(); await frames(2)
	for i in 12:
		v=view()
		if v.battle!=null: break
		v.start_battle(); await drain(); await frames(2)
	expect(v.battle!=null,"actual battle starts")
	if v.battle==null: return {"status":"START_FAILED","guide":game.start_flow.guide_step,"notice":v.status_text.text,"gate":game._management_start_state(false)}
	if not game.start_flow.command_seen: game.start_flow.ack_commands()
	var b=v.battle; b.set_speed(1.0); v.set_physics_process(false)
	for unit in game.monster_units+game.enemy_units: unit.set_physics_process(false)
	var steps := 0
	var max_enemies := 0
	var max_stops := 0
	while b.running and game.combat_time<600:
		if game.current_screen=="dialogue": await drain(); continue
		if game.combat_speed_intro_open: game._dismiss_combat_speed_intro()
		if game.story_combat_overlay_open and game.story_director.is_active():
			game._story_advance_dialogue(); await frames(1); continue
		if game.combat_paused: await frames(1); continue
		b.physics_process(1.0/60.0)
		var stopped := 0
		for unit in game.monster_units+game.enemy_units:
			if is_instance_valid(unit):
				unit.set_physics_process(false); unit._physics_process(1.0/60.0)
				if unit.combat_feel!=null and unit.combat_feel.stop_left>0: stopped+=1
		for tween in b.active_combat_tweens.duplicate():
			if tween!=null and tween.is_valid(): tween.pause(); tween.custom_step(1.0/60.0)
		max_enemies=maxi(max_enemies,game.enemy_units.filter(func(u):return u.is_alive()).size())
		max_stops=maxi(max_stops,stopped)
		steps+=1
		if steps%300==0: await frames(1)
	var result: Dictionary=b.last_result.duplicate(true)
	result.merge({"hp":GameState.demon_lord_hp,"steps":steps,"speed":1,"simulation_hz":60,"max_enemies":max_enemies,"max_local_stops":max_stops,"timeout":b.running,"status":"COMPLETE" if not b.running else "TIMEOUT"})
	expect(not b.running,"battle completes before 600 simulation seconds")
	await frames(5); await drain(); await frames(2)
	return result

func finish_duration() -> void:
	write_json("durations",rows)
	write_json("duration-checks",{"checks":checks,"failures":failures,"wall_seconds":(Time.get_ticks_msec()-started)/1000.0})
	print("FEEL_DURATION_CHECKS ",checks," failures=",failures)
	game._shutdown_audio_for_exit(); game.campaign_autosave_pending=false
	game.queue_free(); await frames(5)
	get_tree().quit(0 if failures.is_empty() else 1)
