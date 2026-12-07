extends Node
## Disposable EXE autoload, also shared by the direct test scene.
var game: Node
var view: Control
var battle: RefCounted
var gob: Node
var explorer: Node
var checks := 0
var failures: Array[String] = []
var busy := false
var probe_ready := false
var measuring := false
var frame_times: Array[float] = []
var last_draw := 0
var label := "after"
var contacts: Array = []
var attack_started := {}

func _ready() -> void:
	if DisplayServer.get_name()!="headless": RenderingServer.frame_post_draw.connect(drawn)
	call_deferred("run")

func frames(count: int = 3) -> void:
	for i in count: await get_tree().process_frame

func drawn() -> void:
	var now := Time.get_ticks_usec()
	if measuring and last_draw>0: frame_times.append((now-last_draw)/1000.0)
	last_draw = now

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message)

func disable_saves() -> void:
	game.campaign_save_enabled = false; game.campaign_auxiliary_save_enabled = false
	game.campaign_save_v5_enabled = false; game.campaign_save_v6_enabled = false
	game.campaign_autosave_pending = false

func configure_capture_window() -> void:
	get_window().size = Vector2i(1280,720)

func prepare_pair() -> void:
	configure_capture_window()
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	if not OS.get_user_data_dir().replace("\\","/").contains("v131_feel"):
		failures.append("profile is not isolated"); return
	await frames(1)
	game = get_tree().current_scene.get_node_or_null("GameRoot")
	if game==null:
		game = load("res://scenes/game/GameRoot.tscn").instantiate()
		get_tree().current_scene.add_child(game)
	disable_saves()
	game._onboarding_reset_game(); disable_saves()
	game.onboarding_enabled = false; game.tutorial_gate_enabled = false
	game.tutorial_manager.active = false; game.story_feature_enabled = false
	game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
	game.continuity.acknowledge_update()
	game.start_flow.guide_step = 99; game.start_flow.guide_key = ""
	game.start_flow.intro_complete = true; game.start_flow.command_seen = true
	GameState.onboarding_complete = true; GameState.day = 1
	game._set_screen("management",false)
	await frames(10)
	view = game.ui_layer.get_node("ApprovedMapManagement")
	view.monster_ui.auto_place()
	await frames(3)
	seed(1310140)
	view.monster_ui.set_mode("battle"); view.monster_ui.unit_layer.hide()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	battle = view.battle; battle.begin(view); view.show_battle_controls()
	battle.set_speed(1.0)
	# Reproducible duel, using the shipped DAY1 stats and damage/audio path.
	# Disable only QA wave/AI scheduling, not the two actors' physics or feedback.
	view.set_physics_process(false)
	for unit in game.monster_units:
		if str(unit.get_meta("instance_id",""))=="mon_core_gob": gob = unit
		else: unit.queue_free()
	game.monster_units = [gob]
	for unit in game.enemy_units: unit.queue_free()
	game.enemy_units.clear(); game.wave_manager.schedule.clear()
	battle.spawn_enemy("explorer")
	explorer = game.enemy_units[0]
	await frames(3)
	# Use one real walkable road cell, both inside the original melee range.
	var cells: Array = battle.map.layout.road_cells.keys()
	var center: Vector2 = battle.map.world(cells[cells.size()/2])
	gob.position = center+Vector2(-21,0); explorer.position = center+Vector2(21,0)
	gob.stop_navigation(); explorer.stop_navigation()
	gob.face_direction(Vector2.RIGHT); explorer.face_direction(Vector2.LEFT)
	gob.set_tactical_state("idle"); explorer.set_tactical_state("idle")
	for unit in [gob,explorer]: unit.refresh_depth_slot(); unit._apply_visual_pose()
	view.set_camera(center-Vector2(0,45),1.4*view.ui_unit)
	UISettings.reduce_combat_effects = false
	DisplayServer.window_set_title("V131 Combat Feel - "+label+" - F6 replay / Escape exit")
	await frames(15)

func run() -> void:
	label = "before" if OS.get_cmdline_user_args().has("--feel-before") else "after"
	await prepare_pair()
	if not failures.is_empty(): finish(); return
	probe_ready = true
	print("FEEL_READY ",label," gob_hp=",gob.hp," explorer_hp=",explorer.hp)
	if not OS.get_cmdline_user_args().has("--feel-manual"): await replay(); finish()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE: finish()
		elif probe_ready and not busy and event.keycode in [KEY_F6,KEY_SPACE]: replay()

func record_contact(impact: Dictionary, attacker: Node) -> void:
	contacts.append({"attacker":attacker.unit_id,"wall_ms":Time.get_ticks_msec(),"delay_ms":(Time.get_ticks_usec()-int(attack_started[attacker.unit_id]))/1000.0,"frame":attacker.sprite.frame,"gob_hp":gob.hp,"explorer_hp":explorer.hp,"dealt":impact.get("dealt_damage",0)})

func attack(attacker: Node, target: Node) -> void:
	attack_started[attacker.unit_id] = Time.get_ticks_usec()
	battle._perform_standard_attack(attacker,target,false,record_contact.bind(attacker))

func replay() -> void:
	busy = true; probe_ready = false
	# Warm the existing shaders, textures, audio streams, fonts and new atlas.
	attack(gob,explorer)
	await get_tree().create_timer(.7).timeout
	attack(explorer,gob)
	await get_tree().create_timer(.7).timeout
	gob.hp = gob.max_hp; explorer.hp = explorer.max_hp # QA reset between identical samples.
	contacts.clear()
	var start := Time.get_ticks_usec()
	attack(gob,explorer)
	var retaliated := false
	var captures: Array = []
	var images: Array[Image] = []
	for i in 12:
		var deadline: int = start+i*100000
		while Time.get_ticks_usec()<deadline: await get_tree().process_frame
		if i==6 and not retaliated: attack(explorer,gob); retaliated = true
		await RenderingServer.frame_post_draw
		var captured_ms := (Time.get_ticks_usec()-start)/1000.0
		var im := get_viewport().get_texture().get_image()
		im = preload("res://scripts/qa/V131Capture.gd").fit(im)
		images.append(im)
		captures.append({"index":i,"actual_ms":captured_ms,"gob_frame":gob.sprite.frame,"explorer_frame":explorer.sprite.frame,"gob_hp":gob.hp,"explorer_hp":explorer.hp})
	# PNG compression must not stall or shift the requested 100ms cadence.
	for i in images.size(): images[i].save_png("user://"+label+"_%02d.png" % i)
	images.clear()
	await get_tree().create_timer(.8).timeout
	frame_times.clear(); last_draw = 0; measuring = true
	for i in 4:
		attack(gob,explorer)
		await get_tree().create_timer(.6).timeout
		attack(explorer,gob)
		await get_tree().create_timer(.6).timeout
	measuring = false
	var sorted := frame_times.duplicate(); sorted.sort()
	var sum := 0.0
	for ms in sorted: sum += ms
	var mean := sum/maxi(1,sorted.size())
	var result := {"label":label,"checks":checks,"failures":failures,"frames":sorted.size(),"fps":1000.0/maxf(.001,mean),"mean_ms":mean,"p95_ms":sorted[clampi(ceili(sorted.size()*.95)-1,0,sorted.size()-1)],"max_ms":sorted.max(),"captures":captures,"contacts":contacts,"gob_stats":{"max_hp":gob.max_hp,"atk":gob.atk,"def":gob.def,"interval":gob.attack_interval},"explorer_stats":{"max_hp":explorer.max_hp,"atk":explorer.atk,"def":explorer.def,"interval":explorer.attack_interval},"viewport":str(get_viewport().get_visible_rect().size),"window":str(get_window().size)}
	var file := FileAccess.open("user://feel-result.json",FileAccess.WRITE); file.store_string(JSON.stringify(result,"\t")); file.close()
	print("FEEL_RESULT ",label," fps=",snappedf(result.fps,.01)," frames=",sorted.size()," contacts=",contacts.size()," captures=",captures.size())
	busy = false; probe_ready = true
	if OS.get_cmdline_user_args().has("--feel-auto-close"): finish()

func finish() -> void:
	print("FEEL_CHECKS ",checks," failures=",failures)
	if is_instance_valid(game): game._shutdown_audio_for_exit()
	get_tree().quit(0 if failures.is_empty() else 1)
