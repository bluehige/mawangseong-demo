extends "res://tools/tests/V131ColorHarmonyProbe.gd"
## Save-isolated real runtime fixture; candidate B is a QA reference only.
var atlas_ids: Array = []
var atlas_units: Array = []

func run() -> void:
	if OS.get_cmdline_user_args().has("--strong-day27"):
		day = 27
		await boot()
		if not failures.is_empty(): finish(); return
		UISettings.set_color_harmony_enabled(not OS.get_cmdline_user_args().has("--color-original"),false)
		probe_ready = true
		DisplayServer.window_set_title("V131 Strong A DAY27 - F6 run / F10 exit")
		if not OS.get_cmdline_user_args().has("--color-manual"): await sample(); finish()
		return
	await boot()
	if not failures.is_empty(): finish(); return
	check(battle.color_harmony.enabled and UISettings.color_harmony_enabled,"fresh profile defaults ON")
	view.set_physics_process(false)
	for unit in game.monster_units+game.enemy_units: unit.free()
	game.monster_units.clear(); game.enemy_units.clear(); game.wave_manager.schedule.clear()
	var center: Vector2 = battle.map.world(battle.map.layout.road_cells.keys()[battle.map.layout.road_cells.size()/2])+Vector2(0,250)
	for i in COLOR_IDS.size():
		var id: String = COLOR_IDS[i]
		var unit = battle.make_unit(id,DataRegistry.monster(id) if i<3 else DataRegistry.enemy(id),"monster" if i<3 else "enemy","barracks")
		if i<3: game.monster_units.append(unit)
		else: game.enemy_units.append(unit)
		unit.position = center+Vector2((i%3-1)*185,(i/3)*155-65)
		unit.stop_navigation(); unit.set_physics_process(false)
		unit.face_direction(Vector2(-1,1)); unit._play_animation("idle_down")
		unit.sprite.frame = 0; unit.sprite.pause(); unit._apply_visual_pose(); unit.refresh_depth_slot()
		originals[id] = unit.sprite.sprite_frames; snapshots[id] = state(unit)
		load_candidate(unit)
	view.set_camera(center+Vector2(-80,-20),1.22*view.ui_unit)
	view.battle_ui.layout_vitals()
	if DisplayServer.get_name()=="headless":
		verify_settings()
		await verify_species()
	prepare_atlas_units()
	set_mode("strong"); await frames(5)
	probe_ready = true
	DisplayServer.window_set_title("V131 Strong A - F1 Original F2 Weak F3 Strong F4 B / F6 capture / F9 settings / F10 exit")
	print("STRONG_READY checks=",checks," failures=",failures.size())
	if DisplayServer.get_name()=="headless":
		for value in ["original","weak","strong","B","original"]: set_mode(value); verify_state()
		write_result(); finish()
	elif not OS.get_cmdline_user_args().has("--color-manual"):
		await comparison(); finish()

func verify_settings() -> void:
	game.settings_workspace = load("res://scripts/ui/SettingsWorkspaceUI.gd").new()
	game.settings_workspace.setup(game,game.hud)
	var saved := UISettings.snapshot()
	UISettings.set_color_harmony_enabled(false,false)
	check(not battle.color_harmony.enabled,"live option disables existing bodies")
	UISettings.apply_snapshot(saved,false)
	check(battle.color_harmony.enabled,"cancel snapshot restores ON")
	UISettings.set_color_harmony_enabled(false,true)
	UISettings.set_color_harmony_enabled(true,false); UISettings._load_settings()
	check(not UISettings.color_harmony_enabled and not battle.color_harmony.enabled,"persisted OFF reload")
	UISettings.reset_defaults(false)
	check(UISettings.color_harmony_enabled and battle.color_harmony.enabled,"defaults restore ON")
	UISettings.save(); UISettings._load_settings()
	check(UISettings.color_harmony_enabled,"persisted ON reload")
	for locale in LanguageSettings.SUPPORTED_LOCALES:
		LanguageSettings.set_locale(locale,false)
		var fields := Control.new(); game.ui_layer.add_child(fields)
		game._build_settings_display_category(fields)
		var option: OptionButton = fields.find_child("ColorHarmonyOption",true,false)
		check(option!=null and option.item_count==2,locale+" graphics option exists")
		check(option.get_item_text(0)=={"ko":"켜기","en":"On","zh_CN":"开启"}[locale],locale+" translated ON")
		option.get_popup().id_pressed.emit(1)
		check(not UISettings.color_harmony_enabled,locale+" UI callback OFF")
		option.get_popup().id_pressed.emit(0)
		check(UISettings.color_harmony_enabled,locale+" UI callback ON")
		fields.free()
	LanguageSettings.set_locale("ko",false)

func verify_species() -> void:
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_combat_timing.json")).units
	check(table.size()==57,"57 runtime species")
	for id in table:
		var monster: bool = DataRegistry.monsters.has(id)
		var unit = battle.make_unit(id,DataRegistry.monster(id) if monster else DataRegistry.enemy(id),"monster" if monster else "enemy","entrance")
		unit.set_physics_process(false)
		var baseline := state(unit)
		var source: SpriteFrames = unit.sprite.sprite_frames
		var row: Dictionary = battle.color_harmony.actors[-1]
		for animation in source.get_animation_names():
			if animation=="default": continue
			for frame in source.get_frame_count(animation):
				unit.sprite.animation = animation; unit.sprite.frame = frame; unit.sprite.pause()
				battle.color_harmony._process(0)
				check(row.shadow.texture==source.get_frame_texture(animation,frame),id+" shadow exact frame "+animation+str(frame))
				check(unit.sprite.sprite_frames==source and state(unit)==baseline,id+" source and simulation unchanged")
		unit.combat_feel.hit(); unit._apply_visual_pose()
		var flash_material: Material = unit.combat_feel.flash.material
		check(unit.combat_feel.flash.visible and flash_material.shader!=row.material.shader,id+" independent hit flash")
		UISettings.set_color_harmony_enabled(false,false)
		check(unit.sprite.material==row.original and not row.shadow.visible,id+" original material restored")
		UISettings.set_color_harmony_enabled(true,false); battle.color_harmony._process(0)
		check(unit.sprite.material==row.material and unit.combat_feel.flash.material==flash_material,id+" ON preserves white flash")
		check(unit.vitals.material==null and game.effect_root.material==null,id+" UI VFX excluded")
		if id in battle.color_harmony.tuning.species:
			check(float(row.material.get_shader_parameter("saturation"))<float(battle.color_harmony.tuning.strong.saturation),id+" ranked correction applied")
		unit.queue_free()
		await frames(2)
	battle.color_harmony._process(0)

func prepare_atlas_units() -> void:
	# All six baseline bodies plus the ten highest ranked species, without duplicates.
	atlas_ids.assign(COLOR_IDS)
	for id in battle.color_harmony.tuning.species:
		if id not in atlas_ids: atlas_ids.append(id)
	for id in atlas_ids:
		var monster: bool = DataRegistry.monsters.has(id)
		var unit = battle.make_unit(id,DataRegistry.monster(id) if monster else DataRegistry.enemy(id),"monster" if monster else "enemy","entrance")
		unit.set_physics_process(false); unit.face_direction(Vector2(-1,1)); unit._play_animation("idle_down")
		unit.sprite.frame = 0; unit.sprite.pause(); unit.map_visual.hide(); unit.vitals.hide(); unit.silhouette.hide()
		atlas_units.append(unit)

func set_mode(value: String) -> void:
	mode = value
	battle.color_harmony.set_profile("weak" if value=="weak" else "strong")
	UISettings.set_color_harmony_enabled(value in ["weak","strong"],false)
	# Tests may have set the same preference while overriding the manager directly.
	battle.color_harmony.set_enabled(UISettings.color_harmony_enabled)
	for unit in game.monster_units+game.enemy_units:
		unit.sprite.sprite_frames = candidates[unit.unit_id] if value=="B" else originals[unit.unit_id]
		unit.sprite.play("idle_down"); unit.sprite.frame = 0; unit.sprite.pause()
		unit.refresh_depth_slot(); unit.vitals.hide(); unit.vitals_link.hide()
	DisplayServer.window_set_title("V131 Strong A "+value+" - F1 Original F2 Weak F3 Strong F4 B / F6 capture / F9 settings / F10 exit")

func verify_state() -> void:
	for unit in game.monster_units+game.enemy_units:
		check(state(unit)==snapshots[unit.unit_id],mode+" simulation unchanged "+unit.unit_id)
		if mode!="B": check(unit.sprite.sprite_frames==originals[unit.unit_id],mode+" source frames unchanged")

func capture_atlas(value: String, flash: bool = false) -> void:
	var viewport := SubViewport.new(); viewport.size = Vector2i(960,480)
	viewport.transparent_bg = true; viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	for i in atlas_units.size():
		var unit: Node = atlas_units[i]
		var row: Dictionary = battle.color_harmony.actors.filter(func(r): return r.unit==unit)[0]
		var body := Sprite2D.new(); body.texture = unit.sprite.sprite_frames.get_frame_texture("idle_down",0)
		body.material = row.material if value=="strong" else row.original
		body.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		body.scale = Vector2.ONE*138.0/body.texture.get_height()
		body.position = Vector2((i%6)*160+80,(i/6)*160+80)
		viewport.add_child(body)
		if flash:
			var overlay := Sprite2D.new(); overlay.texture = body.texture
			overlay.material = unit.combat_feel.flash.material; overlay.transform = body.transform
			viewport.add_child(overlay)
	await frames(3); await RenderingServer.frame_post_draw
	viewport.get_texture().get_image().save_png("user://atlas-"+value+("-flash" if flash else "")+".png")
	viewport.queue_free(); await frames(1)

func comparison() -> void:
	if day==27: await sample(); return
	busy = true
	for value in ["original","weak","strong","B"]:
		set_mode(value); await frames(15); verify_state()
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image(); image = preload("res://scripts/qa/V131Capture.gd").fit(image)
		image.save_png("user://color-"+value+".png")
		frame_times.clear(); last_draw = 0; measuring = true
		await get_tree().create_timer(3.0).timeout
		measuring = false
		var sorted := frame_times.duplicate(); sorted.sort(); var total := 0.0
		for ms in sorted: total += ms
		var mean := total/maxi(1,sorted.size())
		measurements[value] = {"fps":1000.0/maxf(.001,mean),"mean_ms":mean,"frames":sorted.size(),"p95_ms":sorted[clampi(ceili(sorted.size()*.95)-1,0,sorted.size()-1)]}
	set_mode("strong"); battle.color_harmony._process(0)
	for value in ["original","strong"]:
		await capture_atlas(value); await capture_atlas(value,true)
	set_mode("original"); await frames(3); verify_state()
	for surface in battle.color_harmony.surfaces: check(surface.node.material==surface.material,"map material restored")
	write_result()
	var file := FileAccess.open("user://atlas-ids.json",FileAccess.WRITE); file.store_string(JSON.stringify(atlas_ids)); file.close()
	set_mode("strong"); busy = false
	print("STRONG_CAPTURED checks=",checks," failures=",failures.size())

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or not probe_ready or busy: return
	if event.keycode==KEY_F10: finish()
	elif event.keycode==KEY_F6: comparison()
	elif event.keycode==KEY_F9: game._open_settings_screen()
	elif day!=27 and event.keycode in [KEY_F1,KEY_F2,KEY_F3,KEY_F4]: set_mode(["original","weak","strong","B"][event.keycode-KEY_F1])
