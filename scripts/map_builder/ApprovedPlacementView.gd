extends "res://scripts/map_builder/ApprovedMapView.gd"
## Branch management UI: generated raster controls, model-only placement edits.
const Grade = preload("res://scripts/map_builder/ApprovedGradeProgression.gd")
const Placement = preload("res://scripts/map_builder/ApprovedPlacement.gd")
const Assembly = preload("res://scripts/map_builder/ApprovedTileAssembler.gd")
const ScreenLayout = preload("res://scripts/map_builder/ApprovedPlacementLayout.gd")
const Monsters = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")
const MonsterUI = preload("res://scripts/map_builder/ApprovedMonsterPlacementUI.gd")
const Design=preload("res://scripts/ui/kit/UIKit.gd")
const FeatureGuideToastScript = preload("res://scripts/ui/FeatureGuideToast.gd")
const DecorRules = preload("res://scripts/map_builder/PlotDecorationRules.gd")
const KIT := "res://assets/ui/kit/icons/icon_"
var MINIMAP_BOUNDS := Rect2(-144,135,4000,2319)
const UI_ART := "res://assets/maps/v130r_step2/ui/"
const TITLE_FONT = preload("res://assets/fonts/NEXON_Maplestory_Bold.otf")
const BODY_FONT = preload("res://assets/fonts/NEXON_Maplestory_Light.otf")
const START_CENTER := Vector2(1930,1390)
const START_ZOOM := .75
const ICONS := {"barracks":"build_barracks","recovery_nest":"build_recovery_nest","ward_core":"build_ward_core","watchtower":"build_watchtower","bait_treasure":"build_decoy_treasure","spikes":"build_spike_trap","sticky":"build_sticky_trap","push_pad":"build_push_pad","blast_mine":"build_blast_mine","fear_statue":"build_fear_statue"}
const DECOR_ORDER := ["torch", "banner", "skulls", "crystal", "statue", "brazier"]
var placement: Dictionary
var baseline: Dictionary
var terrain_data: Dictionary
var door_data: Dictionary
var build_kind := ""
var moving_id := ""
var selected_id := ""
var preview: Dictionary = {}
var hover_cell := Vector2i(-999,-999)
var preview_layer: Node2D
var sites_layer: Node2D
var radial: Control
var info: Control
var wallet: Control
var status_text: Label
var palette_buttons := {}
var build_filter := "all"
var build_filter_buttons := {}
var decor_kind := ""
var decor_buttons := {}
var decor_counts := {}
var decor_preview_cell := Vector2i(-999,-999)
var decor_preview_ok := false
var valid_decor_cells: Array[Vector2i] = []
var feature_guide_toast: Control
var pointer_down := false
var click_armed := false
var press_position := Vector2.ZERO
var grab_offset := Vector2i.ZERO
var panel_mode := ""
var last_save_error: Error = OK
var sites_generation := 0
var sites_pending := false
var ui_unit := 1.0
var ui_rects := {}
var costs := {}
var mini_viewport: SubViewport
var mini_picture: TextureRect
var mini_outline: NinePatchRect
var mini_clip: Control
var start_solution := {}
var context_rects: Array[Rect2] = []
var resource_rows: Array[Control] = []
var selection_layer: Node2D
var radial_backdrop: Polygon2D
var context_layout := {}
var context_tween: Tween
var monster_ui: Node
var battle
var battle_ui: Node
var finish_pending := false
var battle_start_notice: Control
var mobile_actions: GridContainer
var campaign_actions: ScrollContainer
var mobile_cancel: Button
var mobile_confirm: Button
var mobile_rotate: Button
var mobile_facing := "S"
var phase_panel: Control
var phase_button: Button
var phase_status: Label
var tray_instruction: Label
var phase_steps: Array[Button] = []
var build_tray: ScrollContainer
var build_drag_ghost: TextureRect
var pointer_position := Vector2.ZERO
var valid_build_cells: Array[Vector2i] = []
var facility_preview: Control
var facility_preview_text: Label
var facility_synergy_chip: PanelContainer
var facility_synergy_name: Label
var management_harmony: Node
var _mobile_actions_sig := ""
static var _cached_mini_outline_texture: ImageTexture = null
static var _cached_start_target_rects: Dictionary = {}
static var _cached_interior_used_rects: Dictionary = {}

func _interior_used_rect(asset: String) -> Rect2i:
	if not _cached_interior_used_rects.has(asset):
		_cached_interior_used_rects[asset] = texture(Layout.ART+asset).get_image().get_used_rect()
	return _cached_interior_used_rects[asset]

func setup(game: Node) -> void:
	root = game; name = "ApprovedMapManagement"
	size = game.get_viewport().get_visible_rect().size; clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	state = Layout.read()
	terrain_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/v130r_step2/terrain.json"))
	door_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/v130r_step2/door_directions.json"))
	baseline = Placement.initial(game,"F" if Grade.enabled() else "E")
	placement = baseline if Grade.enabled() else Placement.load_copy(baseline)
	if not placement.get("ok",false): placement = baseline
	monster_ui = MonsterUI.new(); monster_ui.view = self; add_child(monster_ui)
	monster_ui.members = Monsters.roster(root)
	var copy := Grade.load_session(game) if Grade.enabled() else Monsters.load_copy(placement,monster_ui.members)
	placement = copy.layout; monster_ui.assignments = copy.defenders
	for species in placement.get("specializations",{}):
		if not root.monster_roster.has(species): root.monster_roster[species] = {"level":1,"exp":0}
		root.monster_roster[species]["specialization_id"] = placement.specializations[species]
	state = Layout.read(str(placement.get("grade","E")))
	monster_ui.food_income = 15 if placement.get("grade","E")=="F" else 23
	if food_enabled():
		placement.food_state = GameState.Food.migrate(placement.get("food_state",{}),int(placement.day))
		GameState.food_state = placement.food_state.duplicate(true)
		GameState.food_income = GameState.Food.income(int(placement.day))
		monster_ui.food_income = GameState.effective_food_income(int(placement.day))
		monster_ui.joined = placement.food_state.owned.duplicate()
		# Restore the same two contracts; restarting cannot grant a new pair.
		if not placement.food_state.contracts.is_empty(): root.selected_contract_ids.assign(placement.food_state.contracts)
		elif root.selected_contract_ids.is_empty():
			for id in monster_ui.joined:
				if not monster_ui.members.has(id): continue
				var species: String = monster_ui.members[id].species_id
				if DataRegistry.update2_contracts.has(species) and root.selected_contract_ids.size()<2: root.selected_contract_ids.append(species)
		if not monster_ui.unlock_all:
			var owned: Array = monster_ui.unlocked()
			for id in monster_ui.assignments.keys():
				if id not in owned: monster_ui.assignments.erase(id)
	world = Node2D.new(); world.name = "DynamicApprovedPieces"; add_child(world)
	var story_owned: Array = []
	for id in monster_ui.unlocked(): story_owned.append(monster_ui.members[id].species_id)
	for id in monster_ui.joined:
		if monster_ui.members.has(id): story_owned.append(monster_ui.members[id].species_id)
	root.set_meta("v130r_owned_species",story_owned)
	render_map()
	build_chrome()
	show_default()
	if root.start_flow != null and (root.start_flow.replaying or (root.start_flow.fresh and int(placement.day) == 1)) and root.start_flow.guide_step <= 4:
		if placement.buildings.any(func(b): return not b.fixed): monster_ui.set_mode("place")
		focus_day1_entrance()
	game.get_viewport().size_changed.connect(resize_workspace)
	# Existing menu uses drawn controls. This branch's image controls own input.
	call_deferred("hide_legacy_menu")
	if food_enabled(): call_deferred("check_recruits")

func hide_legacy_menu() -> void:
	var menu: Node = root.ui_layer.find_child("CommonGameMenuButton",true,false)
	if menu!=null: menu.hide()

func texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path] = load(path)
	return textures[path]

func clear_management_harmony() -> void:
	if is_instance_valid(management_harmony):
		management_harmony.set_enabled(false)
		management_harmony.free()
	management_harmony = null

func render_map() -> void:
	clear_management_harmony()
	if placement.get("grade","") in ["D","C"]:
		terrain_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/v130r_step10/terrain_"+str(placement.grade).to_lower()+".json"))
		var extent := Placement.dimensions(placement)
		var a := project(Vector2(0,0)); var b := project(Vector2(extent))
		MINIMAP_BOUNDS = Rect2(Vector2(a.x-220,project(Vector2(extent.x,0)).y-260),Vector2(b.x-a.x+440,(extent.x+extent.y)*32+600))
	else:
		terrain_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/v130r_step2/terrain.json"))
		MINIMAP_BOUNDS = Rect2(-144,135,4000,2319)
	Assembly.populate(self,placement)
	if placement.get("grade","") in ["D","C"]:
		var first := true
		for child in world.get_children():
			if not child is Sprite2D or child.name=="DynamicCaveBackground": continue
			var r: Rect2 = child.transform*child.get_rect()
			MINIMAP_BOUNDS = r if first else MINIMAP_BOUNDS.merge(r); first = false
		MINIMAP_BOUNDS = MINIMAP_BOUNDS.grow(45)
	sites_layer = Node2D.new(); sites_layer.name = "ValidPlacementCells"; sites_layer.z_index = 25; world.add_child(sites_layer)
	preview_layer = Node2D.new(); preview_layer.name = "PlacementGhost"; preview_layer.z_index = 3600; world.add_child(preview_layer)
	selection_layer = Node2D.new(); selection_layer.name = "SelectedBuildingOutline"; selection_layer.z_index = 2; world.add_child(selection_layer)
	root.graph.layout["approved_map_step2"] = placement
	if battle==null:
		management_harmony = preload("res://scripts/combat/V131ColorHarmony.gd").new()
		management_harmony.name = "ManagementColorHarmony"
		world.add_child(management_harmony)
		management_harmony.setup_management(self)
	if is_instance_valid(monster_ui): monster_ui.render_units(); monster_ui.refresh_cards()
	# Rebuilt cave sprites must cover the current camera after construction too.
	if is_instance_valid(chrome): set_camera(camera_center,camera_scale)
	if is_instance_valid(mini_viewport): call_deferred("rebuild_minimap")

func cell_highlight(parent: Node, cell: Vector2i, tint: Color, border_color: Color = Color.TRANSPARENT, border_width: float = 2.5, show_center_mark: bool = false) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture(UI_ART+"cell_highlight.png")
	sprite.position = project(Vector2(cell)+Vector2(.5,.5))
	sprite.scale = Vector2(.94,.94); sprite.self_modulate = tint
	parent.add_child(sprite)
	var outline := Line2D.new(); outline.name = "PlacementCellBorder"
	outline.points = PackedVector2Array([Vector2(-64,0),Vector2(0,-32),Vector2(64,0),Vector2(0,32),Vector2(-64,0)])
	outline.width = border_width
	outline.default_color = border_color if border_color.a > 0.0 else (Color("e6cf9e") if tint.get_luminance()>.4 else Color("80745f"))
	outline.antialiased = true; sprite.add_child(outline)
	if show_center_mark:
		var inner := Line2D.new(); inner.name = "PlacementCellInnerMark"
		inner.points = PackedVector2Array([Vector2(-24,0),Vector2(0,-12),Vector2(24,0),Vector2(0,12),Vector2(-24,0)])
		inner.width = 2.0; inner.default_color = Color(1,1,1,0.72)
		inner.antialiased = true; sprite.add_child(inner)
	return sprite

func label_at(parent: Node, text: String, point: Vector2, font_size: int = 18, heading: bool = false) -> Label:
	var label := preload("res://scripts/ui/ReadableTooltipLabel.gd").new(); label.text = LanguageSettings.ui_text(text); label.position = point
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font",TITLE_FONT if heading else BODY_FONT); label.add_theme_font_size_override("font_size",UISettings.scaled_font_size(font_size))
	label.add_theme_color_override("font_color",Color("eee9d9"))
	label.add_theme_color_override("font_shadow_color",Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x",1); label.add_theme_constant_override("shadow_offset_y",2)
	parent.add_child(label); return label

func fit_label(label: Label, width: float, minimum_px: int = 10) -> void:
	label.set_meta("localized_slot_width",width)
	label.set_meta("hud_text_fit",true)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size.x = width
	preload("res://scripts/ui/FontReadability.gd").apply(label)

func image_button(parent: Node, icon: String, point: Vector2, width: float, callback: Callable, tooltip: String) -> TextureButton:
	var button := preload("res://scripts/ui/ReadableTooltipTextureButton.gd").new(); button.name = icon
	button.texture_normal = texture(UI_ART+icon+".png")
	button.ignore_texture_size = true; button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.position = point; button.size = Vector2.ONE*width; button.tooltip_text = LanguageSettings.ui_text(tooltip)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(func(): callback.call_deferred())
	button.mouse_entered.connect(func():
		if not button.disabled: button.modulate = Color(1.18,1.18,1.1))
	button.mouse_exited.connect(func():
		if not button.disabled: button.modulate = Color.WHITE)
	parent.add_child(button); return button

func _glass_style(bg: Color = Color(0.075,0.062,0.105,0.92), border: Color = Color("#7d6846"), radius: int = 10, border_w: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_w)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color(0,0,0,0.42)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0,2)
	return style

func panel_image(parent: Node, rect: Rect2) -> Panel:
	var panel := Panel.new()
	panel.position = rect.position; panel.size = rect.size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel",_glass_style())
	parent.add_child(panel); return panel

func art_at(parent: Node, path: String, rect: Rect2) -> TextureRect:
	var image := preload("res://scripts/ui/ReadableTooltipTextureRect.gd").new(); image.texture = texture(path)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.position = rect.position; image.size = rect.size
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(image)
	return image

func resource_line(parent: Node, values: Dictionary, point: Vector2, step: float, affordable: bool = true) -> Control:
	var row := Control.new(); row.position = point; row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row); row.set_meta("values",values.duplicate()); row.set_meta("affordable",affordable)
	var i := 0
	for key in ["gold","mana","food"]:
		if not values.has(key): continue
		var icon := art_at(row,KIT+key+"_64.png",Rect2(i*step,1,18,18)); icon.name = key+"Icon"
		var number := label_at(row,str(values[key]),Vector2(i*step+22,0),16); number.name = key+"Number"
		i += 1
	resource_rows.append(row)
	return row

func resize_workspace() -> void:
	if not is_inside_tree(): return
	size = get_viewport_rect().size
	clear_context()
	chrome.free(); palette_buttons.clear(); build_filter_buttons.clear(); decor_buttons.clear(); decor_counts.clear(); costs.clear(); resource_rows.clear()
	feature_guide_toast = null
	_mobile_actions_sig = ""
	mini_viewport = null; mini_picture = null
	build_chrome(); show_default()

func build_chrome() -> void:
	ui_unit = ScreenLayout.unit(size); ui_rects = ScreenLayout.panels(size)
	chrome = Control.new(); chrome.name = "MapControls"; chrome.scale = Vector2.ONE*ui_unit
	chrome.z_as_relative = false; chrome.z_index = 3900
	chrome.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(chrome)
	radial_backdrop = Polygon2D.new(); radial_backdrop.name = "RadialObsidianDisc"
	radial_backdrop.texture = texture("res://assets/ui/uiux/obsidian_panel.png")
	radial_backdrop.modulate = Color(.32,.34,.42,.46); radial_backdrop.hide(); chrome.add_child(radial_backdrop)
	var tooltip_theme := Theme.new()
	var tooltip_panel := _glass_style(Color(0.06,0.05,0.09,0.96),Color("#9e8355"),8,1)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		tooltip_panel.set_content_margin(side,10)
	tooltip_theme.set_stylebox("panel","TooltipPanel",tooltip_panel)
	tooltip_theme.default_font = BODY_FONT
	tooltip_theme.set_font("font","TooltipLabel",BODY_FONT); tooltip_theme.set_font_size("font_size","TooltipLabel",UISettings.scaled_font_size(16))
	chrome.theme = tooltip_theme
	var hud := panel_image(chrome,local_ui("hud"))
	var day_label := label_at(hud,LanguageSettings.text("map.day_d_grade_s") % [placement.day,placement.get("grade","E")],Vector2(18,12),18,true)
	day_label.name = "GradeDayLabel"
	day_label.add_theme_color_override("font_color",Color("#f0d394"))
	if GameState.Difficulty.feature("comparison"):
		var chip:=Panel.new();chip.name="DifficultyBadgeChip";hud.add_child(chip)
		var style:=StyleBoxFlat.new();style.bg_color=Color(0.14,0.11,0.19,0.95);style.border_color=Color("#806c4c");style.set_border_width_all(1);style.set_corner_radius_all(8)
		chip.add_theme_stylebox_override("panel",style)
		var badge:=label_at(chip,root.continuity.localized("난이도 · ","Difficulty · ","难度 · ")+GameState.Difficulty.name_for(GameState.difficulty,LanguageSettings.locale),Vector2(10,0),15)
		badge.name="DifficultyBadge";badge.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;Design.design_text(badge,"support")
		badge.set_meta("reading_single_line",true);badge.autowrap_mode=TextServer.AUTOWRAP_OFF
		badge.minimum_size_changed.connect(layout_wallet,CONNECT_DEFERRED)
	wallet = resource_line(hud,placement.resources,Vector2(18,46),116,false)
	phase_steps.clear()
	var tabs := panel_image(chrome,local_ui("tabs")); tabs.name = "PhasePanel"; phase_panel = tabs
	build_phase_controls(tabs)
	var tools := panel_image(chrome,local_ui("tools"))
	image_button(tools,"place_auto",Vector2(11,14),32,show_full,LanguageSettings.text("map.full_map_f"))
	image_button(tools,"frame_selected",Vector2(11,68),32,show_default,LanguageSettings.text("map.starting_view_2"))
	if bool(ProjectSettings.get_setting("debug/start_flow14",false)):
		var menu_button := image_button(tools,"place_clear_all",Vector2(11,122),32,Callable(root,"_open_pause_menu"),LanguageSettings.text("map.game_menu"))
		menu_button.texture_normal = preload("res://scripts/ui/kit/UIKitIcons.gd").get_icon("menu",64)
	else: image_button(tools,"place_clear_all",Vector2(11,122),32,func(): get_tree().quit(),LanguageSettings.text("map.close_test_window"))
	if bool(ProjectSettings.get_setting("debug/start_flow14",false)):
		var actions := [["records",root.continuity.localized("기록실","Records","记录室")]]
		if placement.buildings.any(func(b): return b.kind=="watchtower"): actions.append(["forecast",Placement.Effects.text("forecast")])
		var pending_traits: int = root._pending_trait_choices().size()
		actions.append(["traits",root.continuity.localized("특성", "Traits", "特性")])
		if root._raid_unlocked(): actions.append(["raid",root.continuity.localized("원정","Expedition","远征")])
		if root._update4_council_mode_active(): actions.append(["council",root.continuity.localized("의회 결정","Council decision","议会决策")])
		if root._campaign_final_declaration_pending(): actions.append(["declaration",root.continuity.localized("최후 선언","Final declaration","最终宣言")])
		campaign_actions=ScrollContainer.new();campaign_actions.name="CampaignActions";campaign_actions.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
		campaign_actions.follow_focus=true;chrome.add_child(campaign_actions)
		var grid:=GridContainer.new();grid.name="CampaignActionGrid";grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation",8);grid.add_theme_constant_override("v_separation",6);campaign_actions.add_child(grid)
		for i in actions.size():
			var entry: Array = actions[i]
			var button := Button.new(); button.name = "ApprovedCampaign_"+str(entry[0])
			button.text = str(entry[1]); button.position = Vector2(20+(i%2)*228,140+(i/2)*60); button.size = Vector2(220,96 if UISettings.is_mobile_input() else 52)
			button.pressed.connect(open_campaign_action.bind(str(entry[0]))); grid.add_child(button)
			Design.design_button(button,false,"stone")
			if str(entry[0])=="traits" and pending_traits>0:
				var badge:=Label.new();badge.name="PendingTraitBadge";badge.text=str(pending_traits);badge.position=Vector2(170,12);badge.size=Vector2(40,28);badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;button.add_child(badge);Design.design_text(badge,"support",Design.Tokens.DESIGN_GOLD)
			ui_rects["campaign_"+str(entry[0])] = Rect2(button.position*ui_unit,button.size*ui_unit)
	var bar := panel_image(chrome,local_ui("build")); bar.name = "BuildBar"
	var factor := UISettings.text_scale * (1.15 if UISettings.is_mobile_input() else 1.0)
	var filter_bar := HBoxContainer.new()
	filter_bar.name = "BuildFilterBar"
	filter_bar.position = Vector2(14, 4 * factor)
	filter_bar.add_theme_constant_override("separation", roundi(6 * factor))
	bar.add_child(filter_bar)
	var filter_defs := [
		["all", root.continuity.localized("전체", "All", "全部")],
		["facility", root.continuity.localized("시설", "Facilities", "设施")],
		["trap", root.continuity.localized("함정", "Traps", "陷阱")],
		["decor", root.continuity.localized("장식", "Decor", "装饰")]
	]
	var filter_font_px := UISettings.scaled_font_size(14)
	var filter_h := maxf(26.0 * factor, float(BODY_FONT.get_height(filter_font_px) + 10))
	var filter_w := 14.0
	for pair in filter_defs:
		var fid: String = str(pair[0])
		var caption: String = str(pair[1])
		var fbtn := Button.new()
		fbtn.name = "BuildFilter_" + fid
		fbtn.text = caption
		fbtn.focus_mode = Control.FOCUS_ALL
		fbtn.add_theme_font_override("font", BODY_FONT)
		fbtn.add_theme_font_size_override("font_size", filter_font_px)
		var btn_w := ceilf(BODY_FONT.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, filter_font_px).x + 28.0)
		fbtn.custom_minimum_size = Vector2(btn_w, filter_h)
		fbtn.size = fbtn.custom_minimum_size
		fbtn.pressed.connect(set_build_filter.bind(fid))
		filter_bar.add_child(fbtn)
		build_filter_buttons[fid] = fbtn
		filter_w += btn_w + float(roundi(6 * factor))
	filter_w += 8.0
	filter_bar.size = Vector2(filter_w - 14.0, filter_h)
	tray_instruction = tray_label(bar,root.continuity.localized("카드 선택 후 바닥 터치 (또는 드래그)","Tap card → tap floor (or drag)","点击卡牌→点击地面（或拖动）"),Rect2(filter_w,4*factor,maxf(180.0,bar.size.x-filter_w-16.0),filter_h),15,false,"support")
	tray_instruction.add_theme_color_override("font_color",Color("#cfc3ae"))
	status_text = tray_label(bar,"",Rect2(filter_w,4*factor,maxf(180.0,bar.size.x-filter_w-16.0),filter_h),15,false,"support")
	build_tray = create_card_tray(bar,ICONS.size())
	build_tray.position.y = filter_h + 6.0
	build_tray.size.y = maxf(140.0 * factor, bar.size.y - build_tray.position.y - 4.0)
	var index := 0
	for kind in ICONS:
		var card := create_tray_card(build_tray.get_node("Cards"),index,kind)
		var button := image_button(card,ICONS[kind],Vector2(51,28)*factor,60*factor,func(): pass,LanguageSettings.text(Placement.NAMES[kind]))
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tip_text: String = button.tooltip_text+"\n"+"\n".join(Placement.Effects.description(placement,{"kind":kind,"level":1}))+"\n"+Placement.Effects.daily_description(kind) if Placement.Effects.catalog.facilities.has(kind) else button.tooltip_text+"\n"+Placement.Effects.card_text(placement,kind)
		var syn_hint: String = _trap_synergy_hint(kind)
		if syn_hint != "": tip_text += "\n" + syn_hint
		card.tooltip_text = tip_text
		card.gui_input.connect(func(event):
			if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
				begin_build(kind)
				pointer_down = true; press_position = get_global_transform_with_canvas().affine_inverse()*event.global_position; pointer_position = press_position; click_armed = false
				card.accept_event())
		palette_buttons[kind] = card
		var title_lbl := tray_label(card,LanguageSettings.text(Placement.NAMES[kind]),Rect2(Vector2(6,92)*factor,Vector2(150,28)*factor),16,true)
		title_lbl.add_theme_color_override("font_color",Color("#fff2db"))
		var effect:=tray_label(card,Placement.Effects.card_text(placement,kind),Rect2(Vector2(6,122)*factor,Vector2(150,64)*factor),15,false,"support")
		effect.name="FacilityCardEffect_"+kind
		effect.add_theme_color_override("font_color",Color("#cbbdd6"))
		var price: Dictionary = Placement.construction_cost(placement,kind)
		costs[kind] = resource_line(card,price,Vector2(10,8)*factor,72*factor)
		for number in costs[kind].get_children():
			if number is Label: number.add_theme_font_size_override("font_size",UISettings.scaled_font_size(16)); number.position.y = 0; number.size = Vector2(46*factor,24*factor)
		index += 1
	var decor_idx := 0
	for dec_id in DECOR_ORDER:
		var spec: Dictionary = Assembly.DECOR_VISUALS.get(dec_id, {})
		var dcard := create_tray_card(build_tray.get_node("Cards"), decor_idx, "decor_" + dec_id)
		var icon_img := art_at(dcard, str(spec.get("path", KIT + "mana_64.png")), Rect2(Vector2(51, 28) * factor, Vector2(60, 60) * factor))
		icon_img.modulate = spec.get("tint", Color.WHITE)
		var dec_cost: Dictionary = DecorRules.cost(dec_id)
		var cost_row := resource_line(dcard, dec_cost, Vector2(10, 8) * factor, 72 * factor)
		for number in cost_row.get_children():
			if number is Label:
				number.add_theme_font_size_override("font_size", UISettings.scaled_font_size(16))
				number.position.y = 0
				number.size = Vector2(46 * factor, 24 * factor)
		var count_lbl := tray_label(dcard, "0/%d" % DecorRules.per_kind_cap(dec_id), Rect2(Vector2(96, 6) * factor, Vector2(58, 24) * factor), 14, false, "support")
		count_lbl.name = "DecorCount_" + dec_id
		count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count_lbl.add_theme_color_override("font_color", Color("#e6c98a"))
		decor_counts[dec_id] = count_lbl
		var dtitle := tray_label(dcard, DecorRules.name_for(dec_id), Rect2(Vector2(6, 92) * factor, Vector2(150, 28) * factor), 16, true)
		dtitle.add_theme_color_override("font_color", Color("#fff2db"))
		var deffect := tray_label(dcard, _decor_card_text(dec_id), Rect2(Vector2(6, 122) * factor, Vector2(150, 64) * factor), 15, false, "support")
		deffect.name = "DecorCardEffect_" + dec_id
		deffect.add_theme_color_override("font_color", Color("#cbbdd6"))
		dcard.tooltip_text = "%s (%dG)\n%s\n%s" % [
			DecorRules.name_for(dec_id),
			int(dec_cost.get("gold", 0)),
			_decor_card_text(dec_id),
			root.continuity.localized("빈 바닥 클릭·터치: 배치 / 놓인 장식 클릭: 제거(50% 환급)", "Click empty floor to place · click placed decor to remove (50% refund)", "点击空地放置 · 点击已放装饰可拆除（返还50%）")
		]
		dcard.gui_input.connect(func(event):
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				begin_decor(dec_id)
				pointer_down = true; press_position = get_global_transform_with_canvas().affine_inverse() * event.global_position; pointer_position = press_position; click_armed = false
				dcard.accept_event())
		dcard.hide()
		decor_buttons[dec_id] = dcard
		decor_idx += 1
	build_drag_ghost = art_at(chrome,UI_ART+"build_barracks.png",Rect2(0,0,128*factor,128*factor))
	build_drag_ghost.name = "BuildDragGhost"; build_drag_ghost.modulate.a = .96; build_drag_ghost.hide()
	facility_preview=panel_image(chrome,Rect2(0,bar.position.y-122,680,114))
	facility_preview.name="FacilityPlacementFeedback";facility_preview.mouse_filter=Control.MOUSE_FILTER_IGNORE;facility_preview.hide()
	var feedback_row:=HBoxContainer.new();feedback_row.position=Vector2(24,10);feedback_row.size=facility_preview.size-Vector2(48,20);feedback_row.add_theme_constant_override("separation",24);facility_preview.add_child(feedback_row)
	facility_preview_text=tray_label(feedback_row,"",Rect2(Vector2.ZERO,Vector2(280,72)),15)
	facility_preview_text.remove_meta("ux0176_slot") # The row container now owns this responsive width.
	facility_preview_text.name="FacilityPlacementText";facility_preview_text.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN;Design.design_text(facility_preview_text,"support")
	facility_synergy_chip=PanelContainer.new();facility_synergy_chip.name="FacilitySynergyChip";facility_synergy_chip.size_flags_horizontal=Control.SIZE_SHRINK_CENTER;feedback_row.add_child(facility_synergy_chip)
	var link_style:=StyleBoxFlat.new();link_style.bg_color=Color("342919");link_style.border_color=Design.Tokens.DESIGN_GOLD;link_style.set_border_width_all(1);link_style.set_corner_radius_all(Design.Tokens.DESIGN_RADIUS);link_style.set_content_margin_all(24);link_style.content_margin_top=8;link_style.content_margin_bottom=8;facility_synergy_chip.add_theme_stylebox_override("panel",link_style)
	facility_synergy_name=Label.new();facility_synergy_name.name="FacilitySynergyName";facility_synergy_chip.add_child(facility_synergy_name);Design.design_text(facility_synergy_name,"section")
	scale_label = label_at(chrome,"",Vector2(28,size.y/ui_unit-32),14)
	scale_label.hide()
	radial = Control.new(); radial.name = "BuildingRadial"; radial.mouse_filter = Control.MOUSE_FILTER_IGNORE; chrome.add_child(radial)
	info = Control.new(); info.name = "BuildingInfo"; info.mouse_filter = Control.MOUSE_FILTER_IGNORE; chrome.add_child(info)
	build_minimap()
	monster_ui.build_controls(hud,tabs,bar)
	set_build_filter(build_filter)
	update_wallet()
	layout_wallet()
	update_battle_readiness()
	if UISettings.is_mobile_input(): build_mobile_actions()

func tray_label(parent: Node, text: String, rect: Rect2, px: int, heading: bool = false, role: String = "") -> Label:
	var label := label_at(parent,text,rect.position,px,heading)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size = rect.size; label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_meta("ux0176_slot",rect.size)
	label.set_meta("hud_text_fit",true)
	if not role.is_empty(): Design.design_text(label,role)
	preload("res://scripts/ui/FontReadability.gd").apply(label)
	preload("res://scripts/ui/FontReadability.gd").settle_slot.call_deferred(label)
	return label

func create_card_tray(parent: Control, count: int, reserved_width: float = 0) -> ScrollContainer:
	var factor := UISettings.text_scale * (1.15 if UISettings.is_mobile_input() else 1.0)
	var scroll := preload("res://scripts/ui/PlacementCardTray.gd").new()
	scroll.name = "CardTray"; scroll.position = Vector2(12,32*factor)
	scroll.size = Vector2(parent.size.x-24-reserved_width,198*factor)
	scroll.pitch = 172*factor; parent.add_child(scroll)
	var content := Control.new(); content.name = "Cards"
	content.custom_minimum_size = Vector2(count*scroll.pitch-10*factor,194*factor)
	content.mouse_filter = Control.MOUSE_FILTER_PASS; scroll.add_child(content)
	return scroll

func create_tray_card(parent: Node, index: int, id: String) -> Control:
	var factor := UISettings.text_scale * (1.15 if UISettings.is_mobile_input() else 1.0)
	var card := panel_image(parent,Rect2(Vector2(index*172,0)*factor,Vector2(162,192)*factor)); card.name = id
	card.add_theme_stylebox_override("panel",_glass_style(Color(0.11,0.095,0.155,0.95),Color("#5f4f39"),10,1))
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.mouse_entered.connect(func():
		card.add_theme_stylebox_override("panel",_glass_style(Color(0.15,0.13,0.205,0.98),Color("#b89a64"),10,1)))
	card.mouse_exited.connect(func():
		card.add_theme_stylebox_override("panel",_glass_style(Color(0.11,0.095,0.155,0.95),Color("#5f4f39"),10,1)))
	var frame := Panel.new(); frame.name = "SelectedFrame"
	var sel_style := StyleBoxFlat.new()
	sel_style.bg_color = Color(0,0,0,0)
	sel_style.border_color = Color("#f2cf7e")
	sel_style.set_border_width_all(2); sel_style.set_corner_radius_all(10)
	frame.add_theme_stylebox_override("panel",sel_style)
	frame.size = card.size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE; frame.hide(); card.add_child(frame)
	return card

func build_phase_controls(parent: Control) -> void:
	var factor := UISettings.text_scale * (1.15 if UISettings.is_mobile_input() else 1.0)
	for i in 3:
		var button := Button.new(); button.name = ["BuildTab","PlaceTab","CombatStep"][i]
		button.position = Vector2(14+i*99,12)*factor; button.size = Vector2(94,40)*factor
		button.add_theme_font_override("font",TITLE_FONT); button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(15))
		button.pressed.connect(func():
			if battle!=null: return
			if i<2: monster_ui.set_mode("build" if i==0 else "place")
			else: activate_phase_action())
		parent.add_child(button); phase_steps.append(button)
	phase_button = Button.new(); phase_button.name = "ApprovedDayAction"
	phase_button.position = Vector2(14,62)*factor; phase_button.size = Vector2(292,96)*factor
	phase_button.add_theme_font_override("font",TITLE_FONT)
	phase_button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(19))
	phase_button.pressed.connect(activate_phase_action); parent.add_child(phase_button)
	phase_button.add_theme_stylebox_override("normal",_glass_style(Color("#2a221b"),Color("#b89a60"),10,2))
	phase_button.add_theme_stylebox_override("hover",_glass_style(Color("#3a2f24"),Color("#ebd090"),10,2))
	phase_button.add_theme_stylebox_override("pressed",_glass_style(Color("#231c16"),Color("#ebd090"),10,2))
	phase_button.add_theme_stylebox_override("focus",_glass_style(Color("#3a2f24"),Color("#ebd090"),10,2))
	phase_status = tray_label(parent,"",Rect2(Vector2(14,168)*factor,Vector2(292,58)*factor),15)
	phase_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func activate_phase_action() -> void:
	if battle!=null: return
	if monster_ui.mode=="build": monster_ui.set_mode("place")
	elif preparation_only(): confirm_preparation_day()
	else: start_battle()

func update_phase_controls() -> void:
	if not is_instance_valid(phase_button): return
	var current := 2 if battle!=null or monster_ui.mode=="battle" else 1 if monster_ui.mode=="place" else 0
	var titles := [root.continuity.localized("건설","Build","建造"),root.continuity.localized("배치","Deploy","布置"),root.continuity.localized("전투","Battle","战斗")]
	for i in 3:
		var step := phase_steps[i]
		step.text = titles[i]
		step.modulate = Color.WHITE if i==current else Color(.90,.88,.83) if i<current else Color(.80,.78,.72)
		step.add_theme_color_override("font_disabled_color",Color("d0c3a6"))
		var step_style := StyleBoxFlat.new(); step_style.bg_color = Color("4c3f2a") if i==current else Color("1d1826")
		step_style.border_color = Color("e8cb8b") if i==current else Color("4f4234"); step_style.set_border_width_all(2 if i==current else 1); step_style.set_corner_radius_all(8)
		for state_name in ["normal","hover","pressed","disabled","focus"]: step.add_theme_stylebox_override(state_name,step_style)
		step.add_theme_font_size_override("font_size",UISettings.scaled_font_size(15))
		step.disabled = current==2
	phase_panel.visible = current<2; phase_button.visible = current<2; phase_status.visible = current<2
	if current==2:
		var factor := UISettings.text_scale * (1.15 if UISettings.is_mobile_input() else 1.0)
		phase_panel.size.y = 80*factor
		phase_panel.position.y = size.y/ui_unit-246*factor-12
		ui_rects["phases"] = Rect2(phase_panel.position*ui_unit,phase_panel.size*ui_unit)
	phase_button.text = root.continuity.localized("다음: 몬스터 배치 ▶","Next: Deploy ▶","下一步：布置怪物 ▶") if current==0 else LanguageSettings.text("map.ready") if preparation_only() else root.continuity.localized("전투 시작","Start battle","开始战斗")
	phase_button.add_theme_color_override("font_color",Color("ffe29a") if current==0 else Color("ffd05c"))
	for state_name in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new(); style.bg_color = Color("52432c") if current==1 else Color("2a221b")
		style.border_color = Color("e8ce98") if current==1 else Color("b89a60")
		style.set_border_width_all(2); style.set_corner_radius_all(10)
		phase_button.add_theme_stylebox_override(state_name,style)
	var font: Font = phase_button.get_theme_font("font")
	phase_button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(19))
	preload("res://scripts/ui/FontReadability.gd").wrap_button(phase_button)
	if current==0:
		phase_status.text = root.continuity.localized("시설 %d개 건설됨","%d facilities built","已建造%d座设施") % placement.buildings.filter(func(b): return not b.fixed).size()
	else:
		phase_status.text = root.continuity.localized("몬스터 %d/%d","Monsters %d/%d","怪物 %d/%d") % [monster_ui.assignments.size(),monster_ui.total_slots()]
	if current==1 and not preparation_only():
		var ready: Dictionary = root._management_start_state(true)
		if not ready.can_start: phase_status.text = battle_block_reason(ready)
	Design.design_button(phase_button,not is_instance_valid(info) or info.get_child_count()==0,"stone")

func update_card_selection() -> void:
	for kind in palette_buttons:
		palette_buttons[kind].get_node("SelectedFrame").visible = kind==build_kind
	for dec_id in decor_buttons:
		decor_buttons[dec_id].get_node("SelectedFrame").visible = dec_id==decor_kind

func set_build_filter(next_filter: String) -> void:
	build_filter = next_filter if next_filter in ["all", "facility", "trap", "decor"] else "all"
	if build_filter == "decor":
		cancel_build()
	else:
		cancel_decor()
	for fid in build_filter_buttons:
		var fbtn: Button = build_filter_buttons[fid]
		var active: bool = fid == build_filter
		var style := _glass_style(Color("#3a2d20") if active else Color(0.11, 0.095, 0.155, 0.92), Color("#f2cf7e") if active else Color("#5f4f39"), 6, 2 if active else 1)
		style.content_margin_left = 10; style.content_margin_right = 10
		style.content_margin_top = 2; style.content_margin_bottom = 2
		for st in ["normal", "hover", "pressed", "focus"]:
			fbtn.add_theme_stylebox_override(st, style)
		fbtn.add_theme_color_override("font_color", Color("#ffe7a3") if active else Color("#cfc3ae"))
	if not is_instance_valid(build_tray):
		return
	var factor := UISettings.text_scale * (1.15 if UISettings.is_mobile_input() else 1.0)
	var vis_idx := 0
	if build_filter == "decor":
		for kind in palette_buttons:
			palette_buttons[kind].hide()
		for dec_id in DECOR_ORDER:
			if not decor_buttons.has(dec_id):
				continue
			var dcard: Control = decor_buttons[dec_id]
			dcard.show()
			dcard.position.x = float(vis_idx) * build_tray.pitch
			vis_idx += 1
		show_feature_guide(
			TutorialGuidanceHistory.GUIDE_DECORATIONS,
			root.continuity.localized("장식 6종 전투 보너스", "6 Decorations · Combat Bonuses", "6种装饰 · 战斗加成"),
			root.continuity.localized(
				"장식 6종은 치명타·공격·둔화·마력·옥좌 방어·함정 피해를 소폭 올립니다(종류별 최대 3개 · 철거 시 50% 환급 · 무장식 클리어 가능).",
				"6 decorations grant small crit, ATK, slow, Mana, Throne guard, or trap buffs (max 3 each · 50% refund · optional to clear).",
				"6种装饰可小幅提升暴击、攻击、减速、魔力、王座减伤与陷阱伤害（每种上限3个 · 拆除返还50% · 无装饰也可通关）。"
			),
			false
		)
	else:
		for dec_id in decor_buttons:
			decor_buttons[dec_id].hide()
		for kind in ICONS:
			if not palette_buttons.has(kind):
				continue
			var card: Control = palette_buttons[kind]
			var show_card := build_filter == "all" or (build_filter == "trap" and Placement.is_trap(kind)) or (build_filter == "facility" and not Placement.is_trap(kind))
			card.visible = show_card
			if show_card:
				card.position.x = float(vis_idx) * build_tray.pitch
				vis_idx += 1
	var cards_node: Control = build_tray.get_node_or_null("Cards")
	if cards_node != null:
		cards_node.custom_minimum_size.x = maxf(1.0, float(vis_idx) * build_tray.pitch - 10.0 * factor)
	build_tray.scroll_horizontal = 0

func build_mobile_actions() -> void:
	mobile_actions = GridContainer.new(); mobile_actions.columns=3; mobile_actions.name = "MobilePlacementActions"
	mobile_actions.position = Vector2(24,local_ui("build").position.y-144)
	mobile_actions.add_theme_constant_override("h_separation",16);mobile_actions.add_theme_constant_override("v_separation",16)
	chrome.add_child(mobile_actions)
	for id in ["cancel","rotate","confirm"]:
		var button := Button.new(); button.name = "Mobile"+id.capitalize()
		button.custom_minimum_size = Vector2(160,128)
		button.add_theme_font_override("font",BODY_FONT)
		button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(27))
		for state in ["normal","hover","pressed","disabled","focus"]:
			var style := preload("res://scripts/ui/ObsidianStyleBox.gd").new()
			style.texture = texture("res://assets/ui/uiux/obsidian_button.png"); style.button_shape = true
			style.panel_texture = texture("res://assets/ui/uiux/obsidian_panel.png")
			button.add_theme_stylebox_override(state,style)
		button.text = root.continuity.localized("취소","Cancel","取消") if id=="cancel" else (root.continuity.localized("회전","Rotate","旋转") if id=="rotate" else root.continuity.localized("확정","Confirm","确认"))
		mobile_actions.add_child(button)
		if id=="cancel": mobile_cancel = button; button.pressed.connect(cancel_mobile_action)
		elif id=="confirm": mobile_confirm = button; button.pressed.connect(_on_mobile_confirm)
		else: mobile_rotate = button; button.pressed.connect(rotate_mobile_preview)
	mobile_actions.hide()

func _on_mobile_confirm() -> void:
	if build_kind != "":
		commit_preview()
	elif decor_kind != "":
		commit_decor_preview()

func cancel_mobile_action() -> void:
	if battle!=null:
		battle_ui.cancel_command()
	else:
		monster_ui.cancel_drag(); monster_ui.close_info(); cancel_build(); cancel_decor(); clear_context()

func _process(_delta: float) -> void:
	if is_instance_valid(phase_button) and phase_panel.visible:
		var pulse := 1.0+.055*sin(Time.get_ticks_msec()/1000.0*3.0) if monster_ui.mode=="place" else 1.0
		phase_button.self_modulate = Color(pulse,pulse,pulse)
	if is_instance_valid(tray_instruction): tray_instruction.visible = status_text.text.is_empty()
	if not UISettings.is_mobile_input() or not is_instance_valid(mobile_actions): return
	var command_pending: bool = battle!=null and is_instance_valid(battle_ui) and (battle_ui.pending_command!="" or battle_ui.pending_power!="")
	var power_top: float = battle_ui.power_bar.position.y if battle!=null and is_instance_valid(battle_ui) and is_instance_valid(battle_ui.power_bar) else local_ui("build").position.y
	if battle!=null and is_instance_valid(battle_ui) and is_instance_valid(battle_ui.heart_panel) and battle_ui.heart_panel.visible:
		power_top = minf(power_top, battle_ui.heart_panel.position.y)
	var m_sig: String = "%s|%s|%s|%s|%s|%s|%s" % [str(battle!=null), build_kind, decor_kind, monster_ui.drag_id, str(command_pending), str(bool(preview.get("ok",false)) or decor_preview_ok), str(int(roundf(power_top)))]
	if m_sig == _mobile_actions_sig: return
	_mobile_actions_sig = m_sig
	mobile_actions.visible = build_kind!="" or decor_kind!="" or monster_ui.drag_id!="" or command_pending
	mobile_confirm.visible = build_kind!="" or decor_kind!=""
	mobile_confirm.disabled = (not preview.get("ok",false)) if build_kind!="" else (not decor_preview_ok)
	mobile_rotate.visible = build_kind!="" and not Placement.is_trap(build_kind)
	if battle==null:
		# Reuse the right phase panel while placing; leave the map feedback readable.
		mobile_actions.columns=2
		mobile_actions.position=phase_panel.position+Vector2(12,12)
		mobile_actions.size=phase_panel.size-Vector2(24,24)
		for button in mobile_actions.get_children():button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		for step in phase_steps:step.visible=not mobile_actions.visible
		phase_button.visible=not mobile_actions.visible;phase_status.visible=not mobile_actions.visible
	else:
		mobile_actions.columns=3;mobile_actions.position=Vector2(24,maxf(360.0,power_top-140.0))
		mobile_actions.size=Vector2.ZERO
	if mobile_actions.visible: ui_rects["mobile_actions"] = Rect2(mobile_actions.position*ui_unit,mobile_actions.size*ui_unit)
	else: ui_rects.erase("mobile_actions")

func _trap_synergy_hint(kind: String) -> String:
	match kind:
		"spikes": return root.continuity.localized("시너지: 둔화(끈끈이·감시탑) 상태 적에게 피해 1.5배","Synergy: 1.5× damage to slowed enemies (Sticky/Watchtower)","联动：对减速敌人造成1.5倍伤害（黏液/瞭望塔）")
		"sticky": return root.continuity.localized("시너지: 가시 함정·감시탑과 연계해 둔화 적 추가 피해","Synergy: Enables Spike bonus damage + stronger slow fields","联动：与尖刺陷阱配合触发额外伤害并强化减速")
		"push_pad": return root.continuity.localized("시너지: 폭발 지뢰·공포 석상과 연계해 반복 피해/공포 유발","Synergy: Knocks enemies into Blast Mines or Fear Statues","联动：将敌人推入爆炸地雷或恐惧石像再次触发效果")
		"blast_mine": return root.continuity.localized("시너지: 밀치기 발판으로 지뢰 위에 밀어 넣으면 연쇄 폭발","Synergy: Pair with Push Pad to slam packs onto mines","联动：配合弹射踏板将敌群推上地雷引爆")
		"fear_statue": return root.continuity.localized("시너지: 밀치기·둔화로 경로에 오래 묶어 사기 붕괴 유도","Synergy: Combines with Push Pad & slows for sustained panic","联动：配合弹射与减速延长恐惧并削弱敌方士气")
	return ""

func rotate_mobile_preview() -> void:
	mobile_facing = ["N","E","S","W"][(["N","E","S","W"].find(mobile_facing)+1)%4]
	var cell := hover_cell
	hover_cell = Vector2i(-999,-999)
	update_preview(screen_cell(Vector2(cell+grab_offset)+Vector2(.5,.5)))

func local_ui(key: String) -> Rect2:
	var r: Rect2 = ui_rects[key]
	return Rect2(r.position/ui_unit,r.size/ui_unit)

func layout_wallet() -> void:
	var hud := wallet.get_parent() as Control
	hud.name="ResourceHUD"
	var day: Label=hud.get_node("GradeDayLabel")
	day.position=Vector2(18,12);day.add_theme_font_size_override("font_size",UISettings.scaled_font_size(18))
	day.size=Vector2(day.get_theme_font("font").get_string_size(day.text,HORIZONTAL_ALIGNMENT_LEFT,-1,day.get_theme_font_size("font_size")).x+8,maxf(28,day.get_line_height()+2))
	var row_height := maxf(30.0,day.size.y)
	var chip: Control=hud.get_node_or_null("DifficultyBadgeChip")
	var chip_w := 0.0
	if chip!=null:
		var badge: Label=chip.get_node("DifficultyBadge")
		var badge_font_h := badge.get_theme_font("font").get_height(badge.get_theme_font_size("font_size"))
		var badge_h := clampf(maxf(32.0,ceilf(maxf(badge.get_combined_minimum_size().y,badge_font_h))+8.0),32.0,54.0)
		var badge_w := maxf(badge.get_combined_minimum_size().x,badge.get_theme_font("font").get_string_size(badge.text,HORIZONTAL_ALIGNMENT_LEFT,-1,badge.get_theme_font_size("font_size")).x)
		chip.size=Vector2(badge_w+20.0,badge_h)
		badge.position=Vector2(10.0,0.0);badge.size=Vector2(badge_w,badge_h)
		chip_w=chip.size.x
		row_height=maxf(row_height,badge_h)
	wallet.position=Vector2(18,12+row_height+6)
	var x:=0.0;var wallet_height:=28.0
	for key in ["gold","mana","food"]:
		var number: Label=wallet.get_node_or_null(key+"Number")
		if number==null:continue
		number.add_theme_font_size_override("font_size",UISettings.scaled_font_size(18))
		var icon: Control=wallet.get_node(key+"Icon");icon.position=Vector2(x,4);icon.size=Vector2(20,20)
		number.position=Vector2(x+25,0)
		number.size=Vector2(number.get_theme_font("font").get_string_size(number.text,HORIZONTAL_ALIGNMENT_LEFT,-1,number.get_theme_font_size("font_size")).x+8,maxf(28,number.get_line_height()+2))
		wallet_height=maxf(wallet_height,number.size.y);x+=number.size.x+44
	var width:=maxf(x+18,456)
	if chip!=null:
		width=maxf(width,day.size.x+chip_w+48)
		chip.position=Vector2(width-chip_w-18,10)
	var bottom:=wallet.position.y+wallet_height+6
	if is_instance_valid(monster_ui.food_detail):
		var detail: Label=monster_ui.food_detail
		var measured:=detail.get_theme_font("font").get_string_size(detail.text,HORIZONTAL_ALIGNMENT_LEFT,-1,detail.get_theme_font_size("font_size"))
		width=maxf(width,measured.x+36);detail.position=Vector2(18,bottom);detail.size=Vector2(width-36,maxf(24,detail.get_line_height()+2))
		detail.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;bottom+=detail.size.y
	if chip!=null:chip.position.x=width-chip.size.x-18
	monster_ui.warning.position=Vector2(18,bottom+4)
	if monster_ui.warning.visible:bottom+=maxf(28,monster_ui.warning.get_child(0).size.y)+6
	hud.size=Vector2(width,bottom+10);ui_rects.hud=Rect2(hud.position*ui_unit,hud.size*ui_unit)
	_layout_campaign_buttons()
	if is_instance_valid(facility_preview):
		facility_preview.position=Vector2(hud.position.x+hud.size.x+20,local_ui("build").position.y-122)
		facility_preview.size=Vector2(size.x/ui_unit-facility_preview.position.x-20,114)
		var feedback: Control=facility_preview.get_child(0);feedback.position=Vector2(24,10);feedback.size=facility_preview.size-Vector2(48,20)

func _layout_campaign_buttons() -> void:
	if not is_instance_valid(campaign_actions):return
	if battle!=null:
		campaign_actions.hide();ui_rects.erase("campaign_actions");return
	var hud: Control=wallet.get_parent();var grid: GridContainer=campaign_actions.get_node("CampaignActionGrid")
	var top:=hud.position.y+hud.size.y+8
	var height:=96.0 if UISettings.is_mobile_input() else 52.0
	grid.columns=2 if UISettings.is_mobile_input() and grid.get_child_count()*(height+6)>local_ui("build").position.y-12-top else 1
	campaign_actions.position=Vector2(hud.position.x,top)
	campaign_actions.size=Vector2(hud.size.x,maxf(0,local_ui("build").position.y-12-top))
	var column_width: float=(hud.size.x-8*(grid.columns-1))/grid.columns
	for button in grid.get_children():
		button.custom_minimum_size=Vector2(0,height);button.size=Vector2(column_width,height);button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.set_meta("readable_button_width",column_width);button.autowrap_mode=TextServer.AUTOWRAP_WORD
		preload("res://scripts/ui/FontReadability.gd").apply(button)
		if button.has_node("PendingTraitBadge"):
			var badge: Control=button.get_node("PendingTraitBadge");badge.position=Vector2(column_width-badge.size.x-10,8)
	ui_rects["campaign_actions"]=Rect2(campaign_actions.position*ui_unit,campaign_actions.size*ui_unit)
	for key in ui_rects.keys():
		if str(key).begins_with("campaign_") and key!="campaign_actions":ui_rects.erase(key)

func update_wallet() -> void:
	if wallet==null: return
	for key in placement.resources:
		var number := wallet.get_node_or_null(key+"Number")
		if number!=null: number.text = str(placement.resources[key])
	for row in resource_rows:
		if not is_instance_valid(row) or not row.get_meta("affordable",false): continue
		var values: Dictionary = row.get_meta("values")
		for key in values:
			var enough: bool = placement.resources.get(key,0)>=values[key]
			row.get_node(key+"Number").modulate = Color.WHITE if enough else Color(1,.27,.25)
			row.get_node(key+"Icon").modulate = Color.WHITE if enough else Color(.32,.32,.38)
	for kind in palette_buttons:
		var rule: Dictionary = placement.catalog[kind]
		var price := Placement.construction_cost(placement,kind)
		costs[kind].set_meta("values",price)
		for key in price: costs[kind].get_node(key+"Number").text=str(price[key])
		palette_buttons[kind].modulate = Color.WHITE if Placement.can_pay(placement,Placement.construction_cost(placement,kind)) and placement.stage>=rule.stage else Color(.5,.5,.5)
		preload("res://scripts/ui/FontReadability.gd").readable_card_copy(palette_buttons[kind])
	var placed_decor_rows: Array = placement.get("decorations", [])
	var placed_decor_counts := {}
	for dec_row in placed_decor_rows:
		if dec_row is Dictionary:
			var did := str(dec_row.get("id", ""))
			placed_decor_counts[did] = int(placed_decor_counts.get(did, 0)) + 1
	for dec_id in decor_buttons:
		var dec_cnt := int(placed_decor_counts.get(dec_id, 0))
		var dec_cap := DecorRules.per_kind_cap(dec_id)
		if decor_counts.has(dec_id) and is_instance_valid(decor_counts[dec_id]):
			decor_counts[dec_id].text = "%d/%d" % [dec_cnt, dec_cap]
		var dec_ok: bool = bool(DecorRules.can_add_decoration(placed_decor_rows, dec_id).get("ok", false)) and Placement.can_pay(placement, DecorRules.cost(dec_id))
		decor_buttons[dec_id].modulate = Color.WHITE if dec_ok else Color(.5, .5, .5)
		preload("res://scripts/ui/FontReadability.gd").readable_card_copy(decor_buttons[dec_id])
	if is_instance_valid(monster_ui): monster_ui.update_food()
	update_phase_controls()

func cost_text(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for key in cost:
		parts.append(str({"gold":LanguageSettings.text("map.g"),"mana":LanguageSettings.text("map.m"),"food":LanguageSettings.text("map.f")}.get(key,key))+str(cost[key]))
	return " · ".join(parts) if not parts.is_empty() else "0"

func build_minimap() -> void:
	var panel := panel_image(chrome,local_ui("minimap")); panel.name = "Minimap"
	var mini_title := label_at(panel,LanguageSettings.text("map.minimap"),Vector2(12,6),15,true)
	mini_title.add_theme_color_override("font_color",Color("#f0d394"))
	mini_clip = Control.new(); mini_clip.position = Vector2(10,32); mini_clip.size = Vector2(236,126)
	mini_clip.clip_contents = true; panel.add_child(mini_clip)
	mini_viewport = SubViewport.new(); mini_viewport.name = "AssembledMapOverview"
	mini_viewport.size = Vector2i(1000,580); mini_viewport.world_2d = World2D.new()
	mini_viewport.disable_3d = true; mini_viewport.gui_disable_input = true
	mini_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE; panel.add_child(mini_viewport)
	mini_picture = TextureRect.new(); mini_picture.position = Vector2(9,0); mini_picture.size = Vector2(218,126)
	mini_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; mini_picture.texture = mini_viewport.get_texture()
	mini_picture.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mini_picture.gui_input.connect(minimap_input); mini_clip.add_child(mini_picture)
	mini_outline = NinePatchRect.new()
	# Scale the existing GPT frame before nine-slice assembly, so its painted
	# brass rim remains within each 8px slice even at the smallest viewport box.
	if _cached_mini_outline_texture == null:
		var frame := texture("res://assets/ui/uiux/obsidian_panel.png").get_image()
		frame.resize(256,256,Image.INTERPOLATE_LANCZOS)
		_cached_mini_outline_texture = ImageTexture.create_from_image(frame)
	mini_outline.texture = _cached_mini_outline_texture
	mini_outline.draw_center = false
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: mini_outline.set_patch_margin(side,8)
	mini_outline.modulate = Color(2.5,2.4,1.7); mini_outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mini_picture.add_child(mini_outline)
	rebuild_minimap()

func rebuild_minimap() -> void:
	if not is_instance_valid(mini_viewport): return
	for child in mini_viewport.get_children(): child.free()
	var miniature := world.duplicate() as Node2D
	for layer in ["ValidPlacementCells","PlacementGhost","SelectedBuildingOutline","ManagementColorHarmony"]:
		var child := miniature.get_node_or_null(layer)
		if child!=null: child.free()
	var ratio := Vector2(mini_viewport.size)/MINIMAP_BOUNDS.size
	miniature.scale = ratio; miniature.position = -MINIMAP_BOUNDS.position*ratio
	# The overview owns a fixed, full-size background, independent of panning.
	var cave: Sprite2D = miniature.get_node_or_null("DynamicCaveBackground")
	if cave!=null:
		cave.position = MINIMAP_BOUNDS.position; cave.scale = MINIMAP_BOUNDS.size/cave.texture.get_size()
	mini_viewport.add_child(miniature)
	mini_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	update_minimap_outline()

func update_minimap_outline() -> void:
	if not is_instance_valid(mini_picture): return
	var visible := Rect2(camera_center-size/2/camera_scale,size/camera_scale)
	var clipped := visible.intersection(MINIMAP_BOUNDS)
	mini_outline.position = (clipped.position-MINIMAP_BOUNDS.position)/MINIMAP_BOUNDS.size*mini_picture.size
	mini_outline.size = clipped.size/MINIMAP_BOUNDS.size*mini_picture.size

func minimap_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		clear_context(); cancel_build(); cancel_decor()
		set_camera(MINIMAP_BOUNDS.position+event.position/mini_picture.size*MINIMAP_BOUNDS.size,camera_scale)
		mini_picture.accept_event()

func show_default() -> void:
	# Match Step2B gui(): set_camera(Vector2(1930,1390),.75) before radial_edge.
	# Scale with the shorter viewport ratio; wider aspects reveal extra cells.
	var center := START_CENTER
	if placement.get("grade","E") in ["F","D","C"]: center = project(Vector2(Placement.dimensions(placement))/2)
	# Center the map in the workspace above the tray, without the old top tabs.
	var workspace := Rect2(Vector2(16,82)*ui_unit,Vector2(size.x-32*ui_unit,ui_rects.build.position.y-64*ui_unit))
	if battle==null:
		var left: float=local_ui("hud").end.x+24
		workspace=Rect2(Vector2(left,82)*ui_unit,Vector2(size.x-(left+16)*ui_unit,ui_rects.build.position.y-94*ui_unit))
	var zoom := START_ZOOM*1.28*ScreenLayout.unit(size)
	var targets := start_targets()
	if not targets.is_empty():
		var bounds := targets[0]
		for target in targets: bounds = bounds.merge(target)
		zoom = minf(zoom,minf(workspace.size.x/bounds.size.x,workspace.size.y/bounds.size.y))
		if battle==null:
			var extent:=Placement.dimensions(placement)
			for corner in [Vector2.ZERO,Vector2(extent.x,0),Vector2(extent),Vector2(0,extent.y)]:bounds=bounds.expand(project(corner))
			zoom=minf(zoom,minf(workspace.size.x/bounds.size.x,workspace.size.y/bounds.size.y))
		center = bounds.get_center()
	center += (size/2-workspace.get_center())/zoom
	start_solution = {"center":center,"zoom":zoom}
	set_camera(start_solution.center,start_solution.zoom)

func focus_day1_entrance() -> void:
	var points: Array[Vector2] = []
	for b in placement.buildings:
		if str(b.get("id","")) in ["entrance","barracks","watchtower","bait_treasure"]:
			points.append(project(Vector2(b.rect.position)+Vector2(b.rect.size)*0.5))
	if points.is_empty():
		var ent: Dictionary = Placement.building(placement,"entrance")
		if not ent.is_empty(): points.append(project(Vector2(ent.rect.position)+Vector2(ent.rect.size)*0.5))
	if points.is_empty(): return
	var bounds := Rect2(points[0],Vector2.ZERO)
	for p in points: bounds = bounds.expand(p)
	bounds = bounds.grow(150.0)
	var workspace := Rect2(Vector2(220,56)*ui_unit,Vector2(size.x-260*ui_unit,ui_rects.build.position.y-76*ui_unit))
	var zoom := clampf(minf(workspace.size.x/bounds.size.x,workspace.size.y/bounds.size.y),1.04*ui_unit,1.12*ui_unit)
	var center := bounds.get_center()+(size/2-workspace.get_center())/zoom
	set_camera(center,zoom)

func start_targets() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for asset in ["interiors/throne.png","interiors/entrance.png"]:
		var sprite: Sprite2D = world.get_node(asset.replace("/","_").trim_suffix(".png"))
		if not _cached_start_target_rects.has(asset):
			_cached_start_target_rects[asset] = sprite.texture.get_image().get_used_rect()
		var used: Rect2i = _cached_start_target_rects[asset]
		result.append(Rect2(sprite.position+Vector2(used.position),Vector2(used.size)))
	return result

func show_full() -> void:
	if placement.get("grade","") in ["D","C"]:
		var bounds := MINIMAP_BOUNDS
		var safe := Rect2(Vector2(24,100)*ui_unit,size-Vector2(48,300)*ui_unit)
		var zoom := minf(safe.size.x/bounds.size.x,safe.size.y/bounds.size.y)
		set_camera(bounds.get_center()+(size/2-safe.get_center())/zoom,zoom)
		return
	var center := MINIMAP_BOUNDS.get_center()
	if placement.get("grade","E")=="F": center += Vector2(120,-90)
	set_camera(center,minf(size.x/MINIMAP_BOUNDS.size.x,size.y/MINIMAP_BOUNDS.size.y))

func set_camera(center: Vector2, factor: float) -> void:
	camera_scale = clampf(factor,.05*ui_unit,1.5*ui_unit)
	camera_center = center
	var half := size/2/camera_scale
	var bounds := MINIMAP_BOUNDS if placement.get("grade","") in ["D","C"] else CAMERA_BOUNDS
	camera_center = camera_center.clamp(bounds.position,bounds.end)
	world.scale = Vector2.ONE*camera_scale
	world.position = size/2-camera_center*camera_scale
	var cave: Sprite2D = world.get_node_or_null("DynamicCaveBackground")
	if cave!=null:
		var extent := Vector2(4000,2250).max(size/camera_scale)*1.08
		cave.scale = extent/cave.texture.get_size()
		cave.position = camera_center-extent/2
	if scale_label!=null: scale_label.text = LanguageSettings.text("map.wheel_zoom_drag_pan_f_full_2_start_esc_cancel")
	if is_instance_valid(radial): update_context_position()
	update_minimap_outline()

func screen_cell(cell: Vector2) -> Vector2:
	return world.position+project(cell)*camera_scale

func zoom_at(point: Vector2, factor: float) -> void:
	var before := camera_center+(point-size/2)/camera_scale
	var next := clampf(camera_scale*factor,.05*ui_unit,1.5*ui_unit)
	set_camera(before-(point-size/2)/next,next)

func cell_at(point: Vector2) -> Vector2i:
	return Vector2i(Layout.unproject((point-world.position)/camera_scale,Placement.dimensions(placement).x).floor())

func begin_build(kind: String, moving: String = "") -> void:
	clear_context(); cancel_decor(); build_kind = kind; moving_id = moving; hover_cell = Vector2i(-999,-999)
	if UISettings.is_mobile_input(): mobile_facing = str(Placement.building(placement,moving).get("preferred","S"))
	grab_offset = Vector2i.ZERO
	sites_generation += 1
	var generation := sites_generation
	status_text.text = LanguageSettings.text(Placement.NAMES[kind])+LanguageSettings.text("map.choose_a_location")
	valid_build_cells.clear(); update_card_selection()
	build_drag_ghost.texture = texture(UI_ART+ICONS[kind]+".png")
	if kind in ["push_pad", "blast_mine", "fear_statue"]:
		show_feature_guide(
			TutorialGuidanceHistory.GUIDE_TRAP_SYNERGY,
			root.continuity.localized("함정 시너지 미리보기", "Trap Synergy Preview", "陷阱联动预览"),
			root.continuity.localized(
				"배치 미리보기 중 황금 연결선이 뜨면 인접 함정·시설과 시너지가 발동합니다. (밀치기·폭발 지뢰·공포 석상)",
				"Gold link lines during placement show active trap & facility synergies (Push Pad, Blast Mine, Fear Statue).",
				"放置预览出现金色连线时，即触发与邻近陷阱或设施的联动（弹射踏板·爆炸地雷·恐惧石像）。"
			),
			false
		)
	show_sites(kind,moving,generation)

func show_sites(kind: String, moving: String, generation: int) -> void:
	for child in sites_layer.get_children(): child.free()
	sites_pending = true
	var count := 0
	for y in range(Placement.dimensions(placement).y):
		for x in range(Placement.dimensions(placement).x):
			if generation!=sites_generation or not is_inside_tree(): return
			var c := Vector2i(x,y)
			var attempt := Placement.preview(placement,kind,c,moving)
			if attempt.get("ok",false): valid_build_cells.append(c)
			cell_highlight(sites_layer,c,Color(.3,1,.68,.18) if attempt.get("ok",false) else Color(1,.15,.16,.035))
			count += 1
			if count%12==0: await get_tree().process_frame
	sites_pending = false

func update_preview(point: Vector2) -> void:
	pointer_position = point
	var cell := cell_at(point)-grab_offset
	var nearest := cell
	var distance := 82*ui_unit
	for candidate in valid_build_cells:
		var d := screen_cell(Vector2(candidate+grab_offset)+Vector2(.5,.5)).distance_to(point)
		if d<distance: distance = d; nearest = candidate
	cell = nearest
	if pointer_down and point.distance_to(press_position)>12:
		build_drag_ghost.position = point/ui_unit-Vector2(build_drag_ghost.size.x/2,140+build_drag_ghost.size.y/2)
		build_drag_ghost.show()
	if cell==hover_cell: return
	hover_cell = cell
	preview = Placement.preview(placement,build_kind,cell,moving_id)
	if UISettings.is_mobile_input() and preview.get("ok",false) and not Placement.is_trap(build_kind):
		var id := moving_id if moving_id!="" else build_kind+("_owned_" if placement.get("grade","") in ["D","C"] else "_")+str(preview.serial)
		Placement.building(preview,id)["preferred"] = mobile_facing
		preview = Placement.rebuild(preview)
	for child in preview_layer.get_children(): child.free()
	var valid: bool = preview.get("ok",false)
	var tint := Color(.92,.85,.67,.9) if valid else Color(.3,.27,.23,.85)
	var side: Vector2i = placement.catalog[build_kind].size
	for y in range(side.y):
		for x in range(side.x): cell_highlight(preview_layer,cell+Vector2i(x,y),tint)
	if valid:
		for c in preview.road_cells:
			if not placement.road_cells.has(c): cell_highlight(preview_layer,c,Color(.8,.74,.59,.7))
		if not Placement.is_trap(build_kind):
			var id := moving_id if moving_id!="" else build_kind+("_owned_" if placement.get("grade","") in ["D","C"] else "_")+str(preview.serial)
			for c in preview.influence.get(id,[]): cell_highlight(preview_layer,c,Color(.55,.45,1,.13))
			var b := Placement.building(preview,id)
			var objects: Array = []
			Assembly.building(self,preview,b,objects,preview_layer)
			for r in objects:
				var sprite := Assembly.piece(self,r.asset,r.anchor,preview_layer); sprite.modulate.a = .8
			for c in preview.doors[id].front: cell_highlight(preview_layer,c,Color(1,.8,.25,.9))
	else:
		status_text.text = LanguageSettings.text(Placement.NAMES[build_kind])+" · "+str(preview.get("errors",[LanguageSettings.text("map.cannot_place_here")])[0])
	# Keep the ghost visible even over an invalid surface.
	var asset := "traps/"+build_kind+".png" if Placement.is_trap(build_kind) else "interiors/"+build_kind+".png"
	if not valid or Placement.is_trap(build_kind):
		var anchor := project(Vector2(cell)+Vector2(.5,.5)) if side==Vector2i.ONE else project(Vector2(cell.x,cell.y+side.y))
		var ghost := Assembly.piece(self,asset,anchor,preview_layer); ghost.modulate = Color(1,1,1,.8) if valid else Color(.55,.51,.45,.75)
	if valid: status_text.text = LanguageSettings.text(Placement.NAMES[build_kind])+LanguageSettings.text("map.ready_to_place")
	if valid and Placement.is_trap(build_kind):
		var warning:=Placement.Effects.trap_warning(preview,cell)
		if warning!="": status_text.text+=" · "+warning
	if is_instance_valid(facility_preview):
		facility_preview.visible=valid
		# The feedback band already shows the route warning. Keep the original
		# status text for diagnostics without repeating it above the card tray.
		status_text.visible=not valid
		if valid:
			var row: Dictionary={} if Placement.is_trap(build_kind) else Placement.building(preview,moving_id if moving_id!="" else build_kind+("_owned_" if placement.get("grade","") in ["D","C"] else "_")+str(preview.serial))
			var trap_kind_arg := build_kind if Placement.is_trap(build_kind) else ""
			var model:=Placement.Effects.preview_model(preview,row,monster_ui.assignments,cell,trap_kind_arg)
			var origin_world := project(Vector2(cell)+Vector2(.5,.5)) if Placement.is_trap(build_kind) else project(Vector2(row.rect.get_center()))
			for slink in Placement.Effects.synergy_links(preview,row,cell,trap_kind_arg):
				var line := Line2D.new()
				line.points = PackedVector2Array([origin_world, project(Vector2(slink.target_cell)+Vector2(.5,.5))])
				line.width = 4.0; line.default_color = Color(1.0, 0.85, 0.35, 0.9); line.antialiased = true
				preview_layer.add_child(line)
			var pieces: Array[String]=[]
			if int(model.affected)>0:pieces.append(root.continuity.localized("수비 %d명","%d defenders","%d名守军")%int(model.affected))
			pieces.append(root.continuity.localized("경로 %d칸","Route: %d tiles","距路径%d格")%int(model.distance))
			var link_names: Array[String]=[]
			for link in model.synergies:
				link_names.append({
					"hospital":root.continuity.localized("야전 병원","Field hospital","野战医院"),
					"watch_trap":root.continuity.localized("망루·함정","Tower + trap","哨塔与陷阱"),
					"decoy_spike":root.continuity.localized("미끼·가시","Decoy + spikes","诱饵与尖刺"),
					"sticky_blast":root.continuity.localized("끈적·폭발","Sticky + blast","黏液与爆裂"),
					"push_spike":root.continuity.localized("밀치기·가시","Push + spikes","弹射与尖刺"),
					"watch_fear":root.continuity.localized("망루·공포","Tower + fear","哨塔与恐惧")
				}.get(link,""))
			facility_preview_text.text=" · ".join(pieces)
			facility_synergy_chip.visible=not link_names.is_empty();facility_synergy_name.text=" · ".join(link_names)
			facility_synergy_chip.custom_minimum_size.x=facility_synergy_name.get_theme_font("font").get_string_size(facility_synergy_name.text,HORIZONTAL_ALIGNMENT_LEFT,-1,facility_synergy_name.get_theme_font_size("font_size")).x+48
			facility_preview.set_meta("facility_preview",model)
			if Placement.is_trap(build_kind):
				var warning:=Placement.Effects.trap_warning(preview,cell)
				if warning!="": facility_preview_text.text+=" · "+root.continuity.localized("경로 밖 함정","Off-path trap","陷阱远离路径");facility_preview.tooltip_text=warning
			var available: float=facility_preview.get_child(0).size.x-(facility_synergy_chip.custom_minimum_size.x+24 if facility_synergy_chip.visible else 0)
			facility_preview_text.custom_minimum_size.x=minf(maxf(1,available),facility_preview_text.get_theme_font("font").get_string_size(facility_preview_text.text,HORIZONTAL_ALIGNMENT_LEFT,-1,facility_preview_text.get_theme_font_size("font_size")).x+8)

func commit_preview() -> void:
	if not preview.get("ok",false): return
	preload("res://scripts/achievements/AchievementGameplay.gd").construction(placement,preview,build_kind,moving_id)
	placement = preview; cancel_build(); render_map(); update_wallet()
	last_save_error = monster_ui.persist()
	status_text.text = LanguageSettings.text("map.saved") if last_save_error==OK else LanguageSettings.text("map.test_save_failed_90")+str(last_save_error)

func cancel_build() -> void:
	if is_instance_valid(facility_preview): facility_preview.hide()
	sites_generation += 1; sites_pending = false
	build_kind = ""; moving_id = ""; preview = {}; pointer_down = false; click_armed = false
	if is_instance_valid(status_text): status_text.text = "";status_text.show()
	valid_build_cells.clear(); update_card_selection()
	if is_instance_valid(build_drag_ghost): build_drag_ghost.hide()
	for parent in [sites_layer,preview_layer]:
		if is_instance_valid(parent):
			for child in parent.get_children(): child.free()

func show_feature_guide(help_id: String, title_text: String, body_text: String, allow_late_cycle: bool = false, duration: float = 5.5) -> bool:
	if not is_instance_valid(chrome) or root == null or not is_inside_tree():
		return false
	if root.get("start_flow") != null and (is_instance_valid(root.start_flow.guide) or ((root.start_flow.fresh or root.start_flow.replaying) and int(root.start_flow.guide_step) <= 4)):
		return false
	var day_val: int = int(placement.get("day", GameState.day))
	var cycle_val: int = int(root.campaign_cycle_index)
	if not TutorialGuidanceHistory.should_show_feature_guide(help_id, day_val, cycle_val, allow_late_cycle):
		return false
	TutorialGuidanceHistory.dismiss_help(help_id, true)
	if is_instance_valid(feature_guide_toast):
		feature_guide_toast.queue_free()
		feature_guide_toast = null
	var toast := FeatureGuideToastScript.new()
	chrome.add_child(toast)
	toast.configure(self, help_id, title_text, body_text, duration)
	feature_guide_toast = toast
	return true

func _decor_card_text(dec_id: String) -> String:
	match dec_id:
		"torch": return root.continuity.localized("치명타 +3%", "Crit +3%", "暴击 +3%")
		"banner": return root.continuity.localized("아군 공격 +4%", "Ally ATK +4%", "友军攻击 +4%")
		"skulls": return root.continuity.localized("적 둔화 +3%", "Enemy Slow +3%", "敌人减速 +3%")
		"crystal": return root.continuity.localized("시작 마력 +8", "Start MP +8", "初始魔力 +8")
		"statue": return root.continuity.localized("옥좌 피해 -4%", "Throne DMG -4%", "王座减伤 -4%")
		"brazier": return root.continuity.localized("함정 피해 +5%", "Trap DMG +5%", "陷阱伤害 +5%")
	return ""

func begin_decor(dec_id: String) -> void:
	clear_context(); cancel_build(); cancel_decor()
	decor_kind = dec_id
	decor_preview_cell = Vector2i(-999,-999)
	decor_preview_ok = false
	valid_decor_cells.clear()
	update_card_selection()
	var blocked_cells := {}
	for b in placement.get("buildings", []):
		for bx in range(b.rect.position.x, b.rect.end.x):
			for by in range(b.rect.position.y, b.rect.end.y):
				blocked_cells[Vector2i(bx, by)] = true
	for d in placement.get("decorations", []):
		if d is Dictionary and d.get("cell") is Array and d.cell.size() == 2:
			blocked_cells[Vector2i(int(d.cell[0]), int(d.cell[1]))] = true
	var can_add: bool = bool(DecorRules.can_add_decoration(placement.get("decorations", []), dec_id).get("ok", false))
	var can_afford: bool = Placement.can_pay(placement, DecorRules.cost(dec_id))
	var dims := Placement.dimensions(placement)
	for y in range(dims.y):
		for x in range(dims.x):
			var c := Vector2i(x, y)
			if can_add and can_afford and not placement.water.has(c) and not placement.road_cells.has(c) and not blocked_cells.has(c):
				valid_decor_cells.append(c)
				if is_instance_valid(sites_layer):
					cell_highlight(sites_layer, c, Color(.3, 1, .68, .18))
	if is_instance_valid(status_text):
		status_text.text = DecorRules.name_for(dec_id) + LanguageSettings.text("map.choose_a_location")

func update_decor_preview(point: Vector2) -> void:
	pointer_position = point
	var cell := cell_at(point)
	var nearest := cell
	var best_d := 82.0 * ui_unit
	for cand in valid_decor_cells:
		var d := screen_cell(Vector2(cand) + Vector2(0.5, 0.5)).distance_to(point)
		if d < best_d:
			best_d = d
			nearest = cand
	cell = nearest
	if cell == decor_preview_cell:
		return
	decor_preview_cell = cell
	if is_instance_valid(preview_layer):
		for child in preview_layer.get_children():
			child.free()
	decor_preview_ok = cell in valid_decor_cells
	var tint := Color(.92, .85, .67, .9) if decor_preview_ok else Color(.3, .27, .23, .85)
	if is_instance_valid(preview_layer):
		cell_highlight(preview_layer, cell, tint)
		var spec: Dictionary = Assembly.DECOR_VISUALS.get(decor_kind, {})
		var tex: Texture2D = texture(str(spec.get("path", KIT + "mana_64.png")))
		if tex != null:
			var sprite := Sprite2D.new()
			sprite.texture = tex
			var h := float(spec.get("height", 56.0))
			sprite.scale = Vector2.ONE * (h / maxf(1.0, tex.get_size().y))
			sprite.position = project(Vector2(cell) + Vector2(0.5, 0.5)) + Vector2(0.0, -h * 0.42)
			sprite.modulate = Color(spec.get("tint", Color.WHITE), 0.85 if decor_preview_ok else 0.45)
			preview_layer.add_child(sprite)
	if is_instance_valid(status_text):
		status_text.text = DecorRules.name_for(decor_kind) + (LanguageSettings.text("map.ready_to_place") if decor_preview_ok else (" · " + LanguageSettings.text("map.cannot_place_here")))

func commit_decor_preview() -> void:
	if decor_kind == "" or not decor_preview_ok:
		return
	var res: Dictionary = Placement.place_decoration(placement, decor_kind, decor_preview_cell)
	if not res.get("ok", false):
		if is_instance_valid(status_text):
			status_text.text = " · ".join(res.get("errors", [LanguageSettings.text("map.cannot_place_here")]))
		cancel_decor()
		return
	placement = res
	cancel_decor()
	render_map()
	update_wallet()
	last_save_error = monster_ui.persist()
	if is_instance_valid(status_text):
		status_text.text = LanguageSettings.text("map.saved") if last_save_error == OK else LanguageSettings.text("map.test_save_failed_90") + str(last_save_error)

func cancel_decor() -> void:
	decor_kind = ""
	decor_preview_cell = Vector2i(-999,-999)
	decor_preview_ok = false
	valid_decor_cells.clear()
	pointer_down = false
	click_armed = false
	update_card_selection()
	if is_instance_valid(status_text) and build_kind == "":
		status_text.text = ""
		status_text.show()
	for parent in [sites_layer, preview_layer]:
		if is_instance_valid(parent):
			for child in parent.get_children():
				child.free()

func try_remove_decoration_at(cell: Vector2i) -> bool:
	var res: Dictionary = Placement.remove_decoration(placement, cell)
	if not res.get("ok", false):
		return false
	placement = res
	render_map()
	update_wallet()
	last_save_error = monster_ui.persist()
	if is_instance_valid(status_text):
		status_text.text = root.continuity.localized("장식 제거 완료 (50% 환급)", "Decoration removed (50% refund)", "已拆除装饰（返还50%）")
	return true

func clear_context() -> void:
	if is_instance_valid(phase_button):Design.design_button(phase_button,true,"stone")
	if context_tween!=null: context_tween.kill(); context_tween = null
	selected_id = ""; panel_mode = ""
	context_rects.clear(); context_layout.clear()
	if is_instance_valid(radial_backdrop): radial_backdrop.hide()
	if is_instance_valid(selection_layer):
		for child in selection_layer.get_children(): child.free()
	for parent in [radial,info]:
		if is_instance_valid(parent):
			for child in parent.get_children(): child.free()
	if is_instance_valid(preview_layer):
		for child in preview_layer.get_children(): child.free()

func select_building(id: String) -> void:
	clear_context(); selected_id = id
	var b := Placement.building(placement,id)
	if b.is_empty(): return
	var names := ["menu_info","menu_upgrade","menu_move","menu_dismantle_refund","menu_assign_defenders"]
	for i in range(names.size()):
		var icon: String = names[i]
		var callback := context_action.bind(icon)
		var button := image_button(radial,icon,Vector2.ZERO,64,callback,[LanguageSettings.text("map.info"),LanguageSettings.text("map.upgrade"),LanguageSettings.text("map.move"),LanguageSettings.text("map.dismantle_refund"),LanguageSettings.text("map.defense_posts")][i])
		var title := label_at(button,[LanguageSettings.text("map.info"),LanguageSettings.text("map.upgrade"),LanguageSettings.text("map.move"),LanguageSettings.text("map.dismantle"),LanguageSettings.text("map.defend")][i],Vector2(-8,63),14,true)
		title.size.x = 80; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.set_meta("action_index",i)
		if b.fixed and i in [1,2,3]: button.disabled = true; button.modulate = Color(.4,.4,.4)
	show_selection(b)
	fit_context()

func show_selection(b: Dictionary) -> void:
	for child in selection_layer.get_children(): child.free()
	var r: Rect2i = b.rect
	for y in range(r.position.y,r.end.y):
		for x in range(r.position.x,r.end.x):
			if x in [r.position.x,r.end.x-1] or y in [r.position.y,r.end.y-1]:
				cell_highlight(selection_layer,Vector2i(x,y),Color(1.5,1.2,.48,.95))

func context_action(icon: String) -> void:
	var b := Placement.building(placement,selected_id)
	if b.is_empty(): return
	if icon=="menu_move":
		var id := selected_id; begin_build(b.kind,id); return
	if icon=="menu_assign_defenders":
		monster_ui.set_mode("place")
		return
	show_info(icon)

func show_info(mode: String) -> void:
	panel_mode = mode
	for child in info.get_children(): child.free()
	var b := Placement.building(placement,selected_id)
	var left: float=local_ui("hud").end.x+24
	var top: float=maxf(local_ui("minimap").end.y,local_ui("tools").end.y)+12
	var max_w: float=size.x/ui_unit-left-24.0
	var max_h: float=local_ui("build").position.y-top-12.0
	var desired_h: float=396.0 if UISettings.is_touch_ui() or UISettings.text_scale > 1.1 else 340.0
	var height: float=minf(desired_h, max_h)
	info.set_meta("content_height",height)
	info.size=Vector2(roundf(minf(700.0, max_w)),roundf(height))
	panel_image(info,Rect2(Vector2.ZERO,info.size))
	var body:=VBoxContainer.new();body.name="FacilityInfoBody"
	info.add_child(body)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_left=24;body.offset_top=24;body.offset_right=-24;body.offset_bottom=-24
	body.add_theme_constant_override("separation",14)
	var header:=HBoxContainer.new();header.add_theme_constant_override("separation",14);body.add_child(header)
	var next := Placement.upgrade(placement,b.id) if mode=="menu_upgrade" else {}
	var after := Placement.building(next,b.id) if next.get("ok",false) else {}
	var level := "Lv%d → Lv%d" % [b.level,after.level] if not after.is_empty() else "Lv%d" % b.level
	var title := facility_copy(header,LanguageSettings.text(Placement.NAMES[b.kind]),true)
	title.name="FacilityTitle";Design.design_text(title,"section",Design.Tokens.DESIGN_GOLD)
	title.custom_minimum_size.x = ceilf(Design.Fonts.font_for_role(Design.Fonts.ROLE_EMPHASIS).get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,Design.design_pixels("section")).x) + 8.0
	title.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	title.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var capacity := LanguageSettings.text("map.d_d_defenders") % [b.capacity,after.capacity] if not after.is_empty() and after.capacity!=b.capacity else LanguageSettings.text("map.d_defenders") % b.capacity
	var capacity_copy:=facility_copy(header,level+" · "+LanguageSettings.text("map.defender_capacity")+capacity)
	Design.design_text(capacity_copy,"support")
	capacity_copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	capacity_copy.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var close := image_button(header,"place_clear_all",Vector2.ZERO,40,func():
		for child in info.get_children(): child.free()
		panel_mode = ""; fit_context(), LanguageSettings.text("map.close"))
	close.name="CloseInfo";close.custom_minimum_size=Vector2(40,40);close.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var effect := effect_comparison(b,next,after)
	var scroll:=ScrollContainer.new();scroll.name="FacilityEffectScroll"
	scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO;body.add_child(scroll)
	var list:=GridContainer.new(); list.columns = 2; list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("h_separation",12); list.add_theme_constant_override("v_separation",10); scroll.add_child(list)
	var lines: Array[String]=effect.duplicate()
	var daily:=Placement.Effects.daily_description(str(b.kind))
	if daily!="": lines.append(daily)
	for link in Placement.Effects.synergy_ids(placement,b): lines.append(Placement.Effects.text(link))
	for line in lines:
		var chip := PanelContainer.new(); chip.size_flags_horizontal=Control.SIZE_EXPAND_FILL; chip.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var chip_style := StyleBoxFlat.new(); chip_style.bg_color=Color(0.08,0.06,0.12,0.86); chip_style.border_color=Color("#4a3c59")
		chip_style.set_border_width_all(1); chip_style.set_corner_radius_all(8)
		for side in [SIDE_LEFT,SIDE_RIGHT]: chip_style.set_content_margin(side,14)
		for side in [SIDE_TOP,SIDE_BOTTOM]: chip_style.set_content_margin(side,8)
		chip.add_theme_stylebox_override("panel",chip_style); list.add_child(chip)
		var copy:=facility_copy(chip,line)
		copy.tooltip_text="\n".join(effect_lines(b));copy.mouse_filter=Control.MOUSE_FILTER_PASS
		if line.contains("→"):Design.design_text(copy,"body",Design.Tokens.DESIGN_UP)
	var footer:=HBoxContainer.new();footer.name="FacilityInfoFooter";footer.add_theme_constant_override("separation",16);footer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.add_child(footer)
	footer.visible=mode in ["menu_upgrade","menu_dismantle_refund"]
	if mode=="menu_dismantle_refund":
		facility_cost_row(footer,Placement.refund(b,placement),false)
		facility_confirm_row(footer,"menu_dismantle_refund",confirm_dismantle,LanguageSettings.text("map.confirm_dismantle"))
	elif mode=="menu_upgrade":
		if after.is_empty(): facility_copy(list," · ".join(next.get("errors",[LanguageSettings.text("map.upgrade_limit_reached")])))
		facility_cost_row(footer,Placement.upgrade_cost(placement,b),true)
		var confirm := facility_confirm_row(footer,"menu_upgrade",confirm_upgrade,LanguageSettings.text("map.confirm_upgrade"))
		confirm.disabled = after.is_empty()
		if confirm.disabled: confirm.modulate = Color(.4,.4,.4)
	else:
		for c in placement.influence.get(b.id,[]): cell_highlight(preview_layer,c,Color(.6,.45,1,.12))
	update_wallet()
	Design.design_screen(info,"FacilityConfirmAction" if mode in ["menu_upgrade","menu_dismantle_refund"] else "","stone")
	fit_context()

func facility_copy(parent: Node, text: String, heading: bool=false) -> Label:
	var copy:=label_at(parent,text,Vector2.ZERO,26,heading)
	copy.autowrap_mode=TextServer.AUTOWRAP_WORD
	copy.set_meta("reading_whole_words",true)
	copy.add_theme_constant_override("line_spacing",ceili(copy.get_theme_font("font").get_height(copy.get_theme_font_size("font_size"))*.3))
	copy.custom_minimum_size.x=0;copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	Design.design_text(copy,"body")
	return copy

func effect_comparison(b: Dictionary, next: Dictionary, after: Dictionary) -> Array[String]:
	if after.is_empty() or not Placement.Effects.catalog.facilities.has(b.kind): return effect_lines(b)
	var before_values:=Placement.Effects.effects(placement,b)
	var after_values:=Placement.Effects.effects(next,after)
	var rows: Array=[ ["radius",root.continuity.localized("범위","Range","范围"),false] ]
	match str(b.kind):
		"barracks":rows.append_array([["attack_bonus",root.continuity.localized("공격","Attack","攻击"),true],["damage_reduction",root.continuity.localized("피해 감소","Damage reduction","减伤"),true]])
		"recovery_nest":rows.append(["heal_fraction",root.continuity.localized("초당 회복","Healing / sec","每秒治疗"),true])
		"watchtower":rows.append_array([["slow_fraction",root.continuity.localized("적 둔화","Enemy slow","敌人减速"),true],["damage_bonus",root.continuity.localized("아군 피해","Ally damage","友军伤害"),true],["range_bonus",root.continuity.localized("사거리","Attack range","射程"),true]])
		"ward_core":rows.append(["global_reduction",root.continuity.localized("전체 피해 감소","Castle reduction","全城减伤"),true]);before_values["local_total"]=1-(1-before_values.global_reduction)*before_values.local_multiplier;after_values["local_total"]=1-(1-after_values.global_reduction)*after_values.local_multiplier;rows.append(["local_total",root.continuity.localized("범위 내 감소","Local reduction","范围内减伤"),true])
	var lines: Array[String]=[]
	for row in rows:
		var old_value: String=Placement.Effects.percent(before_values[row[0]])+"%" if row[2] else "%.1f"%float(before_values[row[0]])
		var new_value: String=Placement.Effects.percent(after_values[row[0]])+"%" if row[2] else "%.1f"%float(after_values[row[0]])
		if row[0] in ["attack_bonus","damage_bonus","range_bonus"]:old_value="+"+old_value;new_value="+"+new_value
		lines.append(str(row[1])+" "+old_value+" → "+new_value)
	return lines

func facility_cost_row(parent: Node, values: Dictionary, affordable: bool) -> void:
	var pixels:=Design.design_pixels("key")
	var step:=104.0
	for value in values.values():step=maxf(step,BODY_FONT.get_string_size(str(value),HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x+38)
	var row:=resource_line(parent,values,Vector2.ZERO,step,affordable)
	row.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	row.custom_minimum_size=Vector2(240,maxf(44,BODY_FONT.get_height(pixels)+6))
	for number in row.find_children("*Number","Label",true,false):
		Design.design_text(number,"key",Design.Tokens.DESIGN_DOWN if affordable and values.keys().any(func(key):return int(placement.resources.get(key,0))<int(values[key])) else Design.Tokens.DESIGN_GOLD)

func facility_confirm_row(parent: Node, icon: String, callback: Callable, text: String) -> Button:
	var button:=Button.new();button.name="FacilityConfirmAction";button.text=text
	button.icon=texture(UI_ART+icon+".png");button.add_theme_constant_override("icon_max_width",32)
	var btn_h := maxf(50.0, ceilf(BODY_FONT.get_height(Design.design_pixels("body")) + 26.0))
	button.custom_minimum_size=Vector2(216,btn_h);button.size_flags_horizontal=Control.SIZE_SHRINK_END
	button.pressed.connect(func():callback.call_deferred());parent.add_child(button);Design.design_button(button,true,"stone")
	return button

func effect_lines(b: Dictionary) -> Array[String]:
	if Placement.Effects.catalog.facilities.has(b.kind): return Placement.Effects.description(placement,b)
	var scope := LanguageSettings.text("map.area_of_effect_s_tile_radius") % str(b.aura) if b.aura>0 else LanguageSettings.text("map.area_of_effect_inside_facility")
	var effect: String = {"barracks":LanguageSettings.text("map.boosts_stationed_allies_attack_and_defense"),"recovery_nest":LanguageSettings.text("map.heals_stationed_and_nearby_allies"),
		"ward_core":LanguageSettings.text("map.reduces_damage_taken_by_all_allies"),"watchtower":LanguageSettings.text("map.slows_enemies_and_boosts_allied_damage_in_range"),
		"bait_treasure":LanguageSettings.text("map.a_strongpoint_that_lures_thieves"),"throne":LanguageSettings.text("map.the_last_line_of_defense_for_the_demon_lord"),
		"entrance":LanguageSettings.text("map.the_castle_gate_where_invaders_enter"),"vault":LanguageSettings.text("map.a_strongpoint_that_protects_your_gold")}.get(b.kind,"")
	if b.kind=="ward_core": scope = LanguageSettings.text("map.area_of_effect_entire_castle")
	return [scope,effect]

func building_screen_rect(b: Dictionary) -> Rect2:
	var r: Rect2i = b.rect
	var points := [Vector2(r.position),Vector2(r.end),Vector2(r.position.x,r.end.y),Vector2(r.end.x,r.position.y)]
	var bounds := Rect2(screen_cell(points[0])/ui_unit,Vector2.ZERO)
	for point in points: bounds = bounds.expand(screen_cell(point)/ui_unit)
	# Full walls rise 100 world pixels above the footprint. Include the interior
	# alpha rectangle as well (chair, steps, entrance arch, props).
	bounds.position.y -= 100*camera_scale/ui_unit; bounds.size.y += 100*camera_scale/ui_unit
	var asset := "interiors/"+str(b.kind)+".png"
	var details: Dictionary = state.assets[asset]
	var anchor := project(Vector2(.25,9)) if b.kind=="entrance" else project(Vector2(r.position.x,r.end.y))
	var pivot := Vector2(details.pivot[0],details.pivot[1])
	var used := _interior_used_rect(asset)
	bounds = bounds.merge(Rect2((world.position+(anchor-pivot+Vector2(used.position))*camera_scale)/ui_unit,Vector2(used.size)*camera_scale/ui_unit))
	return bounds.grow(8)

func facility_screen_rect() -> Rect2:
	# Use the actual facility silhouette, not its surrounding room floor/walls.
	var b := Placement.building(placement,selected_id)
	var r: Rect2i = b.rect
	var asset := "interiors/"+str(b.kind)+".png"
	var details: Dictionary = state.assets[asset]
	var anchor := project(Vector2(.25,9)) if b.kind=="entrance" else project(Vector2(r.position.x,r.end.y))
	var pivot := Vector2(details.pivot[0],details.pivot[1])
	var used := _interior_used_rect(asset)
	return Rect2((world.position+(anchor-pivot+Vector2(used.position))*camera_scale)/ui_unit,Vector2(used.size)*camera_scale/ui_unit)

func context_center() -> Vector2:
	return facility_screen_rect().get_center()

func context_radius() -> float:
	var bounds := facility_screen_rect()
	var exterior := maxf(bounds.size.x,bounds.size.y)/2
	# Eight pixels of breathing room; only the five labels impose a minimum.
	return maxf(exterior+8,100/(2*sin(PI/5)))

func solve_context(center: Vector2, radius: float) -> Dictionary:
	var blocked: Array[Rect2] = []
	for key in ui_rects: blocked.append(local_ui(key).grow(8))
	var building := building_screen_rect(Placement.building(placement,selected_id))
	building.position += center-context_center()
	if not ScreenLayout.free_rect(building,Rect2(Vector2(12,12),size/ui_unit-Vector2(24,24)),blocked): return {}
	return ScreenLayout.radial_group(center,radius,size/ui_unit,blocked,info.get_child_count()>0,float(info.get_meta("content_height",268)),info.size.x)

func fit_context() -> void:
	if is_instance_valid(phase_button):Design.design_button(phase_button,not is_instance_valid(info) or info.get_child_count()==0,"stone")
	if selected_id=="": return
	if context_tween!=null: context_tween.kill(); context_tween = null
	if info.get_child_count()>0:update_context_position();return
	var center := context_center()
	var radius := context_radius()
	if not solve_context(center,radius).is_empty(): update_context_position(); return
	# Move the building and its complete menu together into the nearest usable
	# workspace. Map art is intentionally not an obstacle.
	var chosen := Vector2.ZERO; var best := INF
	for y in range(180,int(size.y/ui_unit)-160,60):
		for x in range(180,int(size.x/ui_unit)-160,60):
			var point := Vector2(x,y)
			var distance := point.distance_squared_to(center)
			if distance>=best: continue
			if not solve_context(point,radius).is_empty(): chosen = point; best = distance
	if best==INF:
		# A very close zoom can exceed the viewport even as a semicircle.
		if camera_scale>.2*ui_unit:
			set_camera(camera_center,camera_scale*.85); fit_context()
		update_context_position()
		return
	var destination := camera_center+(center-chosen)*ui_unit/camera_scale
	context_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	context_tween.tween_method(func(point: Vector2): set_camera(point,camera_scale),camera_center,destination,.28)
	context_tween.finished.connect(update_context_position)
	update_context_position()

func update_context_position() -> void:
	if selected_id=="": return
	if info.get_child_count()>0:
		position_info_panel()
		return
	var center := context_center()
	var radius := context_radius()
	context_layout = solve_context(center,radius)
	context_rects.clear()
	radial.visible = not context_layout.is_empty()
	radial_backdrop.visible = radial.visible
	info.visible = radial.visible and info.get_child_count()>0
	if context_layout.is_empty():return
	context_rects.assign(context_layout.rects)
	for button in radial.get_children():
		var index: int = button.get_meta("action_index")
		button.position = context_rects[index].position+Vector2(8,8)
	# The existing GPT obsidian painting is clipped to one round backing.
	var points := PackedVector2Array(); var uv := PackedVector2Array()
	var disc_radius := radius
	var source_size := radial_backdrop.texture.get_size()
	for i in range(72):
		var direction := Vector2.from_angle(i*TAU/72)
		points.append(direction*disc_radius)
		uv.append((direction+Vector2.ONE)*source_size/2)
	radial_backdrop.position = center; radial_backdrop.polygon = points; radial_backdrop.uv = uv

func position_info_panel() -> void:
	# A tall reading panel is independent of the five-action radial menu. Fitting
	# both as one rigid group can repeatedly zoom/search without a valid slot.
	radial.hide();radial_backdrop.hide();context_rects.clear();context_layout={}
	var left: float=local_ui("hud").end.x+24
	var top: float=maxf(local_ui("minimap").end.y,local_ui("tools").end.y)+12
	var max_w: float=size.x/ui_unit-left-24.0
	var max_h: float=local_ui("build").position.y-top-12.0
	info.position=Vector2(roundf(left+maxf(0.0,(max_w-info.size.x)*0.5)),roundf(top+maxf(0.0,(max_h-info.size.y)*0.45)))
	info.z_index=10;info.show()

func confirm_dismantle() -> void:
	apply_action(Placement.dismantle(placement,selected_id))

func confirm_upgrade() -> void:
	var id := selected_id
	if apply_action(Placement.upgrade(placement,id)): select_building(id); show_info("menu_info")

func apply_action(next: Dictionary) -> bool:
	if not next.get("ok",false): status_text.text = " · ".join(next.get("errors",[])); return false
	preload("res://scripts/achievements/AchievementGameplay.gd").construction(placement,next,"","")
	placement = next; clear_context(); cancel_build(); cancel_decor(); render_map(); update_wallet()
	last_save_error = monster_ui.persist()
	status_text.text = LanguageSettings.text("map.saved") if last_save_error==OK else LanguageSettings.text("map.test_save_failed_114")
	return true

func _input(event: InputEvent) -> void:
	if UISettings.is_mobile_input() and (event is InputEventMouseButton or event is InputEventMouseMotion):
		event = event.xformed_by(get_global_transform_with_canvas().affine_inverse())
	if is_instance_valid(battle_start_notice):
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
			close_battle_start_notice(); get_viewport().set_input_as_handled()
		return
	if battle!=null:
		if root.current_screen!=Constants.SCREEN_COMBAT: return
		# GameRoot normally disables its own map input during Approved combat;
		# forward modal dialogue keys before considering battle shortcuts.
		if root.story_combat_overlay_open or root.continuity.backlog_open or root.pause_menu_open or root.continuity.confirmation_action != "":
			root._input(event)
			return
		if handle_key(event): get_viewport().set_input_as_handled(); return
		# Direct movement also works when the adjacent skill popup covers a road.
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
			if battle_ui.map_input(event): get_viewport().set_input_as_handled()
		return
	if is_instance_valid(monster_ui) and monster_ui.input_event(event): return
	if decor_kind != "":
		if event is InputEventMouseMotion:
			for rect in ui_rects.values():
				if rect.has_point(event.position): return
			update_decor_preview(event.position)
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
				cancel_decor(); get_viewport().set_input_as_handled(); return
			if event.button_index != MOUSE_BUTTON_LEFT: return
			var over_decor_ui := false
			for rect in ui_rects.values():
				if rect.has_point(event.position): over_decor_ui = true
			if over_decor_ui:
				if not event.pressed: pointer_down = false
				return
			if event.pressed:
				pointer_down = true; click_armed = true; press_position = event.position; update_decor_preview(event.position)
			elif not event.pressed:
				if click_armed or (pointer_down and event.position.distance_to(press_position) > 12):
					update_decor_preview(event.position)
					if decor_preview_ok: commit_decor_preview()
					elif click_armed: cancel_decor()
				pointer_down = false; click_armed = false
			get_viewport().set_input_as_handled()
		return
	if build_kind=="": return
	if event is InputEventMouseMotion:
		for rect in ui_rects.values():
			if rect.has_point(event.position): return
		update_preview(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
			cancel_build(); get_viewport().set_input_as_handled(); return
		if event.button_index!=MOUSE_BUTTON_LEFT: return
		var over_ui := false
		for rect in ui_rects.values():
			if rect.has_point(event.position): over_ui = true
		if over_ui:
			if not event.pressed: pointer_down = false; build_drag_ghost.hide()
			return
		if event.pressed:
			pointer_down = true; click_armed = true; press_position = event.position; update_preview(event.position)
		elif not event.pressed:
			if click_armed or (pointer_down and event.position.distance_to(press_position)>12):
				update_preview(event.position)
				if preview.get("ok",false): commit_preview()
				elif click_armed: cancel_build()
			pointer_down = false; click_armed = false; build_drag_ghost.hide()
		get_viewport().set_input_as_handled()

func _gui_input(event: InputEvent) -> void:
	if battle!=null:
		if battle_ui.map_input(event): accept_event()
		else: super._gui_input(event)
		return
	if monster_ui.mode=="place":
		if monster_ui.map_input(event): accept_event()
		else: super._gui_input(event)
		return
	if build_kind!="" or decor_kind!="": return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			var c := cell_at(event.position)
			if build_filter == "decor" and try_remove_decoration_at(c):
				accept_event(); return
			for b in placement.buildings:
				if b.rect.has_point(c): select_building(b.id); accept_event(); return
			clear_context()
		super._gui_input(event)
	elif event is InputEventMouseMotion:
		super._gui_input(event)
	else: super._gui_input(event)

func handle_key(event: InputEvent) -> bool:
	if battle!=null and event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE and (battle_ui.pending_command!="" or battle_ui.pending_power!=""):
		battle_ui.cancel_command(); return true
	if UISettings.is_mobile_input() and event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		if build_kind!="" or decor_kind!="" or monster_ui.drag_id!="" or monster_ui.selected!="" or (battle!=null and (battle_ui.pending_command!="" or battle_ui.pending_power!="")):
			cancel_mobile_action(); return true
	if is_instance_valid(battle_start_notice):
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE: close_battle_start_notice()
		return event is InputEventKey and event.keycode not in [KEY_TAB,KEY_ENTER,KEY_SPACE]
	if battle!=null and (root.current_screen!=Constants.SCREEN_COMBAT or root.story_combat_overlay_open or root.continuity.backlog_open or root.pause_menu_open): return false
	if battle!=null and root.start_flow.guide_key=="command" and event is InputEventKey and event.pressed and event.keycode==KEY_SPACE:
		root.start_flow.ack_commands(); return true
	if battle!=null and event is InputEventKey and event.pressed:
		if not event.echo and not root.combat_paused and is_instance_valid(battle_ui) and battle.demon_powers != null:
			var power_index: int = -1
			if event.keycode >= KEY_1 and event.keycode <= KEY_4:
				power_index = event.keycode - KEY_1
			elif event.keycode >= KEY_KP_1 and event.keycode <= KEY_KP_4:
				power_index = event.keycode - KEY_KP_1
			if power_index >= 0:
				var order: Array = battle.demon_powers.order()
				if power_index < order.size():
					battle_ui.choose_power(str(order[power_index]))
				return true
		if event.keycode==KEY_J: root._activate_update3_duo_link(); return true
		if event.keycode==KEY_K:
			var links: Array = root.update3_active_run.get("equipped_duo_links",[])
			if links.size()>1: root._activate_update3_duo_link(str(links[1]))
			return true
		if event.keycode==KEY_H and not event.echo and not root.combat_paused and is_instance_valid(battle_ui) and is_instance_valid(battle_ui.heart_panel) and battle_ui.heart_panel.visible:
			battle_ui.activate_heart(); return true
		if event.keycode==KEY_SPACE: battle.set_pause_state(not root.combat_paused); return true
	if event is InputEventKey and event.pressed:
		if event.keycode==KEY_ESCAPE and monster_ui.mode=="place": monster_ui.cancel_drag(); monster_ui.close_info(); return true
		if event.keycode==KEY_ESCAPE: cancel_build(); cancel_decor(); clear_context(); return true
	return super.handle_key(event)

func preparation_only() -> bool:
	return bool(root._campaign_day_info(int(placement.day)).get("management_only",false)) or (int(placement.day)==29 and not root._has_defense_wave_for_day(29))

func confirm_preparation_day() -> bool:
	if not preparation_only() or not Grade.enabled() or battle!=null or finish_pending: return false
	sync_campaign_wallet()
	root._confirm_management_only_day()
	return root.current_screen==Constants.SCREEN_RESULT

func sync_campaign_wallet() -> void:
	GameState.gold = int(placement.resources.gold); GameState.mana = int(placement.resources.mana); GameState.food = int(placement.resources.food)
	if food_enabled(): GameState.food_state = placement.food_state.duplicate(true)
	Grade.stash(root,placement,monster_ui.assignments)
	root.deployed_instance_ids.assign(monster_ui.assignments.keys())
	# The approved map owns deployment capacity. Update only its complementary
	# reserve metadata; the legacy roster cap must not trim these placements.
	if root._update4_council_mode_active() or root.selected_contract_ids.size()==2:
		root.reserve_instance_ids.assign(preload("res://scripts/systems/contracts/ContractRosterService.gd").reserve_instance_ids(root._contract_owned_instance_ids(false),root.deployed_instance_ids))

func open_campaign_action(action: String) -> void:
	sync_campaign_wallet()
	if action=="forecast": show_invasion_forecast()
	elif action=="raid": root._open_raid_screen()
	elif action=="traits": root._open_trait_choices()
	elif action=="records": root._open_chronicle()
	elif action=="council":
		var setup: String = root._update4_management_only_setup_screen()
		if setup!="": root._set_screen(setup)
		else: root._build_update4_required_choice_overlay()
	elif action=="declaration": root._show_day29_finale_eve_dialogue()
	else:
		if action=="specialization":
			root.management_scene.monster_ui.active_tab = "skills"
			root.management_scene.monster_ui.list_mode = "owned"
		root._open_monster_screen()

func show_invasion_forecast() -> void:
	if is_instance_valid(battle_start_notice): return
	var model:=Placement.Effects.forecast(root,placement)
	if model.is_empty(): return
	var overlay:=Control.new(); overlay.name="FacilityForecast"
	overlay.z_as_relative = false; overlay.z_index = 3980
	overlay.size=size/ui_unit; overlay.mouse_filter=Control.MOUSE_FILTER_STOP; chrome.add_child(overlay); battle_start_notice=overlay
	var dim:=ColorRect.new(); dim.color=Color(0.02,0.015,0.04,0.65); dim.size=overlay.size; dim.mouse_filter=Control.MOUSE_FILTER_STOP; overlay.add_child(dim)
	var panel:=panel_image(overlay,Rect2((overlay.size-Vector2(860,600))/2,Vector2(860,600)))
	var heading:=label_at(panel,Placement.Effects.text("forecast")+" · DAY %d" % int(model.day),Vector2(24,18),20,true)
	heading.name="FacilityForecastTitle"; heading.add_theme_color_override("font_color",Color("#f2d590"))
	var scroll:=ScrollContainer.new(); scroll.position=Vector2(24,74); scroll.size=Vector2(812,434)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; panel.add_child(scroll)
	var list:=VBoxContainer.new(); list.size_flags_horizontal=Control.SIZE_EXPAND_FILL; list.add_theme_constant_override("separation",14); scroll.add_child(list)
	for group in model.groups:
		var line:=Label.new(); line.name="FacilityForecast_"+str(group.enemy_id)
		line.text=Placement.Effects.text("forecast_row") % [LanguageSettings.ui_text(str(group.display_name)),int(group.count),float(group.first_arrival),float(group.last_arrival),LanguageSettings.ui_text(str(group.target_room_id)),int(group.min_hp),int(group.max_hp),int(group.min_atk),int(group.max_atk)]
		line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; line.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		line.add_theme_font_size_override("font_size",UISettings.scaled_font_size(17)); line.add_theme_font_override("font",BODY_FONT); list.add_child(line)
	var note:=Label.new(); note.text=Placement.Effects.text("forecast_note"); note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size",UISettings.scaled_font_size(15)); note.add_theme_color_override("font_color",Color("#cfc3ae")); list.add_child(note)
	var close:=battle_notice_button(panel,LanguageSettings.text("map.close"),Vector2((860-200)/2,530),close_battle_start_notice,200.0)
	close.name="FacilityForecastClose"; close.grab_focus()

func battle_block_reason(ready: Dictionary) -> String:
	if ready.get("reason_code","")=="specialization":
		return root.continuity.localized("DAY 2~3: 몬스터 1명 특화를 고르면 전투 가능", "DAY 2–3: Choose a specialization for one monster to start battle.", "第2~3天：为1名怪物选择专精后即可战斗。")
	return LanguageSettings.ui_text(str(ready.get("blocked_reason","")))

func update_battle_readiness() -> void:
	if not is_instance_valid(chrome) or preparation_only() or battle!=null: return
	var ready: Dictionary = root._management_start_state(true)
	var reason := battle_block_reason(ready) if not ready.can_start else ""
	var action := chrome.find_child("ApprovedDayAction",true,false)
	if action!=null:
		action.tooltip_text = reason if reason!="" else LanguageSettings.text("map.start_day_d_with_the_current_deployment") % int(placement.day)
	if is_instance_valid(status_text): status_text.text = reason
	update_phase_controls()

func close_battle_start_notice() -> void:
	if is_instance_valid(battle_start_notice):
		battle_start_notice.queue_free()
		battle_start_notice = null

func show_battle_start_notice(ready: Dictionary) -> void:
	if is_instance_valid(battle_start_notice): return
	var reason := battle_block_reason(ready)
	status_text.text = reason
	var overlay := Control.new(); overlay.name = "BattleStartNotice"
	overlay.z_as_relative = false; overlay.z_index = 3980
	overlay.size = size/ui_unit; overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	chrome.add_child(overlay); battle_start_notice = overlay
	var dim := ColorRect.new(); dim.color = Color(0.02,0.015,0.04,0.65); dim.size = overlay.size
	dim.mouse_filter = Control.MOUSE_FILTER_STOP; overlay.add_child(dim)
	var action: String = str(ready.get("required_action_id",""))
	var caption := ""
	match action:
		"specialization": caption = root.continuity.localized("특화 선택하러 가기", "Choose specialization", "前往选择专精")
		"monsters": caption = root.continuity.localized("몬스터 성장하러 가기", "Open monster growth", "前往怪物成长")
		"raid_choice": caption = root.continuity.localized("원정 선택하러 가기", "Choose expedition", "前往选择远征")
		"council_choice": caption = root.continuity.localized("의회 결정하러 가기", "Open council decision", "前往议会决策")
	var close_caption: String = root.continuity.localized("닫기", "Close", "关闭")
	var btn_font_px: int = UISettings.scaled_font_size(17)
	var close_w: float = maxf(160.0, ceilf(TITLE_FONT.get_string_size(close_caption, HORIZONTAL_ALIGNMENT_LEFT, -1, btn_font_px).x) + 40.0)
	var go_w: float = maxf(260.0, ceilf(TITLE_FONT.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, btn_font_px).x) + 48.0) if caption != "" else 0.0
	var box_w: float = maxf(560.0, (close_w + 20.0 + go_w + 104.0) if caption != "" else (close_w + 120.0))
	var box_size := Vector2(box_w, 246.0)
	var panel := Panel.new(); panel.position = (overlay.size-box_size)/2; panel.size = box_size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel",_glass_style(Color(0.08,0.065,0.12,0.96),Color("#c8a86b"),14,2))
	overlay.add_child(panel)
	var accent := ColorRect.new(); accent.color = Color("#d8b672"); accent.position = Vector2(16,0); accent.size = Vector2(box_size.x-32,2)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE; panel.add_child(accent)
	var title := label_at(panel,root.continuity.localized("전투 준비 확인", "Before battle", "战斗准备确认"),Vector2(28,22),20,true)
	title.size = Vector2(box_size.x-56,34); title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color",Color("#f2d590"))
	var words := label_at(panel,reason,Vector2(36,66),17)
	words.name = "BattleStartBlockedReason"; words.size = Vector2(box_size.x-72,84)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.add_theme_color_override("font_color",Color("#f4eadc"))
	if caption == "":
		var close := battle_notice_button(panel,close_caption,Vector2((box_size.x-close_w)*0.5,168),close_battle_start_notice,close_w,true)
		close.name = "BattleStartNoticeClose"
		close.grab_focus()
	else:
		var start_x := (box_size.x - (close_w + 20.0 + go_w)) * 0.5
		var close := battle_notice_button(panel,close_caption,Vector2(start_x,168),close_battle_start_notice,close_w,false)
		close.name = "BattleStartNoticeClose"
		var go := battle_notice_button(panel,caption,Vector2(start_x + close_w + 20.0,168),func():
			close_battle_start_notice()
			open_campaign_action({"raid_choice":"raid","council_choice":"council"}.get(action,action)),go_w,true)
		go.name = "BattleStartNoticeGo"
		if int(placement.day) in [2,3]: preload("res://scripts/ui/TutorialButtonGlow.gd").attach(go)
		close.focus_next = close.get_path_to(go); close.focus_previous = close.get_path_to(go)
		go.focus_next = go.get_path_to(close); go.focus_previous = go.get_path_to(close)
		close.grab_focus()

func battle_notice_button(parent: Control, caption: String, point: Vector2, callback: Callable, width: float = 200.0, primary: bool = false) -> Button:
	var button := Button.new(); parent.add_child(button)
	button.position = point; button.size = Vector2(width,48); button.text = caption
	button.add_theme_font_override("font",TITLE_FONT); button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(17))
	button.add_theme_color_override("font_color",Color("#ffe6ab") if primary else Color("#efe5d5"))
	button.add_theme_stylebox_override("normal",_glass_style(Color("#2a221b") if primary else Color(0.14,0.12,0.19,0.95),Color("#caa867") if primary else Color("#7d6846"),8,2 if primary else 1))
	button.add_theme_stylebox_override("hover",_glass_style(Color("#3b3024") if primary else Color(0.20,0.17,0.27,0.98),Color("#f0d394"),8,2))
	button.add_theme_stylebox_override("pressed",_glass_style(Color("#211a14"),Color("#f0d394"),8,2))
	button.add_theme_stylebox_override("focus",_glass_style(Color("#3b3024") if primary else Color(0.20,0.17,0.27,0.98),Color("#f0d394"),8,2))
	button.pressed.connect(callback)
	return button


func start_battle() -> bool:
	if is_instance_valid(battle_start_notice): return false
	if battle!=null: return false
	if root.campaign_postgame_active:
		root._show_campaign_ending(); return false
	if not root._has_defense_wave_for_day(int(placement.day)):
		status_text.text = LanguageSettings.text("map.a_quiet_day_confirm_your_preparations_to_advance"); return false
	if monster_ui.assignments.is_empty():
		show_battle_start_notice({"blocked_reason":LanguageSettings.text("map.deploy_defenders_from_the_deployment_tab")}); return false
	sync_campaign_wallet()
	if root._update4_outpost_battle_day():
		root._request_combat_start(); return false
	var ready: Dictionary = root._management_start_state(true)
	if not ready.can_start:
		show_battle_start_notice(ready)
		return false
	var species: Array = []
	for id in monster_ui.assignments: species.append(monster_ui.members[id].species_id)
	Grade.stash(root,placement,monster_ui.assignments)
	if bool(ProjectSettings.get_setting("debug/start_flow14",false)) and not root._retry_skip_presentation() and root.start_flow.before_battle(self): return false
	if not monster_ui.unlock_all and not root._retry_skip_presentation() and root.v130r_story.first_battle(root,species): return false
	if not root._begin_update4_council_combat(): return false
	root._ensure_story_battle_scope()
	root._apply_campaign_combat_entry(GameState.day)
	monster_ui.set_mode("battle"); monster_ui.unit_layer.hide()
	clear_management_harmony()
	if bool(ProjectSettings.get_setting("debug/start_flow14",false)) and int(placement.day)<=3:
		root._onboarding_set_stage(root._onboarding_battle_stage_for_day(int(placement.day)))
	battle = load("res://scripts/game/ApprovedBattleController.gd").new()
	battle.begin(self)
	show_battle_controls()
	return true

func show_battle_controls() -> void:
	if is_instance_valid(campaign_actions):campaign_actions.hide();ui_rects.erase("campaign_actions")
	for child in chrome.get_children():
		if str(child.name).begins_with("ApprovedCampaign_"): child.hide()
	battle_ui = load("res://scripts/ui/ApprovedBattleUI.gd").new(); add_child(battle_ui); battle_ui.setup(self,battle)

func _physics_process(delta: float) -> void:
	if battle!=null and not finish_pending: battle.physics_process(delta)

func show_battle_result(win: bool, reason: String) -> void:
	var controller = battle
	if Grade.enabled(): Grade.stash(root,placement,monster_ui.assignments)
	controller.settle_result(win,reason)
	placement.resources.mana = GameState.mana
	placement.resources.gold = GameState.gold
	if Grade.enabled():
		var synced := Grade.load_session(root)
		synced.layout.resources.mana = GameState.mana
		synced.layout.resources.gold = GameState.gold
		if food_enabled():
			synced.layout.food_state = GameState.food_state.duplicate(true)
			synced.layout.resources.food = GameState.food
		Grade.stash(root,synced.layout,synced.defenders)
		if food_enabled():
			Monsters.save_copy(synced.layout,synced.defenders,Grade.save_path())
	preload("res://scripts/ui/ApprovedBattleUI.gd").prepare_result_controls(root.ui_layer)
	if food_enabled(): preload("res://scripts/ui/ApprovedBattleUI.gd").food_result_panel(root)
	if win: root.v130r_story.show_victory(root)

func project(cell: Vector2) -> Vector2:
	return Layout.project(cell,Placement.dimensions(placement).x)

func save_path() -> String:
	return Grade.save_path() if Grade.enabled() else Monsters.SAVE_PATH

func set_preview_day(day: int) -> Dictionary:
	if battle!=null: return {"ok":false,"errors":["battle active"]}
	var result := Grade.advance(root,placement,monster_ui.assignments,day)
	if not result.ok: return result
	clear_context(); cancel_build(); cancel_decor()
	placement = result.layout; monster_ui.assignments = result.defenders
	state = Layout.read(str(placement.grade))
	monster_ui.food_income = GameState.effective_food_income(day) if food_enabled() else 15 if placement.grade=="F" else 23
	GameState.day = day
	render_map(); update_wallet(); monster_ui.update_food(); show_default()
	var title := chrome.find_child("GradeDayLabel",true,false) as Label
	if title!=null: title.text = LanguageSettings.text("map.day_d_grade_s") % [placement.day,placement.grade]
	if Grade.enabled(): Grade.stash(root,placement,monster_ui.assignments)
	return result

func food_enabled() -> bool:
	return bool(ProjectSettings.get_setting("debug/approved_map_step6",false))

func request_join(id: String) -> void:
	if not food_enabled(): return
	var recruits = load("res://scripts/map_builder/ApprovedRecruitment.gd")
	var eligible: Array = recruits.eligible(root,monster_ui.members,int(placement.day))
	if id in eligible:
		Grade.stash(root,placement,monster_ui.assignments)
		recruits.begin(root,[id]); return
	var species: String = monster_ui.members[id].species_id
	if DataRegistry.update2_contracts.has(species):
		Grade.stash(root,placement,monster_ui.assignments)
		root._set_screen(Constants.SCREEN_CONTRACT_BOARD)
		preload("res://scripts/ui/ApprovedBattleUI.gd").prepare_result_controls(root.ui_layer)
	else:
		status_text.text = LanguageSettings.text("map.recruitment_requirement")+recruits.condition(species)

func check_recruits() -> void:
	if root._retry_skip_presentation(): return
	if root.current_screen!="management" or root.story_director.is_active() or not root.onboarding_dialogue_queue.is_empty(): return
	if bool(ProjectSettings.get_setting("debug/start_flow14",false)) and root.start_flow.fresh and not root.start_flow.intro_complete: return
	if not is_instance_valid(monster_ui) or monster_ui.unlock_all or battle!=null: return
	var recruits = load("res://scripts/map_builder/ApprovedRecruitment.gd")
	var pending: Array = []
	for id in recruits.eligible(root,monster_ui.members,int(placement.day)):
		if monster_ui.members[id].species_id not in recruits.CORE and id not in monster_ui.joined: pending.append(id)
	if pending.is_empty():
		root.v130r_story.management(root)
		return
	Grade.stash(root,placement,monster_ui.assignments)
	recruits.begin(root,pending)

func _exit_tree() -> void:
	if battle != null:
		if battle.telegraphs != null: battle.telegraphs.clear()
		if battle.demon_powers != null: battle.demon_powers.clear()
		battle = null
