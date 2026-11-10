extends RefCounted
## One catalog for campaign difficulty. Prepared wave schedules are never rescaled.
const IDS := ["easy", "normal", "hard"]
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/difficulty.json"))

static func valid(id) -> bool:
	return id is String and id in IDS

static func scales(id: String) -> Dictionary:
	return catalog.levels[id if valid(id) else "normal"].scales.duplicate(true)

static func amount(value: int, id: String, key: String) -> int:
	var multiplier := float(scales(id).get(key, 1.0))
	return value if multiplier == 1.0 else maxi(0, roundi(value * multiplier))

static func text(key: String, locale: String) -> String:
	return str(catalog.text.get(locale, catalog.text.ko).get(key, key))

static func name_for(id: String, locale: String) -> String:
	return text(id if valid(id) else "normal", locale)

static func current(id: String, locale: String) -> String:
	return text("current", locale) % name_for(id, locale)
