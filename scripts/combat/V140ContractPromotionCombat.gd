extends RefCounted
## Contract forms use the existing paid native-skill commit and presentation.
const CELL:=71.554175
var owner_ref: WeakRef
var walls: Array=[]
var rolls: Array=[]
var rhythms: Array=[]
var sniper_marks: Dictionary={}
var swallows: Array=[]
var owner: RefCounted:
	get: return owner_ref.get_ref() if owner_ref!=null else null
var battle: RefCounted:
	get: return owner.battle

func setup(promotions: RefCounted) -> void: owner_ref=weakref(promotions)
func branch(unit: Node) -> String: return owner.branch(unit)
func p(unit: Node,key: String,base: float) -> float: return owner.parameter(unit,key,base)
func record(unit: Node,event: String,data: Dictionary={}) -> void: owner.record(unit,event,data)

func wounded(unit: Node) -> Node:
	var friends: Array=battle.root.monster_units.filter(func(a): return a!=unit and a.is_alive() and float(a.hp)/a.max_hp<.7 and a.position.distance_to(battle.home(unit))<=3*CELL)
	friends.sort_custom(func(a,b): return float(a.hp)/a.max_hp<float(b.hp)/b.max_hp)
	return friends[0] if not friends.is_empty() else null

func needs_cleanse(unit: Node) -> bool:
	return battle.root.monster_units.any(func(a): return a.is_alive() and a.current_room==unit.current_room and (a.hp<a.max_hp or a.negative_status_count()>0))

func prepare(intent: Dictionary) -> Dictionary:
	if intent.is_empty(): return intent
	var unit: Node=intent.caster
	var form:=branch(unit)
	if form=="rescue_lantern" and intent.skill_id=="spore_mend":
		var ally:=wounded(unit)
		if ally==null or ally.position.distance_to(unit.position)>280: return {}
		intent.target=ally; intent.target_id=ally.get_instance_id()
	if form=="shelter_cap" and intent.skill_id=="cleansing_bloom" and not needs_cleanse(unit): return {}
	if form=="rolling_boulder" and intent.skill_id=="stone_pulse" and roll_path(unit).size()<2: return {}
	if form=="full_moon_sniper" and intent.skill_id=="moon_mark":
		var target:=sniper_target(unit)
		if target==null:
			var candidates: Array=owner.enemies(unit,360/CELL)
			candidates.sort_custom(func(a,b): return mark_rank(a)<mark_rank(b))
			target=candidates[0] if not candidates.is_empty() else null
		if target==null: return {}
		intent.target=target; intent.target_id=target.get_instance_id()
	if form=="constellation_guide" and intent.skill_id=="moon_mark":
		var candidates: Array=owner.enemies(unit,220/CELL).slice(0,int(p(unit,"max_targets",3)))
		if candidates.is_empty(): return {}
		intent.zone_targets=candidates; intent.target=candidates[0]; intent.target_id=intent.target.get_instance_id()
	if form=="surprise_box" and intent.skill_id=="false_treasure":
		var candidates: Array=owner.enemies(unit,250/CELL).filter(func(a): return not fixed(a) and not swallowed(a))
		intent.target=candidates[0] if not candidates.is_empty() else null
		intent.target_id=intent.target.get_instance_id() if intent.target!=null else 0
	var parameters: Dictionary=owner.rule(unit).get("behavior_parameters",{})
	if str(owner.rule(unit).get("skill_upgrade",{}).get("skill_id",""))==str(intent.skill_id):
		intent.skill=intent.skill.duplicate(true)
		intent.skill.promotion_source_skill=intent.skill_id
		if parameters.has("cost_mana_override"): intent.skill.cost_mana=parameters.cost_mana_override
		if parameters.has("cooldown_override"): intent.skill.cooldown=parameters.cooldown_override
		intent.cost=battle.root._current_skill_mana_cost(intent.skill,unit)
		if GameState.mana<int(intent.cost): return {}
	return intent

func valid(intent: Dictionary) -> bool:
	var unit: Node=intent.get("caster")
	if not is_instance_valid(unit): return false
	if owner.rule(unit).get("behavior_status","")=="implemented_0189b" and owner.rule(unit).get("skill_upgrade",{}).get("skill_id","")==intent.skill_id:
		if not unit.is_alive() or not unit.skill_ready(intent.skill_id) or unit.active_skills_locked() or unit.duo_action_locked() or unit.action_interrupt_timer>0 or GameState.mana<int(intent.cost): return false
	if branch(unit)=="rescue_lantern" and intent.skill_id=="spore_mend":
		var ally: Node=intent.get("target")
		return is_instance_valid(ally) and ally.is_alive() and float(ally.hp)/ally.max_hp<.7 and ally.position.distance_to(unit.position)<=280
	return not prepare(intent.duplicate()).is_empty()

func effect(intent: Dictionary) -> bool:
	var unit: Node=intent.caster
	if branch(unit) in ["golden_vault","surprise_box"] and intent.skill_id=="false_treasure":
		var radius: float=p(unit,"radius_override",250)
		var victims: Array=owner.enemies(unit,radius/CELL)
		for victim in victims:
			victim.apply_slow(3,.66)
			victim.apply_taunt(unit,(p(unit,"taunt_seconds",5)+battle._combat_skill_float(unit.unit_id,"false_treasure","duration_bonus",0))*battle.root._support_duration_multiplier(unit.unit_id))
		if branch(unit)=="golden_vault":
			unit.activate_shield(p(unit,"self_guard_seconds",4),p(unit,"self_damage_reduction",.2))
			record(unit,"golden_vault_lure",{"targets":victims.size()})
		else:
			var victim: Node=intent.get("target")
			if is_instance_valid(victim) and victim in victims and not fixed(victim): swallow(unit,victim)
			record(unit,"surprise_lure",{"targets":victims.size()})
		return true
	if branch(unit)=="constellation_guide" and intent.skill_id=="moon_mark":
		var victims: Array=intent.zone_targets.filter(func(a): return is_instance_valid(a) and a.is_alive() and a.is_targetable_by(unit) and a.position.distance_to(unit.position)<=220)
		for victim in victims:
			damage(unit,victim,preload("res://scripts/combat/DamageService.gd").compute(unit,victim,p(unit,"damage_multiplier",.65)),true)
			victim.set_meta("promotion_stars_until",victim.new_skill_clock+p(unit,"mark_seconds",6))
			victim.set_meta("promotion_stars_multiplier",p(unit,"team_damage_taken_multiplier",1.1))
			victim.set_meta("spec_mark_until",victim.new_skill_clock+p(unit,"mark_seconds",6))
		record(unit,"constellation_marks",{"targets":victims.size()}); return true
	if branch(unit)=="thunder_drum" and intent.skill_id=="war_rhythm":
		var victims: Array=owner.enemies(unit,p(unit,"shock_radius_px",200)/CELL)
		for victim in victims:
			var before: float=victim.action_interrupt_timer
			victim.apply_action_interrupt(.25 if battle.monster_skills.is_boss(victim) else p(unit,"interrupt_seconds",.8))
			if battle.monster_skills.is_boss(victim): victim.action_interrupt_timer=maxf(before,minf(.25,victim.action_interrupt_timer))
			push(victim,unit.position,p(unit,"radial_push_cells",.5))
		record(unit,"thunder_shock",{"targets":victims.size()}); return true
	if branch(unit)=="rolling_boulder" and intent.skill_id=="stone_pulse":
		var path:=roll_path(unit)
		if path.size()<2: return false
		rolls.append({"owner":unit,"path":path,"elapsed":0.0,"seconds":owner.path_length(path)/maxf(1,unit.move_speed),"hits":{}})
		unit.stop_navigation(); record(unit,"boulder_started",{"distance":owner.path_length(path)})
		return true
	return false

func after_cast(unit: Node,id: String,target: Node=null) -> void:
	if branch(unit)=="full_moon_sniper" and id=="moon_mark" and is_instance_valid(target):
		sniper_marks[unit.get_instance_id()]={"owner":unit,"victim":target,"until":unit.new_skill_clock+p(unit,"mark_seconds",6)}
		record(unit,"sniper_mark",{"target":target.unit_id})
	if branch(unit)=="marching_maestro" and id=="war_rhythm":
		for ally in rhythm_targets(unit):
			ally.set_meta("promotion_tempo_until",maxf(float(ally.get_meta("promotion_tempo_until",0)),ally.new_skill_clock+7))
			ally.set_meta("promotion_tempo",1+p(unit,"attack_speed_bonus",.15))
		rhythms.append({"owner":unit,"elapsed":0.0,"beat":0}); record(unit,"maestro_started")
	if branch(unit)=="rescue_lantern" and id=="spore_mend": record(unit,"rescue_mend")
	if branch(unit)=="shelter_cap" and id=="cleansing_bloom": record(unit,"sanctuary_cleanse")
	if branch(unit)=="wall_colossus" and id=="rooted_guard":
		unit.set_meta("promotion_wall_until",unit.new_skill_clock+p(unit,"guard_seconds",8)); unit.stop_navigation()
		var cell: Vector2i=battle.map.nearest_cell(unit.position)
		var blocked: bool=can_block(cell)
		if blocked: walls.append({"owner":unit,"cell":cell}); invalidate_routes()
		record(unit,"colossus_guard",{"blocking":blocked,"width_cells":minf(1.5,p(unit,"blocking_width_cells",1.5))})
	if branch(unit)=="wall_colossus" and id=="stone_pulse": record(unit,"colossus_pulse",{"radius":pulse_radius(unit,180)})

func movement(unit: Node) -> bool:
	if branch(unit)=="golden_vault": battle.try_auto_monster_skill(unit)
	if immobilized(unit):
		unit.stop_navigation(); battle.try_auto_monster_skill(unit); return true
	if branch(unit)=="shelter_cap":
		battle.try_auto_monster_skill(unit)
		if unit.position.distance_to(battle.home(unit))>12: battle.return_home(unit)
		else: unit.stop_navigation()
		return true
	if branch(unit)!="rescue_lantern": return false
	var ally:=wounded(unit)
	if ally==null: return false
	unit.set_meta("promotion_rescue_target",ally.get_instance_id())
	battle.try_auto_monster_skill(unit)
	var toward: Vector2=(battle.home(unit)-ally.position).normalized()
	if battle.root._monster_ai_behavior(ally.unit_id) in ["defender","ally_guard","stationary_cleanser"]:
		var foe: Node=battle.monster_skills.target(ally)
		if foe!=null: toward=(foe.position-ally.position).normalized()
	var candidates: Array=owner.legal_points(ally,1)
	candidates.sort_custom(func(a,b): return (a-ally.position).normalized().dot(toward)>(b-ally.position).normalized().dot(toward))
	for point in candidates:
		if point.distance_to(battle.home(unit))<=3*CELL and not owner.occupied(point,unit):
			battle.move_unit_to_point(unit,point,true); return true
	return false

func auto_condition(unit: Node,id: String) -> Variant:
	var form:=branch(unit)
	if form=="rescue_lantern" and id=="spore_mend": return wounded(unit)!=null
	if form=="shelter_cap" and id=="cleansing_bloom": return needs_cleanse(unit)
	if form=="wall_colossus" and id=="stone_pulse": return owner.enemies(unit,pulse_radius(unit,180)/CELL).size()>0
	if form=="rolling_boulder" and id=="stone_pulse": return roll_path(unit).size()>1
	if form=="thunder_drum" and id=="war_rhythm": return owner.enemies(unit,p(unit,"shock_radius_px",200)/CELL).size()>0
	if form=="constellation_guide" and id=="moon_mark": return owner.enemies(unit,220/CELL).size()>0
	if form in ["golden_vault","surprise_box"] and id=="false_treasure": return owner.enemies(unit,p(unit,"radius_override",250)/CELL).size()>0
	return null

func swallowed(unit: Node) -> bool:
	return is_instance_valid(unit) and unit.has_meta("promotion_swallowed_by")

func lure_reach(enemy: Node) -> float:
	var caster: Node=enemy.threat_unit
	return p(caster,"radius_override",320) if is_instance_valid(caster) and branch(caster)=="golden_vault" else 260.0

func swallow(unit: Node,victim: Node) -> void:
	var visibility: Dictionary={}
	for node in [victim,victim.map_visual,victim.vitals,victim.silhouette,victim.vitals_link]:
		if is_instance_valid(node): visibility[node.get_instance_id()]=node.visible; node.hide()
	swallows.append({"owner":unit,"victim":victim,"origin":victim.position,"goal":victim.goal_room,"remaining":p(unit,"swallow_seconds",2.5),"visibility":visibility})
	victim.set_meta("promotion_swallowed_by",unit.get_instance_id()); victim.stop_navigation()
	record(unit,"surprise_swallowed",{"target":victim.unit_id})

func expel(state: Dictionary) -> void:
	if is_instance_valid(state.victim):
		var unit: Node=state.victim
		var point: Vector2=state.origin
		var origin: Vector2=state.owner.position if is_instance_valid(state.owner) else state.origin
		var facing: Vector2=state.owner.facing.normalized() if is_instance_valid(state.owner) else Vector2.RIGHT
		var points: Array=[]
		for cell in battle.map.layout.road_cells:
			var candidate: Vector2=battle.map.world(cell)
			if candidate.distance_to(origin)<CELL*.5: continue
			if (battle.root.monster_units+battle.root.enemy_units).any(func(a): return a!=unit and a.is_alive() and a.position.distance_to(candidate)<CELL*.45): continue
			points.append(candidate)
		points.sort_custom(func(a,b): return a.distance_to(origin)-CELL*(a-origin).normalized().dot(facing)<b.distance_to(origin)-CELL*(b-origin).normalized().dot(facing))
		if not points.is_empty(): point=points[0]
		unit.position=point; unit.goal_room=state.goal; unit.remove_meta("promotion_swallowed_by"); unit.remove_meta("road_destination"); unit.stop_navigation(); unit.refresh_depth_slot()
		for id in state.visibility:
			var node=instance_from_id(id)
			if is_instance_valid(node): node.visible=state.visibility[id]
		if is_instance_valid(state.owner): record(state.owner,"surprise_expelled",{"target":unit.unit_id})
	swallows.erase(state)

func on_downed(unit: Node) -> void:
	for state in swallows.duplicate():
		if state.owner==unit or state.victim==unit: expel(state)
	for wall in walls.duplicate():
		if wall.owner==unit: walls.erase(wall); unit.remove_meta("promotion_wall_until"); invalidate_routes()
	rolls=rolls.filter(func(state): return state.owner!=unit)

func dispose() -> void:
	for state in swallows.duplicate(): expel(state)
	for wall in walls:
		if is_instance_valid(wall.owner): wall.owner.remove_meta("promotion_wall_until")
	walls.clear(); rolls.clear(); rhythms.clear(); sniper_marks.clear()

func immobilized(unit: Node) -> bool:
	return unit.new_skill_clock<float(unit.get_meta("promotion_wall_until",0)) or rolling(unit)

func rolling(unit: Node) -> bool:
	return is_instance_valid(unit) and rolls.any(func(r): return r.owner==unit)

func pulse_radius(unit: Node,base: float) -> float:
	return maxf(base,p(unit,"conditional_pulse_radius",230)) if branch(unit)=="wall_colossus" and unit.new_skill_clock<float(unit.get_meta("promotion_wall_until",0)) else base

func flying(unit: Node) -> bool:
	var spec: Dictionary=DataRegistry.enemy(unit.unit_id)
	return bool(spec.get("flying",false)) or "flying" in spec.get("role_tags",[]) or bool(unit.get_meta("flying",false))

func fixed(unit: Node) -> bool:
	var spec: Dictionary=DataRegistry.enemy(unit.unit_id)
	return owner.battle.monster_skills.is_boss(unit) or bool(spec.get("fixed",false)) or "fixed" in spec.get("role_tags",[]) or bool(unit.get_meta("fixed",false)) or unit.move_speed<=0

func can_block(cell: Vector2i) -> bool:
	var astar: AStarGrid2D=battle.map.astar
	var blocked: Array=[cell]
	for wall in walls:
		if wall.cell not in blocked: blocked.append(wall.cell)
	for door in battle.map.layout.doors.values():
		if door.front.all(func(c): return c in blocked): return false
	var open: Array=battle.map.layout.road_cells.keys().filter(func(c): return c not in blocked)
	if open.is_empty(): return false
	for c in blocked: astar.set_point_solid(c,true)
	var safe: bool=open.all(func(c): return not astar.get_id_path(open[0],c).is_empty())
	for c in blocked: astar.set_point_solid(c,false)
	return safe

func invalidate_routes() -> void:
	for enemy in battle.root.enemy_units:
		enemy.remove_meta("road_destination"); enemy.stop_navigation()

func route(unit: Node,path: Array,desired: Vector2) -> Array:
	if unit.faction!="enemy" or flying(unit) or walls.is_empty(): return path
	var blocked: Array=[]
	for wall in walls:
		if is_instance_valid(wall.owner) and wall.owner.is_alive() and wall.owner.new_skill_clock<float(wall.owner.get_meta("promotion_wall_until",0)): blocked.append(wall.cell)
	if not path.any(func(point): return battle.map.cell(point) in blocked): return path
	var astar: AStarGrid2D=battle.map.astar
	for c in blocked: astar.set_point_solid(c,true)
	var cells: Array=Array(astar.get_id_path(battle.map.nearest_cell(unit.position),battle.map.nearest_cell(desired)))
	for c in blocked: astar.set_point_solid(c,false)
	var result: Array=[]
	for c in cells: result.append(battle.map.world(c))
	return result

func goal_point(unit: Node,point: Vector2) -> Vector2:
	if unit.faction!="enemy" or flying(unit) or walls.is_empty(): return point
	var blocked: Array=[]
	for wall in walls: blocked.append(wall.cell)
	if battle.map.nearest_cell(point) not in blocked: return point
	if not battle.map.layout.doors.has(unit.goal_room): return point
	var candidates: Array=battle.map.layout.doors[unit.goal_room].front.filter(func(c): return c not in blocked)
	candidates.sort_custom(func(a,b): return battle.map.world(a).distance_squared_to(unit.position)<battle.map.world(b).distance_squared_to(unit.position))
	return battle.map.world(candidates[0]) if not candidates.is_empty() else point

func block_step(unit: Node,previous: Vector2) -> void:
	if flying(unit) or owner.battle.monster_skills.is_boss(unit): return
	for wall in walls:
		if is_instance_valid(wall.owner) and wall.owner.is_alive() and wall.owner.new_skill_clock<float(wall.owner.get_meta("promotion_wall_until",0)) and Geometry2D.get_closest_point_to_segment(wall.owner.position,previous,unit.position).distance_to(wall.owner.position)<CELL*minf(1.5,p(wall.owner,"blocking_width_cells",1.5))*.5:
			unit.position=previous; unit.stop_navigation(); return

func push(unit: Node,source: Vector2,cells: float) -> float:
	if fixed(unit): return 0
	var start: Vector2=unit.position
	var direction: Vector2=(start-source).normalized()
	for step in range(1,11):
		var point: Vector2=start+direction*(cells*CELL*step/10.0)
		if not battle.map.is_walkable(point): break
		var a: Vector2i=battle.map.cell(unit.position); var b: Vector2i=battle.map.cell(point)
		if a.x!=b.x and a.y!=b.y and (not battle.map.is_road(Vector2i(a.x,b.y)) or not battle.map.is_road(Vector2i(b.x,a.y))): break
		unit.position=point
	unit.stop_navigation(); unit.refresh_depth_slot()
	return start.distance_to(unit.position)

func roll_path(unit: Node) -> Array:
	var victim: Node=battle.monster_skills.target(unit,6)
	if victim==null: return []
	var raw: Array=battle.map.path_to_point(unit.position,victim.position)
	var result: Array=[unit.position]; var left: float=p(unit,"roll_distance_cells",2)*CELL
	for point in raw:
		var distance: float=result[-1].distance_to(point)
		if distance<.1: continue
		if distance>left: result.append(result[-1].move_toward(point,left)); break
		result.append(point); left-=distance
		if left<=.1: break
	return result

func damage(unit: Node,victim: Node,amount: int,magic: bool=false) -> int:
	var requested: int=battle._apply_v122_focus_damage(unit,victim,amount)
	var before: int=victim.hp
	var dealt: int=victim.receive_magic_damage(requested) if magic else victim.receive_damage(requested)
	battle._record_damage_contribution(unit,victim,requested,dealt,before)
	return maxi(0,before-int(victim.hp))

func rhythm_targets(unit: Node) -> Array:
	var radius: float=battle._combat_skill_float(unit.unit_id,"war_rhythm","radius",180)
	var expanded: bool=battle._combat_skill_float(unit.unit_id,"war_rhythm","radius",0)>0
	return battle.root.monster_units.filter(func(a): return a.is_alive() and (a.current_room==unit.current_room or (expanded and a.position.distance_to(unit.position)<=radius)))

func basic_damage(unit: Node,victim: Node,amount: int) -> int:
	if sniper_target(unit)==victim: amount=roundi(amount*p(unit,"marked_basic_damage_multiplier",1.3))
	if unit.new_skill_clock<float(unit.get_meta("promotion_beat_until",0)):
		amount=roundi(amount*float(unit.get_meta("promotion_beat_multiplier",1.25)))
		unit.remove_meta("promotion_beat_until")
	return amount

func mark_rank(unit: Node) -> int:
	if battle.monster_skills.is_boss(unit): return 0
	return 1 if (bool(unit.get_meta("difficulty_elite",false)) or bool(DataRegistry.enemy(unit.unit_id).get("elite",false))) else 2

func sniper_target(unit: Node) -> Node:
	if not sniper_marks.has(unit.get_instance_id()): return null
	var state: Dictionary=sniper_marks[unit.get_instance_id()]
	if not is_instance_valid(state.victim) or not state.victim.is_alive() or not state.victim.is_targetable_by(unit) or unit.new_skill_clock>=state.until or unit.position.distance_to(state.victim.position)>360:
		sniper_marks.erase(unit.get_instance_id()); return null
	return state.victim

func priority(unit: Node,max_distance: float) -> Node:
	if unit.faction!="monster" or unit.forced_attack_target(battle.root.enemy_units,max_distance)!=null: return null
	if battle.command_remaining()>0 and battle.command=="focus_attack": return null
	var victim:=sniper_target(unit)
	if victim!=null: return victim
	var candidates: Array=owner.enemies(unit,minf(max_distance,unit.attack_range)/CELL).filter(func(a): return a.new_skill_clock<float(a.get_meta("promotion_stars_until",0)) and owner.path_length(battle.map.path_to_point(unit.position,a.position))<=max_distance+CELL*.5)
	return candidates[0] if not candidates.is_empty() else null

func roll_hits(state: Dictionary,from: Vector2,to: Vector2,radius: float) -> void:
	for victim in battle.root.enemy_units:
		if not victim.is_alive() or not victim.is_targetable_by(state.owner) or state.hits.has(victim.get_instance_id()): continue
		if Geometry2D.get_closest_point_to_segment(victim.position,from,to).distance_to(victim.position)>radius: continue
		state.hits[victim.get_instance_id()]=true
		damage(state.owner,victim,32); victim.apply_slow(2.5,.7)
		push(victim,from,p(state.owner,"push_cells",.75))
		record(state.owner,"boulder_contact",{"target":victim.get_instance_id()})

func tick(delta: float) -> void:
	for state in swallows.duplicate():
		state.remaining-=delta
		if state.remaining<=0 or not is_instance_valid(state.owner) or not state.owner.is_alive(): expel(state)
	for state in rhythms.duplicate():
		if not is_instance_valid(state.owner) or not state.owner.is_alive(): rhythms.erase(state); continue
		state.elapsed+=delta
		var beat: int=mini(4,floori(state.elapsed/p(state.owner,"beat_interval",1.5)))
		if beat==4 and state.beat<4:
			var friends:=rhythm_targets(state.owner)
			for ally in friends:
				ally.set_meta("promotion_beat_until",ally.new_skill_clock+2-maxf(0,state.elapsed-4*p(state.owner,"beat_interval",1.5)))
				ally.set_meta("promotion_beat_multiplier",p(state.owner,"fourth_beat_next_hit_multiplier",1.25))
			record(state.owner,"maestro_fourth_beat",{"targets":friends.size()}); rhythms.erase(state)
		else: state.beat=beat
	for wall in walls.duplicate():
		if not is_instance_valid(wall.owner) or not wall.owner.is_alive() or wall.owner.new_skill_clock>=float(wall.owner.get_meta("promotion_wall_until",0)):
			walls.erase(wall); invalidate_routes()
	for state in rolls.duplicate():
		if not is_instance_valid(state.owner) or not state.owner.is_alive(): rolls.erase(state); continue
		var previous: Vector2=state.owner.position
		state.elapsed+=delta
		state.owner.position=owner.path_point(state.path,minf(1,state.elapsed/maxf(.01,state.seconds)))
		state.owner.stop_navigation(); state.owner.refresh_depth_slot()
		roll_hits(state,previous,state.owner.position,CELL*.5)
		if state.elapsed>=state.seconds:
			roll_hits(state,state.owner.position,state.owner.position,p(state.owner,"end_radius_px",120))
			record(state.owner,"boulder_finished",{"targets":state.hits.size()}); rolls.erase(state)
			battle.return_home(state.owner)
