extends "res://tools/tests/V131UnitScaleProbe.gd"
## Disposable fixture. The shipped project never loads candidate art.
const COLOR_IDS := ["goblin","slime","imp","explorer","thief","selen_trainee_paladin"]
var originals := {}
var candidates := {}
var snapshots := {}
var measurements := {}
var mode := "original"

func run() -> void:
	await boot()
	if not failures.is_empty(): finish(); return
	view.set_physics_process(false)
	for unit in game.monster_units+game.enemy_units: unit.free()
	game.monster_units.clear(); game.enemy_units.clear(); game.wave_manager.schedule.clear()
	var center: Vector2 = battle.map.world(battle.map.layout.road_cells.keys()[battle.map.layout.road_cells.size()/2])
	center += Vector2(0,250) # Same cave road, clear of the throne doorway silhouette.
	for i in COLOR_IDS.size():
		var id: String = COLOR_IDS[i]
		var unit: Node
		if i<3:
			unit = battle.make_unit(id,game._monster_combat_stats(id),Constants.FACTION_MONSTER,"barracks")
			game.monster_units.append(unit)
		else:
			battle.spawn_enemy(id); unit = game.enemy_units[-1]
		unit.position = center+Vector2((i%3-1)*185,(i/3)*155-65)
		unit.stop_navigation(); unit.set_physics_process(false)
		unit.face_direction(Vector2(-1,1)); unit._play_animation("idle_down")
		unit.sprite.frame = 0; unit.sprite.pause()
		unit._apply_visual_pose(); unit.refresh_depth_slot()
		originals[id] = unit.sprite.sprite_frames
		snapshots[id] = state(unit)
		load_candidate(unit)
	view.set_camera(center+Vector2(-80,-20),1.22*view.ui_unit)
	view.battle_ui.layout_vitals()
	check(battle.color_harmony.enabled,"product color harmony defaults on")
	battle.color_harmony.set_enabled(false)
	check(battle.BODY_BLOCK_RADIUS==32 and battle.INTERCEPT_RADIUS==48,"collision contract unchanged")
	for surface in battle.color_harmony.surfaces:
		check(surface.node.material==surface.material,"original map material")
	await frames(10)
	DisplayServer.window_set_title("V131 Color Harmony - F1 Original F2 A F3 B F4 C - F6 capture - F10 exit")
	probe_ready = true
	print("COLOR_READY candidates=",candidates.size()," units=",originals.size())
	if DisplayServer.get_name()=="headless":
		for name in ["original","A","B","C","original"]: set_mode(name); verify_state()
		write_result(); finish()
	elif not OS.get_cmdline_user_args().has("--color-manual"):
		await comparison(); finish()

func state(unit: Node) -> Dictionary:
	return {"hp":unit.hp,"max_hp":unit.max_hp,"atk":unit.atk,"def":unit.def,"interval":unit.attack_interval,"cooldown":unit.attack_cooldown,"position":str(unit.position)}

func load_candidate(unit: Node) -> void:
	var path := OS.get_environment("V131_COLOR_CANDIDATES").path_join(unit.unit_id+"-generated.png")
	var image := Image.load_from_file(path)
	check(image!=null and image.detect_alpha()!=Image.ALPHA_NONE,"native candidate alpha "+unit.unit_id)
	if image==null: return
	var sheet := ImageTexture.create_from_image(image)
	var source: SpriteFrames = originals[unit.unit_id]
	var copy := source.duplicate() as SpriteFrames
	for animation in copy.get_animation_names():
		for index in copy.get_frame_count(animation):
			var frame: Texture2D = source.get_frame_texture(animation,index)
			if not frame is AtlasTexture: continue
			var atlas := AtlasTexture.new(); atlas.atlas = sheet
			atlas.region = Rect2(frame.region.position/frame.atlas.get_size()*sheet.get_size(),frame.region.size/frame.atlas.get_size()*sheet.get_size())
			atlas.filter_clip = true
			copy.set_frame(animation,index,atlas,source.get_frame_duration(animation,index))
		check(copy.get_frame_count(animation)==source.get_frame_count(animation),"frame count "+unit.unit_id+" "+animation)
		check(copy.get_animation_speed(animation)==source.get_animation_speed(animation),"frame speed "+unit.unit_id+" "+animation)
	candidates[unit.unit_id] = copy

func set_mode(value: String) -> void:
	mode = value
	battle.color_harmony.set_profile("weak")
	battle.color_harmony.set_enabled(value in ["A","C"])
	for unit in game.monster_units+game.enemy_units:
		unit.sprite.sprite_frames = candidates[unit.unit_id] if value in ["B","C"] else originals[unit.unit_id]
		unit.sprite.play("idle_down"); unit.sprite.frame = 0; unit.sprite.pause()
		unit.refresh_depth_slot()
	view.battle_ui.layout_vitals()
	# Color-only fixture: moving labels must not obscure the compared silhouettes.
	for unit in game.monster_units+game.enemy_units:
		unit.vitals.hide(); unit.vitals_link.hide()
	DisplayServer.window_set_title("V131 Color Harmony "+mode+" - F1 Original F2 A F3 B F4 C / F6 capture / F10 exit")

func verify_state() -> void:
	for unit in game.monster_units+game.enemy_units:
		check(state(unit)==snapshots[unit.unit_id],mode+" stats/cooldown/position unchanged "+unit.unit_id)
		check(unit.sprite.material!=null if mode in ["A","C"] else unit.sprite.material==battle.color_harmony.actors.filter(func(row): return row.unit==unit)[0].original,mode+" material "+unit.unit_id)

func comparison() -> void:
	busy = true
	for value in ["original","A","B","C"]:
		set_mode(value); await frames(15); verify_state()
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image(); image = preload("res://scripts/qa/V131Capture.gd").fit(image)
		image.save_png("user://color-"+value+".png")
		frame_times.clear(); last_draw = 0; measuring = true
		await get_tree().create_timer(2.0).timeout
		measuring = false
		var sorted := frame_times.duplicate(); sorted.sort(); var total := 0.0
		for ms in sorted: total += ms
		var mean := total/maxi(1,sorted.size())
		measurements[value] = {"fps":1000.0/maxf(.001,mean),"mean_ms":mean,"frames":sorted.size(),"p95_ms":sorted[clampi(ceili(sorted.size()*.95)-1,0,sorted.size()-1)],"combat_time":game.combat_time}
	set_mode("original"); await frames(5); verify_state()
	for surface in battle.color_harmony.surfaces: check(surface.node.material==surface.material,"map rollback exact")
	write_result(); busy = false
	print("COLOR_CAPTURED checks=",checks," failures=",failures.size())

func write_result() -> void:
	var boxes := {}
	for unit in game.monster_units+game.enemy_units:
		var rect: Rect2 = view.world.global_transform*unit.visible_body_rect()
		boxes[unit.unit_id] = [rect.position.x*.5,rect.position.y*.5,rect.size.x*.5,rect.size.y*.5]
	var file := FileAccess.open("user://color-result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"snapshots":snapshots,"measurements":measurements,"boxes":boxes,"flames":str(battle.color_harmony.flames)},"\t")); file.close()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or not probe_ready or busy: return
	if event.keycode==KEY_F10: write_result(); finish()
	elif event.keycode==KEY_F6: comparison()
	elif event.keycode in [KEY_F1,KEY_F2,KEY_F3,KEY_F4]: set_mode(["original","A","B","C"][event.keycode-KEY_F1])
