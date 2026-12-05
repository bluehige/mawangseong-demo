extends Control
## Modal touch dropdown overlay inside ui_layer; Escape / Android Back dismisses only this list.

var owner_button: OptionButton
var backdrop: ColorRect
var card: PanelContainer


func _ready() -> void:
	name = "TouchOptionPopupOverlay"
	position = Vector2.ZERO
	size = Vector2(1920, 1080)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 4090
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


func dismiss() -> void:
	if is_instance_valid(owner_button) and owner_button.has_method("_on_touch_overlay_closed"):
		owner_button._on_touch_overlay_closed(self)
	if get_parent() != null:
		get_parent().remove_child(self)
	queue_free()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		dismiss()
