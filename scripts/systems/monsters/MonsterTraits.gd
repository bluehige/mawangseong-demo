extends RefCounted
## Choices are saved as IDs. Effects and pending milestones are always derived.
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/monster_traits.json"))
static var growth: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/monster_growth.json"))

static func choices(species: String, tier: int) -> Array:
	return catalog.traits.filter(func(entry): return entry.role == growth.species_types.get(species, "attack") and int(entry.level) == tier)

static func selected(species: String, level: int, ids: Array) -> Array:
	var result: Array = []
	for tier in catalog.tiers:
		if level < int(tier): continue
		for entry in choices(species, int(tier)):
			if entry.id in ids:
				result.append(entry)
				break # Reject duplicate tiers, wrong roles, locked and unknown IDs.
	return result

static func pending(species: String, roster: Dictionary) -> Array:
	var result: Array = []
	var taken := selected(species, int(roster.get("level", 1)), roster.get("selected_traits", []))
	for tier in catalog.tiers:
		if int(roster.get("level", 1)) >= int(tier) and not taken.any(func(entry): return int(entry.level) == int(tier)):
			result.append(int(tier))
	return result

static func effects(species: String, level: int, ids: Array) -> Dictionary:
	var result: Dictionary = {}
	for entry in selected(species, level, ids):
		result.merge(entry.effects, true)
	return result

static func text(entry: Dictionary, key: String, locale: String = "") -> String:
	if locale == "": locale = LanguageSettings.locale
	return str(entry.get(key, {}).get(locale, entry.get(key, {}).get("en", "")))

static func aura(unit: Node, key: String, fallback: float) -> float:
	var game = unit._game_root()
	if game == null: return fallback
	var value := fallback
	for ally in game.monster_units:
		if not is_instance_valid(ally) or ally == unit or not ally.is_alive() or ally.faction != unit.faction: continue
		if str(ally.get_meta("runtime_floor_id", "1F")) != str(unit.get_meta("runtime_floor_id", "1F")): continue
		if ally.global_position.distance_to(unit.global_position) > float(ally.trait_effects.get("aura_radius", 0)): continue
		var bonus := float(ally.trait_effects.get(key, fallback))
		value = minf(value, bonus) if key.ends_with("multiplier") else maxf(value, bonus)
	return value

static func damage_multiplier(attacker: Node, target: Node) -> float:
	var e: Dictionary = attacker.trait_effects
	var multiplier := 1.0
	if int(attacker.get_meta("trait_focus_target", 0)) == target.get_instance_id() and int(attacker.get_meta("trait_focus_hits", 0)) >= int(e.get("focus_hits", 999999)):
		multiplier *= float(e.get("focus_multiplier", 1))
	# Legacy named bosses predate the explicit boss flag (same native skill rule).
	var enemy_id := str(target.unit_id)
	var enemy: Dictionary = DataRegistry.enemies.get(enemy_id, {})
	if bool(enemy.get("boss", false)) or "boss" in enemy.get("role_tags", []) or enemy_id in ["trainee_hero", "official_hero_leon", "selen_trainee_paladin", "official_paladin_selen", "guild_commissioner_roman"]:
		multiplier *= float(e.get("boss_multiplier", 1))
	if float(target.hp) / maxf(1, target.max_hp) <= float(e.get("execute_threshold", -1)):
		multiplier *= float(e.get("execute_multiplier", 1))
	return multiplier
