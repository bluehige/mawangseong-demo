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

func _ready() -> void:
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	mouse_filter = Control.MOUSE_FILTER_PASS
	set_process_input(not UISettings.is_mobile_input())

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
