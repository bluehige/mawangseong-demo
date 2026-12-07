extends RefCounted
## Texture assembly only: every visible surface is sampled GPT raster artwork.
const Layout = preload("res://scripts/map_builder/ApprovedMapLayout.gd")
const ART := "res://assets/maps/v130r_step2/"
const Placement = preload("res://scripts/map_builder/ApprovedPlacement.gd")
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
const DECOR_VISUALS := {
	"torch": {"path": "res://assets/props/decor/prop_small_brazier_back.png", "tint": Color(1.0, 0.92, 0.72, 1.0), "height": 58.0},
	"brazier": {"path": "res://assets/props/decor/prop_small_brazier_back.png", "tint": Color(1.0, 0.68, 0.46, 1.0), "height": 64.0},
	"banner": {"path": "res://assets/ui/kit/icons/icon_tactics_128.png", "tint": Color("#d8abff"), "height": 56.0},
	"skulls": {"path": "res://assets/ui/kit/icons/icon_infamy_128.png", "tint": Color("#efe5c8"), "height": 50.0},
	"crystal": {"path": "res://assets/ui/kit/icons/icon_mana_128.png", "tint": Color("#cc9eff"), "height": 54.0},
	"statue": {"path": "res://assets/maps/v130r_step2/ui/build_fear_statue.png", "tint": Color("#c8d6f0"), "height": 64.0},
}

static func populate(view: Control, s: Dictionary) -> void:
	for child in view.world.get_children(): child.free()
	var bg: Dictionary = view.state.background
	var background: Sprite2D = view.image_node(bg.asset,Vector2(bg.position[0],bg.position[1]))
	background.name = "DynamicCaveBackground"
	background.scale = Vector2(bg.size[0],bg.size[1])/background.texture.get_size()
	var extent := Placement.dimensions(s)
	if s.get("grade","E") in ["F","D","C"]:
		cliffs(view,extent)
	else:
		for item in view.state.draw_list:
			if item.asset.begins_with("assembled/cliff_"):
				view.image_node(item.asset,Vector2(item.position[0],item.position[1]))
	for x in range(extent.x):
		if not s.water.has(Vector2i(x,0)): piece(view,"perimeter/edge_nw.png",view.project(Vector2(x,1)))
	for y in range(extent.y):
		if not s.water.has(Vector2i(extent.x-1,y)): piece(view,"perimeter/edge_ne.png",view.project(Vector2(extent.x-1,y+1)))
	for kind in ["floor","water","road"]:
		for y in range(extent.y):
			for x in range(extent.x):
				var c := Vector2i(x,y)
				if kind=="water" and not s.water.has(c): continue
				if kind=="road" and (not s.road_cells.has(c) or s.water.has(c)): continue
				var index: int = view.terrain_data.cell_index[str(x)+","+str(y)]
				var texture := AtlasTexture.new()
				if s.get("grade","") in ["D","C"] and kind=="floor":
					texture.atlas = view.texture("res://assets/maps/v130r_step10/floor_"+str(s.grade).to_lower()+"_cells.png")
				else:
					if s.get("grade","") in ["D","C"]: index %= 576
					texture.atlas = view.texture(ART+kind+"_cells.png")
				texture.region = Rect2((index%16)*130,(index/16)*66,130,66)
				texture.filter_clip = true
				var tile := Sprite2D.new()
				tile.centered = false; tile.texture = texture
				tile.position = view.project(Vector2(c))+Vector2(-1,-33)
				view.world.add_child(tile)
		if kind!="floor":
			# Water remains beneath bridge decks. Roads terminate at the bank.
			var cells: Dictionary = s.water if kind=="water" else s.road_cells.duplicate()
			if kind=="road":
				for c in s.water: cells.erase(c)
			edges(view,kind,cells)
	piece(view,"terrain/entrance_external_road.png",view.project(Vector2(0,9)))
	var objects: Array = []
	bridges(view,s,objects)
	for b in s.buildings: building(view,s,b,objects)
	for trap in s.traps:
		var cell := Vector2(trap.cell[0]+.5,trap.cell[1]+.5)
		objects.append(record("traps/"+str(trap.kind)+".png",view.project(cell)))
	# Every site is empty until an individual roster member occupies it.
	for id in s.defense_points:
		for c in s.defense_points[id]:
			var highlight: Sprite2D = view.cell_highlight(view.world,c,Color(.9,.65,.15,.18))
			highlight.set_meta("defense_site",id)
	for i in range(objects.size()): objects[i]["insertion"] = i
	objects.sort_custom(func(a,b): return a.depth<b.depth or (a.depth==b.depth and a.insertion<b.insertion))
	for r in objects:
		var sprite := piece(view,r.asset,r.anchor)
		sprite.flip_h = bool(r.get("flip_h",false))
		var depth_slot := Presentation.depth(Vector2(0,r.depth))
		sprite.z_index = depth_slot
		sprite.set_meta("map_depth",depth_slot)
		sprite.set_meta("map_asset",r.asset)
	piece(view,"bridge/entrance_bridge.png",view.project(Vector2(-1.7,9)))
	for dec in s.get("decorations", []):
		if not (dec is Dictionary):
			continue
		var dec_id := str(dec.get("id", ""))
		var cell_arr = dec.get("cell", [])
		if not DECOR_VISUALS.has(dec_id) or not (cell_arr is Array) or cell_arr.size() != 2:
			continue
		var spec: Dictionary = DECOR_VISUALS[dec_id]
		var tex: Texture2D = view.texture(str(spec.path))
		if tex == null:
			continue
		var anchor: Vector2 = view.project(Vector2(float(cell_arr[0]) + 0.5, float(cell_arr[1]) + 0.5))
		var sprite := Sprite2D.new()
		sprite.texture = tex
		var s_val := float(spec.height) / maxf(1.0, tex.get_size().y)
		sprite.scale = Vector2.ONE * s_val
		sprite.position = anchor + Vector2(0.0, -float(spec.height) * 0.42)
		sprite.modulate = spec.tint
		sprite.z_index = Presentation.depth(Vector2(0, anchor.y))
		sprite.set_meta("map_decor_id", dec_id)
		sprite.set_meta("map_decor_cell", Vector2i(int(cell_arr[0]), int(cell_arr[1])))
		view.world.add_child(sprite)

static func record(asset: String, anchor: Vector2, extra: float = 0) -> Dictionary:
	return {"asset":asset,"anchor":anchor,"depth":anchor.y+extra}

static func piece(view: Control, asset: String, anchor: Vector2, parent: Node = null) -> Sprite2D:
	if asset.begins_with("dc/"): view.textures[asset] = view.texture("res://assets/maps/v130r_step10/"+asset.trim_prefix("dc/"))
	var default_pivot: Array = [64, 80] if asset == "traps/fear_statue.png" else [64, 56]
	var pivot: Array = view.state.assets.get(asset, {}).get("pivot", default_pivot)
	var sprite: Sprite2D = view.image_node(asset,(anchor-Vector2(pivot[0],pivot[1])).round())
	if parent!=null: sprite.reparent(parent)
	return sprite

static func edges(view: Control, kind: String, cells: Dictionary) -> void:
	var runs := {}
	for c: Vector2i in cells:
		for spec in [[Vector2i.UP,"x",c.y,c.x],[Vector2i.DOWN,"x",c.y+1,c.x],[Vector2i.LEFT,"y",c.x,c.y],[Vector2i.RIGHT,"y",c.x+1,c.y]]:
			if cells.has(c+spec[0]): continue
			var key := str(spec[1])+":"+str(spec[2])
			if not runs.has(key): runs[key] = []
			runs[key].append(spec[3])
	var keys: Array = runs.keys(); keys.sort()
	for key in keys:
		var values: Array = runs[key]; values.sort()
		var axis: String = key.split(":")[0]
		var fixed := int(key.split(":")[1])
		var phase := 0
		var previous := -999
		for v in values:
			if v!=previous+1: phase = 0
			var a := Vector2(v,fixed) if axis=="x" else Vector2(fixed,v)
			var pa: Vector2 = view.project(a)
			var side := "up" if axis=="x" else "down"
			var sprite := Sprite2D.new()
			sprite.texture = view.texture(ART+kind+"_"+side+"_"+str(phase%4)+".png")
			sprite.centered = false
			sprite.position = pa+Vector2(0,-35 if side=="up" else -3)
			view.world.add_child(sprite)
			phase += 1; previous = v
	var extent := Placement.dimensions(view.placement)
	for y in range(extent.y+1):
		for x in range(extent.x+1):
			var q := [cells.has(Vector2i(x-1,y-1)),cells.has(Vector2i(x,y-1)),cells.has(Vector2i(x,y)),cells.has(Vector2i(x-1,y))]
			var count := q.count(true)
			if count in [1,3]:
				var type := "outer" if count==1 else "inner"
				var index := q.find(count==1)
				piece(view,kind+"/"+type+"_corner_q"+str(index)+".png",view.project(Vector2(x,y)))

static func bridges(view: Control, s: Dictionary, objects: Array) -> void:
	var seen := {}
	for c: Vector2i in s.bridges:
		if seen.has(c): continue
		var todo: Array = [c]
		var lo := c; var hi := c
		while not todo.is_empty():
			var t: Vector2i = todo.pop_back()
			if seen.has(t) or not s.bridges.has(t): continue
			seen[t] = true
			lo = Vector2i(mini(lo.x,t.x),mini(lo.y,t.y)); hi = Vector2i(maxi(hi.x,t.x),maxi(hi.y,t.y))
			for d in Placement.Roads.DIRS: todo.append(t+d)
		for y in range(lo.y,hi.y+1,2):
			for x in range(lo.x,hi.x+1,2):
				var asset := "dc/stone_deck.png" if s.get("grade","") in ["D","C"] else "bridge/bridge_water_y.png"
				var anchor: Vector2 = view.project(Vector2(x+1,y+1))
				var bridge := piece(view,asset,anchor)
				if s.get("grade","") in ["D","C"]:
					var reflected: bool = s.bridges[c]=="y"
					var sign_x := -1 if reflected else 1
					var lip := piece(view,"dc/abutment.png",anchor+Vector2(-64*sign_x,32)); lip.flip_h = reflected
					for part in [["rail_back",Vector2(-64*sign_x,-32),-32],["rail_front",Vector2(64*sign_x,32),32]]:
						var rail := record("dc/"+str(part[0])+".png",anchor+part[1],part[2]); rail["flip_h"] = reflected; objects.append(rail)
					if s.grade=="C":
						var gate := record("dc/gate_frame.png",anchor+Vector2(64*sign_x,-32),-32); gate["flip_h"] = reflected; objects.append(gate)
				if s.bridges[c]=="y":
					bridge.flip_h = true

static func building(view: Control, s: Dictionary, b: Dictionary, objects: Array, parent: Node = null) -> void:
	if b.kind=="entrance":
		objects.append(record("interiors/entrance.png",view.project(Vector2(.25,9)),5)); return
	var d: Dictionary = s.doors[b.id]
	var r: Rect2i = b.rect
	var doors: Array = [d]+d.get("secondary",[])
	var gaps := {}
	for door in doors: gaps[door.side] = door.cells
	var gap: Array = d.cells
	for c in gap:
		var threshold := piece(view,"building/threshold.png",view.project(Vector2(c)+Vector2(.5,.5)),parent)
		if parent!=null: threshold.modulate.a = .48
	for x in range(r.position.x,r.end.x):
		if Vector2i(x,r.position.y) not in gaps.get("N",[]): objects.append(record("building/back_nw.png",view.project(Vector2(x,r.position.y+1))))
		if Vector2i(x,r.end.y-1) not in gaps.get("S",[]): objects.append(record("building/front_se.png",view.project(Vector2(x,r.end.y))))
	for y in range(r.position.y,r.end.y):
		if Vector2i(r.end.x-1,y) not in gaps.get("E",[]): objects.append(record("building/back_ne.png",view.project(Vector2(r.end.x-1,y+1))))
		if Vector2i(r.position.x,y) not in gaps.get("W",[]): objects.append(record("building/front_sw.png",view.project(Vector2(r.position.x,y+1))))
	objects.append(record("building/back_corner.png",view.project(Vector2(r.end.x-1,r.position.y+1))))
	objects.append(record("building/front_corner.png",view.project(Vector2(r.position.x,r.end.y))))
	for doorway in doors:
		var door := Vector2(doorway.cells[0])+Vector2(1,0) if doorway.side in ["N","S"] else Vector2(doorway.cells[0])+Vector2(0,1)
		if doorway.side=="S": door.y += 1
		if doorway.side=="E": door.x += 1
		var arch := "building/door_arch_"+str(view.door_data.face_table[doorway.side].arch)+".png"
		if b.kind=="throne" and s.get("grade","")=="C" and doorway.side=="S": arch = "dc/throne_arch.png"
		objects.append(record(arch,view.project(door),1))
		if doorway!=d:
			for c in doorway.cells: piece(view,"building/threshold.png",view.project(Vector2(c)+Vector2(.5,.5)),parent)
	var center_depth: float = view.project(Vector2(r.position)+Vector2(r.size)/2).y+12
	var interior := record("interiors/"+b.kind+".png",view.project(Vector2(r.position.x,r.end.y)))
	interior.depth = center_depth
	objects.append(interior)

static func cliffs(view: Control, extent: Vector2i) -> void:
	for side in ["down","up"]:
		var count: int = extent.y if side=="down" else extent.x
		for i in range(count):
			var sprite := Sprite2D.new(); sprite.centered = false
			sprite.name = "FCliff_"+side+"_"+str(i)
			var atlas := AtlasTexture.new()
			atlas.atlas = view.texture("res://assets/maps/"+("v130r_step5" if view.placement.get("grade","")=="F" else "v130r_step10")+"/cliff_"+side+"_cell.png")
			atlas.region = Rect2(i*64,0,64,207); atlas.filter_clip = true
			sprite.texture = atlas
			sprite.position = view.project(Vector2(0,i) if side=="down" else Vector2(i,extent.y))+Vector2(0,-7 if side=="down" else -39)
			view.world.add_child(sprite)
