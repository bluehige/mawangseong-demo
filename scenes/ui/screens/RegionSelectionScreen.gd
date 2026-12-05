extends Control
class_name RegionSelectionScreen

signal region_selected(region_id: String)
signal canceled

const RegionRouteServiceScript = preload("res://scripts/systems/regions/RegionRouteService.gd")
const CouncilChronicleScript = preload("res://scripts/systems/chronicle/CouncilChronicleService.gd")
const UXTheme = preload("res://scripts/ui/UIUXTheme.gd")
const UIFontScript = preload("res://scripts/ui/UIFont.gd")
const DESIGN_SIZE := Vector2(1920, 1080)
const CARD_ORDER := [
	"region_ironbell_ravine",
	"region_moonbat_aerie",
	"region_mistcap_marsh",
	"region_bone_lantern_fields",
	"region_blackwater_exchange"
]
const CARD_RECTS := {
	"region_ironbell_ravine": Rect2(132, 238, 520, 318),
	"region_moonbat_aerie": Rect2(700, 238, 520, 318),
	"region_mistcap_marsh": Rect2(1268, 238, 520, 318),
	"region_bone_lantern_fields": Rect2(416, 594, 520, 318),
	"region_blackwater_exchange": Rect2(984, 594, 520, 318)
}

var active_run: Dictionary = {}
var catalog: Dictionary = {}
var day := 4
var allow_cancel := true
var accessibility: Dictionary = CouncilChronicleScript.default_accessibility()
var mastery_by_region: Dictionary = {}
var content_root: Control
var card_holder: Control
var _fit_queued := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_fit_design_canvas)
	if content_root == null:
		_build()
	call_deferred("_fit_design_canvas")


func setup(active_run_value: Dictionary, catalog_value: Dictionary, current_day: int, cancel_enabled: bool = true, accessibility_value: Dictionary = {}, mastery_value: Dictionary = {}) -> void:
	active_run = active_run_value.duplicate(true)
	catalog = catalog_value.duplicate(true)
	day = current_day
	allow_cancel = cancel_enabled
	accessibility = CouncilChronicleScript.normalize_accessibility(accessibility_value)
	mastery_by_region = mastery_value.duplicate(true)
	if is_node_ready():
		_build()


func layout_rects_for_viewport(viewport_size: Vector2) -> Dictionary:
	var factor := minf(viewport_size.x / DESIGN_SIZE.x, viewport_size.y / DESIGN_SIZE.y)
	var offset := (viewport_size - DESIGN_SIZE * factor) * 0.5
	var result := {}
	for region_id in CARD_RECTS:
		var source: Rect2 = CARD_RECTS[region_id]
		result[region_id] = Rect2(offset + source.position * factor, source.size * factor)
	return result


func _build() -> void:
	if content_root != null and is_instance_valid(content_root):
		content_root.queue_free()
	content_root = Control.new()
	content_root.name = "DesignCanvas"
	content_root.size = DESIGN_SIZE
	content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(content_root)

	var backdrop := TextureRect.new()
	backdrop.name = "RegionSelectionBackdrop"
	backdrop.size = DESIGN_SIZE
	backdrop.texture = load("res://assets/ui/onboarding/scenes/scene_demon_castle_dialogue.png")
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(backdrop)
	var shade := ColorRect.new()
	shade.size = DESIGN_SIZE
	shade.color = Color("#07040cef")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(shade)

	var selected := RegionRouteServiceScript.selected_region_ids(active_run)
	var slot := RegionRouteServiceScript.pending_selection_slot(active_run, day)
	_add_label(content_root, _loc("마계 의회 지역 선택", "Demon Council Region Route", "魔界议会区域选择"), Rect2(132, 42, 1080, 58), 42, Color("#fff3d2"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_label(content_root, _loc("DAY %02d · %d번째 지역 선택 (%d / 3)", "DAY %02d · Choose Region #%d (%d / 3)", "DAY %02d · 选择第%d个区域（%d / 3）") % [day, slot + 1, selected.size()], Rect2(134, 106, 980, 42), 21, Color("#d9b86c"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	var route_text := RegionRouteServiceScript.selection_summary(active_run, catalog)
	var route_display := LanguageSettings.ui_text(route_text) if route_text != "" else _loc("미선택", "None yet", "尚未选择")
	_add_label(content_root, _loc("현재 경로 · %s", "Route · %s", "当前路线 · %s") % route_display, Rect2(1120, 106, 668, 42), 18, Color("#c4b6cf"), HORIZONTAL_ALIGNMENT_RIGHT, UIFontScript.ROLE_BODY)

	card_holder = content_root
	var use_scroll := LanguageSettings.locale != LanguageSettings.LOCALE_KOREAN or UISettings.is_touch_ui() or UISettings.text_scale > 1.05
	if use_scroll:
		var scroll := ScrollContainer.new()
		scroll.name = "EnglishRegionScroll"
		scroll.position = Vector2(132, 168)
		scroll.size = Vector2(1660, 772)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.follow_focus = true
		content_root.add_child(scroll)
		card_holder = Control.new()
		card_holder.custom_minimum_size = Vector2(1640, 1284)
		scroll.add_child(card_holder)
	for region_id in CARD_ORDER:
		_build_region_card(region_id, selected, use_scroll)
	call_deferred("_fit_card_rows")

	var cancel_h := 72.0 if UISettings.is_touch_ui() else 60.0
	var cancel_label := _loc("제목으로 돌아가기", "Return to Title", "返回标题") if UISettings.is_mobile_input() else _loc("제목으로 돌아가기 · ESC", "Return to Title · ESC", "返回标题 · ESC")
	var cancel_button := _add_button(content_root, cancel_label, Rect2(740, 966, 440, cancel_h), Callable(self, "_cancel"), false)
	cancel_button.name = "RegionSelectionCancelButton"
	cancel_button.visible = allow_cancel

	if bool(accessibility.get("reduce_region_motion", false)):
		modulate.a = 1.0
	else:
		modulate.a = 0.0
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "modulate:a", 1.0, 0.18)
	_fit_design_canvas()


func _loc(ko: String, en: String, zh: String) -> String:
	return zh if LanguageSettings.locale == "zh_CN" else en if LanguageSettings.locale == "en" else ko


func _build_region_card(region_id: String, selected: Array[String], use_scroll: bool) -> void:
	var definition: Dictionary = catalog.get(region_id, {})
	var order_index := selected.find(region_id)
	var already_selected := order_index >= 0
	var available := not already_selected and RegionRouteServiceScript.selection_pending(active_run, day)
	var mastery := clampi(int(mastery_by_region.get(region_id, 0)), 0, 3)
	var rect: Rect2 = CARD_RECTS[region_id]
	if use_scroll:
		var index := CARD_ORDER.find(region_id)
		rect = Rect2((index % 3) * 548 + (274 if index >= 3 else 0), (index / 3) * 420, 520, 336)
	var accent := Color(str(definition.get("accent", "#c89f53")))
	var card := Button.new()
	card.name = "RegionCardButton_%s" % region_id
	card.position = rect.position
	card.size = rect.size
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.text = ""
	card.disabled = not available
	card.clip_contents = true
	card.focus_mode = Control.FOCUS_ALL
	card.add_theme_stylebox_override("normal", _style(Color("#17101ff5"), accent.darkened(0.18), 2, 12))
	card.add_theme_stylebox_override("hover", _style(Color("#2b1b39fa"), accent.lightened(0.2), 4, 12))
	card.add_theme_stylebox_override("pressed", _style(Color("#100a16fa"), Color("#fff0b0"), 4, 12))
	card.add_theme_stylebox_override("disabled", _style(Color("#100d16ef"), accent.darkened(0.48), 2, 12))
	card.pressed.connect(_choose_region.bind(region_id))
	card.tooltip_text = (_loc("이미 %d번째 지역으로 선택했습니다.", "Already selected as region #%d.", "已选为第%d个区域。") % (order_index + 1)) if already_selected else LanguageSettings.ui_text(str(definition.get("environment_rule_text", "")))
	if mastery >= 2 and bool(accessibility.get("show_region_details", true)):
		card.tooltip_text += "\n" + (_loc("숙련 Lv.%d 추가 정보 · %s · %s", "Mastery Lv.%d Info · %s · %s", "熟练 Lv.%d 额外情报 · %s · %s") % [mastery, LanguageSettings.ui_text(str(definition.get("reward_summary", ""))), LanguageSettings.ui_text(str(definition.get("charter_text", "")))])
	card_holder.add_child(card)
	var art := TextureRect.new()
	art.name = "RegionArt_%s" % region_id
	art.position = Vector2(2, 2)
	art.size = Vector2(516, 126)
	var art_path := str(definition.get("card_background", ""))
	if not art_path.is_empty():
		art.texture = load(art_path)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.modulate = Color(1, 1, 1, 0.72 if available else 0.38)
	art.z_index = 0
	card.add_child(art)
	var art_shade := ColorRect.new()
	art_shade.position = art.position
	art_shade.size = art.size
	art_shade.color = Color(0.035, 0.018, 0.05, 0.52)
	art_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_shade.z_index = 1
	card.add_child(art_shade)
	var emblem := TextureRect.new()
	emblem.name = "RegionEmblem_%s" % region_id
	emblem.position = Vector2(428, 66)
	emblem.size = Vector2(58, 58)
	var emblem_path := str(definition.get("emblem", ""))
	if not emblem_path.is_empty():
		emblem.texture = load(emblem_path)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem.z_index = 2
	card.add_child(emblem)

	var state_text := (_loc("%d번째 선택 완료", "Selected #%d", "已选第%d位") % (order_index + 1)) if already_selected else _loc("선택 가능", "Available", "可选")
	_add_label(card, state_text, Rect2(26, 14, 176, 26), 15, accent if available else Color("#887b8f"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	var rival_lbl := _add_label(card, LanguageSettings.ui_text(str(definition.get("rival_name", ""))), Rect2(204, 14, 290, 44), 14, Color("#b9abc2"), HORIZONTAL_ALIGNMENT_RIGHT, UIFontScript.ROLE_BODY)
	rival_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var title_size := 24 if LanguageSettings.locale != LanguageSettings.LOCALE_KOREAN else 28
	_add_label(card, LanguageSettings.ui_text(str(definition.get("display_name", region_id))), Rect2(26, 58, 392, 68), title_size, Color("#fff4d8") if available else Color("#aaa2ad"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_divider(card, 134)

	var body := VBoxContainer.new()
	body.name = "RegionCardBody_%s" % region_id
	body.position = Vector2(26, 142)
	body.size = Vector2(468, 80)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.z_index = 3
	body.add_theme_constant_override("separation", 4)
	body.minimum_size_changed.connect(_queue_fit_card_rows)
	body.sort_children.connect(_queue_fit_card_rows)
	card.add_child(body)

	_add_flow_label(body, LanguageSettings.ui_text(str(definition.get("pressure_summary", ""))), 16, Color("#d3c8d8"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)
	_add_flow_label(body, "%s · %s" % [_loc("환경", "Hazard", "环境"), LanguageSettings.ui_text(str(definition.get("environment_rule_text", "")))], 16, Color("#e7deea"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)
	var enemy_list: Array[String] = []
	for enemy_name in definition.get("enemy_names", []):
		enemy_list.append(LanguageSettings.ui_text(str(enemy_name)))
	_add_flow_label(body, "%s · %s" % [_loc("주요 적", "Enemies", "主要敌人"), " · ".join(enemy_list)], 16, Color("#e7deea"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)
	_add_flow_label(body, "%s · %s" % [_loc("보상", "Reward", "奖励"), LanguageSettings.ui_text(str(definition.get("reward_summary", "")))], 16, accent.lightened(0.12), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)

	var mastery_label := _add_label(card, _loc("숙련 Lv.%d · 인장 · %s", "Mastery Lv.%d · Seal · %s", "熟练 Lv.%d · 印章 · %s") % [mastery, LanguageSettings.ui_text(str(definition.get("charter_text", "")))], Rect2(26, 286, 468, 32), 15, Color("#cbb9d3"), HORIZONTAL_ALIGNMENT_CENTER, UIFontScript.ROLE_EMPHASIS)
	mastery_label.name = "RegionMastery_%s" % region_id
	mastery_label.custom_minimum_size.x = 468.0
	mastery_label.minimum_size_changed.connect(_queue_fit_card_rows)


func _add_flow_label(parent: Control, text_value: String, font_size: int, color: Color, alignment: HorizontalAlignment, role: String) -> Label:
	var label := Label.new()
	label.text = text_value
	label.custom_minimum_size.x = 468.0
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.set_meta("hud_text_fit", true)
	label.add_theme_font_override("font", UIFontScript.font_for_role(role))
	label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(maxi(15, font_size)))
	label.add_theme_color_override("font_color", color)
	label.tooltip_text = label.text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _choose_region(region_id: String) -> void:
	region_selected.emit(region_id)

func _wrapped_height(lbl: Label, max_w: float) -> float:
	var font := lbl.get_theme_font("font")
	var fsize := lbl.get_theme_font_size("font_size")
	if font == null or fsize <= 0:
		return maxf(24.0, lbl.get_combined_minimum_size().y)
	var para := TextParagraph.new()
	para.width = max_w
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	para.add_string(lbl.text, font, fsize)
	var sz := para.get_size()
	var lines := maxi(1, para.get_line_count())
	var spacing := float(maxi(0, lines - 1) * lbl.get_theme_constant("line_spacing"))
	return ceilf(sz.y + spacing + 4.0)

func _queue_fit_card_rows() -> void:
	if _fit_queued or not is_inside_tree():
		return
	_fit_queued = true
	call_deferred("_fit_card_rows")


func _fit_card_rows() -> void:
	_fit_queued = false
	if not is_instance_valid(card_holder):
		return
	var first_height := 0.0
	var second_height := 0.0
	for i in range(CARD_ORDER.size()):
		var region_id: String = CARD_ORDER[i]
		var card := card_holder.get_node_or_null("RegionCardButton_" + region_id) as Button
		if card == null:
			continue
		var body := card.get_node_or_null("RegionCardBody_" + region_id) as VBoxContainer
		var mastery := card.get_node_or_null("RegionMastery_" + region_id) as Label
		if body != null and mastery != null:
			var est_body_h := 0.0
			var sep := float(body.get_theme_constant("separation"))
			var child_idx := 0
			for child in body.get_children():
				if child is Label:
					var lbl := child as Label
					if lbl.size.x < 460.0:
						lbl.size.x = 468.0
					est_body_h += maxf(lbl.get_combined_minimum_size().y, _wrapped_height(lbl, 468.0)) + (sep if child_idx > 0 else 0.0)
					child_idx += 1
			var body_h := maxf(body.get_combined_minimum_size().y, est_body_h)
			if absf(body.size.x - 468.0) > 0.5 or absf(body.size.y - body_h) > 0.5:
				body.size = Vector2(468.0, body_h)
			mastery.size.x = 468.0
			var mastery_h := maxf(28.0, maxf(mastery.get_combined_minimum_size().y, _wrapped_height(mastery, 468.0)))
			var target_mastery_y := body.position.y + body_h + 12.0
			if absf(mastery.position.y - target_mastery_y) > 0.5:
				mastery.position.y = target_mastery_y
			if absf(mastery.size.y - mastery_h) > 0.5:
				mastery.size = Vector2(468.0, mastery_h)
			var target_card_h := maxf(318.0, target_mastery_y + mastery_h + 14.0)
			if absf(card.size.y - target_card_h) > 0.5:
				card.size.y = target_card_h
		if i < 3:
			first_height = maxf(first_height, card.size.y)
		else:
			second_height = maxf(second_height, card.size.y)
	for i in range(3, CARD_ORDER.size()):
		var card := card_holder.get_node_or_null("RegionCardButton_" + CARD_ORDER[i]) as Button
		if card == null:
			continue
		card.position.y = (238 if card_holder == content_root else 0) + first_height + 18
	if card_holder != content_root:
		card_holder.custom_minimum_size.y = first_height + 18 + second_height + 16


func _cancel() -> void:
	canceled.emit()


func _fit_design_canvas() -> void:
	if content_root == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var factor := minf(size.x / DESIGN_SIZE.x, size.y / DESIGN_SIZE.y)
	content_root.scale = Vector2.ONE * factor
	content_root.position = (size - DESIGN_SIZE * factor) * 0.5
	UXTheme.apply_tree(content_root)


func _add_label(parent: Control, text_value: String, rect: Rect2, font_size: int, color: Color, alignment: HorizontalAlignment, role: String) -> Label:
	var label := Label.new()
	label.position = rect.position
	label.size = rect.size
	label.text = text_value
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", UIFontScript.font_for_role(role))
	label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(maxi(16, font_size)))
	label.add_theme_color_override("font_color", color)
	label.tooltip_text = label.text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 3
	label.set_meta("hud_text_fit", true)
	parent.add_child(label)
	return label


func _add_button(parent: Control, text_value: String, rect: Rect2, callback: Callable, disabled: bool) -> Button:
	var button := Button.new()
	button.position = rect.position
	button.size = rect.size
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.text = text_value
	button.disabled = disabled
	button.add_theme_font_override("font", UIFontScript.font_for_role(UIFontScript.ROLE_EMPHASIS))
	button.add_theme_font_size_override("font_size", UISettings.scaled_font_size(26))
	button.add_theme_color_override("font_color", Color("#fff2cf"))
	button.add_theme_stylebox_override("normal", _style(Color("#251730f4"), Color("#9b6a27"), 2, 8))
	button.add_theme_stylebox_override("hover", _style(Color("#3a2348f8"), Color("#ffd36a"), 2, 8))
	button.add_theme_stylebox_override("pressed", _style(Color("#150d1df8"), Color("#fff0b0"), 2, 8))
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _add_divider(parent: Control, y: float) -> void:
	var divider := ColorRect.new()
	divider.position = Vector2(26, y)
	divider.size = Vector2(468, 1)
	divider.color = Color("#5d4c67")
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.z_index = 3
	parent.add_child(divider)


func _style(fill: Color, border: Color, width: int, radius: int) -> StyleBox:
	return UXTheme.panel(fill, border, width, radius)
