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
