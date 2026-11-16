extends "res://tools/tests/V130SavePlotTest.gd"

const Difficulty = preload("res://scripts/systems/Difficulty.gd")
const Growth = preload("res://scripts/systems/monsters/MonsterGrowth.gd")
const Waves = preload("res://scripts/combat/WaveManager.gd")
var evidence := {}

func run() -> void:
	for flag in ["1", "2", "5", "6", "7", "10"]:
		ProjectSettings.set_setting("debug/approved_map_step"+flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	GameState.reset()
	check_difficulty()
	check_waves_and_experience()
	check_growth()
	check_rewards()
	check_optional_fields()
	await check_save_compatibility()
	await release()
	evidence["checks"] = checks
	evidence["failures"] = failures
	write_json("res://tmp/v140_stage1/checks.json", evidence)
	print("V140_STAGE1 checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_difficulty() -> void:
	for row in [[1, 1.2, 2.1], [2, 1.2, 2.1], [3, 1.2, 2.1], [4, 1, 1.9], [6, 1, 1.9], [7, 0.9, 1.75], [8, 1, 1.6], [9, 1, 1.9], [10, 1, 1.6], [11, 0.85, 1.8], [12, 0.85, 1.8], [13, 0.95, 2.0], [14, 0.95, 2.0], [15, 0.65, 1.5], [16, 0.75, 1.9], [17, 0.75, 1.9], [18, 0.75, 1.9], [19, 0.6, 1.65], [20, 0.85, 1.8], [21, 0.7, 1.9], [22, 0.65, 1.6], [23, 0.85, 1.8], [24, 0.85, 1.8], [25, 0.95, 2.0], [26, 0.7, 1.9], [27, 0.85, 1.8], [28, 0.6, 1.35], [29, 0.8, 1.5], [30, 0.75, 1.4]]:
		var scales := Difficulty.scales("hard", row[0])
		expect(is_equal_approx(scales.hp,row[1]) and is_equal_approx(scales.attack,row[2]),"hard date boundary "+str(row[0]))
	var isolated := Difficulty.scales("hard", 25)
	isolated["count"] = 99.0
	var day_two := Difficulty.scales("hard", 2)
	expect(is_equal_approx(float(day_two.get("count", 1.0)), 1.0) and is_equal_approx(float(day_two.get("interval", 1.0)), 0.99) and is_equal_approx(float(day_two.get("timeline", 1.0)), 1.0), "date pressure and returned scale mutations do not leak into DAY2")
	for row in [[1, 1, 1.8], [2, 1, 1.8], [3, 0.75, 1.8], [4, 1, 1.8], [5, 0.45, 1.8], [7, 0.45, 1.8], [8, 0.4, 2.6], [9, 0.45, 1.8], [10, 0.45, 2.3], [11, 0.3375, 1.9], [12, 0.3375, 1.9], [15, 0.3375, 1.9], [20, 0.3375, 1.9], [27, 0.3375, 1.9], [28, 0.3375, 1.3], [30, 0.3375, 1.3]]:
		var scales := Difficulty.scales("normal",row[0])
		expect(is_equal_approx(scales.hp,row[1]) and is_equal_approx(scales.attack,row[2]),"normal tuned date boundary "+str(row[0]))
	for row in [[7,1.0],[8,.6],[9,1.0],[14,1.0],[15,.75],[16,1.0],[19,1.0],[20,.75],[21,1.0],[29,1.0],[30,.75]]:
		expect(is_equal_approx(float(Difficulty.scales("normal",row[0]).get("timeline",1.0)),float(row[1])),"normal pacing boundary "+str(row[0]))
	for id in Difficulty.IDS:
		var rules := Difficulty.rules(id)
		expect(rules.defeat.unlimited_retries and not rules.defeat.penalty,"no retry limit or penalty "+id)
		expect(bool(rules.defeat.retry_weakening.enabled)==(id=="easy"),"stage5 retry weakening only easy "+id)
		for rule in rules.combat.values(): expect(bool(rule.enabled)==(id=="hard"),"stage5 combat axes only hard "+id)
	var original := Difficulty.catalog.duplicate(true)
	for id in Difficulty.IDS:
		var old := {"scales":original.levels[id].scales.duplicate(true)}
		Difficulty.catalog.levels[id] = old
		expect(Difficulty.scales(id,22)==old.scales,"six-number schema retains scales "+id)
		expect(Difficulty.growth(id,"experience")==1 and Difficulty.growth(id,"bond")==1 and Difficulty.growth(id,"training_cap_bonus")==0,"legacy growth neutral "+id)
		expect(Difficulty.amount(60,id,"kill_gold")==60,"legacy kill reward neutral "+id)
	Difficulty.catalog = original
	GameState.difficulty="easy"
	for row in [[1,4], [10,4], [11,6], [20,6], [21,9]]:
		GameState.day=row[0]; expect(game._training_level_cap()==row[1],"easy training cap "+str(row))
	GameState.day=1; GameState.difficulty="normal"
	var focus_base: int=game._result_growth_choice_bonus()
	GameState.difficulty="easy"
	expect(game._result_growth_choice_bonus()==roundi(focus_base*1.25),"easy focus EXP uses growth axis")
	game._init_roster(); game.selected_monster_id="slime"
	game._train_selected_monster()
	expect(game.monster_roster.slime.exp==25,"actual easy training grants25 instead of20")
	game._init_roster(); GameState.difficulty="hard"
	game._train_selected_monster()
	expect(game.monster_roster.slime.exp==21,"hard training uses105 percent growth to offset observed escape XP loss")
	game._init_roster(); GameState.reset()

func check_waves_and_experience() -> void:
	var legacy_output:=OS.get_environment("MAWANG_QA_OUTPUT")
	var legacy_script = load("res://"+(legacy_output if legacy_output!="" else "tmp/v140_stage1")+"/LegacyWaveManager.gd")
	var daily := []
	var normal_total := 0
	var easy_count := 0
	var normal_count := 0
	for day in range(1,31):
		GameState.day=day
		var catalog: Dictionary=game._active_wave_catalog(day)
		var normal := Waves.new(); var easy := Waves.new(); var neutral := Waves.new(); var old = legacy_script.new()
		normal.setup(day,catalog,{},Difficulty.scales("normal",day))
		easy.setup(day,catalog,{},Difficulty.scales("easy",day))
		neutral.setup(day,catalog,{}, {})
		old.setup(day,catalog)
		expect(neutral.schedule==old.schedule,"neutral exact legacy schedule DAY%d"%day)
		var timeline=func(entry): return [entry.enemy_id,entry.time]
		var normal_clock: float=float(Difficulty.scales("normal",day).get("timeline",1.0))
		var expected_timeline=old.schedule.map(func(entry): return [entry.enemy_id,entry.time*normal_clock])
		expect(normal.schedule.map(timeline)==expected_timeline,"normal composition and data-driven timing DAY%d"%day)
		expect(easy.schedule.size()==(maxi(1,roundi(normal.schedule.size()*.85)) if not normal.schedule.is_empty() else 0),"easy total count DAY%d"%day)
		for protected_id in Difficulty.catalog.count_protected_enemy_ids:
			var before_count := normal.schedule.filter(func(entry): return entry.enemy_id==protected_id).size()
			var after_count := easy.schedule.filter(func(entry): return entry.enemy_id==protected_id).size()
			expect(before_count==after_count,"easy retains authored boss "+protected_id+" DAY"+str(day))
		var old_exp := 0
		for entry in old.schedule:
			var stats: Dictionary=game.combat_scene._scaled_enemy_stats(entry.enemy_id,entry)
			old_exp += maxi(5,int(int(stats.get("exp",0))/3))
		var budget: int=game._normal_wave_experience(catalog)
		expect(budget==old_exp,"normal per-day legacy EXP DAY%d"%day)
		GameState.difficulty="easy"
		game._capture_battle_growth_start()
		game.wave_manager.setup(day,catalog,{},Difficulty.scales("easy",day))
		game._prepare_battle_experience(catalog)
		for entry in game.wave_manager.schedule:
			var defeated=preload("res://scripts/units/Unit.gd").new()
			defeated.exp_reward=int(game.combat_scene._scaled_enemy_stats(entry.enemy_id,entry).exp)
			defeated.set_meta("growth_exp_weight",game.battle_schedule_exp_weight)
			game._record_battle_enemy_experience(defeated); defeated.free()
		game._apply_battle_shared_exp()
		var amount: int=game.battle_contribution_stats.slime.shared_exp
		expect(absi(amount-roundi(old_exp*1.25))==0,"easy 1.25 normal-budget EXP DAY%d"%day)
		daily.append({"day":day,"normal":budget,"easy":amount,"normal_count":normal.schedule.size(),"easy_count":easy.schedule.size()})
		normal_total+=budget; normal_count+=normal.schedule.size(); easy_count+=easy.schedule.size()
	GameState.day=1; GameState.difficulty="normal"
	expect(normal_total==2268,"baseline 0182c static shared EXP 2268")
	expect(normal_count==262,"baseline 0182c enemy total 262")
	# Author modifiers still change the neutral budget once, including reward_scale.
	var test_waves := {"day_1":[{"enemy_id":"explorer","count":4,"reward_scale":1.5}]}
	var modifiers := {"test":{"enemy_count_deltas":{"explorer":2}}}
	var manager := Waves.new(); manager.setup(1,test_waves,modifiers)
	var expected := 0
	for entry in manager.schedule:
		expected+=maxi(5,int(int(game.combat_scene._scaled_enemy_stats(entry.enemy_id,entry).exp)/3))
	expect(game._normal_wave_experience(test_waves,modifiers)==expected,"modifier EXP computed exactly once")
	# Successful budget shares preserve normal escape/summon rewards without
	# rewarding escapes or allowing the smaller easy count to shrink full-clear EXP.
	game._capture_battle_growth_start(); game.battle_earned_shared_exp=0.0
	var enemy=preload("res://scripts/units/Unit.gd").new(); enemy.exp_reward=30
	enemy.set_meta("growth_exp_weight",1.0)
	game._record_battle_enemy_experience(enemy); game._record_battle_enemy_experience(enemy)
	expect(game.battle_earned_shared_exp==10.0,"normal kill budget retained once; escapes never credited")
	enemy.free()
	var summoned=preload("res://scripts/units/Unit.gd").new(); summoned.exp_reward=45
	game._record_battle_enemy_experience(summoned)
	expect(game.battle_earned_shared_exp==25.0,"unscheduled reinforcements preserve legacy reward")
	summoned.free()
	var plain := {"damage_dealt":600,"damage_absorbed":200,"finishing_blows":1,"facility_value":100}
	var reference: Dictionary=game._activity_exp_breakdown(plain)
	for id in Difficulty.IDS:
		for day in [1,11,22]:
			GameState.difficulty=id; GameState.day=day
			var scaled := plain.duplicate(true); var scales := Difficulty.scales(id,day)
			scaled.damage_dealt=plain.damage_dealt*scales.hp
			scaled.damage_absorbed=plain.damage_absorbed*scales.attack
			expect(game._activity_exp_breakdown(scaled)==reference,"activity independent of difficulty HP/attack "+id+str(day))
	GameState.reset()
	evidence["daily_experience"]=daily
	evidence["wave_totals"]={"normal_exp":normal_total,"normal_count":normal_count,"easy_count":easy_count}

func check_growth() -> void:
	var rows := []
	for id in DataRegistry.monsters:
		expect(Growth.catalog.species_types.has(id),"explicit growth type "+id)
		for level in [1,5,10]:
			var base: Dictionary=DataRegistry.monster(id)
			var stats := Growth.stats_at_level(id,base,level)
			var old := [int(base.max_hp)+(level-1)*20,int(base.atk)+(level-1)*3,int(base.def)+level-1]
			var after := [stats.max_hp,stats.atk,stats.def]
			expect(stats.max_hp>0 and stats.atk>0,"valid grown body "+id+str(level))
			if level==1: expect(old==after,"level1 identical "+id)
			else: rows.append({"id":id,"level":level,"old":old,"new":after,"skill":stats.support_effect_multiplier})
	game.monster_roster.spore_healer={"level":5,"exp":0,"bond":0,"room":"recovery"}
	game.monster_roster.slime.level=5
	expect(game._scaled_monster_stats("slime").max_hp==284,"old save level5 gets shield growth immediately")
	expect(game._scaled_monster_stats("spore_healer").support_effect_multiplier==1.12,"support skill level5 +12 percent")
	var actor=preload("res://scripts/units/Unit.gd").new()
	actor.support_effect_multiplier=1.12
	expect(actor.outgoing_heal_amount(100,false)==112,"actual outgoing healing uses support growth without crown")
	actor.free()
	expect(is_equal_approx(Growth.effect(1.15,"move_multiplier",1.27),1.1905),"support buff scales its effect above1, not base1")
	expect(Growth.effect(10,"cooldown",1.27)==10,"support growth does not increase cooldown or cost")
	game.monster_roster.erase("spore_healer"); game._init_roster()
	evidence["stats_comparison"]=rows

func check_rewards() -> void:
	GameState.reset(); game._init_roster()
	game.deployed_instance_ids.assign(["mon_core_pudding","mon_core_gob"])
	game._capture_battle_growth_start(); game.battle_shared_exp_budget=100
	game._record_monster_contribution("slime","damage_absorbed",100)
	game._record_monster_contribution("goblin","damage_dealt",100)
	game._record_monster_contribution("imp","damage_dealt",9999)
	expect(game._battle_mvp()=="goblin","only deployed MVP; stable tie break")
	game._apply_battle_shared_exp()
	expect(game.monster_roster.slime.exp==100 and game.monster_roster.imp.exp==70,"deployed100 reserve70")
	expect(game.monster_roster.goblin.exp==110,"one MVP gets10 percent of shared budget")
	var snapshot: Dictionary=game.monster_roster.duplicate(true)
	game._apply_battle_shared_exp(); expect(game.monster_roster==snapshot,"shared/MVP grant idempotent")
	game._init_roster(); game._capture_battle_growth_start(); game.battle_shared_exp_budget=100
	game._record_monster_contribution("slime","shield_absorbed",80)
	game._record_monster_contribution("goblin","effective_healing",81)
	expect(game._battle_mvp()=="goblin","healing and absorbed barrier are existing MVP evidence")
	game._commit_or_rollback_battle_progress(false)
	expect(game.monster_roster.slime.exp==0 and game.monster_roster.goblin.exp==0,"loss grants no wave or MVP EXP")
	game._init_roster(); game._capture_battle_growth_start()
	game.battle_deployed_ids.assign(["slime"]); game.battle_deployment_captured=true
	game.battle_shared_exp_budget=100; game._apply_battle_shared_exp()
	expect(game.monster_roster.slime.exp==100 and game.monster_roster.goblin.exp==70,"actual spawned list overrides campaign-wide deployment list")
	expect(game._battle_mvp()=="","no arbitrary MVP with no contribution")
	game.deployed_instance_ids.clear()

func check_optional_fields() -> void:
	game._normalize_monster_roster_legacy_fields()
	for row in game.monster_roster.values():
		expect(row.nickname=="" and row.personal_record=={} and row.selected_traits==[],"missing identity fields default without invented history")
	var snapshot:=GameState.campaign_snapshot(); snapshot.erase("difficulty_lowered_history")
	expect(GameState.restore_campaign_snapshot(snapshot) and GameState.difficulty_lowered_history==[],"legacy difficulty history absent defaults empty")
	snapshot.difficulty_lowered_history=[{"from":"hard","to":"normal","day":5}]
	expect(GameState.restore_campaign_snapshot(snapshot),"difficulty lowering history restores")
	snapshot.difficulty_lowered_history=[{"from":"easy","to":"hard","day":5}]
	expect(not GameState.restore_campaign_snapshot(snapshot),"invalid difficulty upgrade history rejected")
	expect(Growth.validate_optional({"nickname":12})!="","malformed nickname rejected")
	GameState.reset()

func check_save_compatibility() -> void:
	# All 1.3.1-1.3.3 use these same six formats; fixtures omit every new field.
	game._onboarding_start_new_game("normal")
	game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
	game._set_screen("management",false); GameState.day=2; GameState.player_name="Stage1"
	use_paths("user://legacy_source/")
	game.campaign_save_enabled=true
	game._schedule_campaign_autosave("management")
	expect(game._flush_campaign_autosave(),"prepare six legacy-format copies: "+str(game.campaign_save_error))
	if not FileAccess.file_exists(game.campaign_save_path): return
	game.campaign_save_enabled=false
	var legacy_sources := []
	for version in range(1,7):
		var path := "user://legacy_source/campaign_save_v%d.json"%version
		var value: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
		strip_new_fields(value)
		var destination := "user://legacy_fixtures/campaign_save_v%d.json"%version
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://legacy_fixtures/"))
		write_json(destination,value); legacy_sources.append(destination)
	await release()
	for version in range(1,7):
		await spawn()
		var source: String=legacy_sources[version-1]
		var hash_before:=FileAccess.get_sha256(source)
		var folder: String="user://legacy_continue/v%d/"%version
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		expect(DirAccess.copy_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(folder+"campaign_save_v%d.json"%version))==OK,"copy legacy v%d"%version)
		use_paths(folder)
		expect(game.campaign_save_status=="valid","legacy v%d inspect: "%version+game.campaign_save_error)
		if game.campaign_save_status=="valid":
			game._continue_campaign_save(); await settle()
			expect(GameState.day==2 and game.current_screen=="management","legacy v%d continues checkpoint"%version)
			expect(game.graph.validation_summary().ok,"legacy v%d graph usable"%version)
			expect(game.monster_roster.slime.nickname=="" and game.monster_roster.slime.selected_traits==[],"legacy v%d optional defaults"%version)
			game.monster_roster.slime.nickname="Stage1"
			game.monster_roster.slime.personal_record={"mvp_count":2}
			game.monster_roster.slime.selected_traits=["future_trait"]
			GameState.difficulty_lowered_history=[{"from":"hard","to":"normal","day":1}]
			game.campaign_save_enabled=true
			expect(game._write_campaign_v2_snapshot(),"new fields roundtrip writes all six formats: "+game.campaign_save_error)
			game.campaign_save_enabled=false
			game._continue_campaign_save(); await settle()
			expect(game.monster_roster.slime.nickname=="Stage1" and game.monster_roster.slime.personal_record.mvp_count==2 and game.monster_roster.slime.selected_traits==["future_trait"],"new identity retained after canonical migration")
			expect(GameState.difficulty_lowered_history.size()==1,"lowering history retained")
			expect(FileAccess.get_sha256(source)==hash_before,"legacy source untouched v%d"%version)
		await release()
	for version in [5,6]:
		await spawn()
		var source := "res://tools/tests/fixtures/v130r_food/campaign_save_v%d.json"%version
		var original_hash := FileAccess.get_sha256(source)
		var folder := "user://committed_fixture/v%d/"%version
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		expect(DirAccess.copy_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(folder+"campaign_save_v%d.json"%version))==OK,"copy committed original fixture")
		use_paths(folder)
		expect(game.campaign_save_status=="valid","committed original v%d inspect: "%version+game.campaign_save_error)
		if game.campaign_save_status=="valid":
			game._continue_campaign_save(); await settle()
			expect(GameState.day==2 and game.current_screen=="management","committed original v%d continues"%version)
			expect(game.monster_roster.slime.nickname=="" and game.monster_roster.slime.personal_record=={},"original fixture optional defaults")
			expect(FileAccess.get_sha256(source)==original_hash,"committed original bytes unchanged")
		await release()
	await spawn()

func strip_new_fields(value) -> void:
	if value is Dictionary:
		for key in ["nickname","personal_record","selected_traits","difficulty_lowered_history","battle_experience"]: value.erase(key)
		for child in value.values(): strip_new_fields(child)
	elif value is Array:
		for child in value: strip_new_fields(child)
