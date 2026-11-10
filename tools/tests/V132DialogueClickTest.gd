extends "res://tools/tests/V130SavePlotTest.gd"
## Click the portrait/background area, away from dialogue panel and toolbar.
func click_point(point: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.position=point; event.global_position=point
		event.button_index=MOUSE_BUTTON_LEFT; event.pressed=down
		get_viewport().push_input(event,true); await settle(3)

func run() -> void:
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	game.start_flow.set_process(false)
	expect(not UISettings.is_mobile_input(),"PC mouse input profile")
	for locale in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(locale,false)
		game._onboarding_begin_dialogue([
			{"speaker":"CHR_BATI","text":"First line.","v130r_text":true},
			{"speaker":"CHR_BATI","text":"Second line.","v130r_text":true}],"title","")
		await settle(12)
		game.story_presenter.page_body.visible_characters=-1
		var caption: Control = game.ui_layer.find_child("DialogueMenuButtonCaption",true,false)
		expect(caption!=null,locale+" toolbar caption exists")
		if caption!=null:
			await click_point(caption.get_global_rect().get_center())
			expect(game.onboarding_dialogue_index==0,locale+" toolbar caption does not advance dialogue")
		await click_point(Vector2(600,120))
		expect(game.onboarding_dialogue_index==1,locale+" background mouse click advances dialogue once")
		game.onboarding_dialogue_queue.clear()
		game._set_screen("title",false); await settle()
		for combat in [false,true]:
			game.story_feature_enabled=true
			game.story_director.reset_for_new_game()
			game.story_director.current_scene_id="STORY_D01_MANAGEMENT_ENTRY"
			game.story_director.current_cue_id="PC_BACKGROUND_1"
			game.story_director._active_cues.assign([
				{"id":"PC_BACKGROUND_1","speaker_id":"CHR_BATI","text_ko":"First line."},
				{"id":"PC_BACKGROUND_2","speaker_id":"CHR_BATI","text_ko":"Second line."}])
			game.hud.clear()
			game.current_screen="combat" if combat else "dialogue"
			game.story_combat_overlay_open=combat
			if combat: game.story_presenter.build_combat_overlay()
			else: game.story_presenter.build_fullscreen()
			await settle(12)
			game.story_presenter.page_body.visible_characters=-1
			await click_point(Vector2(600,120))
			expect(game.story_director.current_cue_id=="PC_BACKGROUND_2",locale+" director background click advances once, combat="+str(combat))
			game.story_presenter.clear_combat_overlay()
			game.story_combat_overlay_open=false
			game.story_director.reset_for_new_game()
			game._set_screen("title",false); await settle()
		game.story_feature_enabled=false
	await release()
	write_json("res://tmp/v132_ux_release/dialogue-click-checks.json",{"checks":checks,"failures":failures})
	print("V132_DIALOGUE_CLICK checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
