extends "res://tools/tests/DialogueOverflowTest.gd"
## Reuses 0121b's actual control factories, font routing and box profiles.
const REWRITE_OUT := "res://tmp/v131_text/"

func run() -> void:
	var mode := "inventory"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--rewrite-mode="): mode=arg.get_slice("=",1)
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	game=load("res://scenes/game/GameRoot.tscn").instantiate()
	game.campaign_save_enabled=false;game.campaign_auxiliary_save_enabled=false;game.campaign_save_v5_enabled=false;game.campaign_save_v6_enabled=false
	add_child(game);await frames(10)
	game.set_process(false);game.set_physics_process(false);game.start_flow.set_process(false)
	game.current_screen="dialogue";game.story_feature_enabled=false;game.tutorial_gate_enabled=false;game.tutorial_manager.active=false
	GameState.player_name="W".repeat(12)
	if mode=="final":
		await verify_final()
		return
	var rows: Array=JSON.parse_string(FileAccess.get_file_as_string(REWRITE_OUT+("inventory.json" if mode=="inventory" else "pilot.json")))
	var candidates: Dictionary={}
	if mode=="candidates":candidates=JSON.parse_string(FileAccess.get_file_as_string(REWRITE_OUT+"candidates.json"))
	var metrics: Dictionary={}
	UISettings.set_text_scale(1.0,false)
	get_window().size=Vector2i(1920,1080)
	for locale in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(locale,false);await build_profiles()
		for row in rows:
			if row.locale!=locale:continue
			var text: String=str(candidates.get(row.get("output_key",""),row.text))
			# Shaped width of the longest authored line, with worst-case player name.
			for token in ["{{player_name}}","{name}","{player_name}","{player}","{darklord_name}","<PLAYER_NAME>"]:
				text=text.replace(token,"W".repeat(12))
			var values: Dictionary={}
			for route in routes(row):
				var profile_id: String="dialogue" if route=="bond_memory_duo_join" else "log" if route=="achievement_list" else route
				if not profiles.has(profile_id):continue
				var p: Dictionary=profiles[profile_id]
				var control: Control=p.control
				var font: Font=control.get_theme_font("normal_font" if control is RichTextLabel else "font")
				var width := 0.0
				for line in text.split("\n"):
					width=maxf(width,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,p.font_size).x)
				values[route]={"width":width,"box_width":p.width,"box_height":p.height,"font_size":p.font_size,"scroll":p.scroll}
			metrics[row.uid]=values
	var file:=FileAccess.open(REWRITE_OUT+("inventory_metrics.json" if mode=="inventory" else "candidate_metrics.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(metrics));file.close()
	clear();game.campaign_autosave_pending=false;game._shutdown_audio_for_exit();game.queue_free();await frames(8)
	print("REWRITE_MEASURE rows=",metrics.size()," mode=",mode)
	get_tree().quit()

func shaped_width(text: String, font: Font, pixels: int) -> float:
	for token in ["{{player_name}}","{name}","{player_name}","{player}","{darklord_name}","<PLAYER_NAME>"]:
		text=text.replace(token,"W".repeat(12))
	var result := 0.0
	for line in text.split("\n"):result=maxf(result,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x)
	return result

func verify_final() -> void:
	var rows: Array=JSON.parse_string(FileAccess.get_file_as_string(REWRITE_OUT+"pilot.json"))
	var candidates: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(REWRITE_OUT+"candidates.json"))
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
					var after: String=candidates[row.output_key]
					for route in routes(row):
						var profile_id: String="dialogue" if route=="bond_memory_duo_join" else "log" if route=="achievement_list" else route
						if not profiles.has(profile_id):continue
						var p: Dictionary=profiles[profile_id]
						var c: Control=p.control
						var font: Font=c.get_theme_font("normal_font" if c is RichTextLabel else "font")
						var before_width:=shaped_width(row.text,font,p.font_size)
						var after_width:=shaped_width(after,font,p.font_size)
						width_checks+=1
						if after_width>before_width+0.001:
							width_failures.append({"key":row.output_key,"route":route,"scale":scale_value,"resolution":str(resolution),"before":before_width,"after":after_width})
						var measured_row: Dictionary=row.duplicate()
						measured_row.key="text" if row.key=="text_ko" else row.key
						measure(measured_row,after,route,locale,resolution,scale_value)
	var file:=FileAccess.open(REWRITE_OUT+"final_metrics.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"width_checks":width_checks,"width_failures":width_failures,"overflow_counts":counts,"violations":violations,"checks":checks,"failures":failures},"\t"));file.close()
	clear();game.campaign_autosave_pending=false;game._shutdown_audio_for_exit();game.queue_free();await frames(8)
	print("REWRITE_FINAL widths=",width_checks," width_failures=",width_failures.size()," overflows=",violations.size()," failures=",failures.size())
	get_tree().quit(0 if width_failures.is_empty() and violations.is_empty() and failures.is_empty() else 1)
