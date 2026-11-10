extends RefCounted
## Recompute from level; never cache derived stats in a campaign save.
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/monster_growth.json"))

static func rule(species: String) -> Dictionary:
	return catalog.types.get(catalog.species_types.get(species, "attack"), {})

static func stats_at_level(species: String, base: Dictionary, level: int) -> Dictionary:
	var result := base.duplicate(true)
	var growth := rule(species)
	for key in ["max_hp", "atk", "def"]:
		result[key] = int(base.get(key, 0)) + maxi(0, level - 1) * int(growth.get(key, 0))
	result["support_effect_multiplier"] = skill_multiplier(species, level)
	return result

static func skill_multiplier(species: String, level: int) -> float:
	return 1.0 + maxi(0, level - 1) * float(rule(species).get("skill_effect_per_level", 0.0))

static func effect(value: float, key: String, multiplier: float) -> float:
	if key in catalog.skill_effect_fields:
		return value * multiplier
	if key in catalog.skill_relative_fields:
		return maxf(0.0, 1.0 + (value - 1.0) * multiplier)
	return value

static func skill_data(skill: Dictionary, multiplier: float) -> Dictionary:
	var result := skill.duplicate(true)
	for key in result:
		if result[key] is float or result[key] is int:
			result[key] = effect(float(result[key]), str(key), multiplier)
	return result
