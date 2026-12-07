extends RefCounted
## Recompute from level; never cache derived stats in a campaign save.
const Traits = preload("res://scripts/systems/monsters/MonsterTraits.gd")
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/monster_growth.json"))

static func rule(species: String) -> Dictionary:
	return catalog.types.get(catalog.species_types.get(species, "attack"), {})

static func stats_at_level(species: String, base: Dictionary, level: int, ids: Array = []) -> Dictionary:
	var result := base.duplicate(true)
	var growth := rule(species)
	for key in ["max_hp", "atk", "def"]:
		result[key] = int(base.get(key, 0)) + maxi(0, level - 1) * int(growth.get(key, 0))
	result["support_effect_multiplier"] = skill_multiplier(species, level)
	result["growth_level"] = level
	var traits := Traits.effects(species, level, ids)
	for key in ["max_hp", "move_speed", "attack_range"]:
		if result.has(key): result[key] = float(result[key]) * float(traits.get(key + "_multiplier", 1.0))
	result["max_hp"] = roundi(result.max_hp)
	result["trait_effects"] = traits
	return result

static func skill_multiplier(species: String, level: int) -> float:
	return 1.0 + maxi(0, level - 1) * float(rule(species).get("skill_effect_per_level", 0.0))

static func effect(value: float, key: String, multiplier: float, traits: Dictionary = {}) -> float:
	if key in Traits.catalog.duration_fields:
		value *= float(traits.get("skill_duration_multiplier", 1.0))
	if key in catalog.skill_effect_fields:
		return value * multiplier
	if key in catalog.skill_relative_fields:
		return maxf(0.0, 1.0 + (value - 1.0) * multiplier)
	return value

static func skill_data(skill: Dictionary, multiplier: float, traits: Dictionary = {}) -> Dictionary:
	var result := skill.duplicate(true)
	for key in result:
		if result[key] is float or result[key] is int:
			result[key] = effect(float(result[key]), str(key), multiplier, traits)
	return result

static func optional_defaults(roster: Dictionary) -> void:
	if not roster.has("nickname"):
		roster["nickname"] = ""
	if not roster.has("personal_record"):
		roster["personal_record"] = {} # No invented historical records.
	if not roster.has("selected_traits"):
		roster["selected_traits"] = []
	if not roster.has("growth_activity_ids"):
		roster["growth_activity_ids"] = []

static func validate_optional(roster: Dictionary) -> String:
	if not (roster.get("nickname", "") is String):
		return "Invalid monster nickname"
	if not (roster.get("personal_record", {}) is Dictionary):
		return "Invalid monster personal record"
	var traits = roster.get("selected_traits", [])
	if not (traits is Array):
		return "Invalid monster selected traits"
	for trait_id in traits:
		if not (trait_id is String):
			return "Invalid monster trait ID"
	if not (roster.get("growth_activity_ids", []) is Array): return "Invalid growth activity IDs"
	for activity_id in roster.get("growth_activity_ids", []):
		if not (activity_id is String): return "Invalid growth activity ID"
	return ""
