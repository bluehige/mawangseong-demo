extends "res://tools/tests/V130RB04Campaign.gd"
## One production campaign for dialogue progression; no combat-stat overrides.
func write_json(id: String, data) -> void:
	DirAccess.make_dir_recursive_absolute("res://tmp/v131_text/full/campaign")
	var file:=FileAccess.open("res://tmp/v131_text/full/campaign/"+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"\t"));file.close()

func write_entry_snapshot(_v: Node) -> bool:return true

func auxiliary() -> void:
	for attempt in 24:
		await drain();await frames(3)
		if game.current_screen in ["management","ending"]:return
		if game.current_screen=="result" and bool(game.result_summary.get("win",false)):
			# DAY1 tutorial requires a visible growth review even when focus growth
			# is not yet required. Use real enabled buttons rather than setting flags.
			if game._result_growth_choice_required() and not game.result_growth_choice_applied:
				for row in game.last_growth_summary:
					var id: String="GrowthChoice_"+str(row.get("monster_id",""))
					var choice:=game.ui_layer.find_child(id,true,false) as BaseButton
					if choice!=null and not choice.disabled:await press(id);break
			var review:=game.ui_layer.find_child("GrowthReviewButton",true,false) as BaseButton
			if review!=null and not review.disabled:await press("GrowthReviewButton")
			await drain()
			var next:=game.ui_layer.find_child("NextDayButton",true,false) as BaseButton
			if next!=null and not next.disabled:await press("NextDayButton")
			continue
		await super.auxiliary()
		if game.current_screen not in ["result","dialogue"]:return
	expect(false,"real auxiliary UI settles within bounded inputs")

func drain() -> void:
	# The inherited fast runner can leave before a deferred result dialogue is
	# opened. Wait in wall-clock time, then drain any newly presented real scene.
	for attempt in 16:
		await super.drain()
		await get_tree().create_timer(0.12).timeout
		if game.current_screen!="dialogue":return
	if game.current_screen=="dialogue":
		write_json("pending_dialogue",{"day":GameState.day,"screen":game.current_screen,"director_active":game.story_director.is_active(),"scene_id":game.story_director.current_scene_id,"cue_id":game.story_director.current_cue_id,"cursor":game.story_director.cursor,"queue_size":game.onboarding_dialogue_queue.size(),"queue_index":game.onboarding_dialogue_index,"complete_action":game.onboarding_dialogue_complete_action,"return_screen":game.onboarding_dialogue_return_screen,"page_index":game.story_presenter.page_index,"page_count":game.story_presenter.text_pages.size(),"paused_menu":game.pause_menu_open,"backlog":game.continuity.backlog_open})

func campaign() -> void:
	await super.campaign()
	expect(game.campaign_completed and GameState.day==30,"full DAY1..30 campaign reaches the authored ending")
	write_json("completion",{"completed":game.campaign_completed,"day":GameState.day,"screen":game.current_screen,"ending":game.resolved_campaign_ending_id,"seed":run_seed})
