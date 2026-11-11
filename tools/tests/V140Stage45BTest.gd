extends "res://tools/tests/V140Stage45ATest.gd"

func suite_name() -> String: return "V140_STAGE45B"
func expected_form_count() -> int:
	return 22+DataRegistry.evolution_rules.values().filter(func(r): return r.get("behavior_status","")=="implemented_0189b").size()

func native(unit: Node,id: String) -> bool:
	UISettings.set_skill_cutscene_policy("off",false)
	unit.skill_cooldowns.erase(id)
	var slot: int=battle.skill_slots_for(unit).find(id)
	expect(slot>=0,"native slot exists "+id)
	return battle.request_unit_skill(unit,slot)

func check_contract_forms() -> void:
	check_mori()
	check_stone()
	check_drummer()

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
