extends RefCounted
## Derived facility effects. Saves retain levels and spending, not these values.
static var catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/facility_growth.json"))

static func text(key: String, locale: String = "") -> String:
	var row: Dictionary=catalog.text.get(key,{})
	return str(row.get(LanguageSettings.locale if locale=="" else locale,row.get("en",key)))

static func spike_damage(stage: int) -> int:
	var row: Dictionary=catalog.traps.spikes
	return roundi(float(row.damage)*float(row.stage_scale[clampi(stage-1,0,row.stage_scale.size()-1)]))

static func blast_damage(stage: int) -> int:
	var row: Dictionary=catalog.traps.blast_mine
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

static func stationed_kind(s: Dictionary, assignments: Dictionary, members: Dictionary, species: String) -> String:
	for id in assignments:
		if str(members.get(id,{}).get("species_id",""))!=species: continue
		for b in s.buildings:
			if b.id==str(assignments[id].get("building","")): return str(b.kind)
	return ""

static func claim_daily(s: Dictionary, assignments: Dictionary, members: Dictionary) -> Dictionary:
	var day:=int(s.day)
	var state: Dictionary=s.get("facility_daily",{}).duplicate(true)
	var days: Array=state.get("days",[])
	if day in days: return {}
	var nest_ids: Array=[]
	for id in assignments:
		var species:=str(members.get(id,{}).get("species_id",""))
		if species!="" and species not in nest_ids and stationed_kind(s,assignments,members,species)=="recovery_nest": nest_ids.append(species)
	var decoys: int=s.buildings.filter(func(b): return b.kind=="bait_treasure").size()
	var gold:=GameState.Difficulty.amount(int(catalog.daily.decoy_gold)*decoys,GameState.difficulty,"income")
	days.append(day); state["days"]=days
	state["last"]={"day":day,"nest_ids":nest_ids,"gold":gold}
	s["facility_daily"]=state
	return state.last.duplicate(true)

static func grant_nest_bond(root: Node, species: String, amount: int) -> Dictionary:
	if not root.monster_roster.has(species): return {}
	var roster: Dictionary=root.monster_roster[species]
	preload("res://scripts/systems/monsters/MonsterGrowth.gd").optional_defaults(roster)
	var carry:=clampf(float(roster.personal_record.get("facility_bond_fraction",0)),0,.999999)
	carry+=amount*GameState.Difficulty.growth(GameState.difficulty,"bond")
	var whole:=floori(carry)
	roster.personal_record["facility_bond_fraction"]=carry-whole
	return root._grant_monster_bond(species,whole,false)

static func forecast(root: Node, s: Dictionary) -> Dictionary:
	if not s.buildings.any(func(b): return b.kind=="watchtower"): return {}
	var day:=int(s.day)
	while day<=30 and not root._has_defense_wave_for_day(day): day+=1
	if day>30: return {}
	var waves:=preload("res://scripts/combat/WaveManager.gd").new()
	var modifiers: Dictionary=root.combat_scene._precombat_defense_modifiers(false) if day==GameState.day else {}
	waves.setup(day,root._active_wave_catalog(day),modifiers,GameState.Difficulty.scales(GameState.difficulty,day))
	var groups: Array=root.combat_scene._precombat_enemy_groups(waves.schedule,[])
	for group in groups:
		group["min_hp"]=2147483647; group["max_hp"]=0; group["min_atk"]=2147483647; group["max_atk"]=0
		for entry in waves.schedule:
			if str(entry.enemy_id)!=str(group.enemy_id): continue
			var effective: Dictionary=entry.duplicate(true)
			effective.merge(entry.get("grade_routes",{}).get(str(s.grade),{}),true)
			var stats: Dictionary=root.combat_scene._scaled_enemy_stats(str(group.enemy_id),effective)
			group.min_hp=mini(group.min_hp,int(stats.max_hp)); group.max_hp=maxi(group.max_hp,int(stats.max_hp))
			group.min_atk=mini(group.min_atk,int(stats.atk)); group.max_atk=maxi(group.max_atk,int(stats.atk))
			group.target_room_id=str(effective.get("target_room_id",stats.get("goal_type","throne")))
	return {"day":day,"count":waves.schedule.size(),"groups":groups}

static func daily_description(kind: String) -> String:
	match kind:
		"barracks": return text("daily_barracks")
		"recovery_nest": return text("daily_nest") % int(catalog.daily.nest_bond)
		"bait_treasure": return text("daily_decoy") % int(catalog.daily.decoy_gold)
		"watchtower": return text("forecast")
	return ""

static func card_text(s: Dictionary, kind: String) -> String:
	var e:=effects(s,{"kind":kind,"level":1})
	var line:=text("card_"+kind)
	match kind:
		"barracks": return line % [percent(e.attack_bonus),float(e.radius)]
		"recovery_nest": return line % [percent(e.heal_fraction),float(e.radius)]
		"watchtower": return line % [percent(e.slow_fraction),percent(e.damage_bonus)]
		"ward_core": return line % [percent(e.global_reduction),percent(1.0-(1.0-e.global_reduction)*e.local_multiplier)]
		"bait_treasure": return line % int(catalog.daily.decoy_gold)
		"spikes": return line % spike_damage(int(s.stage))
		"sticky": return line % [percent(1.0-float(catalog.traps.sticky.speed_factor)),str(catalog.traps.sticky.seconds)]
		"push_pad": return line % [int(catalog.traps.push_pad.knockback_cells),float(catalog.traps.push_pad.cooldown)]
		"blast_mine": return line % [blast_damage(int(s.stage)),int(catalog.traps.blast_mine.max_charges)]
		"fear_statue": return line % [float(catalog.traps.fear_statue.fear_seconds),float(catalog.traps.fear_statue.cooldown)]
	return line

static func preview_model(s: Dictionary, b: Dictionary, assignments: Dictionary, cell: Vector2i, trap: String = "") -> Dictionary:
	var members_model = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")
	var affected:=0
	for assignment in assignments.values():
		var pos: Vector2i = members_model.cell(s, assignment)
		if pos == Vector2i(-999, -999): continue
		if b.get("kind")=="ward_core" or pos in s.influence.get(str(b.get("id","")),[]) or pos in s.defense_points.get(str(b.get("id","")),[]): affected+=1
	var distance:=2147483647
	for route in enemy_route_cells(s):
		var nearest: Vector2i=cell if b.is_empty() else route.clamp(b.rect.position,b.rect.end-Vector2i.ONE)
		distance=mini(distance,absi(route.x-nearest.x)+absi(route.y-nearest.y))
	var links:=synergy_ids(s,b,cell,trap)
	var names: Array[String]=[]
	for id in links: names.append(text(id).split(":")[0].split("：")[0])
	return {"affected":affected,"distance":0 if distance==2147483647 else distance,"synergies":links,"text":text("preview") % [affected,0 if distance==2147483647 else distance,", ".join(names) if not names.is_empty() else text("none")]}

static func contribution(stats: Dictionary) -> String:
	return text("contribution") % [int(stats.get("barracks_bonus_damage",0)),int(stats.get("watch_post_bonus_damage",0)),int(stats.get("recovery_healing",0)),int(stats.get("ward_damage_reduced",0)),int(stats.get("trap_damage",0)),int(stats.get("decoy_income",0))]

static func adjacent(a: Rect2i, b: Rect2i) -> bool:
	# Facing walls can have the existing two-tile road between them. Diagonal
	# corners never count; the projections must share at least one full tile.
	var gap:=int(catalog.synergies.building_max_gap)
	var overlap_x:=mini(a.end.x,b.end.x)-maxi(a.position.x,b.position.x)
	var overlap_y:=mini(a.end.y,b.end.y)-maxi(a.position.y,b.position.y)
	var dx:=maxi(a.position.x-b.end.x,b.position.x-a.end.x)
	var dy:=maxi(a.position.y-b.end.y,b.position.y-a.end.y)
	return (overlap_y>0 and dx>=0 and dx<=gap) or (overlap_x>0 and dy>=0 and dy<=gap)

static func trap_neighbor(rect: Rect2i, cell: Vector2i) -> bool:
	var nearest:=cell.clamp(rect.position,rect.end-Vector2i.ONE)
	return absi(cell.x-nearest.x)+absi(cell.y-nearest.y)==int(catalog.synergies.trap_neighbor_distance)

static func synergy_links(s: Dictionary, b: Dictionary = {}, cell: Vector2i = Vector2i(-999,-999), trap: String = "", disabled: Array = []) -> Array[Dictionary]:
	var links: Array[Dictionary] = []
	var seen := {}
	if b.get("kind")=="recovery_nest" and str(b.get("id","")) not in disabled:
		for other in s.buildings:
			if other.kind=="barracks" and other.id not in disabled and adjacent(b.rect,other.rect) and not seen.has("hospital"):
				seen["hospital"] = true
				links.append({"id":"hospital","target_cell":Vector2i(other.rect.get_center())})
				break
	if trap!="":
		for other in s.buildings:
			if other.id in disabled: continue
			if other.kind=="watchtower" and cell in s.influence.get(other.id,[]):
				var w_id := "watch_fear" if trap=="fear_statue" else "watch_trap"
				if not seen.has(w_id):
					seen[w_id] = true
					links.append({"id":w_id,"target_cell":Vector2i(other.rect.get_center())})
			if other.kind=="bait_treasure" and trap=="spikes" and trap_neighbor(other.rect,cell) and not seen.has("decoy_spike"):
				seen["decoy_spike"] = true
				links.append({"id":"decoy_spike","target_cell":Vector2i(other.rect.get_center())})
		for other_trap in s.get("traps",[]):
			var tc := Vector2i(int(other_trap.cell[0]),int(other_trap.cell[1]))
			if absi(tc.x-cell.x)+absi(tc.y-cell.y)!=1: continue
			var ok_kind := str(other_trap.get("kind",""))
			if ((trap=="blast_mine" and ok_kind=="sticky") or (trap=="sticky" and ok_kind=="blast_mine")) and not seen.has("sticky_blast"):
				seen["sticky_blast"] = true
				links.append({"id":"sticky_blast","target_cell":tc})
			elif ((trap=="push_pad" and ok_kind=="spikes") or (trap=="spikes" and ok_kind=="push_pad")) and not seen.has("push_spike"):
				seen["push_spike"] = true
				links.append({"id":"push_spike","target_cell":tc})
	return links

static func synergy_ids(s: Dictionary, b: Dictionary = {}, cell: Vector2i = Vector2i(-999,-999), trap: String = "", disabled: Array = []) -> Array[String]:
	var ids: Array[String]=[]
	for row in synergy_links(s,b,cell,trap,disabled):
		ids.append(str(row.id))
	return ids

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
			for entrance in s.doors.entrance.front:
				for c in grid.get_id_path(entrance,door.front[0]): cells[c]=true
	return cells

static func trap_warning(s: Dictionary, cell: Vector2i) -> String:
	return "" if enemy_route_cells(s).has(cell) else text("off_route")
