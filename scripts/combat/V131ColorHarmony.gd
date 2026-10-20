extends Node
## Opt-in A prototype. The QA EXE alone connects B candidates.
const ShaderSource = preload("res://scripts/combat/v131_color_harmony.gdshader")
# Strong yellow clusters in the existing painted lamps (source pixel coordinates).
# Gold vault/treasure reflections are deliberately excluded.
const FLAME_PIXELS := {"interiors/throne.png":[Vector2(219.53,357.50),Vector2(497.61,268.04)],"interiors/watchtower.png":[Vector2(225.16,255.14)],"interiors/barracks.png":[Vector2(206.65,240.44),Vector2(318.40,208.78)]}
var enabled := false
var surfaces: Array = []
var actors: Array = []
var flames: Array[Vector2] = []
var map_material: ShaderMaterial

func setup(view: Control) -> void:
	for item in view.world.get_children():
		if not item is Sprite2D or item.has_meta("defense_site"): continue
		surfaces.append({"node":item,"material":item.material})
		# Coordinates refer to the original painted flame, not a new light graphic.
		var asset := str(item.get_meta("map_asset",""))
		for pixel in FLAME_PIXELS.get(asset,[]): flames.append(item.transform*pixel)
	set_enabled(bool(ProjectSettings.get_setting("debug/v131_color_harmony_prototype",false)))

func material_for(actor: bool, chroma: bool = false, ground: bool = false) -> ShaderMaterial:
	var result := ShaderMaterial.new(); result.shader = ShaderSource
	result.set_shader_parameter("actor",actor)
	result.set_shader_parameter("chroma_key",chroma)
	result.set_shader_parameter("ground_projection",ground)
	return result

func bind(unit: Node) -> void:
	var shadow := Sprite2D.new(); shadow.name = "HarmonyRasterContactShadow"
	shadow.z_index = -1; shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shadow.material = material_for(true,unit.requires_sprite_chroma,true)
	unit.map_visual.add_child(shadow)
	actors.append({"unit":unit,"original":unit.sprite.material,"material":material_for(true,unit.requires_sprite_chroma),"shadow":shadow})
	unit.sprite.material = actors[-1].material if enabled else actors[-1].original
	shadow.visible = enabled

func set_enabled(value: bool) -> void:
	if value and not enabled:
		for row in actors:
			if is_instance_valid(row.unit): row.original = row.unit.sprite.material
	enabled = value
	if value and map_material==null: map_material = material_for(false)
	for row in surfaces:
		if is_instance_valid(row.node): row.node.material = map_material if enabled else row.material
	for row in actors:
		if is_instance_valid(row.unit):
			row.unit.sprite.material = row.material if enabled else row.original
			row.shadow.visible = enabled
	set_process(enabled)

func _process(_delta: float) -> void:
	for index in range(actors.size()-1,-1,-1):
		var row: Dictionary = actors[index]
		if not is_instance_valid(row.unit): actors.remove_at(index); continue
		var unit: Node = row.unit
		# Live body changes rebuild native materials; retain the new one for rollback.
		if unit.sprite.material!=row.material:
			row.original = unit.sprite.material; unit.sprite.material = row.material
		var frame: Texture2D = unit.sprite.sprite_frames.get_frame_texture(unit.sprite.animation,unit.sprite.frame)
		var uv := Rect2(0,0,1,1)
		var source: Texture2D = frame
		if frame is AtlasTexture: uv = Rect2(frame.region.position/frame.atlas.get_size(),frame.region.size/frame.atlas.get_size())
		if frame is AtlasTexture: source = frame.atlas
		var region := Vector4(uv.position.x,uv.position.y,uv.end.x,uv.end.y)
		row.material.set_shader_parameter("actor_texture",source)
		row.shadow.material.set_shader_parameter("actor_texture",source)
		row.material.set_shader_parameter("frame_uv",region)
		row.material.set_shader_parameter("chroma_key",unit.requires_sprite_chroma)
		row.shadow.material.set_shader_parameter("frame_uv",region)
		row.shadow.material.set_shader_parameter("chroma_key",unit.requires_sprite_chroma)
		row.shadow.texture = frame
		row.shadow.flip_h = unit.sprite.flip_h
		row.shadow.scale = Vector2(unit.sprite.scale.x,absf(unit.sprite.scale.y)*0.16)
		row.shadow.position = Vector2(-unit.visual_body.position.x*0.1,5)
		row.shadow.visible = unit.is_alive() and unit.sprite.visible
		var nearest := Vector2.ZERO; var distance := INF
		for flame in flames:
			var d: float = unit.position.distance_squared_to(flame)
			if d<distance: distance = d; nearest = flame-unit.position
		if unit.sprite.flip_h: nearest.x *= -1
		row.material.set_shader_parameter("torch_direction",nearest.normalized())
		row.material.set_shader_parameter("torch_strength",0.18*clampf(1.0-sqrt(distance)/700.0,0.0,1.0))

func _exit_tree() -> void:
	for row in surfaces:
		if is_instance_valid(row.node): row.node.material = row.material
	for row in actors:
		if is_instance_valid(row.unit): row.unit.sprite.material = row.original
