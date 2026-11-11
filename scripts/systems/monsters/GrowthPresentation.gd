extends RefCounted
const Growth = preload("res://scripts/systems/monsters/MonsterGrowth.gd")
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/growth_presentation.json"))

static func text(key: String, locale: String = "") -> String:
	if locale == "": locale = LanguageSettings.locale
	return str(catalog.text[key].get(locale, catalog.text[key].en))

static func level_card(root: Node, row: Dictionary) -> Dictionary:
	# Moved from the legacy result card: level transition and EXP progress.
	var id := str(row.get("monster_id", ""))
	var before := int(row.get("level_before", row.get("level_after", 1)))
	var after := int(row.get("level_after", 1))
	var exp := int(row.get("exp_after", 0))
	var maximum := maxi(1, int(row.get("next_exp", root._monster_exp_to_next(after))))
	var ids: Array = root.monster_roster.get(id, {}).get("selected_traits", [])
	return {"monster_id":id, "before_level":before, "after_level":after,
		"before":Growth.stats_at_level(id, DataRegistry.monster(id), before, ids),
		"after":Growth.stats_at_level(id, DataRegistry.monster(id), after, ids),
		"exp":exp, "next_exp":maximum, "progress":clampf(float(exp)/maximum,0,1)}

static func level_rows(rows: Array) -> Array:
	return rows.filter(func(row): return int(row.get("level_after",1)) > int(row.get("level_before",1)))

static func band(level: int) -> int:
	return 3 if level>=8 else 2 if level>=5 else 1 if level>=3 else 0

static func band_color(index: int) -> Color:
	return [Color("#9bb8aa"),Color("#6cd5e8"),Color("#e3bc6a"),Color("#d69cf2")][clampi(index,0,3)]
