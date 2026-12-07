extends Control
## Gameplay overlays reuse the command icons; guides are runtime UI geometry.
var ui: Node
const GOLD := Color("dfc58e")

func screen_point(point: Vector2) -> Vector2:
	return (ui.view.world.position+point*ui.view.camera_scale)/ui.view.ui_unit

func reticle(point: Vector2, radius: float) -> void:
	draw_arc(point,radius,0,TAU,48,GOLD,3,true)
	for direction in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		draw_line(point+direction*(radius-8),point+direction*(radius+12),GOLD,3,true)

func _draw() -> void:
	if not is_instance_valid(ui) or not ui.battle.running: return
	var v = ui.view
	if ui.battle.demon_powers != null:
		for zone in ui.battle.demon_powers.veil_zones:
			var zp: Vector2 = screen_point(zone.pos)
			var zr: float = float(zone.radius) * float(v.camera_scale) / float(v.ui_unit)
			draw_circle(zp, zr, Color(0.45, 0.25, 0.85, 0.16))
			draw_arc(zp, zr, 0, TAU, 48, Color(0.68, 0.45, 1.0, 0.72), 2.5, true)
	if ui.pending_power != "" and ui.battle.demon_powers != null:
		draw_rect(Rect2(Vector2.ZERO, v.size / v.ui_unit), Color(0, 0, 0, 0.18))
		var pdef: Dictionary = ui.battle.demon_powers.definition(ui.pending_power)
		var rad: float = float(pdef.get("radius", 160.0)) * float(v.camera_scale) / float(v.ui_unit)
		var mpos: Vector2 = get_viewport().get_mouse_position() / float(v.ui_unit)
		draw_circle(mpos, rad, Color(0.75, 0.55, 1.0, 0.14))
		draw_arc(mpos, rad, 0, TAU, 48, GOLD, 2.5, true)
	if ui.pending_command!="":
		draw_rect(Rect2(Vector2.ZERO,v.size/v.ui_unit),Color(0,0,0,.22))
		if ui.pending_command=="rally":
			for cell in v.placement.road_cells:
				var p: Vector2 = v.screen_cell(Vector2(cell)+Vector2(.5,.5))/v.ui_unit
				var dx: Vector2 = Vector2(31,0)*v.camera_scale/v.ui_unit
				var dy: Vector2 = Vector2(0,15)*v.camera_scale/v.ui_unit
				draw_polyline(PackedVector2Array([p-dx,p-dy,p+dx,p+dy,p-dx]),Color(.87,.77,.55,.75),2,true)
		else:
			for enemy in ui.battle.root.enemy_units:
				if enemy.is_alive(): reticle(screen_point(enemy.visible_body_rect().get_center()),28)
	if ui.battle.command_remaining()<=0: return
	var command: String = ui.battle.command
	if command=="rally":
		var p := screen_point(ui.battle.command_point)
		draw_line(p,p-Vector2(0,65),GOLD,4,true)
		draw_colored_polygon(PackedVector2Array([p-Vector2(0,65),p+Vector2(34,-53),p-Vector2(0,41)]),GOLD)
		reticle(p,16)
	elif command=="focus_attack" and is_instance_valid(ui.battle.command_target) and ui.battle.command_target.is_alive():
		reticle(screen_point(ui.battle.command_target.visible_body_rect().get_center()),36)
	elif command=="hold_ground":
		for unit in ui.battle.root.monster_units:
			if not unit.is_alive(): continue
			var p := screen_point(unit.visible_body_rect().position+Vector2(unit.visible_body_rect().size.x/2,-10))
			draw_polyline(PackedVector2Array([p+Vector2(-13,-10),p+Vector2(13,-10),p+Vector2(11,6),p+Vector2(0,17),p+Vector2(-11,6),p+Vector2(-13,-10)]),GOLD,3,true)
	elif command=="emergency_retreat":
		for unit in ui.battle.root.monster_units:
			if not unit.is_alive(): continue
			var points := PackedVector2Array([screen_point(unit.position)])
			for point in unit.path_points: points.append(screen_point(point))
			if points.size()<2: points.append(screen_point(ui.battle.command_point))
			draw_polyline(points,Color(.83,.76,.61,.8),3,true)
			var end: Vector2 = points[points.size()-1]
			var direction: Vector2 = (end-points[points.size()-2]).normalized()
			draw_line(end,end-direction.rotated(.6)*18,GOLD,3,true)
			draw_line(end,end-direction.rotated(-.6)*18,GOLD,3,true)
