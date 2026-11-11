extends RefCounted
## Derived facility effects. Saves retain levels and spending, not these values.
static var catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/facility_growth.json"))

static func text(key: String, locale: String = "") -> String:
	var row: Dictionary=catalog.text.get(key,{})
	return str(row.get(LanguageSettings.locale if locale=="" else locale,row.get("en",key)))

static func spike_damage(stage: int) -> int:
	var row: Dictionary=catalog.traps.spikes
	return roundi(float(row.damage)*float(row.stage_scale[clampi(stage-1,0,row.stage_scale.size()-1)]))

static func effects(s: Dictionary, b: Dictionary) -> Dictionary:
	var result: Dictionary={"radius":0.0}
	for key in catalog.facilities.get(str(b.get("kind","")),{}):
		var values: Array=catalog.facilities[b.kind][key]
		result[key]=float(values[clampi(int(b.get("level",1))-1,0,values.size()-1)])
	var stage: Dictionary={}
	for rule in s.get("stage_rules",{}).values():
		if int(rule.index)==int(s.get("stage",1)): stage=rule; break
	if b.get("kind")=="barracks":
		result.attack_bonus*=float(stage.get("barracks_power_scale",1.0))
		result.damage_reduction*=float(stage.get("barracks_power_scale",1.0))
	elif b.get("kind")=="recovery_nest": result.heal_fraction*=float(stage.get("recovery_power_scale",1.0))
	elif b.get("kind")=="watchtower":
		for key in ["damage_bonus","slow_fraction","range_bonus"]: result[key]*=float(stage.get("watch_power_scale",1.0))
	elif b.get("kind")=="ward_core": result["local_multiplier"]=(1.0-result.local_reduction)*float(stage.get("ward_damage_taken_scale",1.0))
	return result

static func percent(value: float) -> String:
	return str(snappedf(value*100.0,0.1))

static func description(s: Dictionary, b: Dictionary, locale: String = "") -> Array[String]:
	var e:=effects(s,b)
	var line:=text(str(b.kind),locale)
	match str(b.kind):
		"barracks": line=line % [percent(e.attack_bonus),percent(e.damage_reduction)]
		"recovery_nest": line=line % percent(e.heal_fraction)
		"watchtower": line=line % [percent(e.slow_fraction),percent(e.damage_bonus),percent(e.range_bonus)]
		"ward_core": line=line % [percent(e.global_reduction),percent(1.0-(1.0-e.global_reduction)*e.local_multiplier)]
	return [text("radius",locale) % float(e.radius),line]

static func enemy_route_cells(s: Dictionary) -> Dictionary:
	# Preview reference routes only. Never changes the battle's roads or AI.
	var grid:=AStarGrid2D.new()
	grid.region=Rect2i(Vector2i.ZERO,s.size); grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN
	grid.update(); grid.fill_solid_region(grid.region,true)
	for c in s.road_cells: grid.set_point_solid(c,false)
	var cells: Dictionary={}
	for b in s.buildings:
		if b.kind not in ["throne","vault","bait_treasure"]: continue
		for door in [s.doors[b.id]]+s.doors[b.id].get("secondary",[]):
			for c in grid.get_id_path(s.doors.entrance.front[0],door.front[0]): cells[c]=true
	return cells

static func trap_warning(s: Dictionary, cell: Vector2i) -> String:
	return "" if enemy_route_cells(s).has(cell) else text("off_route")
