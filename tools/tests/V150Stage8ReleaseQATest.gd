extends "res://tools/tests/V140Baseline.gd"

func write_json(id: String, data) -> void:
	var folder := "res://tmp/v150_stage8/"
	DirAccess.make_dir_recursive_absolute(folder)
	var f := FileAccess.open(folder + id + ".json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()

func run() -> void:
	started = Time.get_ticks_msec()
	label = "v150_stage8"
	locale = "ko"
	difficulty_id = "normal"
	run_seed = 150801
	retries = 2

	# Phase A: E18 Artwork + Live Ending Screen Verification (1280x720 & 1920x1080)
	var tex: Texture2D = load("res://assets/ui/endings/update4/ending_two_floors_one_throne.png")
	expect(tex != null and tex.get_size() == Vector2(1920, 1080), "E18 artwork loads cleanly at 1920x1080")
	var endings: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/regular_version/update4/council_endings.json"))
	var e18: Dictionary = endings.get("ending_two_floors_one_throne", {})
	expect(str(e18.get("illustration", "")) == "res://assets/ui/endings/update4/ending_two_floors_one_throne.png", "E18 council_endings.json points to updated flat illustration")

	await create_game()
	game.update4_active_run["campaign_mode_id"] = game.CampaignModeServiceScript.COUNCIL_MODE_ID
	game.campaign_final_battle_outcome = "victory"
	game.resolved_campaign_ending_id = "ending_two_floors_one_throne"
	var prev_win_size := get_window().size
	for win_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		get_window().size = win_size
		game._set_screen("ending", false)
		await frames(5)
		var workspace: Control = game.ui_layer.find_child("CampaignEndingWorkspace", true, false) as Control
		expect(workspace != null and workspace.is_visible_in_tree(), "CampaignEndingWorkspace visible for E18 at " + str(win_size))
		if workspace != null:
			var found_art := false
			var vp_rect := workspace.get_viewport_rect()
			for child in workspace.find_children("*", "TextureRect", true, false):
				var tr := child as TextureRect
				if tr != null and tr.texture != null and tr.texture.resource_path.ends_with("ending_two_floors_one_throne.png"):
					found_art = true
					expect(tr.is_visible_in_tree() and tr.size.x > 0.0 and tr.size.y > 0.0, "E18 illustration TextureRect has positive size at " + str(win_size))
					expect(vp_rect.grow(2.0).encloses(tr.get_global_rect()), "E18 illustration unclipped inside viewport at " + str(win_size))
			expect(found_art, "E18 TextureRect mounted in ending workspace at " + str(win_size))
	get_window().size = prev_win_size
	if SignalBus.resources_changed.is_connected(_resource_changed):
		SignalBus.resources_changed.disconnect(_resource_changed)
	game._shutdown_audio_for_exit()
	game.campaign_autosave_pending = false
	game.queue_free()
	await frames(20)
	if "e18_only=true" in OS.get_cmdline_user_args():
		print("V150_STAGE8_E18 checks=", checks, " failures=", failures)
		get_tree().quit(0 if failures.is_empty() else 1)
		return

	# Phase B: Natural DAY 1 -> DAY 30 Normal Campaign Verification
	if fast and DisplayServer.get_name() == "headless":
		cosmetic_controller = load("res://tools/tests/V130RB04FastController.gd")
		cosmetic_controller.take_over_path("res://scripts/game/ApprovedBattleController.gd")
	await create_game()
	await campaign()
	expect(rows.size() == 30, "Natural campaign executed all 30 days (rows=%d)" % rows.size())
	expect(game.campaign_stage_two_upgrade_paid, "DAY 15 Stage 02 720 Gold & Infamy paid naturally during campaign")
	expect(int(game._castle_stage_index(game.castle_art_stage)) >= 4, "Castle reached Stage 04 by DAY 30")
	expect(game.campaign_completed and game.campaign_final_battle_outcome == "victory", "Natural DAY 1 -> DAY 30 campaign finished in victory")
	write_json("natural_30day", {
		"checks": checks,
		"failures": failures,
		"days": rows,
		"purchases": purchases,
		"ending": game.resolved_campaign_ending_id,
		"stage_two_paid": game.campaign_stage_two_upgrade_paid,
		"castle_stage": game.castle_art_stage,
		"elapsed_msec": Time.get_ticks_msec() - started
	})
	game._shutdown_audio_for_exit()
	game.campaign_autosave_pending = false
	game.queue_free()
	await frames(20)
	print("V150_STAGE8 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)
