extends Node
## Test-export autoload. Reads real authored scenes; never ships in project.godot.
var game: Node
var checks := 0
var failures: Array[String]=[]
var captures: Array=[]

func expect(ok: bool, detail: String) -> void:
	checks+=1
	if not ok:failures.append(detail)

func settle(count: int=12) -> void:
	for i in count:await get_tree().process_frame
	await RenderingServer.frame_post_draw

func capture(name: String, expected: String, control: Control) -> void:
	await settle()
	if control is RichTextLabel:
		expect(control.get_meta("dialogue_full_text",control.text)==expected,"authored body: "+name)
		expect(control.get_content_height()<=control.size.y+1,"visible body fits: "+name)
	elif control is Label:
		expect(control.text==expected,"authored label: "+name)
	var image:=get_viewport().get_texture().get_image()
	image.resize(960,540,Image.INTERPOLATE_LANCZOS)
	var target:=OS.get_environment("V131_TEXT_CAPTURE_DIR").path_join(name+".png")
	expect(image.save_png(target)==OK,"capture saved: "+name)
	captures.append({"path":target,"text":expected,"locale":LanguageSettings.locale,"width":image.get_width(),"height":image.get_height()})

func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--dialogue-pilot"):return
	await settle(40)
	game=get_tree().current_scene.get_node("GameRoot")
	game.campaign_save_enabled=false;game.campaign_auxiliary_save_enabled=false
	game.campaign_save_v5_enabled=false;game.campaign_save_v6_enabled=false;game.campaign_autosave_pending=false
	game.tutorial_gate_enabled=false;game.tutorial_manager.active=false
	game.set_process(false);game.set_physics_process(false);game.start_flow.set_process(false)
	game.start_flow.fresh=true;game.start_flow.intro_complete=true;game.start_flow.guide_step=5;game.start_flow.command_seen=true
	GameState.player_name="Pilot";GameState.day=1
	get_window().size=Vector2i(960,540)
	UISettings.set_text_scale(1.0,false)
	LanguageSettings.set_locale("ko",false)
	# Real DAY1 prologue screen, as opposed to a mock dialogue label.
	game.start_flow.prologue_index=1
	game._set_screen("prologue",false)
	await settle()
	var expected: String=game.start_flow.catalog.ko.prologue[1]
	var prologue: Label=null
	var queue: Array=[game.ui_layer]
	while not queue.is_empty():
		var node: Node=queue.pop_back()
		if node is Label and node.text==expected:prologue=node
		queue.append_array(node.get_children())
	expect(prologue!=null,"real prologue control found")
	if prologue!=null:await capture("01-ko-prologue",expected,prologue)
	# The original director loads the rewritten DAY2 Nia cue and localization catalog.
	LanguageSettings.set_locale("en",false)
	game.story_feature_enabled=true;game.campaign_cycle_index=1;GameState.day=2
	game.story_director.reset_for_new_game()
	var started: bool=game.story_director.start_scene("STORY_D02_MANAGEMENT_ENTRY",game._story_context(),"title","",true)
	expect(started,"real Nia scene starts")
	if started:
		game.story_director.cursor=5
		game.story_director.current_cue_id="STORY_D02_MANAGEMENT_ENTRY_006"
		game._story_show_active_scene();await settle()
		expected=LanguageSettings.localized_story_catalogs.en.cues.STORY_D02_MANAGEMENT_ENTRY_006
		await capture("02-en-nia",expected,game.story_presenter.page_body)
	# V130R's own translated document is passed through its production legacy path.
	game.story_director.reset_for_new_game();game.story_feature_enabled=false
	LanguageSettings.set_locale("zh_CN",false)
	var doc: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/v130r/story/localization_story_zh_cn.json"))
	var cues: Array=[]
	for scene in doc.documents["join_scenes.json"].scenes:
		if scene.id=="V130R_JOIN_RIVER_FROG":cues=scene.cues
	var lines: Array=[]
	for cue in cues:lines.append({"id":cue.id,"speaker":cue.speaker_id,"speaker_label":cue.speaker_label,"emotion":cue.portrait_emotion,"text":cue.text,"v130r_text":true})
	expect(lines.size()==8,"all frog scene lines preserved")
	game._onboarding_begin_dialogue(lines,"title","")
	game.onboarding_dialogue_index=7;game._story_refresh_dialogue_ui();await settle()
	await capture("03-zh-frog",str(cues[7].text),game.story_presenter.page_body)
	expect(captures.size()==3,"three actual EXE captures")
	var file:=FileAccess.open(OS.get_environment("V131_TEXT_CAPTURE_DIR").path_join("exe-evidence.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"executable":OS.get_executable_path(),"user_dir":OS.get_user_data_dir()},"\t"));file.close()
	game.campaign_autosave_pending=false;game._shutdown_audio_for_exit()
	print("DIALOGUE_PILOT_EXE checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
