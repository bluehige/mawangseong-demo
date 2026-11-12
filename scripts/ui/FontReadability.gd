extends RefCounted
## Shared readability floor. Bounds grow or wrap; fitting never reduces type.
const SUPPORT := 22
const BODY := 26

static func floor_for(node: Control) -> int:
	var id := str(node.name).to_lower()
	if node is Button or "number" in id or "speaker" in id or "resource" in id or "gradeday" in id:
		return BODY
	return SUPPORT if "hint" in id or "description" in id or "counter" in id else BODY

static func apply(node: Node) -> void:
	if node is Label or node is RichTextLabel or node is Button:
		var key := "normal_font_size" if node is RichTextLabel else "font_size"
		var pixels := maxi(node.get_theme_font_size(key), UISettings.scaled_font_size(floor_for(node)))
		node.add_theme_font_size_override(key,pixels)
		if node is RichTextLabel:
			for style_key in ["bold_font_size","italics_font_size","bold_italics_font_size","mono_font_size"]:
				node.add_theme_font_size_override(style_key,pixels)
		# Neutral warm copy on obsidian, including disabled states.
		var color_key := "default_color" if node is RichTextLabel else "font_color"
		var color: Color = node.get_theme_color(color_key)
		if color.get_luminance()<0.40: node.add_theme_color_override(color_key,Color("d6c9b5"))
		node.add_theme_color_override("font_shadow_color",Color("100d0bf2"))
		node.add_theme_constant_override("shadow_offset_y",2)
		if node is Button:
			node.add_theme_color_override("font_disabled_color",Color("b9ad96"))
			wrap_button(node)
		elif node is Label:
			fit_label(node)
	for child in node.get_children(): apply(child)

static func fit_label(label: Label) -> void:
	if label.get_meta("dialogue_layout_managed",false) or label.size.x<1: return
	if not label.get_meta("font_fit_connected",false):
		label.set_meta("font_fit_connected",true)
		label.set_meta("font_minimum_height",label.custom_minimum_size.y)
		label.resized.connect(settle_slot.bind(label),CONNECT_DEFERRED)
	label.max_lines_visible = -1
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if label.has_meta("ux0176_slot"):
		label.custom_minimum_size.x = 0
		label.size.x = Vector2(label.get_meta("ux0176_slot")).x
	var needed := 2.0
	for i in label.get_line_count(): needed += label.get_line_height(i)
	needed += maxi(0,label.get_line_count()-1)*label.get_theme_constant("line_spacing")
	label.custom_minimum_size.y = maxf(float(label.get_meta("font_minimum_height",0)),needed)
	# Stretched labels receive their height from anchors/containers. The minimum
	# above grows their slot without fighting that layout or emitting warnings.
	if is_equal_approx(label.anchor_top,label.anchor_bottom) and is_equal_approx(label.anchor_left,label.anchor_right) and needed>label.size.y:
		label.size.y = needed

static func settle_slot(label) -> void:
	# A queued resize may outlive its screen; validate before typed conversion.
	if is_instance_valid(label): fit_label(label)

static func readable_card_copy(card: Control) -> void:
	# Lock/unaffordable tint belongs to the artwork. Keep the caption readable.
	var tint := card.modulate
	var correction := Color(1.0/maxf(.25,tint.r),1.0/maxf(.25,tint.g),1.0/maxf(.25,tint.b),1)
	for label in card.find_children("*","Label",true,false):
		if not label.self_modulate.is_equal_approx(correction): label.self_modulate = correction

static func wrap_button(button: Button) -> void:
	if not is_instance_valid(button): return
	if button.text.is_empty() or button is OptionButton or button is CheckBox or button.size.x<40: return
	if not button.get_meta("font_wrap_connected",false):
		button.set_meta("font_wrap_connected",true)
		button.resized.connect(wrap_button.bind(button),CONNECT_DEFERRED)
	button.clip_text = true
	if not button.get_parent() is Container and float(button.get_meta("readable_button_width",0))>0: button.size.x = float(button.get_meta("readable_button_width"))
	var font := button.get_theme_font("font")
	var pixels := button.get_theme_font_size("font_size")
	var width := button.size.x-button.get_theme_stylebox("normal").get_minimum_size().x-(2 if button.get_meta("readable_compact_padding",false) else 8)
	if button.icon!=null: width -= button.get_theme_constant("icon_max_width")+button.get_theme_constant("h_separation")
	if width<30: return
	var text := LanguageSettings.ui_text(button.text)
	var paragraph := TextParagraph.new()
	paragraph.width = width
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	paragraph.add_string(text,font,pixels,LanguageSettings.locale)
	if paragraph.get_line_count()<=1: return
	var lines: PackedStringArray = []
	for i in paragraph.get_line_count():
		var span := paragraph.get_line_range(i)
		lines.append(text.substr(span.x,span.y-span.x).strip_edges())
	button.text = "\n".join(lines)
	button.size.y = maxf(button.size.y,paragraph.get_size().y+button.get_theme_stylebox("normal").get_minimum_size().y+6)
