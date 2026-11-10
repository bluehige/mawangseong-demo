extends Node
const Actor = preload("res://scripts/units/ApprovedBattleUnit.gd")
const Profiles = preload("res://scripts/units/UnitVisualProfiles.gd")
const Probe = preload("res://tools/tests/V131RedrawPilotProbe.gd")
const Capture = preload("res://scripts/qa/V131Capture.gd")
var checks := 0
var failures: Array = []

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message)

func _ready() -> void:
	var document: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Profiles.PATH))
	for original in [false,true]:
		Profiles.units.clear(); Profiles.path_index.clear(); Profiles.load_profiles()
		if original:
			for id in ["goblin","imp","bridge_troll"]:
				Profiles.units[id] = document.units[id]
				for direction in document.units[id].directions:
					Profiles.path_index[document.units[id].directions[direction].sheet] = {"id":id,"direction":direction}
		for id in ["goblin","imp","bridge_troll"]:
			var actor := Actor.new(); add_child(actor)
			actor.unit_id = id; actor.faction = "monster"
			actor._configure_combat_sprite(document.units[id].source_path)
			actor.set_physics_process(false); actor.enable_combat_feel(true)
			var detached := preload("res://scripts/combat/V131CombatFeel.gd").new()
			detached.setup(actor); detached.attack_elapsed = .21; detached.sync_attack_frame()
			actor._apply_visual_pose()
			check(actor.sprite.scale.x/actor.sprite.scale.y>1.25,id+" old capture reproduces squash")
			detached.dispose()
			for direction in [Vector2(1,1),Vector2(1,-1)]:
				actor.face_direction(direction)
				for sample in 24:
					var elapsed := .42*sample/24.0
					Probe.sample_attack_pose(actor,elapsed)
					check(is_equal_approx(actor.sprite.scale.x,actor.sprite.scale.y),id+" uniform attack scale")
					check(is_zero_approx(actor.sprite.rotation),id+" no legacy attack rotation")
					check(is_equal_approx(actor.combat_feel.attack_elapsed,elapsed),id+" live attack clock")
			actor.free()
	for size in [Vector2i(1920,1080),Vector2i(1280,720),Vector2i(899,506)]:
		var image := Capture.fit(Image.create(size.x,size.y,false,Image.FORMAT_RGBA8))
		check(image.get_width()<=960 and image.get_height()<=540,"capture max size")
		check(absf(float(image.get_width())/image.get_height()-float(size.x)/size.y)<.003,"uniform resize rounding only")
	Profiles.units.clear(); Profiles.path_index.clear()
	print("CAPTURE_ASPECT_TEST checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
