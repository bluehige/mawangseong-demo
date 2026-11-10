extends "res://tools/tests/DialogueOverflowTest.gd"
## Full 0160a-selected corpus through unchanged 0121b control factories.
const FULL_OUT := "res://tmp/v131_text/full/"

func shaped(text: String, font: Font, pixels: int) -> float:
	for token in ["{{player_name}}","{name}","{player_name}","{player}","{darklord_name}","<PLAYER_NAME>"]:
		text=text.replace(token,"W".repeat(12))
	var width := 0.0
	for line in text.split("\n"): width=maxf(width,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x)
	return width

func run() -> void:
	for flag in ["1","2","5","6","7","10"]:ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	game=load("res://scenes/game/GameRoot.tscn").instantiate()
	game.campaign_save_enabled=false;game.campaign_auxiliary_save_enabled=false;game.campaign_save_v5_enabled=false;game.campaign_save_v6_enabled=false
	add_child(game);await frames(10)
	game.set_process(false);game.set_physics_process(false);game.start_flow.set_process(false)
	game.current_screen="dialogue";game.story_feature_enabled=false;game.tutorial_gate_enabled=false;game.tutorial_manager.active=false
	GameState.player_name="W".repeat(12)
	var rows: Array=JSON.parse_string(FileAccess.get_file_as_string(FULL_OUT+"manifest.json"))
	var selected: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FULL_OUT+"qa_selected.json"))
	var width_failures: Array=[]
	var width_checks := 0
	phase="after"
	for resolution in [Vector2i(1280,720),Vector2i(1920,1080)]:
		get_window().size=resolution
		for scale_value in [1.0,1.15]:
			UISettings.set_text_scale(scale_value,false)
			for locale in ["ko","en","zh_CN"]:
				LanguageSettings.set_locale(locale,false);await build_profiles()
				for row in rows:
					if row.locale!=locale:continue
					var after: String=selected[row.output_key]
					for route in routes(row):
						var profile_id: String="dialogue" if route=="bond_memory_duo_join" else "log" if route=="achievement_list" else route
						if not profiles.has(profile_id):continue
						var p: Dictionary=profiles[profile_id]
						var control: Control=p.control
						var font: Font=control.get_theme_font("normal_font" if control is RichTextLabel else "font")
						var before_width:=shaped(row.text,font,p.font_size)
						var after_width:=shaped(after,font,p.font_size)
						width_checks+=1
						if after_width>before_width+0.001:width_failures.append({"key":row.output_key,"route":route,"scale":scale_value,"resolution":str(resolution),"before":before_width,"after":after_width})
						var measured: Dictionary=row.duplicate();measured.key="text" if row.key=="text_ko" else row.key
						measure(measured,after,route,locale,resolution,scale_value)
				print("FULL_LAYOUT ",resolution," ",scale_value," ",locale)
	var file:=FileAccess.open(FULL_OUT+"final_metrics.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"width_checks":width_checks,"width_failures":width_failures,"overflow_counts":counts,"violations":violations,"checks":checks,"failures":failures},"\t"));file.close()
	clear();game.campaign_autosave_pending=false;game._shutdown_audio_for_exit();game.queue_free();await frames(8)
	print("FULL_LAYOUT_RESULT widths=",width_checks," width_failures=",width_failures.size()," overflow=",violations.size()," failures=",failures.size())
	get_tree().quit(0 if width_failures.is_empty() and violations.is_empty() and failures.is_empty() else 1)
