extends RefCounted
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/monster_bond.json"))

static func text(key: String, locale: String = "") -> String:
	if locale == "": locale = LanguageSettings.locale
	return str(catalog.text[key].get(locale,catalog.text[key].en))

static func rank_name(bond: int, locale: String = "") -> String:
	if locale == "": locale = LanguageSettings.locale
	return str(catalog.text.ranks.get(locale,catalog.text.ranks.en)[clampi(int(bond/25),0,4)])

static func result_rows(rows: Array) -> Array:
	return rows.filter(func(row): return int(row.get("bond_gain",0))>0 or str(row.get("unlocked_memory_id",""))!="")
