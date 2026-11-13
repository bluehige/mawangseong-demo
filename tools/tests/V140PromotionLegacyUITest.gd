extends "res://tools/tests/V1213U5DTest.gd"
## Reuse the existing growth/promotion input contract only, without its broad
## layout matrix, audit or capture paths.
func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	var output:=OS.get_environment("MAWANG_QA_OUTPUT")
	var isolated_root:=ProjectSettings.globalize_path("res://"+(output if output!="" else "tmp/v140_stage1")).replace("\\","/")
	expect(ProjectSettings.globalize_path("user://").replace("\\","/").begins_with(isolated_root+"/"),"isolated promotion UI userdata")
	GameState.reset(); LanguageSettings.set_locale("ko",false)
	game=GameScene.instantiate(); game.campaign_save_enabled=false
	add_child(game); await settle()
	game._debug_skip_onboarding(); game.set_process(false); game.set_physics_process(false)
	ui=game.management_scene.monster_ui
	await behavior()
	game._shutdown_audio_for_exit(); game.queue_free(); await settle(3)
	print("V140_PROMOTION_LEGACY_UI checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
