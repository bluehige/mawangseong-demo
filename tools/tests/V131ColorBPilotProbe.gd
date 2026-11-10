extends "res://tools/tests/V131UnitScaleProbe.gd"
## Isolated EXE fixture. Product art is loaded through the real unit setup.
const PILOT_IDS := ["goblin","slime","imp","explorer","thief","selen_trainee_paladin"]
var original_frames := {}
var product_frames := {}
var baseline_state := {}
var anchor_snapshots := {}
var mode := "B"

func run() -> void:
	await boot()
	if not failures.is_empty(): finish(); return
	view.set_physics_process(false)
	for unit in game.monster_units+game.enemy_units: unit.free()
	game.monster_units.clear(); game.enemy_units.clear(); game.wave_manager.schedule.clear()
	var center: Vector2 = battle.map.world(battle.map.layout.road_cells.keys()[battle.map.layout.road_cells.size()/2])+Vector2(0,250)
	for index in PILOT_IDS.size():
		var id: String = PILOT_IDS[index]
		var unit: Node
		if index<3:
			unit = battle.make_unit(id,game._monster_combat_stats(id),Constants.FACTION_MONSTER,"barracks")
			game.monster_units.append(unit)
		else:
			battle.spawn_enemy(id); unit = game.enemy_units[-1]
		unit.position = center+Vector2((index%3-1)*185,(index/3)*160-65)
		unit.stop_navigation(); unit.set_physics_process(false)
		unit.face_direction(Vector2(-1,1)); unit._play_animation("idle_down"); unit.sprite.pause()
		product_frames[id] = unit.sprite.sprite_frames
		original_frames[id] = load_originals(unit)
		baseline_state[id] = simulation(unit)
	view.set_camera(center+Vector2(-55,-25),1.18*view.ui_unit)
	check(is_equal_approx(Presentation.BATTLE_DISPLAY_SCALE,1.4),"approved display scale 1.4")
	check(not UISettings.reduce_combat_effects,"hit effects enabled")
	check(not battle.color_harmony.enabled,"B art uses no A color shader")
	check(battle.BODY_BLOCK_RADIUS==32 and battle.INTERCEPT_RADIUS==48,"collision radii unchanged")
	await frames(5)
	verify_all_poses()
	set_mode("original"); sample_pose()
	await frames(5)
	probe_ready = true
	DisplayServer.window_set_title("V131 B Pilot - F1 Original F2 B / F6 capture / F10 exit")
	print("COLOR_B_READY checks=",checks," failures=",failures.size())
	if DisplayServer.get_name()=="headless": write_result(); finish()
	elif not OS.get_cmdline_user_args().has("--pilot-manual"):
		await comparison(); finish()

func simulation(unit: Node) -> Dictionary:
	return {"hp":unit.hp,"max_hp":unit.max_hp,"atk":unit.atk,"def":unit.def,"interval":unit.attack_interval,"cooldown":unit.attack_cooldown,"position":str(unit.position)}

func load_originals(unit: Node) -> SpriteFrames:
	var copy: SpriteFrames = unit.sprite.sprite_frames.duplicate()
	var sheets := {}
	for animation in copy.get_animation_names():
		if animation=="default": continue
		var direction := "NE" if animation.ends_with("_ne") else "SE"
		if not sheets.has(direction):
			var image := Image.load_from_file(OS.get_environment("V131_COLOR_B_ORIGINALS").path_join(unit.unit_id+"-"+direction+"-original.png"))
			check(image!=null,"original source exists "+unit.unit_id+direction)
			sheets[direction] = ImageTexture.create_from_image(image)
		for index in copy.get_frame_count(animation):
			var texture: AtlasTexture = copy.get_frame_texture(animation,index).duplicate()
			check(texture.atlas.get_size()==sheets[direction].get_size(),"sheet dimensions "+unit.unit_id+direction)
			texture.atlas = sheets[direction]
			copy.set_frame(animation,index,texture)
	return copy

func set_mode(value: String) -> void:
	mode = value
	for unit in game.monster_units+game.enemy_units:
		unit.sprite.sprite_frames = original_frames[unit.unit_id] if mode=="original" else product_frames[unit.unit_id]
		unit.idle_frame = unit.sprite.sprite_frames.get_frame_texture("idle_down",0)
		unit.idle_bounds = Presentation.visible_bounds(unit.idle_frame)
		unit.body_factor = Presentation.battle_body_scale(unit.idle_bounds,unit.unit_id)
	DisplayServer.window_set_title("V131 Color B Pilot "+value+" - F1 original F2 B / F6 capture F10 exit")

func pose(unit: Node, animation: String, index: int, hit: bool = false) -> Dictionary:
	unit.down = animation.begins_with("down")
	unit.combat_feel.attack_elapsed = -1.0
	unit.combat_feel.hit_left = .16 if hit else 0.0
	unit.sprite.play(animation); unit.sprite.frame = index; unit.sprite.pause()
	unit._apply_visual_pose(); unit.refresh_depth_slot()
	return {"body":str(unit.visible_body_rect()),"desired_hp":str(unit.desired_vitals_position(view.camera_scale)),"scale":str(unit.sprite.scale),"pivot":str(unit.visual_body.position),"head":unit.raster_head_world_y(),"name":str(unit.name_label.position),"margin":str(unit.sprite.sprite_frames.get_frame_texture(animation,index).margin)}

func verify_all_poses() -> void:
	for value in ["original","B"]:
		set_mode(value)
		for unit in game.monster_units+game.enemy_units:
			var source: SpriteFrames = original_frames[unit.unit_id]
			for animation in source.get_animation_names():
				if animation=="default": continue
				check(unit.sprite.sprite_frames.get_frame_count(animation)==source.get_frame_count(animation),"frame count "+unit.unit_id+animation)
				check(unit.sprite.sprite_frames.get_animation_speed(animation)==source.get_animation_speed(animation),"frame speed "+unit.unit_id+animation)
				check(unit.sprite.sprite_frames.get_animation_loop(animation)==source.get_animation_loop(animation),"frame loop "+unit.unit_id+animation)
				for index in source.get_frame_count(animation):
					for hit in [false,true]:
						var key: String = unit.unit_id+animation+str(index)+str(hit)
						var state := pose(unit,animation,index,hit)
						if value=="original": anchor_snapshots[key] = state
						else: check(state==anchor_snapshots[key],"exact anchor/pose "+key)
						check(simulation(unit)==baseline_state[unit.unit_id],"unchanged simulation "+key)
			unit.down = false

func sample_pose() -> void:
	for unit in game.monster_units+game.enemy_units:
		pose(unit,"attack_down",2,unit.unit_id=="explorer")
	view.battle_ui.layout_vitals()
	for unit in game.monster_units+game.enemy_units:
		unit.vitals.show()

func comparison() -> void:
	busy = true
	for value in ["original","B"]:
		set_mode(value); sample_pose()
		await frames(5)
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		image.resize(960,540,Image.INTERPOLATE_LANCZOS)
		image.save_png("user://pilot-"+value+".png")
		for unit in game.monster_units+game.enemy_units:
			check(simulation(unit)==baseline_state[unit.unit_id],"capture simulation unchanged "+unit.unit_id)
	write_result(); busy = false
	print("COLOR_B_CAPTURED checks=",checks," failures=",failures.size())

func write_result() -> void:
	var file := FileAccess.open("user://pilot-result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"scale":Presentation.BATTLE_DISPLAY_SCALE,"hit_effects":not UISettings.reduce_combat_effects,"anchor_states":anchor_snapshots.size(),"simulation":baseline_state},"\t")); file.close()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or not probe_ready or busy: return
	if event.keycode==KEY_F10: write_result(); finish()
	elif event.keycode==KEY_F6: comparison()
	elif event.keycode==KEY_F1: set_mode("original"); sample_pose()
	elif event.keycode==KEY_F2: set_mode("B"); sample_pose()
