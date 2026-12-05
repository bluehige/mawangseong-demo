extends RefCounted
## Zero-based frame/event indices. Presentation only; never schedules damage.
const PATH := "res://data/unit_visual_profiles.json"
const SLOT_NAMES := {"idle":"idle_down","move":"move_down","attack":"attack_down","skill":"skill_down","hit":"hit","death":"death","vanish":"vanish","down":"down"}
static var units: Dictionary = {}
static var path_index: Dictionary = {}
static var coverage_cache: Dictionary = {}

static func load_profiles() -> void:
	if not units.is_empty(): return
	var document: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	units = document.units
	# A single enabled flag per species restores its original profile.
	for id in document.get("redraw_profiles",{}):
		var redraw: Dictionary = document.redraw_profiles[id]
		if redraw.get("enabled",false): units[id] = redraw
	for id in units:
		for direction in units[id].directions:
			var entry: Dictionary = units[id].directions[direction]
			path_index[entry.sheet] = {"id":id,"direction":direction}

static func for_unit(id: String, path: String) -> Dictionary:
	load_profiles()
	var profile: Dictionary = units.get(id,{})
	if profile.is_empty(): return {}
	# A future promotion sharing the species ID must keep its own fallback art.
	if path==profile.get("source_path",""): return profile
	for entry in profile.directions.values():
		if path==entry.sheet: return profile
	var indexed: Dictionary = path_index.get(path,{})
	if not indexed.is_empty():
		var form: Dictionary = units[indexed.id]
		if str(form.get("monster_id",""))==id: return form
	return {}

static func direction_for_path(path: String) -> Dictionary:
	load_profiles()
	var indexed: Dictionary = path_index.get(path,{})
	return {} if indexed.is_empty() else units[indexed.id].directions[indexed.direction]

static func rect(values: Array) -> Rect2:
	return Rect2(values[0],values[1],values[2],values[3])

static func build_frames(sheet: Texture2D, entry: Dictionary) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var columns := int(entry.grid.columns)
	var cell := Vector2(entry.grid.cell_size[0],entry.grid.cell_size[1])
	for slot in entry.animations:
		var animation: Dictionary = entry.animations[slot]
		var name: String = SLOT_NAMES[slot]
		frames.add_animation(name)
		frames.set_animation_speed(name,float(animation.fps))
		frames.set_animation_loop(name,bool(animation.loop))
		for index in animation.frames:
			var texture: Texture2D
			if index is String:
				texture = load(index)
			else:
				var atlas := AtlasTexture.new(); atlas.atlas = sheet; atlas.filter_clip = true
				var geometry: Dictionary = entry.get("frame_geometry",{}).get(str(int(index)),{})
				atlas.region = rect(geometry.region) if geometry.has("region") else Rect2(Vector2(int(index)%columns,int(index)/columns)*cell,cell)
				if geometry.has("margin"): atlas.margin = rect(geometry.margin)
				if geometry.has("preview_bounds"): atlas.set_meta("uiux_visible_bounds",rect(geometry.preview_bounds))
				texture = atlas
			frames.add_frame(name,texture)
	return frames

static func animation_slot(animation: String) -> String:
	var base := animation.trim_suffix("_ne")
	for slot in SLOT_NAMES:
		if SLOT_NAMES[slot]==base: return slot
	return "idle"

static func head_coverage(geometry: Dictionary) -> Dictionary:
	var declared: Dictionary = geometry.get("head_coverage",{})
	if declared.is_empty(): return {}
	var key: String = str(declared.width)+"x"+str(declared.height)+":"+declared.alpha_zlib
	if not coverage_cache.has(key):
		var size := int(declared.width)*int(declared.height)
		coverage_cache[key] = {"data":Marshalls.base64_to_raw(declared.alpha_zlib).decompress(size,FileAccess.COMPRESSION_DEFLATE),"width":int(declared.width),"height":int(declared.height),"stride":1,"alpha_offset":0}
	return coverage_cache[key]
