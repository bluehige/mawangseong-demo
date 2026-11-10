extends "res://tools/tests/V131CombatFeelProbe.gd"
## Actual map renderer and product actors; only the disposable QA export uses this autoload.
var pilot_actors: Array = []

static func sample_attack_pose(actor: Node, elapsed: float) -> void:
	# Use the live controller, as the real attack path does. A detached controller
	# leaves actor.combat_feel inactive and re-enables Unit's legacy squash.
	if actor.combat_feel == null: actor.enable_combat_feel(true)
	actor.combat_feel.attack_elapsed = elapsed
	actor.combat_feel.sync_attack_frame()
	actor._apply_visual_pose()
	actor.sprite.pause()

func pose_actor(actor: Node, elapsed: float) -> void:
	sample_attack_pose(actor,elapsed)

func capture_frame(direction_index: int, frame: int) -> void:
	var im := preload("res://scripts/qa/V131Capture.gd").fit(get_viewport().get_texture().get_image())
	im.save_png("user://capture-"+str(direction_index)+"-"+str(frame).pad_zeros(2)+".png")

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
				pose_actor(actor,elapsed)
			view.battle_ui.layout_vitals()
			await frames(2)
			if DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				await capture_frame(0 if direction.y>0 else 1,frame)
	var f := FileAccess.open("user://pilot-exe.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":checks,"failures":failures,"actors":evidence},"\t")); f.close()
	game._shutdown_audio_for_exit();game.campaign_autosave_pending=false
	game.queue_free();await frames(5)
	print("FEEL_REDRAW_EXE checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
