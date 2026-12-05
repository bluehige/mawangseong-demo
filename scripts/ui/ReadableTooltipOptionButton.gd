extends OptionButton

const UIFontScript = preload("res://scripts/ui/UIFont.gd")
const TouchOverlayScript = preload("res://scripts/ui/TouchOptionPopupOverlay.gd")

var _touch_overlay: Control


func _ready() -> void:
	if UISettings.is_touch_ui():
		var popup := get_popup()
		if not popup.about_to_popup.is_connected(_on_touch_about_to_popup):
			popup.about_to_popup.connect(_on_touch_about_to_popup)
		if not popup.visibility_changed.is_connected(_on_touch_popup_visibility_changed):
			popup.visibility_changed.connect(_on_touch_popup_visibility_changed)
		if not pressed.is_connected(_on_touch_pressed):
			pressed.connect(_on_touch_pressed)
		if not tree_exiting.is_connected(_close_touch_popup):
			tree_exiting.connect(_close_touch_popup)


func _make_custom_tooltip(for_text: String) -> Object:
	return preload("res://scripts/ui/UIStandard.gd").tooltip_label(for_text)


func _on_touch_about_to_popup() -> void:
	_suppress_native_popup()
	if not is_instance_valid(_touch_overlay):
		_open_touch_popup()


func _on_touch_popup_visibility_changed() -> void:
	_suppress_native_popup()


func _suppress_native_popup() -> void:
	var popup := get_popup()
	if popup != null and popup.visible:
		popup.hide()
		popup.call_deferred("hide")


func _on_touch_pressed() -> void:
	_suppress_native_popup()
	if not is_instance_valid(_touch_overlay):
		_open_touch_popup()


func _owning_canvas_layer() -> CanvasLayer:
	var node: Node = get_parent()
	while is_instance_valid(node):
		if node is CanvasLayer:
			return node as CanvasLayer
		node = node.get_parent()
	return null


func _open_touch_popup() -> void:
	if disabled or item_count <= 0 or not is_inside_tree():
		return
	var host: Node = _owning_canvas_layer()
	if host == null:
		host = get_tree().current_scene
	if host == null:
		return
	var stale: Node = host.find_child("TouchOptionPopupOverlay", true, false)
	if is_instance_valid(stale):
		if stale.has_method("dismiss"):
			stale.dismiss()
		else:
			if stale.get_parent() != null:
				stale.get_parent().remove_child(stale)
			stale.queue_free()

	var overlay: Control = TouchOverlayScript.new()
	overlay.owner_button = self
	_touch_overlay = overlay

	var backdrop := ColorRect.new()
	backdrop.name = "TouchOptionBackdrop"
	backdrop.position = Vector2(-400, -400)
	backdrop.size = Vector2(2720, 1880)
	backdrop.color = Color(0.02, 0.01, 0.04, 0.56)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			backdrop.accept_event()
			overlay.dismiss())
	overlay.add_child(backdrop)
	overlay.backdrop = backdrop

	var card := PanelContainer.new()
	card.name = "TouchOptionCard"
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("#140d1ef5")
	card_style.border_color = Color("#d8a83f")
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(14)
	card_style.content_margin_left = 14
	card_style.content_margin_right = 14
	card_style.content_margin_top = 14
	card_style.content_margin_bottom = 14
	card_style.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	card_style.shadow_size = 14
	card_style.shadow_offset = Vector2(0, 6)
	card.add_theme_stylebox_override("panel", card_style)
	overlay.add_child(card)
	overlay.card = card

	var row_width := clampf(maxf(400.0, size.x), 360.0, 720.0)
	var row_height := 72.0
	var separation := 8.0
	var list_height := float(item_count) * row_height + float(maxi(0, item_count - 1)) * separation
	var max_list_height := 520.0

	var scroll := ScrollContainer.new()
	scroll.name = "TouchOptionScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if list_height > max_list_height else ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(row_width, minf(list_height, max_list_height))
	card.add_child(scroll)

	var list := VBoxContainer.new()
	list.name = "TouchOptionList"
	list.add_theme_constant_override("separation", int(separation))
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)

	var font: Font = UIFontScript.font_for_role(UIFontScript.ROLE_BUTTON)
	var font_px: int = UISettings.scaled_font_size(24)
	var popup := get_popup()

	for i in range(item_count):
		var item_disabled: bool = is_item_disabled(i)
		var is_current: bool = i == selected
		var btn := Button.new()
		btn.name = "TouchOptionItem_" + str(i)
		btn.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		btn.custom_minimum_size = Vector2(row_width, row_height)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.disabled = item_disabled
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.text = ("●  " if is_current else "    ") + get_item_text(i)
		btn.add_theme_font_override("font", font)
		btn.add_theme_font_size_override("font_size", font_px)
		btn.add_theme_color_override("font_color", Color("#ffe38a") if is_current else Color("#eee5f4"))
		btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
		btn.add_theme_color_override("font_pressed_color", Color("#fff2c9"))
		btn.add_theme_color_override("font_disabled_color", Color("#766a82"))
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			var st := StyleBoxFlat.new()
			st.set_corner_radius_all(10)
			st.content_margin_left = 18
			st.content_margin_right = 18
			st.content_margin_top = 10
			st.content_margin_bottom = 10
			if state == "disabled":
				st.bg_color = Color("#120e18aa")
				st.border_color = Color("#3a3046")
				st.set_border_width_all(1)
			elif state == "pressed":
				st.bg_color = Color("#4a2d24f5")
				st.border_color = Color("#fff2c9")
				st.set_border_width_all(3)
			elif is_current or state == "hover" or state == "focus":
				st.bg_color = Color("#2b1e39f5") if is_current else Color("#241a32f5")
				st.border_color = Color("#ffe38a") if is_current else Color("#b68ce2")
				st.set_border_width_all(2)
			else:
				st.bg_color = Color("#1b1326f0")
				st.border_color = Color("#544368")
				st.set_border_width_all(1)
			btn.add_theme_stylebox_override(state, st)
		var item_index: int = i
		var item_id: int = popup.get_item_id(i)
		btn.pressed.connect(func() -> void:
			overlay.dismiss()
			if is_instance_valid(self):
				select(item_index)
				item_selected.emit(item_index)
				get_popup().id_pressed.emit(item_id))
		list.add_child(btn)

	host.add_child(overlay)
	var touch_ui: Node = get_tree().root.find_child("MobileTouchUI", true, false)
	if touch_ui != null and touch_ui.has_method("apply_safe_area"):
		touch_ui.apply_safe_area()

	card.reset_size()
	var card_size: Vector2 = card.get_combined_minimum_size()
	card.size = card_size

	var canvas_btn_rect: Rect2 = get_global_transform_with_canvas() * Rect2(Vector2.ZERO, size)
	var local_btn_rect: Rect2 = overlay.get_global_transform_with_canvas().affine_inverse() * canvas_btn_rect
	var below_y: float = local_btn_rect.end.y + 8.0
	var above_y: float = local_btn_rect.position.y - card_size.y - 8.0
	var target_y: float = below_y if (below_y + card_size.y <= 1044.0 or above_y < 36.0) else above_y
	var target_x: float = local_btn_rect.position.x + (local_btn_rect.size.x - card_size.x) * 0.5
	card.position = Vector2(
		clampf(target_x, 36.0, maxf(36.0, 1884.0 - card_size.x)),
		clampf(target_y, 36.0, maxf(36.0, 1044.0 - card_size.y))
	)


func _on_touch_overlay_closed(closed: Control) -> void:
	if _touch_overlay == closed:
		_touch_overlay = null


func _close_touch_popup() -> void:
	if is_instance_valid(_touch_overlay):
		var target_overlay: Control = _touch_overlay
		_touch_overlay = null
		if target_overlay.has_method("dismiss"):
			target_overlay.dismiss()
		else:
			if target_overlay.get_parent() != null:
				target_overlay.get_parent().remove_child(target_overlay)
			target_overlay.queue_free()
