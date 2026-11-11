extends RefCounted
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/monster_bond.json"))
static var memories: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v140_bond_memories.json"))

static func memory_entry(id: String, locale: String = "") -> Dictionary:
	if not memories.has(id): return {}
	if locale=="": locale = LanguageSettings.locale
	var entry: Dictionary = memories[id].duplicate(true)
	for key in ["title","summary","quote"]: entry[key] = str(entry[key].get(locale,entry[key].en))
	return entry

static func text(key: String, locale: String = "") -> String:
	if locale == "": locale = LanguageSettings.locale
	return str(catalog.text[key].get(locale,catalog.text[key].en))

static func rank_name(bond: int, locale: String = "") -> String:
	if locale == "": locale = LanguageSettings.locale
	return str(catalog.text.ranks.get(locale,catalog.text.ranks.en)[clampi(int(bond/25),0,4)])

static func result_rows(rows: Array) -> Array:
	return rows.filter(func(row): return int(row.get("bond_gain",0))>0 or str(row.get("unlocked_memory_id",""))!="")

static func nickname(value: String) -> String:
	# Six full-width letters fit the smallest 182px result name at large text.
	var allowed := RegEx.new()
	allowed.compile("[^\\p{L}\\p{N}\\p{M} '-]")
	var cleaned := allowed.sub(value,"",true).strip_edges()
	while cleaned.contains("  "): cleaned = cleaned.replace("  "," ")
	return cleaned.left(6).strip_edges()

static func joined(roster: Dictionary) -> void:
	if not (roster.get("personal_record") is Dictionary): roster["personal_record"] = {}
	roster.personal_record["joined_day"] = GameState.day

static func personality(species: String, locale: String = "") -> String:
	if locale=="": locale = LanguageSettings.locale
	for instance in DataRegistry.monster_instances.values():
		if str(instance.get("species_id",""))!=species: continue
		var source := str(DataRegistry.character(str(instance.get("character_id",""))).get("personality",""))
		if source!="" and locale==LanguageSettings.locale and locale!="ja": return LanguageSettings.ui_text(source)
	var fallback: Dictionary = catalog.personalities.get(species,{})
	return str(fallback.get(locale,fallback.get("en","")))

static func settle_records(root: Node, win: bool) -> void:
	if not win: return
	for id in root.monster_roster:
		var roster: Dictionary = root.monster_roster[id]
		if not (roster.get("personal_record") is Dictionary): roster["personal_record"] = {}
		var record: Dictionary = roster.personal_record
		if int(record.get("last_record_day",0))==GameState.day: continue
		record["last_record_day"] = GameState.day
		record["days_together"] = int(record.get("days_together",0))+1
		var stats: Dictionary = root.battle_contribution_stats.get(id,{})
		var support: Dictionary = root.growth_feedback.normalize(root.growth_feedback.snapshot(str(id)))
		for pair in [["kills",int(stats.get("finishing_blows",0))],["blocked_damage",int(stats.get("blocked_damage",0))],["healing",int(support.get("effective_healing",0))],["mvp_count",1 if root.battle_mvp_id==id else 0]]:
			record[pair[0]] = int(record.get(pair[0],0))+int(pair[1])
		var best: Dictionary = record.get("best",{})
		for pair in [["damage",int(stats.get("damage_dealt",0))],["kills",int(stats.get("finishing_blows",0))],["healing",int(support.get("effective_healing",0))],["blocked",int(stats.get("blocked_damage",0))]]:
			if int(pair[1])>int(best.get(pair[0],{}).get("value",0)): best[pair[0]] = {"value":int(pair[1]),"day":GameState.day}
		record["best"] = best

static func care_cue(root: Node, species: String, action: String) -> Dictionary:
	var trigger := str(catalog.care.actions[action].trigger)
	for scene in root.v130r_story.scenes("barks"):
		if str(scene.monster_id)==species and str(scene.trigger)==trigger: return scene.cues[0].duplicate(true)
	return {}

static func care_response(root: Node, species: String, action: String) -> String:
	return str(care_cue(root,species,action).get("text",""))
