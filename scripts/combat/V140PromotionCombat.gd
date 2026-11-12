extends RefCounted
## All transient form state belongs to this battle, not the saved roster.
const CELL := 71.554175
var battle_ref: WeakRef
var battle: RefCounted:
	get: return battle_ref.get_ref() if battle_ref!=null else null
var events: Array = []
var transits: Array = []
var water_zones: Array = []
var rear_guards: Array = []
var reveal_zones: Array = []
var burns: Array = []
var delayed_curses: Array = []
var proxy_groups: Array = []
var portals: Array = []
var duels: Array = []
var contracts=preload("res://scripts/combat/V140ContractPromotionCombat.gd").new()

func setup(controller: RefCounted) -> void:
	battle_ref=weakref(controller)
	contracts.setup(self)
	for unit in battle.root.monster_units:
		if unit.stealthed(): unit.set_meta("promotion_stealth_since",unit.new_skill_clock)

func rule(unit: Node) -> Dictionary:
	return battle.root._monster_promotion_rule(str(unit.unit_id))

func branch(unit: Node) -> String:
	var form:=rule(unit)
	return str(form.get("behavior_id","")) if form.get("behavior_status","") in ["implemented_0189a","implemented_0189b"] else ""

func parameter(unit: Node, key: String, fallback: float) -> float:
	return float(rule(unit).get("behavior_parameters",{}).get(key,fallback))

func record(unit: Node, action: String, data: Dictionary = {}) -> void:
	var row:=data.duplicate(true)
	row.merge({"form":str(rule(unit).get("id","")),"unit":unit.unit_id,"action":action,"time":unit.new_skill_clock},true)
	events.append(row)

func enemies(unit: Node, cells: float) -> Array:
	var result: Array=battle.monster_skills.enemies(unit,cells).filter(func(u): return u.is_targetable_by(unit))
	result.sort_custom(func(a,b): return a.position.distance_squared_to(unit.position)<b.position.distance_squared_to(unit.position))
	return result

func ordinary(unit: Node) -> bool:
	return not battle.monster_skills.is_boss(unit) and not bool(DataRegistry.enemy(unit.unit_id).get("ignore_stealth_and_false_goals",false))

func legal_points(unit: Node, radius: float) -> Array:
	var result: Array=[]
	var start: Vector2i=battle.map.nearest_cell(unit.position)
	for cell in battle.map.layout.road_cells:
		var point: Vector2=battle.map.world(cell)
		if point.distance_to(unit.position)>radius*CELL or point.distance_to(unit.position)<CELL*.4: continue
		if not battle.map.path_cells(start,cell).is_empty(): result.append(point)
	result.sort_custom(func(a,b): return a.distance_squared_to(unit.position)<b.distance_squared_to(unit.position))
	return result

func after_native_cast(unit: Node, id: String,target: Node=null) -> void:
	contracts.after_cast(unit,id,target)
	if branch(unit)!="thousand_tracks" or id!="false_footprints": return
	var points:=legal_points(unit,3)
	if points.is_empty(): return
	var index:=0
	for enemy in enemies(unit,260.0/CELL):
		if not ordinary(enemy): continue
		var destination: Vector2=points[(index%mini(3,points.size()))*maxi(1,points.size()/mini(3,points.size()))]
		enemy.set_meta("promotion_false_point",destination)
		enemy.set_meta("promotion_false_until",enemy.new_skill_clock+parameter(unit,"redirect_seconds",3))
		record(unit,"false_path",{"target":enemy.get_instance_id(),"point":str(destination)})
		index+=1
		if index>=int(parameter(unit,"max_redirect_targets",5)): break

func false_path(unit: Node) -> bool:
	if not unit.has_meta("promotion_false_point"): return false
	var point: Vector2=unit.get_meta("promotion_false_point")
	if unit.new_skill_clock>=float(unit.get_meta("promotion_false_until")) or unit.position.distance_to(point)<18:
		unit.remove_meta("promotion_false_point"); unit.stop_navigation(); return false
	battle.move_unit_to_point(unit,point,true)
	return true

func cast(unit: Node, id: String, _automatic: bool) -> Dictionary:
	var form:=branch(unit)
	if id=="reassemble" and form=="throne_paladin":
		var used:=int(unit.get_meta("promotion_reassemble_count",0))
		if used>=int(parameter(unit,"charges_per_battle",2)) or unit.hp>unit.max_hp*.3 or unit.reassemble_pending>=0 or unit.new_skill_clock<float(unit.get_meta("promotion_reassemble_ready",0)): return {"ok":false}
		unit.set_meta("promotion_reassemble_count",used+1)
		unit.set_meta("promotion_reassemble_ready",unit.new_skill_clock+parameter(unit,"retrigger_lock_seconds",12))
		unit.reassemble_used=true; unit.reassemble_pending=3; unit.activate_shield(3,.9)
		var victims: Array=enemies(unit,parameter(unit,"activation_taunt_radius_cells",2)).filter(func(u): return ordinary(u)).slice(0,int(parameter(unit,"activation_taunt_targets",4)))
		for victim in victims: victim.apply_taunt(unit,parameter(unit,"activation_taunt_seconds",3))
		record(unit,"paladin_reassemble",{"charge":used+1,"targets":victims.size()})
		return success(null,victims,0)
	if id=="hero_pose" and form=="ghost_swordmaster":
		var victims:=enemies(unit,parameter(unit,"duel_radius_cells",2))
		victims.sort_custom(func(a,b): return duel_rank(a)<duel_rank(b) if duel_rank(a)!=duel_rank(b) else a.effective_atk()>b.effective_atk())
		if victims.is_empty(): return {"ok":false}
		var victim: Node=victims[0]
		duels.append({"owner":unit,"victim":victim,"remaining":parameter(unit,"duel_seconds",5)})
		victim.mark_threat(unit,parameter(unit,"duel_seconds",5),ordinary(victim))
		record(unit,"duel_started",{"target":victim.unit_id,"boss_priority_only":not ordinary(victim)})
		return success(victim,[victim],parameter(unit,"cooldown_override",12))
	if id=="tunnel_hop" and form in ["drill_foreman","tunnel_railway"]:
		var destination: Dictionary=battle.monster_skills.hop_destination(unit)
		if destination.is_empty(): return {"ok":false}
		var origin: Dictionary={"point":unit.position,"building":unit.assigned_room}
		if form=="tunnel_railway":
			origin=defense_origin(unit)
			if origin.is_empty(): return {"ok":false}
		unit.position=destination.point; unit.stop_navigation()
		unit.assigned_room=destination.building; battle.homes[unit.get_instance_id()]=unit.position; unit.refresh_depth_slot()
		var guard_seconds: float=battle.monster_skills.v(unit,id,"ally_guard_seconds",0)
		if guard_seconds>0:
			for ally in battle.monster_skills.allies(unit,battle.monster_skills.v(unit,id,"ally_guard_radius_cells",2)): ally.activate_guard(guard_seconds,roundi(battle.monster_skills.v(unit,id,"ally_guard_bonus",0)))
		if form=="drill_foreman":
			var victims:=enemies(unit,parameter(unit,"landing_radius_cells",1))
			for victim in victims:
				var specialist: bool="engineer" in str(victim.unit_id) or "shield" in str(victim.unit_id)
				var seconds: float=parameter(unit,"engineer_interrupt_seconds",2.5) if specialist else parameter(unit,"normal_interrupt_seconds",.8)
				if battle.monster_skills.is_boss(victim): seconds=minf(.25,seconds)
				victim.apply_action_interrupt(seconds)
				if specialist: victim.apply_armor_break(int(parameter(unit,"engineer_def_penalty",3)),parameter(unit,"engineer_def_seconds",4),"undermine")
			record(unit,"drill_landing",{"targets":victims.size()})
			return success(null,victims,14)
		for old in portals.duplicate():
			if old.owner==unit: close_portal(old)
		var pair: Dictionary={"owner":unit,"a":origin,"b":destination,"remaining":parameter(unit,"portal_seconds",12),"busy":false,"markers":[],"queue":[]}
		for endpoint in [origin,destination]:
			var marker:=Sprite2D.new(); marker.texture=load("res://assets/maps/v130r_step2/ui/cell_highlight.png")
			marker.position=endpoint.point; marker.modulate=Color(.3,1,1,.85); battle.visuals.add_child(marker); pair.markers.append(marker)
		portals.append(pair); record(unit,"railway_opened",{"seconds":pair.remaining})
		return success(null,[],parameter(unit,"cooldown_override",18))
	if id=="stitch_curse" and form=="curse_seamstress":
		var victims:=enemies(unit,3)
		victims.sort_custom(func(a,b): return battle.monster_skills.is_boss(a) and not battle.monster_skills.is_boss(b))
		if victims.is_empty(): return {"ok":false}
		var victim: Node=victims[0]
		apply_curse(victim,battle.monster_skills.v(unit,id,"duration",6),battle.monster_skills.v(unit,id,"attack_multiplier",.85),battle.monster_skills.v(unit,id,"damage_taken_multiplier",1.2))
		delayed_curses.append({"owner":unit,"primary":victim,"point":victim.position,"remaining":parameter(unit,"spread_delay",1)})
		record(unit,"curse_link_armed")
		return success(victim,[victim],12)
	if id=="proxy_pain" and form=="plush_guardian":
		if unit.hp<=unit.max_hp*.15: return {"ok":false}
		var friends: Array=battle.monster_skills.allies(unit,2).filter(func(u): return u!=unit)
		friends.sort_custom(func(a,b): return float(a.hp)/a.max_hp<float(b.hp)/b.max_hp)
		friends=friends.slice(0,int(parameter(unit,"max_allies",3)))
		if friends.is_empty(): return {"ok":false}
		unit.set_meta("promotion_plush_active",true); unit.set_meta("promotion_redirect_loss",0)
		for ally in friends:
			ally.duo_redirect_target=unit; ally.duo_redirect_fraction=parameter(unit,"redirect_ratio",.2); ally.duo_redirect_timer=5
		proxy_groups.append({"owner":unit,"allies":friends,"remaining":5.0})
		record(unit,"plush_links",{"allies":friends.size()})
		return success(null,friends,18)
	if id=="wax_drip" and form in ["chandelier","blue_soulflame"]:
		var primary: Node=battle.monster_skills.target(unit)
		if primary==null: return {"ok":false}
		if form=="chandelier":
			var victims: Array=battle.monster_skills.nearby(primary,battle.root.enemy_units,parameter(unit,"area_cells",1.5)).filter(func(u): return u.is_targetable_by(unit)).slice(0,int(parameter(unit,"max_targets",4)))
			for victim in victims:
				battle.monster_skills.deal(unit,victim,(1.3 if holy(victim) else 1)*parameter(unit,"damage_multiplier",.7),true)
				victim.apply_slow(2,.8)
			reveal_zones.append({"point":primary.position,"radius":parameter(unit,"area_cells",1.5)*CELL,"remaining":parameter(unit,"reveal_zone_seconds",4)})
			record(unit,"wax_splash_reveal",{"targets":victims.size()})
			return success(primary,victims,parameter(unit,"cooldown_override",10))
		var base_damage: int=battle.monster_skills.damage_amount(unit,primary,1.3 if holy(primary) else 1)
		battle.monster_skills.deal(unit,primary,1.3 if holy(primary) else 1,true); primary.apply_slow(2,.8)
		var refreshed:=false
		for burn in burns:
			if burn.owner==unit and burn.victim==primary:
				burn.remaining=parameter(unit,"burn_seconds",4); refreshed=true
		if not refreshed: burns.append({"owner":unit,"victim":primary,"remaining":parameter(unit,"burn_seconds",4),"next":1.0,"damage":maxi(1,roundi(base_damage*parameter(unit,"burn_tick_base_damage_ratio",.15)))})
		primary.set_meta("promotion_burn_until",primary.new_skill_clock+4)
		primary.set_meta("promotion_burn_dps",maxf(float(primary.get_meta("promotion_burn_dps",0)),base_damage*.15))
		record(unit,"soulflame_ignited",{"base_damage":base_damage})
		return success(primary,[primary],8)
	if id=="no_passage" and form in ["queue_plank","shelter_plank"]:
		var victims: Array=enemies(unit,1.5).filter(func(u): return ordinary(u))
		if victims.is_empty(): return {"ok":false}
		for victim in victims: victim.apply_taunt(unit,3)
		record(unit,"gate_taunt" if form=="queue_plank" else "escort_taunt",{"targets":victims.size()})
		return success(victims[0],victims,parameter(unit,"cooldown_override",8 if form=="queue_plank" else 9))
	if id=="peekaboo" and form in ["nightmare_captain","shadow_assassin"]:
		var armed_seconds: float=parameter(unit,"charged_stealth_seconds",4) if form=="shadow_assassin" else parameter(unit,"armed_stealth_seconds",3)
		if _automatic and stealth_seconds(unit)<armed_seconds: return {"ok":false}
		var victims:=enemies(unit,unit.attack_range/CELL)
		if victims.is_empty() or not unit.stealthed(): return {"ok":false}
		if form=="shadow_assassin" and stealth_seconds(unit)<parameter(unit,"charged_stealth_seconds",4): return {}
		victims.sort_custom(func(a,b): return ambush_rank(a)<ambush_rank(b))
		var victim: Node=victims[0]
		battle.monster_skills.deal(unit,victim,parameter(unit,"charged_damage_multiplier",2.4) if form=="shadow_assassin" else 1.8)
		unit.break_stealth()
		record(unit,"charged_ambush" if form=="shadow_assassin" else "nightmare_strike",{"target":victim.unit_id})
		return success(victim,[victim],parameter(unit,"cooldown_override",13) if form=="shadow_assassin" else 11)
	if id=="shell_retreat" and form=="castle_snail":
		if unit.hp>unit.max_hp*.35: return {"ok":false}
		unit.activate_shield(4,battle.monster_skills.v(unit,id,"reduction",.6))
		var friends: Array=battle.monster_skills.allies(unit,parameter(unit,"rear_radius_cells",1.5)).filter(func(u): return u!=unit and behind(unit,u))
		friends=friends.slice(0,int(parameter(unit,"ally_targets",2)))
		for ally in friends: rear_guards.append({"owner":unit,"ally":ally,"remaining":4.0,"facing":unit.facing.normalized()})
		record(unit,"rear_shell_guard",{"allies":friends.size()})
		return success(null,friends,20)
	if id=="slime_trail" and form=="rainbow_trail":
		unit.set_meta("promotion_trail_until",unit.new_skill_clock+parameter(unit,"trail_record_seconds",6))
		unit.set_meta("promotion_trail_cell",battle.map.cell(unit.position))
		var ahead:=legal_points(unit,1.6)
		for point in ahead:
			if (point-unit.position).dot(unit.facing)>0:
				trail_cell(unit,battle.map.cell(point)); break
		record(unit,"moving_trail_armed")
		return success(null,[],12)
	if id=="tongue_snag" and form=="pond_king":
		var victims: Array=enemies(unit,battle.monster_skills.v(unit,id,"range",3*CELL)/CELL).filter(func(u): var tags: Dictionary=u.get_cell_tags(); return tags.get("bridge",false) or tags.get("water_adjacent",false))
		victims.sort_custom(func(a,b): return (bool(a.get_meta("difficulty_elite",false)) or bool(DataRegistry.enemy(a.unit_id).get("elite",false))) and not (bool(b.get_meta("difficulty_elite",false)) or bool(DataRegistry.enemy(b.unit_id).get("elite",false))))
		if victims.is_empty(): return {"ok":false}
		var victim: Node=victims[0]
		if battle.monster_skills.is_boss(victim):
			victim.apply_slow(parameter(unit,"boss_resisted_slow_seconds",1),parameter(unit,"boss_resisted_slow_factor",.8))
			record(unit,"boss_snag_resisted")
		else:
			victim.apply_root(parameter(unit,"root_seconds",2.5)); victim.apply_slow(3,.6)
			record(unit,"waterside_bind",{"seconds":victim.root_timer})
		return success(victim,[victim],9)
	if id=="puddle_song" and form=="monsoon_singer":
		if _automatic and enemies(unit,3).is_empty(): return {"ok":false}
		var friends: Array=battle.monster_skills.allies(unit,battle.monster_skills.v(unit,id,"radius_cells",2))
		for ally in friends: ally.activate_guard(5,roundi(battle.monster_skills.v(unit,id,"def_bonus",3)))
		water_zones.append({"owner":unit,"point":unit.position,"radius":parameter(unit,"temporary_water_radius_cells",1.5)*CELL,"remaining":parameter(unit,"temporary_water_seconds",5)})
		record(unit,"temporary_waterside",{"references":water_references(unit.position)})
		return success(null,friends,14)
	if id=="wrong_way" and form=="labyrinth_blueprint":
		var victims: Array=[]
		var additional:=0
		for enemy in enemies(unit,parameter(unit,"radius_cells",2.5)):
			if not ordinary(enemy) or (enemy.threat_forced and enemy.threat_timer>0): continue
			var explorer: bool="explorer" in str(enemy.unit_id)
			if not explorer and additional>=int(parameter(unit,"additional_normal_targets",2)): continue
			var goals: Array=battle.map.layout.doors.keys().filter(func(key): return key!=enemy.goal_room and key!="entrance" and not battle.map.path_to_point(enemy.position,battle.map.target_point(key,enemy.position)).is_empty())
			if goals.is_empty(): continue
			battle.monster_skills.false_goal(enemy,str(goals[0]),parameter(unit,"false_goal_seconds",4))
			enemy.set_meta("promotion_wrong_way",true)
			victims.append(enemy)
			if not explorer: additional+=1
		if victims.is_empty(): return {"ok":false}
		record(unit,"expanded_wrong_way",{"targets":victims.size(),"additional":additional})
		return success(victims[0],victims,10)
	if id=="map_spread" and form=="paper_crane_flight":
		var plan:=crane_plan(unit)
		if not plan.is_empty():
			start_transit(unit,plan.ally,plan.destination,plan.path,parameter(unit,"flight_seconds",.8),"crane_flight")
			return success(null,[plan.ally],16)
		var friends: Array=battle.monster_skills.allies(unit,battle.monster_skills.v(unit,id,"radius_cells",2))
		if friends.is_empty(): return {"ok":false}
		for ally in friends: ally.apply_night_relay_buff(id,5,battle.monster_skills.v(unit,id,"move_multiplier",1.15),1)
		record(unit,"crane_fallback_move",{"allies":friends.size()})
		return success(null,friends,16)
	if id=="swarm" and form in ["cheese_knights","grand_union"]:
		var targets:=enemies(unit,unit.attack_range/CELL)
		if targets.is_empty(): return {"ok":false}
		var primary: Node=targets[0]
		if form=="cheese_knights":
			var hits:=0
			for hit in range(3):
				if not primary.is_alive() or primary.position.distance_to(unit.position)>unit.attack_range: break
				battle.monster_skills.deal(unit,primary,1)
				hits+=1
			primary.apply_slow(2,.85)
			if hits==3 and primary.is_alive() and battle.monster_skills.is_thief(primary):
				primary.apply_root(parameter(unit,"thief_root_seconds",1.5))
				var gold: int=battle.monster_skills.recover_gold(primary,parameter(unit,"carried_stolen_gold_reclaim_ratio",.5))
				record(unit,"living_thief_seizure",{"gold":gold,"hits":hits})
			return success(primary,[primary],9)
		var path: Array=battle.map.path_to_point(unit.position,primary.position)
		if path.size()>1:
			unit.position=unit.position.move_toward(path[1],CELL*.5); unit.refresh_depth_slot()
		var victims: Array=battle.monster_skills.nearby(primary,battle.root.enemy_units,parameter(unit,"area_cells",1.5)).slice(0,int(parameter(unit,"max_targets",5)))
		for victim in victims:
			var amount: int=roundi(battle.monster_skills.damage_amount(unit,victim,1)*parameter(unit,"total_damage_multiplier",.6))
			for contact in range(3):
				if victim.is_alive(): battle.monster_skills.deal_amount(unit,victim,amount)
			victim.apply_slow(parameter(unit,"slow_seconds",3),parameter(unit,"slow_factor",.75))
		record(unit,"swarm_area",{"targets":victims.size(),"token":events.size()})
		return success(primary,victims,parameter(unit,"cooldown_override",11))
	return {}

func success(target: Node, targets: Array, cooldown: float) -> Dictionary:
	return {"ok":true,"target":target,"targets":targets,"cooldown":cooldown}

func path_length(path: Array) -> float:
	var distance:=0.0
	for i in range(1,path.size()): distance+=path[i-1].distance_to(path[i])
	return distance

func water_references(point: Vector2) -> int:
	var count:=0
	for zone in water_zones:
		if zone.remaining>0 and point.distance_to(zone.point)<=zone.radius: count+=1
	return count

func behind(owner: Node, ally: Node) -> bool:
	var offset: Vector2=ally.position-owner.position
	return offset.length()<=parameter(owner,"rear_radius_cells",1.5)*CELL and offset.normalized().dot(-owner.facing.normalized())>=cos(deg_to_rad(parameter(owner,"rear_arc_degrees",120)/2))

func behind_guard(guard: Dictionary) -> bool:
	var offset: Vector2=guard.ally.position-guard.owner.position
	return offset.length()<=parameter(guard.owner,"rear_radius_cells",1.5)*CELL and offset.normalized().dot(-guard.facing)>=cos(deg_to_rad(parameter(guard.owner,"rear_arc_degrees",120)/2))

func holy(unit: Node) -> bool:
	return bool(DataRegistry.enemy(unit.unit_id).get("holy",false)) or "selen" in str(unit.unit_id) or "paladin" in str(unit.unit_id) or "exorcist" in str(unit.unit_id)

func apply_curse(victim: Node, seconds: float, attack: float, damage: float) -> void:
	var entries: Array=victim.get_meta("promotion_curses",[])
	entries.append({"until":victim.new_skill_clock+seconds,"attack":attack,"damage":damage})
	victim.set_meta("promotion_curses",entries)
	refresh_curses(victim)

func refresh_curses(victim: Node) -> void:
	var entries: Array=victim.get_meta("promotion_curses",[]).filter(func(e): return float(e.until)>victim.new_skill_clock)
	var attack:=1.0; var damage:=1.0; var until:=0.0
	for entry in entries:
		attack=minf(attack,float(entry.attack)); damage=maxf(damage,float(entry.damage)); until=maxf(until,float(entry.until))
	victim.set_meta("promotion_curses",entries)
	victim.set_meta("curse_until",until); victim.set_meta("curse_attack_multiplier",attack); victim.set_meta("curse_damage_multiplier",damage)

func stop_proxy(owner: Node) -> void:
	for group in proxy_groups.duplicate():
		if group.owner!=owner: continue
		for ally in group.allies:
			if is_instance_valid(ally) and ally.duo_redirect_target==owner: ally.duo_redirect_timer=0
		owner.set_meta("promotion_plush_active",false)
		var loss:=int(owner.get_meta("promotion_redirect_loss",0))
		var amount:=mini(roundi(loss*parameter(owner,"self_heal_redirect_ratio",.25)),roundi(owner.max_hp*parameter(owner,"self_heal_max_hp_cap",.15)))
		var before: int=owner.hp
		if owner.is_alive(): owner.heal(amount)
		record(owner,"plush_stitched",{"actual_redirect_loss":loss,"healed":maxi(0,int(owner.hp)-before)})
		proxy_groups.erase(group)

func stealth_seconds(unit: Node) -> float:
	return maxf(0,unit.new_skill_clock-float(unit.get_meta("promotion_stealth_since",unit.new_skill_clock)))

func charging_stealth(unit: Node) -> bool:
	var form:=branch(unit)
	return unit.stealthed() and ((form=="nightmare_captain" and stealth_seconds(unit)<parameter(unit,"armed_stealth_seconds",3)) or (form=="shadow_assassin" and stealth_seconds(unit)<parameter(unit,"charged_stealth_seconds",4)))

func ambush_rank(unit: Node) -> int:
	var id: String=str(unit.unit_id)
	if "medic" in id or "healer" in id or "tender" in id: return 0
	if "mage" in id or "alchemist" in id or "exorcist" in id: return 1
	return 2

func stealth_released(unit: Node) -> void:
	if not unit.has_meta("promotion_stealth_since"): return
	var seconds:=stealth_seconds(unit)
	unit.remove_meta("promotion_stealth_since")
	if branch(unit)!="nightmare_captain" or seconds<parameter(unit,"armed_stealth_seconds",3) or not unit.skill_ready("peekaboo"): return
	var victims: Array=enemies(unit,parameter(unit,"self_fear_radius_cells",1.5)).filter(func(u): return ordinary(u)).slice(0,int(parameter(unit,"fear_max_targets",4)))
	if victims.is_empty() or not unit.is_alive(): return
	for victim in victims: battle.monster_skills.false_goal(victim,"entrance",parameter(unit,"fear_seconds",2.5))
	unit.set_skill_cooldown("peekaboo",11)
	record(unit,"reveal_fear",{"targets":victims.size(),"hidden_seconds":seconds})

func preferred_target(unit: Node) -> Node:
	var opponent:=duel_target(unit)
	if opponent!=null: return opponent
	var contract_target: Node=contracts.priority(unit,unit.attack_range)
	if contract_target!=null: return contract_target
	if branch(unit)!="shadow_assassin" or not unit.stealthed(): return null
	var victims: Array=enemies(unit,6).filter(func(u): return u.position.distance_to(battle.home(unit))<=3*CELL)
	victims.sort_custom(func(a,b): return ambush_rank(a)<ambush_rank(b))
	return victims[0] if not victims.is_empty() else null

func duel_rank(unit: Node) -> int:
	if bool(DataRegistry.enemy(unit.unit_id).get("boss",false)): return 0
	return 1 if "hero" in str(unit.unit_id) or "leon" in str(unit.unit_id) else 2

func valid_duel(state: Dictionary) -> bool:
	return state.remaining>0 and is_instance_valid(state.owner) and is_instance_valid(state.victim) and state.owner.is_alive() and state.victim.is_alive() and state.owner.position.distance_to(state.victim.position)<=parameter(state.owner,"duel_radius_cells",2)*CELL

func duel_target(unit: Node) -> Node:
	for state in duels:
		if not valid_duel(state): continue
		if state.owner==unit: return state.victim
		if state.victim==unit and ordinary(unit): return state.owner
	return null

func boss_threat(unit: Node) -> Node:
	for state in duels:
		if valid_duel(state) and state.victim==unit and not ordinary(unit): return state.owner
	# Native mark/lure taunts remain intact, while the boss still runs its own
	# skill/phase path before ordinary engagement, exactly like a soft duel.
	if battle.monster_skills.is_boss(unit) and is_instance_valid(unit.threat_unit) and unit.threat_timer>0 and branch(unit.threat_unit) in ["full_moon_sniper","golden_vault","surprise_box"]: return unit.threat_unit
	return null

func movement(unit: Node) -> bool:
	if contracts.movement(unit): return true
	var form:=branch(unit)
	if form=="shadow_assassin" and unit.stealthed():
		var victim:=preferred_target(unit)
		if victim==null: return false
		if victim.position.distance_to(unit.position)<=unit.attack_range and stealth_seconds(unit)>=parameter(unit,"charged_stealth_seconds",4):
			battle.try_auto_monster_skill(unit); return false
		var rear: Vector2=battle.map.clamp_to_walkable(victim.position-victim.facing.normalized()*CELL*.65)
		if rear.distance_to(battle.home(unit))>3*CELL: rear=victim.position
		battle.move_unit_to_point(unit,rear,true)
		return true
	if form not in ["queue_plank","shelter_plank"]: return false
	var destination: Vector2=unit.position
	if form=="shelter_plank":
		var ally: Node=battle.spec_effects.guard_ally(unit)
		if ally==null: return false
		var approach: Vector2=(battle.map.center("entrance")-ally.position).normalized()
		destination=battle.map.clamp_to_walkable(ally.position+approach*CELL*.65)
		unit.set_meta("promotion_escort",ally.get_instance_id())
	else:
		var best:=enemies(unit,1.5).size()
		var points: Array=legal_points(unit,3).filter(func(p): return p.distance_to(battle.home(unit))<=3*CELL and not occupied(p,unit))
		for point in points:
			var count: int=battle.root.enemy_units.filter(func(u): return u.is_alive() and u.position.distance_to(point)<=1.5*CELL).size()
			if count>best: best=count; destination=point
	if destination.distance_to(battle.home(unit))>3*CELL: return false
	battle.try_auto_monster_skill(unit)
	if destination.distance_to(unit.position)<CELL*.25: return false
	if unit.get_meta("promotion_position",Vector2.INF)!=destination:
		unit.set_meta("promotion_position",destination)
		record(unit,"crowd_intercept" if form=="queue_plank" else "wounded_escort",{"point":str(destination)})
	battle.move_unit_to_point(unit,destination,true)
	return true

func incoming(unit: Node, amount: int) -> int:
	var reduction:=0.0
	for guard in rear_guards.duplicate():
		if not is_instance_valid(guard.owner) or not is_instance_valid(guard.ally) or not guard.owner.is_alive() or not guard.ally.is_alive() or not behind_guard(guard): rear_guards.erase(guard); continue
		if guard.ally==unit: reduction=maxf(reduction,parameter(guard.owner,"ally_damage_reduction",.2))
	return roundi(amount*(1-reduction))

func crane_plan(unit: Node) -> Dictionary:
	var best: Dictionary={}; var score: float=-INF
	var source_line: String=str(battle.map.tags_at(battle.map.cell(unit.position)).get("defense_line","1"))
	var order: Dictionary={"1":1,"2":2,"final":3}
	for building in battle.view.placement.defense_points:
		for cell in battle.view.placement.defense_points[building]:
			var point: Vector2=battle.map.world(cell)
			var line: String=str(battle.map.tags_at(cell).get("defense_line","1"))
			if int(order.get(line,1))<int(order.get(source_line,1)) or int(order.get(line,1))>int(order.get(source_line,1))+1: continue
			if occupied(point) or reserved(point): continue
			var pressure: float=battle.root.enemy_units.filter(func(u): return u.is_alive() and u.position.distance_to(point)<=2*CELL).size()
			for ally in battle.monster_skills.allies(unit,3):
				if ally==unit or ally.has_meta("promotion_in_transit") or bool(ally.get_meta("summoned",false)) or bool(ally.get_meta("fixed_facility",false)): continue
				var path: Array=battle.map.path_to_point(ally.position,point)
				path.push_front(ally.position)
				var length:=path_length(path)
				if path.size()<2 or length>CELL*parameter(unit,"max_transport_cells",2) or length<CELL*.3: continue
				var candidate: float=pressure*10000-length
				if candidate>score: score=candidate; best={"ally":ally,"destination":{"point":point,"building":building},"path":path}
	return best

func reserved(point: Vector2) -> bool:
	return transits.any(func(state): return state.destination.point.distance_to(point)<CELL*.45)

func trail_cell(unit: Node, cell: Vector2i) -> void:
	if not battle.map.is_road(cell): return
	var source: String="promotion_rainbow:"+str(unit.get_instance_id())
	var own: Array=battle.temporary_traps.filter(func(t): return t.source_id==source)
	for trap in own:
		if trap.cell==cell: return
	while own.size()>=int(parameter(unit,"max_live_trail_cells",4)):
		var oldest: Dictionary=own.pop_front()
		oldest.sprite.queue_free(); battle.temporary_traps.erase(oldest)
	battle.create_temporary_trap(cell,"sticky",parameter(unit,"puddle_seconds",6),source)
	record(unit,"travelled_puddle",{"cell":str(cell)})

func occupied(point: Vector2, except: Node = null) -> bool:
	return battle.root.monster_units.any(func(u): return u!=except and u.is_alive() and u.position.distance_to(point)<CELL*.45)

func start_transit(owner: Node, ally: Node, destination: Dictionary, path: Array, seconds: float, action: String) -> void:
	ally.stop_navigation(); ally.set_meta("promotion_in_transit",true)
	path=path.duplicate()
	if path.is_empty() or path[0].distance_to(ally.position)>.01: path.push_front(ally.position)
	transits.append({"owner":owner,"unit":ally,"from":ally.position,"destination":destination,"path":path,"elapsed":0.0,"seconds":seconds,"action":action})
	record(owner,action+"_start",{"ally":ally.unit_id,"seconds":seconds})

func path_point(path: Array, fraction: float) -> Vector2:
	var remaining:=path_length(path)*fraction
	for i in range(1,path.size()):
		var gap: float=path[i-1].distance_to(path[i])
		if remaining<=gap: return path[i-1].lerp(path[i],remaining/maxf(.001,gap))
		remaining-=gap
	return path[-1]

func close_portal(pair: Dictionary) -> void:
	for waiting in pair.get("queue",[]):
		if is_instance_valid(waiting.ally):
			waiting.ally.position=waiting.origin; waiting.ally.remove_meta("promotion_railway_waiting")
			record(pair.owner,"railway_queue_cancelled")
	for marker in pair.markers:
		if is_instance_valid(marker): marker.queue_free()
	portals.erase(pair)

func click_portal(point: Vector2, ally: Node) -> bool:
	if not is_instance_valid(ally) or ally.faction!="monster" or not ally.is_alive() or ally.has_meta("promotion_in_transit") or ally.has_meta("promotion_railway_waiting") or battle.root.combat_paused: return false
	if bool(ally.get_meta("summoned",false)) or bool(ally.get_meta("fixed_facility",false)): return false
	for pair in portals:
		if not pair.owner.is_alive() or ally.new_skill_clock<float(ally.get_meta("promotion_railway_ready",0)): continue
		for endpoints in [[pair.a,pair.b],[pair.b,pair.a]]:
			if point.distance_to(endpoints[0].point)>CELL*.55 or ally.position.distance_to(endpoints[0].point)>CELL*.8: continue
			if pair.busy:
				pair.queue.append({"ally":ally,"origin":ally.position,"destination":endpoints[1]})
				ally.set_meta("promotion_railway_waiting",true); ally.stop_navigation()
				record(pair.owner,"railway_queued",{"ally":ally.unit_id})
			else: start_railway(pair,ally,endpoints[1])
			return true
	return false

func defense_origin(unit: Node) -> Dictionary:
	for building in battle.view.placement.defense_points:
		for cell in battle.view.placement.defense_points[building]:
			var point: Vector2=battle.map.world(cell)
			if point.distance_to(unit.position)<=CELL*.8: return {"point":point,"building":building}
	return {}

func free_exit(endpoint: Dictionary, ally: Node) -> Vector2:
	var options: Array=[endpoint.point]
	var cell: Vector2i=battle.map.nearest_cell(endpoint.point)
	for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		if battle.map.is_road(cell+offset): options.append(battle.map.world(cell+offset))
	for point in options:
		if not occupied(point,ally) and not reserved(point): return point
	return Vector2.INF

func start_railway(pair: Dictionary, ally: Node, endpoint: Dictionary) -> void:
	var destination: Dictionary=endpoint.duplicate(true)
	var exit_point:=free_exit(endpoint,ally)
	if exit_point!=Vector2.INF: destination.point=exit_point
	pair.busy=true
	start_transit(pair.owner,ally,destination,[ally.position,ally.position],parameter(pair.owner,"transit_seconds",1),"railway")
	transits[-1]["portal"]=pair

func tick(delta: float) -> void:
	contracts.tick(delta)
	for i in range(duels.size()-1,-1,-1):
		duels[i].remaining-=delta
		if not valid_duel(duels[i]):
			var state: Dictionary=duels[i]
			if is_instance_valid(state.victim) and state.victim.threat_unit==state.owner: state.victim.threat_timer=0; state.victim.threat_forced=false
			if is_instance_valid(state.owner): record(state.owner,"duel_ended")
			duels.remove_at(i)
	for pair in portals.duplicate():
		pair.remaining-=delta
		if pair.remaining<=0 or not is_instance_valid(pair.owner) or not pair.owner.is_alive(): close_portal(pair); continue
		if not pair.busy and not pair.queue.is_empty():
			var waiting: Dictionary=pair.queue.pop_front()
			if is_instance_valid(waiting.ally):
				waiting.ally.remove_meta("promotion_railway_waiting")
				if waiting.ally.is_alive() and waiting.ally.position.distance_to(waiting.origin)<CELL*.8: start_railway(pair,waiting.ally,waiting.destination)
	for victim in battle.root.enemy_units:
		if is_instance_valid(victim) and victim.has_meta("promotion_curses"): refresh_curses(victim)
	for i in range(delayed_curses.size()-1,-1,-1):
		var state: Dictionary=delayed_curses[i]
		if is_instance_valid(state.primary) and state.primary.is_alive(): state.point=state.primary.position
		state.remaining-=delta
		if state.remaining>0: continue
		var victims: Array=battle.root.enemy_units.filter(func(u): return u!=state.primary and u.is_alive() and ordinary(u) and u.position.distance_to(state.point)<=parameter(state.owner,"spread_radius_cells",1.5)*CELL).slice(0,int(parameter(state.owner,"spread_targets",2)))
		for victim in victims: apply_curse(victim,parameter(state.owner,"spread_seconds",4),1-parameter(state.owner,"spread_attack_penalty",.075),1+parameter(state.owner,"spread_damage_taken_bonus",.1))
		record(state.owner,"curse_spread",{"targets":victims.size()}); delayed_curses.remove_at(i)
	for i in range(proxy_groups.size()-1,-1,-1):
		var group: Dictionary=proxy_groups[i]
		var owner: Node=group.owner
		group.remaining-=delta
		if group.remaining>0 and is_instance_valid(owner) and owner.is_alive() and owner.hp>owner.max_hp*.15: continue
		if is_instance_valid(owner): stop_proxy(owner)
		else: proxy_groups.remove_at(i)
	for i in range(reveal_zones.size()-1,-1,-1):
		var zone: Dictionary=reveal_zones[i]
		zone.remaining-=delta
		if zone.remaining<=0: reveal_zones.remove_at(i); continue
		for enemy in battle.root.enemy_units:
			if enemy.is_alive() and enemy.position.distance_to(zone.point)<=zone.radius: enemy.set_meta("revealed_until",enemy.new_skill_clock+.25)
	var dominant: Dictionary={}
	for victim in battle.root.enemy_units: victim.set_meta("promotion_burn_slice_dps",0)
	for burn in burns:
		if not is_instance_valid(burn.victim) or not burn.victim.is_alive() or burn.remaining<=0: continue
		var key: int=burn.victim.get_instance_id()
		if not dominant.has(key) or burn.damage>dominant[key].damage or (burn.damage==dominant[key].damage and burn.owner.get_instance_id()<dominant[key].owner.get_instance_id()): dominant[key]=burn
	for i in range(burns.size()-1,-1,-1):
		var burn: Dictionary=burns[i]
		var victim: Node=burn.victim
		if not is_instance_valid(victim) or not victim.is_alive(): burns.remove_at(i); continue
		var elapsed: float=minf(delta,burn.remaining)
		burn.remaining-=delta; burn.next-=elapsed
		while burn.next<=.00001:
			burn.next+=1
			var stronger: bool=dominant.has(victim.get_instance_id()) and dominant[victim.get_instance_id()].owner!=burn.owner
			var spec_dps: float=float(victim.get_meta("spec_burn_dps",0)) if victim.new_skill_clock<float(victim.get_meta("spec_burn_until",0)) else 0
			if not stronger and float(burn.damage)>=spec_dps:
				victim.incoming_source=burn.owner
				victim.receive_magic_damage(int(burn.damage))
				victim.set_meta("promotion_burn_slice_dps",maxf(float(victim.get_meta("promotion_burn_slice_dps",0)),float(burn.damage)))
			var eroded:=0
			if not stronger and victim.is_alive() and holy(victim):
				for key in ["patch_plate_barrier","mori_barrier","duo_barrier"]:
					var amount:=floori(int(victim.get(key))*parameter(burn.owner,"holy_shield_current_ratio_per_second",.08))
					victim.set(key,int(victim.get(key))-amount); eroded+=amount
			record(burn.owner,"soulflame_tick",{"damage":burn.damage,"shield_eroded":eroded})
			if not victim.is_alive(): break
		if burn.remaining<=0: burns.remove_at(i)
	# Publish this simulation slice's strongest actual tick to the old burn layer.
	# No historical maximum survives into a weaker recast.
	for victim in battle.root.enemy_units:
		victim.set_meta("promotion_burn_dps",0)
		victim.set_meta("promotion_burn_until",0)
		for burn in burns:
			if burn.victim==victim and burn.remaining>0:
				victim.set_meta("promotion_burn_dps",maxf(float(victim.get_meta("promotion_burn_dps")),float(burn.damage)))
				victim.set_meta("promotion_burn_until",maxf(float(victim.get_meta("promotion_burn_until")),victim.new_skill_clock+burn.remaining))
	for i in range(rear_guards.size()-1,-1,-1):
		rear_guards[i].remaining-=delta
		var guard: Dictionary=rear_guards[i]
		if guard.remaining<=0 or not is_instance_valid(guard.owner) or not is_instance_valid(guard.ally) or not guard.owner.is_alive() or not guard.ally.is_alive() or not behind_guard(guard): rear_guards.remove_at(i)
	for unit in battle.root.monster_units:
		if not unit.is_alive(): continue
		if unit.unit_id=="under_bed_shadow":
			if unit.stealthed() and not unit.has_meta("promotion_stealth_since"): unit.set_meta("promotion_stealth_since",unit.new_skill_clock)
			elif not unit.stealthed() and unit.has_meta("promotion_stealth_since"): stealth_released(unit)
		if unit.new_skill_clock<float(unit.get_meta("promotion_trail_until",0)):
			var cell: Vector2i=battle.map.cell(unit.position)
			if cell!=unit.get_meta("promotion_trail_cell"):
				unit.set_meta("promotion_trail_cell",cell); trail_cell(unit,cell)
	for i in range(water_zones.size()-1,-1,-1):
		var zone: Dictionary=water_zones[i]
		zone.remaining-=delta
		if zone.remaining<=0: water_zones.remove_at(i); continue
		for enemy in battle.root.enemy_units:
			if enemy.is_alive() and enemy.position.distance_to(zone.point)<=zone.radius: enemy.apply_slow(.25,parameter(zone.owner,"enemy_slow_factor",.8))
	for enemy in battle.root.enemy_units:
		if not is_instance_valid(enemy) or not enemy.has_meta("promotion_wrong_way"): continue
		if enemy.position.distance_to(battle.map.target_point(enemy.goal_room,enemy.position))<18:
			enemy.set_meta("v130r_false_until",0)
		if enemy.new_skill_clock>=float(enemy.get_meta("v130r_false_until",0)): enemy.remove_meta("promotion_wrong_way")
	for i in range(transits.size()-1,-1,-1):
		var state: Dictionary=transits[i]
		var ally: Node=state.unit
		if not is_instance_valid(ally) or not ally.is_alive():
			if state.has("portal"): state.portal.busy=false
			transits.remove_at(i); continue
		state.elapsed+=delta
		ally.stop_navigation()
		ally.position=path_point(state.path,minf(1,state.elapsed/state.seconds))
		ally.refresh_depth_slot()
		if state.elapsed<state.seconds: continue
		if occupied(state.destination.point,ally):
			ally.position=state.from
			record(state.owner,state.action+"_cancelled")
		else:
			ally.position=state.destination.point
			battle.homes[ally.get_instance_id()]=state.destination.point
			ally.assigned_room=state.destination.building
			if state.action=="crane_flight": ally.apply_night_relay_buff("promotion_transport",5,1.15,1)
			record(state.owner,state.action+"_arrived",{"ally":ally.unit_id})
		if state.has("portal"):
			state.portal.busy=false
			ally.set_meta("promotion_railway_ready",ally.new_skill_clock+parameter(state.owner,"ally_transit_cooldown",4))
		ally.remove_meta("promotion_in_transit"); ally.refresh_depth_slot(); transits.remove_at(i)
