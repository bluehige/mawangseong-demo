extends RefCounted
## Stage 4: Demon powers consuming GameState.mana during approved combat.

const DATA_PATH := "res://data/demon_powers.json"
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")

var battle
var rules: Dictionary = {}
var cooldowns: Dictionary = {}
var rally_left := 0.0
var aegis_left := 0.0
var ally_shields: Dictionary = {}
var veil_zones: Array[Dictionary] = []
var casts: Array[Dictionary] = []
var total_mana_spent := 0
var bonus_mana := 0


func setup(controller) -> void:
	if rules.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if parsed is Dictionary:
			rules = parsed
	clear()
	battle = controller


func clear() -> void:
	cooldowns.clear()
	rally_left = 0.0
	aegis_left = 0.0
	ally_shields.clear()
	veil_zones.clear()
	casts.clear()
	total_mana_spent = 0
	bonus_mana = 0
	battle = null


func order() -> Array:
	return rules.get("order", ["dark_shockwave", "demon_rally", "binding_veil", "throne_aegis"])


func definition(id: String) -> Dictionary:
	return rules.get("powers", {}).get(id, {})


func localized_text(entry: Dictionary) -> String:
	return str(entry.get(LanguageSettings.locale, entry.get("ko", "")))


func stage_index() -> int:
	if battle == null:
		return 1
	var placement_stage := 1
	if battle.view != null:
		placement_stage = int(battle.view.placement.get("stage", 1))
	var root_stage := 1
	if battle.root != null and battle.root.has_method("_castle_stage_index"):
		root_stage = int(battle.root._castle_stage_index())
	return maxi(1, maxi(placement_stage, root_stage))


func available_mana() -> int:
	return GameState.mana + bonus_mana


func unlocked(id: String) -> bool:
	var power := definition(id)
	if power.is_empty():
		return false
	return stage_index() >= int(power.get("unlock_stage", 1))


func cooldown_left(id: String) -> float:
	return maxf(0.0, float(cooldowns.get(id, 0.0)))


func cost(id: String) -> int:
	return maxi(0, int(definition(id).get("mana", 0)))


func can_cast(id: String) -> bool:
	if battle == null or not battle.running:
		return false
	if not unlocked(id):
		return false
	if cooldown_left(id) > 0.0:
		return false
	return available_mana() >= cost(id)


func cast(id: String, point: Vector2 = Vector2.ZERO) -> bool:
	if not can_cast(id):
		return false
	var power := definition(id)
	var mana_cost := cost(id)
	var from_bonus := mini(bonus_mana, mana_cost)
	bonus_mana -= from_bonus
	var from_state := mana_cost - from_bonus
	GameState.mana = maxi(0, GameState.mana - from_state)
	total_mana_spent += mana_cost
	cooldowns[id] = float(power.get("cooldown", 12.0))
	if battle.view != null and battle.view.placement.get("resources") is Dictionary:
		battle.view.placement.resources.mana = GameState.mana
	SignalBus.resources_changed.emit()

	match id:
		"dark_shockwave":
			_cast_dark_shockwave(power, point)
		"demon_rally":
			_cast_demon_rally(power)
		"binding_veil":
			_cast_binding_veil(power, point)
		"throne_aegis":
			_cast_throne_aegis(power)

	casts.append({
		"id": id,
		"time": battle.root.combat_time if battle.root != null else 0.0,
		"mana": mana_cost,
		"point": point
	})
	return true


func shockwave_damage(enemy: Node = null) -> int:
	var power := definition("dark_shockwave")
	var base := float(power.get("damage", 55))
	var scales: Array = power.get("stage_scale", [1.0])
	var stage_mult := 1.0
	if not scales.is_empty():
		stage_mult = float(scales[clampi(stage_index() - 1, 0, scales.size() - 1)])
	var total := base * stage_mult
	if is_instance_valid(enemy):
		var is_boss := str(enemy.unit_id) in Presentation.BOSSES
		var hp_ratio := float(power.get("boss_max_hp_ratio", 0.025)) if is_boss else float(power.get("max_hp_ratio", 0.05))
		total += float(enemy.max_hp) * maxf(0.0, hp_ratio)
	return maxi(1, roundi(total))


func _cast_dark_shockwave(power: Dictionary, point: Vector2) -> void:
	var radius := float(power.get("radius", 170.0))
	var kb := maxi(1, roundi(float(power.get("knockback_cells", 2.0))))
	var stun := float(power.get("stun", 0.7))
	var do_counter := bool(power.get("counters_telegraph", true))
	for enemy in battle.root.enemy_units:
		if not is_instance_valid(enemy) or not enemy.is_alive():
			continue
		if enemy.position.distance_to(point) > radius:
			continue
		if do_counter and battle.telegraphs != null:
			battle.telegraphs.try_counter(enemy, "demon_power_shockwave")
		battle.apply_road_knockback(enemy, kb)
		enemy.apply_interrupt(stun)
		var dmg := shockwave_damage(enemy)
		var dealt: int = enemy.receive_damage(dmg)
		if dealt > 0 and battle.combat_effects != null and battle.combat_effects.frames.has("spark"):
			battle.combat_effects.emit("spark", enemy.position, 64.0, 1.1)
	if battle.combat_effects != null and battle.combat_effects.frames.has("spark"):
		battle.combat_effects.emit("spark", point, 110.0, 1.4, 0.0, 2)


func _cast_demon_rally(power: Dictionary) -> void:
	rally_left = float(power.get("duration", 7.0))
	var heal_ratio := float(power.get("heal_ratio", 0.12))
	for unit in battle.root.monster_units:
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		var amount := maxi(1, roundi(float(unit.max_hp) * heal_ratio))
		unit.heal(amount, "", true)
		if battle.combat_effects != null and battle.combat_effects.frames.has("spark"):
			battle.combat_effects.emit("spark", unit.position, 56.0, 0.9)


func _cast_binding_veil(power: Dictionary, point: Vector2) -> void:
	var radius := float(power.get("radius", 185.0))
	var duration := float(power.get("duration", 6.0))
	var slow_ratio := clampf(float(power.get("slow_ratio", 0.40)), 0.05, 0.85)
	var dmg_bonus := maxf(0.0, float(power.get("damage_taken_bonus", 0.22)))
	veil_zones.append({
		"pos": point,
		"radius": radius,
		"left": duration,
		"slow_ratio": slow_ratio,
		"damage_taken_bonus": dmg_bonus
	})
	_apply_veil_to_enemies()
	if battle.combat_effects != null and battle.combat_effects.frames.has("smoke"):
		battle.combat_effects.emit("smoke", point, 110.0, 1.3, 0.0, 2)


func _cast_throne_aegis(power: Dictionary) -> void:
	aegis_left = float(power.get("duration", 8.0))
	var ratio := float(power.get("ally_shield_ratio", 0.20))
	var radius := float(power.get("ally_radius", 260.0))
	var throne_pos: Vector2 = battle.map.center("throne")
	var granted := false
	for unit in battle.root.monster_units:
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		if unit.position.distance_to(throne_pos) <= radius:
			ally_shields[unit.get_instance_id()] = maxi(1, roundi(float(unit.max_hp) * ratio))
			granted = true
	if not granted:
		for unit in battle.root.monster_units:
			if is_instance_valid(unit) and unit.is_alive():
				ally_shields[unit.get_instance_id()] = maxi(1, roundi(float(unit.max_hp) * ratio))
	if battle.combat_effects != null and battle.combat_effects.frames.has("spark"):
		battle.combat_effects.emit("spark", throne_pos, 110.0, 1.3, 0.0, 2)


func _apply_veil_to_enemies() -> void:
	if battle == null or battle.root == null:
		return
	for enemy in battle.root.enemy_units:
		if not is_instance_valid(enemy) or not enemy.is_alive():
			continue
		var best_slow := 0.0
		for zone in veil_zones:
			if enemy.position.distance_to(zone.pos) <= float(zone.radius):
				best_slow = maxf(best_slow, float(zone.slow_ratio))
		if best_slow > 0.0:
			enemy.apply_slow(0.25, 1.0 - best_slow)


func tick(delta: float) -> void:
	if delta <= 0.0:
		return
	for id in cooldowns.keys():
		cooldowns[id] = maxf(0.0, float(cooldowns[id]) - delta)
		if float(cooldowns[id]) <= 0.0:
			cooldowns.erase(id)
	if rally_left > 0.0:
		rally_left = maxf(0.0, rally_left - delta)
	if aegis_left > 0.0:
		aegis_left = maxf(0.0, aegis_left - delta)
		if aegis_left <= 0.0:
			ally_shields.clear()
	var kept: Array[Dictionary] = []
	for zone in veil_zones:
		var next := zone.duplicate(true)
		next["left"] = float(next.get("left", 0.0)) - delta
		if float(next["left"]) > 0.0:
			kept.append(next)
	veil_zones = kept
	if not veil_zones.is_empty():
		_apply_veil_to_enemies()


func attack_bonus(attacker: Node) -> float:
	if rally_left <= 0.0 or attacker == null or attacker.faction != Constants.FACTION_MONSTER:
		return 1.0
	return 1.0 + float(definition("demon_rally").get("attack_bonus", 0.15))


func attack_speed_multiplier(unit: Node) -> float:
	if rally_left <= 0.0 or unit == null or unit.faction != Constants.FACTION_MONSTER:
		return 1.0
	return 1.0 + float(definition("demon_rally").get("attack_speed_bonus", 0.30))


func damage_taken_multiplier(target: Node) -> float:
	if veil_zones.is_empty() or not is_instance_valid(target) or target.faction != Constants.FACTION_ENEMY:
		return 1.0
	var bonus := 0.0
	for zone in veil_zones:
		if target.position.distance_to(zone.pos) <= float(zone.radius):
			bonus = maxf(bonus, float(zone.damage_taken_bonus))
	return 1.0 + bonus


func throne_damage_multiplier() -> float:
	if aegis_left <= 0.0:
		return 1.0
	return maxf(0.1, 1.0 - float(definition("throne_aegis").get("throne_damage_reduction", 0.50)))


func absorb_ally_damage(target: Node, damage: int) -> int:
	if aegis_left <= 0.0 or target == null or target.faction != Constants.FACTION_MONSTER:
		return damage
	var id := target.get_instance_id()
	var shield := int(ally_shields.get(id, 0))
	if shield <= 0:
		return damage
	var absorbed := mini(shield, maxi(0, damage))
	var remaining_shield := shield - absorbed
	if remaining_shield > 0:
		ally_shields[id] = remaining_shield
	else:
		ally_shields.erase(id)
	return maxi(0, damage - absorbed)
