extends RefCounted
class_name WaveManager

var schedule: Array = []
var elapsed: float = 0.0
var next_index: int = 0
var total_to_spawn: int = 0

func setup(day: int, waves: Dictionary, defense_modifiers: Dictionary = {}, difficulty_scales: Dictionary = {}) -> void:
	schedule.clear()
	elapsed = 0.0
	next_index = 0
	total_to_spawn = 0
	var day_key = "day_%d" % day
	var day_entries: Array = waves.get(day_key, []).duplicate(true)
	for modifier_key in defense_modifiers:
		var modifier: Dictionary = defense_modifiers[modifier_key]
		for extra_entry in modifier.get("extra_waves", []):
			var sourced_entry: Dictionary = extra_entry.duplicate(true)
			sourced_entry["_extra_source_modifier_key"] = str(modifier_key)
			day_entries.append(sourced_entry)
	var remaining_count_deltas := _count_delta_budget(defense_modifiers)
	for entry_index in day_entries.size():
		var entry: Dictionary = day_entries[entry_index]
		var modified_entry = _apply_modifiers_to_entry(entry, defense_modifiers, remaining_count_deltas)
		if entry_index == 0:
			for modifier_value in defense_modifiers.values():
				var first_modifier: Dictionary = modifier_value
				if first_modifier.has("first_wave_threat_multiplier"):
					var multiplier := maxf(0.0, float(first_modifier.get("first_wave_threat_multiplier", 1.0)))
					modified_entry["hp_scale"] = float(modified_entry.get("hp_scale", 1.0)) * multiplier
					modified_entry["atk_scale"] = float(modified_entry.get("atk_scale", 1.0)) * multiplier
				modified_entry["spawn_delay"] = float(modified_entry.get("spawn_delay", 0.0)) + maxf(0.0, float(first_modifier.get("first_wave_spawn_delay_bonus", 0.0)))
		var entry_scales := difficulty_scales.duplicate(true)
		if difficulty_scales.get("count_mode", "legacy_entry") == "wave_total":
			entry_scales["count"] = 1.0
		modified_entry = entry_for_difficulty(modified_entry, entry_scales)
		for i in range(int(modified_entry.get("count", 1))):
			var scheduled_entry: Dictionary = entry.duplicate(true)
			scheduled_entry.merge(modified_entry, true)
			scheduled_entry["enemy_id"] = modified_entry.get("enemy_id", "explorer")
			scheduled_entry["time"] = float(modified_entry.get("spawn_delay", 0.0)) + float(i) * float(modified_entry.get("spawn_interval", 1.2))
			schedule.append(scheduled_entry)
	if difficulty_scales.get("count_mode", "legacy_entry") == "wave_total":
		_reduce_total_count(float(difficulty_scales.get("count", 1.0)), difficulty_scales.get("protected_enemy_ids", []))
	var elite: Dictionary=difficulty_scales.get("extra_elite",{})
	var first_day:=int(elite.get("from_day",6))
	if elite.get("enabled",false) and day>=first_day and (day-first_day)%maxi(1,int(elite.get("day_interval",3)))==0:
		for entry in schedule.duplicate(true):
			var id:=str(entry.get("enemy_id",""))
			if id in difficulty_scales.get("protected_enemy_ids",[]) or bool(DataRegistry.enemies.get(id,{}).get("boss",false)) or id in ["thief","engineer"]: continue
			for i in range(maxi(0,int(elite.get("count",1)))):
				var extra:=entry_for_difficulty(entry,{"hp":float(elite.get("hp_multiplier",1.25)),"attack":float(elite.get("attack_multiplier",1.15))})
				extra["difficulty_elite"]=true
				extra["time"]=float(entry.time)+float(elite.get("spawn_delay",2))+i
				schedule.append(extra)
			break
	# Optional difficulty pacing compresses authored delays as well as intervals.
	# Keep combat time, stats and the legacy neutral schedule unchanged.
	var timeline := maxf(.01,float(difficulty_scales.get("timeline",1.0)))
	if timeline!=1.0:
		for packet in schedule: packet.time=float(packet.time)*timeline
	total_to_spawn = schedule.size()
	schedule.sort_custom(func(a, b): return float(a["time"]) < float(b["time"]))

static func entry_for_difficulty(entry: Dictionary, scales: Dictionary) -> Dictionary:
	# One boundary for 0136. Empty/neutral scales preserve the normal baseline.
	# Restoring a prepared schedule bypasses this boundary, avoiding double scaling.
	var result := entry.duplicate(true)
	var count_scale := maxf(0,float(scales.get("count",1.0)))
	if count_scale!=1.0:
		var count := int(result.get("count",1))
		result.count=maxi(1,roundi(count*count_scale)) if count>0 and count_scale>0 else 0
	var interval_scale := maxf(.01,float(scales.get("interval",1.0)))
	if interval_scale!=1.0: result.spawn_interval=maxf(.1,float(result.get("spawn_interval",1.2))*interval_scale)
	for pair in [["hp","hp_scale"],["attack","atk_scale"]]:
		var multiplier := maxf(0,float(scales.get(pair[0],1.0)))
		if multiplier!=1.0: result[pair[1]]=float(result.get(pair[1],1.0))*multiplier
	if result.has("grade_routes") and (float(scales.get("hp",1.0))!=1.0 or float(scales.get("attack",1.0))!=1.0):
		for grade in result.grade_routes:
			# Route-only overrides must keep inheriting the scaled base stats.
			# Adding a default here would shadow that base with an unrelated 1x.
			for pair in [["hp","hp_scale"],["attack","atk_scale"]]:
				if result.grade_routes[grade].has(pair[1]):
					result.grade_routes[grade][pair[1]]=float(result.grade_routes[grade][pair[1]])*maxf(0,float(scales.get(pair[0],1.0)))
	return result


func setup_from_schedule(source: Array) -> void:
	schedule = source.duplicate(true)
	elapsed = 0.0
	next_index = 0
	total_to_spawn = schedule.size()


func _apply_modifiers_to_entry(
	entry: Dictionary,
	defense_modifiers: Dictionary,
	remaining_count_deltas: Dictionary
) -> Dictionary:
	var modified_entry := entry.duplicate(true)
	var enemy_id := str(modified_entry.get("enemy_id", "explorer"))
	for modifier_key in defense_modifiers:
		var modifier: Dictionary = defense_modifiers[modifier_key]
		var preserve_source_count := bool(modified_entry.get("preserve_from_source_count_delta", false)) and str(modified_entry.get("_extra_source_modifier_key", "")) == str(modifier_key)
		if not preserve_source_count:
			var delta_key := "%s:%s" % [str(modifier_key), enemy_id]
			var remaining_delta := int(remaining_count_deltas.get(delta_key, 0))
			if remaining_delta > 0:
				modified_entry["count"] = int(modified_entry.get("count", 1)) + remaining_delta
				remaining_count_deltas[delta_key] = 0
			elif remaining_delta < 0:
				var current_count := int(modified_entry.get("count", 1))
				var applied_delta := maxi(-current_count, remaining_delta)
				modified_entry["count"] = current_count + applied_delta
				remaining_count_deltas[delta_key] = remaining_delta - applied_delta
		modified_entry["spawn_delay"] = max(0.0, float(modified_entry.get("spawn_delay", 0.0)) + float(modifier.get("spawn_delay_bonus", 0.0)) + _modifier_enemy_float(modifier, "spawn_delay_bonus_by_enemy", enemy_id))
		modified_entry["spawn_interval"] = max(0.1, float(modified_entry.get("spawn_interval", 1.2)) + float(modifier.get("spawn_interval_bonus", 0.0)) + _modifier_enemy_float(modifier, "spawn_interval_bonus_by_enemy", enemy_id))
		for scale_key in ["hp_scale", "atk_scale", "def_scale", "reward_scale"]:
			var delta_key = "%s_delta_by_enemy" % scale_key
			if modifier.has(delta_key):
				modified_entry[scale_key] = max(0.0, float(modified_entry.get(scale_key, 1.0)) + _modifier_enemy_float(modifier, delta_key, enemy_id))
		modified_entry["morale_bonus"] = float(modified_entry.get("morale_bonus", 0.0)) + float(modifier.get("morale_bonus", 0.0)) + _modifier_enemy_float(modifier, "morale_bonus_by_enemy", enemy_id)
	return modified_entry


func _count_delta_budget(defense_modifiers: Dictionary) -> Dictionary:
	var result := {}
	for modifier_key in defense_modifiers:
		var modifier: Dictionary = defense_modifiers[modifier_key]
		var values = modifier.get("count_delta_by_enemy", {})
		if not values is Dictionary:
			continue
		for enemy_id_value in values:
			var enemy_id := str(enemy_id_value)
			result["%s:%s" % [str(modifier_key), enemy_id]] = int(values[enemy_id_value])
	return result

func _modifier_enemy_int(modifier: Dictionary, key: String, enemy_id: String) -> int:
	var values: Dictionary = modifier.get(key, {})
	return int(values.get(enemy_id, 0))

func _modifier_enemy_float(modifier: Dictionary, key: String, enemy_id: String) -> float:
	var values: Dictionary = modifier.get(key, {})
	return float(values.get(enemy_id, 0.0))

func tick(delta: float) -> Array:
	elapsed += delta
	var ready: Array = []
	while next_index < schedule.size() and elapsed >= float(schedule[next_index]["time"]):
		ready.append(schedule[next_index])
		next_index += 1
	return ready

func is_done() -> bool:
	return next_index >= schedule.size()


func _reduce_total_count(multiplier: float, protected_ids: Array = []) -> void:
	if multiplier >= 1.0 or schedule.is_empty():
		return
	var protected: Array = []
	var candidates: Array = []
	for entry in schedule:
		var id := str(entry.get("enemy_id", ""))
		if id in protected_ids or bool(DataRegistry.enemies.get(id, {}).get("boss", false)):
			protected.append(entry)
		else:
			candidates.append(entry)
	var target := maxi(protected.size(), maxi(1, roundi(schedule.size() * maxf(0.0, multiplier))))
	var keep := mini(candidates.size(), target - protected.size())
	# Spread removals over the entire day, including single-enemy wave rows.
	schedule = protected
	for i in range(keep):
		schedule.append(candidates[int(floor(float(i) * candidates.size() / keep))])
