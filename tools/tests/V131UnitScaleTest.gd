extends "res://tools/tests/V131UnitScaleProbe.gd"

func click_world(point: Vector2, button: int = MOUSE_BUTTON_LEFT) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button; event.pressed = true; event.position = view.world.to_global(point)
	view.battle_ui.map_input(event)

func run() -> void:
	await boot()
	if not failures.is_empty(): finish(); return
	view.set_physics_process(false)
	for unit in game.monster_units: unit.set_physics_process(false)
	var unit: Node = game.monster_units[0]
	check(battle.BODY_BLOCK_RADIUS==32 and battle.INTERCEPT_RADIUS==48,"blocking/interception radii unchanged")
	check(is_equal_approx(Presentation.body_scale(unit.idle_bounds,unit.unit_id)*unit.idle_bounds.size.y,96*Presentation.multiplier(unit.unit_id)),"management body stays at baseline")
	var body: Rect2 = unit.visible_body_rect()
	check(absf(body.size.y-Presentation.battle_height(unit.unit_id))<.1,"combat body applies display scale")
	for id in ["goblin","bridge_troll","official_hero_leon"]:
		check(Presentation.battle_height(id)<=192,"large/boss height cap "+id)
	check(is_equal_approx(Presentation.battle_height("bridge_troll")/Presentation.battle_height("goblin"),1.15),"relative large size preserved")
	check(is_equal_approx(Presentation.battle_height("official_hero_leon")/Presentation.battle_height("goblin"),1.35),"relative boss size preserved")
	var stats := [unit.position,unit.hp,unit.atk,unit.def,unit.attack_interval,unit.attack_range,unit.path_points.duplicate()]
	for animation in unit.sprite.sprite_frames.get_animation_names():
		if animation=="default" or animation.begins_with("down"): continue
		unit.sprite.animation = animation; unit.sprite.frame = 0
		for repeat in 3: unit._apply_visual_pose()
		check(absf(unit.visible_body_rect().size.y-Presentation.battle_height(unit.unit_id))<9,"repeat pose has no accumulated scaling "+animation)
	unit._play_animation("idle_down"); unit._apply_visual_pose()
	check(stats==[unit.position,unit.hp,unit.atk,unit.def,unit.attack_interval,unit.attack_range,unit.path_points.duplicate()],"poses preserve simulation values and path")
	for zoom in [.5,.86,1.5]:
		view.set_camera(unit.position,zoom*view.ui_unit)
		body = unit.visible_body_rect()
		click_world(Vector2(body.get_center().x,body.position.y+2))
		check(view.battle_ui.selected==unit,"enlarged head selected after zoom "+str(zoom))
		view.battle_ui.select_unit(null)
	battle.spawn_enemy("official_hero_leon")
	var enemy: Node = game.enemy_units[-1]; enemy.set_physics_process(false)
	enemy.position = unit.position+Vector2(180,40); enemy.refresh_depth_slot(); enemy._apply_visual_pose()
	var enemy_body: Rect2 = enemy.visible_body_rect()
	var target_point := Vector2(enemy_body.get_center().x,enemy_body.position.y+2)
	check(target_point.distance_to(enemy.position)>80,"boss head outside old feet click radius")
	view.battle_ui.choose_command("focus_attack"); click_world(target_point)
	check(battle.command_target==enemy and battle.command=="focus_attack","focus command accepts enlarged boss head")
	var second: Node = game.monster_units[1]
	second.position = unit.position+Vector2(0,1); second.refresh_depth_slot(); second._apply_visual_pose()
	var overlap: Rect2 = unit.visible_body_rect().intersection(second.visible_body_rect())
	check(view.battle_ui.pick_display_unit([unit,second],overlap.get_center())==second,"overlap picks frontmost foot depth")
	second.position = unit.position; second.refresh_depth_slot()
	view.battle_ui.layout_vitals()
	check(unit.position==second.position and unit.display_offset!=second.display_offset,"crowd separates display only")
	for actor in game.monster_units+game.enemy_units:
		check(actor.display_offset.abs().x<=10 and actor.display_offset.abs().y<=4,"bounded display separation")
		var desired: Rect2 = actor.vitals_rect_at(actor.desired_vitals_position(view.camera_scale))
		check(absf((actor.raster_head_world_y()-desired.end.y)*view.camera_scale-6)<.1,"HP/name follows enlarged head")
	var actors: Array = game.monster_units+game.enemy_units
	for i in actors.size():
		if actors[i].vitals.visible:
			var screen: Rect2 = view.world.global_transform*actors[i].vitals_rect()
			check(Rect2(Vector2.ZERO,view.size).encloses(screen),"crowd vitals stay inside screen")
		for j in range(i+1,actors.size()):
			if actors[i].vitals.visible and actors[j].vitals.visible: check(not actors[i].vitals_rect().intersects(actors[j].vitals_rect()),"crowd vitals disjoint")
	view.set_camera(view.camera_center+Vector2(30,20),1.1*view.ui_unit)
	var camera := [view.camera_center,view.camera_scale]
	for repeat in 3: view.battle_ui.layout_vitals()
	check(camera==[view.camera_center,view.camera_scale],"user pan and zoom stay manual")
	view.show_full()
	check(view.camera_scale<camera[1],"full overview still zooms out")
	var mini := InputEventMouseButton.new(); mini.button_index = MOUSE_BUTTON_LEFT; mini.pressed = true
	mini.position = view.mini_picture.size/2
	var before_target: Node = battle.command_target
	view.minimap_input(mini)
	check(battle.command_target==before_target,"minimap does not issue battle command")
	check(view.camera_center.distance_to(view.MINIMAP_BOUNDS.get_center())<.1,"minimap maps to unchanged world bounds")
	for cell in battle.map.layout.bridges:
		unit.position = battle.map.world(cell); unit.refresh_depth_slot(); unit._apply_visual_pose()
		check(unit.map_visual.z_index==Presentation.depth(unit.position) and battle.map.is_walkable(unit.position),"bridge keeps foot depth and walkability")
	for door in battle.map.layout.doors.values():
		for cell in door.front:
			unit.position = battle.map.world(cell); unit.refresh_depth_slot()
			check(unit.map_visual.position==unit.position,"door retains simulation foot position")
	resolution_inventory()
	print("SCALE_TEST ",checks," checks failures=",failures)
	finish()

func resolution_inventory() -> void:
	var rows: Array = []
	var active: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v130r/upkeep.json")).monsters
	for faction in ["monster","enemy"]:
		var definitions: Dictionary = DataRegistry.monsters if faction=="monster" else DataRegistry.enemies
		var ids: Array = active.keys() if faction=="monster" else definitions.keys()
		for id in ids:
			var actor = preload("res://scripts/units/ApprovedBattleUnit.gd").new()
			add_child(actor); actor.unit_id = str(id); actor.faction = faction
			actor._configure_combat_sprite(str(definitions[id].get("sprite",""))); actor.set_physics_process(false)
			var minimum := INF; var smallest := ""
			for animation in actor.sprite.sprite_frames.get_animation_names():
				if animation=="default" or animation.begins_with("down"): continue
				for index in actor.sprite.sprite_frames.get_frame_count(animation):
					var height: float = Presentation.visible_bounds(actor.sprite.sprite_frames.get_frame_texture(animation,index)).size.y
					if height>0 and height<minimum: minimum = height; smallest = animation+":"+str(index)
			rows.append({"id":id,"faction":faction,"path":actor.sprite_path,"minimum_source_height":minimum,"frame":smallest,"target_height":Presentation.battle_height(id),"default_zoom_pixel_ratio":Presentation.battle_height(id)*.86/minimum,"maximum_zoom_pixel_ratio":Presentation.battle_height(id)*1.5/minimum})
			actor.free()
	var file := FileAccess.open("res://tmp/v131_scale/resolution-inventory.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(rows,"\t")); file.close()
	check(rows.size()==57,"57-species source resolution inventory")
