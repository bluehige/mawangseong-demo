extends RefCounted
## Contract forms use the existing paid native-skill commit and presentation.
const CELL:=71.554175
var owner_ref: WeakRef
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
	return intent

func valid(intent: Dictionary) -> bool:
	var unit: Node=intent.get("caster")
	if not is_instance_valid(unit): return false
	if branch(unit)=="rescue_lantern" and intent.skill_id=="spore_mend":
		var ally: Node=intent.get("target")
		return is_instance_valid(ally) and ally.is_alive() and float(ally.hp)/ally.max_hp<.7 and ally.position.distance_to(unit.position)<=280
	return not prepare(intent.duplicate()).is_empty()

func effect(_intent: Dictionary) -> bool: return false

func after_cast(unit: Node,id: String) -> void:
	if branch(unit)=="rescue_lantern" and id=="spore_mend": record(unit,"rescue_mend")
	if branch(unit)=="shelter_cap" and id=="cleansing_bloom": record(unit,"sanctuary_cleanse")

func movement(unit: Node) -> bool:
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
