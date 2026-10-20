extends "res://tools/tests/V131CombatFeelProbe.gd"
## Actual map renderer and product actors; only the disposable QA export uses this autoload.
var pilot_actors: Array = []
func run() -> void:
	label = "before" if OS.get_cmdline_user_args().has("--feel-before") else "after"
	await prepare_pair()
	if not failures.is_empty(): finish(); return
	battle.set_pause_state(true)
	for actor in game.monster_units+game.enemy_units:
		actor.set_physics_process(false)
		if actor.combat_feel!=null: actor.combat_feel.stop_left=0; actor.combat_feel.hit_left=0
	explorer.map_visual.hide(); explorer.vitals.hide()
	pilot_actors=[gob]
	for id in ["imp","bridge_troll"]:
		if not game.monster_roster.has(id): game.monster_roster[id]={"level":1,"exp":0}
		var actor: Node = battle.make_unit(id,game._monster_combat_stats(id),"monster","throne")
		game.monster_units.append(actor); pilot_actors.append(actor)
	var center: Vector2 = gob.position
	for i in pilot_actors.size():
		var actor: Node = pilot_actors[i]
		actor.position=center+Vector2((i-1)*160,0)
		actor.set_physics_process(false); actor.stop_navigation()
		actor.velocity=Vector2.ZERO; actor.attack_anim_timer=0; actor.hit_anim_timer=0
		actor.skill_anim_timer=0; actor.presentation_skill_anim_timer=0
		actor.refresh_depth_slot()
	view.set_camera(center-Vector2(0,50),1.25*view.ui_unit)
	var evidence: Array=[]
	for actor in pilot_actors:
		var stats := {"id":actor.unit_id,"position":str(actor.position),"hp":actor.hp,"atk":actor.atk,"def":actor.def,"interval":actor.attack_interval,"range":actor.attack_range,"display_height":actor.declared_display_height()}
		var feel = preload("res://scripts/combat/V131CombatFeel.gd").new(); feel.setup(actor)
		check(is_equal_approx(feel.contact_seconds(),.16),actor.unit_id+" 160ms")
		check(is_equal_approx(feel.attack_seconds(),.42),actor.unit_id+" 420ms")
		stats["contact_seconds"]=feel.contact_seconds(); stats["attack_seconds"]=feel.attack_seconds()
		feel.dispose(); evidence.append(stats)
	for direction in [Vector2(1,1),Vector2(1,-1)]:
		var suffix: String = "" if direction.y>0 else "_ne"
		for actor in pilot_actors:
			actor.face_direction(direction); actor._play_animation("attack_down"+suffix,true); actor.sprite.pause()
			check(actor.sprite.sprite_frames.has_animation("attack_down"+suffix),"direction attack "+actor.unit_id+suffix)
		for frame in 24:
			var elapsed: float = .42*frame/24.0
			for actor in pilot_actors:
				var timing = preload("res://scripts/combat/V131CombatFeel.gd").new();timing.setup(actor)
				timing.attack_elapsed=elapsed;timing.sync_attack_frame();actor._apply_visual_pose();timing.dispose();actor.sprite.pause()
			view.battle_ui.layout_vitals()
			await frames(2)
			if DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				var im := get_viewport().get_texture().get_image();im.resize(960,540)
				im.save_png("user://capture-"+str(0 if direction.y>0 else 1)+"-"+str(frame).pad_zeros(2)+".png")
	var f := FileAccess.open("user://pilot-exe.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":checks,"failures":failures,"actors":evidence},"\t")); f.close()
	game._shutdown_audio_for_exit();game.campaign_autosave_pending=false
	game.queue_free();await frames(5)
	print("FEEL_REDRAW_EXE checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
