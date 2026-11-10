extends "res://tools/tests/V130SavePlotTest.gd"
## 1.3.1 release QA copies only; no original player storage is opened.
func run() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("v132_ux_release"):
		get_tree().quit(2); return
	var rows := []
	for version in range(1,7):
		var source := "res://tmp/v132_ux_release/v131_save_copies/campaign_save_v%d.json" % version
		expect(FileAccess.file_exists(source),"1.3.1 QA source exists v%d" % version)
		if not FileAccess.file_exists(source): continue
		var before := FileAccess.get_sha256(source)
		var original: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(source))
		await spawn()
		var folder := "user://v131_copy/v%d/" % version
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		expect(DirAccess.copy_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(folder+"campaign_save_v%d.json" % version))==OK,"copy 1.3.1 QA v%d" % version)
		use_paths(folder)
		expect(game.campaign_save_status=="valid","1.3.1 QA inspection v%d: %s" % [version,game.campaign_save_error])
		if game.campaign_save_status=="valid":
			game._continue_campaign_save(); await settle(12)
			expect(GameState.day==int(original.summary.day),"1.3.1 QA preserves day v%d" % version)
			expect(game.current_screen==str(original.summary.checkpoint),"1.3.1 QA preserves checkpoint v%d" % version)
			expect(game.graph.validation_summary().ok,"1.3.1 QA graph valid v%d" % version)
			expect(FileAccess.get_sha256(source)==before,"1.3.1 QA input unchanged v%d" % version)
			rows.append({"version":version,"day":GameState.day,"screen":game.current_screen,"sha256":before})
		await release()
	write_json("res://tmp/v132_ux_release/v131-save-checks.json",{"checks":checks,"failures":failures,"rows":rows})
	print("V132_LEGACY checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
