extends Node
## Raster-only assembly for the branch preview's individual defenders.
const Model = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")
const Layout = preload("res://scripts/map_builder/ApprovedMapLayout.gd")
const ActorArt = preload("res://scripts/ui/UIUXActorArt.gd")
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
const VisualProfiles = preload("res://scripts/units/UnitVisualProfiles.gd")
const PORTRAITS := {"slime":"uiux3d/pudding_base","goblin":"uiux3d/gob_base","imp":"uiux3d/pynn_base","kobold_scout":"uiux3d/rolo_base","spore_healer":"uiux3d/mori_base","stone_sentinel":"uiux3d/dolkong_base","war_drummer":"uiux3d/dudum_base","moon_tracker":"uiux3d/moon_base","mimic_porter":"uiux3d/mimi_base","ghost_housemaid":"update3/portrait_ghost_housemaid_base","graveyard_hound":"update3/portrait_graveyard_hound_base","armored_beetle":"update3/portrait_armored_beetle_base","spider_tailor":"update4/portrait_spider_tailor_base","bat_courier":"update4/portrait_bat_courier_base"}
var view: Control
var members := {}
var assignments := {}
var mode := "build"
var unlock_all := false
var joined: Array = []
var food_income := 23
var roster_panel: Control
var build_bar: Control
var tabs: Control
var cards := {}
var food_detail: Label
var food_label: Label
var warning: Control
var count_label: Label
var detail: Control
var selected := ""
var unit_layer: Node2D
var units := {}
var overflow_cells := {}
var drag_id := ""
var drag_started := false
var drag_origin := Vector2.ZERO
var ghost: TextureRect
var tray: ScrollContainer
var tap_selected := ""
var drop_preview: Node2D
var nearest_target := {}
var pointer_held := false
var _active_care_bubble: Control
const Spec = preload("res://scripts/systems/SpecializationEffects.gd")
var info_height := 324.0
var info_custom_pos := Vector2.ZERO
var info_has_custom_pos := false
var info_dragging := false
var info_drag_touch_index := -1
var _home_positions := {}
var _wander_state := {}
var _chatter_layer: Node2D
var _chatter_bubbles := {}
var _chatter_cooldown := 1.8
var _chatter_rng := RandomNumberGenerator.new()
static var _chatter_cache: Dictionary = {}
var skills: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/skills.json"))

func _ready() -> void:
	skills = DataRegistry.skills.duplicate(true)
	unlock_all = OS.get_cmdline_user_args().has("--unlock-all")
	_chatter_rng.seed = 1506

static func _chatter_data() -> Dictionary:
	if _chatter_cache.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/v150_castle_chatter.json"))
		if parsed is Dictionary:
			_chatter_cache = parsed
	return _chatter_cache

static func localized_chatter(entry: Dictionary) -> String:
	return str(entry.get(LanguageSettings.locale, entry.get("en", entry.get("ko", ""))))

func clear_chatter_bubbles() -> void:
	for key in _chatter_bubbles.keys():
		var row = _chatter_bubbles[key]
		if row is Dictionary and is_instance_valid(row.get("node")):
			row.node.queue_free()
	_chatter_bubbles.clear()

func spawn_chatter_for_test(id: String) -> Control:
	if not units.has(id) or not members.has(id) or not is_instance_valid(_chatter_layer):
		return null
	var species := str(members[id].species_id)
	var solo_map: Dictionary = _chatter_data().get("solo", {})
	var pool: Array = solo_map.get(species, solo_map.get("_default", []))
	if pool.is_empty():
		return null
	var entry: Dictionary = pool[_chatter_rng.randi() % pool.size()]
	return _spawn_chatter_bubble(id, localized_chatter(entry), 3.6)

func _spawn_chatter_bubble(id: String, message: String, duration: float = 3.6) -> Control:
	if not units.has(id) or not is_instance_valid(units[id]) or not is_instance_valid(_chatter_layer):
		return null
	if message.strip_edges() == "":
		return null
	if _chatter_bubbles.has(id):
		var old_row: Dictionary = _chatter_bubbles[id]
		if is_instance_valid(old_row.get("node")):
			old_row.node.queue_free()
		_chatter_bubbles.erase(id)
	var bubble := PanelContainer.new()
	bubble.name = "CastleChatterBubble_" + id
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.08, 0.14, 0.90)
	style.border_color = Color(0.84, 0.72, 0.44, 0.85)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		style.set_content_margin(side, 7)
	bubble.add_theme_stylebox_override("panel", style)
	var speech := Label.new()
	speech.name = "ChatterText"
	speech.text = message
	speech.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech.custom_minimum_size = Vector2(180, 0)
	speech.size = Vector2(180, 36)
	speech.add_theme_font_override("font", view.BODY_FONT)
	speech.add_theme_font_size_override("font_size", UISettings.scaled_font_size(14))
	speech.add_theme_color_override("font_color", Color("#fff2da"))
	bubble.add_child(speech)
	var unit_node: Node2D = units[id]
	bubble.position = unit_node.position + Vector2(-96, -108)
	_chatter_layer.add_child(bubble)
	_chatter_bubbles[id] = {"node": bubble, "left": duration, "unit": unit_node}
	return bubble

func step_castle_life(delta: float) -> void:
	if delta <= 0.0 or not is_instance_valid(view) or not is_instance_valid(unit_layer):
		return
	if view.battle != null or not view.is_visible_in_tree() or drag_id != "" or tap_selected != "" or info_dragging:
		if not _chatter_bubbles.is_empty():
			clear_chatter_bubbles()
		return
	if not UISettings.castle_chatter_enabled:
		if not _chatter_bubbles.is_empty():
			clear_chatter_bubbles()
		for id in units:
			var node: Node2D = units[id]
			var home: Vector2 = _home_positions.get(id, node.position if is_instance_valid(node) else Vector2.ZERO)
			if is_instance_valid(node) and node.position.distance_to(home) > 0.5:
				node.position = node.position.move_toward(home, 28.0 * delta)
		return
	for id in units:
		var node: Node2D = units[id]
		if not is_instance_valid(node):
			continue
		var home: Vector2 = _home_positions.get(id, node.position)
		if not _wander_state.has(id):
			_wander_state[id] = {"target": home, "wait": _chatter_rng.randf_range(0.4, 2.0)}
		var st: Dictionary = _wander_state[id]
		if float(st.wait) > 0.0:
			st.wait = float(st.wait) - delta
			if float(st.wait) <= 0.0:
				var ang := _chatter_rng.randf_range(0.0, TAU)
				var rad := _chatter_rng.randf_range(3.0, 13.5)
				var offset := Vector2(cos(ang), sin(ang) * 0.6) * rad
				if offset.length() > 14.0:
					offset = offset.normalized() * 14.0
				st.target = home + offset
		else:
			var target_pos: Vector2 = st.target
			node.position = node.position.move_toward(target_pos, 14.0 * delta)
			node.z_index = 3510 + clampi(roundi(node.position.y / 30.0), 0, 80)
			if node.position.distance_to(target_pos) <= 0.8:
				st.wait = _chatter_rng.randf_range(2.0, 4.5)
	for key in _chatter_bubbles.keys():
		var row: Dictionary = _chatter_bubbles[key]
		row["left"] = float(row.get("left", 0.0)) - delta
		var b: Control = row.get("node")
		var u: Node2D = row.get("unit")
		if float(row["left"]) <= 0.0 or not is_instance_valid(b) or not is_instance_valid(u):
			if is_instance_valid(b):
				b.queue_free()
			_chatter_bubbles.erase(key)
		else:
			b.position = u.position + Vector2(-96, -108)
	_chatter_cooldown -= delta
	if _chatter_cooldown <= 0.0 and _chatter_bubbles.size() < 2 and not units.is_empty():
		_chatter_cooldown = _chatter_rng.randf_range(2.2, 4.0)
		_trigger_random_chatter()

func _trigger_random_chatter() -> void:
	var ids: Array = units.keys()
	if ids.is_empty():
		return
	if _chatter_bubbles.is_empty() and ids.size() >= 2 and _chatter_rng.randf() < 0.45:
		var pairs: Array = _chatter_data().get("pairs", [])
		for entry in pairs:
			var pair_species: Array = entry.get("pair", [])
			if pair_species.size() < 2:
				continue
			var first_id := ""
			var second_id := ""
			for uid in ids:
				var sp := str(members[uid].species_id)
				if sp == str(pair_species[0]) and first_id == "":
					first_id = str(uid)
				elif sp == str(pair_species[1]) and second_id == "":
					second_id = str(uid)
			if first_id != "" and second_id != "" and units[first_id].position.distance_to(units[second_id].position) <= 220.0:
				var pair_ids := [first_id, second_id]
				for line in entry.get("lines", []):
					var speaker_idx := clampi(int(line.get("speaker", 0)), 0, 1)
					_spawn_chatter_bubble(pair_ids[speaker_idx], localized_chatter(line), 3.8)
				return
	var pick := str(ids[_chatter_rng.randi() % ids.size()])
	if not _chatter_bubbles.has(pick):
		spawn_chatter_for_test(pick)

func unlocked() -> Array:
	var ids := []
	for id in members:
		if bool(ProjectSettings.get_setting("debug/start_flow14",false)) and not unlock_all and not view.root._monster_available_for_defense(str(members[id].species_id)): continue
		if bool(ProjectSettings.get_setting("debug/start_flow14",false)) and view.root.start_flow.fresh and int(view.placement.day)==1 and not unlock_all and id not in joined and members[id].species_id not in ["slime","goblin","imp"]: continue
		if Model.available(members[id],view.placement.day,unlock_all,joined): ids.append(id)
	return ids

func portrait(id: String) -> String:
	var species: String = members[id].species_id
	var path := "res://assets/sprites/v130r/%s/portrait_%s_card.png" % [species,species]
	# Imported PNGs are remapped inside the exported PCK; raw file checks fail.
	if ResourceLoader.exists(path): return path
	return "res://assets/sprites/portraits/"+PORTRAITS[members[id].species_id]+".png"

func role_icon(row: Dictionary) -> String:
	if row.species_id in Model.TANKS: return "garrison"
	if row.species_id in Model.RANGED: return "watch_post_range"
	if row.species_id in Model.SUPPORT: return "hp"
	if row.species_id=="mimic_porter": return "treasury"
	return "tactics"

func build_controls(hud: Control, tab_parent: Control, bar: Control) -> void:
	tabs = tab_parent; build_bar = bar; cards.clear()
	hud.size.x = 456
	view.ui_rects.hud.size.x = 456*view.ui_unit
	food_label = hud.get_node("foodNumber") if hud.has_node("foodNumber") else view.wallet.get_node("foodNumber")
	food_label.add_theme_font_size_override("font_size",UISettings.scaled_font_size(18))
	food_label.size = Vector2(120,26)
	warning = view.art_at(hud,view.KIT+"warning_64.png",Rect2(18,80,22,22))
	warning.name = "FoodWarning"
	if view.food_enabled():
		food_detail=view.label_at(hud,"",Vector2(18,80),15)
		food_detail.name="FoodIncomeDetail"
		food_detail.size=Vector2(420,28);food_detail.autowrap_mode=TextServer.AUTOWRAP_WORD
		preload("res://scripts/ui/kit/UIKit.gd").design_text(food_detail,"support")
	var warning_text: Label = view.label_at(warning,LanguageSettings.text("map.hunger_risk"),Vector2(26,1),15,true)
	warning_text.modulate = Color(1,.55,.4)
	var factor := UISettings.text_scale * (1.15 if UISettings.is_mobile_input() else 1.0)
	roster_panel = view.panel_image(view.chrome,view.local_ui("build")); roster_panel.name = "MonsterRoster"
	count_label = view.label_at(roster_panel,"",Vector2.ZERO,15,true); count_label.hide()
	var roster_hint: Label = view.tray_label(roster_panel,view.root.continuity.localized("카드 선택 후 바닥 터치 (또는 드래그)","Tap card → tap floor (or drag)","点击卡牌→点击地面（或拖动）"),Rect2(16,6,roster_panel.size.x-32,24*factor),15,false,"support")
	roster_hint.add_theme_color_override("font_color",Color("#cfc3ae"))
	tray = view.create_card_tray(roster_panel,members.size(),98*factor)
	var index := 0
	for id in members:
		var row: Dictionary = members[id]
		var card: Control = view.create_tray_card(tray.get_node("Cards"),index,id)
		view.art_at(card,portrait(id),Rect2(Vector2(38,34)*factor,Vector2(86,86)*factor))
		view.art_at(card,view.KIT+"food_64.png",Rect2(Vector2(12,8)*factor,Vector2(18,18)*factor))
		view.tray_label(card,str(row.upkeep),Rect2(Vector2(34,4)*factor,Vector2(56,28)*factor),16)
		var cname: Label = view.tray_label(card,row.display_name,Rect2(Vector2(6,124)*factor,Vector2(150,58)*factor),16,true)
		cname.add_theme_color_override("font_color",Color("#fff2db"))
		view.root._apply_companion_label(cname,row.species_id)
		card.gui_input.connect(func(event):
			if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
				begin_drag(id,view.get_global_transform_with_canvas().affine_inverse()*event.global_position); card.accept_event())
		cards[id] = card; index += 1
	var action_x: float = roster_panel.size.x-86*factor
	view.image_button(roster_panel,"place_auto",Vector2(action_x+15*factor,34*factor),50*factor,auto_place,LanguageSettings.text("map.auto_deploy_suggested_roles_within_food_income"))
	view.tray_label(roster_panel,LanguageSettings.text("map.auto"),Rect2(action_x-4*factor,86*factor,88*factor,30*factor),15)
	view.image_button(roster_panel,"place_clear_all",Vector2(action_x+19*factor,122*factor),42*factor,clear_all,LanguageSettings.text("map.clear_all"))
	view.tray_label(roster_panel,LanguageSettings.text("map.clear_all"),Rect2(action_x-4*factor,166*factor,88*factor,40*factor),15)
	detail = Control.new(); detail.name = "MonsterAdjacentInfo"; detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail.gui_input.connect(_on_detail_gui_input)
	view.chrome.add_child(detail)
	ghost = view.art_at(view.chrome,portrait(members.keys()[0]),Rect2(0,0,120*factor,120*factor)); ghost.name = "MonsterDragGhost"; ghost.modulate.a = .96; ghost.hide()
	set_mode(mode)

func set_mode(next: String) -> void:
	info_has_custom_pos = false
	cancel_drag(); close_info(); view.clear_context(); view.cancel_build(); view.cancel_decor(); mode = next
	if not is_instance_valid(roster_panel): return
	roster_panel.visible = mode=="place"; build_bar.visible = mode=="build"
	view.ui_rects.build = view.ScreenLayout.panels(view.size).build
	view.update_phase_controls()
	refresh_cards(); render_sites()
	if mode == "place" and view.battle == null and view.has_method("show_feature_guide"):
		view.show_feature_guide(
			TutorialGuidanceHistory.GUIDE_ROAD_PLACEMENT,
			view.root.continuity.localized("길목 자유 배치", "Free Road Deployment", "道路自由布置"),
			view.root.continuity.localized(
				"몬스터를 길목에도 직접 세울 수 있습니다. 제외 3구역: 입구 앞 안전 2칸 · 함정 칸 · 물가.",
				"Deploy monsters on roads too. Excluded: 2 entrance tiles, trap tiles, and water.",
				"怪物也可直接布置在道路上。禁止区域：入口前安全2格、陷阱格、水域。"
			),
			false
		)

func refresh_cards() -> void:
	var active := unlocked()
	for id in cards:
		var card: Control = cards[id]
		var locked: bool = id not in active
		card.get_node("SelectedFrame").visible = id==tap_selected or id==drag_id
		card.modulate = Color(.4,.4,.48) if locked else Color(.68,.85,.75) if assignments.has(id) else Color.WHITE
		var lock := card.get_node_or_null("RecruitLock")
		if locked and lock==null:
			lock = view.art_at(card,view.KIT+"lock_64.png",Rect2(9,17,32,32)); lock.name = "RecruitLock"
		elif not locked and lock!=null: lock.free()
		if view.food_enabled() and GameState.is_hungry(str(members[id].species_id)): card.modulate = Color(1,.55,.35)
		preload("res://scripts/ui/FontReadability.gd").readable_card_copy(card)
		card.tooltip_text = LanguageSettings.ui_text(members[id].display_name)+" · "+(LanguageSettings.text("map.not_recruited") if locked else LanguageSettings.text("map.deployed") if assignments.has(id) else LanguageSettings.text("map.reserve"))+LanguageSettings.ui_text(members[id].stats.role)
	if is_instance_valid(count_label): count_label.text = LanguageSettings.text("map.deployed_d_d_recruited_d") % [assignments.size(),total_slots(),active.size()]
	update_food()
	view.update_phase_controls()

func total_slots() -> int:
	var count := 0
	for points in view.placement.defense_points.values(): count += points.size()
	return count

func update_food() -> void:
	if not is_instance_valid(food_label): return
	var cost := Model.upkeep(assignments,members)
	food_label.text = LanguageSettings.text("map.food_d_d_day") % [view.placement.resources.food,cost]
	if view.food_enabled(): food_label.text = LanguageSettings.text("map.d_d_d_day") % [view.placement.resources.food,GameState.Food.capacity(int(view.placement.day)),cost]
	food_label.modulate = Color(1,.5,.35) if cost>food_income else Color.WHITE
	food_label.tooltip_text = LanguageSettings.text("map.food_income_d_day_reserves_cost_0_income_upkeep_storage") % food_income
	warning.visible = cost>food_income
	if is_instance_valid(food_detail): food_detail.text = LanguageSettings.text("map.income_d_day_reserves_0_storage_d") % [food_income,GameState.Food.capacity(int(view.placement.day))]

func render_units() -> void:
	assignments = Model.sanitize(view.placement,assignments,members)
	unit_layer = Node2D.new(); unit_layer.name = "IndividualDefenders"; unit_layer.z_index = 0; view.world.add_child(unit_layer); units.clear()
	_home_positions.clear(); _wander_state.clear(); _chatter_bubbles.clear()
	_chatter_layer = Node2D.new(); _chatter_layer.name = "CastleChatterLayer"; _chatter_layer.z_index = 3650
	unit_layer.add_child(_chatter_layer)
	for id in assignments:
		var row: Dictionary = members[id]
		var species := str(row.species_id)
		var c := Model.cell(view.placement,assignments[id])
		var foot: Vector2 = view.project(Vector2(c)+Vector2(.5,.5))
		var entrance_cell: Vector2i = view.placement.doors.entrance.front[0]
		var direction: Vector2 = view.project(Vector2(entrance_cell)+Vector2(.5,.5))-foot
		var combat_stats: Dictionary = view.root._monster_combat_stats(species) if view.root.monster_roster.has(species) else row.stats
		var active_sprite := str(combat_stats.get("sprite",row.stats.sprite))
		var profile := VisualProfiles.for_unit(species,active_sprite)
		if not profile.is_empty():
			var dir_key := "NE" if direction.y<0 and profile.directions.has("NE") else "SE"
			var dir_entry: Dictionary = profile.directions[dir_key]
			var sheet: Texture2D = view.texture(str(dir_entry.sheet))
			var frames: SpriteFrames = VisualProfiles.build_frames(sheet,dir_entry)
			var holder := Node2D.new(); holder.name = id; holder.position = foot; holder.z_index = 3510 + clampi(roundi(foot.y / 30.0), 0, 80)
			unit_layer.add_child(holder)
			var sprite := AnimatedSprite2D.new(); sprite.name = "Sprite"; sprite.sprite_frames = frames
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			var idle_frames: Array = dir_entry.get("animations",{}).get("idle",{}).get("frames",[0])
			var idle_key := str(idle_frames[0]) if not idle_frames.is_empty() else "0"
			var geom: Dictionary = dir_entry.get("frame_geometry",{}).get(idle_key,{})
			var bounds: Rect2
			if geom.has("bounds"):
				bounds = VisualProfiles.rect(geom.bounds)
			else:
				var p: Array = dir_entry.get("pivot",[0,0])
				var bh := float(dir_entry.get("body_height",1))
				var bw := float(dir_entry.get("body_width",bh))
				bounds = Rect2(float(p[0])-bw/2.0,float(p[1])-bh,bw,bh)
			var display_h: float = Presentation.scaled_display_height(profile,species)
			var factor: float = display_h/maxf(1.0,bounds.size.y)
			sprite.scale = Vector2.ONE*factor; sprite.centered = true
			sprite.flip_h = direction.x<0 if dir_entry.get("native_facing_right",true) else direction.x>0
			var frame_tex: Texture2D = frames.get_frame_texture("idle_down",0)
			var pivot_arr: Array = geom.get("pivot",dir_entry.get("pivot",[]))
			var declared_foot: Vector2 = Vector2(float(pivot_arr[0]),float(pivot_arr[1])) if pivot_arr.size()==2 else Vector2(bounds.get_center().x,bounds.end.y)
			var anchor: Vector2 = (declared_foot-frame_tex.get_size()/2.0)*sprite.scale
			if sprite.flip_h: anchor.x *= -1.0
			sprite.position = -anchor
			if profile.has("saturation"):
				var sat := ShaderMaterial.new(); sat.shader = preload("res://scripts/units/profile_saturation.gdshader")
				sat.set_shader_parameter("saturation",float(profile.saturation)); sprite.material = sat
			holder.add_child(sprite)
			sprite.play("idle_down")
			var count := frames.get_frame_count("idle_down")
			if count>1: sprite.frame = absi(id.hash())%count
			if is_instance_valid(view.get("management_harmony")):
				view.management_harmony.bind_preview(holder,sprite,species,float(profile.get("saturation",1.0)))
			_home_positions[id] = foot
			units[id] = holder
		else:
			var sprite := Sprite2D.new(); sprite.name = id
			var path: String = row.stats.sprite_ne if direction.y<0 else row.stats.sprite
			var sheet: Texture2D = view.texture(path)
			var atlas := ActorArt.frame(sheet,0)
			sprite.texture = atlas
			var used := Presentation.visible_bounds(atlas)
			var factor := Presentation.battle_body_scale(used,species)
			sprite.scale = Vector2.ONE*factor
			sprite.centered = true
			sprite.flip_h = direction.x>0 if direction.y>=0 else direction.x<0
			var anchor := Vector2(used.get_center().x,used.end.y)-atlas.get_size()/2
			if sprite.flip_h: anchor.x *= -1
			sprite.offset = -anchor
			sprite.position = foot
			sprite.z_index = 3510 + clampi(roundi(foot.y / 30.0), 0, 80)
			_home_positions[id] = foot
			unit_layer.add_child(sprite); units[id] = sprite
	render_sites()

func render_sites() -> void:
	overflow_cells.clear()
	if not is_instance_valid(view.sites_layer): return
	for child in view.sites_layer.get_children(): child.free()
	if mode!="place": return
	var active_pick := drag_started or tap_selected != ""
	for b in view.placement.buildings:
		for slot in range(view.placement.defense_points[b.id].size()):
			var target := {"building":b.id,"slot":slot}
			var empty := Model.occupant(assignments,target)==""
			if empty:
				view.cell_highlight(view.sites_layer,Model.cell(view.placement,target),Color(1.0,0.85,0.35,0.62) if active_pick else Color(0.20,0.90,0.72,0.46),Color("#fff3a8") if active_pick else Color("#6bffd8"),3.8 if active_pick else 3.0,true)
			else:
				view.cell_highlight(view.sites_layer,Model.cell(view.placement,target),Color(0.92,0.76,0.34,0.28),Color(0.96,0.84,0.48,0.72),2.2,false)
	if active_pick:
		for c in Model.valid_road_cells(view.placement):
			var target := {"road":[c.x,c.y]}
			if Model.occupant(assignments,target)=="":
				view.cell_highlight(view.sites_layer,c,Color(0.24,0.78,0.96,0.30),Color("#7ae7ff"),2.0,false)
			else:
				view.cell_highlight(view.sites_layer,c,Color(0.92,0.76,0.34,0.28),Color(0.96,0.84,0.48,0.72),2.2,false)

func target_at(c: Vector2i) -> Dictionary:
	for b in view.placement.defense_points:
		var slot: int = view.placement.defense_points[b].find(c)
		if slot>=0: return {"building":b,"slot":slot}
	if Model.road_cell_valid(view.placement,c):
		return {"road":[c.x,c.y]}
	return {}

func begin_drag(id: String, point: Vector2) -> void:
	close_info(); tap_selected = id; pointer_held = true
	view.dragging = false; drag_id = id; drag_origin = point; drag_started = false
	refresh_cards(); render_sites()

func cancel_drag() -> void:
	drag_id = ""; tap_selected = ""; drag_started = false; pointer_held = false; nearest_target = {}
	if is_instance_valid(ghost): ghost.hide()
	if is_instance_valid(drop_preview): drop_preview.free()
	refresh_cards(); render_sites()

func preview_drop(point: Vector2) -> Dictionary:
	if is_instance_valid(drop_preview): drop_preview.free()
	drop_preview = Node2D.new(); drop_preview.name = "MonsterDropPreview"; view.preview_layer.add_child(drop_preview)
	var target := target_at(view.cell_at(point))
	if target.is_empty():
		var distance: float = 90*view.ui_unit
		for building in view.placement.defense_points:
			for slot in view.placement.defense_points[building].size():
				var candidate := {"building":building,"slot":slot}
				var d: float = view.screen_cell(Vector2(Model.cell(view.placement,candidate))+Vector2(.5,.5)).distance_to(point)
				if d<distance: distance = d; target = candidate
		for c in Model.valid_road_cells(view.placement):
			var candidate := {"road":[c.x,c.y]}
			var d: float = view.screen_cell(Vector2(c)+Vector2(.5,.5)).distance_to(point)
			if d<distance: distance = d; target = candidate
	var cell: Vector2i = view.cell_at(point) if target.is_empty() else Model.cell(view.placement,target)
	view.cell_highlight(drop_preview,cell,Color(.3,.27,.23,.9) if target.is_empty() else Color(.92,.85,.67,.95))
	nearest_target = target
	return target

func input_event(event: InputEvent) -> bool:
	if info_dragging:
		if not is_instance_valid(detail) or selected == "":
			info_dragging = false; info_drag_touch_index = -1
			return false
		if info_drag_touch_index != -1:
			if event is InputEventScreenDrag and event.index == info_drag_touch_index:
				var local_drag: InputEventScreenDrag = event.xformed_by(view.get_global_transform_with_canvas().affine_inverse())
				info_custom_pos = _clamp_info_position(detail.position + local_drag.relative / view.ui_unit)
				detail.position = info_custom_pos
				view.get_viewport().set_input_as_handled()
				return true
			if event is InputEventScreenTouch and not event.pressed and event.index == info_drag_touch_index:
				info_dragging = false; info_drag_touch_index = -1
				view.get_viewport().set_input_as_handled()
				return true
			if event is InputEventMouseMotion or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
				view.get_viewport().set_input_as_handled()
				return true
			return false
		if event is InputEventMouseMotion:
			info_custom_pos = _clamp_info_position(detail.position + event.relative / view.ui_unit)
			detail.position = info_custom_pos
			view.get_viewport().set_input_as_handled()
			return true
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			info_dragging = false
			view.get_viewport().set_input_as_handled()
			return true
		return false
	if mode!="place" or drag_id=="": return false
	if event is InputEventMouseMotion and pointer_held:
		if event.position.distance_to(drag_origin)>12:
			if drag_id not in unlocked(): drag_started = true; return false
			if not drag_started: drag_started = true; render_sites()
			ghost.texture = view.texture(portrait(drag_id)); ghost.position = event.position/view.ui_unit-Vector2(ghost.size.x/2,140+ghost.size.y/2); ghost.show()
			preview_drop(event.position)
		view.get_viewport().set_input_as_handled(); return true
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed: cancel_drag(); return true
		if event.button_index==MOUSE_BUTTON_LEFT and not event.pressed and pointer_held:
			var id := drag_id; pointer_held = false
			if id not in unlocked():
				var recruit := not drag_started
				cancel_drag()
				if recruit: view.request_join(id)
				view.get_viewport().set_input_as_handled(); return true
			if drag_started:
				var over_ui := false
				for r in view.ui_rects.values():
					if r.has_point(event.position): over_ui = true
				var target := {} if over_ui else preview_drop(event.position)
				if not target.is_empty(): apply_drop(id,target)
				cancel_drag()
			else:
				show_info(id); tap_selected = id; refresh_cards(); render_sites()
			view.get_viewport().set_input_as_handled(); return true
	return false

func map_input(event: InputEvent) -> bool:
	if info_dragging: return true
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		if tap_selected!="" and not pointer_held:
			var id := tap_selected; var target := preview_drop(event.position)
			if not target.is_empty(): apply_drop(id,target)
			cancel_drag(); close_info(); return true
		var point: Vector2 = event.position/view.ui_unit
		for id in units:
			if unit_rect(id).grow(10).has_point(point): begin_drag(id,event.position); return true
		cancel_drag(); close_info()
	return false

func apply_drop(id: String, target: Dictionary) -> bool:
	var result := Model.put(view.placement,assignments,id,target,members,unlocked())
	if not result.ok: return false
	assignments = result.assignments; refresh(); return true

func refresh() -> void:
	if is_instance_valid(unit_layer): unit_layer.free()
	render_units(); refresh_cards(); persist(); view.rebuild_minimap()
	view.update_battle_readiness()

func persist() -> Error:
	var chosen := {}
	for species in view.root.monster_roster:
		var spec := str(view.root.monster_roster[species].get("specialization_id",""))
		if spec!="": chosen[species] = spec
	view.placement["specializations"] = preload("res://scripts/systems/SpecializationEffects.gd").valid_choices(chosen)
	assignments = Model.sanitize(view.placement,assignments,members)
	if view.food_enabled():
		view.placement.food_state = GameState.food_state.duplicate(true)
		view.placement.food_state.owned = joined.duplicate()
		preload("res://scripts/map_builder/ApprovedGradeProgression.gd").stash(view.root,view.placement,assignments)
	var error := Model.save_copy(view.placement,assignments,view.save_path())
	view.last_save_error = error
	if error!=OK and is_instance_valid(count_label): count_label.text = LanguageSettings.text("map.test_save_failed")+str(error)
	return error

func auto_place() -> void:
	close_info(); assignments = Model.recommend(view.placement,members,unlocked(),food_income,view.root.monster_roster); refresh()

func clear_all() -> void:
	close_info(); assignments.clear(); refresh()

func unit_rect(id: String) -> Rect2:
	var point: Vector2
	if units.has(id) and is_instance_valid(units[id]):
		var node: Node2D = units[id]
		point = (view.world.position + node.position * view.camera_scale) / view.ui_unit
	else:
		point = view.screen_cell(Vector2(Model.cell(view.placement,assignments[id]))+Vector2(.5,.5))/view.ui_unit
	return Rect2(point-Vector2(44,92)*view.camera_scale/view.ui_unit,Vector2(88,92)*view.camera_scale/view.ui_unit)

func _on_detail_gui_input(event: InputEvent) -> void:
	if selected == "" or not is_instance_valid(detail): return
	if event is InputEventScreenTouch and event.pressed:
		info_dragging = true; info_has_custom_pos = true; info_drag_touch_index = event.index
		info_custom_pos = detail.position
		detail.accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if info_drag_touch_index == -1:
			info_dragging = true; info_has_custom_pos = true
			info_custom_pos = detail.position
		detail.accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		detail.accept_event()

func close_info() -> void:
	selected = ""
	info_dragging = false; info_drag_touch_index = -1
	if is_instance_valid(detail):
		detail.size = Vector2.ZERO
		detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
		detail.mouse_default_cursor_shape = Control.CURSOR_ARROW
		for child in detail.get_children(): child.free()

func show_info(id: String) -> void:
	close_info(); selected = id
	var row: Dictionary = members[id]
	var panel: TextureRect = view.art_at(detail,"res://assets/maps/v130r_step3/monster_info_panel.png",Rect2(0,0,400,1))
	panel.stretch_mode = TextureRect.STRETCH_SCALE
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.art_at(detail,portrait(id),Rect2(18,18,66,66))
	var title: String = row.display_name+"  Lv"+str(int(view.root.monster_roster.get(row.species_id,{}).get("level",row.level)))
	view.root._apply_companion_label(view.label_at(detail,LanguageSettings.ui_text(title),Vector2(96,24),22,true),row.species_id,title)
	var role: Label = view.label_at(detail,row.stats.role,Vector2(96,56),15)
	role.size.x = 186; role.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var actual: Dictionary = view.root._monster_combat_stats(row.species_id) if view.root.monster_roster.has(row.species_id) else row.stats.duplicate(true)
	view.label_at(detail,LanguageSettings.text("map.hp_d_atk_d_def_d") % [actual.max_hp,actual.atk,actual.def],Vector2(24,99),18,true)
	var y := 139
	for skill_id in row.equipped_skill_ids.slice(0,3):
		var skill: Dictionary = skills.get(skill_id,{})
		if skill.is_empty(): continue
		view.art_at(detail,skill.icon,Rect2(23,y,38,38))
		view.label_at(detail,skill.display_name,Vector2(70,y-1),17,true)
		var description: String = LanguageSettings.ui_text(skill.description)
		var text: Label = view.label_at(detail,description,Vector2(70,y+22),14)
		text.size.x = 302; text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		text.tooltip_text = description; text.mouse_filter = Control.MOUSE_FILTER_PASS
		y += 62
	build_specialization(id,y)
	var bottom := float(y)
	for child in detail.get_children():
		if child == panel or not child is Control: continue
		bottom = maxf(bottom,child.position.y+maxf(child.size.y,child.get_combined_minimum_size().y))
	if view.battle == null and view.root.monster_roster.has(row.species_id):
		var bond_service = preload("res://scripts/systems/monsters/MonsterBond.gd")
		var used: int = int(view.root.bond_care_state.get("used",0)) if int(view.root.bond_care_state.get("day",0))==GameState.day else 0
		var limit: int = int(bond_service.catalog.care.daily_limit)
		var dots := "● ".repeat(maxi(0,limit-used))+"○ ".repeat(mini(used,limit))
		var roster_entry: Dictionary = view.root.monster_roster[row.species_id]
		var buff_val = roster_entry.get("care_battle_buff",{})
		var has_buff: bool = buff_val is Dictionary and not buff_val.is_empty()
		var care_line: String = "%s %s · %s %d/100%s" % [
			bond_service.text("care"),
			dots.strip_edges(),
			view.root.continuity.localized("유대","Bond","羁绊"),
			int(roster_entry.get("bond",0)),
			" · "+view.root.continuity.localized("특식 +8%","Snack +8%","特餐 +8%") if has_buff else ""
		]
		var care_status: Label = view.label_at(detail,care_line,Vector2(24,bottom+8),14,true)
		care_status.name = "V141QuickCareStatus"; care_status.size = Vector2(352,22)
		var pet_btn := Button.new(); detail.add_child(pet_btn)
		pet_btn.name = "V141QuickCarePet"
		pet_btn.position = Vector2(24,bottom+32); pet_btn.size = Vector2(164,34)
		pet_btn.text = bond_service.text("pet")
		pet_btn.disabled = used >= limit
		pet_btn.pressed.connect(func(): _quick_care.call_deferred(id,"pet"))
		var snack_btn := Button.new(); detail.add_child(snack_btn)
		snack_btn.name = "V141QuickCareSnack"
		snack_btn.position = Vector2(204,bottom+32); snack_btn.size = Vector2(164,34)
		snack_btn.text = bond_service.text("snack")
		snack_btn.disabled = used >= limit or GameState.food < int(bond_service.catalog.care.actions.snack.food)
		snack_btn.pressed.connect(func(): _quick_care.call_deferred(id,"snack"))
		bottom += 72
	var footer := bottom+72
	info_height = clampf(footer+42,324,724)
	panel.size.y = info_height
	detail.size = Vector2(400, info_height)
	detail.mouse_filter = Control.MOUSE_FILTER_STOP
	detail.mouse_default_cursor_shape = Control.CURSOR_MOVE
	var memory_button := Button.new(); detail.add_child(memory_button)
	memory_button.name = "V130RBondMemoryButton"
	memory_button.position = Vector2(24,footer-56); memory_button.size = Vector2(164,40)
	memory_button.text = LanguageSettings.text("map.bond_memories")
	memory_button.pressed.connect(func():
		persist(); view.root.selected_monster_id = row.species_id
		view.root.management_scene.monster_ui.inspected_id = row.species_id
		view.root.management_scene.monster_ui.active_tab = "memory"
		view.root._set_screen(Constants.SCREEN_MONSTER))
	var duo_button := Button.new(); detail.add_child(duo_button)
	duo_button.name = "V130RDuoLoadoutButton"
	duo_button.position = Vector2(204,footer-56); duo_button.size = Vector2(164,40)
	duo_button.text = view.root.continuity.localized("합동기 편성","Duo loadout","合击编组")
	duo_button.pressed.connect(func():
		persist(); view.root.set_meta("v130r_duo_loadout",true)
		view.root.deployed_instance_ids.assign(assignments.keys())
		view.root._set_screen(Constants.SCREEN_DUO_LINK_LOADOUT))
	view.art_at(detail,view.KIT+"food_64.png",Rect2(24,footer,28,28))
	view.label_at(detail,LanguageSettings.text("map.upkeep_d_day") % row.upkeep,Vector2(57,footer+4),17)
	view.image_button(detail,"place_clear_all",Vector2(314,footer-12),42,func(): close_info(); apply_drop(id,{}),LanguageSettings.text("map.remove_this_defender"))
	view.label_at(detail,LanguageSettings.text("map.remove"),Vector2(358,footer+2),15)
	var drag_hint: Label = view.label_at(detail, view.root.continuity.localized("⠿ 이동", "⠿ Move", "⠿ 拖动"), Vector2(288, 56), 13)
	drag_hint.name = "DragMonsterInfoHint"
	drag_hint.size = Vector2(94, 28)
	drag_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	drag_hint.add_theme_color_override("font_color", Color("#c8b07a"))
	var close: TextureButton = view.image_button(detail,"place_clear_all",Vector2(352,18),30,close_info,LanguageSettings.text("map.close")); close.name = "CloseMonsterInfo"
	position_info()

func _clamp_info_position(pos: Vector2, reserve_guide_hint: bool = false) -> Vector2:
	var bounds: Vector2 = view.size / view.ui_unit
	var dock_top: float = minf(view.local_ui("build").position.y, view.local_ui("tabs").position.y) if mode == "place" else bounds.y
	var bottom_margin: float = (42.0 if reserve_guide_hint else 12.0) if mode == "place" else 12.0
	var safe_bottom: float = dock_top - bottom_margin
	var max_x: float = maxf(12.0, bounds.x - 412.0)
	var max_y: float = maxf(16.0, safe_bottom - info_height)
	return Vector2(roundf(clampf(pos.x, 12.0, max_x)), roundf(clampf(pos.y, 16.0, max_y)))

func position_info() -> void:
	if selected == "": return
	if info_has_custom_pos:
		detail.position = _clamp_info_position(info_custom_pos, false)
		return
	var bounds: Vector2 = view.size / view.ui_unit
	if not assignments.has(selected):
		var top_y: float = maxf(view.local_ui("minimap").end.y, view.local_ui("tools").end.y) + 8.0
		detail.position = _clamp_info_position(Vector2(bounds.x - 416.0, top_y), true)
		return
	var r := unit_rect(selected)
	var x := r.end.x + 12.0
	if x + 400.0 > bounds.x - 12.0 or (x < 1584.0 and r.position.y + 324.0 > 866.0):
		x = r.position.x - 412.0
	detail.position = _clamp_info_position(Vector2(x, r.position.y - 60.0), true)

func _process(delta: float) -> void:
	position_info()
	step_castle_life(delta)

func build_specialization(id: String, y: float) -> void:
	var species: String = members[id].species_id
	if not view.root.monster_roster.has(species): view.root.monster_roster[species] = {"level":members[id].level,"exp":0}
	var active: Dictionary = view.root._monster_specialization(species)
	var title: Label = view.label_at(detail,LanguageSettings.text("map.specialization_unlocks_day_2_permanent_choice"),Vector2(24,y),15,true)
	title.name = "SpecializationHeading"
	if not active.is_empty():
		view.art_at(detail,str(active.badge),Rect2(24,y+30,58,58))
		view.label_at(detail,str(active.display_name),Vector2(92,y+32),18,true).name = "SelectedSpecializationName"
		var words := Spec.preview(active,members[id].stats)
		words.append(str(active.get("short_effect",active.get("description",""))))
		var text: Label = view.label_at(detail,"\n".join(words.slice(0,4)),Vector2(92,y+62),14)
		text.tooltip_text = "\n".join(words); text.mouse_filter = Control.MOUSE_FILTER_PASS
		text.name = "SpecializationStatArrows"; text.size = Vector2(282,100); text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return
	var options: Array = view.root._specializations_for_monster(species)
	for index in range(options.size()):
		var option: Dictionary = options[index]
		var x := 24+index*186
		var button := preload("res://scripts/ui/ReadableTooltipTextureButton.gd").new(); button.name = "SpecChoose_"+str(option.id)
		button.texture_normal = view.texture(str(option.badge)); button.ignore_texture_size = true
		button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		button.position = Vector2(x,y+28); button.size = Vector2(58,58)
		button.disabled = not view.root._can_choose_early_specialization(species,str(option.id))
		button.modulate = Color(.5,.5,.5) if button.disabled else Color.WHITE
		button.tooltip_text = str(option.display_name)+"\n"+str(option.get("short_effect",""))+"\n"+view.root._specialization_block_reason(species,str(option.id))
		button.pressed.connect(func(): choose_specialization.call_deferred(id,str(option.id)))
		detail.add_child(button)
		view.label_at(detail,str(option.display_name),Vector2(x,y+92),15,true)
		var text: Label = view.label_at(detail,str(option.get("short_effect","")),Vector2(x,y+115),13)
		text.size = Vector2(172,54); text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func choose_specialization(id: String, spec_id: String) -> bool:
	var species: String = members[id].species_id
	if not view.root._choose_early_specialization(species,spec_id,false): return false
	persist(); show_info(id); view.update_battle_readiness()
	return true

func _quick_care(id: String, action: String) -> void:
	if not members.has(id) or view.battle != null: return
	var species: String = members[id].species_id
	var result: Dictionary = view.root._care_for_monster(species,action)
	if not bool(result.get("ok",false)): return
	if view.placement.has("resources") and view.placement.resources is Dictionary:
		view.placement.resources["food"] = GameState.food
	view.update_wallet()
	play_care_feedback(id,result)
	show_info(id)

func play_care_feedback(id: String, result: Dictionary) -> void:
	var node: Node2D = units.get(id)
	if is_instance_valid(node) and node.is_inside_tree():
		var base_y: float = float(node.get_meta("care_base_y",node.position.y))
		node.set_meta("care_base_y",base_y)
		node.position.y = base_y
		var bounce := node.create_tween()
		bounce.tween_property(node,"position:y",base_y-14.0,0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		bounce.tween_property(node,"position:y",base_y,0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if not is_instance_valid(view.chrome) or not view.chrome.is_inside_tree(): return
	var anchor: Vector2 = unit_rect(id).get_center() if assignments.has(id) else (detail.position+Vector2(detail.size.x*0.5,40.0))
	var bounds: Vector2 = view.size/view.ui_unit
	var gain_text: String = "♥ +%d%s" % [int(result.get("gain",0))," · +8%" if bool(result.get("buff_applied",false)) else ""]
	var gain_label: Label = view.label_at(view.chrome,gain_text,Vector2(clampf(anchor.x-60.0,12.0,bounds.x-150.0),clampf(anchor.y-52.0,24.0,bounds.y-80.0)),20,true)
	gain_label.name = "V141CareGainFloat"
	gain_label.modulate = Color("#ffd5a1")
	gain_label.z_as_relative = false; gain_label.z_index = 3925
	var ft := gain_label.create_tween()
	ft.tween_property(gain_label,"position:y",gain_label.position.y-36.0,0.9)
	ft.parallel().tween_property(gain_label,"modulate:a",0.0,0.9)
	ft.tween_callback(func():
		if is_instance_valid(gain_label): gain_label.queue_free())
	var response := str(result.get("response",""))
	if response == "": return
	if is_instance_valid(_active_care_bubble): _active_care_bubble.queue_free()
	var bubble := PanelContainer.new(); bubble.name = "V141CareBubble"
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.z_as_relative = false; bubble.z_index = 3925
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11,0.08,0.16,0.95)
	style.border_color = Color(0.85,0.72,0.42,0.9)
	style.set_border_width_all(1); style.set_corner_radius_all(8)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: style.set_content_margin(side,8)
	bubble.add_theme_stylebox_override("panel",style)
	var speech := Label.new(); speech.text = response
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech.custom_minimum_size = Vector2(220,0)
	speech.add_theme_font_override("font",view.BODY_FONT)
	speech.add_theme_font_size_override("font_size",UISettings.scaled_font_size(15))
	speech.add_theme_color_override("font_color",Color("#fff3d9"))
	bubble.add_child(speech)
	bubble.position = Vector2(clampf(anchor.x-120.0,12.0,bounds.x-260.0),clampf(anchor.y-112.0,24.0,bounds.y-120.0))
	view.chrome.add_child(bubble)
	_active_care_bubble = bubble
	var bt := bubble.create_tween()
	bt.tween_interval(3.0)
	bt.tween_property(bubble,"modulate:a",0.0,0.25)
	bt.tween_callback(func():
		if is_instance_valid(bubble): bubble.queue_free())
