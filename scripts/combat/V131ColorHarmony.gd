extends Node
## Body-only color harmony. No global canvas modulation, UI or hit effects.
const ShaderSource = preload("res://scripts/combat/v131_color_harmony.gdshader")
static var tuning: Dictionary = {}
# Strong yellow clusters in the existing painted lamps (source pixel coordinates).
# Gold vault/treasure reflections are deliberately excluded.
const FLAME_PIXELS := {"interiors/throne.png":[Vector2(219.53,357.50),Vector2(497.61,268.04)],"interiors/watchtower.png":[Vector2(225.16,255.14)],"interiors/barracks.png":[Vector2(206.65,240.44),Vector2(318.40,208.78)]}
var enabled := false
var preview_mode := false
var surfaces: Array = []
var actors: Array = []
var preview_actors: Array = []
var flames: Array[Vector2] = []
var map_material: ShaderMaterial
var profile := "strong"

func setup(view: Control) -> void:
	preview_mode = false
	if tuning.is_empty(): tuning = JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_color_harmony.json"))
	for item in view.world.get_children():
		if not item is Sprite2D or item.has_meta("defense_site"): continue
		surfaces.append({"node":item,"material":item.material})
		# Coordinates refer to the original painted flame, not a new light graphic.
		var asset := str(item.get_meta("map_asset",""))
		for pixel in FLAME_PIXELS.get(asset,[]): flames.append(item.transform*pixel)
	UISettings.color_harmony_changed.connect(set_enabled)
	# Desktop animations can advance after this node's idle processing. Bind
	# coverage, contact shadow and torch direction only once the live pose is final.
	if not UISettings.is_mobile_input():
		RenderingServer.frame_pre_draw.connect(sync_desktop_draw)
	set_enabled(UISettings.color_harmony_enabled)

func setup_management(view: Control) -> void:
	preview_mode = true
	if tuning.is_empty(): tuning = JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_color_harmony.json"))
	for item in view.world.get_children():
		if not item is Sprite2D or item.has_meta("defense_site"): continue
		surfaces.append({"node":item,"material":item.material})
		var asset := str(item.get_meta("map_asset",""))
		for pixel in FLAME_PIXELS.get(asset,[]): flames.append(item.transform*pixel)
	UISettings.color_harmony_changed.connect(set_enabled)
	set_enabled(UISettings.color_harmony_enabled)

func material_for(actor: bool, chroma: bool = false, ground: bool = false) -> ShaderMaterial:
	var result := ShaderMaterial.new(); result.shader = ShaderSource
	result.set_shader_parameter("actor",actor)
	# AnimatedSprite's native coverage follows its frame atomically. A cached
	# atlas rectangle can lag an animation transition and erase the live body.
	result.set_shader_parameter("live_actor_alpha",actor and UISettings.is_mobile_input())
	result.set_shader_parameter("chroma_key",chroma)
	result.set_shader_parameter("ground_projection",ground)
	return result

func configure(row: Dictionary) -> void:
	var values: Dictionary = tuning[profile].duplicate(true)
	var species: Dictionary = tuning.species.get(row.unit.unit_id,{}) if profile=="strong" else {}
	for key in ["saturation","brightness"]: values[key] *= float(species.get(key,1.0))
	values.palette_bias += float(species.get("palette_bias",0.0))
	for key in values:
		if key=="torch_strength": continue
		var value = values[key]
		if value is Array: value = Vector3(value[0],value[1],value[2])
		row.material.set_shader_parameter(key,value)
	# Apply the approved redraw-only HSV adjustment after the existing harmony.
	row.material.set_shader_parameter("redraw_saturation",float(row.unit.unit_visual_profile.get("saturation",1.0)))
	row.shadow.material.set_shader_parameter("shadow_opacity",values.shadow_opacity)
	row.species = row.unit.unit_id

# Retain the exact previous A for reproducible comparison, not a user setting.
func set_profile(value: String) -> void:
	profile = value if value in ["strong","weak"] else "strong"
	for row in actors:
		if is_instance_valid(row.unit): configure(row)

func bind(unit: Node) -> void:
	var shadow := Sprite2D.new(); shadow.name = "HarmonyRasterContactShadow"
	shadow.z_index = -1; shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shadow.material = material_for(true,unit.requires_sprite_chroma,true)
	unit.map_visual.add_child(shadow)
	actors.append({"unit":unit,"original":unit.sprite.material,"material":material_for(true,unit.requires_sprite_chroma),"shadow":shadow})
	configure(actors[-1])
	unit.sprite.material = actors[-1].material if enabled else actors[-1].original
	shadow.visible = enabled
	if UISettings.is_mobile_input():
		unit.sprite.frame_changed.connect(sync_mobile_frame.bind(actors[-1]))
		sync_mobile_frame(actors[-1])

func sync_mobile_frame(row: Dictionary) -> void:
	if not is_instance_valid(row.unit) or not is_instance_valid(row.shadow): return
	var unit: Node = row.unit
	if unit.sprite.sprite_frames==null or not unit.sprite.sprite_frames.has_animation(unit.sprite.animation): return
	var frame: Texture2D = unit.sprite.sprite_frames.get_frame_texture(unit.sprite.animation,unit.sprite.frame)
	if frame==null: return
	var key := [frame.get_instance_id(),unit.requires_sprite_chroma]
	if row.get("frame_key",[])==key: return
	row.frame_key = key
	row.shadow.texture = frame
	var source: Texture2D = frame.atlas if frame is AtlasTexture else frame
	var uv := Rect2(frame.region.position/source.get_size(),frame.region.size/source.get_size()) if frame is AtlasTexture else Rect2(0,0,1,1)
	var region := Vector4(uv.position.x,uv.position.y,uv.end.x,uv.end.y)
	for material in [row.material,row.shadow.material]:
		material.set_shader_parameter("actor_texture",source)
		material.set_shader_parameter("frame_uv",region)
		material.set_shader_parameter("chroma_key",unit.requires_sprite_chroma)

func bind_preview(holder: Node2D, sprite: AnimatedSprite2D, species_id: String, saturation: float = 1.0) -> void:
	preview_actors = preview_actors.filter(func(r): return is_instance_valid(r.sprite))
	var shadow := Sprite2D.new(); shadow.name = "HarmonyRasterContactShadow"
	shadow.z_index = -1; shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shadow.material = material_for(true,false,true)
	holder.add_child(shadow)
	var mat := material_for(true,false)
	var values: Dictionary = tuning[profile].duplicate(true)
	var species: Dictionary = tuning.species.get(species_id,{}) if profile=="strong" else {}
	for key in ["saturation","brightness"]: values[key] *= float(species.get(key,1.0))
	values.palette_bias += float(species.get("palette_bias",0.0))
	for key in values:
		if key=="torch_strength": continue
		var value = values[key]
		if value is Array: value = Vector3(value[0],value[1],value[2])
		mat.set_shader_parameter(key,value)
	mat.set_shader_parameter("redraw_saturation",saturation)
	shadow.material.set_shader_parameter("shadow_opacity",values.shadow_opacity)
	var nearest := Vector2.ZERO; var distance := INF
	for flame in flames:
		var d: float = holder.position.distance_squared_to(flame)
		if d<distance: distance = d; nearest = flame-holder.position
	if sprite.flip_h: nearest.x *= -1
	mat.set_shader_parameter("torch_direction",nearest.normalized())
	mat.set_shader_parameter("torch_strength",float(tuning[profile].torch_strength)*clampf(1.0-sqrt(distance)/700.0,0.0,1.0))
	var row := {"holder":holder,"sprite":sprite,"original":sprite.material,"material":mat,"shadow":shadow}
	preview_actors.append(row)
	sprite.material = mat if enabled else row.original
	shadow.visible = enabled
	sprite.frame_changed.connect(_sync_preview_frame.bind(row))
	_sync_preview_frame(row)

func _sync_preview_frame(row: Dictionary) -> void:
	if not is_instance_valid(row.sprite) or not is_instance_valid(row.shadow): return
	var sprite: AnimatedSprite2D = row.sprite
	if sprite.sprite_frames==null or not sprite.sprite_frames.has_animation(sprite.animation): return
	var frame: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
	if frame==null: return
	var source: Texture2D = frame.atlas if frame is AtlasTexture else frame
	var uv := Rect2(frame.region.position/source.get_size(),frame.region.size/source.get_size()) if frame is AtlasTexture else Rect2(0,0,1,1)
	var region := Vector4(uv.position.x,uv.position.y,uv.end.x,uv.end.y)
	for material in [row.material,row.shadow.material]:
		material.set_shader_parameter("actor_texture",source)
		material.set_shader_parameter("frame_uv",region)
		material.set_shader_parameter("chroma_key",false)
	row.shadow.texture = frame
	row.shadow.flip_h = sprite.flip_h
	row.shadow.flip_v = sprite.flip_v
	row.shadow.centered = sprite.centered; row.shadow.offset = sprite.offset
	row.shadow.scale = Vector2(sprite.scale.x,absf(sprite.scale.y)*0.16)
	row.shadow.position = Vector2(sprite.position.x,sprite.position.y*0.16+2.0)

func set_enabled(value: bool) -> void:
	if value and not enabled:
		for row in actors:
			if is_instance_valid(row.unit): row.original = row.unit.sprite.material
		for row in preview_actors:
			if is_instance_valid(row.sprite): row.original = row.sprite.material
	enabled = value
	if value and map_material==null: map_material = material_for(false)
	for row in surfaces:
		if is_instance_valid(row.node): row.node.material = map_material if enabled else row.material
	for row in actors:
		if is_instance_valid(row.unit):
			row.unit.sprite.material = row.material if enabled else row.original
			row.shadow.visible = enabled
	for row in preview_actors:
		if is_instance_valid(row.sprite):
			row.sprite.material = row.material if enabled else row.original
		if is_instance_valid(row.shadow): row.shadow.visible = enabled
	set_process(enabled and UISettings.is_mobile_input() and not preview_mode)

func sync_desktop_draw() -> void:
	if enabled: _process(0.0)

func _process(_delta: float) -> void:
	for index in range(actors.size()-1,-1,-1):
		var row: Dictionary = actors[index]
		if not is_instance_valid(row.unit): actors.remove_at(index); continue
		var unit: Node = row.unit
		if row.species!=unit.unit_id: configure(row)
		# Live body changes rebuild native materials; retain the new one for rollback.
		if unit.sprite.material!=row.material:
			row.original = unit.sprite.material; unit.sprite.material = row.material
			row.material.set_shader_parameter("redraw_saturation",float(unit.unit_visual_profile.get("saturation",1.0)))
		var frame: Texture2D = unit.sprite.sprite_frames.get_frame_texture(unit.sprite.animation,unit.sprite.frame)
		var uv := Rect2(0,0,1,1)
		var source: Texture2D = frame
		if frame is AtlasTexture: uv = Rect2(frame.region.position/frame.atlas.get_size(),frame.region.size/frame.atlas.get_size())
		if frame is AtlasTexture: source = frame.atlas
		var region := Vector4(uv.position.x,uv.position.y,uv.end.x,uv.end.y)
		if UISettings.is_mobile_input(): sync_mobile_frame(row)
		else:
			row.material.set_shader_parameter("actor_texture",source)
			row.shadow.material.set_shader_parameter("actor_texture",source)
			row.material.set_shader_parameter("frame_uv",region)
			row.material.set_shader_parameter("chroma_key",unit.requires_sprite_chroma)
			row.shadow.material.set_shader_parameter("frame_uv",region)
			row.shadow.material.set_shader_parameter("chroma_key",unit.requires_sprite_chroma)
		row.shadow.texture = frame
		row.shadow.flip_h = unit.sprite.flip_h
		row.shadow.flip_v = unit.sprite.flip_v
		row.shadow.centered = unit.sprite.centered; row.shadow.offset = unit.sprite.offset
		row.shadow.scale = Vector2(unit.sprite.scale.x,absf(unit.sprite.scale.y)*0.16)
		row.shadow.position = Vector2(unit.visual_body.position.x,unit.visual_body.position.y*0.16+2.0)
		row.shadow.visible = unit.is_alive() and unit.sprite.visible
		if UISettings.is_mobile_input():
			var torch_key := [unit.position,unit.sprite.flip_h,profile]
			if row.get("torch_key",[])==torch_key: continue
			row.torch_key = torch_key
		var nearest := Vector2.ZERO; var distance := INF
		for flame in flames:
			var d: float = unit.position.distance_squared_to(flame)
			if d<distance: distance = d; nearest = flame-unit.position
		if unit.sprite.flip_h: nearest.x *= -1
		row.material.set_shader_parameter("torch_direction",nearest.normalized())
		row.material.set_shader_parameter("torch_strength",float(tuning[profile].torch_strength)*clampf(1.0-sqrt(distance)/700.0,0.0,1.0))

func _exit_tree() -> void:
	for row in surfaces:
		if is_instance_valid(row.node): row.node.material = row.material
	for row in actors:
		if is_instance_valid(row.unit): row.unit.sprite.material = row.original
	for row in preview_actors:
		if is_instance_valid(row.sprite): row.sprite.material = row.original
