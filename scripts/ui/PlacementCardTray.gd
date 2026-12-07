extends ScrollContainer
## A horizontal swipe scrolls; an upward drag retains the card placement gesture.
var pitch := 212.0
var velocity := 0.0
var settling := false
var tracking := false
var swiping := false
var origin := Vector2.ZERO
var previous := Vector2.ZERO
var stamp := 0
var hints: Control
var previous_page: Button
var next_page: Button

func make_hint(direction: int) -> Button:
	var button := Button.new(); button.text = "‹" if direction<0 else "›"
	button.name = "PreviousCards" if direction<0 else "NextCards"
	button.add_theme_font_override("font",preload("res://scripts/ui/UIFont.gd").font_for_role("button"))
	button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(42))
	button.add_theme_color_override("font_color",Color("e0c28b"))
	var style := StyleBoxFlat.new(); style.bg_color = Color("20201f"); style.border_color = Color("a88a58")
	style.set_border_width_all(2); style.set_corner_radius_all(8)
	for state in ["normal","hover","pressed","focus"]: button.add_theme_stylebox_override(state,style)
	button.pressed.connect(func():
		velocity = 0; scroll_horizontal += roundi(direction*pitch); settling = true)
	hints.add_child(button); return button

func _ready() -> void:
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	mouse_filter = Control.MOUSE_FILTER_PASS
	set_process_input(not UISettings.is_mobile_input())
	# Sibling overlay remains stationary while the content scrolls. Keep it
	# outside ScrollContainer, whose direct children all participate in layout.
	hints = Control.new(); hints.name = "CardScrollHints"; hints.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_parent().add_child.call_deferred(hints)
	previous_page = make_hint(-1); next_page = make_hint(1)
	hints.draw.connect(draw_edge_fades)

func draw_edge_fades() -> void:
	for direction in [-1,1]:
		if not (previous_page.visible if direction<0 else next_page.visible): continue
		for x in 36:
			var alpha := .8*(1.0-x/36.0)
			hints.draw_rect(Rect2(x if direction<0 else size.x-x-1,0,1,size.y),Color(.09,.1,.11,alpha))

func refresh_hints() -> void:
	if not is_instance_valid(hints) or not hints.is_inside_tree(): return
	hints.position = position; hints.size = size; hints.visible = is_visible_in_tree()
	var limit := maxf(0,get_h_scroll_bar().max_value-get_h_scroll_bar().page)
	previous_page.visible = scroll_horizontal>1
	next_page.visible = scroll_horizontal<limit-1
	var width := 52.0*minf(1.2,pitch/212.0)
	previous_page.position = Vector2(0,(size.y-80)/2); previous_page.size = Vector2(width,80)
	next_page.position = Vector2(size.x-width,(size.y-80)/2); next_page.size = Vector2(width,80)
	hints.queue_redraw()

func _exit_tree() -> void:
	if is_instance_valid(hints): hints.queue_free()

func swipe_by(distance: float) -> void:
	var now := Time.get_ticks_msec()
	velocity = -distance / maxf((now-stamp)/1000.0,0.016)
	stamp = now
	scroll_horizontal -= roundi(distance)
	settling = false

func finish_swipe() -> void:
	settling = true

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree(): return
	var inverse := get_global_transform_with_canvas().affine_inverse()
	if event is InputEventMouseButton:
		var point: Vector2 = inverse*event.position
		if event.pressed and Rect2(Vector2.ZERO,size).has_point(point):
			if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_RIGHT,MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_LEFT]:
				velocity = 0; scroll_horizontal += roundi(pitch*(1 if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_RIGHT] else -1)); settling = true
				get_viewport().set_input_as_handled()
			elif event.button_index==MOUSE_BUTTON_LEFT:
				tracking = true; swiping = false; origin = point; previous = point; velocity = 0; settling = false; stamp = Time.get_ticks_msec()
		elif event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
			tracking = false
			if swiping:
				swiping = false; finish_swipe(); get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and tracking:
		var point: Vector2 = inverse*event.position
		var offset := point-origin
		if not swiping and offset.length()>12:
			if absf(offset.x)>absf(offset.y)*1.3:
				swiping = true
				var view := get_parent()
				while view!=null and not view.has_method("cancel_build"): view = view.get_parent()
				if view!=null: view.cancel_build(); view.monster_ui.cancel_drag()
			else: tracking = false
		if swiping:
			swipe_by(point.x-previous.x); get_viewport().set_input_as_handled()
		previous = point

func _process(delta: float) -> void:
	refresh_hints()
	if not is_visible_in_tree() or not settling: return
	if absf(velocity)>25:
		var before := scroll_horizontal
		scroll_horizontal += roundi(velocity*delta)
		velocity = move_toward(velocity,0,2200*delta)
		if before==scroll_horizontal: velocity = 0
	else:
		var limit := maxf(0,get_h_scroll_bar().max_value-get_h_scroll_bar().page)
		var target := minf(roundf(scroll_horizontal/pitch)*pitch,limit)
		scroll_horizontal = roundi(lerpf(scroll_horizontal,target,minf(1,delta*18)))
		if absf(scroll_horizontal-target)<2: scroll_horizontal = roundi(target); settling = false
