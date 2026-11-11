extends "res://tools/tests/V140Stage45ATest.gd"

func suite_name() -> String: return "V140_STAGE45B"
func expected_form_count() -> int:
	return 32

func native(unit: Node,id: String) -> bool:
	UISettings.set_skill_cutscene_policy("off",false)
	unit.skill_cooldowns.erase(id)
	var slot: int=battle.skill_slots_for(unit).find(id)
	expect(slot>=0,"native slot exists "+id)
	return battle.request_unit_skill(unit,slot)

func check_contract_forms() -> void:
	var species: Dictionary={}
	for id in DataRegistry.evolution_rules:
		var rule: Dictionary=DataRegistry.evolution_rule(id)
		if not rule.has("behavior_id"): continue
		expect(rule.behavior_status in ["implemented_0189a","implemented_0189b"],"no temporary form remains "+id)
		if not species.has(rule.monster_id): species[rule.monster_id]=[]
		species[rule.monster_id].append(rule.behavior_id)
	expect(species.size()==16,"all sixteen species registered")
	for id in species: expect(species[id].size()==2 and species[id][0]!=species[id][1],"two distinct selectable behavior branches "+id)
	check_mori()
	check_stone()
	check_drummer()
	check_lumi()
	check_mimi()

func check_mori() -> void:
	clear_kernel(); var unit:=form_actor("spore_healer_rescue_lantern"); var ally:=friend(); ally.hp=300
	GameState.mana=1000
	battle.promotions.contracts.movement(unit)
	expect(unit.get_meta("promotion_rescue_target",0)==ally.get_instance_id(),"rescue moves to wounded ally even in same room")
	unit.skill_cooldowns.clear(); var before: int=ally.hp
	expect(native(unit,"spore_mend") and ally.hp>before and unit.skill_cooldowns.spore_mend==6,"rescue uses real native healing and six second cooldown")
	prove_behavior(unit,"rescue_mend")
	clear_kernel(); unit=form_actor("spore_healer_shelter_cap"); ally=friend(); GameState.mana=1000
	expect(not native(unit,"cleansing_bloom") and GameState.mana==1000,"sanctuary rejects healthy room before payment")
	ally.apply_slow(3,.5)
	expect(native(unit,"cleansing_bloom") and ally.slow_timer==0 and unit.skill_cooldowns.cleansing_bloom==10,"sanctuary cleanses real slow with ten second cooldown")
	unit.position+=Vector2(60,0); battle.promotions.contracts.movement(unit)
	expect(not unit.path_points.is_empty(),"sanctuary returns home rather than chasing")
	prove_behavior(unit,"sanctuary_cleanse")

func check_stone() -> void:
	clear_kernel(); var unit:=form_actor("stone_sentinel_wall_colossus"); GameState.mana=1000
	var safe: Vector2i=Vector2i(-999,-999)
	for cell in battle.map.layout.road_cells:
		if battle.promotions.contracts.can_block(cell): safe=cell; break
	expect(safe!=Vector2i(-999,-999),"real map has an optional bypassable blocking cell")
	if safe!=Vector2i(-999,-999): unit.position=battle.map.world(safe); battle.homes[unit.get_instance_id()]=unit.position
	expect(native(unit,"rooted_guard") and battle.promotions.contracts.immobilized(unit),"colossus uses native eight second guard and movement lock")
	expect(battle.promotions.contracts.walls.size()==1,"colossus creates real bypassable road occupancy")
	var foe:=enemy("explorer",Vector2(210,0)); var hp: int=foe.hp
	expect(native(unit,"stone_pulse") and foe.hp<hp,"only guarded pulse reaches beyond original 180px")
	var from: Vector2=unit.position-Vector2(100,0); foe.position=unit.position+Vector2(20,0)
	battle.promotions.contracts.block_step(foe,from)
	expect(foe.position==from,"ordinary enemy movement respects expanded wall")
	foe.set_meta("flying",true); foe.position=unit.position+Vector2(20,0); battle.promotions.contracts.block_step(foe,from)
	expect(foe.position!=from,"flying enemies bypass temporary occupancy")
	battle.block_enemy_step(foe,from)
	expect(foe.position!=from,"flying bypass also reaches actual body interception rather than only the promotion helper")
	prove_behavior(unit,"colossus_guard")
	advance(8)
	expect(battle.promotions.contracts.walls.is_empty() and battle._combat_skill_float(unit.unit_id,"stone_pulse","radius",180)==180,"expiry removes wall and conditional pulse radius")
	clear_kernel(); unit=form_actor("stone_sentinel_rolling_boulder"); foe=enemy(); GameState.mana=1000
	var roads: Array=battle.map.layout.road_cells.keys()
	for a in roads:
		if battle.map.is_road(a+Vector2i.RIGHT) and battle.map.is_road(a+Vector2i.RIGHT*2):
			unit.position=battle.map.world(a); foe.position=battle.map.world(a+Vector2i.RIGHT*2); break
	battle.homes[unit.get_instance_id()]=unit.position
	var boss:=enemy("official_hero_leon"); boss.position=foe.position
	var boss_point: Vector2=boss.position; hp=foe.hp
	expect(native(unit,"stone_pulse") and not battle.promotions.contracts.rolls.is_empty(),"rolling form replaces stationary pulse with actual road transit")
	expect(not battle._perform_standard_attack(unit,foe).get("applied",false),"rolling suppresses actual basic attacks until landing")
	advance(10)
	var contacts: Array=battle.promotions.events.filter(func(e): return e.action=="boulder_contact" and e.target==foe.get_instance_id())
	expect(contacts.size()==1 and foe.hp<hp,"rolling contact and end pulse deal only one hit per target")
	expect(boss.position==boss_point and boss.hp<10000,"boss takes pulse damage without displacement")
	expect(not battle.promotions.contracts.immobilized(unit) and unit.position.distance_to(battle.home(unit))<=2*PromotionCombat.CELL+1,"roll releases attack lock and retains original home")
	prove_behavior(unit,"boulder_finished")

func check_drummer() -> void:
	clear_kernel(); var unit:=form_actor("war_drummer_marching_maestro"); var ally:=friend(); var foe:=enemy(); GameState.mana=1000
	var interval: float=ally.effective_attack_interval()
	expect(native(unit,"war_rhythm") and is_equal_approx(ally.effective_attack_interval(),interval/1.15),"maestro raises attack speed by fifteen percent without multiplicative stacking")
	advance(5.9); expect(not ally.has_meta("promotion_beat_until"),"fourth beat does not trigger early")
	var late:=friend("goblin"); ally.current_room="elsewhere"; ally.position+=Vector2(1000,0)
	advance(.1)
	expect(late.has_meta("promotion_beat_until") and not ally.has_meta("promotion_beat_until"),"fourth beat uses then-current living range roster")
	var first: Dictionary=battle._perform_standard_attack(late,foe)
	var second: Dictionary=battle._perform_standard_attack(late,foe)
	expect(int(first.get("requested_damage",0))==roundi(int(second.get("requested_damage",0))*1.25),"actual next basic attack receives bonus exactly once")
	advance(3)
	expect(battle.promotions.contracts.basic_damage(unit,foe,100)==100,"unused next attack bonus expires after two seconds")
	prove_behavior(unit,"maestro_fourth_beat")
	clear_kernel(); unit=form_actor("war_drummer_thunder_drum"); ally=friend(); foe=enemy(); var boss:=enemy("official_hero_leon")
	var point: Vector2=boss.position; var guard: int=ally.guard_bonus; GameState.mana=1000
	expect(native(unit,"war_rhythm") and ally.guard_bonus==guard,"thunder replaces rather than adds the ordinary ally guard")
	expect(foe.action_interrupt_timer>=.8 and boss.action_interrupt_timer<=.25 and boss.position==point,"thunder stops ordinary foes but caps boss interruption and never pushes bosses")
	expect(GameState.mana==986 and unit.skill_cooldowns.war_rhythm==11,"thunder preserves native mana and cooldown")
	prove_behavior(unit,"thunder_shock")
	clear_kernel(); unit=form_actor("war_drummer_thunder_drum"); foe=enemy(); GameState.mana=1000
	expect(battle.try_auto_monster_skill(unit) and unit.skill_cooldowns.get("war_rhythm",0)==11,"thunder auto-casts against a foe without requiring an ally guard recipient")
	clear_kernel(); unit=form_actor("war_drummer_marching_maestro"); ally=friend(); GameState.mana=1000
	expect(native(unit,"war_rhythm"),"large-step rhythm starts")
	advance(10)
	expect(battle.promotions.contracts.basic_damage(ally,unit,100)==100 and battle.promotions.contracts.rhythms.is_empty(),"large simulation step neither delays fourth-beat expiry nor repeats its trigger")

func check_lumi() -> void:
	clear_kernel(); var unit:=form_actor("moon_tracker_full_moon_sniper"); var ordinary:=enemy("explorer",Vector2(5,0)); var boss:=enemy("official_hero_leon",Vector2(50,0)); GameState.mana=1000
	expect(native(unit,"moon_mark") and boss.hp<10000 and ordinary.hp==10000,"sniper native initial hit selects boss over nearer ordinary enemy")
	expect(battle.promotions.boss_threat(boss)==unit,"marked boss keeps its own skill/phase path ahead of ordinary taunted engagement")
	expect(battle._combat_action_target(unit,game.enemy_units,unit.attack_range)==boss,"sniper actual basic evaluator keeps marked boss")
	var boosted: Dictionary=battle._perform_standard_attack(unit,boss)
	battle.promotions.contracts.sniper_marks.clear()
	var plain: Dictionary=battle._perform_standard_attack(unit,boss)
	expect(int(boosted.requested_damage)==roundi(int(plain.requested_damage)*1.3),"sniper thirty percent bonus reaches real basic attack only")
	unit.skill_cooldowns.clear(); expect(native(unit,"moon_mark"),"sniper can evaluate next mark at next cooldown")
	boss.position+=Vector2(500,0)
	expect(battle.promotions.contracts.sniper_target(unit)==null,"sniper mark ends on range exit")
	prove_behavior(unit,"sniper_mark")
	clear_kernel(); unit=form_actor("moon_tracker_constellation_guide"); var ally:=friend(); var victims: Array=[]
	for i in range(4): victims.append(enemy("explorer",Vector2(10+i*20,0)))
	GameState.mana=1000
	expect(native(unit,"moon_mark") and victims.filter(func(a): return a.hp<10000).size()==3,"constellation replaces single hit with three distinct lower damage contacts")
	expect(GameState.mana==982 and unit.skill_cooldowns.moon_mark==8,"constellation uses native paid commit with mana18 cooldown8")
	expect(victims.all(func(a): return not a.threat_forced),"constellation never adds self taunt")
	victims[3].position=ally.position+Vector2(1,0)
	var selected: Node=battle._combat_action_target(ally,game.enemy_units,ally.attack_range)
	expect(selected!=victims[3] and selected!=null,"allied actual basic evaluator prefers in-range star over closer unmarked foe")
	expect(is_equal_approx(battle.spec_effects.damage_multiplier(ally,victims[0]),1.1),"constellation increases ally damage by ten percent")
	game.monster_roster.moon_tracker.specialization_id="lumi_hunter"
	unit.set_meta("specialization",DataRegistry.specialization("lumi_hunter").duplicate(true))
	expect(is_equal_approx(battle.spec_effects.damage_multiplier(unit,victims[0]),1.15),"hunter fifteen and team ten percent marks use maximum rather than multiplying")
	advance(6)
	expect(battle.spec_effects.damage_multiplier(ally,victims[0])==1,"team mark expires without permanent cached stats")
	prove_behavior(unit,"constellation_marks")

func check_mimi() -> void:
	clear_kernel(); var unit:=form_actor("mimic_porter_golden_vault"); var foe:=enemy("explorer",Vector2(300,0)); GameState.mana=1000
	expect(native(unit,"false_treasure") and foe.threat_unit==unit and foe.threat_timer>=6,"golden vault lures real enemies beyond former 250px")
	expect(battle.enemy_engagement_target(foe)==unit,"expanded lure changes the real enemy movement target even beyond old 260px threat query")
	expect(foe.has_meta("spec_lured_until") and unit.damage_reduction==.2,"extended lure retains specialization ledger and self shield")
	unit.activate_shield(4,.4)
	expect(is_equal_approx(unit.damage_reduction,.4),"vault shield uses maximum instead of stacking")
	unit.skill_cooldowns.clear(); GameState.mana=1000
	expect(battle.try_auto_monster_skill(unit) and unit.skill_cooldowns.get("false_treasure",0)==10,"golden vault automatic decision uses its expanded 320px range")
	prove_behavior(unit,"golden_vault_lure")
	clear_kernel(); unit=form_actor("mimic_porter_surprise_box"); foe=enemy(); var boss:=enemy("official_hero_leon",Vector2(40,0)); GameState.mana=1000
	var fixed_foe:=enemy("explorer",Vector2(20,0)); fixed_foe.set_meta("fixed",true)
	expect(game._current_skill_mana_cost(DataRegistry.skill("false_treasure"),unit)==16,"native HUD mana quote reads adopted promotion cost")
	expect(native(unit,"false_treasure") and foe.has_meta("promotion_swallowed_by") and not boss.has_meta("promotion_swallowed_by") and not fixed_foe.has_meta("promotion_swallowed_by"),"surprise swallows only one frozen ordinary target and excludes boss and nearer fixed enemy")
	expect(GameState.mana==984 and unit.skill_cooldowns.false_treasure==14,"surprise charges mana16 cooldown14 once")
	foe.hp-=50; var hp: int=foe.hp; var point: Vector2=foe.position
	expect(foe.is_alive() and foe in game.enemy_units and not foe.is_targetable_by(unit),"swallowed enemy remains alive in victory roster but cannot be targeted")
	expect(foe.receive_damage(100)==0 and foe.receive_magic_damage(100)==0 and foe.heal(100)==0 and foe.hp==hp,"swallow blocks real physical magical periodic damage and healing")
	battle.update_enemy_path(foe); battle.try_attack(foe,game.monster_units); foe._physics_process(1)
	expect(foe.position==point and foe.path_points.is_empty(),"swallowed enemy cannot move or attack")
	var owner_hp: int=unit.hp
	battle._resolve_projectile_damage(foe.get_instance_id(),unit.get_instance_id(),point,foe.unit_id,foe.display_name,100,false,"basic")
	battle._resolve_projectile_damage(unit.get_instance_id(),foe.get_instance_id(),unit.position,unit.unit_id,unit.display_name,100,false,"basic")
	expect(unit.hp==owner_hp and foe.hp==hp,"queued projectiles cannot hit from or into isolation")
	boss.hp=0; fixed_foe.hp=0; var old_index: int=game.wave_manager.next_index
	game.wave_manager.next_index=game.wave_manager.schedule.size()
	battle.check_combat_end()
	expect(battle.running,"isolated last living enemy prevents premature victory")
	game.wave_manager.next_index=old_index; boss.hp=10000; fixed_foe.hp=10000
	prove_behavior(unit,"surprise_swallowed")
	unit.hp=0; battle.on_unit_downed(unit)
	expect(not foe.has_meta("promotion_swallowed_by") and foe.visible and battle.map.is_walkable(foe.position) and battle.promotions.contracts.swallows.is_empty(),"Mimi death expels once onto safe visible road with enemy count intact")
	unit.hp=1000; foe.position=unit.position+Vector2(30,0); GameState.mana=1000
	expect(native(unit,"false_treasure"),"surprise can start fresh isolation at next cooldown")
	advance(2.5)
	expect(not foe.has_meta("promotion_swallowed_by"),"ordinary expiry also expels after two point five seconds")
	clear_kernel(); unit=form_actor("mimic_porter_surprise_box"); foe=enemy(); var other:=enemy("thief",Vector2(50,0)); GameState.mana=1000
	game.selected_unit=unit
	var intent: Dictionary=battle._prepare_selected_skill(battle.skill_slots_for(unit).find("false_treasure"))
	foe.position+=Vector2(500,0)
	expect(battle._commit_and_notify_skill(intent) and not other.has_meta("promotion_swallowed_by"),"missed frozen swallow never retries against a different lured enemy")
