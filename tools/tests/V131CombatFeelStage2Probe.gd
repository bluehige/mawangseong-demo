extends "res://tools/tests/V130RB04Stacking.gd"
## Disposable release EXE autoload. Natural DAY30 mixed battle, archived QA save.
var ready_for_replay := false
var busy := false
var measuring := false
var samples: Array[float] = []
var last_draw := 0
var peak_enemies := 0
var seen_species := {}
var before := false
var live_playback := false
var effect_peak := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message)

func effect_metrics() -> Dictionary:
	if before: return {}
	var effects: RefCounted = view().battle.combat_effects
	return {"pool":effects.slots.size(),"peak":effects.peak_active,"dropped":effects.dropped,"reused":effects.reused,"emitted":effects.emitted.duplicate()}

func _physics_process(delta: float) -> void:
	if not live_playback: super._physics_process(delta)

func write_json(id: String, value) -> void:
	var f := FileAccess.open("user://"+id+".json",FileAccess.WRITE)
	f.store_string(JSON.stringify(value,"\t")); f.close()

func run() -> void:
	before=OS.get_cmdline_user_args().has("--feel-before")
	RenderingServer.frame_post_draw.connect(drawn)
	get_window().size=Vector2i(1280,720)
	await create_game(); base_controller=game.combat_scene
	# Same DAY30 entry is embedded only in this disposable QA export.
	var snapshot: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_stage1_qa_entry.json"))
	if not await restore_entry(snapshot): finish(); return
	var v := view(); v.monster_ui.set_mode("place"); place_defenders(v)
	for i in 12:
		v=view()
		if v.battle!=null: break
		v.start_battle(); await drain(); await frames(2)
	if v.battle==null: failures.append("battle did not start"); finish(); return
	game.start_flow.ack_commands(); v.battle.set_speed(1.0)
	# Warm the natural battle to its dense wave without changing stats or AI.
	v.set_physics_process(false)
	for unit in game.monster_units+game.enemy_units: unit.set_physics_process(false)
	var warm_steps := 0
	while v.battle.running and game.combat_time<42:
		if game.current_screen=="dialogue": await drain(); continue
		if game.combat_speed_intro_open: game._dismiss_combat_speed_intro()
		if game.story_combat_overlay_open and game.story_director.is_active(): game._story_advance_dialogue(); await frames(1); continue
		v.battle.physics_process(1.0/60.0)
		for unit in game.monster_units+game.enemy_units:
			unit.set_physics_process(false); unit._physics_process(1.0/60.0)
		for tween in v.battle.active_combat_tweens.duplicate():
			if tween.is_valid(): tween.pause(); tween.custom_step(1.0/60.0)
		warm_steps+=1
		if warm_steps%300==0: await frames(1)
	v.battle.set_pause_state(true)
	# Observe an actual mixed engagement rather than an empty throne corner.
	var focus: Vector2=v.battle.map.center("entrance").lerp(v.battle.map.center("throne"),.5)
	var density := 0
	for enemy in game.enemy_units:
		if not enemy.is_alive(): continue
		var near: Array=game.monster_units.filter(func(u): return u.is_alive() and u.position.distance_to(enemy.position)<250)
		if near.size()>density:
			density=near.size(); focus=enemy.position.lerp(near[0].position,.5)
	v.set_camera(focus-Vector2(0,45),1.05*v.ui_unit)
	DisplayServer.window_set_title("V131 Stage2 "+("BEFORE" if before else "AFTER")+" - DAY30 F6 replay / Escape exit")
	ready_for_replay=true
	print("FEEL_READY DAY30 time=",game.combat_time," enemies=",game.enemy_units.filter(func(u):return u.is_alive()).size())
	if not OS.get_cmdline_user_args().has("--feel-manual"): await replay(); finish()

func drawn() -> void:
	var now := Time.get_ticks_usec()
	if measuring and last_draw>0: samples.append((now-last_draw)/1000.0)
	last_draw=now

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE: finish()
		elif event.keycode==KEY_F6 and ready_for_replay and not busy: replay()

func replay() -> void:
	busy=true; measuring=false
	live_playback=true
	var v := view(); v.set_physics_process(true); v.battle.set_pause_state(false)
	# Custom-stepped warmup tweens resume on the normal process clock.
	for tween in v.battle.active_combat_tweens.duplicate():
		if tween.is_valid(): tween.play()
	var images: Array[Image] = []
	var captures := []
	var start := Time.get_ticks_usec()
	for i in 60:
		while Time.get_ticks_usec()<start+i*50000: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image(); im = preload("res://scripts/qa/V131Capture.gd").fit(im)
		images.append(im)
		captures.append({"index":i,"wall_ms":(Time.get_ticks_usec()-start)/1000.0,"combat_time":game.combat_time})
	# Measure a separate ten seconds, with no screenshot readback/compression.
	write_json("effect-start",effect_metrics())
	samples.clear(); last_draw=0; measuring=true
	var sample_start := Time.get_ticks_usec()
	while Time.get_ticks_usec()<sample_start+10000000:
		if game.current_screen=="dialogue": await drain()
		if game.story_combat_overlay_open and game.story_director.is_active(): game._story_advance_dialogue()
		var live: Array = game.enemy_units.filter(func(u):return u.is_alive())
		peak_enemies=maxi(peak_enemies,live.size())
		for actor in game.monster_units+live:
			if actor.is_alive(): seen_species[actor.unit_id]=true
		await get_tree().process_frame
	measuring=false
	write_json("effect-end",effect_metrics())
	for i in images.size(): images[i].save_png("user://frame_%02d.png" % i)
	samples.sort(); var total := 0.0
	for value in samples: total+=value
	write_json("exe-result",{"fps":1000.0/(total/maxi(1,samples.size())),"frames":samples.size(),"p95_ms":samples[clampi(ceili(samples.size()*.95)-1,0,samples.size()-1)],"peak_enemies":peak_enemies,"species":seen_species.keys(),"captures":captures,"failures":failures,"day":30,"speed":1,"seed":130401,"viewport":str(get_viewport().get_visible_rect().size),"window":str(get_window().size),"camera_center":str(v.camera_center),"camera_scale":v.camera_scale})
	print("FEEL_EXE_RESULT frames=",samples.size()," peak_enemies=",peak_enemies," species=",seen_species.size())
	if not before: await stress_and_reduce()
	finish()

func stress_and_reduce() -> void:
	var v := view()
	var effects: RefCounted = v.battle.combat_effects
	v.battle.set_pause_state(true)
	effects.tick(5)
	var ids: Array = effects.frames.keys()
	samples.clear(); last_draw=0; measuring=true
	var start := Time.get_ticks_usec()
	var last := start
	while Time.get_ticks_usec()<start+10000000:
		var now := Time.get_ticks_usec()
		effects.tick((now-last)/1000000.0); last=now
		if effects.active_count()==0:
			for i in 48:
				effects.emit(ids[i%ids.size()],v.camera_center+Vector2((i%8-4)*70,(i/8-3)*60),134.4)
		await get_tree().process_frame
	measuring=false; samples.sort()
	var total := 0.0
	for value in samples: total+=value
	write_json("effect-stress",{"fps":1000.0/(total/maxi(1,samples.size())),"p95_ms":samples[clampi(ceili(samples.size()*.95)-1,0,samples.size()-1)],"frames":samples.size(),"effects":effect_metrics(),"fixture":"48 cosmetic effects, battle paused; separate from natural DAY30 FPS"})
	effects.tick(5)
	var normal: AnimatedSprite2D = effects.emit("spark",v.camera_center,134.4)
	var normal_scale: Vector2=normal.scale
	effects.tick(5); UISettings.reduce_combat_effects=true
	var reduced: AnimatedSprite2D = effects.emit("spark",v.camera_center,134.4)
	check(reduced.scale.is_equal_approx(normal_scale*.65) and is_equal_approx(reduced.modulate.a,.55),"release EXE reduce size/brightness")
	UISettings.reduce_combat_effects=false; effects.tick(5)
	var enemy: Node = v.battle.make_unit("explorer",DataRegistry.enemy("explorer"),"enemy","entrance")
	var ally: Node = v.battle.make_unit("goblin",DataRegistry.monster("goblin"),"monster","entrance")
	for actor in [enemy,ally]:
		actor.set_physics_process(false); actor.position=v.camera_center+Vector2(-90 if actor==enemy else 90,0)
		actor.receive_damage(99999)
	effects.tick(.1)
	check(enemy.sprite.frame==1 and ally.sprite.frame==1,"release EXE second down frame")
	effects.tick(.1)
	effects.tick(.12) # Capture the smoke peak, after the two down frames.
	await RenderingServer.frame_post_draw
	var im:=get_viewport().get_texture().get_image(); im = preload("res://scripts/qa/V131Capture.gd").fit(im); im.save_png("user://death-and-down.png")
	effects.tick(.23)
	check(is_zero_approx(enemy.map_visual.modulate.a) and ally.map_visual.modulate.a>=.8,"release EXE enemy fade / recoverable ally retained")
	write_json("visual-checks",{"checks":checks,"failures":failures,"effects":effect_metrics()})
	enemy.queue_free(); ally.queue_free()

func finish() -> void:
	if is_instance_valid(game): game._shutdown_audio_for_exit()
	print("FEEL_EXE_CHECKS ",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
