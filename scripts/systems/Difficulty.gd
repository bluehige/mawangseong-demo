extends RefCounted
## One catalog for campaign difficulty. Prepared wave schedules are never rescaled.
const IDS := ["easy", "normal", "hard"]
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/difficulty.json"))

static func valid(id) -> bool:
	return id is String and id in IDS

static func definition(id: String) -> Dictionary:
	return catalog.levels[id if valid(id) else "normal"]

static func scales(id: String, day: int = 1) -> Dictionary:
	var level := definition(id)
	var result: Dictionary = level.scales.duplicate(true)
	for period in level.get("date_ranges", []):
		if day >= int(period.get("from_day", 1)) and day <= int(period.get("to_day", 30)):
			result.merge(period.get("scales", {}), true)
	if level.get("count_mode", "legacy_entry") == "wave_total":
		result["count_mode"] = "wave_total"
		result["protected_enemy_ids"] = catalog.get("count_protected_enemy_ids", []).duplicate()
	result.merge(level.get("resources", {}), true)
	return result

static func growth(id: String, key: String) -> float:
	return float(definition(id).get("growth", {}).get(key, 0.0 if key == "training_cap_bonus" else 1.0))

static func rules(id: String) -> Dictionary:
	# Reserved rules are read here, but remain disabled until stage 5.
	return {"combat": definition(id).get("combat_rules", {}).duplicate(true),
		"defeat": definition(id).get("defeat", {"unlimited_retries": true, "penalty": false}).duplicate(true)}

static func amount(value: int, id: String, key: String, day: int = 1) -> int:
	var multiplier := float(scales(id, day).get(key, 1.0))
	return value if multiplier == 1.0 else maxi(0, roundi(value * multiplier))

static func text(key: String, locale: String) -> String:
	return str(catalog.text.get(locale, catalog.text.ko).get(key, key))

static func name_for(id: String, locale: String) -> String:
	return text(id if valid(id) else "normal", locale)

static func current(id: String, locale: String) -> String:
	return text("current", locale) % name_for(id, locale)

static func valid_history(history) -> bool:
	if not (history is Array):
		return false
	for entry in history:
		if not (entry is Dictionary) or not valid(entry.get("from")) or not valid(entry.get("to")):
			return false
		if IDS.find(entry["from"]) <= IDS.find(entry["to"]):
			return false
		var day = entry.get("day", 0)
		if not (day is int or day is float) or int(day) < 1 or int(day) > 30:
			return false
	return true
