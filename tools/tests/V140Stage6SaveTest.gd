extends "res://tools/tests/V140Stage5Campaign.gd"
## Three actual 1.3.3 writer fixtures, one real battle/day each, then current reload.
const SaveStore=preload("res://scripts/systems/save/CampaignSaveV6Store.gd")
var proof: Array=[]
var source: String

func run() -> void:
	label="save_compat";locale="ko";difficulty_id="normal";run_seed=130401
	check_json_heart_numbers()
	source="res://"+OS.get_environment("MAWANG_QA_OUTPUT")+"/legacy_fixtures/"
	var manifest=JSON.parse_string(FileAccess.get_file_as_string(source+"manifest.json"))
	expect(manifest is Dictionary and manifest.get("failures",["missing"]).is_empty(),"actual 1.3.3 fixture generation passed")
	if not manifest is Dictionary or not manifest.get("failures",["missing"]).is_empty():get_tree().quit(1);return
	cosmetic_controller=load("res://tools/tests/V130RB04FastController.gd")
	cosmetic_controller.take_over_path("res://scripts/game/ApprovedBattleController.gd")
	for fixture in manifest.fixtures:
		var id: String=fixture.id
		var folder: String="res://"+OS.get_environment("MAWANG_QA_OUTPUT")+"/continued/"+id+"/"
		DirAccess.make_dir_recursive_absolute(folder)
		var original: String=source+id+"/campaign_save_v6.json"
		expect(FileAccess.get_sha256(original)==fixture.sha256,"original 1.3.3 fixture hash "+id)
		expect(DirAccess.copy_absolute(ProjectSettings.globalize_path(original),ProjectSettings.globalize_path(folder+"campaign_save_v6.json"))==OK,"isolated copied legacy save "+id)
		await create_game();set_paths(folder)
		expect(game.campaign_save_status=="valid","current store accepts real 1.3.3 "+id+game.campaign_save_error)
		game._continue_campaign_save();await drain();await auxiliary();await frames(4)
		expect(GameState.day==int(fixture.day) and game.campaign_cycle_index==int(fixture.cycle) and GameState.difficulty==fixture.get("difficulty","normal"),"old day/cycle/difficulty retained "+id)
		expect(game.current_screen=="management" and view()!=null,"real Continue reaches management "+id)
		if int(fixture.cycle)>1:
			expect(game.update3_active_run.heart.chamber_spawned and int(game.update3_active_run.heart.chamber_max_hp)==420,"JSON Continue preserves selected heart chamber HP "+id)
		for species in fixture.roster:
			expect(game.monster_roster.has(species),"old roster member retained "+id+species)
			if not game.monster_roster.has(species):continue
			var old: Dictionary=fixture.roster[species];var now: Dictionary=game.monster_roster[species]
			for key in ["level","exp","bond","promotion_id","promotion_stage","specialization_id","unlocked_memory_ids"]:
				if old.has(key):expect(now.has(key) and now[key]==old[key],"legacy field preserved "+id+species+key)
			for key in ["nickname","selected_traits","growth_activity_ids","personal_record"]:
				expect(now.has(key) and now[key]=={"nickname":"","selected_traits":[],"growth_activity_ids":[],"personal_record":{}}[key],"absent field default without invented history "+id+species+key)
		var session:=Grade.load_session(game)
		var old_buildings: Array=fixture.placement.layout.buildings
		for old in old_buildings:
			var current: Dictionary=Buildings.building(session.layout,old.id)
			expect(not current.is_empty(),"legacy facility preserved "+id+str(old.id))
			for key in ["kind","level"]:expect(current.get(key)==old.get(key),"legacy facility state "+id+str(old.id)+key)
			expect(Buildings.refund(current,session.layout)==Buildings.refund(old,session.layout),"legacy actual paid refund is not repriced "+id+str(old.id))
		expect(canonical(session.defenders)==canonical(fixture.placement.defenders),"legacy facility assignments retained "+id)
		expect(GameState.difficulty_lowered_history.is_empty(),"legacy lowering history defaults empty "+id)
		expect(GameState.difficulty_retry_state.is_empty(),"legacy retry state defaults empty "+id)
		expect(game.bond_care_state.is_empty(),"legacy care usage defaults empty "+id)
		expect(session.layout.get("facility_daily",{}).is_empty(),"legacy daily facility ledger defaults empty "+id)
		expect(game.growth_report_state.is_empty(),"legacy growth report has no invented baseline "+id)
		if game._early_specialization_required_for_current_day():
			var chosen:=false
			for species in game.monster_roster:
				for option in game._specializations_for_monster(species):
					if game._choose_early_specialization(species,str(option.id),false):chosen=true;break
				if chosen:break
			expect(chosen,"required preparation chosen through game API "+id)
		game._set_screen("monster",false)
		expect(game._set_monster_nickname("slime","OldPal"),"new nickname accepted on old save "+id)
		choose_pending_traits()
		var care: Dictionary=game._care_for_monster("slime","pet")
		expect(care.get("ok",false),"new care action on old save "+id)
		await drain();game._set_screen("management",false);await drain();await frames(3)
		if game._campaign_raid_choice_pending():
			view().open_campaign_action("raid");await drain();await frames(2)
			var mission: Dictionary=DataRegistry.raid_mission(game.raid_selected_mission_id)
			for species in game.monster_roster:
				if game._can_start_selected_raid():break
				if species!=game._raid_fixed_captain_id(mission) and species not in game.raid_selected_monster_ids:game._toggle_raid_monster(species)
			expect(game._can_start_selected_raid(),"required raid affordable on continued save "+id)
			for attempt in range(5):
				if game.completed_raids.has(game.raid_selected_mission_id):break
				game._start_selected_raid();await drain();await frames(2)
			expect(game.completed_raids.has(game.raid_selected_mission_id),"required real raid completes "+id)
			game._onboarding_finish_raid_preview();await drain();await frames(2)
		var before: Dictionary=game.monster_roster.duplicate(true)
		var battle: Dictionary=await battle_day()
		if int(fixture.cycle)>1:
			for instance in game.deployed_instance_ids:
				expect(instance not in game.reserve_instance_ids,"actual deployed unit is absent from reserve "+str(instance))
			var placed: Array=Grade.load_session(game).defenders.keys()
			expect(game.deployed_instance_ids.size()==placed.size() and game.deployed_instance_ids.all(func(instance):return instance in placed),"reserve synchronization preserves approved-map deployments")
		write_json("post_battle_"+id,{"heart":game.update3_active_run.get("heart",{}),"stage":game.castle_art_stage,"stage_index":game._castle_stage_index(),"heart_room":game.rooms.get("heart_chamber",{}),"envelope_heart":game.campaign_save_v5_envelope.get("active_run",{}).get("heart",{}),"deployed":game.deployed_instance_ids,"reserve":game.reserve_instance_ids})
		expect(not battle.has("error") and battle.get("win",false),"actual one-day battle completes "+id+str(battle.get("error","")))
		if battle.has("error") or not battle.get("win",false):break
		if game._result_growth_choice_required():
			for growth in game.last_growth_summary:
				if game._choose_result_growth(str(growth.monster_id)):break
			game._review_growth_from_result();await frames(2)
		game._continue_from_result();await drain();await auxiliary();await frames(4)
		expect(GameState.day==int(fixture.day)+1,"actual day advance "+id)
		if game.current_screen!="management":game._set_screen("management",false);await drain()
		game._schedule_campaign_autosave("management")
		write_json("pre_save_"+id,{"heart":game.update3_active_run.get("heart",{}),"stage":game.castle_art_stage,"stage_index":game._castle_stage_index(),"heart_room":game.rooms.get("heart_chamber",{}),"envelope_heart":game.campaign_save_v5_envelope.get("active_run",{}).get("heart",{}),"deployed":game.deployed_instance_ids,"reserve":game.reserve_instance_ids})
		var saved: bool=game._flush_campaign_autosave()
		expect(saved,"actual current save after one day "+id+game.campaign_save_error)
		if not saved:break
		var expected_roster: Dictionary=game.monster_roster.duplicate(true)
		var expected_session:=Grade.load_session(game)
		var expected_optional: Dictionary={"care":game.bond_care_state.duplicate(true),"growth_report":game.growth_report_state.duplicate(true),"difficulty_retry":GameState.difficulty_retry_state.duplicate(true),"lowered":GameState.difficulty_lowered_history.duplicate(true)}
		var expected_contracts: Array=game.selected_contract_ids.duplicate()
		var expected_front: String=str(game.update3_active_run.front_id)
		var expected_heart: String=str(game.update3_active_run.heart.heart_id)
		var inspected:=SaveStore.inspect(folder+"campaign_save_v6.json",DataRegistry.monster_instances,DataRegistry.run_metric_definitions,game._update3_save_catalogs(),DataRegistry.update4_catalogs)
		expect(inspected.status=="valid","current writer inspection "+id)
		await close_game();await create_game();set_paths(folder)
		game._continue_campaign_save();await drain();await auxiliary();await frames(4)
		write_json("roundtrip_"+id,{"before":expected_roster,"after":game.monster_roster,"optional_before":expected_optional,"optional_after":{"care":game.bond_care_state,"growth_report":game.growth_report_state,"difficulty_retry":GameState.difficulty_retry_state,"lowered":GameState.difficulty_lowered_history}})
		expect(GameState.day==int(fixture.day)+1 and game.campaign_cycle_index==int(fixture.cycle),"current reload day/cycle "+id)
		expect(canonical(game.selected_contract_ids)==canonical(expected_contracts) and str(game.update3_active_run.front_id)==expected_front and str(game.update3_active_run.heart.heart_id)==expected_heart,"reload contract/front/heart selections "+id)
		if int(fixture.cycle)>1:
			expect(game.update3_active_run.heart.chamber_spawned and int(game.update3_active_run.heart.chamber_max_hp)==420,"current reload preserves heart chamber HP "+id)
		for species in expected_roster:
			for key in ["level","exp","bond","promotion_id","specialization_id","unlocked_memory_ids","nickname","selected_traits","growth_activity_ids","personal_record"]:
				expect(canonical(game.monster_roster.get(species,{}).get(key))==canonical(expected_roster[species].get(key)),"reload complete monster state "+id+species+key)
		var restored:=Grade.load_session(game)
		expect(canonical(restored.layout.buildings)==canonical(expected_session.layout.buildings) and canonical(restored.defenders)==canonical(expected_session.defenders),"reload full facility state "+id)
		expect(canonical(restored.layout.get("facility_daily",{}))==canonical(expected_session.layout.get("facility_daily",{})),"reload daily facility ledger "+id)
		expect(canonical(game.bond_care_state)==canonical(expected_optional.care) and canonical(game.growth_report_state)==canonical(expected_optional.growth_report) and canonical(GameState.difficulty_retry_state)==canonical(expected_optional.difficulty_retry) and canonical(GameState.difficulty_lowered_history)==canonical(expected_optional.lowered),"reload optional care/report/difficulty state "+id)
		expect(FileAccess.get_sha256(original)==fixture.sha256,"original fixture remains unchanged "+id)
		proof.append({"id":id,"writer":"29990e4c","day_before":fixture.day,"day_after":GameState.day,"cycle":game.campaign_cycle_index,"difficulty":GameState.difficulty,"battle_seconds":battle.get("duration",0),"win":battle.win,"old_roster":fixture.roster.size(),"current_roster":game.monster_roster.size(),"legacy_promotion":fixture.roster.slime.get("promotion_id",""),"facilities":old_buildings.size(),"nickname":game.monster_roster.slime.nickname,"traits":game.monster_roster.slime.selected_traits,"original_sha256":fixture.sha256,"reload_sha256":FileAccess.get_sha256(folder+"campaign_save_v6.json")})
		await close_game()
	write_json("result",{"checks":checks,"failures":failures,"fixtures":proof})
	print("V140Stage6SaveTest checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() and proof.size()==3 else 1)

func set_paths(folder: String) -> void:
	game._set_campaign_save_path_for_tests(folder+"campaign_save_v1.json",folder+"campaign_save_v2.json",folder+"campaign_save_v3.json",folder+"campaign_save_v4.json",folder+"campaign_save_v5.json",folder+"campaign_save_v6.json")

func canonical(value):
	# JSON turns nested integer values into floats; compare serialized values.
	return JSON.parse_string(JSON.stringify(value))

func check_json_heart_numbers() -> void:
	var service=preload("res://scripts/systems/fronts/FrontCampaignService.gd")
	var raw=canonical({"cycle_index":2,"duo_link_inactive_count":3,"heart":{"chamber_spawned":true,"chamber_hp":321,"chamber_max_hp":420,"charge":37,"awakened_day":4,"active_remaining":1.25}})
	var restored: Dictionary=service.normalize_active_run(raw,2)
	for key in ["chamber_hp","chamber_max_hp","charge","awakened_day","active_remaining"]:
		expect(restored.heart[key]==raw.heart[key],"JSON heart number retained "+key)
	expect(restored.duo_link_inactive_count==3,"JSON top-level numeric counter retained")
	for invalid in [true,"420"]:
		var rejected: Dictionary=service.normalize_active_run({"heart":{"chamber_max_hp":invalid},"duo_link_inactive_count":invalid},2)
		expect(rejected.heart.chamber_max_hp==0 and rejected.duo_link_inactive_count==0,"nonnumeric saved values keep defaults "+str(invalid))

func close_game() -> void:
	game.campaign_autosave_pending=false
	if SignalBus.resources_changed.is_connected(_resource_changed):SignalBus.resources_changed.disconnect(_resource_changed)
	game._shutdown_audio_for_exit();game.queue_free();await frames(5)
