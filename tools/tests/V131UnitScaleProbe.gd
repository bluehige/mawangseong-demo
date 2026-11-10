extends Node
## Disposable EXE autoload. Only this QA copy chooses a day/roster and pauses.
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
var game: Node
var view: Control
var battle
var checks := 0
var failures: Array[String] = []
var day := 1
var label := "140"
var probe_ready := false
var busy := false
var measuring := false
var frame_times: Array[float] = []
var last_draw := 0
var peak_enemies := 0
var ui_events: Array = []
var opening := {}

func _ready() -> void:
	if DisplayServer.get_name()!="headless": RenderingServer.frame_post_draw.connect(drawn)
	call_deferred("run")

func frames(count: int = 3) -> void:
	for index in count: await get_tree().process_frame

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message)

func disable_saves() -> void:
	game.campaign_save_enabled = false; game.campaign_auxiliary_save_enabled = false
	game.campaign_save_v5_enabled = false; game.campaign_save_v6_enabled = false
	game.campaign_autosave_pending = false

func boot() -> void:
	check(OS.get_user_data_dir().replace("\\","/").contains("v131_scale"),"isolated profile")
	if not failures.is_empty(): return
	get_window().size = Vector2i(1280,720)
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await frames(1)
	game = get_tree().current_scene.get_node_or_null("GameRoot")
	if game==null:
		game = load("res://scenes/game/GameRoot.tscn").instantiate()
		get_tree().current_scene.add_child(game)
	disable_saves(); game._onboarding_reset_game(); disable_saves()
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
	if day==27:
		# Existing independent-day QA convention: E map, day-eligible roster,
		# food-budgeted legal slots, expected growth. No production data edits.
		view.placement = view.Placement.initial(game,"E")
		view.placement.day = day
		view.placement.food_state = GameState.Food.fresh()
		view.placement.resources = {"gold":1200,"mana":600,"food":GameState.Food.capacity(day)}
		view.monster_ui.food_income = GameState.Food.income(day)
		game.selected_contract_ids.assign(["spore_healer","stone_sentinel"])
		for row in view.monster_ui.members.values():
			var species: String = row.species_id
			var joined: int = int(DataRegistry.monster(species).get("join_day",1))
			var recruits = preload("res://scripts/map_builder/ApprovedRecruitment.gd")
			joined = int(recruits.FALLBACK.get(species,joined))
			if species in game.selected_contract_ids: joined = 1
			game.monster_roster[species] = {"level":1+floori(maxi(0,day-joined)/3.0),"exp":0,"specialization_id":""}
		var eligible: Array = preload("res://scripts/map_builder/ApprovedRecruitment.gd").eligible(game,view.monster_ui.members,day)
		view.monster_ui.assignments = view.Monsters.auto_place(view.placement,view.monster_ui.members,eligible,view.monster_ui.food_income)
		view.render_map(); view.show_default()
	else: view.monster_ui.auto_place()
	view.placement.day = day; GameState.day = day
	var day_title: Label = view.chrome.find_child("GradeDayLabel",true,false)
	if day_title!=null: day_title.text = LanguageSettings.text("map.day_d_grade_s") % [day,view.placement.grade]
	GameState.demon_lord_hp = 1500; GameState.demon_lord_max_hp = 1500
	check(view.Monsters.sanitize(view.placement,view.monster_ui.assignments,view.monster_ui.members)==view.monster_ui.assignments,"legal unique defense slots")
	check(view.Monsters.upkeep(view.monster_ui.assignments,view.monster_ui.members)<=view.monster_ui.food_income,"roster within food budget")
	await frames(3)
	seed(1310141)
	view.monster_ui.set_mode("battle"); view.monster_ui.unit_layer.hide()
	view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	battle = view.battle; battle.begin(view); view.show_battle_controls()
	battle.set_speed(1.0); battle.set_pause_state(true)
	opening = {"center":str(view.camera_center),"zoom":view.camera_scale,"unit":view.ui_unit}
	UISettings.reduce_combat_effects = false
	DisplayServer.window_set_title("V131 Unit Scale "+label+" DAY"+str(day)+" - F6 run / F10 exit")
	await frames(10)

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--scale-label="): label = arg.get_slice("=",1)
		if arg.begins_with("--scale-day="): day = int(arg.get_slice("=",1))
	await boot()
	if not failures.is_empty(): finish(); return
	probe_ready = true
	print("SCALE_READY ",label," day=",day," defenders=",game.monster_units.size())
	if not OS.get_cmdline_user_args().has("--scale-manual"): await sample(); finish()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F10: save_result(); finish()
		elif probe_ready and not busy and event.keycode==KEY_F6: sample()
		elif probe_ready and not busy and event.keycode==KEY_F7: show_occlusion("bridge")
		elif probe_ready and not busy and event.keycode==KEY_F8: show_occlusion("door")
	if probe_ready and event is InputEventMouseButton and event.pressed:
		call_deferred("record_ui_event",event.button_index)

func record_ui_event(button: int) -> void:
	ui_events.append({"button":button,"selected":str(game.selected_unit.unit_id) if is_instance_valid(game.selected_unit) else "", "command":battle.command,"target":str(battle.command_target.unit_id) if is_instance_valid(battle.command_target) else "","zoom":view.camera_scale,"center":str(view.camera_center)})
	save_result()

func show_occlusion(kind: String) -> void:
	# Explicit paused geometry fixture, separate from the two natural samples.
	battle.set_pause_state(true)
	var unit: Node
	for actor in game.monster_units:
		if actor.is_alive(): unit = actor; break
	if unit==null: return
	var cell: Vector2i
	if kind=="bridge":
		var cells: Array = battle.map.layout.bridges.keys()
		cell = cells[cells.size()/2]
	else: cell = battle.map.layout.doors.barracks.front[0]
	unit.position = battle.map.world(cell); unit.refresh_depth_slot(); unit._apply_visual_pose()
	view.battle_ui.select_unit(null)
	view.set_camera(unit.position-Vector2(0,70),.86*view.ui_unit)
	view.battle_ui.layout_vitals()
	await frames(3); await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image = preload("res://scripts/qa/V131Capture.gd").fit(image)
	image.save_png("user://scale-"+kind+".png")
	print("SCALE_OCCLUSION ",kind," cell=",cell," unit=",unit.unit_id)

func drawn() -> void:
	var now := Time.get_ticks_usec()
	if measuring and last_draw>0: frame_times.append((now-last_draw)/1000.0)
	last_draw = now

func sample() -> void:
	busy = true; frame_times.clear(); last_draw = 0
	battle.set_pause_state(false)
	var target_time := 10.5 if day==1 else 20.0
	var deadline := Time.get_ticks_msec()+90000
	while battle.running and game.combat_time<target_time and Time.get_ticks_msec()<deadline:
		await get_tree().process_frame
		measuring = game.combat_time>2.0
		var alive := 0
		for enemy in game.enemy_units:
			if enemy.is_alive(): alive += 1
		peak_enemies = maxi(peak_enemies,alive)
	measuring = false
	battle.set_pause_state(true)
	if day==27:
		# Same manual-pan equivalent for every dense comparison; opening view
		# remains recorded separately, without adding gameplay camera tracking.
		var focus := Vector2.ZERO; var count := 0
		for enemy in game.enemy_units:
			if enemy.is_alive(): focus += enemy.visible_body_rect().get_center(); count += 1
		if count>0: view.set_camera(focus/count-Vector2(0,60),.86*view.ui_unit)
	# Clear only the disposable sample's transient dialogue before comparison.
	game.v130r_story.clear_bark(); game.v130r_story.bark_queue.clear()
	view.battle_ui.refresh(); view.battle_ui.layout_vitals()
	await frames(2); await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image = preload("res://scripts/qa/V131Capture.gd").fit(image)
	image.save_png("user://scale-scene.png")
	save_result()
	var natural := FileAccess.open("user://scale-natural.json",FileAccess.WRITE)
	natural.store_string(FileAccess.get_file_as_string("user://scale-result.json")); natural.close()
	print("SCALE_CAPTURE ",label," day=",day," time=",game.combat_time," peak=",peak_enemies)
	if day==1 and label in ["baseline","140"]:
		# One complete paired DAY1 sample measures timing, beyond snapshot checks.
		battle.set_pause_state(false)
		while battle.running and game.combat_time<120.0: await get_tree().process_frame
		var completion := FileAccess.open("user://scale-completion.json",FileAccess.WRITE)
		completion.store_string(JSON.stringify({"duration":game.combat_time,"result":battle.last_result,"timeout":battle.running},"\t")); completion.close()
		print("SCALE_COMPLETION ",label," time=",game.combat_time," running=",battle.running)
	busy = false

func save_result() -> void:
	if battle==null: return
	var sorted := frame_times.duplicate(); sorted.sort()
	var sum := 0.0
	for ms in sorted: sum += ms
	var mean := sum/maxi(1,sorted.size())
	var actors: Array = []
	for unit in game.monster_units+game.enemy_units:
		actors.append({"id":unit.unit_id,"hp":unit.hp,"max_hp":unit.max_hp,"atk":unit.atk,"def":unit.def,"interval":unit.attack_interval,"position":str(unit.position),"body":str(unit.visible_body_rect()),"offset":str(unit.display_offset),"vitals_visible":unit.vitals.visible,"vitals_screen":str(view.world.global_transform*unit.vitals_rect()),"body_screen":str(view.world.global_transform*unit.visible_body_rect())})
	var result := {"label":label,"day":day,"scale":Presentation.BATTLE_DISPLAY_SCALE,"checks":checks,"failures":failures,"frames":sorted.size(),"fps":1000.0/maxf(.001,mean),"mean_ms":mean,"p95_ms":sorted[clampi(ceili(sorted.size()*.95)-1,0,sorted.size()-1)] if not sorted.is_empty() else 0,"max_ms":sorted.max() if not sorted.is_empty() else 0,"opening":opening,"camera":str(view.camera_center),"zoom":view.camera_scale,"combat_time":game.combat_time,"peak_enemies":peak_enemies,"actors":actors,"ui_events":ui_events,"viewport":str(get_viewport().get_visible_rect().size)}
	var file := FileAccess.open("user://scale-result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"\t")); file.close()

func finish() -> void:
	print("SCALE_CHECKS ",checks," failures=",failures)
	if is_instance_valid(game): game._shutdown_audio_for_exit()
	get_tree().quit(0 if failures.is_empty() else 1)
