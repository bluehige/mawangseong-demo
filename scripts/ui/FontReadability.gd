extends RefCounted
## Shared readability floor. Bounds grow or wrap; fitting never reduces type.
const SUPPORT := 15
const BODY := 18

static func floor_for(node: Control) -> int:
	if node.get_meta("design_font_role","")=="support":return SUPPORT
	var id := str(node.name).to_lower()
	if node is Button or "number" in id or "speaker" in id or "resource" in id or "gradeday" in id:
		return BODY
	return SUPPORT if "hint" in id or "description" in id or "counter" in id else BODY

static func apply(node: Node) -> void:
	if node is Label or node is RichTextLabel or node is Button:
		var key := "normal_font_size" if node is RichTextLabel else "font_size"
		var pixels := maxi(node.get_theme_font_size(key), UISettings.scaled_font_size(floor_for(node)))
		if node.has_meta("design_font_role"):
			var role: String=str(node.get_meta("design_font_role"))
			pixels=UISettings.scaled_font_size(int(preload("res://scripts/ui/kit/UIKitTokens.gd").DESIGN_FONTS[role]))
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
			if node.get_meta("reading_whole_words",false):node.add_theme_constant_override("line_spacing",maxi(node.get_theme_constant("line_spacing"),ceili(node.get_theme_font("font").get_height(pixels)*.3)))
			fit_label(node)
	for child in node.get_children(): apply(child)

static func fit_label(label: Label) -> void:
	if label.get_meta("dialogue_layout_managed",false) or label.size.x<1: return
	if not label.get_meta("font_fit_connected",false):
		label.set_meta("font_fit_connected",true)
		label.set_meta("font_minimum_height",label.custom_minimum_size.y)
		label.resized.connect(settle_slot.bind(label),CONNECT_DEFERRED)
	label.max_lines_visible = -1
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS if label.get_meta("reading_single_line",false) else TextServer.OVERRUN_NO_TRIMMING
	label.autowrap_mode = TextServer.AUTOWRAP_OFF if label.get_meta("reading_single_line",false) else TextServer.AUTOWRAP_WORD if label.get_meta("reading_whole_words",false) else TextServer.AUTOWRAP_WORD_SMART
	if label.get_meta("reading_role_lines",false):
		label.text=whole_word_lines(str(label.get_meta("authored_copy",label.text)),label.get_theme_font("font"),label.get_theme_font_size("font_size"),label.size.x-4)
		label.autowrap_mode=TextServer.AUTOWRAP_OFF
	if label.get_meta("reading_single_line",false):label.custom_minimum_size.x=0
	if label.has_meta("ux0176_slot"):
		label.custom_minimum_size.x = 0
		label.size.x = Vector2(label.get_meta("ux0176_slot")).x
	var needed := 2.0
	for i in label.get_line_count(): needed += label.get_line_height(i)
	needed += maxi(0,label.get_line_count()-1)*label.get_theme_constant("line_spacing")
	label.custom_minimum_size.y = maxf(float(label.get_meta("font_minimum_height",0)),needed)
	# Stretched labels receive their height from anchors/containers. The minimum
	# above grows their slot without fighting that layout or emitting warnings.
	if is_equal_approx(label.anchor_top,label.anchor_bottom) and is_equal_approx(label.anchor_left,label.anchor_right):
		if label.has_meta("ux0176_slot"):
			label.size.y = maxf(Vector2(label.get_meta("ux0176_slot")).y, needed)
		elif needed>label.size.y:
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
	if not is_instance_valid(button) or button.is_queued_for_deletion(): return
	if button.text.is_empty() or button is OptionButton or button is CheckBox or button.size.x<40: return
	if not button.get_meta("font_wrap_connected",false):
		button.set_meta("font_wrap_connected",true)
		button.resized.connect(settle_button.bind(button),CONNECT_DEFERRED)
	button.clip_text = true
	if not button.get_parent() is Container and float(button.get_meta("readable_button_width",0))>0: button.size.x = float(button.get_meta("readable_button_width"))
	var font := button.get_theme_font("font")
	var pixels := button.get_theme_font_size("font_size")
	var width := button.size.x-button.get_theme_stylebox("normal").get_minimum_size().x-(2 if button.get_meta("readable_compact_padding",false) else 8)
	if button.icon!=null: width -= button.get_theme_constant("icon_max_width")+button.get_theme_constant("h_separation")
	if width<30: return
	var text := LanguageSettings.ui_text(button.text)
	if button.get_meta("reading_whole_words",false):
		text=str(button.get_meta("authored_caption",text))
		# Captions stay on their authored lines. Changing newlines in response to
		# Container width changes feeds back into its minimum width and oscillates.
		var measured:=font.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels)
		var inset:=button.get_theme_stylebox("normal").get_minimum_size().x+8
		if button.icon!=null:inset+=button.get_theme_constant("icon_max_width")+button.get_theme_constant("h_separation")
		button.custom_minimum_size.x=maxf(button.custom_minimum_size.x,measured.x+inset)
		if button.text!=text:button.text=text
		button.autowrap_mode=TextServer.AUTOWRAP_OFF
		button.size.y=maxf(button.size.y,font.get_multiline_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).y+button.get_theme_stylebox("normal").get_minimum_size().y+6)
		return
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

static func settle_button(button) -> void:
	# A theme/size signal can already be queued when its screen is replaced.
	# Validate before typed conversion, just as settle_slot does for labels.
	if is_instance_valid(button) and button.is_inside_tree() and not button.is_queued_for_deletion():wrap_button(button)

static func whole_word_lines(text: String, font: Font, pixels: int, width: float) -> String:
	var lines: PackedStringArray=[]
	for authored in text.split("\n"):
		var line:=""
		for word in authored.split(" ",false):
			var candidate: String=word if line=="" else line+" "+word
			if line!="" and font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>width:lines.append(line);line=word
			else:line=candidate
		lines.append(line)
	return "\n".join(lines)

static func reveal_when_ready(scroll: ScrollContainer, target: Control) -> void:
	# No coroutine belongs to a disposable UI builder. One frame plus a deferred
	# call lets containers finish sorting; stale screen nodes are ignored.
	scroll.get_tree().process_frame.connect(queue_reveal.bind(scroll,target),CONNECT_ONE_SHOT)

static func queue_reveal(scroll, target) -> void:
	finish_reveal.call_deferred(scroll,target)

static func finish_reveal(scroll, target) -> void:
	if is_instance_valid(scroll) and is_instance_valid(target) and scroll.is_ancestor_of(target):scroll.ensure_control_visible(target)
