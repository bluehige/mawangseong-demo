extends "res://tools/tests/DialoguePilotExeProbe.gd"
## QA-export autoload only: two production dialogue paths in each language.

func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--dialogue-full"):return
	await settle(40)
	game=get_tree().current_scene.get_node("GameRoot")
	game.campaign_save_enabled=false;game.campaign_auxiliary_save_enabled=false;game.campaign_save_v5_enabled=false;game.campaign_save_v6_enabled=false;game.campaign_autosave_pending=false
	game.tutorial_gate_enabled=false;game.tutorial_manager.active=false
	game.set_process(false);game.set_physics_process(false);game.start_flow.set_process(false)
	game.start_flow.fresh=true;game.start_flow.intro_complete=true;game.start_flow.guide_step=5;game.start_flow.command_seen=true
	GameState.player_name="W".repeat(12)
	get_window().size=Vector2i(960,540);UISettings.set_text_scale(1.0,false)
	for locale in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(locale,false)
		game.story_feature_enabled=true;game.campaign_cycle_index=1;GameState.day=1
		game.story_director.reset_for_new_game()
		var started: bool=game.story_director.start_scene("STORY_D01_MANAGEMENT_ENTRY",game._story_context(),"title","",true)
		expect(started,locale+" real DAY1 scene starts")
		if started:
			game.story_director.cursor=4;game.story_director.current_cue_id="STORY_D01_MANAGEMENT_ENTRY_005"
			game._story_show_active_scene();await settle()
			var expected: String=LanguageSettings.story_text(game.story_director.current_cue(),GameState.player_name)
			await capture(locale+"-01-day1",expected,game.story_presenter.page_body)
		game.story_director.reset_for_new_game();game.story_feature_enabled=false
		var source: String="res://data/v130r/story/join_scenes.json" if locale=="ko" else "res://data/v130r/story/localization_story_"+("en" if locale=="en" else "zh_cn")+".json"
		var doc: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(source))
		if locale!="ko":doc=doc.documents["join_scenes.json"]
		var cues: Array=[]
		for scene in doc.scenes:
			if scene.id=="V130R_JOIN_RIVER_FROG":cues=scene.cues
		var lines: Array=[]
		for cue in cues:lines.append({"id":cue.id,"speaker":cue.speaker_id,"speaker_label":cue.speaker_label,"emotion":cue.portrait_emotion,"text":cue.text,"v130r_text":true})
		expect(lines.size()==8,locale+" complete authored frog scene")
		game._onboarding_begin_dialogue(lines,"title","")
		game.onboarding_dialogue_index=7;game._story_refresh_dialogue_ui();await settle()
		await capture(locale+"-02-frog",str(cues[7].text),game.story_presenter.page_body)
		game.onboarding_dialogue_queue.clear()
	expect(captures.size()==6,"six actual Windows EXE captures")
	var file:=FileAccess.open(OS.get_environment("V131_TEXT_CAPTURE_DIR").path_join("exe-evidence.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"executable":OS.get_executable_path(),"user_dir":OS.get_user_data_dir()},"\t"));file.close()
	game.campaign_autosave_pending=false;game._shutdown_audio_for_exit()
	print("DIALOGUE_FULL_EXE checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
