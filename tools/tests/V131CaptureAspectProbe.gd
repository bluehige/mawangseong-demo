extends "res://tools/tests/V131RedrawPilotProbe.gd"
## Measurement observer, packaged only in disposable exports. No user saves.
var measurements: Array = []
var legacy_capture := false

func prepare_pair() -> void:
	if OS.get_cmdline_user_args().has("--aspect-original"):
		var profiles := preload("res://scripts/units/UnitVisualProfiles.gd")
		profiles.load_profiles()
		var document: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(profiles.PATH))
		for id in ["goblin","imp","bridge_troll"]:
			profiles.units[id] = document.units[id]
			for direction in document.units[id].directions:
				profiles.path_index[document.units[id].directions[direction].sheet] = {"id":id,"direction":direction}
	legacy_capture = OS.get_cmdline_user_args().has("--aspect-legacy-capture")
	await super.prepare_pair()

func configure_capture_window() -> void:
	if legacy_capture:
		get_window().size = Vector2i(900,506)
	elif OS.get_cmdline_user_args().has("--aspect-fullscreen"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		get_window().size = Vector2i(1280,720)

func pose_actor(actor: Node, elapsed: float) -> void:
	if legacy_capture:
		var detached := preload("res://scripts/combat/V131CombatFeel.gd").new()
		detached.setup(actor); detached.attack_elapsed = elapsed
		detached.sync_attack_frame(); actor._apply_visual_pose()
		detached.dispose(); actor.sprite.pause()
	elif OS.get_cmdline_user_args().has("--aspect-product-clock"):
		# Ordinary EXE measurement exercises the product attack entry and tick.
		actor.combat_feel.begin_attack(Callable())
		actor.combat_feel.tick(elapsed)
		actor._apply_visual_pose(); actor.sprite.pause()
	else:
		sample_attack_pose(actor,elapsed)

static func matrix(value: Transform2D) -> Array:
	return [value.x.x,value.x.y,value.y.x,value.y.y,value.origin.x,value.origin.y]

func capture_frame(direction_index: int, frame: int) -> void:
	var raw := get_viewport().get_texture().get_image()
	var row := {"direction":direction_index,"sample":frame,"elapsed":.42*frame/24.0,
		"window":[get_window().size.x,get_window().size.y],"window_mode":DisplayServer.window_get_mode(),
		"raw":[raw.get_width(),raw.get_height()],"visible":str(get_viewport().get_visible_rect()),
		"stretch_mode":ProjectSettings.get_setting("display/window/stretch/mode"),
		"stretch_aspect":ProjectSettings.get_setting("display/window/stretch/aspect"),
		"stretch":matrix(get_viewport().get_stretch_transform()),"actors":[]}
	for actor in pilot_actors:
		var texture: AtlasTexture = actor.sprite.sprite_frames.get_frame_texture(actor.sprite.animation,actor.sprite.frame)
		row.actors.append({"id":actor.unit_id,"animation":actor.sprite.animation,"frame":actor.sprite.frame,
			"sheet":texture.atlas.resource_path,"region":[texture.region.position.x,texture.region.position.y,texture.region.size.x,texture.region.size.y],
			"scale":[actor.sprite.scale.x,actor.sprite.scale.y],"rotation":actor.sprite.rotation,
			"canvas":matrix(actor.sprite.get_global_transform_with_canvas()),"offset":[actor.sprite.offset.x,actor.sprite.offset.y],
			"flip_h":actor.sprite.flip_h,"flip_v":actor.sprite.flip_v,"live_clock":actor.combat_feel.attack_elapsed})
	if frame in [0,12]: raw.save_png("user://raw-"+str(direction_index)+"-"+str(frame)+".png")
	if legacy_capture: raw.resize(960,540)
	else: raw = preload("res://scripts/qa/V131Capture.gd").fit(raw)
	row["capture"] = [raw.get_width(),raw.get_height()]
	raw.save_png("user://capture-"+str(direction_index)+"-"+str(frame).pad_zeros(2)+".png")
	measurements.append(row)
	var file := FileAccess.open("user://aspect.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(measurements,"\t")); file.close()
	if frame == 12 and direction_index == 0 and OS.get_cmdline_user_args().has("--aspect-hold"):
		print("ASPECT_HOLD ready window=",get_window().size)
		await get_tree().create_timer(35).timeout
