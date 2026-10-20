extends "res://tools/tests/V131VisualProfileInventory.gd"
const Profiles = preload("res://scripts/units/UnitVisualProfiles.gd")
const Feel = preload("res://scripts/combat/V131CombatFeel.gd")
var checks := 0
var failures := []
var max_delta := 0.0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok and failures.size()<20: failures.append(label)

func compare(a: Array, b: Array, label: String) -> void:
	var delta := 0.0
	for i in a.size(): delta = maxf(delta,absf(float(a[i])-float(b[i])))
	max_delta = maxf(max_delta,delta)
	if delta>.0001 and failures.size()<2: print("FEEL_DELTA ",label," actual=",a," expected=",b)
	check(delta<=.0001,label)

func run() -> void:
	var baseline: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tmp/v131_feel/stage3/legacy-inventory.json"))
	Profiles.load_profiles()
	check(Profiles.units.size()==57,"57 migrated species")
	var actors := {}
	for id in baseline.units:
		var old: Dictionary = baseline.units[id]
		var unit := Actor.new(); add_child(unit); actors[id] = unit
		unit.unit_id = id; unit.faction = old.faction
		unit._configure_combat_sprite(old.source_path); unit.set_physics_process(false)
		check(not unit.unit_visual_profile.is_empty(),id+" has profile")
		check(is_equal_approx(unit.declared_display_height(),Presentation.battle_height(id)),id+" 1.4x height")
		for direction in old.directions:
			var entry: Dictionary = old.directions[direction]
			for slot in entry.animations:
				var name: String = Profiles.SLOT_NAMES[slot]+("_ne" if direction=="NE" else "")
				var spec: Dictionary = entry.animations[slot]
				check(unit.sprite.sprite_frames.get_frame_count(name)==spec.frames.size(),id+name+" frame count")
				check(unit.sprite.sprite_frames.get_animation_speed(name)==spec.fps and unit.sprite.sprite_frames.get_animation_loop(name)==spec.loop,id+name+" fps/loop")
				for index in spec.frames.size():
					check(digest(unit.sprite.sprite_frames.get_frame_texture(name,index))==entry.frame_geometry[str(int(spec.frames[index]))].image_sha256,id+name+str(index)+" pixel identity")
					var geometry: Dictionary = entry.frame_geometry[str(int(spec.frames[index]))]
					var coverage := Profiles.head_coverage(geometry)
					var image: Image = unit.sprite.sprite_frames.get_frame_texture(name,index).get_image()
					image.convert(Image.FORMAT_RGBA8)
					var pixels := image.get_data(); var same := true
					for px in coverage.data.size():
						if coverage.data[px]!=pixels[px*4+3]: same = false; break
					check(same and coverage.width==image.get_width() and coverage.height==image.get_height(),id+name+" declared head coverage")
		var feel := Feel.new(); feel.setup(unit)
		check(is_equal_approx(feel.contact_seconds(),.16),id+" contact remains 160ms")
		feel.dispose()
		check(unit.visual_animation("death")=="down" and unit.visual_animation("vanish")=="down" and unit.visual_animation("hit")=="idle_down",id+" optional fallbacks")
	for pose in baseline.poses:
		var unit: Node = actors[pose.id]
		unit.sprite.animation = pose.animation; unit.sprite.frame = int(pose.frame); unit.sprite.pause()
		unit.sprite.flip_h = pose.flip
		unit.velocity = Vector2(32,12) if pose.state=="move" else Vector2.ZERO
		unit.walk_phase = .7; unit.visual_phase = .4
		unit.attack_anim_timer = .21 if pose.state=="attack" else 0.0
		unit.hit_anim_timer = .09 if pose.state=="hit" else 0.0
		unit.down = pose.state=="down"; unit._apply_visual_pose()
		compare([unit.sprite.scale.x,unit.sprite.scale.y],pose.scale,"scale "+pose.id)
		compare([unit.sprite.rotation],[pose.rotation],"rotation "+pose.id)
		compare([unit.visual_body.position.x,unit.visual_body.position.y],pose.position,"pivot "+pose.id)
		compare(rect_array(unit.visible_body_rect()),pose.body,"body "+pose.id)
		compare([unit.combat_anchor_local("head").x,unit.combat_anchor_local("head").y],pose.head,"head "+pose.id)
	for unit in actors.values(): unit.free()
	check(Presentation.alpha_bounds.is_empty() and Presentation.alpha_outlines.is_empty(),"migrated poses never calculate alpha bounds/outlines")
	check(Presentation.alpha_pixels.is_empty(),"profile renderer never reads texture alpha")
	await example_test()
	var result := {"checks":checks,"failures":failures,"pose_count":baseline.poses.size(),"max_coordinate_delta":max_delta,"tolerance":.0001}
	var file := FileAccess.open("res://tmp/v131_feel/stage3/profile-test.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"\t")); file.close()
	print("FEEL_PROFILES checks=",checks," poses=",baseline.poses.size()," max_delta=",max_delta," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func example_test() -> void:
	var example: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/tests/fixtures/unit_visual_redraw_example.json")).units.virtual_redraw_qa
	for cell_size in [256,192]:
		var profile: Dictionary = example.duplicate(true)
		var image := Image.create(cell_size*6,cell_size*5,false,Image.FORMAT_RGBA8)
		image.fill(Color(.2,.5,.6,1))
		for direction in profile.directions:
			var entry: Dictionary = profile.directions[direction]
			entry.grid.cell_size = [cell_size,cell_size]
			entry.pivot = [cell_size/2,cell_size-24]
			entry.body_height = cell_size-40; entry.body_width = cell_size-60
			entry.sheet = "res://tmp/v131_feel/stage3/virtual_%s_%d.png" % [direction,cell_size]
			var texture := ImageTexture.create_from_image(image); texture.take_over_path(entry.sheet)
			Profiles.path_index[entry.sheet] = {"id":"virtual_redraw_qa","direction":direction}
			# Keep the textures alive until the actor loads both cached resources.
			entry["qa_texture"] = texture
		profile["source_path"] = profile.directions.SE.sheet
		Profiles.units["virtual_redraw_qa"] = profile
		var unit := Actor.new(); add_child(unit); unit.unit_id = "virtual_redraw_qa"; unit.faction = "enemy"
		unit._configure_combat_sprite(profile.source_path); unit.set_physics_process(false)
		for direction in profile.directions:
			var entry: Dictionary = profile.directions[direction]
			for slot in entry.animations:
				var name: String = Profiles.SLOT_NAMES[slot]+("_ne" if direction=="NE" else "")
				check(unit.sprite.sprite_frames.get_frame_count(name)==entry.animations[slot].frames.size(),str(cell_size)+name+" new slots")
				unit._play_animation(name,true); unit._apply_visual_pose()
				check(is_finite(unit.visual_body.position.y),"declared pivot loaded")
		check(unit.visual_animation("death")=="death" and unit.visual_animation("hit_ne")=="hit_ne","new slots selected")
		unit._play_animation("attack_down"); unit.sprite.frame = 2; unit._apply_visual_pose()
		var before: Vector2 = unit.visual_body.position
		profile.directions.SE.pivot[0] += 7
		unit._apply_visual_pose()
		check(unit.visual_body.position!=before,"pivot follows declaration independently of alpha")
		var feel := Feel.new(); feel.setup(unit); feel.begin_attack(func(): pass); feel.tick(.1)
		check(unit.sprite.frame==1 and is_equal_approx(feel.contact_seconds(),.2),"six-frame metadata timing loads")
		feel.tick(.3)
		check(unit.sprite.frame==4 and feel.attack_elapsed>=0,"new attack retains six-frame recovery")
		feel.dispose()
		unit.sprite.sprite_frames.add_animation("vanish")
		unit.sprite.sprite_frames.set_animation_loop("vanish",false)
		unit.sprite.sprite_frames.set_animation_speed("vanish",10)
		for i in 2: unit.sprite.sprite_frames.add_frame("vanish",unit.sprite.sprite_frames.get_frame_texture("death",i))
		unit.map_visual = Node2D.new(); add_child(unit.map_visual)
		unit.down = true; unit._update_animation()
		var effects := preload("res://scripts/combat/V131CombatEffects.gd").new()
		effects.data = JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_combat_effects.json"))
		effects.down(unit); effects.tick(.21)
		check(unit.sprite.animation=="death" and unit.sprite.frame==2,"dedicated death progresses four frames")
		effects.tick(.20)
		check(unit.sprite.animation=="vanish" and unit.sprite.frame==0,"optional vanish follows death")
		effects.tick(.2)
		check(unit.map_visual.modulate.a<1,"fade follows optional vanish")
		check(unit.hp==1 and unit.attack_cooldown==0,"optional slots do not deal damage or set cooldown")
		unit.free()
	check(Profiles.for_unit("no_such_species","unknown.png").is_empty(),"unknown species fallback")
	check(Profiles.for_unit("goblin","res://future_promotion_sheet.png").is_empty(),"unknown promotion fallback")
	var plain := ImageTexture.create_from_image(Image.create(768,768,false,Image.FORMAT_RGBA8))
	check(Actor._build_sheet_animation_frames(plain).get_frame_count("attack_down")==4,"unprofiled legacy sheet fallback")
