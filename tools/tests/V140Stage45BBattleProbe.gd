extends "res://tools/tests/V140Stage4BattleProbe.gd"
## Three independent recorded-entry trials, not a campaign or a balance gate.
var promotion_mode:="off"
var frozen_assignments: Dictionary={}
var current_reference: Dictionary={}

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("promotions="): promotion_mode=arg.get_slice("=",1)
	label="stage45b_"+promotion_mode
	await super.run()

func place_defenders(v: Node) -> void:
	v.monster_ui.assignments=frozen_assignments.duplicate(true)
	expect(Members.sanitize(v.placement,v.monster_ui.assignments,v.monster_ui.members).size()==v.monster_ui.assignments.size(),"recorded deployment remains legal without recommendation changes")
	Grade.stash(game,v.placement,v.monster_ui.assignments)

func _capture_day_end() -> void: pass # Independent entries have no next-day focus.

func configure_trial_battle(b: RefCounted) -> void:
	expect(game.spawned_count==0,"no enemies spawned before recorded schedule injection")
	game.wave_manager.schedule=current_reference.schedule.duplicate(true)
	game.wave_manager.next_index=0; game.wave_manager.elapsed=0
	game.wave_manager.total_to_spawn=game.wave_manager.schedule.size()
	game.combat_time=0
	var budget:=0
	for entry in game.wave_manager.schedule:
		var stats: Dictionary=b._scaled_enemy_stats(entry.enemy_id,entry)
		budget+=maxi(5,int(int(stats.get("exp",0))/3))
	game.battle_shared_exp_budget=budget; game.battle_earned_shared_exp=0; game.battle_schedule_exp_weight=1
	seed(run_seed+GameState.day*1000)

func campaign() -> void:
	var path: String=trial_reference_path()
	expect(FileAccess.file_exists(path),"0182 recorded normal baseline entries exist")
	if not FileAccess.file_exists(path): return
	var baseline: Array=JSON.parse_string(FileAccess.get_file_as_string(path))
	for day in trial_days():
		var reference: Dictionary=baseline.filter(func(row): return int(row.day)==day)[0]
		current_reference=reference
		game._onboarding_start_new_game("normal")
		game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
		game.onboarding_enabled=false; game.tutorial_gate_enabled=false; game.tutorial_manager.active=false; game.story_feature_enabled=false
		game.campaign_save_enabled=false; game.campaign_autosave_pending=false
		game.set_process(false); game.set_physics_process(false)
		GameState.day=day; GameState.max_day=30; GameState.onboarding_complete=true; GameState.player_name="PromotionProbe"
		game.campaign_chapter_two_started=true; game.first_promotion_completed=true
		var group: String=game._campaign_required_raid_choice_group(day)
		for id in DataRegistry.raid_missions:
			if group!="" and DataRegistry.raid_mission(id).get("choice_group","")==group:
				game.completed_raids[id]=1; break # Gate only; no reward/modifier.
		game.monster_roster=reference.entry.roster.duplicate(true); game._normalize_monster_roster_legacy_fields()
		var added: Dictionary={}
		var forms: Array=["rat_union_cheese_knights","glue_snail_castle_snail","river_frog_pond_king","crumpled_map_labyrinth_blueprint","under_bed_shadow_nightmare_captain"]
		var count: int={12:1,16:3,20:5}.get(day,0)
		if promotion_mode=="on":
			for form in forms.slice(0,count):
				var rule: Dictionary=DataRegistry.evolution_rule(form)
				expect(game.monster_roster.has(rule.monster_id) and int(game.monster_roster[rule.monster_id].level)>=int(rule.required_level) and day>=int(rule.unlock_day),"comparison promotion meets recorded level and unlock "+form)
				game.monster_roster[rule.monster_id].promotion_id=form; added[rule.monster_id]=form
		frozen_assignments=reference.assignments.duplicate(true)
		for id in frozen_assignments: frozen_assignments[id].slot=int(frozen_assignments[id].slot)
		game.set_meta(Grade.SESSION,{"layout":reference.entry.layout.duplicate(true),"defenders":frozen_assignments.duplicate(true)})
		for key in ["gold","mana","food","infamy"]: GameState.set(key,int(reference.entry.wallet[key]))
		game.start_flow.guide_step=99; game.start_flow.command_seen=true
		game._set_screen("management",false); await frames(4)
		var v: Node=view()
		expect(v!=null and v.placement.grade==reference.entry.layout.grade,"recorded grade restored")
		if v==null: return
		v.monster_ui.joined.assign(v.monster_ui.members.keys().filter(func(id): return game.monster_roster.has(v.monster_ui.members[id].species_id)))
		v.monster_ui.food_income=int(reference.entry.layout.food_state.get("last",{}).get("income",15))
		v.placement.resources=reference.entry.layout.resources.duplicate(true)
		v.placement.food_state=reference.entry.layout.food_state.duplicate(true)
		GameState.demon_lord_max_hp=int(reference.max_hp_start); GameState.demon_lord_hp=int(reference.hp_start)
		Grade.stash(game,v.placement,frozen_assignments)
		seed(run_seed+day*1000)
		var result: Dictionary=await battle_day()
		result["day"]=day
		result["promotion_mode"]=promotion_mode; result["added_promotions"]=added
		result["reference_133"]={"hp":reference.hp,"duration":reference.duration,"hp_start":reference.hp_start,"max_hp_start":reference.max_hp_start}
		expect(result.get("assignments",{})==frozen_assignments,"both promotion conditions use frozen recorded deployment")
		expect(int(result.get("hp_start",0))==int(reference.hp_start),"comparison starts at recorded throne HP")
		rows.append(result); write_json("days",rows)
		if result.has("error"): return

func write_json(id: String,data) -> void:
	var folder: String="res://tmp/v140_stage1/"+label+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	var file:=FileAccess.open(folder+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"\t")); file.close()

func trial_days() -> Array: return [12,16,20]

func trial_reference_path() -> String:
	return "res://tmp/v140_baseline/normal_%d/days.json"%run_seed
