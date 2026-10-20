extends Node
const Actor = preload("res://scripts/units/ApprovedBattleUnit.gd")
const Profiles = preload("res://scripts/units/UnitVisualProfiles.gd")
const Feel = preload("res://scripts/combat/V131CombatFeel.gd")
var checks:=0
var failures: Array=[]
func check(ok:bool,message:String)->void:
	checks+=1
	if not ok: failures.append(message)
func _ready()->void: call_deferred("run")
func run()->void:
	var document: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Profiles.PATH))
	check(document.units.size()==57,"57 legacy profiles retained")
	check(document.redraw_profiles.size()==57,"all 57 explicit redraw overrides")
	for id in document.redraw_profiles:
		var actor:=Actor.new();add_child(actor)
		actor.unit_id=id;actor.faction=document.redraw_profiles[id].faction
		actor._configure_combat_sprite(document.units[id].source_path);actor.set_physics_process(false)
		check(not actor.unit_visual_profile.has("legacy_pose"),id+" redraw selected")
		if id=="slime":
			check(actor.sprite.material is ShaderMaterial,"slime runtime saturation material")
			check(is_equal_approx(actor.sprite.material.get_shader_parameter("saturation"),.87),"slime approved saturation")
		else:
			check(actor.sprite.material==null,id+" no saturation material")
		if id in ["slime","spore_healer"]:
			# The live battle replaces the sprite material with color harmony.
			var harmony:=preload("res://scripts/combat/V131ColorHarmony.gd").new();add_child(harmony)
			harmony.tuning=JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_color_harmony.json"))
			actor.map_visual=Node2D.new();add_child(actor.map_visual)
			harmony.enabled=true;harmony.bind(actor)
			check(is_equal_approx(actor.sprite.material.get_shader_parameter("redraw_saturation"),.87 if id=="slime" else 1.0),id+" live harmony retains redraw saturation")
			harmony.set_enabled(false)
			check((actor.sprite.material is ShaderMaterial) if id=="slime" else actor.sprite.material==null,id+" harmony off restores native material")
			if id=="slime":
				harmony.set_enabled(true)
				actor.unit_visual_profile={};actor.sprite.material=null
				harmony._process(0)
				check(is_equal_approx(actor.sprite.material.get_shader_parameter("redraw_saturation"),1.0),"same-species body change clears redraw saturation")
			harmony.free()
			actor._configure_combat_sprite(document.units[id].source_path)
		var simulation: Array=[actor.hp,actor.atk,actor.def,actor.attack_interval,actor.attack_range,actor.position]
		for direction in ["SE","NE"]:
			var suffix: String="" if direction=="SE" else "_ne"
			for slot in {"idle":4,"move":6,"attack":6,"skill":6,"hit":2,"death":4}:
				var animation: String=Profiles.SLOT_NAMES[slot]+suffix
				var expected: int={"idle":4,"move":6,"attack":6,"skill":6,"hit":2,"death":4}[slot]
				check(actor.sprite.sprite_frames.has_animation(animation),id+animation+" exists")
				check(actor.sprite.sprite_frames.get_frame_count(animation)==expected,id+animation+" count")
				actor.face_direction(Vector2(1,1 if direction=="SE" else -1))
				actor.sprite.animation=animation;actor.sprite.pause()
				for frame in expected:
					actor.sprite.frame=frame;actor._apply_visual_pose()
					check(not actor.sprite.flip_h,id+animation+" right-facing")
					check(actor.sprite.sprite_frames.get_frame_texture(animation,frame).get_size()==Vector2(256,256),id+animation+" cell")
					check([actor.hp,actor.atk,actor.def,actor.attack_interval,actor.attack_range,actor.position]==simulation,id+animation+" simulation unchanged")
		var feel:=Feel.new();feel.setup(actor);var calls: Array=[0]
		check(is_equal_approx(feel.contact_seconds(),.16),id+" unchanged contact")
		check(is_equal_approx(feel.attack_seconds(),.42),id+" unchanged action window")
		feel.begin_attack(func():calls[0]+=1)
		feel.tick(.159);check(calls[0]==0,id+" no early contact")
		feel.tick(.001);check(calls[0]==1 and actor.sprite.frame==2,id+" F3 contact once")
		feel.tick(.26);check(calls[0]==1 and feel.attack_elapsed<0,id+" recovery completes")
		feel.dispose()
		# 0147b2: the live controller must suppress the old attack squash for
		# every newly connected species, in both sheet directions.
		actor.enable_combat_feel(true)
		for direction in [Vector2(1,1),Vector2(1,-1)]:
			actor.face_direction(direction)
			preload("res://tools/tests/V131RedrawPilotProbe.gd").sample_attack_pose(actor,.21)
			check(is_equal_approx(actor.sprite.scale.x,actor.sprite.scale.y),id+" live attack keeps aspect")
			check(is_zero_approx(actor.sprite.rotation),id+" live attack has no legacy rotation")
		actor.free()
		# Exercise the one-line rollback without touching the product file.
		Profiles.units.clear();Profiles.path_index.clear()
		var disabled: Dictionary=document.units[id]
		Profiles.load_profiles();Profiles.units[id]=disabled
		check(Profiles.for_unit(id,disabled.source_path).has("legacy_pose"),id+" legacy rollback")
		if id=="slime":
			# Original slime art must keep its original color.
			var restored:=Actor.new();add_child(restored)
			restored.unit_id=id;restored.faction=disabled.faction
			restored._configure_combat_sprite(disabled.source_path);restored.set_physics_process(false)
			check(restored.sprite.material==null,"slime rollback has no saturation material")
			restored.free()
		Profiles.units.clear();Profiles.path_index.clear()
	var f:=FileAccess.open("user://redraw-test.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":checks,"failures":failures},"\t"));f.close()
	print("FEEL_REDRAW_TEST checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
