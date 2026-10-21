extends "res://tools/tests/V130RB04Stacking.gd"
## Compare the product recommendation with the unchanged measured control.
func run() -> void:
	started=Time.get_ticks_msec(); label="v131_recommendation_unit"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp/v130r_b04/"+label))
	expect(OS.get_user_data_dir().replace("\\","/").contains("v131_balance"),"isolated recommendation profile")
	for sample_seed in [130402,130403,130406]:
		run_seed=sample_seed
		await create_game(); base_controller=game.combat_scene
		var path := "res://tmp/v130r_b04/v131_round1/checkpoints/"+str(sample_seed)+"_30.json"
		var snapshot: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not await restore_entry(snapshot): await finish_stacking(); return
		var v := view()
		var before: Dictionary=game.monster_roster.duplicate(true)
		layout_mode="recommended"; place_defenders(v)
		var suggested: Dictionary=v.monster_ui.assignments.duplicate(true)
		layout_mode="anchor_cluster"; place_defenders(v)
		expect(suggested==v.monster_ui.assignments,"DAY30 recommendation matches the stronger independent concentration control")
		expect(game.monster_roster==before,"recommendation preserves earned levels and base stats")
		var earlier: Dictionary=v.placement.duplicate(true); earlier.day=28
		expect(Members.recommend(earlier,v.monster_ui.members,v.monster_ui.unlocked(),v.monster_ui.food_income,before)==Members.auto_place(earlier,v.monster_ui.members,v.monster_ui.unlocked(),v.monster_ui.food_income),"earlier dates retain the existing recommendation")
		game._shutdown_audio_for_exit(); game.campaign_autosave_pending=false
		game.queue_free(); await frames(5); game=null
	write_json("checks",{"checks":checks,"failures":failures})
	get_tree().quit(0 if failures.is_empty() else 1)
