extends RefCounted
## Derived facility effects. Saves retain levels and spending, not these values.
static var catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/facility_growth.json"))

static func text(key: String, locale: String = "") -> String:
	var row: Dictionary=catalog.text.get(key,{})
	return str(row.get(LanguageSettings.locale if locale=="" else locale,row.get("en",key)))

static func spike_damage(stage: int) -> int:
	var row: Dictionary=catalog.traps.spikes
	return roundi(float(row.damage)*float(row.stage_scale[clampi(stage-1,0,row.stage_scale.size()-1)]))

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
