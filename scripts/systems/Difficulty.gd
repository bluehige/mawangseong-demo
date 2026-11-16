extends RefCounted
## One catalog for campaign difficulty. Prepared wave schedules are never rescaled.
const IDS := ["easy", "normal", "hard"]
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/difficulty.json"))

static func valid(id) -> bool:
	return id is String and id in IDS

static func definition(id: String) -> Dictionary:
	return catalog.levels[id if valid(id) else "normal"]

static func scales(id: String, day: int = 1, retry_count: int = 0) -> Dictionary:
	var level := definition(id)
	var result: Dictionary = level.scales.duplicate(true)
	for period in level.get("date_ranges", []):
		if day >= int(period.get("from_day", 1)) and day <= int(period.get("to_day", 30)):
			result.merge(period.get("scales", {}), true)
	if level.get("count_mode", "legacy_entry") == "wave_total":
		result["count_mode"] = "wave_total"
		result["protected_enemy_ids"] = catalog.get("count_protected_enemy_ids", []).duplicate()
	result.merge(level.get("resources", {}), true)
	var elite: Dictionary=level.get("combat_rules",{}).get("extra_elite",{})
	if elite.get("enabled",false):
		result["extra_elite"]=elite.duplicate(true)
		result["protected_enemy_ids"]=catalog.get("count_protected_enemy_ids",[]).duplicate()
	var weakening: Dictionary=level.get("defeat",{}).get("retry_weakening",{})
	if weakening.get("enabled",false) and retry_count>0:
		for pair in [["hp","hp_multiplier"],["attack","attack_multiplier"]]:
			result[pair[0]]=float(result.get(pair[0],1))*maxf(float(weakening.get("minimum_multiplier",.85)),pow(float(weakening.get(pair[1],1)),retry_count))
	return result

static func growth(id: String, key: String) -> float:
	return float(definition(id).get("growth", {}).get(key, 0.0 if key == "training_cap_bonus" else 1.0))

static func rules(id: String) -> Dictionary:
	# Optional axes keep old six-number catalogs neutral.
	return {"combat": definition(id).get("combat_rules", {}).duplicate(true),
		"defeat": definition(id).get("defeat", {"unlimited_retries": true, "penalty": false}).duplicate(true)}

static func amount(value: int, id: String, key: String, day: int = 1) -> int:
	var multiplier := float(scales(id, day).get(key, 1.0))
	return value if multiplier == 1.0 else maxi(0, roundi(value * multiplier))

static func food_income_scale(id: String, day: int) -> float:
	var values := scales(id, day)
	# Multiply before rounding, shared by the daily ledger and deployment HUD.
	return float(values.get("income", 1.0)) * float(values.get("food_income", 1.0))

static func facility_cost(base: Dictionary, id: String, day: int) -> Dictionary:
	var result := base.duplicate(true)
	var multiplier := float(scales(id, day).get("facility_cost", 1.0))
	if multiplier == 1.0: return result
	for key in ["gold", "mana"]:
		if result.has(key): result[key] = maxi(0, roundi(int(base[key]) * multiplier))
	return result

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

static func feature(key: String) -> bool:
	return bool(catalog.get("features",{}).get(key,false))

static func valid_retry_state(value) -> bool:
	if not (value is Dictionary): return false
	for key in ["day","count"]:
		if not (value.get(key,0) is int or value.get(key,0) is float): return false
	return int(value.get("day",0))>=0 and int(value.get("day",0))<=30 and int(value.get("count",0))>=0

static func lower_choices(id: String) -> Array:
	return IDS.slice(0,IDS.find(id)) if feature("lowering") and valid(id) else []

static func combat_multiplier(id: String, rule: String, key: String) -> float:
	var config: Dictionary=rules(id).combat.get(rule,{})
	return float(config.get(key,1.0)) if config.get("enabled",false) else 1.0

static func comparison(id: String, key: String, locale: String) -> String:
	# The selection screen uses a short qualitative summary. Numeric axes remain
	# available to existing diagnostic callers, never to the selection layout.
	if key=="summary": return text(id+"_features",locale)
	var values:=scales(id)
	match key:
		"enemy":
			var periods: Array=definition(id).get("date_ranges",[])
			var parts: Array[String]=[]
			for period in periods:
				parts.append("%d–%d: %d/%d%%"%[period.from_day,period.to_day,roundi(float(period.scales.get("hp",values.hp))*100),roundi(float(period.scales.get("attack",values.attack))*100)])
			var result: String="\n".join(parts) if periods.size()>1 else text("enemy_value",locale)%[roundi(float(values.hp)*100),roundi(float(values.attack)*100)]
			result+="\n"+text("count_value",locale)%roundi(float(values.get("count",1))*100)
			var elite: Dictionary=values.get("extra_elite",{})
			if elite.get("enabled",false): result+="\n"+text("elite_value",locale)%[int(elite.from_day),int(elite.get("day_interval",3)),int(elite.get("count",1))]
			var disable:=combat_multiplier(id,"engineer_disable","duration_multiplier")
			if disable!=1: result+="\n"+text("disable_value",locale)%roundi(disable*100)
			return result
		"resources":
			var result: String=text("resource_value",locale)%[roundi(float(values.income)*100),roundi(float(values.get("kill_gold",1))*100)]
			var theft:=combat_multiplier(id,"thief_theft","multiplier")
			if theft!=1: result+="\n"+text("theft_value",locale)%roundi(theft*100)
			return result
		"growth": return text("growth_value",locale)%[roundi(growth(id,"experience")*100),roundi(growth(id,"bond")*100),int(growth(id,"training_cap_bonus"))]
		"retry": return text("weak_retry" if rules(id).defeat.get("retry_weakening",{}).get("enabled",false) else "retry_value",locale)
	return ""
