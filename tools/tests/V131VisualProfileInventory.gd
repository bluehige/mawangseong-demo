extends Node
## Run against the unmodified renderer first; freezes its exact frame geometry.
const Actor = preload("res://scripts/units/ApprovedBattleUnit.gd")
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
var profiles := {}
var poses := []

func _ready() -> void:
	call_deferred("run")

func rect_array(r: Rect2) -> Array:
	return [r.position.x,r.position.y,r.size.x,r.size.y]

func digest(texture: Texture2D) -> String:
	var context := HashingContext.new(); context.start(HashingContext.HASH_SHA256)
	context.update(texture.get_image().get_data())
	return context.finish().hex_encode()

func head_coverage(texture: Texture2D) -> Dictionary:
	var pixels := Presentation.pixels(texture)
	var coverage := PackedByteArray(); coverage.resize(pixels.width*pixels.height)
	for i in coverage.size(): coverage[i] = pixels.data[i*4+3]
	return {"width":pixels.width,"height":pixels.height,"alpha_zlib":Marshalls.raw_to_base64(coverage.compress(FileAccess.COMPRESSION_DEFLATE))}

func run() -> void:
	var active: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v130r/upkeep.json")).monsters
	var timings: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_combat_timing.json")).units
	for faction in ["monster","enemy"]:
		var definitions: Dictionary = DataRegistry.monsters if faction=="monster" else DataRegistry.enemies
		var ids: Array = active.keys() if faction=="monster" else definitions.keys()
		ids.sort()
		for id in ids:
			var unit := Actor.new(); add_child(unit)
			unit.unit_id = id; unit.faction = faction
			unit._configure_combat_sprite(str(definitions[id].get("sprite",""))); unit.set_physics_process(false)
			var frames: SpriteFrames = unit.sprite.sprite_frames
			var timing: Dictionary = timings[id]
			var profile := {"faction":faction,"source_path":definitions[id].get("sprite",""),"legacy_pose":unit.combat_visual_profile.duplicate(true),"legacy_quarter":unit.quarter_art,"display_height":Presentation.battle_height(id),"display_height_exact":"%.17f" % Presentation.battle_height(id),"hp_offset":[0,-6],"name_offset":[3,-22],"base_name_offset":[-100,-32],"directions":{}}
			for direction in (["SE","NE"] if unit.quarter_art else ["SE"]):
				var path: String = unit.sprite_path.replace("_sheet.png","_sheet_ne.png") if direction=="NE" else unit.sprite_path
				var sheet: Texture2D = load(path)
				var entry := {"sheet":path,"grid":{"columns":4,"rows":4,"cell_size":[sheet.get_width()/4.0,sheet.get_height()/4.0]},"animations":{},"frame_geometry":{}}
				var slots := {"idle":[0,1],"down":[2,3],"move":[4,5,6,7],"attack":[8,9,10,11],"skill":[12,13,14,15]}
				for slot in slots:
					var animation: String = "down" if slot=="down" else slot+"_down"
					if direction=="NE": animation += "_ne"
					var spec := {"frames":slots[slot],"fps":frames.get_animation_speed(animation),"loop":frames.get_animation_loop(animation)}
					if slot=="attack":
						spec["strike_frame"] = int(timing.strike_frame)-1
						spec["projectile_frame"] = int(timing.strike_frame)-1 if timing.contact=="projectile" else null
						spec["frame_seconds"] = timing.frame_seconds
					entry.animations[slot] = spec
					for index in frames.get_frame_count(animation):
						var texture: Texture2D = frames.get_frame_texture(animation,index)
						var bounds := Presentation.visible_bounds(texture)
						var points := []
						for p in Presentation.visible_outline(texture): points.append([p.x,p.y])
						var geometry := {"bounds":rect_array(bounds),"outline":points,"pivot":[bounds.get_center().x,bounds.end.y],"image_sha256":digest(texture)}
						geometry["head_coverage"] = head_coverage(texture)
						if texture is AtlasTexture:
							geometry["region"] = rect_array(texture.region); geometry["margin"] = rect_array(texture.margin)
							if texture.has_meta("uiux_visible_bounds"): geometry["preview_bounds"] = rect_array(texture.get_meta("uiux_visible_bounds"))
						entry.frame_geometry[str(slots[slot][index])] = geometry
						unit.sprite.animation = animation; unit.sprite.frame = index; unit.sprite.pause()
						for flip in [false,true]:
							unit.sprite.flip_h = flip
							for state in ["idle","move","attack","hit","down"]:
								unit.velocity = Vector2(32,12) if state=="move" else Vector2.ZERO
								unit.walk_phase = .7; unit.visual_phase = .4
								unit.attack_anim_timer = .21 if state=="attack" else 0.0
								unit.hit_anim_timer = .09 if state=="hit" else 0.0
								unit.down = state=="down"; unit._apply_visual_pose()
								poses.append({"id":id,"animation":animation,"frame":index,"flip":unit.sprite.flip_h,"state":state,"scale":[unit.sprite.scale.x,unit.sprite.scale.y],"position":[unit.visual_body.position.x,unit.visual_body.position.y],"rotation":unit.sprite.rotation,"body":rect_array(unit.visible_body_rect()),"head":[unit.combat_anchor_local("head").x,unit.combat_anchor_local("head").y]})
				entry["pivot"] = entry.frame_geometry["0"].pivot
				entry["body_height"] = entry.frame_geometry["0"].bounds[3]
				profile.directions[direction] = entry
			profiles[id] = profile
			unit.free()
	var file := FileAccess.open("res://tmp/v131_feel/stage3/legacy-inventory.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema":1,"units":profiles,"poses":poses},"\t")); file.close()
	print("FEEL_INVENTORY species=",profiles.size()," poses=",poses.size())
	get_tree().quit()
