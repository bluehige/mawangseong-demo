extends "res://tools/tests/V140Stage2ATest.gd"
const View = preload("res://scripts/systems/monsters/GrowthPresentation.gd")
const Promotion = preload("res://scripts/ui/PromotionPresentation.gd")
var presentation_proof := {}

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false)
	check_models()
	await check_bundle_and_route()
	await check_rolo_card()
	check_bands()
	await check_promotions()
	check_report_rules()
	await check_daily_flow()
	await check_presentation_save()
	await check_save_compatibility()
	expect(game.growth_report_state=={},"old save with no report fields opens without invented history")
	await release()
	presentation_proof["checks"]=checks; presentation_proof["failures"]=failures
	write_json("res://tmp/v140_stage1/stage2b_checks.json",presentation_proof)
	print("V140_STAGE2B checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_models() -> void:
	for id in Growth.catalog.species_types:
		for boundary in [[2,3],[4,5],[7,8]]:
			game.monster_roster[id]={"level":boundary[1],"selected_traits":[]}
			var row: Dictionary={"monster_id":id,"level_before":boundary[0],"level_after":boundary[1]}
			var model:=View.level_card(game,row)
			expect(model.before==Growth.stats_at_level(id,DataRegistry.monster(id),boundary[0]),"card before formula "+id+str(boundary))
			expect(model.after==Growth.stats_at_level(id,DataRegistry.monster(id),boundary[1]),"card after formula "+id+str(boundary))
	for key in View.catalog.text:
		for locale in ["ko","en","ja"]: expect(not View.text(key,locale).is_empty(),"localized presentation "+key+locale)
	game._init_roster()

func result_rows(ids: Array) -> Array:
	var rows: Array=[]
	for id in ids:
		game.monster_roster[id]={"level":3,"exp":5,"bond":0,"room":"barracks","selected_traits":[]}
		rows.append({"monster_id":id,"level_before":2,"level_after":3,"levels_gained":1,"exp_after":5,"next_exp":110})
	return rows

func check_bundle_and_route() -> void:
	quiet_new_game(); GameState.day=5; GameState.player_name="Stage2B"
	game.last_growth_summary=result_rows(["slime","goblin","spore_healer","imp","war_drummer","mimic_porter","stone_sentinel","kobold_scout"])
	game.result_summary={"win":true,"growth":game.last_growth_summary,"metrics":{"combat_time":100}}
	game._set_screen("result",false); await settle()
	expect(game.ui_layer.find_children("ResultLevelUpCard_*","PanelContainer",true,false).size()==3,"eight level-ups bundle to three cards")
	var more: Button=game.ui_layer.find_child("ResultMoreLevelUps",true,false)
	expect(more!=null and more.text.contains("5"),"remaining five disclosed")
	more.pressed.emit(); await settle()
	expect(game.ui_layer.find_children("ResultLevelUpCard_*","PanelContainer",true,false).size()==8,"expand reveals every level-up")
	expect(game.ui_layer.find_child("LevelUpSupport_spore_healer",true,false)!=null,"support effect percentage shown")
	var notice: Button=game.ui_layer.find_child("ResultTraitChoice_slime",true,false)
	expect(notice!=null and not notice.disabled,"milestone choice notice is actionable")
	notice.pressed.emit(); await settle()
	expect(game.current_screen=="monster" and game.result_trait_return,"result routes to management trait screen")
	game.ui_layer.find_child("TraitChoice_shield_endure",true,false).pressed.emit(); await settle()
	game.ui_layer.find_child("TraitConfirmButton",true,false).pressed.emit(); await settle()
	game.ui_layer.find_child("MonsterBackButton",true,false).pressed.emit(); await settle()
	expect(game.current_screen=="result" and GameState.day==5,"choice returns to same result without skipping a day")
	expect(game.ui_layer.find_child("ResultTraitNotice_slime",true,false)==null,"selected milestone notice clears")
	# Check the actual cards under all supported runtime locales and size presets.
	for locale in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(locale,false)
		for scale in UISettings.TEXT_SCALES:
			UISettings.set_text_scale(scale,false); game._set_screen("result",false); await settle()
			for label in game.ui_layer.find_children("LevelUp*","Label",true,false):
				expect(label.get_minimum_size().y<=label.size.y+1,"level card label vertical fit "+locale+str(scale)+label.name)
				expect(label.get_visible_line_count()==label.get_line_count(),"level card lines visible "+locale+label.name)
			var scroll: ScrollContainer=game.ui_layer.find_child("ResultGrowthScroll",true,false)
			expect(scroll.get_h_scroll_bar().max_value<=scroll.size.x+1,"bundled result has no horizontal scroll "+locale+str(scale))
	UISettings.set_text_scale(1,false); LanguageSettings.set_locale("ko",false)
	# Japanese keys use the same wrapping controls without adding an app locale.
	var box:=VBoxContainer.new(); box.size=Vector2(1100,400); add_child(box)
	for scale in UISettings.TEXT_SCALES:
		UISettings.text_scale=scale
		var label: Label=game.management_scene.monster_ui.kit_line(box,View.text("stats","ja") % [999,1200,99,130,20,30])
		await settle(); expect(label.get_minimum_size().y<=label.size.y+1,"Japanese wrapped copy fit "+str(scale))
	box.queue_free(); UISettings.text_scale=1

func check_bands() -> void:
	game._clear_units()
	for row in [[1,0],[2,0],[3,1],[4,1],[5,2],[7,2],[8,3],[12,3]]:
		var unit=actor("slime",row[0],[])
		expect(unit.growth_band==row[1] and unit.growth_aura.band==row[1],"actual aura boundary "+str(row[0]))
		expect(unit.growth_name_frame.get_theme_stylebox("panel").border_width_left==row[1]+1,"non-color name border boundary "+str(row[0]))
		var aura_id: int=unit.growth_aura.get_instance_id(); var frame_id: int=unit.growth_name_frame.get_instance_id()
		var count: int=unit.get_child_count()
		for tick in range(120): unit._physics_process(1.0/60)
		expect(unit.get_child_count()==count and unit.growth_aura.get_instance_id()==aura_id and unit.growth_name_frame.get_instance_id()==frame_id,"persistent markers allocate no per-frame nodes")
	game._clear_units()
	var crowd: Array=[]
	for index in range(40): crowd.append(actor("slime",1+index%10,[]))
	var actor_nodes: int=game.unit_root.get_child_count()
	for tick in range(10):
		for unit in crowd: unit._physics_process(1.0/60)
	expect(game.unit_root.get_child_count()==actor_nodes and crowd.all(func(unit): return unit.has_node("GrowthBandAura") and unit.name_label.has_node("GrowthBandNameFrame")),"forty actors retain their original marker nodes")
	game._clear_units()


func check_rolo_card() -> void:
	quiet_new_game(); GameState.day=4; game._unlock_kobold_scout_commander()
	game._capture_battle_growth_start(); game.battle_shared_exp_budget=100; game.battle_earned_shared_exp=100
	game._reset_battle_contribution_stats(); game.last_growth_summary=game._commit_or_rollback_battle_progress(true)
	game.result_summary={"win":true}; game._set_screen("result",false); await settle()
	var more: Button=game.ui_layer.find_child("ResultMoreLevelUps",true,false)
	if more!=null: more.pressed.emit(); await settle()
	expect(game.ui_layer.find_child("ResultLevelUpCard_kobold_scout",true,false)!=null,"support-only Rolo level-up is also visible")
	expect(game.ui_layer.find_child("GrowthChoice_kobold_scout",true,false)==null,"support-only Rolo does not gain a defense focus reward button")

func check_promotions() -> void:
	var forms: Array=[]
	for id in DataRegistry.evolution_rules:
		quiet_new_game(); GameState.day=12; game.campaign_chapter_two_started=true
		GameState.gold=10000; GameState.mana=10000; GameState.infamy=10000
		var rule: Dictionary=DataRegistry.evolution_rule(id).duplicate(true); rule.id=id
		var species: String=rule.monster_id
		GameState.day=maxi(12,int(rule.get("unlock_day",12)))
		if not game.monster_roster.has(species): game.monster_roster[species]={"level":1,"exp":0,"bond":0,"room":"barracks","personal_record":{"joined_day":int(rule.get("nominal_join_day_draft",1))}}
		if rule.has("unlock_from_join_day"): game.monster_roster[species].personal_record={"joined_day":int(rule.get("nominal_join_day_draft",1))}
		game.monster_roster[species].level=5; game.monster_roster[species].bond=100; game.selected_monster_id=species
		game._set_screen("monster",false); await settle()
		var old_path: String=game.management_scene.monster_portrait_path(species)
		var packet:=Promotion.from_rule(game,species,rule,old_path)
		expect(ResourceLoader.exists(packet.before_portrait) and ResourceLoader.exists(packet.after_portrait),"existing promotion portraits "+id)
		expect(packet.form_id==id and packet.seconds==1.5 and ResourceLoader.exists(rule.combat_sprite),"generic promotion packet "+id)
		var before_gold: int=GameState.gold
		expect(game._promote_monster(species,id),"actual promotion accepted "+id+game._promotion_block_reason(species,id))
		var overlay: Control=game.ui_layer.get_node_or_null("PromotionPresentation")
		expect(overlay!=null and overlay.packet.form_id==id,"actual transition shown "+id)
		if overlay!=null:
			overlay.stage.set_process(false); overlay.advance(.75)
			expect(overlay.before.modulate.a<1 and overlay.after.modulate.a>0,"old to new visual transition "+id)
			game.ui_layer.find_child("PromotionSkipButton",true,false).pressed.emit(); await settle()
			expect(game.ui_layer.get_node_or_null("PromotionPresentation")==null,"skip disposes presentation "+id)
			expect(GameState.gold==before_gold-int(rule.cost.gold) and game.monster_roster[species].promotion_id==id,"skip keeps promotion and charges once "+id)
		forms.append(id)
	presentation_proof["promotion_forms"]=forms
	# A future form is just a packet; no new form branch or asset generation.
	var presentation=Promotion.new(); game.ui_layer.add_child(presentation)
	presentation.setup(game,{"form_id":"future_data_only","before_portrait":DataRegistry.evolution_rules[forms[0]].portrait,"after_portrait":DataRegistry.evolution_rules[forms[1]].portrait,"display_name":"Future","seconds":1.5,"sound_event":"combat.outcome.reward"})
	presentation.stage.set_process(false); presentation.advance(1.5); await settle()
	expect(game.ui_layer.get_node_or_null("PromotionPresentation")==null,"data-only future form auto-completes")

func check_report_rules() -> void:
	expect(View.report_choice({},{}).is_empty(),"no baseline no praise")
	expect(View.report_choice({"seconds":100,"day1_damage":100},{"seconds":120,"damage":80,"levels":0}).is_empty(),"worse results omitted")
	expect(View.report_choice({"seconds":100},{"seconds":90}).key=="faster","faster actual clear picked")
	expect(View.report_choice({"day1_damage":100},{"damage":125}).value==25,"DAY1 damage actual percentage")
	expect(View.report_choice({"seconds":100},{"seconds":120,"levels":2}).key=="levels","worse time uses real level-ups")
	quiet_new_game(); game.growth_report_state={}
	expect(View.retrospect(game).is_empty(),"old saves have no invented retrospective")

func check_daily_flow() -> void:
	quiet_new_game(); game.set_process(false); game.set_physics_process(false)
	var days: Array=[]
	for day in range(1,13):
		GameState.day=day; game._clear_units(); game._capture_battle_growth_start(); game._reset_battle_contribution_stats()
		game.battle_deployed_ids.assign(["slime","goblin","imp"]); game.battle_deployment_captured=true
		var budget: int=game._normal_wave_experience(game._active_wave_catalog(day))
		game.battle_shared_exp_budget=budget; game.battle_earned_shared_exp=budget
		for id in ["slime","goblin","imp"]:
			game._record_monster_contribution(id,"damage_dealt",100+day*20)
			actor(id,int(game.monster_roster[id].level),game.monster_roster[id].get("selected_traits",[]))
		game.combat_time=120-day*2; game.current_screen="combat"
		game.combat_scene.finish_combat(true,"Stage2B deterministic settlement flow")
		await settle()
		expect(game.current_screen=="result","DAY%d actual settlement reaches result"%day)
		var ups:=View.level_rows(game.last_growth_summary).size()
		expect(game.ui_layer.find_children("ResultLevelUpCard_*","PanelContainer",true,false).size()==mini(ups,3),"DAY%d actual level-up cards reflect settlement"%day)
		if day==1: expect(game.result_summary.get("growth_report",{}).is_empty(),"DAY1 no fake historical comparison")
		else: expect(game.ui_layer.find_child("ResultGrowthReport",true,false)!=null,"DAY%d measured positive report"%day)
		if not game._pending_trait_choices().is_empty(): expect(game.ui_layer.find_child("ResultTraitChoice_"+str(game._pending_trait_choices()[0].monster_id),true,false)!=null,"DAY%d pending choice reachable"%day)
		var unit=actor("slime",int(game.monster_roster.slime.level),[])
		expect(unit.growth_band==View.band(int(game.monster_roster.slime.level)),"DAY%d actual actor band tracks growth"%day)
		if day==10: expect(game.ui_layer.find_child("ResultGrowthRetrospect",true,false)!=null,"DAY10 actual retrospective shown")
		days.append({"day":day,"level_ups":ups,"level":game.monster_roster.slime.level,"band":unit.growth_band,"pending":game._pending_trait_choices().size(),"report":game.result_summary.get("growth_report",{})})
		game._set_screen("management",false)
	presentation_proof["day1_to_12"]=days
	for day in [10,20,30]:
		GameState.day=day
		for scale in UISettings.TEXT_SCALES:
			UISettings.set_text_scale(scale,false); game._set_screen("result",false); await settle()
			expect(game.ui_layer.find_child("ResultGrowthRetrospect",true,false)!=null,"milestone card day"+str(day))
			var review:=View.retrospect(game)
			expect(review.after>=review.before and review.gain>0,"retrospect uses recorded origin and real level gains")
			for label in game.ui_layer.find_children("GrowthRetrospect*","Label",true,false): expect(label.get_minimum_size().y<=label.size.y+1,"milestone copy fits text preset "+str(scale))
	UISettings.set_text_scale(1,false)

func check_presentation_save() -> void:
	var state: Dictionary=game.growth_report_state.duplicate(true)
	var records: Dictionary=game.monster_roster.slime.personal_record.duplicate(true)
	quiet_new_game(); GameState.day=2; GameState.player_name="Stage2B"
	game.growth_report_state=state; game.monster_roster.slime.personal_record=records
	game.monster_roster.slime.level=3; game._set_screen("management",false); await settle()
	game.last_growth_summary=[{"monster_id":"slime","level_before":2,"level_after":3}]
	game.result_summary={"win":true,"growth_report":state.report}
	game._set_screen("result",false); game._open_result_trait_choices("slime"); await settle()
	use_paths("user://stage2b_save/"); game.campaign_save_enabled=true
	game._schedule_campaign_autosave("monster")
	expect(game._flush_campaign_autosave(),"presentation fields save from trait detour "+game.campaign_save_error)
	for version in range(1,7):
		var saved_text:=FileAccess.get_file_as_string("user://stage2b_save/campaign_save_v%d.json"%version)
		expect(saved_text.contains('"growth_report_state"') and saved_text.contains('"growth_origin"'),"optional presentation history present in format "+str(version))
	game.campaign_save_enabled=false; await release(); await spawn()
	use_paths("user://stage2b_save/"); game._continue_campaign_save(); await settle()
	expect(JSON.parse_string(JSON.stringify(game.growth_report_state))==JSON.parse_string(JSON.stringify(state)) and JSON.parse_string(JSON.stringify(game.monster_roster.slime.personal_record))==JSON.parse_string(JSON.stringify(records)),"report history and personal origin reload")
	expect(game.current_screen=="monster" and game.result_trait_return,"saved choice detour restores result return")
	game.ui_layer.find_child("MonsterBackButton",true,false).pressed.emit(); await settle()
	expect(game.current_screen=="result" and game.ui_layer.find_child("ResultGrowthReport",true,false)!=null,"reload returns to original report")

func strip_new_fields(value) -> void:
	if value is Dictionary:
		for key in ["nickname","personal_record","selected_traits","difficulty_lowered_history","battle_experience","growth_activity_ids","growth_report_state","trait_return_to_result","growth_report"]: value.erase(key)
		for child in value.values(): strip_new_fields(child)
	elif value is Array:
		for child in value: strip_new_fields(child)
