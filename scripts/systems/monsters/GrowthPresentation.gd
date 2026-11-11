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

static func report_choice(previous: Dictionary, current: Dictionary) -> Dictionary:
	if float(previous.get("seconds",0))>0 and float(current.get("seconds",0))>0:
		var saved := float(previous.seconds)-float(current.seconds)
		if saved>=0.1: return {"key":"faster","value":saved}
	var baseline := float(previous.get("day1_damage",0))
	if baseline>0 and float(current.get("damage",0))>=baseline*1.01:
		return {"key":"damage","value":(float(current.damage)/baseline-1)*100}
	if int(current.get("levels",0))>0: return {"key":"levels","value":int(current.levels)}
	return {}

static func report_text(report: Dictionary, locale: String = "") -> String:
	if report.is_empty(): return ""
	return text(str(report.key),locale) % report.value

static func record_start(root: Node) -> void:
	for id in root.monster_roster:
		var roster: Dictionary=root.monster_roster[id]
		Growth.optional_defaults(roster)
		if not roster.personal_record.has("growth_origin"):
			roster.personal_record["growth_origin"]={"day":GameState.day,"level":int(roster.get("level",1))}

static func settle(root: Node, win: bool) -> void:
	if not win: return
	var history: Dictionary=root.growth_report_state
	if int(history.get("day",0))==GameState.day:
		root.result_summary["growth_report"]=history.get("report",{}).duplicate(true)
		return
	var current := {"damage":0,"levels":0,"seconds":root.combat_time}
	for row in root.last_growth_summary:
		current.damage+=maxi(0,int(row.get("damage_dealt",0)))
		current.levels+=maxi(0,int(row.get("levels_gained",0)))
	var previous: Dictionary=history if str(history.get("difficulty",GameState.difficulty))==GameState.difficulty else {}
	var report := report_choice(previous,current)
	root.result_summary["growth_report"]=report
	root.growth_report_state={"day":GameState.day,"seconds":current.seconds,"difficulty":GameState.difficulty,
		"day1_damage":current.damage if GameState.day==1 else previous.get("day1_damage",0),"report":report}

static func retrospect(root: Node) -> Dictionary:
	if GameState.day not in [10,20,30] or root.growth_report_state.is_empty(): return {}
	var count:=0; var original:=0.0; var current:=0.0; var best:=""; var best_gain:=0; var selected_count:=0
	var ids: Array=root.monster_roster.keys(); ids.sort()
	for id in ids:
		var roster: Dictionary=root.monster_roster[id]
		var origin: Dictionary=roster.get("personal_record",{}).get("growth_origin",{})
		if origin.is_empty(): continue
		count+=1; original+=float(origin.level); current+=float(roster.get("level",1))
		var gain:=int(roster.get("level",1))-int(origin.level)
		if gain>best_gain: best_gain=gain; best=str(id)
		selected_count+=Growth.Traits.selected(str(id),int(roster.get("level",1)),roster.get("selected_traits",[])).size()
	if count==0: return {}
	return {"before":original/count,"after":current/count,"best_id":best,"gain":best_gain,"traits":selected_count}
