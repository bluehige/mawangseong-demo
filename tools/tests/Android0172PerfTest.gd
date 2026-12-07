extends Node
## Identical before/after fixture, native rendered physics and isolated emulator storage.
const Game = preload("res://scenes/game/GameRoot.tscn")
const Buildings = preload("res://scripts/map_builder/ApprovedPlacement.gd")
const Members = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")
const Recruits = preload("res://scripts/map_builder/ApprovedRecruitment.gd")
const Food = preload("res://scripts/systems/MonsterFoodService.gd")
const Layout = preload("res://scripts/map_builder/ApprovedMapLayout.gd")
var game: Node
var rows: Array = []
var failures: Array = []
var out := "user://0172/"

func _ready() -> void: run.call_deferred()
func frames(n: int = 5) -> void:
	for _i in n: await get_tree().process_frame
func write_json(path: String, value) -> void:
	var f := FileAccess.open(out+path,FileAccess.WRITE)
	f.store_string(JSON.stringify(value,"\t")); f.close()
func view() -> Node: return game.ui_layer.get_node_or_null("ApprovedMapManagement")
func capture(id: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var scale := minf(1,960.0/maxi(image.get_width(),image.get_height()))
	image.resize(roundi(image.get_width()*scale),roundi(image.get_height()*scale),Image.INTERPOLATE_LANCZOS)
	if image.save_png(out+id+".png")!=OK: failures.append("capture "+id)
func checkpoint(id: String) -> void:
	write_json("phase.json",{"id":id,"ticks_ms":Time.get_ticks_msec(),"screen":game.current_screen})
	var start := Time.get_ticks_msec()
	while not FileAccess.file_exists(out+"continue_"+id):
		await get_tree().create_timer(.1).timeout
		if Time.get_ticks_msec()-start>90000:
			failures.append("Host checkpoint timeout "+id); break
func sample(id: String, seconds: float = 15.0) -> void:
	var start := Time.get_ticks_usec()
	var previous := start
	var durations: Array[float] = []
	var active := 0
	var begin_combat: float = game.combat_time
	while Time.get_ticks_usec()-start<int(seconds*1000000):
		await get_tree().process_frame
		if view()==null or view().battle==null or not view().battle.running:
			failures.append(id+" ended before the sample window"); break
		var now := Time.get_ticks_usec()
		durations.append(float(now-previous)/1000.0); previous = now
		if is_instance_valid(view()) and view().battle!=null and view().battle.running: active += 1
	durations.sort()
	var elapsed := float(Time.get_ticks_usec()-start)/1000000.0
	rows.append({"id":id,"frames":durations.size(),"seconds":elapsed,"fps":durations.size()/elapsed,
		"frame_p95_ms":0.0 if durations.is_empty() else durations[mini(durations.size()-1,int(durations.size()*.95))],
		"engine_fps":Engine.get_frames_per_second(),"static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),
		"vram_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"active_battle_frames":active,"combat_begin":begin_combat,"combat_end":game.combat_time,
		"monsters":game.monster_units.size(),"enemies":game.enemy_units.size()})
	if active==0: failures.append(id+" did not run a live battle")
	write_json("samples.json",rows)
func enter_day(day: int) -> void:
	game._onboarding_reset_game()
	game.campaign_save_enabled = false; game.campaign_auxiliary_save_enabled = false
	game.campaign_save_v4_enabled = false; game.campaign_save_v5_enabled = false; game.campaign_save_v6_enabled = false
	GameState.player_name = "Perf Tester"; GameState.difficulty = "normal"
	game.start_flow.fresh = true; game.start_flow.intro_complete = false; game.start_flow.command_seen = true; game.start_flow.guide_step = 99
	game.onboarding_enabled = false; game.story_feature_enabled = false
	game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
	game.tutorial_manager.active = false; game.tutorial_gate_enabled = false
	game._set_screen("management",false)
	var v := view()
	if v==null: get_tree().quit(2); return
	# Suppress only narrative/recruitment gates in this rendered battle fixture.
	# Deployment still uses the production eligible roster and food budget below.
	v.monster_ui.unlock_all = true
	await frames(12)
	game.start_flow.set_process(false)
	game.start_flow.intro_complete = true
	game.selected_contract_ids.assign(["spore_healer","stone_sentinel"])
	v.placement = Buildings.initial(game,"F" if day==1 else "C")
	v.placement.day = day; v.placement.stage = 1 if day==1 else 5
	v.placement.food_state = Food.fresh(); v.placement.resources = {"gold":1200,"mana":600,"food":Food.capacity(day)}
	v.state = Layout.read(str(v.placement.grade))
	GameState.day = day; GameState.max_day = 30
	GameState.demon_lord_max_hp = 1500; GameState.demon_lord_hp = 1500; GameState.food_state = Food.fresh()
	v.monster_ui.members = Members.roster(); v.monster_ui.food_income = Food.income(day)
	game.monster_roster.clear()
	for member in v.monster_ui.members.values():
		var species := str(member.species_id)
		var joined := int(DataRegistry.monster(species).get("join_day",1))
		if Recruits.FALLBACK.has(species): joined = int(Recruits.FALLBACK[species])
		if species in game.selected_contract_ids: joined = 1
		var level := 1+floori(maxi(0,day-joined)/3.0)
		member.stats.max_hp = int(member.stats.max_hp)+(level-1)*20
		member.stats.atk = int(member.stats.atk)+(level-1)*3
		member.stats.def = int(member.stats.def)+(level-1)
		game.monster_roster[species] = {"level":level,"exp":0,"bond":0,"bond_rank":0,"unlocked_memory_ids":[],"specialization_id":""}
	v.monster_ui.assignments = Members.auto_place(v.placement,v.monster_ui.members,Recruits.eligible(game,v.monster_ui.members,day),Food.income(day))
	v.render_map(); v.show_default(); v.update_wallet(); await frames(12)
	seed(130401)
func begin_battle() -> bool:
	# Independent daily benchmark: bypass campaign choice gates, retain the
	# production map, legal placement, wave/AI/skills and rendered physics.
	var v := view()
	if v==null or v.monster_ui.assignments.is_empty(): return false
	v.sync_campaign_wallet(); game._ensure_story_battle_scope(); game._apply_campaign_combat_entry(GameState.day)
	v.monster_ui.set_mode("battle"); v.monster_ui.unit_layer.hide()
	v.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	v.battle.begin(v); v.show_battle_controls()
	return v.battle.running
func finish_battle() -> void:
	var v := view()
	if v!=null and v.battle!=null:
		game.start_flow.abandon_battle(v); v.battle = null
	game.combat_paused = false
func run() -> void:
	var validate := OS.get_cmdline_user_args().has("--validate-fixture")
	if OS.get_name()!="Android" and not (validate and ProjectSettings.globalize_path("user://").contains("android_0172")): get_tree().quit(2); return
	get_tree().create_timer(240).timeout.connect(func(): get_tree().quit(2))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	Engine.max_fps = 60
	UISettings.set_skill_cutscene_policy("off",false); UISettings.set_combat_cutin_mode("off",false)
	game = Game.instantiate()
	game.campaign_save_enabled = false; game.campaign_auxiliary_save_enabled = false
	game.campaign_save_v4_enabled = false; game.campaign_save_v5_enabled = false; game.campaign_save_v6_enabled = false
	add_child(game); await frames(12)
	game.continuity.acknowledge_update(); LanguageSettings.set_locale("ko",false)
	if validate:
		for day in [1,27]:
			await enter_day(day)
			if not begin_battle(): failures.append("start DAY"+str(day))
			await frames(6)
			print("0172 FIXTURE ",day," ",game.current_screen," ",game.monster_units.size()," ",JSON.stringify(game._management_start_state(true)))
			finish_battle()
		write_json("fixture_validation.json",{"failures":failures})
		game._shutdown_audio_for_exit(); game.queue_free(); await frames(4)
		get_tree().quit(0 if failures.is_empty() else 1); return
	write_json("title.json",{"engine_to_title_ms":Time.get_ticks_msec(),"screen":game.current_screen,"window":str(get_window().size),"renderer":RenderingServer.get_current_rendering_method()})
	await capture("title"); await checkpoint("title")
	await enter_day(1)
	await capture("map"); await checkpoint("map")
	game.onboarding_dialogue_queue = [{"speaker":"CHR_GOLDIN","emotion":"accounting","text":"보상 정산 완료. 악명 +1, 골드 소량. 위엄은 장부상 무형자산입니다. 다음 방어 준비까지 확인하겠습니다."}]
	game.onboarding_dialogue_index = 0; game._set_screen("dialogue",false); await frames(12)
	await capture("portrait"); await checkpoint("portrait")
	game.onboarding_dialogue_queue.clear()
	await enter_day(1)
	var v := view()
	if not begin_battle(): failures.append("DAY1 start failed")
	await get_tree().create_timer(4).timeout
	if v.battle!=null: v.battle.set_pause_state(true)
	await frames(4); await capture("combat")
	if v.battle!=null: v.battle.set_pause_state(false)
	await sample("day1",5.0)
	if v.battle!=null: v.battle.set_pause_state(true)
	await checkpoint("day1"); finish_battle()
	await enter_day(27); v = view()
	if not begin_battle(): failures.append("DAY27 start failed")
	await get_tree().create_timer(4).timeout
	await sample("day27")
	if v.battle!=null: v.battle.set_pause_state(true)
	await checkpoint("day27")
	await checkpoint("background")
	await frames(30); await checkpoint("resumed")
	write_json("result.json",{"failures":failures,"samples":rows,"window":str(get_window().size),"fps_cap":Engine.max_fps,"physics_hz":Engine.physics_ticks_per_second,"real_device":false})
	finish_battle(); game.campaign_autosave_pending = false; game._shutdown_audio_for_exit()
	game.queue_free(); await frames(4)
	get_tree().quit(0 if failures.is_empty() else 1)
