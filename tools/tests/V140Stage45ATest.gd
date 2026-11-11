extends "res://tools/tests/V140Stage4Test.gd"
const PromotionCombat=preload("res://scripts/combat/V140PromotionCombat.gd")
const PromotionRules=preload("res://scripts/systems/monsters/PromotionRules.gd")
var view: Node
var battle: RefCounted
var old_controller: RefCounted
var proof: Dictionary={}
var observed: Dictionary={}

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false)
	if "--save-only" in OS.get_cmdline_user_args():
		await check_promotion_reload(); await release()
		print("V140_STAGE45A_SAVE checks=",checks," failures=",failures)
		get_tree().quit(0 if failures.is_empty() else 1); return
	check_catalog()
	if "--kernel-only" not in OS.get_cmdline_user_args(): await check_promotions()
	await begin_kernel()
	check_rolo(); check_rat(); check_map(); check_frog(); check_snail(); check_shadow(); check_bridge(); check_candle(); check_doll(); check_mole(); check_armor()
	check_contract_forms()
	proof["forms"]=observed
	expect(observed.size()==expected_form_count(),"every implemented form produces distinct real state")
	game.combat_scene=old_controller
	if "--kernel-only" in OS.get_cmdline_user_args():
		await release()
		write_json("res://tmp/v140_stage1/"+suite_name().to_lower().trim_prefix("v140_")+"_kernel.json",{"checks":checks,"failures":failures,"forms":observed})
		print(suite_name()+"_KERNEL checks=",checks," failures=",failures)
		get_tree().quit(0 if failures.is_empty() else 1); return
	await release(); await spawn()
	await check_promotion_reload()
	await release(); await spawn()
	await check_save_compatibility()
	await release()
	proof["checks"]=checks; proof["failures"]=failures
	write_json("res://tmp/v140_stage1/"+suite_name().to_lower().trim_prefix("v140_")+"_checks.json",proof)
	print(suite_name()+" checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func suite_name() -> String: return "V140_STAGE45A"
func expected_form_count() -> int: return 22
func check_contract_forms() -> void: pass

func own(species: String, form: String = "") -> void:
	if not game.monster_roster.has(species): game.monster_roster[species]={"level":5,"exp":0,"bond":0,"room":"barracks","defense_enabled":true,"personal_record":{"joined_day":1}}
	game.monster_roster[species].promotion_id=form
	game.monster_roster[species].level=5; game.monster_roster[species].bond=0
	game.monster_roster[species].selected_traits=[]; game.monster_roster[species].specialization_id=""

func check_catalog() -> void:
	var count:=0
	for form in DataRegistry.evolution_rules:
		var rule: Dictionary=DataRegistry.evolution_rule(form)
		if not rule.has("behavior_id"): continue
		count+=1
		for locale in ["ko","en","zh_CN"]:
			LanguageSettings.set_locale(locale,false)
			expect(LanguageSettings.ui_text(rule.display_name)==str(rule.get("display_name_"+locale,rule.display_name)),"translated form "+form+locale)
		expect(rule.behavior_status in ["implemented_0189a","implemented_0189b","pending_0189b"],"explicit implementation status "+form)
		var profile: Dictionary=preload("res://scripts/units/UnitVisualProfiles.gd").for_unit(rule.monster_id,rule.combat_sprite)
		expect(not profile.is_empty() and profile.id==form,"species resolves exact promotion profile "+form)
		for direction in ["SE","NE"]:
			var frames: SpriteFrames=preload("res://scripts/units/Unit.gd").warm_animation_frames(profile.directions[direction].sheet)
			expect(frames.get_frame_count("idle_down")==4 and frames.get_frame_count("move_down")==6 and frames.get_frame_count("down")==4,"actual animation frames including monster down alias "+form+direction)
		own(rule.monster_id,form)
		var instance_id: String=""
		for candidate in DataRegistry.monster_instances:
			if DataRegistry.monster_instances[candidate].species_id==rule.monster_id: instance_id=candidate; break
		var character: String=str(DataRegistry.monster_instances.get(instance_id,{}).get("character_id",""))
		expect(character!="" and game._onboarding_speaker_portrait_path(character)==rule.portrait,"new promoted dialogue portrait path "+form)
		var frame:=Control.new(); game.ui_layer.add_child(frame)
		# A real dialogue entry clears this cache in _prepare_resources.
		game.story_presenter.portrait_paths.clear()
		game.story_presenter.participant_emotions[character]="victory"
		game.story_presenter._standing(frame,character,0,true,false)
		var portrait: TextureRect=frame.get_node_or_null("DialogueStandingLeft")
		expect(portrait!=null and portrait.texture!=null and portrait.get_meta("portrait_path","")==rule.portrait_variants.victory and portrait.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"new promoted reply fits full portrait "+form)
		frame.free()
		expect(preload("res://scripts/units/UnitVisualProfiles.gd").for_unit("slime",rule.combat_sprite).is_empty(),"unrelated species cannot borrow form "+form)
	expect(count==32,"thirty two registered forms")
	for pair in [[11,0],[12,2],[15,2],[16,4],[19,4],[20,6],[23,6],[24,0],[29,0],[30,0]]:
		GameState.day=pair[0]
		expect(game._promotion_limit_for_current_day()==pair[1],"team limit boundary "+str(pair))
	own("hollow_armor"); game.monster_roster.hollow_armor.personal_record={"joined_day":27}
	expect(game._promotion_unlock_day("hollow_armor",DataRegistry.evolution_rule("hollow_armor_throne_paladin"))==31,"actual late recruit day overrides nominal unlock")
	LanguageSettings.set_locale("ko",false)

func check_promotions() -> void:
	# Parent exercises the real choice, payment, portrait crossfade and skip.
	await super.check_promotions()
	proof["presentation_forms"]=presentation_proof.promotion_forms

func begin_kernel() -> void:
	quiet_new_game(); GameState.day=12; game._set_screen("management",false); await settle()
	old_controller=game.combat_scene
	view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	view.set_physics_process(false)
	view.monster_ui.set_mode("place"); view.monster_ui.auto_place()
	view.battle=load("res://scripts/game/ApprovedBattleController.gd").new(); view.battle.begin(view)
	battle=view.battle; battle.set_combat_feel_enabled(false)
	game.combat_paused=false
	for unit in game.monster_units: unit.set_physics_process(false)

func clear_kernel() -> void:
	for unit in game.monster_units+game.enemy_units:
		if is_instance_valid(unit): unit.free()
	game.monster_units.clear(); game.enemy_units.clear()
	for pair in battle.promotions.portals.duplicate(): battle.promotions.close_portal(pair)
	battle.promotions=PromotionCombat.new(); battle.promotions.setup(battle)
	battle.homes.clear(); battle.skill_events.clear()
	for trap in battle.temporary_traps:
		if is_instance_valid(trap.sprite): trap.sprite.queue_free()
	battle.temporary_traps.clear(); battle.rebuild_trap_tags()
	game.current_screen="combat"; game.combat_paused=false; GameState.mana=10000
	game.battle_contribution_stats={}

func anchor() -> Vector2:
	return battle.map.world(view.placement.defense_points.barracks[0])

func form_actor(form: String) -> Node:
	var rule: Dictionary=DataRegistry.evolution_rule(form)
	own(rule.monster_id,form)
	var stats: Dictionary=game._monster_combat_stats(rule.monster_id)
	stats.max_hp=1000; stats.atk=40; stats.def=0
	var unit: Node=battle.make_unit(rule.monster_id,stats,"monster","barracks")
	game.monster_units.append(unit); unit.set_physics_process(false); unit.position=anchor(); battle.homes[unit.get_instance_id()]=unit.position
	unit.new_skill_clock=0
	return unit

func friend(species: String = "slime") -> Node:
	own(species)
	var stats: Dictionary=game._monster_combat_stats(species); stats.max_hp=1000; stats.def=0
	var unit: Node=battle.make_unit(species,stats,"monster","barracks")
	game.monster_units.append(unit); unit.set_physics_process(false); unit.position=anchor()+Vector2(0,35); battle.homes[unit.get_instance_id()]=unit.position
	return unit

func enemy(id: String = "explorer", offset: Vector2 = Vector2(30,0)) -> Node:
	var stats: Dictionary=DataRegistry.enemy(id).duplicate(true)
	if stats.is_empty(): stats=DataRegistry.enemy("explorer").duplicate(true)
	stats.max_hp=10000; stats.atk=40; stats.def=0
	var unit: Node=battle.make_unit(id,stats,"enemy","entrance")
	game.enemy_units.append(unit); unit.set_physics_process(false); unit.position=anchor()+offset; unit.goal_room="throne"
	return unit

func cast(unit: Node, skill: String) -> bool:
	unit.skill_cooldowns.erase(skill)
	return battle.monster_skills.cast(unit,skill,false)

func advance(seconds: float) -> void:
	# Same order as the current approved battle; physics is frozen for exact assertions.
	battle.monster_skills.tick(seconds); battle.promotions.tick(seconds)

func prove_behavior(unit: Node, action: String) -> void:
	var rows: Array=battle.promotions.events.filter(func(e): return e.unit==unit.unit_id and e.action==action)
	expect(not rows.is_empty(),"observable behavior "+battle.promotions.branch(unit)+":"+action)
	if not rows.is_empty(): observed[str(game.monster_roster[unit.unit_id].promotion_id)]=rows[-1]

func check_rolo() -> void:
	clear_kernel(); var unit:=form_actor("kobold_scout_expedition_captain")
	own("goblin"); game.monster_roster.goblin.exp=0
	var result: Dictionary=game._promotion_expedition_growth(["kobold_scout","goblin"],"captain_proof")
	expect(result.get("goblin",0)==9,"captain grants fifteen percent of sixty expedition EXP to listed survivor")
	expect(game._promotion_expedition_growth(["kobold_scout","goblin"],"captain_proof").is_empty(),"captain settlement cannot duplicate companion EXP")
	var reward: Dictionary=game._raid_reward_with_bonus({"recommended_captain":"kobold_scout","reward":{"gold":100}})
	expect(reward.gold==112,"captain increases base gold twelve percent")
	observed.kobold_scout_expedition_captain={"action":"expedition_settlement","gold":reward.gold,"companion_exp":result}
	clear_kernel(); unit=form_actor("kobold_scout_thousand_tracks")
	var victims: Array=[]
	for i in range(5): victims.append(enemy("explorer",Vector2(25+i*5,0)))
	var boss:=enemy("official_hero_leon",Vector2(60,0))
	battle.promotions.after_native_cast(unit,"false_footprints")
	expect(victims.all(func(u): return u.has_meta("promotion_false_point")) and not boss.has_meta("promotion_false_point"),"five ordinary targets receive paths; boss keeps forced behavior")
	var destinations: Array=[]
	for victim in victims:
		if victim.has_meta("promotion_false_point") and victim.get_meta("promotion_false_point") not in destinations: destinations.append(victim.get_meta("promotion_false_point"))
	expect(destinations.size()==3,"three actually different legal path points")
	victims[0].new_skill_clock=3
	expect(not battle.promotions.false_path(victims[0]) and victims[0].goal_room=="throne","false path expiry preserves original objective")
	prove_behavior(unit,"false_path")

func check_rat() -> void:
	clear_kernel(); var unit:=form_actor("rat_union_cheese_knights"); var thief:=enemy("thief")
	thief.set_meta("stolen_gold",100); game.treasure_gold_stolen_this_battle=100
	expect(cast(unit,"swarm") and thief.root_timer==1.5 and thief.get_meta("stolen_gold")==50,"three completed hits bind living thief and seize half carried gold")
	battle.monster_skills.on_downed(thief)
	expect(thief.get_meta("stolen_gold")==0,"later recovery consumes only remaining ledger")
	prove_behavior(unit,"living_thief_seizure")
	clear_kernel(); unit=form_actor("rat_union_grand_union")
	var a:=enemy(); var b:=enemy("explorer",Vector2(50,0)); var far:=enemy("explorer",Vector2(400,0))
	a.def=20; b.def=20
	var per_contact:=roundi(battle.monster_skills.damage_amount(unit,a,1)*.6)
	expect(cast(unit,"swarm") and a.hp<10000 and b.hp<10000 and far.hp==10000,"grand union hits clustered enemies once per cast outside untouched")
	expect(a.hp==10000-per_contact*3,"grand union preserves three defended contacts at sixty percent")
	expect(a.slow_factor==.75 and unit.skill_cooldowns.swarm==11,"grand union slow and distinct cooldown")
	prove_behavior(unit,"swarm_area")

func check_map() -> void:
	clear_kernel(); var unit:=form_actor("crumpled_map_labyrinth_blueprint")
	var a:=enemy("thief"); var b:=enemy("engineer",Vector2(35,0)); var c:=enemy("shieldbearer",Vector2(40,0)); var boss:=enemy("official_hero_leon")
	expect(cast(unit,"wrong_way") and a.has_meta("v130r_original_goal") and b.has_meta("v130r_original_goal") and not c.has_meta("v130r_original_goal") and not boss.has_meta("v130r_original_goal"),"blueprint extends to two ordinary nonexplorers and excludes boss")
	prove_behavior(unit,"expanded_wrong_way")
	clear_kernel(); unit=form_actor("crumpled_map_paper_crane_flight")
	var ally:=friend(); var foe:=enemy()
	for cell in battle.map.layout.road_cells:
		var point: Vector2=battle.map.world(cell)
		var path: Array=battle.map.path_to_point(point,anchor()); path.push_front(point)
		if point.distance_to(anchor())>40 and path.size()>1 and battle.promotions.path_length(path)<=2*PromotionCombat.CELL:
			ally.position=point; unit.position=point+Vector2(10,0); foe.position=anchor()+Vector2(10,0); break
	var ok:=cast(unit,"map_spread")
	expect(ok,"crane finds a legal nearby landing and ally without HP ranking")
	if ok:
		var before: Vector2=ally.position
		var hp: int=ally.hp; ally.receive_damage(10)
		expect(ally.hp<hp,"carried ally remains damageable")
		advance(.8)
		expect(ally.position!=before and not ally.has_meta("promotion_in_transit"),"crane actually arrives after eight tenths")
		prove_behavior(unit,"crane_flight_arrived")
	clear_kernel(); unit=form_actor("crumpled_map_paper_crane_flight")
	expect(cast(unit,"map_spread") and battle.promotions.events[-1].action=="crane_fallback_move","crane impossible transport retains ordinary movement buff")

func check_frog() -> void:
	clear_kernel(); var unit:=form_actor("river_frog_pond_king"); var victim:=enemy()
	var c: Vector2i=battle.map.cell(victim.position)
	if not battle.map.cell_tags.has(c): battle.map.cell_tags[c]={"water_adjacent":true,"bridge":false}
	else: battle.map.cell_tags[c].water_adjacent=true
	expect(cast(unit,"tongue_snag") and victim.root_timer==2.5,"pond king applies stronger waterside root")
	prove_behavior(unit,"waterside_bind")
	game.enemy_units.erase(victim); victim.free(); var boss:=enemy("official_hero_leon")
	expect(cast(unit,"tongue_snag") and boss.root_timer==0 and boss.slow_timer==1 and boss.slow_factor==.8,"boss root immunity uses only one second mild slow")
	clear_kernel(); unit=form_actor("river_frog_monsoon_singer"); victim=enemy()
	var permanent: bool=bool(victim.get_cell_tags().get("water_adjacent",false))
	expect(cast(unit,"puddle_song") and battle.promotions.water_references(unit.position)==1,"monsoon creates temporary terrain")
	expect(cast(unit,"puddle_song") and battle.promotions.water_references(unit.position)==2,"overlapping water tracks separate references")
	advance(2); battle.promotions.water_zones[0].remaining=0; advance(.1)
	expect(battle.promotions.water_references(unit.position)==1,"one expiry keeps other water source")
	advance(3)
	expect(battle.promotions.water_references(unit.position)==0 and bool(victim.get_cell_tags().get("water_adjacent",false))==permanent,"all expiry restores original terrain exactly")
	prove_behavior(unit,"temporary_waterside")

func check_snail() -> void:
	clear_kernel(); var unit:=form_actor("glue_snail_castle_snail"); unit.hp=300; unit.facing=Vector2.RIGHT
	var ally:=friend(); ally.position=unit.position-Vector2(30,0)
	expect(cast(unit,"shell_retreat") and battle.promotions.incoming(ally,100)==80,"rear ally receives twenty percent reduction")
	ally.position=unit.position+Vector2(30,0)
	expect(battle.promotions.incoming(ally,100)==100,"front movement ends rear protection immediately")
	ally.position=unit.position-Vector2(30,0)
	expect(battle.promotions.incoming(ally,100)==100,"returning behind cannot revive broken shell link")
	prove_behavior(unit,"rear_shell_guard")
	clear_kernel(); unit=form_actor("glue_snail_rainbow_trail")
	expect(cast(unit,"slime_trail"),"rainbow arms travelled cells")
	var cells: Array=battle.map.layout.road_cells.keys()
	for i in range(mini(7,cells.size())):
		unit.position=battle.map.world(cells[i]); advance(.1)
	var own: Array=battle.temporary_traps.filter(func(t): return str(t.source_id).begins_with("promotion_rainbow:"))
	expect(own.size()==4,"travelled trail caps four live cells even after seven moves")
	var before: int=own.size(); advance(.2)
	expect(battle.temporary_traps.size()==before,"standing still creates no new nodes")
	prove_behavior(unit,"travelled_puddle")

func check_shadow() -> void:
	clear_kernel(); var unit:=form_actor("under_bed_shadow_nightmare_captain"); unit.hidden_until=10; unit.set_meta("promotion_stealth_since",0.0); unit.new_skill_clock=3
	var victim:=enemy(); var boss:=enemy("official_hero_leon")
	unit.break_stealth()
	expect(victim.has_meta("v130r_original_goal") and not boss.has_meta("v130r_original_goal") and unit.skill_cooldowns.peekaboo==11,"reveal fear needs no hit and respects boss exclusion")
	var count: int=battle.promotions.events.size(); unit.break_stealth()
	expect(battle.promotions.events.size()==count,"one fear event per stealth release")
	prove_behavior(unit,"reveal_fear")
	clear_kernel(); unit=form_actor("under_bed_shadow_shadow_assassin"); unit.hidden_until=10; unit.set_meta("promotion_stealth_since",0.0); unit.new_skill_clock=4
	var ordinary_foe:=enemy(); var medic:=enemy("royal_field_medic",Vector2(35,0))
	unit.new_skill_clock=3
	battle.try_attack(unit,game.enemy_units)
	expect(medic.hp==10000 and ordinary_foe.hp==10000 and not battle.monster_skills.cast(unit,"peekaboo",true),"automatic assassin waits for continuous four second charge")
	unit.new_skill_clock=4
	expect(battle.local_target(unit)==medic,"charged assassin prefers healer within home tether")
	expect(cast(unit,"peekaboo") and medic.hp<10000 and ordinary_foe.hp==10000 and not medic.has_meta("v130r_original_goal"),"charged ambush single hit has no fear")
	prove_behavior(unit,"charged_ambush")
	clear_kernel(); unit=form_actor("under_bed_shadow_nightmare_captain"); unit.hidden_until=10; unit.set_meta("promotion_stealth_since",0.0); unit.new_skill_clock=3
	unit.break_stealth(); expect(unit.skill_ready("peekaboo"),"empty room holds nightmare fear cooldown")

func check_bridge() -> void:
	clear_kernel(); var unit:=form_actor("bridge_troll_queue_plank")
	var a:=enemy(); var b:=enemy("explorer",Vector2(50,0))
	expect(cast(unit,"no_passage") and unit.skill_cooldowns.no_passage==8 and a.threat_unit==unit and b.threat_unit==unit,"gate taunts cluster with eight second cooldown")
	prove_behavior(unit,"gate_taunt")
	clear_kernel(); unit=form_actor("bridge_troll_shelter_plank"); var ally:=friend(); ally.hp=300; ally.position=unit.position+Vector2(80,0); enemy()
	battle.promotions.movement(unit)
	expect(unit.get_meta("promotion_escort",0)==ally.get_instance_id(),"escort selects wounded ally even in same room")
	expect(cast(unit,"no_passage") and unit.skill_cooldowns.no_passage==9,"escort retains own nine second taunt")
	prove_behavior(unit,"escort_taunt")

func check_candle() -> void:
	clear_kernel(); var unit:=form_actor("candle_wisp_chandelier")
	var a:=enemy(); var b:=enemy("explorer",Vector2(50,0))
	expect(cast(unit,"wax_drip") and a.hp<10000 and b.hp<10000 and unit.skill_cooldowns.wax_drip==10,"chandelier splashes two distinct actual enemies")
	advance(.1)
	expect(b.get_meta("revealed_until",0)>b.new_skill_clock,"splash leaves an active reveal zone")
	prove_behavior(unit,"wax_splash_reveal")
	clear_kernel(); unit=form_actor("candle_wisp_blue_soulflame"); var holy_foe:=enemy("official_paladin_selen")
	expect(cast(unit,"wax_drip"),"soulflame starts single burn")
	holy_foe.patch_plate_barrier=100; holy_foe.patch_plate_barrier_timer=10
	for i in range(4): advance(1)
	var ticks: Array=battle.promotions.events.filter(func(e): return e.action=="soulflame_tick")
	expect(ticks.size()==4 and ticks.any(func(e): return e.shield_eroded>0),"exactly four one second burn ticks erode actual holy shield")
	expect(battle.promotions.burns.is_empty(),"burn removed after four ticks")
	prove_behavior(unit,"soulflame_tick")
	clear_kernel(); unit=form_actor("candle_wisp_blue_soulflame"); var second:=form_actor("candle_wisp_blue_soulflame"); var victim:=enemy()
	expect(cast(unit,"wax_drip") and cast(second,"wax_drip"),"two equal flames can be applied")
	var hp: int=victim.hp; var damage: int=battle.promotions.burns[0].damage
	advance(1)
	expect(hp-victim.hp==damage,"equal burn sources produce one strongest tick")
	advance(3)
	expect(victim.get_meta("promotion_burn_dps",-1)==0,"expired flame clears historical maximum")

func check_doll() -> void:
	clear_kernel(); var unit:=form_actor("curse_doll_curse_seamstress")
	var primary:=enemy("official_hero_leon"); var a:=enemy("explorer",Vector2(50,0)); var b:=enemy("thief",Vector2(60,0))
	expect(cast(unit,"stitch_curse"),"seamstress curses boss primary")
	battle.promotions.apply_curse(a,8,.8,1.3); advance(1)
	expect(a.get_meta("curse_attack_multiplier")==.8 and a.get_meta("curse_damage_multiplier")==1.3,"half curse never weakens existing stronger curse")
	expect(is_equal_approx(float(b.get_meta("curse_attack_multiplier")),.925) and is_equal_approx(float(b.get_meta("curse_damage_multiplier")),1.1),"half curse actually spreads after delay")
	prove_behavior(unit,"curse_spread")
	clear_kernel(); unit=form_actor("curse_doll_plush_guardian")
	var a1:=friend(); var a2:=friend("goblin"); var a3:=friend("imp")
	expect(cast(unit,"proxy_pain") and battle.promotions.proxy_groups[0].allies.size()==3,"plush protects three allies")
	var before: int=unit.hp
	unit.apply_duo_damage_redirect(a2,5,.5)
	a1.receive_damage(100)
	expect(int(unit.get_meta("promotion_redirect_loss",0))==before-unit.hp and a2.hp==1000,"redirect loss measured after mitigation without chaining")
	unit.hp=800; var loss:=int(unit.get_meta("promotion_redirect_loss",0)); advance(5)
	expect(unit.hp==800+roundi(loss*.25),"stitch heals only quarter actual redirected HP loss")
	expect(a1.duo_redirect_timer==0,"links end once at duration")
	prove_behavior(unit,"plush_stitched")
	unit.duo_redirect_timer=0; unit.hp=155; a1.hp=1000; a2.hp=1000; a3.hp=1000
	expect(cast(unit,"proxy_pain"),"plush can activate just above cutoff")
	a1.receive_damage(100)
	expect(battle.promotions.proxy_groups.is_empty() and a2.duo_redirect_timer==0 and a3.duo_redirect_timer==0,"cutoff ends all links immediately before another heal")

func landing(unit: Node, foe: Node) -> Dictionary:
	for points in view.placement.defense_points.values():
		for cell in points:
			foe.position=battle.map.world(cell)+Vector2(10,0)
			var destination: Dictionary=battle.monster_skills.hop_destination(unit)
			if not destination.is_empty(): return destination
	return {}

func check_mole() -> void:
	clear_kernel(); var unit:=form_actor("mole_digger_drill_foreman"); var engineer:=enemy("engineer")
	var destination:=landing(unit,engineer)
	expect(not destination.is_empty(),"real legal hop destination exists")
	if destination.is_empty(): return
	engineer.position=destination.point+Vector2(10,0)
	var boss:=enemy("official_hero_leon"); boss.position=engineer.position
	expect(cast(unit,"tunnel_hop") and engineer.action_interrupt_timer>=2.5 and boss.action_interrupt_timer<=.25,"drill landing uses engineer interrupt and capped boss stop")
	prove_behavior(unit,"drill_landing")
	clear_kernel(); unit=form_actor("mole_digger_tunnel_railway"); var foe:=enemy(); destination=landing(unit,foe)
	expect(cast(unit,"tunnel_hop") and battle.promotions.portals.size()==1,"railway opens one legal pair")
	if battle.promotions.portals.is_empty(): return
	var pair: Dictionary=battle.promotions.portals[0]
	var ally:=friend(); ally.position=pair.a.point; battle.homes[ally.get_instance_id()]=ally.position
	expect(battle.promotions.click_portal(pair.a.point,ally),"selected ally chooses entrance")
	expect(not battle.promotions.click_portal(pair.a.point,ally),"one passenger at a time")
	advance(1)
	expect(ally.position.distance_to(pair.b.point)<=PromotionCombat.CELL+1 and ally.position.distance_to(unit.position)>=PromotionCombat.CELL*.45 and not ally.has_meta("promotion_in_transit"),"railway reaches free exit next to occupied Papa after one second")
	expect(not battle.promotions.click_portal(pair.b.point,ally),"individual four second reuse enforced")
	prove_behavior(unit,"railway_arrived")
	var queued:=friend("goblin"); queued.position=pair.a.point
	var passenger:=friend("imp"); passenger.position=pair.a.point
	expect(battle.promotions.click_portal(pair.a.point,passenger) and battle.promotions.click_portal(pair.a.point,queued),"one active transit and one explicit waiting passenger")
	passenger.hp=0; advance(.1)
	expect(not pair.busy,"dead passenger releases tunnel occupancy")
	unit.hp=0; advance(.1)
	expect(battle.promotions.portals.is_empty() and not queued.has_meta("promotion_railway_waiting") and queued.position==pair.a.point,"owner death removes entrances and cancels waiting queue at origin")

func check_armor() -> void:
	clear_kernel(); var unit:=form_actor("hollow_armor_throne_paladin"); var foe:=enemy(); var boss:=enemy("official_hero_leon")
	unit.hp=250
	expect(cast(unit,"reassemble") and foe.threat_unit==unit and not boss.threat_forced,"first paladin reassembly taunts ordinary foes only")
	advance(3); unit.hp=250
	expect(not cast(unit,"reassemble"),"second charge cannot trigger before twelve seconds")
	advance(9); unit.hp=250
	expect(cast(unit,"reassemble"),"second charge after twelve seconds")
	advance(12); unit.hp=250
	expect(not cast(unit,"reassemble") and unit.get_meta("promotion_reassemble_count")==2,"third reassembly forbidden")
	prove_behavior(unit,"paladin_reassemble")
	clear_kernel(); unit=form_actor("hollow_armor_ghost_swordmaster"); foe=enemy(); var bystander:=friend()
	expect(cast(unit,"hero_pose") and battle.local_target(unit)==foe and battle.enemy_engagement_target(foe)==unit,"duel pair locks both ordinary targets")
	var distraction:=enemy("thief",Vector2(5,0))
	expect(battle._combat_action_target(unit,game.enemy_units,unit.attack_range)==foe,"actual attack evaluator keeps duelist despite closer distraction")
	var hp: int=foe.hp; battle.monster_skills.deal(bystander,foe,1)
	expect(foe.hp<hp,"other allies still damage duel enemy")
	foe.position+=Vector2(500,0); advance(.1)
	expect(battle.promotions.duels.is_empty(),"range exit ends duel")
	foe.position=unit.position+Vector2(30,0); boss=enemy("official_hero_leon",Vector2(40,0))
	boss.set_meta("forced_phase",2)
	expect(cast(unit,"hero_pose") and battle.local_target(unit)==boss and not boss.threat_forced and boss.get_meta("forced_phase")==2,"boss duel is priority threat only and preserves phase")
	prove_behavior(unit,"duel_started")

func check_promotion_reload() -> void:
	for choice in [0,1]: await check_promotion_reload_group(choice)

func check_promotion_reload_group(choice: int) -> void:
	quiet_new_game(); GameState.day=30; GameState.player_name="Promotion"; GameState.onboarding_complete=true
	game._onboarding_set_stage("CAMPAIGN_DAY_30"); game.campaign_chapter_two_started=true
	game.castle_art_stage="stage_04_citadel"; game.castle_evolution_history.assign(["stage_01_cave","stage_02_castle","stage_03_keep","stage_04_citadel"])
	game.campaign_stage_two_unlock_ready=true; game.campaign_chapter_three_clear=true; game.campaign_final_upgrade_ready=true; game.campaign_final_preparation_confirmed=true
	game._sync_castle_stage_content()
	game.runtime_plot_layout={}; game._setup_dungeon_graph()
	game.plot_unlock_history=preload("res://scripts/map_builder/PlotSaveState.gd").history(3,30,"migration")
	var species_seen: Dictionary={}
	for form in DataRegistry.evolution_rules:
		var rule: Dictionary=DataRegistry.evolution_rule(form)
		if not rule.has("behavior_id"): continue
		var index:=int(species_seen.get(rule.monster_id,0)); species_seen[rule.monster_id]=index+1
		if index!=choice: continue
		own(rule.monster_id,form)
		game.monster_roster[rule.monster_id].personal_record.promotion_day=30
	var expected: Dictionary=game.monster_roster.duplicate(true)
	var folder: String="user://promotion_save_%d/"%choice
	use_paths(folder); game.campaign_save_enabled=true
	game._set_screen("management",false); game._schedule_campaign_autosave("management")
	expect(game._flush_campaign_autosave(),"promotion roster writes canonical campaign "+game.campaign_save_error)
	game.campaign_save_enabled=false
	for version in range(1,7):
		var payload:=FileAccess.get_file_as_string(folder+"campaign_save_v%d.json"%version)
		expect(payload.contains('"promotion_id"') and not payload.contains('"promotion_false_point"') and not payload.contains('"promotion_in_transit"'),"format saves form IDs and no transient combat state "+str(version))
	await release(); await spawn(); use_paths(folder)
	game._continue_campaign_save(); await settle()
	for species in expected:
		if str(expected[species].get("promotion_id",""))=="": continue
		expect(str(game.monster_roster.get(species,{}).get("promotion_id",""))==str(expected[species].promotion_id),"save reload preserves form "+species)
