extends "res://tools/tests/DialoguePilotExeProbe.gd"
## QA export only. Every expected sentence is loaded from the supplied inputs.

func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--dialogue-claude"):return
	await settle(40)
	game=get_tree().current_scene.get_node("GameRoot")
	game.campaign_save_enabled=false;game.campaign_auxiliary_save_enabled=false
	game.campaign_save_v5_enabled=false;game.campaign_save_v6_enabled=false;game.campaign_autosave_pending=false
	game.tutorial_gate_enabled=false;game.tutorial_manager.active=false
	game.set_process(false);game.set_physics_process(false);game.start_flow.set_process(false)
	game.start_flow.fresh=true;game.start_flow.intro_complete=true;game.start_flow.guide_step=5;game.start_flow.command_seen=true
	GameState.player_name="W".repeat(12)
	get_window().size=Vector2i(960,540);UISettings.set_text_scale(1.0,false)
	var plan: Array=JSON.parse_string(FileAccess.get_file_as_string("res://scripts/DialogueClaudeCapturePlan.json"))
	for entry in plan:
		LanguageSettings.set_locale(entry.locale,false)
		game.story_feature_enabled=true;game.campaign_cycle_index=1;GameState.day=int(entry.day)
		game.story_director.reset_for_new_game()
		var started: bool=game.story_director.start_scene(entry.scene,game._story_context(),"title","",true)
		expect(started,entry.name+" production scene starts")
		if not started:continue
		var found := false
		for index in game.story_director._active_cues.size():
			if str(game.story_director._active_cues[index].id)==str(entry.id):
				game.story_director.cursor=index;game.story_director.current_cue_id=entry.id;found=true;break
		expect(found,entry.name+" supplied cue found")
		if not found:continue
		var actual: String=LanguageSettings.story_text(game.story_director.current_cue(),GameState.player_name)
		expect(actual==str(entry.expected),entry.name+" exact supplied UTF-8 sentence")
		game._story_show_active_scene();game._story_refresh_dialogue_ui();await settle()
		await capture(entry.name,actual,game.story_presenter.page_body)
	expect(captures.size()==6,"six actual Windows EXE captures")
	var file:=FileAccess.open(OS.get_environment("V131_TEXT_CAPTURE_DIR").path_join("exe-evidence.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"executable":OS.get_executable_path(),"user_dir":OS.get_user_data_dir()},"\t"));file.close()
	game.campaign_autosave_pending=false;game._shutdown_audio_for_exit()
	print("DIALOGUE_CLAUDE_EXE checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
