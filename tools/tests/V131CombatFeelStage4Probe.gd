extends "res://tools/tests/V131CombatFeelStage2Probe.gd"
## Natural DAY30 FPS first; a separately labelled presentation fixture follows.
var natural_running := false

func _ready() -> void:
	if OS.get_cmdline_user_args().has("--stage4-timing"): return
	super._ready()

func run() -> void:
	await super.run()
	if ready_for_replay:
		DisplayServer.window_set_title("V131 Stage4 "+("BEFORE" if before else "AFTER")+" - DAY30 F6 replay / Escape exit")

func effect_metrics() -> Dictionary:
	var result := super.effect_metrics()
	if not before and view().battle.skill_presentation!=null:
		var p: Node = view().battle.skill_presentation
		result.merge({"casts":p.cast_count,"warnings":p.warning_count,"arrivals":p.arrival_count,"zoom":p.zoom_count,"slow":p.slow_count})
	return result

func replay() -> void:
	natural_running=true
	await super.replay()
	natural_running=false
	await showcase()
	finish()

func stress_and_reduce() -> void:
	pass # Stage4 measures the natural DAY30 scene; showcase is a separate fixture.

func showcase() -> void:
	var v := view()
	v.set_physics_process(false)
	v.battle.set_pause_state(true)
	for unit in game.monster_units+game.enemy_units: unit.set_physics_process(false)
	var b: RefCounted = v.battle
	var center: Vector2 = v.camera_center
	for unit in game.monster_units+game.enemy_units:
		unit.map_visual.hide()
		if is_instance_valid(unit.silhouette): unit.silhouette.hide()
	var caster: Node = b.make_unit("goblin",DataRegistry.monster("goblin"),"monster","entrance")
	var target: Node = b.make_unit("explorer",DataRegistry.enemy("explorer"),"enemy","entrance")
	var special: Node = b.make_unit("official_paladin_selen",DataRegistry.enemy("official_paladin_selen"),"enemy","entrance")
	for actor in [caster,target,special]: actor.set_physics_process(false)
	caster.position=center+Vector2(-45,20); target.position=center+Vector2(25,20); special.position=center+Vector2(155,-30)
	game.monster_units=[caster]; game.enemy_units=[target]
	game.wave_manager.schedule.clear()
	for actor in [caster,target,special]: actor.refresh_depth_slot(); actor._apply_visual_pose()
	var p: Node = null if before else b.skill_presentation
	if p!=null: p.set_process(false)
	var images: Array[Image] = []
	var start := Time.get_ticks_usec()
	var last := start
	DisplayServer.window_set_title("V131 Stage4 "+("BEFORE" if before else "AFTER")+" - isolated presentation fixture")
	for i in 80:
		while Time.get_ticks_usec()<start+i*50000: await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var delta := (now-last)/1000000.0; last=now
		if i==0:
			game.combat_paused=false
			check(b.request_unit_skill(caster,0),"release EXE actual quick_slash commit")
			game.combat_paused=true
		if i==10:
			b._show_combat_hit_feedback(caster.position,"goblin",target,35,true,"skill_melee",caster)
		if i==23:
			b._finish_throne_hit(special,1)
		if i==38 and p!=null: p.arrival(special,{"boss":true})
		if i==54:
			target.receive_damage(99999)
			if p!=null: check(p.slow_left>0,"release EXE actual last-enemy death event")
		if i==66:
			UISettings.reduce_combat_effects=true
			if p!=null: p.impact(caster,true,true); p.warning_cooldown=0; p.throne_hit(); p.skill(caster,"fireball",[special])
		# Frozen QA AI must not freeze the old white flash for the whole GIF.
		# Advance presentation clocks, then let stage4 apply its visible hold.
		for actor in [caster,target,special]:
			actor.hit_anim_timer=maxf(0,actor.hit_anim_timer-delta)
			actor.skill_anim_timer=maxf(0,actor.skill_anim_timer-delta)
			actor.presentation_skill_anim_timer=maxf(0,actor.presentation_skill_anim_timer-delta)
			if actor.combat_feel!=null: actor.combat_feel.tick(delta)
			actor._update_animation()
		b._tick_map_shake(delta)
		if p!=null: p.tick(delta)
		b.combat_effects.tick(delta*(p.visual_scale() if p!=null else 1.0))
		await RenderingServer.frame_post_draw
		var im:=get_viewport().get_texture().get_image(); im = preload("res://scripts/qa/V131Capture.gd").fit(im); images.append(im)
	UISettings.reduce_combat_effects=false
	for i in images.size(): images[i].save_png("user://showcase_%02d.png" % i)
	write_json("stage4-showcase",{"fixture":true,"natural_fps_separate":true,"events_ms":{"charge":0,"heavy":500,"throne":1150,"arrival":1900,"last_enemy":2700,"reduce":3300},"metrics":effect_metrics(),"failures":failures})
	if p!=null:
		check(p.zoom_left==0 and p.slow_left==0 and p.poses.is_empty(),"release EXE reduce cancels additional camera/freeze/slow")
		p.reset_camera()
	for actor in [caster,target,special]: actor.queue_free()
	print("FEEL_STAGE4_EXE showcase_frames=",images.size()," failures=",failures)

func finish() -> void:
	if natural_running: return
	super.finish()
