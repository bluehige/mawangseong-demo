extends "res://tools/tests/V130SavePlotTest.gd"
const Difficulty = preload("res://scripts/systems/Difficulty.gd")
const Waves = preload("res://scripts/combat/WaveManager.gd")

func run() -> void:
	expect(OS.get_user_data_dir().contains("v131_difficulty"),"isolated profile")
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	for id in Difficulty.IDS:
		GameState.reset(); GameState.start_difficulty(id)
		expect(GameState.gold==Difficulty.amount(1245,id,"starting_resources"),id+" initial gold")
		expect(GameState.mana==Difficulty.amount(320,id,"starting_resources"),id+" initial mana")
		expect(GameState.infamy==Difficulty.amount(620,id,"starting_resources"),id+" initial infamy")
		var before: Dictionary=GameState.campaign_snapshot()
		GameState.advance_day()
		expect(GameState.gold-int(before.gold)==Difficulty.amount(32,id,"income"),id+" daily gold")
		expect(GameState.mana-int(before.mana)==Difficulty.amount(18,id,"income"),id+" daily mana")
		var ledger: Dictionary=GameState.settle_food([])
		expect(ledger.income==roundi(15*float(Difficulty.scales(id).income)*float(Difficulty.scales(id).get("food_income",1.0))),id+" daily food including optional resource pressure")
		expect(GameState.restore_campaign_snapshot(before),id+" snapshot restores")
		expect(GameState.campaign_snapshot()==before,id+" restoration never scales wallet twice")
		before.erase("difficulty"); GameState.difficulty="hard"
		expect(GameState.restore_campaign_snapshot(before) and GameState.difficulty=="normal",id+" missing field always defaults normal")
		before.difficulty="invalid"
		expect(not GameState.restore_campaign_snapshot(before),"unknown difficulty rejected")
		var manager:=Waves.new()
		manager.setup(29,{"day_29":[]},{},Difficulty.scales(id))
		expect(manager.schedule.is_empty(),id+" DAY29 has no battle")
	if not OS.get_cmdline_user_args().has("--logic-only"):
		await spawn()
		for locale in ["ko","en","zh_CN"]:
			LanguageSettings.set_locale(locale,false)
			# Current presets plus the historical 1.5 probe that exposed eight
			# English description failures before the copy was shortened.
			for text_scale in [1.0,1.15,1.3,1.5]:
				UISettings.text_scale=text_scale
				game._set_screen("title",false); game.start_flow.open_difficulty()
				await settle()
				var panel: Control=game.ui_layer.find_child("DifficultyPanel",true,false)
				expect(panel!=null,"localized difficulty panel exists")
				for label in panel.find_children("*","Label",true,false):
					expect(label.get_visible_line_count()==label.get_line_count(),locale+" visible lines "+label.name)
					expect(label.get_minimum_size().y<=label.size.y+1,locale+" no vertical overflow "+label.name)
					if str(label.name).begins_with("DifficultyDescription_"):
						expect(label.get_line_count()==1,locale+" description stays on one line")
						expect(label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x<=label.size.x,locale+" no description horizontal overflow")
						expect(label.position.y>=112 and label.position.y+label.size.y<=276,locale+" description remains below its choice")
				for button in panel.find_children("*","Button",true,false):
					var font: Font=button.get_theme_font("font")
					expect(font.get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size")).x<button.size.x-32,locale+" no button overflow "+button.name)
				game.start_flow.select_difficulty("hard")
				expect(game.start_flow.selected_difficulty=="hard","selection responds")
				game.start_flow.cancel_difficulty()
				expect(game.ui_layer.find_child("DifficultySelection",true,false)==null,"cancel returns without starting campaign")
				for id in Difficulty.IDS:
					GameState.difficulty=id
					game._set_screen("management",false)
					game._open_pause_menu(); await settle()
					var checkpoint: Label=game.tutorial_targets.get("MenuCheckpoint",{}).get("control")
					expect(checkpoint!=null and checkpoint.text.contains(Difficulty.current(id,locale)),locale+" pause shows "+id)
					if checkpoint!=null:
						expect(checkpoint.get_visible_line_count()==checkpoint.get_line_count(),locale+" pause checkpoint does not hide lines")
					game._close_pause_menu()
					game._open_settings_screen(); await settle()
					check_settings_difficulty(id,locale)
					game._cancel_settings_changes(); await settle()
				game.settings_return_screen="title"
				game.settings_profile_envelope={"active_run":{"legacy_payload":{"game_state":{"difficulty":"hard"}}}}
				game._set_screen("settings",false); await settle()
				check_settings_difficulty("hard",locale)
		UISettings.text_scale=1.0; LanguageSettings.set_locale("ko",false)
		await release()
	for id in Difficulty.IDS:
		await spawn(); use_paths("user://"+id+"/all/")
		game._onboarding_start_new_game(id)
		game._onboarding_reset_game(true)
		expect(GameState.difficulty==id,id+" next cycle keeps campaign difficulty")
		expect(GameState.gold==Difficulty.amount(1245,id,"starting_resources"),id+" next cycle scales starting wallet exactly once")
		game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
		game._set_screen("management",false)
		GameState.day=2; GameState.player_name="DifficultyTest"
		preload("res://scripts/map_builder/ApprovedGradeProgression.gd").reset_campaign_map(game)
		game._schedule_campaign_autosave("management")
		expect(game._flush_campaign_autosave(),id+" bundle writes "+game.campaign_save_error)
		var wallet: Dictionary=GameState.campaign_snapshot()
		await release()
		for version in range(1,7):
			await spawn()
			var folder: String="user://"+id+"/v%d/" % version
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
			var source: String="user://"+id+"/all/campaign_save_v%d.json" % version
			var target: String=folder+"campaign_save_v%d.json" % version
			expect(DirAccess.copy_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(target))==OK,"copy generated save")
			use_paths(folder)
			expect(game.campaign_save_status=="valid",id+" v%d inspect: " % version+game.campaign_save_error)
			game._continue_campaign_save(); await settle()
			expect(GameState.difficulty==id,id+" v%d keeps difficulty" % version)
			expect(GameState.gold==wallet.gold and GameState.mana==wallet.mana,id+" v%d keeps wallet" % version)
			await release()
	for path in ["res://data/waves.json","res://data/v122/dual_front_day01_05_waves.json"]:
		var catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
		for day in catalog:
			for entry in catalog[day]: expect(Waves.entry_for_difficulty(entry,{})==entry,"neutral authored wave unchanged")
	write_json("res://tmp/v131_difficulty/unit_checks.json",{"checks":checks,"failures":failures})
	print("DIFFICULTY checks=",checks," failures=",failures.size())
	get_tree().quit(0 if failures.is_empty() else 1)

func check_settings_difficulty(id: String, locale: String) -> void:
	var current: Label=game.ui_layer.find_child("SettingsDifficultyLabel",true,false)
	expect(current!=null and current.text==Difficulty.current(id,locale),locale+" settings shows "+id)
	if current==null: return
	var pane: Control=game.ui_layer.find_child("SettingsFieldsPanel",true,false)
	var heading: Control=game.ui_layer.find_child("SettingsHeading",true,false)
	expect(not current.get_global_rect().intersects(pane.get_global_rect()),"difficulty label clear of settings fields")
	expect(not current.get_global_rect().intersects(heading.get_global_rect()),"difficulty label clear of heading")
	expect(current.get_theme_font("font").get_string_size(current.text,HORIZONTAL_ALIGNMENT_LEFT,-1,current.get_theme_font_size("font_size")).x<=current.size.x,"current difficulty text fits header")
	expect(current.get_visible_line_count()==current.get_line_count(),"current difficulty has no clipped lines")
