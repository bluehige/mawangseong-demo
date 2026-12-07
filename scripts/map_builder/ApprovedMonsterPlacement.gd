extends RefCounted
## Individual branch-preview defenders. Only an isolated test copy is written.
const Buildings = preload("res://scripts/map_builder/ApprovedPlacement.gd")
const SAVE_PATH := "res://tmp/v130r_step3/copies/placement_test.json"
const ENTRANCE_ROAD_SAFE_DISTANCE := 2
static var COSTS = preload("res://scripts/systems/MonsterFoodService.gd").COSTS
const SUPPORT := ["spore_healer","ghost_housemaid","spider_tailor","curse_doll","crumpled_map"]
const RANGED := ["imp","moon_tracker","bat_courier","candle_wisp","river_frog"]
const TANKS := ["slime","stone_sentinel","armored_beetle","bridge_troll","hollow_armor","glue_snail"]

static func roster(root: Node = null) -> Dictionary:
	var instances: Dictionary = DataRegistry.monster_instances.duplicate(true)
	var species: Dictionary = DataRegistry.monsters
	for id in instances:
		var row: Dictionary = instances[id]
		row["stats"] = species[row.species_id].duplicate(true)
		row["upkeep"] = COSTS[row.species_id]
		if root!=null and root.monster_roster.has(row.species_id): row["display_name"] = root._monster_companion_name(row.species_id)
	return instances

static func available(row: Dictionary, day: int, unlock_all: bool, joined: Array) -> bool:
	return unlock_all or row.instance_id in joined or row.species_id in ["slime","goblin","imp","kobold_scout"]

static func income(stage: int) -> int:
	# This preview's approved map is E, regardless of legacy castle stage=3.
	return [15,23,30,34][clampi(stage-1,0,3)]

static func is_road_target(target: Dictionary) -> bool:
	return target.has("road") and target.road is Array and target.road.size() == 2

static func is_building_defense_cell(layout: Dictionary, c: Vector2i) -> bool:
	for points in layout.get("defense_points", {}).values():
		if c in points:
			return true
	return false

static func road_cell_valid(layout: Dictionary, c: Vector2i) -> bool:
	if not layout.get("road_cells", {}).has(c):
		return false
	if layout.get("water", {}).has(c):
		return false
	if is_building_defense_cell(layout, c):
		return false
	for t in layout.get("traps", []):
		var tc := Vector2i(int(t.cell[0]), int(t.cell[1]))
		if tc == c:
			return false
	var front: Array = layout.get("doors", {}).get("entrance", {}).get("front", [])
	for f in front:
		if absi(c.x - f.x) + absi(c.y - f.y) <= ENTRANCE_ROAD_SAFE_DISTANCE:
			return false
	return true

static func valid_road_cells(layout: Dictionary) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for c in layout.get("road_cells", {}):
		if c is Vector2i and road_cell_valid(layout, c):
			cells.append(c)
	return cells

static func same_target(a: Dictionary, b: Dictionary) -> bool:
	if is_road_target(a) and is_road_target(b):
		return int(a.road[0]) == int(b.road[0]) and int(a.road[1]) == int(b.road[1])
	if is_road_target(a) or is_road_target(b):
		return false
	return str(a.get("building", "")) == str(b.get("building", "")) and int(a.get("slot", -1)) == int(b.get("slot", -1))

static func cell(layout: Dictionary, target: Dictionary) -> Vector2i:
	if is_road_target(target):
		var c := Vector2i(int(target.road[0]), int(target.road[1]))
		return c if road_cell_valid(layout, c) else Vector2i(-999, -999)
	var points: Array = layout.defense_points.get(target.get("building",""),[])
	var index := int(target.get("slot",-1))
	return points[index] if index>=0 and index<points.size() else Vector2i(-999,-999)

static func occupant(assignments: Dictionary, target: Dictionary) -> String:
	for id in assignments:
		if same_target(assignments[id], target): return id
	return ""

static func put(layout: Dictionary, assignments: Dictionary, id: String, target: Dictionary, members: Dictionary, unlocked: Array) -> Dictionary:
	var next := assignments.duplicate(true)
	if not members.has(id) or id not in unlocked: return {"ok":false,"assignments":next}
	if target.is_empty(): next.erase(id); return {"ok":true,"assignments":next}
	var normalized := {"road": [int(target.road[0]), int(target.road[1])]} if is_road_target(target) else target.duplicate()
	if cell(layout,normalized)==Vector2i(-999,-999): return {"ok":false,"assignments":next}
	var other := occupant(next,normalized)
	var old: Dictionary = next.get(id,{})
	if other!="" and other!=id:
		if old.is_empty(): next.erase(other)
		else: next[other] = old.duplicate()
	next[id] = normalized
	return {"ok":true,"assignments":next}

static func upkeep(assignments: Dictionary, members: Dictionary) -> int:
	var total := 0
	for id in assignments:
		if members.has(id): total += int(members[id].upkeep)
	return total

static func preferences(species: String, grade: String = "", day: int = 0) -> Array:
	# A small final guard prevents every recommended defender fighting at the gate.
	if species=="rat_union" and grade=="F" and day>=5: return ["throne","barracks","vault","bait_treasure"]
	if species=="river_frog" and grade=="E": return ["barracks","watchtower","throne","ward_core"]
	if species=="rat_union" and grade in ["E","D","C"]: return ["barracks","vault","bait_treasure","throne"]
	if species=="imp": return ["throne","watchtower","ward_core","barracks"]
	if species=="crumpled_map": return ["throne","ward_core","recovery_nest","barracks"]
	if species in TANKS: return ["barracks","entrance","ward_core","throne","vault"]
	if species in RANGED: return ["watchtower","throne","ward_core","barracks"]
	if species in SUPPORT: return ["recovery_nest","ward_core","throne","barracks"]
	if species=="rat_union": return ["vault","bait_treasure","barracks"]
	if species=="hollow_armor": return ["throne","ward_core","barracks"]
	if species=="mole_digger": return ["ward_core","barracks","throne"]
	if species=="mimic_porter": return ["bait_treasure","vault","barracks"]
	return ["barracks","vault","bait_treasure","throne"]

static func auto_place(layout: Dictionary, members: Dictionary, unlocked: Array, limit: int) -> Dictionary:
	var next := {}; var spent := 0
	# The first campaign has no guaranteed stone sentinel. Reserve two guards
	# from the companions actually present, before the two ranged/support slots.
	var core_guards: Array = []
	if layout.get("grade","") in ["E","D","C"]:
		var guard_order := ["slime","stone_sentinel","bridge_troll","hollow_armor","glue_snail","armored_beetle"]
		# South siege squads require the trained slime's shield and interception.
		if layout.get("grade","")=="C": guard_order = ["bridge_troll","slime","stone_sentinel","hollow_armor","armored_beetle","glue_snail"]
		for species in guard_order:
			for id in unlocked:
				if members.has(id) and members[id].species_id==species:
					core_guards.append(species); break
			if core_guards.size()==2: break
	# Cover tank/ranged/healer/decoy roles before filling remaining roster order.
	var roster_order: Array = members.keys()
	var order := roster_order.duplicate()
	var first := ["slime","imp","spore_healer","mimic_porter"]
	if layout.get("grade","")=="F" and int(layout.get("day",0))>=5: first = ["slime","imp","crumpled_map","rat_union","spore_healer","mimic_porter"]
	if layout.get("grade","") in ["E","D","C"]: first = core_guards+["imp","crumpled_map","spore_healer","mimic_porter"]
	order.sort_custom(func(a,b):
		var pa: int = first.find(members[a].species_id); var pb: int = first.find(members[b].species_id)
		if pa<0: pa = first.size()
		if pb<0: pb = first.size()
		return pa<pb or (pa==pb and roster_order.find(a)<roster_order.find(b)))
	for id in order:
		var row: Dictionary = members[id]
		if id not in unlocked or spent+row.upkeep>limit: continue
		var placed := false
		var preferred := preferences(row.species_id,str(layout.get("grade","")),int(layout.get("day",0)))
		# Guard the larger final apron with two durable defenders, retaining the
		# imp/map support pair. C divides that quartet between independent doors.
		if row.species_id in core_guards: preferred = ["throne","barracks","ward_core","recovery_nest","vault"]
		for kind in preferred:
			var candidates: Array=layout.buildings.filter(func(b): return b.kind==kind)
			if layout.get("grade","") in ["D","C"]:
				# A newly purchased rear site must receive defenders too.
				candidates.sort_custom(func(a,b):
					var ac := 0; var bc := 0
					for target in next.values():
						if target.building==a.id: ac+=1
						if target.building==b.id: bc+=1
					if ac!=bc: return ac<bc
					return layout.buildings.find(a)<layout.buildings.find(b))
			for b in candidates:
				var slots: Array = range(layout.defense_points[b.id].size())
				# Front line tanks face the entrance, ranged defenders use rear slots.
				slots.sort_custom(func(a,b_index):
					if layout.get("grade","")=="C" and b.kind=="throne":
						var a_port: int = int(a)/2; var b_port: int = int(b_index)/2
						var counts := [0,0]
						for target in next.values():
							if target.building==b.id: counts[int(target.slot)/2] += 1
						if counts[a_port]!=counts[b_port]: return counts[a_port]<counts[b_port]
						if a_port!=b_port: return a_port<b_port
						return a%2>b_index%2 if row.species_id in RANGED or row.species_id in SUPPORT else a%2<b_index%2
					var pa: Vector2i = layout.defense_points[b.id][a]; var pb: Vector2i = layout.defense_points[b.id][b_index]
					return pa.x>pb.x if row.species_id in RANGED else pa.x<pb.x)
				for slot in slots:
					var target := {"building":b.id,"slot":slot}
					if occupant(next,target)!="": continue
					next[id] = target; spent += int(row.upkeep); placed = true; break
				if placed: break
			if placed: break
	return next

static func recommend(layout: Dictionary, members: Dictionary, unlocked: Array, limit: int, progression: Dictionary) -> Dictionary:
	if layout.get("grade","")!="C" or int(layout.get("day",0))!=30:
		return auto_place(layout,members,unlocked,limit)
	# The last siege needs mutually supporting anchors rather than isolated
	# watchtower/recovery defenders. Retain both throne guards and use only
	# companions actually owned by this campaign, ranked by their earned level.
	var owned: Array=unlocked.filter(func(id): return progression.has(members[id].species_id))
	var ranked: Array=owned.duplicate()
	ranked.sort_custom(func(a,b):
		var la := int(progression[members[a].species_id].level)
		var lb := int(progression[members[b].species_id].level)
		return la>lb or (la==lb and members.keys().find(a)<members.keys().find(b)))
	var trained := {}
	for id in ranked: trained[id]=members[id]
	var restricted: Dictionary=layout.duplicate(true)
	var slots := {}
	for building in restricted.defense_points:
		var kind: String=Buildings.building(layout,building).kind
		slots[building]=range(restricted.defense_points[building].size()) if kind in ["barracks","ward_core","throne"] else []
		if slots[building].is_empty(): restricted.defense_points[building]=[]
	var assigned := auto_place(restricted,trained,owned,limit)
	var remaining := owned.filter(func(id): return not assigned.has(id))
	remaining.sort_custom(func(a,b):
		var la := int(progression[members[a].species_id].level)
		var lb := int(progression[members[b].species_id].level)
		return la>lb if la!=lb else str(a)<str(b))
	for id in remaining:
		if upkeep(assigned,members)+int(members[id].upkeep)>limit: continue
		var placed := false
		for building in slots:
			var used := 0
			for target in assigned.values():
				if target.building==building: used+=1
			if used>=int(Buildings.building(layout,building).capacity): continue
			for slot in slots[building]:
				var target := {"building":building,"slot":slot}
				if occupant(assigned,target)!="": continue
				var result := put(layout,assigned,id,target,members,owned)
				assigned=result.assignments; placed=true; break
			if placed: break
	return assigned

static func sanitize(layout: Dictionary, assignments: Dictionary, members: Dictionary) -> Dictionary:
	var clean := {}; var used := {}
	for id in assignments:
		if not members.has(id) or not assignments[id] is Dictionary: continue
		var point := cell(layout,assignments[id])
		if point==Vector2i(-999,-999) or used.has(point): continue
		used[point] = true
		if is_road_target(assignments[id]):
			clean[id] = {"road":[point.x,point.y]}
		else:
			clean[id] = {"building":str(assignments[id].building),"slot":int(assignments[id].slot)}
	return clean

static func save_copy(layout: Dictionary, assignments: Dictionary, path: String = SAVE_PATH) -> Error:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if file==null: return FileAccess.get_open_error()
	file.store_string(JSON.stringify({"schema":"v130r_step3_1","layout":Buildings.snapshot(layout),"defenders":assignments},"\t")); file.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))

static func load_copy(baseline: Dictionary, members: Dictionary, path: String = SAVE_PATH) -> Dictionary:
	var result := {"layout":baseline,"defenders":{}}
	if not FileAccess.file_exists(path): return result
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or data.get("schema","")!="v130r_step3_1": return result
	var layout := Buildings.restore(data.get("layout",{}),baseline)
	if not layout.get("ok",false): return result
	return {"layout":layout,"defenders":sanitize(layout,data.get("defenders",{}),members)}
