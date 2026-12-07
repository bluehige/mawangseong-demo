extends "res://tools/tests/V140Stage3Test.gd"
const Facilities = preload("res://scripts/map_builder/ApprovedPlacement.gd")
var facility_proof: Dictionary = {}

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false)
	check_space()
	check_refunds()
	check_traps()
	check_levels()
	check_synergies()
	await check_daily_facilities()
	await check_facility_battle()
	await check_facility_ui()
	await check_facility_save()
	await release(); await spawn()
	await check_save_compatibility()
	await release()
	facility_proof["checks"]=checks; facility_proof["failures"]=failures
	write_json("res://tmp/v140_stage1/stage4_checks.json",facility_proof)
	print("V140_STAGE4 checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_space() -> void:
	var initial := Facilities.initial(game,"F")
	expect(initial.ok and initial.buildings.size()==6,"F baseline six buildings intact")
	var candidate := initial.duplicate(true)
	expect(Facilities.construction_count(initial)==3,"fixed infrastructure excluded from six-site cap")
	var origins := [Vector2i(8,0),Vector2i(11,0),Vector2i(0,0)]
	for origin in origins:
		candidate=Facilities.preview(candidate,"watchtower",origin)
		expect(candidate.get("ok",false),"three simultaneous road-safe sites "+str(origin)+str(candidate.get("errors",[])))
		if not candidate.get("ok",false): break
	expect(Facilities.construction_count(candidate)==6,"three additional facilities fill cap")
	expect(not Facilities.preview(candidate,"watchtower",Vector2i(0,11)).ok,"new construction respects revised cap")
	var restored:=Facilities.restore(Facilities.snapshot(candidate),initial)
	expect(restored.ok and restored.buildings.size()==9,"old/new full roster restores without deleting buildings")
	Facilities.stage_rule(restored).area_room_count=2
	expect(Facilities.rebuild(restored).ok,"legacy layout above revised cap remains usable")
	facility_proof["space"]={"size":[22,16],"original_buildings":6,"fixed":3,"extra":candidate.get("buildings",[]).size()-6,"origins":str(origins)}

func check_refunds() -> void:
	var initial:=Facilities.initial(game,"F")
	expect(Facilities.refund(Facilities.building(initial,"barracks"),initial).is_empty(),"free initial barracks refunds zero")
	var legacy:=Facilities.snapshot(initial)
	for row in legacy.buildings:
		row.erase("payment_recorded"); row.erase("free_initial")
		row.paid=initial.catalog.get(row.kind,{}).get("cost",{}).duplicate()
	var restored:=Facilities.restore(legacy,initial)
	expect(restored.ok and int(Facilities.refund(Facilities.building(restored,"barracks"),restored).get("gold",0))==0,"legacy free building purchase component removed")
	restored.day=7
	var cost:=Facilities.upgrade_cost(restored,Facilities.building(restored,"barracks"))
	var upgraded:=Facilities.upgrade(restored,"barracks")
	expect(upgraded.ok,"free building upgrade allowed")
	for key in cost: expect(Facilities.refund(Facilities.building(upgraded,"barracks"),upgraded)[key]==int(cost[key])/2,"only real upgrade cost refunded "+key)
	var twice:=Facilities.restore(Facilities.snapshot(upgraded),initial)
	expect(Facilities.refund(Facilities.building(twice,"barracks"),twice)==Facilities.refund(Facilities.building(upgraded,"barracks"),upgraded),"migration is idempotent")
	var bought:=Facilities.preview(initial,"watchtower",Vector2i(8,0))
	var purchased: Dictionary=bought.buildings[-1]
	expect(Facilities.refund(purchased,bought).gold==int(initial.catalog.watchtower.cost.gold)/2,"purchased building refunds half actual price")
	var old_upgraded:=legacy.duplicate(true)
	for row in old_upgraded.buildings:
		if row.id=="barracks":
			row.level=2; row.capacity+=1
			for key in cost: row.paid[key]=int(row.paid.get(key,0))+int(cost[key])
	var migrated:=Facilities.restore(old_upgraded,initial)
	for key in cost: expect(Facilities.refund(Facilities.building(migrated,"barracks"),migrated)[key]==int(cost[key])/2,"old upgraded grant refunds upgrades only "+key)
	var old_purchase: Dictionary={"id":"watchtower_2","kind":"watchtower","paid":{"gold":100}}
	var expanded:=Facilities.initial(game,"D"); expanded.serial=2
	expanded.buildings=expanded.buildings.filter(func(row): return row.id not in ["watchtower_2","bait_treasure_2"])
	expect(Facilities.effective_paid(old_purchase,expanded).gold==100,"old E purchase keeps refund when ID matches expanded D site")
	var authored:=Facilities.initial(game,"D"); authored.serial=2
	var free_second:=Facilities.building(authored,"watchtower_2")
	free_second.erase("payment_recorded"); free_second.erase("free_initial"); free_second.paid={"gold":100}
	authored.buildings.append({"id":"watchtower_owned_2","kind":"watchtower"})
	expect(Facilities.effective_paid(free_second,authored).gold==0,"D authored second watchtower stays free when another building owns serial two")

func check_traps() -> void:
	for pair in [[1,14],[2,18],[3,21],[4,25]]: expect(Facilities.Effects.spike_damage(pair[0])==pair[1],"spikes scale with castle stage "+str(pair))
	var s:=Facilities.initial(game,"F")
	var routes:=Facilities.Effects.enemy_route_cells(s)
	var off_route:=0
	for c in s.road_cells:
		if routes.has(c): expect(Facilities.Effects.trap_warning(s,c)=="","route trap has no warning")
		else:
			off_route+=1
			expect(not Facilities.Effects.trap_warning(s,c).is_empty(),"unused side branch warns")
	expect(off_route>0,"F side-road warning is reachable")
	expect(s.catalog.spikes.cost.gold==40 and s.catalog.sticky.cost.gold==60,"established trap prices retained")

func check_levels() -> void:
	var s:=Facilities.initial(game,"F")
	for kind in Facilities.Effects.catalog.facilities:
		var last: Dictionary={}
		for level in range(1,5):
			var b: Dictionary={"kind":kind,"level":level}
			var e:=Facilities.Effects.effects(s,b)
			expect(e.radius>=float(last.get("radius",0)),"level radius never decreases "+kind+str(level))
			for locale in ["ko","en","ja","zh_CN"]:
				var lines:=Facilities.Effects.description(s,b,locale)
				expect(lines[0].contains("%.1f" % float(e.radius)),"description uses exact effect radius "+kind+str(level)+locale)
			last=e
	for level in range(1,5):
		var e:=Facilities.Effects.effects(s,{"kind":"barracks","level":level})
		expect(is_equal_approx(e.attack_bonus,.20+level*.05),"planned barracks level bonus "+str(level))
	var nest: Dictionary={"kind":"recovery_nest","level":2}
	var base:=Facilities.Effects.effects(s,nest)
	s.stage=4
	expect(is_equal_approx(Facilities.Effects.effects(s,nest).heal_fraction,base.heal_fraction*1.5),"existing recovery stage field connected")
	expect(is_equal_approx(Facilities.Effects.effects(s,{"kind":"barracks","level":1}).attack_bonus,.25*1.25),"existing barracks stage field connected")

func check_facility_battle() -> void:
	quiet_new_game(); GameState.day=7
	var original_controller=game.combat_scene
	game._set_screen("management",false); await settle()
	var view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	view.set_physics_process(false)
	view.placement=Facilities.initial(game,"E")
	view.placement.day=7
	view.monster_ui.set_mode("place"); view.monster_ui.auto_place()
	view.monster_ui.assignments={"mon_core_pudding":{"building":"barracks","slot":0},"mon_core_gob":{"building":"recovery_nest","slot":0},"mon_core_pynn":{"building":"watchtower","slot":0}}
	view.battle=load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view); game.combat_paused=true
	for unit in game.monster_units: unit.set_physics_process(false)
	for difficulty in ["normal","easy","hard"]:
		GameState.difficulty=difficulty; game.battle_earned_shared_exp=100; game.battle_shared_exp_applied=false
		game.battle_contribution_stats={}; game._apply_battle_shared_exp()
		var scaled: float=100*GameState.Difficulty.growth(difficulty,"experience")
		expect(game.battle_contribution_stats.slime.shared_exp==roundi(snappedf(scaled*1.15,.000001)),"actual barracks shared EXP with difficulty "+difficulty)
		expect(game.battle_contribution_stats.goblin.shared_exp==roundi(scaled),"nest does not grant barracks EXP "+difficulty)
	GameState.difficulty="normal"
	var actor=game.monster_units[0]
	for level in range(1,5):
		Facilities.building(view.placement,"barracks").level=level
		view.placement=Facilities.rebuild(view.placement); view.battle.map.setup(view.placement)
		actor.position=view.battle.map.world(view.placement.defense_points.barracks[0])
		var e:=Facilities.Effects.effects(view.placement,Facilities.building(view.placement,"barracks"))
		expect(is_equal_approx(view.battle._facility_attack_multiplier(actor,null),1.0+e.attack_bonus),"actual barracks upgrade effect "+str(level))
	actor.position=view.battle.map.world(view.placement.defense_points.recovery_nest[0]); actor.hp=1
	var before:=int(actor.hp)
	view.battle.update_room_effects(1)
	expect(actor.hp>before and game.facility_effect_stats.recovery_healing==actor.hp-before,"actual max-HP nest healing counted")
	actor.health.sync(0)
	expect(actor.health.get_node("FacilityBuff_recovery_nest").visible,"current combat shows persistent nest buff icon")
	var node_count: int=actor.health.get_child_count()
	for index in range(10): view.battle.update_room_effects(.01); actor.health.sync(0)
	expect(actor.health.get_child_count()==node_count,"buff refresh allocates no new nodes")
	view.battle.spawn_enemy("explorer")
	var enemy=game.enemy_units[-1]; enemy.set_physics_process(false)
	enemy.position=view.battle.map.world(view.placement.defense_points.watchtower[0])
	var watch:=Facilities.Effects.effects(view.placement,Facilities.building(view.placement,"watchtower"))
	expect(is_equal_approx(view.battle._facility_attack_multiplier(actor,enemy),1.0+watch.damage_bonus),"watch actually exposes enemies to allied damage")
	view.battle.update_room_effects(.1)
	expect(enemy.slow_timer<=0 and is_equal_approx(enemy.effective_move_speed(),enemy.move_speed*(1.0-watch.slow_fraction)),"watch aura actually slows without extending timed status")
	actor.hp=actor.max_hp
	actor.position=view.battle.map.world(view.placement.defense_points.ward_core[0])
	var local: float=view.battle.ward_multiplier(actor)
	expect(local<view.battle.ward_multiplier() and view.battle.ward_multiplier()<1.0,"ward global plus additional local protection")
	var ward_before:=int(game.facility_effect_stats.ward_damage_reduced)
	actor.receive_magic_damage(100)
	expect(game.facility_effect_stats.ward_damage_reduced>ward_before,"magic incoming records ward reduction")
	view.battle.map.rooms.ward_core.disabled_until=100
	expect(view.battle.ward_multiplier(actor)==1.0,"disabled ward has neither global nor local effects")
	view.battle.map.rooms.ward_core.disabled_until=0
	check_runtime_synergies(view,actor,enemy)
	for kind in Facilities.Effects.catalog.facilities:
		for level in range(1,5):
			var building: Dictionary={"kind":kind,"level":level}
			for locale in ["ko","en","ja","zh_CN"]:
				LanguageSettings.set_locale(locale,false)
				expect(view.effect_lines(building)==Facilities.Effects.description(view.placement,building),"UI and effects share values "+kind+str(level)+locale)
	view.battle.finish_combat(true,"Stage4 facility effects")
	await settle(); await settle()
	expect(game.result_summary.metrics.facility_effects.recovery_healing>0,"nest contribution survives settlement")
	expect(game.result_summary.metrics.facility_effects.ward_damage_reduced>0,"ward contribution survives settlement")
	expect(game.result_summary.metrics.facility_effects.decoy_income==8,"actual decoy income included in settlement")
	var contribution: Label=game.ui_layer.find_child("ResultFacilityContribution",true,false)
	expect(contribution!=null and contribution.is_visible_in_tree() and contribution.text==Facilities.Effects.contribution(game.result_summary.metrics.facility_effects),"facility contribution is visible on default results with actual statistics")
	var goblin_rows: Array=game.last_growth_summary.filter(func(row): return row.monster_id=="goblin")
	expect(not goblin_rows.is_empty() and goblin_rows[0].bond_gain==4,"nest adds one bond to ordinary victory bond")
	game.combat_scene=original_controller
	LanguageSettings.set_locale("ko",false)

func check_runtime_synergies(view: Node, actor: Node, enemy: Node) -> void:
	var saved: Dictionary=view.placement
	var f:=Facilities.preview(Facilities.initial(game,"F"),"recovery_nest",Vector2i(8,0))
	view.placement=f; view.battle.map.setup(f)
	var nest: Dictionary=f.buildings[-1]
	actor.position=view.battle.map.world(f.defense_points[nest.id][0])
	var healing: float=view.battle.facility_value(actor,"recovery_nest","heal_fraction")
	expect(is_equal_approx(healing,.04*1.25),"runtime hospital increases healing by twenty-five percent")
	view.battle.map.rooms.barracks.disabled_until=100
	expect(is_equal_approx(view.battle.facility_value(actor,"recovery_nest","heal_fraction"),.04),"disabled runtime neighbor removes hospital")
	view.battle.map.rooms.barracks.disabled_until=0
	var c:=Vector2i(7,10)
	expect(view.battle.map.is_road(c),"real F decoy-side road hosts synergy trap")
	view.battle.map.trap_cells[c]="spikes"; enemy.position=view.battle.map.world(c)
	enemy.hp=1000; enemy.max_hp=1000; view.battle.trap_next_hits={}
	view.battle.apply_cell_traps(enemy)
	expect(view.battle.trap_events[-1].damage==21,"watch trap multiplies actual fourteen damage by one point five")
	view.battle.spawn_enemy("thief")
	var thief: Node=game.enemy_units[-1]; thief.set_physics_process(false)
	thief.position=view.battle.map.world(c); thief.hp=1000; thief.max_hp=1000
	view.battle.apply_cell_traps(thief)
	expect(view.battle.trap_events[-1].damage==32,"decoy spike adds fifty percent to actual thief hit; links multiply")
	view.battle.map.trap_cells[c]="sticky"; view.battle.trap_next_hits={}; thief.slow_timer=0
	view.battle.apply_cell_traps(thief)
	expect(is_equal_approx(thief.slow_timer,3.0),"watch sticky synergy increases duration rather than slow magnitude")
	view.battle.map.trap_cells[c]="spikes"; view.battle.trap_next_hits={}; enemy.hp=1
	view.battle.apply_cell_traps(enemy)
	expect(view.battle.trap_events[-1].damage==1,"trap statistics cap overkill to actual HP loss")
	# Controlled overlapping aura tags exercise priority independently of geometry.
	var strong:=Facilities.building(f,"barracks"); strong.level=4
	var weak:=strong.duplicate(true); weak.id="overlap_weak"; weak.level=1
	f.buildings.append(weak); view.battle.map.rooms.overlap_weak={"facility_role":"barracks"}
	view.battle.map.cell_tags[view.battle.map.cell(actor.position)].aura=["barracks","overlap_weak"]
	view.battle.update_room_effects(0)
	expect(actor.get_meta("facility_buffs").barracks==" · ".join(Facilities.Effects.description(f,strong)),"weak last aura cannot overwrite strongest buff tooltip")
	view.placement=saved; view.battle.map.setup(saved)
	actor.position=view.battle.map.world(saved.defense_points.recovery_nest[0])

func check_daily_facilities() -> void:
	quiet_new_game(); await settle()
	var s:=Facilities.initial(game,"E"); s.day=7
	var members:=preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd").roster(game)
	var assigned: Dictionary={"mon_core_gob":{"building":"recovery_nest","slot":0}}
	for difficulty in ["normal","easy","hard"]:
		GameState.difficulty=difficulty
		var layout:=s.duplicate(true)
		var reward:=Facilities.Effects.claim_daily(layout,assigned,members)
		expect(reward.nest_ids==["goblin"] and reward.gold==GameState.Difficulty.amount(8,difficulty,"income"),"daily income and nest ownership "+difficulty)
		expect(Facilities.Effects.claim_daily(layout,assigned,members).is_empty(),"daily effects cannot be farmed "+difficulty)
		var saved:=Facilities.restore(JSON.parse_string(JSON.stringify(Facilities.snapshot(layout))),s)
		expect(saved.ok and Facilities.Effects.claim_daily(saved,assigned,members).is_empty(),"daily guard survives JSON reload "+difficulty)
		preload("res://scripts/map_builder/ApprovedGradeProgression.gd").stash(game,s,assigned)
		GameState.day=7; game.monster_roster.goblin.bond=10
		game._settle_management_facilities()
		expect(game.monster_roster.goblin.bond==10+roundi(GameState.Difficulty.growth(difficulty,"bond")),"actual management nest bond uses common grant "+difficulty)
		game.monster_roster.goblin.bond=0; game.monster_roster.goblin.personal_record.erase("facility_bond_fraction")
		for day in range(4): Facilities.Effects.grant_nest_bond(game,"goblin",1)
		expect(game.monster_roster.goblin.bond==roundi(4*GameState.Difficulty.growth(difficulty,"bond")),"four nest days retain fractional difficulty growth "+difficulty)
	GameState.difficulty="normal"; GameState.day=7
	var forecast:=Facilities.Effects.forecast(game,s)
	var count:=0
	for group in forecast.groups: count+=int(group.count)
	expect(forecast.day==7 and count==forecast.count and count>0,"forecast reuses full upcoming wave")
	var view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	view.placement=s; view.show_invasion_forecast(); await settle()
	expect(game.ui_layer.find_child("FacilityForecastTitle",true,false)!=null and game.ui_layer.find_children("FacilityForecast_*","Label",true,false).size()==forecast.groups.size(),"watch forecast opens actual detail UI")
	game.ui_layer.find_child("FacilityForecastClose",true,false).pressed.emit(); await settle()
	expect(game.ui_layer.find_child("FacilityForecast",true,false)==null,"forecast returns to management")

func check_synergies() -> void:
	var a:=Rect2i(0,0,5,5)
	expect(Facilities.Effects.adjacent(a,Rect2i(7,0,5,5)),"hospital across two-tile road at inclusive boundary")
	expect(not Facilities.Effects.adjacent(a,Rect2i(8,0,5,5)),"three-tile gap excludes hospital")
	expect(not Facilities.Effects.adjacent(a,Rect2i(5,5,5,5)),"corner contact excludes hospital")
	var s:=Facilities.initial(game,"F")
	s=Facilities.preview(s,"recovery_nest",Vector2i(8,0))
	expect(s.ok,"F permits real adjacent nest construction")
	var nest: Dictionary=s.buildings[-1]
	expect("hospital" in Facilities.Effects.synergy_ids(s,nest),"real F new nest links existing barracks")
	expect(Facilities.Effects.synergy_ids(s,nest,Vector2i(-999,-999),"",["barracks"]).is_empty(),"disabled barracks breaks hospital")
	var watch_cell: Vector2i=s.influence.watchtower[0]
	expect("watch_trap" in Facilities.Effects.synergy_ids(s,{},watch_cell,"sticky"),"watch trap effect inside inclusive influence")
	expect("watch_trap" not in Facilities.Effects.synergy_ids(s,{},Vector2i(21,15),"spikes"),"outside watch radius no trap effect")
	var decoy:=Facilities.building(s,"bait_treasure")
	var side: Vector2i=decoy.rect.position+Vector2i(-1,0)
	expect("decoy_spike" in Facilities.Effects.synergy_ids(s,{},side,"spikes"),"orthogonal decoy spike neighbor")
	expect("decoy_spike" not in Facilities.Effects.synergy_ids(s,{},decoy.rect.position-Vector2i.ONE,"spikes"),"diagonal trap excludes decoy effect")
	expect("decoy_spike" not in Facilities.Effects.synergy_ids(s,{},side,"sticky"),"decoy synergy is spike-only")

func check_facility_ui() -> void:
	for key in Facilities.Effects.catalog.text:
		for locale in ["ko","en","ja","zh_CN"]: expect(not Facilities.Effects.catalog.text[key].get(locale,"").is_empty(),"facility text localized "+key+locale)
	quiet_new_game(); GameState.day=7
	for locale in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(locale,false)
		for scale in UISettings.TEXT_SCALES:
			UISettings.set_text_scale(scale,false); game._set_screen("management",false); await settle()
			var view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
			view.set_physics_process(false)
			for kind in view.ICONS:
				var label: Label=game.ui_layer.find_child("FacilityCardEffect_"+kind,true,false)
				expect(label!=null and label.text==Facilities.Effects.card_text(view.placement,kind),"build card reads effect data "+kind+locale+str(scale))
				expect(label.get_minimum_size().y<=label.size.y+1 and label.position.y+label.size.y<=label.get_parent().size.y+1,"numeric card copy stays within card "+kind+locale+str(scale)+str([label.position,label.size,label.get_minimum_size(),label.get_theme_font_size("font_size")]))
			view.select_building("barracks"); view.show_info("menu_upgrade"); await settle()
			var scroll: ScrollContainer=view.info.find_child("FacilityEffectScroll",true,false)
			expect(scroll!=null and scroll.get_h_scroll_bar().max_value<=scroll.size.x+1,"upgrade effect copy wraps in scroll "+locale+str(scale))
			expect(scroll.is_visible_in_tree(),"upgrade numbers are actually visible "+locale+str(scale))
			view.clear_context(); view.build_kind="watchtower"; view.moving_id=""; view.valid_build_cells.clear()
			view.update_preview(view.screen_cell(Vector2(8.5,.5))); await settle()
			expect(view.facility_preview.visible and view.facility_preview.has_meta("facility_preview"),"actual placement preview displays route and defender feedback "+locale+str(scale))
			var model: Dictionary=view.facility_preview.get_meta("facility_preview",{})
			expect(model.has("affected") and model.has("distance") and model.has("synergies"),"preview has all three requested measurements")
			view.cancel_build()
	LanguageSettings.set_locale("ko",false); UISettings.set_text_scale(1,false)

func check_facility_save() -> void:
	quiet_new_game(); GameState.day=7; GameState.player_name="Stage4"; await settle()
	GameState.onboarding_complete=true; game._onboarding_set_stage("CAMPAIGN_DAY_7")
	var view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	view.placement=Facilities.preview(Facilities.initial(game,"F"),"recovery_nest",Vector2i(8,0))
	view.placement.day=7; view.placement=Facilities.upgrade(view.placement,"barracks")
	view.monster_ui.assignments={"mon_core_pudding":{"building":"barracks","slot":0},"mon_core_gob":{"building":view.placement.buildings[-1].id,"slot":0}}
	Facilities.Effects.claim_daily(view.placement,view.monster_ui.assignments,view.monster_ui.members)
	game.monster_roster.slime.personal_record["facility_bond_fraction"]=.25
	var expected:=Facilities.snapshot(view.placement)
	use_paths("user://stage4_save/"); game.campaign_save_enabled=true
	game._schedule_campaign_autosave("management")
	expect(game._flush_campaign_autosave(),"facility fields write canonical campaign "+game.campaign_save_error)
	game.campaign_save_enabled=false
	for version in range(1,7):
		var saved:=FileAccess.get_file_as_string("user://stage4_save/campaign_save_v%d.json"%version)
		expect(saved.contains('"facility_daily"') and saved.contains('"payment_recorded"') and saved.contains('"free_initial"'),"optional facility fields in format "+str(version))
	await release(); await spawn(); use_paths("user://stage4_save/")
	game._continue_campaign_save(); await settle()
	view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	expect(game.current_screen=="management" and view.placement.buildings.size()==expected.buildings.size(),"facility save continues with all buildings")
	if view==null: return
	var b:=Facilities.building(view.placement,"barracks")
	expect(b.level==2 and b.free_initial and Facilities.refund(b,view.placement).gold==45,"upgraded free provenance survives campaign reload")
	expect(Facilities.Effects.claim_daily(view.placement,view.monster_ui.assignments,view.monster_ui.members).is_empty(),"campaign reload cannot repeat daily rewards")
	expect(is_equal_approx(game.monster_roster.slime.personal_record.facility_bond_fraction,.25),"nest fractional difficulty carry survives campaign reload")
	var old:=expected.duplicate(true)
	old.erase("facility_daily")
	for row in old.buildings: row.erase("payment_recorded"); row.erase("free_initial")
	var legacy:=Facilities.restore(old,Facilities.initial(game,"F"))
	expect(legacy.ok and legacy.get("facility_daily",{}).is_empty(),"missing optional facility fields restore defaults")

func strip_new_fields(value) -> void:
	if value is Dictionary:
		for key in ["nickname","personal_record","selected_traits","difficulty_lowered_history","battle_experience","growth_activity_ids","growth_report_state","trait_return_to_result","growth_report","bond_care_state","bond_effects","facility_daily","payment_recorded","free_initial"]: value.erase(key)
		for child in value.values(): strip_new_fields(child)
	elif value is Array:
		for child in value: strip_new_fields(child)
