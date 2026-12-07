extends RefCounted
## Plain-text layout shared by dialogue surfaces. Never rewrites authored copy.
const Fonts = preload("res://scripts/ui/UIFont.gd")
const MIN_FONT_SIZE := 26

static func inner_text_bounds(panel: Control, bounds: Rect2) -> Rect2:
	# Obsidian artwork ends its nine-slice corner at 18px; keep 32px beyond it.
	# Preserve an already larger authored inset and never enlarge a text slot.
	var inset := minf(50,panel.size.x*0.25)
	var right := minf(bounds.end.x,panel.size.x-inset)
	bounds.position.x = maxf(bounds.position.x,inset)
	bounds.size.x = maxf(1,right-bounds.position.x)
	return bounds

static func paragraph(text: String, font: Font, pixels: int, width: float, gap: float = 0.0) -> TextParagraph:
	var result := TextParagraph.new()
	result.width = maxf(1,width)
	result.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	result.line_spacing = gap
	result.add_string(text,font,pixels,TranslationServer.get_locale())
	return result

static func pages(text: String, font: Font, pixels: int, bounds: Vector2, gap: float = 0.0) -> Array[String]:
	var result: Array[String] = []
	var start := 0
	while start < text.length():
		var remaining := text.substr(start)
		var shaped := paragraph(remaining,font,pixels,bounds.x-4,gap)
		var height := 0.0
		var end := remaining.length()
		for line in shaped.get_line_count():
			var next_height := height + shaped.get_line_size(line).y + gap
			# RichTextLabel rounds fallback-font ascenders and paragraph edges
			# differently from TextParagraph. Reserve one small baseline margin.
			if line > 0 and next_height > bounds.y-maxf(14,font.get_height(pixels)*0.25):
				end = shaped.get_line_range(line).x
				break
			height = next_height
		# A glyph/word wider than the slot still makes forward progress. Adaptive
		# wrapping keeps grapheme clusters together; no raw character truncation.
		end = maxi(1,end)
		result.append(remaining.substr(0,end))
		start += end
	if result.is_empty(): result.append(text)
	return result

static func fit_label(label: Label, bounds: Rect2, minimum: int = MIN_FONT_SIZE) -> void:
	if label.get_parent() is Panel or label.get_parent() is PanelContainer:
		bounds = inner_text_bounds(label.get_parent(),bounds)
	label.set_meta("dialogue_layout_managed",true)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	label.max_lines_visible = -1
	label.clip_text = true
	label.position = bounds.position
	label.size = bounds.size
	minimum = maxi(minimum, UISettings.scaled_font_size(MIN_FONT_SIZE))
	var pixels := maxi(minimum,label.get_theme_font_size("font_size"))
	label.add_theme_font_size_override("font_size",pixels)
	if label.get_parent() is Control and not label.get_parent() is Container:
		var available: float = label.get_parent().size.y-bounds.position.y-24
		for sibling in label.get_parent().get_children():
			if sibling is Control and sibling!=label and sibling.position.y>bounds.position.y and sibling.position.x<bounds.end.x and sibling.position.x+sibling.size.x>bounds.position.x:
				available = minf(available,sibling.position.y-bounds.position.y-12)
		bounds.size.y = maxf(bounds.size.y,minf(available,label_height(label,bounds.size.x)+4))
	while pixels > minimum and label_height(label,bounds.size.x) > bounds.size.y-2:
		pixels -= 1
		label.add_theme_font_size_override("font_size",pixels)
	label.add_theme_font_size_override("font_size",pixels)
	label.custom_minimum_size = Vector2.ZERO
	label.size = bounds.size
	label.set_meta("dialogue_bounds",bounds)

static func label_height(label: Label, width: float) -> float:
	# Label uses the font's full line metrics, including leading. The shaped
	# glyph rectangle alone can be shorter and incorrectly hide the whole line.
	label.size.x = width
	var height := 0.0
	var lines := label.get_line_count()
	for line in lines: height += label.get_line_height(line)
	return height+maxi(0,lines-1)*label.get_theme_constant("line_spacing")+2

static func grow_feed(panel: Control, speaker: Label, body: Label) -> void:
	# Battle reactions stay compact nonmodal side toasts at their authored small scale.
	var right := 18.0
	if UISettings.is_mobile_input():
		right = 24.0
		panel.clip_contents = true
	var width := minf(panel.size.x,1920.0-48.0)
	panel.size.x = width
	var speaker_w := maxf(60.0,width-speaker.position.x-right)
	var body_w := maxf(60.0,width-body.position.x-right)
	for lbl in [speaker,body]:
		lbl.set_meta("dialogue_layout_managed",true)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		lbl.clip_text = false
	var name_height := maxf(22.0,label_height(speaker,speaker_w)+2.0)
	speaker.size = Vector2(speaker_w,name_height)
	body.position.y = speaker.position.y+name_height+4.0
	var needed := label_height(body,body_w)+4.0
	panel.size.y = clampf(maxf(panel.size.y,body.position.y+needed+14.0),80.0,220.0)
	body.size = Vector2(body_w,maxf(24.0,panel.size.y-body.position.y-12.0))
	panel.position.x = clampf(panel.position.x,24,1920-panel.size.x-24)
	panel.position.y = clampf(panel.position.y,24,1080-panel.size.y-24)

static func scrolling_text(label: RichTextLabel) -> void:
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.scroll_active = true
	label.scroll_following = false
	label.clip_contents = true
	label.mouse_filter = Control.MOUSE_FILTER_STOP
	label.focus_mode = Control.FOCUS_ALL
	label.add_theme_font_override("normal_font",Fonts.font_for_role(Fonts.ROLE_DIALOGUE))
