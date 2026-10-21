extends "res://scripts/game/ApprovedBattleController.gd"
## No combat overrides: only replace per-tick raster work in headless trials.
var observe_engagement := OS.get_environment("MAWANG_TEST_ENGAGEMENT")=="1"
var encounter_rows := {}
var active_encounters := {}

func physics_process(delta: float) -> void:
	if observe_engagement and running and not root.combat_paused: _observe_contacts()
	super.physics_process(delta)

func _observe_contacts() -> void:
	var now := {}
	for enemy in root.enemy_units:
		if not enemy.is_alive(): continue
		for defender in root.monster_units:
			if not defender.is_alive() or not defender.is_targetable_by(enemy): continue
			if enemy.position.distance_to(defender.position)>defender.attack_range: continue
			var key := str(enemy.get_instance_id())+":"+str(defender.get_instance_id())
			now[key]=true
			if not encounter_rows.has(key):
				var axis: Vector2=(goal_point(enemy)-enemy.position).normalized()
				encounter_rows[key]={"enemy":enemy.unit_id,"defender":defender.unit_id,"objective":bool(enemy.get_meta("objective_priority",false)),"entry":root.combat_time,"attacks":0,"defender_attacks":0,"engaged":false,"engaged_other":false,"passed":false,"min_distance":INF,"swept_min_distance":INF,"response_radius":maxf(80,enemy.attack_range),"previous_enemy":enemy.position,"entry_projection":(enemy.position-defender.position).dot(axis),"axis":axis,"enemy_node":enemy,"defender_node":defender}
			var row: Dictionary=encounter_rows[key]
			row.min_distance=minf(row.min_distance,enemy.position.distance_to(defender.position))
			row.swept_min_distance=minf(row.swept_min_distance,Geometry2D.get_closest_point_to_segment(defender.position,row.previous_enemy,enemy.position).distance_to(defender.position))
			row.previous_enemy=enemy.position
			row["last"]=root.combat_time
	for key in active_encounters:
		if now.has(key): continue
		var row: Dictionary=encounter_rows[key]
		row.min_distance=minf(row.min_distance,row.enemy_node.position.distance_to(row.defender_node.position))
		row.swept_min_distance=minf(row.swept_min_distance,Geometry2D.get_closest_point_to_segment(row.defender_node.position,row.previous_enemy,row.enemy_node.position).distance_to(row.defender_node.position))
		if row.enemy_node.is_alive() and row.defender_node.is_alive() and not row.engaged and row.entry_projection<=0 and (row.enemy_node.position-row.defender_node.position).dot(row.axis)>16: row.passed=true
	active_encounters=now

func _hold_attack_position(unit: Node, target: Node) -> bool:
	var held: bool=super._hold_attack_position(unit,target)
	if held: _record_engagement(unit,target)
	return held

func _move_to_attack_target(unit: Node, target: Node, preserve_goal: bool = false) -> void:
	super._move_to_attack_target(unit,target,preserve_goal)
	_record_engagement(unit,target)

func _record_engagement(unit: Node, target: Node) -> void:
	if not observe_engagement or unit.faction!=Constants.FACTION_ENEMY: return
	var key := str(unit.get_instance_id())+":"+str(target.get_instance_id())
	if encounter_rows.has(key): encounter_rows[key].engaged=true
	for active_key in active_encounters:
		var row: Dictionary=encounter_rows[active_key]
		if row.enemy_node==unit and row.defender_node!=target: row.engaged_other=true

func _perform_standard_attack(attacker: Node, target: Node, fighting_retreat: bool = false, contact_callback: Callable = Callable()) -> Dictionary:
	var result: Dictionary=super._perform_standard_attack(attacker,target,fighting_retreat,contact_callback)
	if observe_engagement and attacker.faction==Constants.FACTION_ENEMY and not result.is_empty():
		var key := str(attacker.get_instance_id())+":"+str(target.get_instance_id())
		if encounter_rows.has(key): encounter_rows[key].attacks+=1; encounter_rows[key].engaged=true
	if observe_engagement and attacker.faction==Constants.FACTION_MONSTER and not result.is_empty():
		var key := str(target.get_instance_id())+":"+str(attacker.get_instance_id())
		if encounter_rows.has(key): encounter_rows[key].defender_attacks+=1
	return result

static func contact_class(row: Dictionary) -> String:
	if not row.passed: return "not_passed"
	if row.swept_min_distance<BODY_BLOCK_RADIUS-.1: return "body_tunnel"
	if row.engaged: return "exchanged_fire"
	if row.objective and row.min_distance>=INTERCEPT_RADIUS: return "objective_role_pass"
	if row.min_distance>=row.response_radius: return "ranged_only_pass"
	if row.get("engaged_other",false): return "engaging_other_defender"
	return "unanswered_engagement_pass"

func engagement_report() -> Dictionary:
	var result := {"contacts":0,"engaged":0,"attacks":0,"ignored_passes":0,"legacy_ignored_passes":0,"body_tunnels":0,"ranged_only_passes":0,"objective_role_passes":0,"exchanged_fire_passes":0,"engaging_other_passes":0,"killed_before_response":0,"rows":[]}
	for source in encounter_rows.values():
		var row: Dictionary=source.duplicate()
		row.erase("enemy_node"); row.erase("defender_node"); row.erase("axis"); row.erase("previous_enemy")
		row["classification"]=contact_class(row)
		result.contacts+=1
		result.engaged+=int(row.engaged)
		result.attacks+=int(row.attacks)
		result.legacy_ignored_passes+=int(row.passed)
		result.ignored_passes+=int(row.classification in ["body_tunnel","unanswered_engagement_pass"])
		result.body_tunnels+=int(row.classification=="body_tunnel")
		result.ranged_only_passes+=int(row.classification=="ranged_only_pass")
		result.objective_role_passes+=int(row.classification=="objective_role_pass")
		result.exchanged_fire_passes+=int(row.classification=="exchanged_fire")
		result.engaging_other_passes+=int(row.classification=="engaging_other_defender")
		result.killed_before_response+=int(not row.engaged and not row.passed and not source.enemy_node.is_alive())
		result.rows.append(row)
	return result

func _init() -> void: map=preload("res://tools/tests/V130RB04FastMap.gd").new()
func spawn_damage_number(point: Vector2, damage: int, faction: String, anchor = null) -> void:
	if OS.get_environment("MAWANG_BALANCE_CURRENT")=="1": super.spawn_damage_number(point,damage,faction,anchor)
func spawn_contact_effect(id: String, point: Vector2, seconds: float, growth: float) -> void:
	if OS.get_environment("MAWANG_BALANCE_CURRENT")=="1": super.spawn_contact_effect(id,point,seconds,growth)
func spawn_effect_burst(id: String, point: Vector2, offset: Vector2 = Vector2.ZERO, scale: Vector2 = Vector2.ONE, fps: float = 0.0) -> void:
	if OS.get_environment("MAWANG_BALANCE_CURRENT")=="1": super.spawn_effect_burst(id,point,offset,scale,fps)
func make_unit(id: String, stats: Dictionary, faction: String, room_id: String) -> Node:
	var unit = preload("res://tools/tests/V130RB04FastUnit.gd").new()
	unit.battle_map=map; unit.battle_runtime=self
	actors.add_child(unit); unit.setup(id,stats,faction,room_id)
	unit.attach_map_visuals(visuals)
	_configure_combat_feel(unit)
	root._connect_combat_unit(unit)
	return unit
