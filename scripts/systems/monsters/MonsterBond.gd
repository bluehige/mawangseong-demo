extends RefCounted
const EFFECT_KEYS := ["bond_barrier_absorbed","bond_first_guard","bond_endure","bond_rally_healing"]
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/monster_bond.json"))
static var memories: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v140_bond_memories.json"))
static var reactions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v141_care_reactions.json"))

static func _reaction_text(species: String, trigger: String, locale: String = "") -> String:
	if locale == "": locale = LanguageSettings.locale
	var entry: Dictionary = reactions.get(species, {}).get(trigger, {})
	if entry.is_empty(): return ""
	return str(entry.get(locale, entry.get("en", entry.get("ko", ""))))

static func endure_line(species: String, locale: String = "") -> String:
	var line := _reaction_text(species, "endure", locale)
	return line if line != "" else text("endure_line", locale)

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
	return rows.filter(func(row): return int(row.get("bond_gain",0))>0 or str(row.get("unlocked_memory_id",""))!="" or row.get("bond_effects",{}).values().any(func(value): return int(value)>0))

static func combat_effects(root: Node) -> Dictionary:
	var result: Dictionary = {}
	for id in root.battle_contribution_stats:
		var effects: Dictionary = {}
		for key in EFFECT_KEYS:
			var value := int(root.battle_contribution_stats[id].get(key,0))
			if value>0: effects[key] = value
		if not effects.is_empty(): result[id] = effects
	return result

static func nickname(value: String) -> String:
	# Six letters fit two lines in the result name at the largest text preset.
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
	var battle_id: String = root.get_meta("bond_record_battle","")
	if battle_id=="":
		battle_id = "%s:%d" % [str(Time.get_unix_time_from_system()),Time.get_ticks_usec()]
		root.set_meta("bond_record_battle",battle_id)
	for id in root.monster_roster:
		var roster: Dictionary = root.monster_roster[id]
		if win: roster.erase("care_battle_buff")
		if not (roster.get("personal_record") is Dictionary): roster["personal_record"] = {}
		var record: Dictionary = roster.personal_record
		if str(record.get("last_record_battle",""))==battle_id: continue
		record["last_record_battle"] = battle_id
		if int(record.get("last_record_day",0))!=GameState.day:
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
	var line := _reaction_text(species, trigger)
	if line != "":
		return {"id": "v141_care:%s:%s" % [species, trigger], "text": line, "trigger": trigger, "monster_id": species}
	for scene in root.v130r_story.scenes("barks"):
		if str(scene.monster_id)==species and str(scene.trigger)==trigger: return scene.cues[0].duplicate(true)
	return {}

static func care_response(root: Node, species: String, action: String) -> String:
	return str(care_cue(root,species,action).get("text",""))
