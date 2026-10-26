extends "res://tools/tests/V130SavePlotTest.gd"
## Caller supplies read-only source copies; migration writes only under user://.
func run() -> void:
	var source_dir := "res://tmp/v132_ux/save_copies/"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--copies="): source_dir = arg.trim_prefix("--copies=").trim_suffix("/")+"/"
	if not OS.get_user_data_dir().replace("\\","/").contains("v132_ux"):
		get_tree().quit(2); return
	var rows := []
	for version in range(1,7):
		await spawn()
		var source := source_dir+"campaign_save_v%d.json" % version
		var hash_before := FileAccess.get_sha256(source)
		var folder := "user://0176_save_copies/v%d/" % version
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		expect(DirAccess.copy_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(folder+"campaign_save_v%d.json" % version))==OK,"copy v%d" % version)
		use_paths(folder)
		expect(game.campaign_save_status=="valid","v%d inspection: %s" % [version,game.campaign_save_error])
		if game.campaign_save_status=="valid":
			game._continue_campaign_save(); await settle(12)
			for i in 100:
				if game.current_screen!="dialogue": break
				if game.story_director.is_active(): game._story_advance_dialogue()
				else: game._onboarding_advance_dialogue()
				await settle(2)
			expect(game.current_screen!="title","v%d continues past title" % version)
			expect(game.graph.validation_summary().ok,"v%d loaded graph valid" % version)
			expect(FileAccess.get_sha256(source)==hash_before,"v%d source copy unchanged" % version)
			rows.append({"version":version,"screen":game.current_screen,"day":GameState.day,"status":game.campaign_save_status})
		await release()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://0176/"))
	write_json("user://0176/save_copies.json",{"checks":checks,"failures":failures,"rows":rows})
	print("0176_SAVE_RESULT ",JSON.stringify({"checks":checks,"failures":failures,"rows":rows}))
	get_tree().quit(0 if failures.is_empty() else 1)
