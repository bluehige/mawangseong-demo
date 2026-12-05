extends "res://tools/tests/V140Stage45BTest.gd"
const Report = preload("res://scripts/systems/DifficultyBattleReport.gd")
const Grade = preload("res://scripts/map_builder/ApprovedGradeProgression.gd")

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false)
	if "seal_only=true" in OS.get_cmdline_user_args() or "seal_last=true" not in OS.get_cmdline_user_args(): await check_seal_fresh_screens()
	if "seal_only=true" in OS.get_cmdline_user_args():
		await release()
		print("V140_SEAL checks=",checks," failures=",failures)
		get_tree().quit(0 if failures.is_empty() else 1)
		return
	check_difficulty_axes()
	await check_comparison_ui()
	await check_defeat_ui_fit()
	await check_lowering()
	await check_new_save_roundtrip()
	if "gui_profiles=true" in OS.get_cmdline_user_args(): await check_gui_profile_copies()
	check_report()
	await check_retry_flow()
	await check_retry_first_ending()
	if "seal_last=true" in OS.get_cmdline_user_args(): await check_seal_fresh_screens()
	await begin_kernel()
	check_actual_axes()
	check_watch_slow_lifetime()
	game.combat_scene=old_controller
	await release()
	write_json("res://tmp/v140_stage5a/checks.json",{"checks":checks,"failures":failures})
	print("V140_STAGE5A checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_seal_fresh_screens() -> void:
	# Independent persisted fixture: no dependence on lowering/roundtrip test order.
	var previous_seal: bool=Difficulty.feature("clear_seal")
	Difficulty.catalog.features.clear_seal=true
	quiet_new_game(); GameState.day=6; GameState.player_name="SealRegression"; GameState.onboarding_complete=true
	game.campaign_profile.difficulty_seals=[{"difficulty":"hard","cycle":1}]
	game.start_flow.intro_complete=true; game.start_flow.fresh=false
	use_paths("user://seal_regression/")
	game._set_screen("management",false); game._schedule_campaign_autosave("management")
	expect(game._flush_campaign_autosave(),"seal fixture saved through actual campaign writer")
	game.campaign_save_enabled=false
	await release(); await spawn(); use_paths("user://seal_regression/")
	game.campaign_profile.difficulty_seals=[]
	for size in [Vector2i(1280,720),Vector2i(1920,1080)]:
		get_window().size=size
		for rebuild in range(2):
			game._set_screen("title",false); await settle(4)
			check_visible_seal("fresh title "+str(size)+str(rebuild),true)
		game.campaign_profile.difficulty_seals=[{"difficulty":"hard","cycle":1}]
		game._set_screen("ending",false); await settle(4)
		check_visible_seal("actual ending "+str(size),false)
	Difficulty.catalog.features.clear_seal=false
	game._set_screen("title",false); await settle(3)
	expect(game.ui_layer.find_child("DifficultyClearSeal",true,false)==null,"actual title respects disabled seal")
	Difficulty.catalog.features.clear_seal=true
	await release(); await spawn(); use_paths("user://seal_missing_legacy/")
	game.campaign_profile.difficulty_seals=[]
	game.campaign_save_v5_envelope={"profile":{}}
	game._set_screen("title",false); await settle(3)
	expect(game.ui_layer.find_child("DifficultyClearSeal",true,false)==null,"actual old profile without seal builds title")
	game.campaign_save_enabled=false
	game.set_process(false); game.set_physics_process(false)
	Difficulty.catalog.features.clear_seal=previous_seal

func check_visible_seal(context: String, title: bool) -> void:
	var badges: Array=game.ui_layer.find_children("DifficultyClearSeal","Label",true,false)
	expect(badges.size()==1,"one seal after screen rebuild "+context)
	if badges.size()!=1: return
	var badge: Label=badges[0]
	expect(badge.get_parent()==game.ui_layer and badge.is_visible_in_tree(),"CanvasLayer seal visible "+context)
	expect(badge.text==preload("res://scripts/ui/DifficultyFeaturesUI.gd").caption("hard_seal"),"localized seal "+context)
	expect(badge.get_viewport_rect().encloses(badge.get_global_rect()),"seal inside logical viewport "+context)
	expect(badge.get_minimum_size().y<=badge.size.y+1,"seal text fits "+context)
	var art: Control=game.ui_layer.find_child("TitleBackgroundIllustration",true,false) if title else null
	if title:
		expect(art!=null and game.ui_layer.find_child("TitleLogo",true,false)!=null,"actual title background and logo exist "+context)
	# Artwork shares this workspace. Menu/confirmation overlays remain above it.
	var workspace: Control=game.ui_layer.find_child("TitleWorkspace" if title else "CampaignEndingWorkspace",true,false)
	expect(workspace!=null,"actual artwork workspace exists "+context)
	if workspace!=null:
		expect(badge.z_index>workspace.z_index or (badge.z_index==workspace.z_index and badge.get_index()>workspace.get_index()),"seal draws above background/logo workspace "+context)
		for image in workspace.find_children("*","TextureRect",true,false):
			var effective_z: int=image.z_index
			var ancestor: CanvasItem=image.get_parent() as CanvasItem
			while image.z_as_relative and ancestor!=null:
				effective_z+=ancestor.z_index
				if not ancestor.z_as_relative: break
				ancestor=ancestor.get_parent() as CanvasItem
			expect(badge.z_index>effective_z or (badge.z_index==effective_z and badge.get_index()>workspace.get_index()),"seal draws above actual art "+str(image.name)+context)

func check_difficulty_axes() -> void:
	var waves: Dictionary={}
	for day in [5,6,7,8,9]: waves["day_"+str(day)]=[{"enemy_id":"explorer","count":3}]
	for day in [5,6,7,8,9]:
		var scales:=Difficulty.scales("hard",day); scales.count=1.0 # Isolate elite scheduling from ordinary count tuning.
		var manager:=Waves.new(); manager.setup(day,waves,{},scales)
		var elite_day: bool=day in [6,8]
		expect(manager.schedule.size()==(4 if elite_day else 3),"data elite day boundary "+str(day))
		var elites: Array=manager.schedule.filter(func(row): return row.get("difficulty_elite",false))
		expect(elites.size()==(1 if elite_day else 0),"one actual elite packet "+str(day))
		if not elites.is_empty():
			var ordinary: Dictionary=manager.schedule.filter(func(row): return not row.get("difficulty_elite",false))[0]
			expect(is_equal_approx(float(elites[0].get("hp_scale",1.0)),float(ordinary.get("hp_scale",1.0))),"elite adds pressure without an extraHP wall "+str(day))
			expect(is_equal_approx(float(elites[0].get("atk_scale",1.0)),float(ordinary.get("atk_scale",1.0))*2.5),"elite attack data is applied exactly once "+str(day))
	GameState.reset(); GameState.start_difficulty("easy"); GameState.day=6
	var first:=GameState.difficulty_scales()
	GameState.begin_retry()
	expect(is_equal_approx(float(GameState.difficulty_scales().hp),float(first.hp)*.95),"easy retry HP data multiplier")
	for i in range(20): GameState.begin_retry()
	expect(is_equal_approx(float(GameState.difficulty_scales().hp),float(first.hp)*.85),"weakening data floor")
	var snap:=GameState.campaign_snapshot(); GameState.reset()
	expect(GameState.restore_campaign_snapshot(snap) and GameState.retry_count()==21,"retry counter optional snapshot reload")
	GameState.day=7; expect(GameState.retry_count()==0,"new day has no weakening")
	for id in ["normal","hard"]:
		GameState.difficulty=id; GameState.begin_retry()
		expect(GameState.difficulty_scales().hp==Difficulty.scales(id,7).hp,"no penalty or weakening "+id)
	var catalog: Dictionary=Difficulty.catalog.duplicate(true)
	Difficulty.catalog.levels.easy.growth.bond=1.1
	expect(Difficulty.comparison("easy","growth","en").contains("Bond 110%"),"comparison reads independent bond and experience axes")
	for rule in Difficulty.catalog.levels.hard.combat_rules.values(): rule.enabled=false
	Difficulty.catalog.levels.easy.defeat.retry_weakening.enabled=false
	for key in Difficulty.catalog.features: Difficulty.catalog.features[key]=false
	var off:=Waves.new(); off.setup(6,waves,{},Difficulty.scales("hard",6))
	expect(off.schedule.size()==3 and Difficulty.combat_multiplier("hard","thief_theft","multiplier")==1.0 and Difficulty.combat_multiplier("hard","engineer_disable","duration_multiplier")==1.0,"combat axes independently switch off via catalog")
	expect(Difficulty.scales("easy",6,3).hp==Difficulty.scales("easy",6).hp and Difficulty.lower_choices("hard").is_empty() and not Difficulty.feature("retry_assistance"),"retry and presentation switches neutral when off")
	Difficulty.catalog=catalog
	GameState.reset()

func check_comparison_ui() -> void:
	for size in [Vector2i(1280,720),Vector2i(1920,1080)]:
		get_window().size=size
		for locale in ["ko","en","zh_CN"]:
			LanguageSettings.set_locale(locale,false)
			for scale_value in [1.0,1.15,1.3]:
				UISettings.text_scale=scale_value
				game._set_screen("title",false); game.start_flow.open_difficulty(); await settle(3)
				var panel: Control=game.ui_layer.find_child("DifficultyPanel",true,false)
				for id in Difficulty.IDS:
					var copy: Label=panel.find_child("DifficultyCompare_"+id,true,false)
					expect(copy!=null and copy.get_line_count()<=3,"three short features "+locale+id)
					expect(copy.get_visible_line_count()==copy.get_line_count() and copy.get_minimum_size().y<=copy.size.y+1,"comparison fits "+locale+str(size)+str(scale_value)+id)
					expect(not copy.text.contains("%"),"comparison omits numeric table "+id)
					expect(panel.find_children("*","ScrollContainer",true,false).is_empty(),"difficulty has no scroll")
				game.start_flow.cancel_difficulty()
	UISettings.text_scale=1.0; LanguageSettings.set_locale("ko",false)
	Difficulty.catalog.features.comparison=false
	game._set_screen("title",false); game.start_flow.open_difficulty()
	expect(game.ui_layer.find_child("DifficultyCompare_easy",true,false)==null,"comparison can be disabled via data")
	game.start_flow.cancel_difficulty(); game._set_screen("management",false)
	expect(game.ui_layer.find_child("DifficultyBadge",true,false)==null,"management badge follows comparison data switch")
	Difficulty.catalog.features.comparison=true

func check_lowering() -> void:
	quiet_new_game(); GameState.day=6; GameState.onboarding_complete=true
	GameState.difficulty="hard"
	game._set_screen("management",false); await settle(3)
	game._open_settings_screen(); await settle(3)
	var lower: Button=game.ui_layer.find_child("DifficultyLower_normal",true,false)
	expect(lower!=null,"settings lower action")
	if lower!=null:
		lower.pressed.emit(); await settle(2)
		game.ui_layer.find_child("DifficultyLowerCancel",true,false).pressed.emit(); await settle(2)
		expect(GameState.difficulty=="hard" and GameState.difficulty_lowered_history.is_empty(),"confirmation cancel unchanged")
		lower.pressed.emit(); await settle(2)
		game.ui_layer.find_child("DifficultyLowerConfirm",true,false).pressed.emit(); await settle(3)
		expect(GameState.difficulty=="normal" and GameState.difficulty_lowered_history.size()==1,"confirm hard to normal")
	expect(not GameState.lower_difficulty("hard"),"raise blocked")
	expect(GameState.lower_difficulty("easy") and not GameState.lower_difficulty("normal"),"normal to easy only")
	expect(not GameState.hard_clear_eligible(),"lowered run not hard seal eligible")
	game.campaign_completed=true
	game._record_difficulty_clear_seal(); expect(game.campaign_profile.difficulty_seals.is_empty(),"lowered clear awards no seal")
	GameState.difficulty="hard"; GameState.difficulty_lowered_history=[]
	game._record_difficulty_clear_seal(); game._record_difficulty_clear_seal()
	expect(game.campaign_profile.difficulty_seals.size()==1,"hard seal awarded once per cycle")
	game.campaign_completed=false
	game._cancel_settings_changes(); await settle(2)

func check_defeat_ui_fit() -> void:
	quiet_new_game(); GameState.day=12; GameState.difficulty="hard"
	game.result_summary={"win":false,"difficulty_report":{"causes":[{"id":"explorer","amount":120},{"id":"engineer","amount":80},{"id":"thief","amount":40}],"first_down":{"id":"slime","time":5.25},"missed":["explorer","engineer","thief"]}}
	for size in [Vector2i(1280,720),Vector2i(1920,1080)]:
		get_window().size=size
		for locale in ["ko","en","zh_CN"]:
			LanguageSettings.set_locale(locale,false)
			for scale_value in [1.0,1.15,1.3]:
				UISettings.text_scale=scale_value
				game._set_screen("result",false); await settle(2)
				check_difficulty_copy_fit("defeat "+locale+str(size)+str(scale_value))
				game.ui_layer.find_child("DifficultyLower_normal",true,false).pressed.emit(); await settle(2)
				check_difficulty_copy_fit("confirm "+locale+str(size)+str(scale_value))
	UISettings.text_scale=1.0; LanguageSettings.set_locale("ko",false)

func check_difficulty_copy_fit(context: String) -> void:
	for label in game.ui_layer.find_children("Difficulty*","Label",true,false):
		expect(label.get_visible_line_count()==label.get_line_count() and label.get_minimum_size().y<=label.size.y+1,"new label fits "+str(label.name)+context)
	for button in game.ui_layer.find_children("*","Button",true,false):
		if not str(button.name).begins_with("DifficultyLower") and str(button.name) not in ["ResultEditPlacement","ResultRetrySamePlacement"]: continue
		var width: float=button.get_theme_font("font").get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size")).x
		expect(width<button.size.x-32,"new button fits "+str(button.name)+context)

func check_new_save_roundtrip() -> void:
	quiet_new_game(); GameState.day=6; GameState.player_name="DifficultyRoundtrip"; GameState.onboarding_complete=true
	GameState.difficulty="hard"; GameState.lower_difficulty("normal"); GameState.begin_retry()
	game.campaign_profile.difficulty_seals=[{"difficulty":"hard","cycle":1}]
	game.start_flow.intro_complete=true; game.start_flow.fresh=false
	use_paths("user://difficulty_stage5/")
	game._set_screen("management",false); game._schedule_campaign_autosave("management")
	expect(game._flush_campaign_autosave(),"new difficulty optional fields save "+game.campaign_save_error)
	game.campaign_save_enabled=false
	await release(); await spawn(); use_paths("user://difficulty_stage5/")
	game._continue_campaign_save(); await settle(4)
	expect(GameState.difficulty=="normal" and GameState.difficulty_lowered_history.size()==1 and GameState.retry_count()==1,"lowering and retry reload without reraising")
	expect(game.campaign_profile.get("difficulty_seals",[]).size()==1,"earned cosmetic seal survives save reload")
	game.campaign_save_enabled=false; game.set_process(false); game.set_physics_process(false)

func check_gui_profile_copies() -> void:
	for profile in ["day12_run1","run2_day16"]:
		var output:=OS.get_environment("MAWANG_QA_OUTPUT")
		var folder: String="res://"+(output if output!="" else "tmp/v140_stage5a")+"/gui_copies/"+profile+"/"
		expect(FileAccess.file_exists(folder+"campaign_save_v6.json"),"0189c copy available "+profile)
		if not FileAccess.file_exists(folder+"campaign_save_v6.json"): continue
		use_paths(folder)
		game._continue_campaign_save(); await settle(4)
		expect(game.campaign_save_status=="valid" and game.current_screen=="management","0189c valid continue "+profile+game.campaign_save_error)
		expect(GameState.day==(12 if profile=="day12_run1" else 16),"0189c date preserved "+profile)
		game.campaign_save_enabled=false

func check_report() -> void:
	var report:=Report.fresh()
	for row in [["a",20],["b",50],["c",10],["d",30]]: Report.record(report,"throne",row[0],row[1],1)
	Report.record(report,"down","slime",0,2); Report.record(report,"down","imp",0,3)
	Report.record(report,"escaped","thief",0,4)
	var summary:=Report.summary(report)
	expect(summary.causes.size()==3 and summary.causes[0].id=="b" and summary.causes[2].id=="a","top3 actual damage sorted")
	expect(summary.first_down.id=="slime" and summary.first_down.time==2,"first ally down retained")
	expect("thief" in summary.missed and Report.summary({}).causes.is_empty(),"escaped enemy and old missing report")

func check_retry_flow() -> void:
	for day in [1,30]:
		quiet_new_game(); GameState.day=day; GameState.onboarding_complete=true
		game.start_flow.fresh=false; game.start_flow.intro_complete=true; game.start_flow.guide_step=5; game.start_flow.command_seen=true
		if day==30:
			game.campaign_chapter_two_started=true; game.first_promotion_completed=true
			game.castle_art_stage="stage_04_citadel"; game.castle_evolution_history.assign(["stage_01_cave","stage_02_castle","stage_03_keep","stage_04_citadel"])
			game.campaign_stage_two_unlock_ready=true; game.campaign_chapter_three_clear=true; game.campaign_final_upgrade_ready=true; game.campaign_final_preparation_confirmed=true
			game._sync_castle_stage_content(); game.runtime_plot_layout={}; game._setup_dungeon_graph()
			for id in DataRegistry.raid_missions: game.completed_raids[id]=1
		Grade.reset_campaign_map(game)
		game._set_screen("management",false); await settle(3)
		game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
		if game.current_screen!="management": game._set_screen("management",false)
		var map_view: Node=game.ui_layer.find_child("ApprovedMapManagement",true,false)
		map_view.set_physics_process(false); map_view.monster_ui.set_mode("place"); map_view.monster_ui.auto_place()
		var assigned: Dictionary=map_view.monster_ui.assignments.duplicate(true)
		game.result_summary={"win":false,"difficulty_report":{"causes":[{"id":"explorer","amount":120},{"id":"engineer","amount":80},{"id":"thief","amount":40}],"first_down":{"id":"slime","time":5.25},"missed":["explorer","engineer","thief"]}}
		GameState.defeat=true; GameState.demon_lord_hp=0
		game._set_screen("result",false); await settle(2)
		var edit: Button=game.ui_layer.find_child("ResultEditPlacement",true,false)
		expect(edit!=null,"edit placement retry action DAY"+str(day))
		if edit!=null: edit.pressed.emit()
		await settle(3)
		expect(game.current_screen=="management" and game.onboarding_dialogue_queue.is_empty(),"edit retry reaches preparation without dialogue DAY"+str(day))
		game.result_summary={"win":false}; GameState.defeat=true; GameState.demon_lord_hp=0
		game._set_screen("result",false); await settle(2)
		var retry_button: Button=game.ui_layer.find_child("ResultRetrySamePlacement",true,false)
		expect(retry_button!=null,"same-placement retry action DAY"+str(day))
		if retry_button!=null: retry_button.pressed.emit()
		await settle(5)
		var new_view: Node=game.ui_layer.find_child("ApprovedMapManagement",true,false)
		expect(game.current_screen=="combat" and new_view!=null and new_view.battle!=null,"retry starts real battle without dialogue DAY"+str(day))
		expect(new_view!=null and new_view.monster_ui.assignments==assigned,"retry preserves exact placement DAY"+str(day))
		expect(GameState.retry_count()==2 and game._retry_skip_presentation(),"day-scoped retry flag DAY"+str(day))
		await release(); await spawn(); game.set_process(false); game.set_physics_process(false)

func check_actual_axes() -> void:
	clear_kernel(); GameState.difficulty="hard"; GameState.gold=500
	var thief: Node=enemy("thief",battle.map.center("vault"))
	thief.goal_room="vault"; battle.tick_theft(thief,5)
	expect(GameState.gold==375,"hard actual theft125")
	var victim: Node=enemy("explorer",battle.map.center("throne"))
	var hp:=GameState.demon_lord_hp
	battle._finish_throne_hit(victim,50)
	var summary:=Report.summary(game.get_meta("difficulty_battle_report",{}))
	expect(not summary.causes.is_empty() and summary.causes[0].amount==hp-GameState.demon_lord_hp,"actual throne damage attributed after ward")
	clear_kernel(); GameState.difficulty="hard"
	var engineer: Node=enemy("engineer")
	engineer.goal_room="barracks"; engineer.set_meta("goal_type","facility")
	engineer.position=battle.goal_point(engineer); engineer.attack_cooldown=0
	battle.update_room_effects(.1)
	battle.telegraphs.tick(2.6)
	expect(is_equal_approx(float(battle.map.rooms.barracks.get("disabled_until",0))-game.combat_time,12.5),"actual hard engineer disable12.5 seconds")
	clear_kernel(); GameState.difficulty="normal"
	var elite_packet: Dictionary={"hp_scale":1.25,"atk_scale":1.15,"difficulty_elite":true}
	battle.spawn_enemy("explorer",elite_packet)
	expect(game.enemy_units[-1].get_meta("difficulty_elite",false),"actual enemy carries elite rank")

func check_retry_first_ending() -> void:
	quiet_new_game(); GameState.day=30; GameState.onboarding_complete=true; GameState.begin_retry()
	game.story_director.cancel_active_scene(); game.story_director.setup(game.story_catalog,30)
	game.story_feature_enabled=true
	expect(not game._story_begin_trigger("precombat_confirmed"),"retry suppresses repeated preparation story")
	var opened: bool=game._story_begin_trigger("ending_entered",{"win":true,"resolved_ending_id":"true_demon_castle"},"ending","show_campaign_ending")
	expect(opened and game.current_screen=="dialogue" and game.story_director.current_scene().id=="STORY_D30_ENDING","retry victory still opens first-seen ending story")
	game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
	game.story_feature_enabled=false

func check_watch_slow_lifetime() -> void:
	clear_kernel()
	var foe:=enemy()
	var origin: Vector2=battle.map.world(view.placement.defense_points.watchtower[0])
	foe.position=origin
	var normal_speed: float=foe.effective_move_speed()
	battle.update_room_effects(.05)
	var aura: float=foe.get_meta("facility_move_factor",1.0)
	expect(aura<1.0 and is_equal_approx(foe.effective_move_speed(),normal_speed*aura),"watch aura affects actual movement speed")
	foe.apply_slow(3.0,.55)
	expect(is_equal_approx(foe.effective_move_speed(),normal_speed*.55),"strongest slow wins instead of multiplying")
	for tick in range(70):
		foe.position=origin
		battle.update_room_effects(.05)
		foe._physics_process(.05)
	expect(foe.slow_timer<=0 and is_equal_approx(foe.slow_factor,1.0),"persistent watch aura cannot extend three-second skill slow")
	expect(is_equal_approx(foe.effective_move_speed(),normal_speed*aura),"expired skill returns to watch aura speed")
	foe.position=Vector2(-9999,-9999); battle.update_room_effects(.05)
	expect(is_equal_approx(foe.effective_move_speed(),normal_speed),"leaving watch aura restores normal movement")
	foe.apply_slow(3.0,.6); foe.position=origin
	battle.map.rooms.watchtower.disabled_until=game.combat_time+10
	battle.update_room_effects(.05)
	expect(is_equal_approx(foe.effective_move_speed(),normal_speed*.6) and is_equal_approx(foe.slow_timer,3.0),"disabled watch leaves unrelated skill and lifetime intact")
	battle.map.rooms.watchtower.disabled_until=0
