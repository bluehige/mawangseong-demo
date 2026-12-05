extends Panel
## Non-blocking 1-shot feature guide pill rendered inside ApprovedPlacementView chrome.

const UIFontScript = preload("res://scripts/ui/UIFont.gd")

var title_label: Label
var body_label: Label
var time_left := 5.5
var _built := false


func _ready() -> void:
	_ensure_built()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	name = "FeatureGuideToast"
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	z_as_relative = false
	z_index = 3920

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.065, 0.125, 0.94)
	style.border_color = Color("#d8b672")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 2)
	add_theme_stylebox_override("panel", style)

	title_label = Label.new()
	title_label.name = "FeatureGuideTitle"
	title_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	title_label.add_theme_font_override("font", UIFontScript.font_for_role(UIFontScript.ROLE_EMPHASIS))
	title_label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(16))
	title_label.add_theme_color_override("font_color", Color("#ffe29a"))
	add_child(title_label)

	body_label = Label.new()
	body_label.name = "FeatureGuideBody"
	body_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	body_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	body_label.add_theme_font_override("font", UIFontScript.font_for_role(UIFontScript.ROLE_BODY))
	body_label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(15))
	body_label.add_theme_color_override("font_color", Color("#f5ecdc"))
	add_child(body_label)


func _layout_label(lbl: Label, txt: String, inner_w: float) -> float:
	lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl.text = ""
	lbl.custom_minimum_size = Vector2.ZERO
	lbl.size = Vector2(inner_w, 24.0)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.text = txt
	var h := maxf(_wrapped_height(lbl, inner_w), lbl.get_combined_minimum_size().y)
	lbl.size = Vector2(inner_w, h)
	return h


func configure(owner_view: Control, help_id: String, title_text: String, body_text: String, duration: float = 5.5) -> void:
	_ensure_built()
	set_meta("guide_id", help_id)
	time_left = maxf(1.0, duration)
	modulate.a = 1.0
	title_label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(16))
	body_label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(15))

	var view_w: float = owner_view.size.x / owner_view.ui_unit if owner_view.ui_unit > 0.0 else 1920.0
	var left_bound: float = owner_view.local_ui("hud").end.x + 16.0 if owner_view.ui_rects.has("hud") else 24.0
	var right_bound: float = view_w - 24.0
	if owner_view.ui_rects.has("minimap"):
		right_bound = minf(right_bound, owner_view.local_ui("minimap").position.x - 16.0)
	if owner_view.ui_rects.has("tools"):
		right_bound = minf(right_bound, owner_view.local_ui("tools").position.x - 16.0)

	var raw_avail := right_bound - left_bound
	var pill_w := minf(700.0, maxf(320.0, raw_avail)) if raw_avail >= 260.0 else minf(700.0, maxf(320.0, view_w - 48.0))
	var inner_w := maxf(240.0, pill_w - 32.0)

	var title_h := _layout_label(title_label, title_text, inner_w)
	var body_h := _layout_label(body_label, body_text, inner_w)
	title_label.position = Vector2(16.0, 10.0)
	body_label.position = Vector2(16.0, 14.0 + title_h)

	var total_h := 24.0 + title_h + body_h
	custom_minimum_size = Vector2(pill_w, total_h)
	size = Vector2(pill_w, total_h)
	var x := (view_w - pill_w) * 0.5 if raw_avail < 260.0 else left_bound + (raw_avail - pill_w) * 0.5
	position = Vector2(clampf(x, 16.0, maxf(16.0, view_w - pill_w - 16.0)), 18.0)


func _wrapped_height(lbl: Label, max_w: float) -> float:
	var font := lbl.get_theme_font("font")
	var fsize := lbl.get_theme_font_size("font_size")
	if font == null or fsize <= 0:
		return 24.0
	var para := TextParagraph.new()
	para.width = max_w
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	para.add_string(lbl.text, font, fsize, LanguageSettings.locale)
	var lines := maxi(1, para.get_line_count())
	var spacing := float(maxi(0, lines - 1) * lbl.get_theme_constant("line_spacing"))
	return ceilf(maxf(font.get_height(fsize), para.get_size().y) + spacing + 4.0)


func _process(delta: float) -> void:
	time_left -= delta
	if time_left <= 0.0:
		queue_free()
		return
	if time_left < 0.45:
		modulate.a = clampf(time_left / 0.45, 0.0, 1.0)
