extends Node
## Installed only for Android/mobile_touch_ui. Desktop event handling is untouched.
const HOLD_SECONDS := 0.45
const SLOP := 12.0
const Standard = preload("res://scripts/ui/UIStandard.gd")
var game: Node
var fingers := {}
var primary := -1
var origin := Vector2.ZERO
var last := Vector2.ZERO
var age := 0.0
var moved := false
var multi := false
var held := false
var mouse_down := false
var target: Control
var tooltip: PanelContainer
var safe_rect := Rect2()
var layout_clock := 0.0
var scrolling := false
var scroll: ScrollContainer
var dialogue_press: Control
var dialogue_background := false

func dialogue_surface() -> Control:
	if game.pause_menu_open or (game.current_screen!="dialogue" and not game.story_combat_overlay_open): return null
	for id in ["DialogueBacklogOverlay","PauseMenuOverlay","CampaignLeaveConfirmation","UpdateNotesOverlay","FoodSettlementDrawer"]:
		var overlay := game.ui_layer.find_child(id,true,false) as Control
		if is_instance_valid(overlay) and overlay.is_visible_in_tree(): return null
	var surface: Control = game.story_presenter.frame_parent
	return surface if is_instance_valid(surface) and surface.is_visible_in_tree() else null

func dialogue_action(control: Control) -> bool:
	var node: Node = control
	while is_instance_valid(node):
		if node is BaseButton or node is Slider or node is ScrollBar or node is ScrollContainer or node is LineEdit: return true
		node = node.get_parent()
	return false

func setup(owner_game: Node) -> void:
	game = owner_game
	name = "MobileTouchUI"
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.emulate_mouse_from_touch = false
	Input.emulate_touch_from_mouse = false
	ProjectSettings.set_setting("gui/timers/tooltip_delay_sec",60.0)
	get_tree().root.focus_exited.connect(cancel_gesture)

func map_view() -> Control:
	if not is_instance_valid(game.ui_layer): return null
	return game.ui_layer.find_child("ApprovedMapManagement",true,false) as Control

func content_safe_rect() -> Rect2:
	var viewport := get_viewport().get_visible_rect()
	if OS.get_name() != "Android": return viewport
	var physical := Rect2(DisplayServer.get_display_safe_area())
	if not physical.has_area(): return viewport
	# This includes both letterboxing and the window's screen position.
	return (get_viewport().get_screen_transform().affine_inverse()*physical).intersection(viewport)

func minimum_target() -> float:
	var stretch := get_viewport().get_stretch_transform().get_scale().y
	# dp follows Android density, not the height of tablet letterbox bars.
	if OS.get_name()=="Android": return 48.0*DisplayServer.screen_get_dpi()/160.0/maxf(stretch,0.01)
	return 128.0

func control_rect(control: Control) -> Rect2:
	return control.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,control.size)

func hit_rect(control: Control) -> Rect2:
	var rect := control_rect(control)
	var extra := (Vector2.ONE*minimum_target()-rect.size).max(Vector2.ZERO)/2
	var expanded := Rect2(rect.position-extra,rect.size+extra*2)
	expanded.position = expanded.position.clamp(safe_rect.position,safe_rect.end-expanded.size)
	return expanded.intersection(safe_rect)

func eligible(control: Control) -> bool:
	return control is BaseButton or control is Slider or control is ScrollBar or control is ScrollContainer or control is LineEdit or control is TextEdit or control is TabBar or (control.mouse_filter==Control.MOUSE_FILTER_STOP and not control.get_signal_connection_list("gui_input").is_empty())

func pick(point: Vector2, descriptions: bool = false) -> Control:
	var result: Control
	var nearest := INF
	# Reverse tree order preserves modal/overlay priority. Clipped children stay clipped.
	var controls: Array[Node] = game.ui_layer.find_children("*","Control",true,false)
	var modal: Node = game.ui_layer.find_child("TouchOptionPopupOverlay",true,false)
	if modal!=null and not (modal is Control and modal.is_visible_in_tree()): modal = null
	if modal==null and game.pause_menu_open:
		modal = game.ui_layer.find_child("PauseMenuOverlay",true,false)
	if modal==null:
		var receipt: Control = game.ui_layer.find_child("FoodSettlementDrawer",true,false)
		if receipt!=null and receipt.is_visible_in_tree(): modal = receipt
	controls.reverse()
	for value in controls:
		var c := value as Control
		if is_instance_valid(modal) and c!=modal and not modal.is_ancestor_of(c): continue
		if not c.is_visible_in_tree() or c.modulate.a<=0 or c==tooltip or (is_instance_valid(tooltip) and tooltip.is_ancestor_of(c)): continue
		if not eligible(c) and not (descriptions and not c.tooltip_text.is_empty()): continue
		var rect := control_rect(c)
		if not rect.has_area() or not hit_rect(c).has_point(point): continue
		var parent := c.get_parent()
		var clipped := false
		while parent!=null:
			if parent is Control and parent.clip_contents and not control_rect(parent).has_point(point): clipped = true; break
			parent = parent.get_parent()
		if clipped: continue
		var distance := point.distance_squared_to(point.clamp(rect.position,rect.end))
		if distance<nearest:
			nearest = distance; result = c
			if distance==0: break
	return result

func _process(delta: float) -> void:
	layout_clock -= delta
	if layout_clock<=0:
		layout_clock = 0.1
		apply_safe_area()
	if primary<0 or moved or multi or held or scrolling: return
	age += delta
	if age>=HOLD_SECONDS:
		var description := target if is_instance_valid(target) and not target.tooltip_text.is_empty() else pick(origin,true)
		if is_instance_valid(description) and not description.tooltip_text.is_empty():
			held = true
			show_description(description.tooltip_text)

func apply_safe_area() -> void:
	safe_rect = content_safe_rect()
	var viewport := get_viewport().get_visible_rect()
	var factor := minf(safe_rect.size.x/viewport.size.x,safe_rect.size.y/viewport.size.y)
	var offset := safe_rect.get_center()-viewport.size*factor/2
	for child in game.ui_layer.get_children():
		if not child is Control or child==tooltip: continue
		var previous: Array = child.get_meta("mobile_safe_transform",[1.0,Vector2.ZERO])
		if not is_equal_approx(previous[0],factor) or not previous[1].is_equal_approx(offset):
			# Retain any animation/layout movement since the previous safe-area update.
			child.position = (child.position-previous[1])/previous[0]*factor+offset
			child.scale *= factor/previous[0]
		child.set_meta("mobile_safe_transform",[factor,offset])

func show_description(text: String) -> void:
	close_description()
	tooltip = PanelContainer.new(); tooltip.name = "MobileHoldDescription"
	tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip.z_index = 4096
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#100c19fa")
	style.border_color = Color("#e8bd76")
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	style.shadow_color = Color("#05030999")
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 4)
	tooltip.add_theme_stylebox_override("panel",style)
	var label := Standard.tooltip_label(text)
	label.configure(label.text,label.get_theme_font("normal_font"),label.get_theme_font_size("normal_font_size"),minf(580.0,safe_rect.size.x-96.0))
	tooltip.add_child(label); game.ui_layer.add_child(tooltip)
	tooltip.reset_size()
	tooltip.position = (origin+Vector2(36,-tooltip.size.y-36)).clamp(safe_rect.position+Vector2(12,12),safe_rect.end-tooltip.size-Vector2(12,12))

func close_description() -> void:
	if is_instance_valid(tooltip): tooltip.free()
	tooltip = null

func mouse_button(point: Vector2, down: bool, button: int = MOUSE_BUTTON_LEFT) -> void:
	var event := InputEventMouseButton.new()
	event.position = point; event.global_position = point
	event.button_index = button; event.pressed = down
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down and button==MOUSE_BUTTON_LEFT else 0
	# Native Window hover picking expects client pixels, including letterboxing.
	Input.parse_input_event(event.xformed_by(get_viewport().get_screen_transform()))
	mouse_down = down and button==MOUSE_BUTTON_LEFT

func mouse_motion(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = point; event.global_position = point; event.relative = point-last
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if mouse_down else 0
	Input.parse_input_event(event.xformed_by(get_viewport().get_screen_transform()))
	last = point

func target_point() -> Vector2:
	if not is_instance_valid(target): return origin
	var rect := control_rect(target)
	return origin if rect.has_point(origin) else rect.get_center()

func cancel_drag() -> void:
	if mouse_down:
		# Right click cancels existing previews without committing a left release.
		mouse_button(last,true,MOUSE_BUTTON_RIGHT)
		mouse_button(last,false,MOUSE_BUTTON_LEFT)
		mouse_button(last,false,MOUSE_BUTTON_RIGHT)
	var view := map_view()
	if is_instance_valid(view):
		view.dragging = false
		view.monster_ui.cancel_drag()

func cancel_gesture() -> void:
	cancel_drag(); close_description(); fingers.clear(); primary = -1; multi = false; held = false; target = null
	dialogue_press = null; dialogue_background = false

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		# Native mouse emulation must never duplicate a synthesized tap.
		if event.device==InputEvent.DEVICE_ID_EMULATION: get_viewport().set_input_as_handled()
		return
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag): return
	get_viewport().set_input_as_handled()
	if event is InputEventScreenTouch:
		if event.pressed:
			fingers[event.index] = event.position
			if fingers.size()==1:
				primary = event.index; origin = event.position; last = origin
				age = 0; moved = false; multi = false; held = false; target = pick(origin)
				dialogue_press = dialogue_surface()
				dialogue_background = is_instance_valid(dialogue_press) and not dialogue_action(target)
				scrolling = false; scroll = null
				var parent: Node = target
				while is_instance_valid(parent):
					if parent is ScrollContainer: scroll = parent; break
					parent = parent.get_parent()
			else:
				multi = true; close_description(); cancel_drag()
		else:
			if event.index==primary and dialogue_background:
				if not multi and not held and not moved and not event.canceled and age<HOLD_SECONDS and event.position.distance_to(origin)<=SLOP and dialogue_surface()==dialogue_press:
					game.story_presenter.mobile_advance()
			elif event.index==primary and not multi and not held and not scrolling and not event.canceled and (not is_instance_valid(dialogue_press) or (age<HOLD_SECONDS and not moved)):
				var point: Vector2 = event.position if moved else target_point()
				if not moved: mouse_motion(point); mouse_button(point,true)
				mouse_motion(point)
				mouse_button(point,false)
			elif event.canceled: cancel_drag()
			if scrolling and is_instance_valid(scroll) and scroll.has_method("finish_swipe"): scroll.finish_swipe()
			fingers.erase(event.index); close_description()
			if fingers.is_empty(): primary = -1; multi = false; target = null; dialogue_press = null; dialogue_background = false
		return
	if not fingers.has(event.index): return
	var old_center := Vector2.ZERO
	var old_distance := 0.0
	if fingers.size()==2:
		var points := fingers.values(); old_center = (points[0]+points[1])/2; old_distance = points[0].distance_to(points[1])
	fingers[event.index] = event.position
	if multi:
		if fingers.size()==2 and old_distance>4:
			var points := fingers.values()
			transform_map(old_center,(points[0]+points[1])/2,clampf(points[0].distance_to(points[1])/old_distance,0.5,2.0))
		return
	if held or event.index!=primary: return
	if is_instance_valid(dialogue_press):
		if event.position.distance_to(origin)>SLOP: moved = true
		return
	if is_instance_valid(scroll) and not moved:
		var offset: Vector2 = event.position-origin
		var horizontal := scroll.horizontal_scroll_mode!=ScrollContainer.SCROLL_MODE_DISABLED and absf(offset.x)>absf(offset.y)*1.3
		var vertical := scroll.vertical_scroll_mode!=ScrollContainer.SCROLL_MODE_DISABLED and absf(offset.y)>absf(offset.x)*1.3
		if scrolling or (offset.length()>SLOP and (horizontal or vertical)):
			scrolling = true
			if horizontal:
				var distance: float = (event.position.x-last.x)/maxf(scroll.get_global_transform_with_canvas().get_scale().x,0.01)
				if scroll.has_method("swipe_by"): scroll.swipe_by(distance)
				else: scroll.scroll_horizontal -= roundi(distance)
			if vertical: scroll.scroll_vertical -= roundi(event.position.y-last.y)
			last = event.position
			return
	if not moved and event.position.distance_to(origin)>SLOP:
		moved = true; mouse_motion(target_point()); mouse_button(target_point(),true)
	if moved: mouse_motion(event.position)

func transform_map(before: Vector2, after: Vector2, factor: float) -> void:
	if game.pause_menu_open or game.story_combat_overlay_open: return
	var view := map_view()
	if is_instance_valid(view):
		var inverse := view.get_global_transform_with_canvas().affine_inverse()
		var a: Vector2 = inverse*before; var b: Vector2 = inverse*after
		view.zoom_at(a,factor)
		view.set_camera(view.camera_center-(b-a)/view.camera_scale,view.camera_scale)
	elif game.current_screen=="combat":
		game.spectator_camera.touch_transform(before,after,factor)
