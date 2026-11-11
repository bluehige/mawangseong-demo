extends RefCounted
## All transient form state belongs to this battle, not the saved roster.
const CELL := 71.554175
var battle_ref: WeakRef
var battle: RefCounted:
	get: return battle_ref.get_ref() if battle_ref!=null else null
var events: Array = []

func setup(controller: RefCounted) -> void:
	battle_ref=weakref(controller)

func rule(unit: Node) -> Dictionary:
	return battle.root._monster_promotion_rule(str(unit.unit_id))

func branch(unit: Node) -> String:
	var form:=rule(unit)
	return str(form.get("behavior_id","")) if form.get("behavior_status","")=="implemented_0189a" else ""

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

func after_native_cast(unit: Node, id: String) -> void:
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

func cast(_unit: Node, _id: String, _automatic: bool) -> Dictionary:
	return {}

func tick(_delta: float) -> void:
	pass
