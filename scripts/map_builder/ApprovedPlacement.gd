extends RefCounted
## Pure branch-only placement model. Never writes campaign state or user saves.
const Layout = preload("res://scripts/map_builder/ApprovedMapLayout.gd")
const Roads = preload("res://scripts/map_builder/AutoRoadBuilder.gd")
const Defense = preload("res://scripts/map_builder/DefenseLayout.gd")
const Effects = preload("res://scripts/systems/FacilityGrowth.gd")
const SIZE := Vector2i(32,18)
const FIXED := ["entrance","throne","vault"]
const TRAP_KINDS := ["spikes","sticky","push_pad","blast_mine","fear_statue"]
const ROLES := {"watchtower":"watch_post","bait_treasure":"treasure","recovery_nest":"recovery","barracks":"barracks","ward_core":"ward_core"}
const NAMES := {"watchtower":"map.watchtower","bait_treasure":"map.decoy_treasury","recovery_nest":"map.recovery_nest","barracks":"map.barracks","ward_core":"map.ward_core","entrance":"map.entrance","throne":"map.throne","vault":"map.vault","spikes":"map.spike_trap","sticky":"map.sticky_trap","push_pad":"map.push_pad_trap","blast_mine":"map.blast_mine_trap","fear_statue":"map.fear_statue_trap"}
const SAVE_PATH := "res://tmp/v130r_step2/copies/layout_test.json"

static func is_trap(kind: String) -> bool:
	return kind in TRAP_KINDS

static func enabled() -> bool:
	return bool(ProjectSettings.get_setting("debug/approved_map_step2",false))

static func initial(game: Node, grade: String = "E") -> Dictionary:
	var plan := Layout.read(grade)
	var state := {"grade":grade,"size":Vector2i(plan.size[0],plan.size[1]),"buildings":[],"traps":[],"decorations":[],"water":{},"catalog":{},"stage":1 if grade=="F" else 3,"day":1 if grade=="F" else 7,"resources":{"gold":1245,"mana":320,"food":18},"serial":0}
	if grade == "F" and GameState.difficulty != "normal":
		for key in state.resources:
			state.resources[key] = GameState.Difficulty.amount(int(state.resources[key]), GameState.difficulty, "starting_resources")
	state["stage_rules"] = JSON.parse_string(FileAccess.get_file_as_string("res://data/castle_evolution_stages.json"))
	state["plan_defense"] = {}
	for t in plan.traps: state.traps.append({"kind":str(t.kind),"cell":[int(t.cell[0]),int(t.cell[1])]})
	for c in Layout.cells(plan,"~B"): state.water[c] = true
	for id in ROLES:
		var definition: Dictionary = game._facility_base_definition(ROLES[id])
		var side := 3 if id in ["watchtower","bait_treasure"] else 5
		state.catalog[id] = {"name":NAMES[id],"size":Vector2i(side,side),"capacity":int(definition.get("max_monsters",1)),"cost":definition.get("cost",{}).duplicate(),"unique":ROLES[id] in game.UNIQUE_FACILITIES,"stage":3 if id=="ward_core" else 1,"aura":Defense.AURA.get(ROLES[id],0.0)}
		state.catalog[id].cost.erase("food")
		for stage in state.stage_rules.values():
			if ROLES[id] in stage.unlocked_facilities:
				state.catalog[id].stage = int(stage.index); break
	# Keep the established 40/60 prices: one early wave's gold buys a spike,
	# while reusable crowd control costs 50% more. Stage-5 tuning is separate.
	for id in TRAP_KINDS:
		state.catalog[id] = {"name":NAMES[id],"size":Vector2i.ONE,"capacity":0,"cost":{"gold":int(Effects.catalog.traps[id].gold)},"unique":false,"stage":1,"aura":0.0}
	for b in plan.buildings:
		var r: Array = b.rect
		var kind: String = b.get("kind",b.id)
		var cap := int(state.catalog.get(kind,{}).get("capacity",0))
		if grade in ["D","C"] and not b.fixed: cap += 2 if grade=="D" else 3
		if b.id=="throne": cap = 4
		if b.id=="vault": cap = 2
		var row := {"id":b.id,"kind":kind,"rect":Rect2i(r[0],r[1],r[2],r[3]),"fixed":b.fixed,"capacity":cap,"aura":float(state.catalog.get(kind,{}).get("aura",0.0)),"level":1,"preferred":b.door,"paid":{},"payment_recorded":true,"free_initial":true}
		if grade in ["D","C"]:
			row["capacity_bonus"] = 0 if b.fixed else 2 if grade=="D" else 3
			row["plan_site_id"] = b.id
		if b.has("defense_cells"):
			var points: Array = []
			for c in b.defense_cells: points.append(Vector2i(c[0],c[1]))
			state.plan_defense[b.id] = {"rect":row.rect,"cells":points,"front":b.get("door_outside",[]),"side":b.door,"kind":kind,"secondary":b.get("secondary_doors",[])}
		if b.fixed:
			row["socket_front"] = []
			for c in b.get("door_outside",[[3,8],[3,9]]): row.socket_front.append([int(c[0]),int(c[1])])
		state.buildings.append(row)
	if grade in ["D","C"]:
		state["door_goal_center"] = bool(plan.get("door_goal_center",false))
		state["branch_routes"] = bool(plan.get("branch_routes",false))
		state.stage = 3 if grade=="D" else 4
		state.day = 20 if grade=="D" else 27
		state["plan_roads"] = {}
		for c in Layout.cells(plan,"=BXm"): state.plan_roads[c] = true
	return rebuild(state)

static func inside(c: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO,SIZE).has_point(c)

static func dimensions(s: Dictionary) -> Vector2i:
	return s.get("size",SIZE)

static func occupied(rows: Array) -> Dictionary:
	var result := {}
	for b in rows:
		for x in range(b.rect.position.x,b.rect.end.x):
			for y in range(b.rect.position.y,b.rect.end.y): result[Vector2i(x,y)] = b.id
	return result

static func candidates(row: Dictionary) -> Array:
	var result := Defense.candidates(row)
	# Match the approved pair tie-break: for odd sizes use the lower pair.
	# Defense.candidates already chooses floor((length-2)/2).
	result.sort_custom(func(a,b): return a.side==row.get("preferred","") and b.side!=row.get("preferred",""))
	return result

static func clear_anchors(state: Dictionary, occ: Dictionary) -> Dictionary:
	var clear := {}
	for y in range(dimensions(state).y-1):
		for x in range(dimensions(state).x-1):
			var a := Vector2i(x,y)
			var valid := true
			for d in Roads.footprint_offsets():
				if occ.has(a+d): valid = false; break
			if valid: clear[a] = true
	return clear

static func rebuild(source: Dictionary) -> Dictionary:
	var s := source.duplicate(true)
	for b in s.buildings:
		if Effects.catalog.facilities.has(b.kind): b.aura=Effects.effects(s,b).radius
	s.merge({"ok":false,"errors":[],"road_cells":{},"anchor_network":{},"doors":{},"paths":[],"bridges":{},"defense_points":{},"influence":{}},true)
	var occ := occupied(s.buildings)
	for i in range(s.buildings.size()):
		var b: Dictionary = s.buildings[i]
		if not Rect2i(Vector2i.ZERO,dimensions(s)).encloses(b.rect): s.errors.append(LanguageSettings.text("map.outside_castle_grounds"))
		for prior in s.buildings.slice(0,i):
			if b.rect.intersects(prior.rect): s.errors.append(LanguageSettings.text("map.overlaps_a_facility"))
		for c in occ:
			if occ[c]==b.id and s.water.has(c): s.errors.append(LanguageSettings.text("map.on_a_waterway"))
	if not s.errors.is_empty(): return s
	if s.get("grade","E") in ["D","C"]: return rebuild_dc(s,occ)
	var clear := clear_anchors(s,occ)
	var fixed := {}
	var ids := {}
	for b in s.buildings:
		if ids.has(b.id): s.errors.append(LanguageSettings.text("map.duplicate_facility_id")); return s
		ids[b.id] = true
		if b.fixed:
			var front: Array = []
			for pair in b.socket_front: front.append(Vector2i(pair[0],pair[1]))
			var direction: Vector2i = {"N":Vector2i.UP,"E":Vector2i.RIGHT,"S":Vector2i.DOWN,"W":Vector2i.LEFT}[b.preferred]
			var a: Vector2i = front[0]
			if b.preferred in ["N","W"]: a += direction
			s.doors[b.id] = {"id":b.id,"side":b.preferred,"front":front,"cells":[front[0]-direction,front[1]-direction],"anchor":a}
			fixed[b.id] = b
	if fixed.size()!=3: s.errors.append(LanguageSettings.text("map.required_fixed_facility_missing")); return s
	# Deterministic grade-E trunk. Derive its junction from the water cuts and
	# fixed door sockets, not from the approved cached road cells or draw list.
	var cuts: Array = []
	for x in range(dimensions(s).x):
		if s.water.has(Vector2i(x,0)) and (x==0 or not s.water.has(Vector2i(x-1,0))): cuts.append(x)
	var is_f: bool = s.get("grade","E")=="F"
	if cuts.size()!=(1 if is_f else 2): s.errors.append(LanguageSettings.text("map.invalid_waterway_for_this_grade")); return s
	var junction_x: int = int(cuts[0])-4 if is_f else (int(cuts[0])+int(cuts[1]))/2
	var entry: Vector2i = s.doors.entrance.anchor
	var joint := Vector2i(junction_x,entry.y)
	var paths := [Defense.line(entry,joint)]
	if is_f:
		joint.y = 7
		paths = [Defense.line(entry,Vector2i(entry.x,7)),Defense.line(Vector2i(entry.x,7),joint)]
	for id in ["throne","vault"]:
		var target: Vector2i = s.doors[id].anchor
		if id=="throne": target += Vector2i.RIGHT
		paths.append(Defense.line(joint,Vector2i(junction_x,target.y)))
		paths.append(Defense.line(Vector2i(junction_x,target.y),target))
	for path in paths:
		for a in path:
			if not clear.has(a): s.errors.append(LanguageSettings.text("map.main_route_from_gate_to_throne_or_vault_blocked")); return s
		Roads._add_path(path,s.anchor_network,s.road_cells)
		s.paths.append({"id":"main","anchors":path})
	for b in s.buildings:
		if b.fixed: continue
		var goals := {}
		for a in s.anchor_network:
			if clear.has(a): goals[a] = true
		var best := {}
		var best_cost := 2147483647
		for d in candidates(b):
			if not clear.has(d.anchor): continue
			var path := Roads.defense_search(d.anchor,goals,clear,s.anchor_network,occ)
			if path.is_empty(): continue
			var cost := 0
			for j in range(path.size()):
				cost += 6 if s.anchor_network.has(path[j]) else 10
				if j>1 and path[j]-path[j-1]!=path[j-1]-path[j-2]: cost += 60
			if cost<best_cost:
				best = {"door":d,"path":path}; best_cost = cost
			if d.side==b.preferred: break
		if best.is_empty(): s.errors.append(LanguageSettings.text("map.cannot_connect_a_two_tile_path_from_the_door")); return s
		s.doors[b.id] = best.door
		Roads._add_path(best.path,s.anchor_network,s.road_cells)
		s.paths.append({"id":b.id,"anchors":best.path})
	s.bridges = bridge_cells(s.road_cells,s.water)
	assign_defenders(s,occ)
	# A trap cannot silently disappear when moving a building reroutes its road.
	for trap in s.traps:
		var c := Vector2i(trap.cell[0],trap.cell[1])
		if not s.road_cells.has(c) or s.water.has(c): s.errors.append(LanguageSettings.text("map.trap_has_lost_its_road")+str(c))
	s.errors.append_array(validate_routes(s))
	s.ok = s.errors.is_empty()
	return s

static func plan_site(s: Dictionary, b: Dictionary) -> Dictionary:
	for id in s.get("plan_defense",{}):
		var hint: Dictionary = s.plan_defense[id]
		if hint.kind==b.kind and hint.rect==b.rect: return hint
	return {}

static func door_from_front(id: String, side: String, pairs: Array) -> Dictionary:
	var front: Array = []
	for c in pairs: front.append(Vector2i(c[0],c[1]))
	var direction: Vector2i = {"N":Vector2i.UP,"E":Vector2i.RIGHT,"S":Vector2i.DOWN,"W":Vector2i.LEFT}[side]
	var anchor: Vector2i = front[0]+(direction if side in ["N","W"] else Vector2i.ZERO)
	return {"id":id,"side":side,"front":front,"cells":[front[0]-direction,front[1]-direction],"anchor":anchor}

static func rebuild_dc(s: Dictionary, occ: Dictionary) -> Dictionary:
	# The approved width-two network is the permanent trunk; moved facilities
	# attach dynamically with the same anchor search used by F/E.
	var clear := clear_anchors(s,occ)
	for a in clear.keys():
		for d in Roads.footprint_offsets():
			if s.water.has(a+d) and not s.plan_roads.has(a+d): clear.erase(a); break
	s.road_cells = s.plan_roads.duplicate()
	for c in s.road_cells:
		if occ.has(c): s.errors.append(LanguageSettings.text("map.facility_blocks_the_main_route")); return s
	for a in clear:
		var full := true
		for d in Roads.footprint_offsets():
			if not s.road_cells.has(a+d): full = false
		if full: s.anchor_network[a] = true
	for b in s.buildings:
		var hint := plan_site(s,b)
		if not hint.is_empty():
			var door := door_from_front(b.id,hint.side,hint.front)
			door["secondary"] = []
			for extra in hint.secondary: door.secondary.append(door_from_front(b.id,extra.side,extra.front))
			s.doors[b.id] = door
			continue
		var best := {}
		for d in candidates(b):
			if not clear.has(d.anchor): continue
			var path := Roads.defense_search(d.anchor,s.anchor_network,clear,s.anchor_network,occ)
			if path.is_empty(): continue
			if best.is_empty() or path.size()<best.path.size(): best = {"door":d,"path":path}
			if d.side==b.preferred: break
		if best.is_empty(): s.errors.append(LanguageSettings.text("map.cannot_connect_a_two_tile_path_from_the_door_50")+b.id); return s
		s.doors[b.id] = best.door
		Roads._add_path(best.path,s.anchor_network,s.road_cells)
	s.bridges = bridge_cells(s.road_cells,s.water)
	assign_defenders(s,occ)
	for trap in s.traps:
		var c := Vector2i(trap.cell[0],trap.cell[1])
		if not s.road_cells.has(c) or s.water.has(c): s.errors.append(LanguageSettings.text("map.trap_has_lost_its_road")+str(c))
	s.errors.append_array(validate_routes(s))
	s.ok = s.errors.is_empty()
	return s

static func bridge_cells(roads: Dictionary, water: Dictionary) -> Dictionary:
	var result := {}
	for c in roads:
		if water.has(c):
			# A water column is crossed in x (screen up-right), a water row in y.
			result[c] = "x" if water.has(Vector2i(c.x,0)) else "y"
	return result

static func assign_defenders(s: Dictionary, occ: Dictionary) -> void:
	var used := {}
	for b in s.buildings:
		var d: Dictionary = s.doors[b.id]
		var dc: bool = s.get("grade","E") in ["D","C"]
		var wanted: Array = []
		var a: Vector2i = d.anchor
		if b.kind=="throne": a += Vector2i.RIGHT
		if d.side in ["N","S"]:
			for dy in range(3):
				for dx in range(2): wanted.append(a+Vector2i(dx,dy))
		elif b.capacity==1: wanted.append(d.front[1])
		else: wanted.append_array(d.front)
		var options: Array = s.road_cells.keys()
		options.sort_custom(func(c,e):
			var cd: int = Defense.manhattan(c,a)
			var ed: int = Defense.manhattan(e,a)
			return cd<ed or (cd==ed and (c.y<e.y or (c.y==e.y and c.x<e.x))))
		wanted.append_array(options)
		# Claude's F m cells are authoritative for facilities at their plan sites.
		# Relocated/new buildings continue to use the common dynamic door rule.
		var hint: Dictionary = s.get("plan_defense",{}).get(b.kind,{})
		if s.get("grade","E")=="F" and not hint.is_empty() and b.rect==hint.rect:
			wanted = hint.cells+wanted
		var space := int(b.capacity)
		if dc:
			hint = plan_site(s,b)
			if not hint.is_empty():
				wanted = hint.cells.duplicate(); space = mini(space,wanted.size())
			else:
				wanted = wanted.filter(func(c): return d.front.any(func(p): return Defense.manhattan(c,p)<=1))
				var local: Array = []
				for c in wanted:
					if c not in local and not used.has(c) and not occ.has(c) and not s.water.has(c) and s.road_cells.has(c): local.append(c)
				wanted = local; space = mini(space,local.size())
				if b.capacity>0 and space==0: s.errors.append(LanguageSettings.text("map.not_enough_defense_space_at_the_door"))
		var points: Array = []
		for c in wanted:
			if points.size()>=space: break
			if used.has(c) or occ.has(c) or s.water.has(c) or not s.road_cells.has(c): continue
			used[c] = true; points.append(c)
		s.defense_points[b.id] = points
		if points.size()!=space: s.errors.append(LanguageSettings.text("map.not_enough_defender_posts"))
		var aura: Array = []
		var center: Vector2 = Vector2(b.rect.get_center())
		for y in range(dimensions(s).y):
			for x in range(dimensions(s).x):
				var c := Vector2i(x,y)
				if b.aura>0 and Vector2(c).distance_to(center)<=b.aura and not s.water.has(c): aura.append(c)
		s.influence[b.id] = aura

static func validate_routes(s: Dictionary) -> Array:
	var reached := {}
	var todo: Array = [s.doors.entrance.front[0]]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if reached.has(c) or not s.road_cells.has(c): continue
		reached[c] = true
		for d in Roads.DIRS: todo.append(c+d)
	var errors: Array = []
	for id in s.doors:
		for c in s.doors[id].front:
			if not reached.has(c): errors.append(LanguageSettings.text("map.disconnected_door_or_main_route")+id)
		for extra in s.doors[id].get("secondary",[]):
			for c in extra.front:
				if not reached.has(c): errors.append(LanguageSettings.text("map.disconnected_secondary_door")+id)
	if reached.size()!=s.road_cells.size(): errors.append(LanguageSettings.text("map.disconnected_road"))
	if s.get("grade","")=="C":
		var final_reached := {}; var final_todo: Array = [s.doors.throne.front[0]]
		while not final_todo.is_empty():
			var c: Vector2i = final_todo.pop_back()
			if c.x<38 or final_reached.has(c) or not s.road_cells.has(c): continue
			final_reached[c] = true
			for direction in Roads.DIRS: final_todo.append(c+direction)
		for d in s.doors.throne.get("secondary",[]):
			for c in d.front:
				if final_reached.has(c): errors.append(LanguageSettings.text("map.grade_c_needs_separate_final_approaches"))
	return errors

static func building(s: Dictionary, id: String) -> Dictionary:
	for b in s.buildings:
		if b.id==id: return b
	return {}

static func can_pay(s: Dictionary, cost: Dictionary) -> bool:
	for resource in cost:
		if int(s.resources.get(resource,0))<int(cost[resource]): return false
	return true

static func pay(s: Dictionary, cost: Dictionary, signum: int = -1) -> void:
	for resource in cost: s.resources[resource] = int(s.resources.get(resource,0))+int(cost[resource])*signum

static func construction_cost(s: Dictionary, kind: String) -> Dictionary:
	# Keep catalog prices unscaled: legacy free-grant migration subtracts them.
	return GameState.Difficulty.facility_cost(s.catalog[kind].cost,GameState.difficulty,int(s.day))

static func preview(s: Dictionary, kind: String, origin: Vector2i, moving: String = "") -> Dictionary:
	var candidate := s.duplicate(true)
	var rule: Dictionary = s.catalog[kind]
	var cost := construction_cost(s,kind)
	if moving=="":
		if s.stage<int(rule.stage): return {"ok":false,"errors":[LanguageSettings.text("map.castle_stage_not_unlocked")]}
		if not can_pay(s,cost): return {"ok":false,"errors":[LanguageSettings.text("map.not_enough_resources")]}
		if is_trap(kind):
			if not s.road_cells.has(origin) or s.water.has(origin): return {"ok":false,"errors":[LanguageSettings.text("map.place_only_on_dry_roads")]}
			for t in s.traps:
				if Vector2i(t.cell[0],t.cell[1])==origin: return {"ok":false,"errors":[LanguageSettings.text("map.overlaps_a_trap")]}
			candidate.traps.append({"cell":[origin.x,origin.y],"kind":kind})
			pay(candidate,cost)
			return rebuild(candidate)
		if construction_count(s)>=int(stage_rule(s).get("area_room_count",construction_count(s)+1)):
			return {"ok":false,"errors":[LanguageSettings.text("map.building_limit_for_this_stage_reached")]}
		if rule.unique:
			var maximum := 2 if s.get("grade","") in ["D","C"] and kind=="bait_treasure" or s.get("grade","")=="C" and kind=="recovery_nest" else 1
			var count := 0
			for b in s.buildings:
				if b.kind==kind: count += 1
			if count>=maximum: return {"ok":false,"errors":[LanguageSettings.text("map.unique_facility_move_it_from_the_radial_menu")]}
		candidate.serial += 1
		var capacity: int = int(rule.capacity)+int(stage_rule(s).get("facility_capacity_bonus",0))
		var prefix := "_owned_" if s.get("grade","") in ["D","C"] else "_"
		candidate.buildings.append({"id":kind+prefix+str(candidate.serial),"kind":kind,"rect":Rect2i(origin,rule.size),"fixed":false,"capacity":capacity,"aura":rule.aura,"level":1,"preferred":"S","paid":cost.duplicate(),"payment_recorded":true,"free_initial":false})
		candidate.buildings[-1]["capacity_bonus"] = int(stage_rule(s).get("facility_capacity_bonus",0))
		for site_id in s.get("plan_defense",{}):
			var site: Dictionary = s.plan_defense[site_id]
			if site.get("kind","")==kind and site.rect.position==origin: candidate.buildings[-1]["plan_site_id"] = site_id
		pay(candidate,cost)
	else:
		var found := building(candidate,moving)
		if found.is_empty() or found.fixed: return {"ok":false,"errors":[LanguageSettings.text("map.fixed_facility")]}
		found.rect.position = origin
	return rebuild(candidate)

static func construction_count(s: Dictionary) -> int:
	# Entrance, throne and vault are infrastructure, not purchasable facilities.
	return s.buildings.filter(func(row): return row.kind not in FIXED).size()

static func refund(b: Dictionary, s: Dictionary) -> Dictionary:
	var result := {}
	var spent := effective_paid(b,s)
	for resource in spent: result[resource] = int(spent[resource])/2
	return result

static func initial_grant(b: Dictionary, s: Dictionary) -> bool:
	if b.has("free_initial"): return bool(b.free_initial)
	# Initial authored IDs survive movement and castle expansion. Purchased
	# buildings use serial IDs (or _owned_ IDs in D/C), not bare kind IDs.
	if str(b.id)==str(b.kind): return true
	# Serial purchase IDs from F/E can coincide with D/C authored site IDs.
	# The campaign serial is authoritative for those pre-marker purchases.
	var suffix:=str(b.id).trim_prefix(str(b.kind)+"_")
	if suffix.is_valid_int() and int(suffix)>0 and int(suffix)<=int(s.get("serial",0)):
		var serial_taken_elsewhere:=false
		for other in s.get("legacy_serial_owners",s.buildings):
			if str(other.id)!=str(b.id) and str(other.id).get_slice("_",str(other.id).get_slice_count("_")-1)==suffix:
				serial_taken_elsewhere=true; break
		if not serial_taken_elsewhere: return false
	for original in Layout.read(str(s.get("grade","E"))).buildings:
		if str(b.id)==str(original.id) and str(b.kind)==str(original.get("kind",original.id)): return true
	return false

static func effective_paid(b: Dictionary, s: Dictionary) -> Dictionary:
	var spent := integer_values(b.get("paid",{}))
	if not bool(b.get("payment_recorded",false)) and initial_grant(b,s):
		for key in s.catalog.get(b.kind,{}).get("cost",{}):
			spent[key]=maxi(0,int(spent.get(key,0))-int(s.catalog[b.kind].cost[key]))
	return spent

static func dismantle(s: Dictionary, id: String) -> Dictionary:
	var b := building(s,id)
	if b.is_empty() or b.fixed: return {"ok":false,"errors":[LanguageSettings.text("map.fixed_facility")]}
	var next := s.duplicate(true)
	next.buildings = next.buildings.filter(func(row): return row.id!=id)
	pay(next,refund(b,s),1)
	return rebuild(next)

static func upgrade_cost(s: Dictionary, b: Dictionary) -> Dictionary:
	var days = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign_days.json"))
	var base: Dictionary = days.get("day_7",{}).get("facility_upgrade_cost",{"gold":90,"mana":30})
	return GameState.Difficulty.facility_cost({"gold":int(base.get("gold",90))*int(b.level),"mana":int(base.get("mana",30))*int(b.level)},GameState.difficulty,int(s.day))

static func upgrade(s: Dictionary, id: String) -> Dictionary:
	var b := building(s,id)
	var cap: int = int(stage_rule(s).get("facility_level_cap",2))
	if b.is_empty() or b.fixed or b.level>=cap or s.day<7: return {"ok":false,"errors":[LanguageSettings.text("map.upgrade_limit_reached")]}
	var cost := upgrade_cost(s,b)
	if not can_pay(s,cost): return {"ok":false,"errors":[LanguageSettings.text("map.not_enough_resources")]}
	var next := s.duplicate(true)
	var row := building(next,id)
	row.paid=effective_paid(row,next); row["free_initial"]=initial_grant(row,next); row["payment_recorded"]=true
	row.level += 1; row.capacity = mini(8,row.capacity+1)
	for key in cost: row.paid[key] = int(row.paid.get(key,0))+int(cost[key])
	pay(next,cost)
	return rebuild(next)

static func stage_rule(s: Dictionary) -> Dictionary:
	for rule in s.stage_rules.values():
		if int(rule.index)==int(s.stage): return rule
	return {}

static func snapshot(s: Dictionary) -> Dictionary:
	var rows: Array = []
	for b in s.buildings:
		var row: Dictionary = b.duplicate(true)
		row.rect = [b.rect.position.x,b.rect.position.y,b.rect.size.x,b.rect.size.y]
		rows.append(row)
	return {"facility_daily":s.get("facility_daily",{}).duplicate(true),"specializations":s.get("specializations",{}).duplicate(true),"food_state":s.get("food_state",{}).duplicate(true),"schema":"v130r_step2_placement_1","grade":s.get("grade","E"),"buildings":rows,"traps":s.traps,"decorations":s.get("decorations",[]).duplicate(true),"resources":s.resources,"stage":s.stage,"day":s.day,"serial":s.serial}

static func restore(data: Variant, baseline: Dictionary) -> Dictionary:
	# Legacy v5/v6 or a campaign JSON has no branch extension: safe baseline.
	if not data is Dictionary or data.get("schema","")!="v130r_step2_placement_1": return baseline.duplicate(true)
	if str(data.get("grade","E"))!=str(baseline.get("grade","E")): return {"ok":false,"errors":[LanguageSettings.text("map.layout_grade_mismatch")]}
	var s := baseline.duplicate(true)
	s.serial=int(data.get("serial",baseline.serial))
	s["facility_daily"]={}
	if data.get("facility_daily") is Dictionary and data.facility_daily.get("days") is Array:
		var days: Array=[]
		if data.facility_daily.get("days") is Array:
			for day in data.facility_daily.days:
				if (day is int or day is float) and int(day)>=1 and int(day)<=30 and int(day) not in days: days.append(int(day))
		s.facility_daily={"days":days}
	s["specializations"] = preload("res://scripts/systems/SpecializationEffects.gd").valid_choices(data.get("specializations",{}))
	if not data.get("buildings") is Array: return {"ok":false,"errors":[LanguageSettings.text("map.invalid_saved_layout_format")]}
	s.buildings = []
	s["legacy_serial_owners"]=data.buildings
	for b in data.buildings:
		if not b is Dictionary or not b.get("rect") is Array or b.rect.size()!=4: return {"ok":false,"errors":[LanguageSettings.text("map.invalid_saved_building_format")]}
		for key in ["id","kind","capacity","aura","level","preferred","paid","fixed"]:
			if not b.has(key): return {"ok":false,"errors":[LanguageSettings.text("map.saved_building_fields_missing")]}
		if b.get("kind","") not in FIXED and not s.catalog.has(b.get("kind","")): return {"ok":false,"errors":[LanguageSettings.text("map.unknown_facility")]}
		var row: Dictionary = b.duplicate(true)
		row.rect = Rect2i(b.rect[0],b.rect[1],b.rect[2],b.rect[3])
		row.capacity = int(b.capacity); row.level = int(b.level); row.aura = float(b.aura)
		if row.has("capacity_bonus"): row.capacity_bonus = int(row.capacity_bonus)
		row.paid = integer_values(b.paid)
		row.paid=effective_paid(row,s); row["free_initial"]=initial_grant(row,s); row["payment_recorded"]=true
		if row.kind in FIXED:
			var original := building(baseline,row.kind)
			if row.rect!=original.rect or not row.fixed: return {"ok":false,"errors":[LanguageSettings.text("map.fixed_facility_changed")]}
			row.socket_front = original.socket_front.duplicate(true)
		else:
			if row.rect.size!=s.catalog[row.kind].size or row.fixed: return {"ok":false,"errors":[LanguageSettings.text("map.invalid_facility_size")]}
		s.buildings.append(row)
	s.erase("legacy_serial_owners")
	for key in ["stage","day","serial"]: s[key] = int(data.get(key,baseline[key]))
	s.resources = integer_values(data.get("resources",baseline.resources))
	if data.has("food_state"):
		s.food_state = preload("res://scripts/systems/MonsterFoodService.gd").migrate(data.food_state,int(s.day))
		s.resources.food = mini(int(s.resources.get("food",0)),preload("res://scripts/systems/MonsterFoodService.gd").capacity(int(s.day)))
	for row in s.buildings: row.paid.erase("food")
	s.traps = []
	for trap in data.get("traps",baseline.traps):
		if not trap is Dictionary or not trap.get("cell") is Array or trap.cell.size()!=2 or not is_trap(str(trap.get("kind",""))): return {"ok":false,"errors":[LanguageSettings.text("map.invalid_saved_trap_format")]}
		var restored: Dictionary = trap.duplicate(true)
		restored.kind = str(trap.kind); restored.cell = [int(trap.cell[0]),int(trap.cell[1])]
		if restored.has("owned_count"): restored.owned_count = int(restored.owned_count)
		s.traps.append(restored)
	s["decorations"] = []
	var decor_rules = preload("res://scripts/map_builder/PlotDecorationRules.gd")
	for dec in data.get("decorations", []):
		if not dec is Dictionary or not dec.get("cell") is Array or dec.cell.size() != 2: continue
		var dec_id := str(dec.get("id", ""))
		if decor_rules.item(dec_id).is_empty(): continue
		s.decorations.append({"id": dec_id, "cell": [int(dec.cell[0]), int(dec.cell[1])], "paid": integer_values(dec.get("paid", {}))})
	return rebuild(s)

static func place_decoration(s: Dictionary, id: String, cell: Vector2i) -> Dictionary:
	var decor_rules = preload("res://scripts/map_builder/PlotDecorationRules.gd")
	var dims := Vector2i(int(s.get("size", SIZE).x), int(s.get("size", SIZE).y))
	if cell.x < 0 or cell.y < 0 or cell.x >= dims.x or cell.y >= dims.y:
		return {"ok": false, "errors": ["outside_bounds"]}
	if s.get("water", {}).has(cell) or s.get("road_cells", {}).has(cell):
		return {"ok": false, "errors": ["invalid_cell"]}
	for b in s.get("buildings", []):
		if b.rect.has_point(cell):
			return {"ok": false, "errors": ["occupied_by_building"]}
	var entries: Array = s.get("decorations", [])
	for d in entries:
		if d is Dictionary and d.get("cell") is Array and d.cell.size() == 2 and Vector2i(int(d.cell[0]), int(d.cell[1])) == cell:
			return {"ok": false, "errors": ["occupied_by_decoration"]}
	var cap_check: Dictionary = decor_rules.can_add_decoration(entries, id)
	if not bool(cap_check.get("ok", false)):
		return {"ok": false, "errors": [str(cap_check.get("reason", "cap_reached"))]}
	var dec_cost: Dictionary = decor_rules.cost(id)
	if not can_pay(s, dec_cost):
		return {"ok": false, "errors": [LanguageSettings.text("map.not_enough_resources")]}
	var next := s.duplicate(true)
	if not next.has("decorations"):
		next["decorations"] = []
	next.decorations.append({"id": id, "cell": [cell.x, cell.y], "paid": dec_cost.duplicate()})
	pay(next, dec_cost)
	return rebuild(next)

static func remove_decoration(s: Dictionary, cell: Vector2i) -> Dictionary:
	var decor_rules = preload("res://scripts/map_builder/PlotDecorationRules.gd")
	var entries: Array = s.get("decorations", [])
	var found_idx := -1
	for i in range(entries.size()):
		var d = entries[i]
		if d is Dictionary and d.get("cell") is Array and d.cell.size() == 2 and Vector2i(int(d.cell[0]), int(d.cell[1])) == cell:
			found_idx = i
			break
	if found_idx < 0:
		return {"ok": false, "errors": ["not_found"]}
	var next := s.duplicate(true)
	var removed: Dictionary = next.decorations[found_idx]
	next.decorations.remove_at(found_idx)
	pay(next, decor_rules.refund(str(removed.get("id", "")), removed.get("paid", {})), 1)
	return rebuild(next)

static func integer_values(data: Dictionary) -> Dictionary:
	var result := {}
	for key in data: result[key] = int(data[key])
	return result

static func save_copy(s: Dictionary) -> Error:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_PATH.get_base_dir()))
	var file := FileAccess.open(SAVE_PATH+".tmp",FileAccess.WRITE)
	if file==null: return FileAccess.get_open_error()
	file.store_string(JSON.stringify(snapshot(s),"\t")); file.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE_PATH+".tmp"),ProjectSettings.globalize_path(SAVE_PATH))

static func load_copy(baseline: Dictionary) -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH): return baseline
	return restore(JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH)),baseline)
