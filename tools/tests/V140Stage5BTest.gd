extends "res://tools/tests/V140Stage45ATest.gd"
const PreparationGrade=preload("res://scripts/map_builder/ApprovedGradeProgression.gd")

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false)
	for difficulty in ["easy","normal","hard"]:
		for nest in [false,true]: await check_preparation(difficulty,nest)
	await begin_kernel()
	check_redirect_recovery()
	check_seal_parent()
	game.combat_scene=old_controller
	await release()
	DirAccess.make_dir_recursive_absolute("res://tmp/v140_stage5/checks")
	write_json("res://tmp/v140_stage5/checks/management_day.json",{"checks":checks,"failures":failures})
	print("V140_STAGE5B checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_preparation(difficulty: String, nest: bool) -> void:
	quiet_new_game(); GameState.day=29; GameState.max_day=30; GameState.onboarding_complete=true
	GameState.difficulty=difficulty
	game.first_promotion_completed=true; game.campaign_chapter_two_started=true
	game.campaign_stage_two_unlock_ready=true; game.campaign_chapter_three_clear=true
	game.campaign_final_upgrade_ready=true; game.campaign_final_chapter_unlocked=true
	game._set_campaign_final_declaration("castle_oath")
	var layout:=Facilities.initial(game,"F"); layout.day=29
	var assigned: Dictionary={}
	if nest:
		layout=Facilities.preview(layout,"recovery_nest",Vector2i(8,0))
		expect(layout.ok,"preparation nest legally built "+difficulty)
		assigned={"mon_core_gob":{"building":layout.buildings[-1].id,"slot":0}}
	PreparationGrade.stash(game,layout,assigned)
	game._set_screen("management",false); await settle()
	var before: Dictionary=game.monster_roster.duplicate(true)
	game._confirm_management_only_day(); await settle()
	var label:=difficulty+" nest="+str(nest)
	expect(game.current_screen=="result" and game.result_summary.get("management_only",false),"actual management result "+label)
	expect(game.campaign_final_preparation_confirmed,"DAY29 preparation really confirmed "+label)
	expect(not game.last_growth_summary.is_empty() if nest else game.last_growth_summary.is_empty(),"facility-only bond rows "+label)
	expect(not game._result_growth_choice_required(),"management day never requires combat focus "+label)
	var initial_next: Button=game.ui_layer.find_child("NextDayButton",true,false)
	expect(initial_next!=null and not initial_next.disabled,"bond settlement never blocks the initial continue button "+label)
	expect(not game._choose_result_growth("goblin"),"management day cannot claim combat focus EXP "+label)
	expect(game.ui_layer.find_child("GrowthChoice_goblin",true,false)==null,"no misleading focus button on bond-only row "+label)
	var next: Button=game.ui_layer.find_child("NextDayButton",true,false)
	expect(next!=null and not next.disabled,"management result can continue without combat focus "+label)
	if next!=null: next.pressed.emit()
	await settle()
	expect(GameState.day==30 and game.current_screen=="management","actual DAY29 to DAY30 flow "+label)
	for id in before:
		expect(game.monster_roster[id].level==before[id].level and game.monster_roster[id].exp==before[id].exp,"management result grants no combat EXP "+id+label)
	if nest: expect(int(game.monster_roster.goblin.bond)>int(before.goblin.bond),"nest bond retained while continuing "+label)

func check_redirect_recovery() -> void:
	clear_kernel()
	var guide:=friend("crumpled_map")
	game.monster_roster.crumpled_map.level=11
	game.monster_roster.crumpled_map.selected_traits=["support_recovery"]
	var victim:=enemy("explorer")
	var duration: float=battle.monster_skills.v(guide,"wrong_way","duration",4)
	expect(is_equal_approx(duration,5.2),"Lv11 support duration retained")
	expect(cast(guide,"wrong_way"),"native wrong way first cast")
	expect(is_equal_approx(float(victim.get_meta("v130r_false_until")),duration),"full grown redirect duration")
	var ready:=float(victim.get_meta("v130r_wrong_way_ready"))
	expect(is_equal_approx(ready,2*duration+3.0),"same target return window uses actual grown duration and data")
	advance(duration+.01)
	expect(not battle.monster_skills.update_false_goal(victim) and victim.goal_room=="throne","expiry restores original goal")
	var events: int=battle.skill_events.size()
	expect(not cast(guide,"wrong_way"),"recovery excludes premature redirect of same target")
	expect(not victim.has_meta("v130r_original_goal"),"rejected redirect preserves restored goal protocol")
	expect(guide.skill_ready("wrong_way") and battle.skill_events.size()==events,"no targets consumes no cooldown or skill event")
	var second:=enemy("explorer",Vector2(40,0))
	expect(cast(guide,"wrong_way"),"another eligible target may be redirected during first target recovery")
	expect(second.has_meta("v130r_original_goal") and not victim.has_meta("v130r_original_goal"),"per target recovery does not block whole skill")
	second.free(); game.enemy_units.erase(second)
	advance(ready-victim.new_skill_clock+.01)
	expect(cast(guide,"wrong_way"),"same target becomes eligible after return window")
	clear_kernel(); guide=friend("crumpled_map")
	var boss:=enemy("leon")
	expect(not cast(guide,"wrong_way") and not boss.has_meta("v130r_original_goal"),"boss still cannot be redirected")

func check_seal_parent() -> void:
	var saved_screen: String=game.current_screen
	var saved_profile: Dictionary=game.campaign_profile.duplicate(true)
	var saved_envelope: Dictionary=game.campaign_save_v5_envelope.duplicate(true)
	var seals: Array=[{"difficulty":"hard","cycle":1}]
	game.campaign_profile.difficulty_seals=seals
	game.campaign_save_v5_envelope={"profile":{"difficulty_seals":seals}}
	for screen in ["ending","title"]:
		game.current_screen=screen
		game._show_difficulty_seal()
		var badge: Label=game.ui_layer.find_child("DifficultyClearSeal",true,false)
		expect(badge!=null and badge.get_parent()==game.ui_layer,"actual CanvasLayer accepts hard seal on "+screen)
		if badge!=null:
			expect(badge.text==preload("res://scripts/ui/DifficultyFeaturesUI.gd").caption("hard_seal"),"actual localized seal label "+screen)
			badge.free()
	Difficulty.catalog.features.clear_seal=false
	game._show_difficulty_seal()
	expect(game.ui_layer.find_child("DifficultyClearSeal",true,false)==null,"disabled seal does not create a label")
	Difficulty.catalog.features.clear_seal=true
	game.campaign_profile.difficulty_seals=[]; game.campaign_save_v5_envelope={"profile":{}}
	game._show_difficulty_seal()
	expect(game.ui_layer.find_child("DifficultyClearSeal",true,false)==null,"old profile without seal does not create a label")
	game.current_screen=saved_screen; game.campaign_profile=saved_profile; game.campaign_save_v5_envelope=saved_envelope
