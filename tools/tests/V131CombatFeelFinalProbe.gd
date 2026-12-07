extends "res://tools/tests/V130RB04Stacking.gd"
## Disposable QA only. Same campaign input, production AI/damage, isolated saves.
var case_id := "30C"
var variant := "current"
var manual := false
var waiting := false
var live := false
var measuring := false
var last_draw := 0
var samples: Array[float] = []
var deaths: Array = []
var result := {}
var max_enemies := 0
var peak_time := 0.0
var visual_peak := 0
var covered_peak := 0
var coverage_samples := 0
var body_samples := 0
var flash_peak := 0
var numeric_peak := 0

func frames(count: int = 4) -> void:
	Engine.max_fps=0
	OS.low_processor_usage_mode=false
	for i in count:
		if DisplayServer.get_name()=="headless" and is_instance_valid(game):
			for node in game.find_children("*","",true,false):
				if node.get_script()!=null and node.get_script().resource_path.ends_with("ApprovedBattleUI.gd"): node.set_process(false)
		await get_tree().process_frame

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("case="): case_id=arg.get_slice("=",1)
		if arg.begins_with("label="): variant=arg.get_slice("=",1)
		if arg=="--manual": manual=true
	run.call_deferred()

func write_json(id: String, value) -> void:
	var file := FileAccess.open("user://"+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(value,"\t")); file.close()

func _physics_process(delta: float) -> void:
	if not live: super._physics_process(delta)

func run() -> void:
	get_window().size=Vector2i(960,540)
	get_window().content_scale_size=Vector2i(1920,1080)
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
	if DisplayServer.get_name()=="headless":
		cosmetic_controller=load("res://scripts/qa/FinalTimingController.gd")
		cosmetic_controller.take_over_path("res://scripts/game/ApprovedBattleController.gd")
	await create_game(); base_controller=game.combat_scene
	game.campaign_save_enabled=false; game.campaign_auxiliary_save_enabled=false
	game.campaign_save_v5_enabled=false; game.campaign_save_v6_enabled=false; game.campaign_autosave_pending=false
	if not await setup_case(): finish(); return
	get_window().size=Vector2i(900,506)
	get_window().content_scale_size=Vector2i(1920,1080)
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
	var b: RefCounted=view().battle
	if DisplayServer.get_name()=="headless":
		while b.running and game.combat_time<600:
			await advance()
			if int(round(game.combat_time*60))%300==0: await frames(1)
		result={"case":case_id,"variant":variant,"duration":b.last_result.get("duration",game.combat_time),"hp":GameState.demon_lord_hp,"win":b.last_result.get("win",false),"peak_enemies":max_enemies,"peak_time":peak_time,"deaths":deaths,"source_checkpoint_day":20 if case_id.ends_with("D") else 30,"input":"Recorded map and roster preserved; DAY27 and cross-grade waves are QA counterfactuals"}
		expect(not b.running,"trace completes")
		write_json("trace",result); finish(); return
	RenderingServer.frame_post_draw.connect(drawn)
	var warm_to := 42.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("warm="): warm_to=float(arg.get_slice("=",1))
	while b.running and game.combat_time<warm_to:
		await advance()
		if int(round(game.combat_time*60))%300==0: await frames(1)
	b.set_pause_state(true)
	var v: Control=view()
	var focus: Vector2=b.map.center("entrance").lerp(b.map.center("throne"),.5)
	# Fixed map coordinates and zoom in both builds, independent of kill order.
	v.set_camera(focus-Vector2(0,45),1.05*v.ui_unit)
	if OS.get_cmdline_user_args().has("--normal-only"):
		await normal_scene(); result={"normal_only":true}; finish(); return
	DisplayServer.window_set_title("V131 Final "+variant+" "+case_id+" - F6 replay / Escape exit")
	waiting=true
	print("FEEL_FINAL_READY ",variant," ",case_id," t=",game.combat_time)
	if not manual: await replay()

func setup_case() -> bool:
	var snapshot: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_final_entry_%d.json" % (20 if case_id.ends_with("D") else 30)))
	if not await restore_entry(snapshot): return false
	var v: Node=view()
	GameState.day=int(case_id.left(2)); v.placement.day=GameState.day
	seed(run_seed+GameState.day*1000)
	v.monster_ui.set_mode("place"); place_defenders(v)
	if case_id.ends_with("D"):
		# QA cross-grade load case: normal progression promotes DAY27 to C.
		# Keep the recorded legal D deployment; only bypass the progression gate.
		v.monster_ui.set_mode("battle"); v.monster_ui.unit_layer.hide()
		v.battle=load("res://scripts/game/ApprovedBattleController.gd").new()
		v.battle.begin(v); v.show_battle_controls()
	for i in 12:
		v=view()
		if v.battle!=null: break
		v.start_battle(); await drain(); await frames(2)
	expect(v.battle!=null,"actual battle starts "+case_id)
	if v.battle==null: return false
	expect(str(v.placement.grade)==case_id.right(1),"requested D/C topology is retained")
	game.start_flow.ack_commands(); v.battle.set_speed(1.0)
	v.set_physics_process(false)
	for unit in game.monster_units+game.enemy_units: unit.set_physics_process(false)
	return true

func record_down(unit: Node) -> void:
	deaths.append({"order":deaths.size(),"id":unit.unit_id,"faction":unit.faction,"time":game.combat_time,"escaped":unit.escaped})

func observe() -> void:
	var alive := 0
	for unit in game.monster_units+game.enemy_units:
		if not is_instance_valid(unit): continue
		if not unit.has_meta("final_trace"):
			unit.set_meta("final_trace",true); unit.downed.connect(record_down)
		if unit.faction=="enemy" and unit.is_alive(): alive+=1
	if alive>max_enemies: max_enemies=alive; peak_time=game.combat_time

func advance() -> void:
	if game.current_screen=="dialogue": await drain(); return
	if game.combat_speed_intro_open: game._dismiss_combat_speed_intro()
	if game.story_combat_overlay_open and game.story_director.is_active(): game._story_advance_dialogue(); await frames(1); return
	var b: RefCounted=view().battle
	b.physics_process(1.0/60.0)
	observe()
	for unit in game.monster_units+game.enemy_units:
		if is_instance_valid(unit): unit.set_physics_process(false); unit._physics_process(1.0/60.0)
	for tween in b.active_combat_tweens.duplicate():
		if tween!=null and tween.is_valid(): tween.pause(); tween.custom_step(1.0/60.0)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE: finish()
		if event.keycode==KEY_F6 and waiting: waiting=false; replay()
		if event.keycode==KEY_F8 and waiting:
			game._open_settings_screen(); game._select_settings_category("combat")
			var scroll: ScrollContainer=game.ui_layer.find_child("SettingsFieldsScroll",true,false)
			if scroll!=null: scroll.scroll_vertical=400

func drawn() -> void:
	var now := Time.get_ticks_usec()
	if measuring and last_draw>0: samples.append((now-last_draw)/1000.0)
	last_draw=now

func visual_coverage() -> void:
	var b: RefCounted=view().battle
	if b.get("combat_effects")==null: return
	var active := 0
	var flashes := 0
	var numeric := 0
	for slot in b.number_slots:
		if is_instance_valid(slot.label) and not slot.label.is_queued_for_deletion(): numeric+=1
	numeric_peak=maxi(numeric_peak,numeric)
	for unit in game.monster_units+game.enemy_units:
		if not unit.is_alive(): continue
		if unit.combat_feel.flash.visible: flashes+=1
		var covers := 0
		var body: Vector2=unit.position+unit.combat_anchor_local("body")
		for slot in b.combat_effects.slots:
			if float(slot.age)<0: continue
			var sprite: AnimatedSprite2D=slot.sprite
			var size: Vector2=sprite.sprite_frames.get_frame_texture("default",sprite.frame).get_size()*sprite.scale
			if Rect2(sprite.position-size/2,size).has_point(body): covers+=1
		if covers>=3: coverage_samples+=1
		body_samples+=1
		covered_peak=maxi(covered_peak,covers)
	active=b.combat_effects.active_count()
	visual_peak=maxi(visual_peak,active)
	flash_peak=maxi(flash_peak,flashes)

func capture_sequence(prefix: String, count: int = 60) -> void:
	var images: Array[Image]=[]
	var start := Time.get_ticks_usec()
	for i in count:
		while Time.get_ticks_usec()<start+i*50000: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		if image.get_width()>960: image.resize(960,roundi(image.get_height()*960.0/image.get_width()),Image.INTERPOLATE_LANCZOS)
		images.append(image)
	for i in images.size(): images[i].save_png("user://%s_%02d.png" % [prefix,i])

func replay() -> void:
	live=true
	var v: Node=view()
	var b: RefCounted=v.battle
	v.set_physics_process(true); b.set_pause_state(false)
	for unit in game.monster_units+game.enemy_units: unit.set_physics_process(true)
	for tween in b.active_combat_tweens.duplicate():
		if tween.is_valid(): tween.play()
	await capture_sequence("mass")
	# Uncaptured performance window; first second warms the live renderer.
	await get_tree().create_timer(1.0).timeout
	if OS.get_cmdline_user_args().has("--uncapped"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps=0
	max_enemies=0; peak_time=0
	samples.clear(); last_draw=0; measuring=true
	var start := Time.get_ticks_usec()
	while Time.get_ticks_usec()<start+15000000:
		observe(); visual_coverage()
		if game.current_screen=="dialogue": await drain()
		if game.story_combat_overlay_open and game.story_director.is_active(): game._story_advance_dialogue()
		await get_tree().process_frame
	measuring=false
	samples.sort(); var total := 0.0
	for value in samples: total+=value
	result={"case":case_id,"variant":variant,"performance":{"fps":1000.0/(total/maxi(1,samples.size())),"p95_ms":samples[clampi(ceili(samples.size()*.95)-1,0,samples.size()-1)],"frames":samples.size(),"peak_enemies":max_enemies,"peak_time":peak_time,"window":str(get_window().size),"render_size":str(get_viewport().get_texture().get_size()),"camera":str(v.camera_center),"zoom":v.camera_scale,"renderer":RenderingServer.get_video_adapter_name()},"readability":{"effect_peak":visual_peak,"body_center_3plus_aabb_samples":coverage_samples,"body_samples":body_samples,"max_aabb_layers":covered_peak,"metric":"conservative sprite rectangles, transparent pixels included; not actual opaque occlusion"},"deaths":deaths}
	if b.get("combat_effects")!=null:
		result.readability.merge({"dropped":b.combat_effects.dropped,"priority_replaced":b.combat_effects.get("priority_replaced"),"numbers_merged":b.get("numbers_merged"),"number_peak":numeric_peak,"flash_peak":flash_peak,"numbers_dropped":b.get("numbers_dropped")})
	await normal_scene()
	result["failures"]=failures; result["checks"]=checks
	write_json("final-result",result)
	print("FEEL_FINAL_EXE ",variant," ",case_id," ",JSON.stringify(result.performance))
	finish()

func normal_scene() -> void:
	var v: Node=view()
	var b: RefCounted=v.battle
	v.set_physics_process(false); b.set_pause_state(true)
	b._clear_active_combat_tweens()
	for child in game.effect_root.get_children():
		if child is CanvasItem: child.hide()
	game.selected_unit=null
	if v.battle_ui!=null: v.battle_ui.selected=null; v.battle_ui.skills.hide()
	if game.v130r_story.bark_panel!=null: game.v130r_story.bark_panel.hide()
	for actor in game.monster_units+game.enemy_units:
		actor.set_physics_process(false); actor.map_visual.hide()
		actor.vitals.hide(); actor.vitals_link.hide()
		if is_instance_valid(actor.silhouette): actor.silhouette.hide()
	var a: Node=b.make_unit("goblin",DataRegistry.monster("goblin"),"monster","entrance")
	var t: Node=b.make_unit("explorer",DataRegistry.enemy("explorer"),"enemy","entrance")
	game.monster_units=[a]; game.enemy_units=[t]; game.wave_manager.schedule.clear()
	var center: Vector2=v.camera_center
	v.set_camera(center-Vector2(0,45),1.5*v.ui_unit)
	a.position=center+Vector2(-24,20); t.position=center+Vector2(24,20)
	for actor in [a,t]: actor.set_physics_process(false); actor.stop_navigation(); actor.refresh_depth_slot(); actor._apply_visual_pose()
	game.combat_paused=false
	b._perform_standard_attack(a,t,false)
	game.combat_paused=true
	# Only actor/presentation clocks move in this labelled duel fixture.
	var images: Array[Image]=[]
	var start := Time.get_ticks_usec(); var previous := start
	for i in 60:
		while Time.get_ticks_usec()<start+i*50000: await get_tree().process_frame
		var now := Time.get_ticks_usec(); var delta := (now-previous)/1000000.0; previous=now
		for actor in [a,t]:
			if actor.get("combat_feel")!=null: actor.combat_feel.tick(delta)
			actor.attack_anim_timer=maxf(0,actor.attack_anim_timer-delta); actor.hit_anim_timer=maxf(0,actor.hit_anim_timer-delta)
			actor._update_animation()
		if b.get("combat_effects")!=null: b.combat_effects.tick(delta)
		if b.get("skill_presentation")!=null: b.skill_presentation.tick(delta)
		for tween in b.active_combat_tweens.duplicate():
			if tween.is_valid(): tween.pause(); tween.custom_step(delta)
		if i in [20,40]:
			game.combat_paused=false
			b._perform_standard_attack(t if i==20 else a,a if i==20 else t,false)
			game.combat_paused=true
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		if image.get_width()>960: image.resize(960,roundi(image.get_height()*960.0/image.get_width()),Image.INTERPOLATE_LANCZOS)
		images.append(image)
	for i in images.size(): images[i].save_png("user://normal_%02d.png" % i)

func finish() -> void:
	write_json("checks",{"checks":checks,"failures":failures})
	if is_instance_valid(game): game._shutdown_audio_for_exit(); game.campaign_autosave_pending=false
	print("FEEL_FINAL_CHECKS ",checks," failures=",failures)
	if is_instance_valid(game): game.queue_free(); await frames(5)
	get_tree().quit(0 if failures.is_empty() else 1)
