extends "res://tools/tests/V130SavePlotTest.gd"
## Copied into an unchanged 29990e4c product snapshot by the closing-check harness.
## Construct controlled old states through old game APIs; never assemble save JSON.
var output: String
var fixtures: Array=[]

func run() -> void:
	output=OS.get_environment("STAGE6_FIXTURES")
	expect(not output.is_empty(),"isolated fixture destination supplied")
	for flag in ["1","2","5","6","7","10"]:ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	for entry in [{"id":"run1_day2","day":2,"cycle":1},{"id":"run1_day12","day":12,"cycle":1},{"id":"run2_day16","day":16,"cycle":2}]:
		await spawn();game.set_process(false);game.set_physics_process(false)
		var difficulty:=OS.get_environment("STAGE6_FIXTURE_DIFFICULTY")
		game._onboarding_start_new_game(difficulty if difficulty in ["easy","normal","hard"] else "normal");quiet()
		GameState.player_name="Legacy133";GameState.onboarding_complete=true
		use_paths(output+"/"+entry.id+"/")
		if entry.cycle==2:
			game.campaign_completed=true;game.campaign_final_battle_outcome="victory"
			game._campaign_next_cycle_from_ending();quiet()
			expect(game.campaign_cycle_index==2,"actual old next-cycle service")
			game._select_campaign_mode("front_chronicle")
			game._select_update3_front("front_hero_oath");game._select_update3_heart("heart_stonebone");quiet()
		for day in range(maxi(2,GameState.day+1),int(entry.day)+1):
			GameState.day=day;game._apply_campaign_day_entry(day)
			if day>=15:game.campaign_stage_two_unlock_ready=true
			game._apply_castle_evolution_for_day(day)
			preload("res://scripts/map_builder/ApprovedGradeProgression.gd").sync_campaign_day(game)
			game._set_screen("management",false);await settle(2)
			var view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
			if view!=null:view.check_recruits()
			await drain_old_dialogue();quiet()
		GameState.day=entry.day;GameState.gold=3000;GameState.mana=2000;GameState.food=300;GameState.infamy=100
		game._unlock_kobold_scout_commander()
		for id in game.monster_roster:
			game.monster_roster[id].level=2 if entry.day==2 else 7
			game.monster_roster[id].exp=13
		game._grant_monster_bond("slime",25);game._grant_monster_bond("slime",25)
		if entry.day>=12:
			game.campaign_chapter_two_started=true
			expect(game._can_promote_monster("slime","slime_gate_bulwark"),"old promotion eligible "+game._promotion_block_reason("slime","slime_gate_bulwark"))
			game._promote_monster("slime","slime_gate_bulwark");quiet()
		if entry.cycle==2:
			game._set_screen("contract_board",false);game._ensure_contract_board_offer()
			# Fixed QA offer controls only recruitment availability, not save contents.
			game.contract_board_offer_ids.assign(["spore_healer","stone_sentinel","war_drummer","moon_tracker","mimic_porter"])
			game._toggle_contract_candidate("spore_healer");game._toggle_contract_candidate("stone_sentinel")
			game._confirm_contract_selection();await drain_old_dialogue();quiet()
			expect(game.monster_roster.has("spore_healer") and game.monster_roster.has("stone_sentinel"),"old actual contract recruitment")
			game._set_screen("duo_link_loadout",false);game._confirm_update3_duo_link_loadout()
			game._set_screen("cycle_doctrine",false);game._select_cycle_doctrine("royal_supply_lock")
			game._select_cycle_decree("decree_open_pantry")
			game._select_challenge_seal("seal_no_throne_damage")
			await drain_old_dialogue();quiet()
			expect(game._next_update2_cycle_setup_screen()=="management","old cycle setup fully completed")
		game._set_screen("management",false)
		var view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
		if view!=null:view.monster_ui.unlock_all=true
		await settle(3)
		expect(view!=null,"old management checkpoint")
		if view!=null:
			view.set_physics_process(false)
			if entry.day>=12:
				var facilities=load("res://scripts/map_builder/ApprovedPlacement.gd")
				var upgraded: Dictionary=facilities.upgrade(view.placement,"barracks")
				expect(upgraded.ok,"old real facility upgrade")
				if upgraded.ok:view.placement=upgraded
			view.monster_ui.unlock_all=false
			view.monster_ui.set_mode("place");view.monster_ui.auto_place()
			preload("res://scripts/map_builder/ApprovedGradeProgression.gd").stash(game,view.placement,view.monster_ui.assignments)
		game.campaign_save_enabled=true
		game._schedule_campaign_autosave("management")
		expect(game._flush_campaign_autosave(),"actual 1.3.3 campaign writer "+entry.id)
		var path: String=output+"/"+entry.id+"/campaign_save_v6.json"
		var inspected:=Store.inspect(path,DataRegistry.monster_instances,DataRegistry.run_metric_definitions,game._update3_save_catalogs(),DataRegistry.update4_catalogs)
		expect(inspected.status=="valid","old writer inspection "+entry.id+str(inspected.get("error","")))
		fixtures.append({"id":entry.id,"day":GameState.day,"cycle":game.campaign_cycle_index,"difficulty":GameState.difficulty,"roster":game.monster_roster.duplicate(true),"sha256":FileAccess.get_sha256(path),"path":path,"placement":preload("res://scripts/map_builder/ApprovedGradeProgression.gd").load_session(game).duplicate(true)})
		await release()
	write_json(output+"/manifest.json",{"checks":checks,"failures":failures,"fixtures":fixtures,"writer_revision":"29990e4c"})
	print("V140Stage6Legacy133Fixture checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func quiet() -> void:
	game.story_director.cancel_active_scene();game.onboarding_dialogue_queue.clear()
	game.onboarding_enabled=false;game.tutorial_gate_enabled=false;game.tutorial_manager.active=false;game.story_feature_enabled=false
	game.start_flow.fresh=false;game.start_flow.intro_complete=true;game.start_flow.guide_step=5;game.start_flow.command_seen=true

func drain_old_dialogue() -> void:
	for index in range(150):
		if game.current_screen!="dialogue":return
		if game.story_director.is_active():game._story_advance_dialogue()
		else:game._onboarding_advance_dialogue()
		await settle(2)
	expect(false,"old recruitment dialogue finishes")
