extends Control
class_name CampaignModeSelectionScreen

signal mode_selected(mode_id: String)
signal canceled

const CampaignModeServiceScript = preload("res://scripts/systems/campaign/CampaignModeService.gd")
const UXTheme = preload("res://scripts/ui/UIUXTheme.gd")
const UIFontScript = preload("res://scripts/ui/UIFont.gd")
const DESIGN_SIZE := Vector2(1920, 1080)
const MODE_RECTS := {
	"front_chronicle": Rect2(176, 224, 748, 624),
	"council_season": Rect2(996, 224, 748, 624)
}

var profile: Dictionary = {}
var catalog: Dictionary = {}
var cycle_index := 1
var allow_cancel := true
var content_root: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_fit_design_canvas)
	if content_root == null:
		_build()
	call_deferred("_fit_design_canvas")


func setup(profile_value: Dictionary, catalog_value: Dictionary, current_cycle: int, cancel_enabled: bool = true) -> void:
	profile = CampaignModeServiceScript.normalize_profile(profile_value)
	catalog = catalog_value.duplicate(true)
	cycle_index = maxi(1, current_cycle)
	allow_cancel = cancel_enabled
	if is_node_ready():
		_build()


func layout_rects_for_viewport(viewport_size: Vector2) -> Dictionary:
	var factor := minf(viewport_size.x / DESIGN_SIZE.x, viewport_size.y / DESIGN_SIZE.y)
	var offset := (viewport_size - DESIGN_SIZE * factor) * 0.5
	var result := {}
	for mode_id in MODE_RECTS:
		var source: Rect2 = MODE_RECTS[mode_id]
		result[mode_id] = Rect2(offset + source.position * factor, source.size * factor)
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
	backdrop.name = "CampaignModeBackdrop"
	backdrop.size = DESIGN_SIZE
	backdrop.texture = load("res://assets/ui/onboarding/scenes/scene_demon_castle_dialogue.png")
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(backdrop)
	var shade := ColorRect.new()
	shade.size = DESIGN_SIZE
	shade.color = Color("#07040ce8")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(shade)

	_add_label(content_root, _loc("다음 30일 모드 선택", "Choose Your Next 30 Days", "选择下个30天模式"), Rect2(176, 62, 1568, 66), 44, Color("#fff3d2"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_label(content_root, _loc("%d회차 · 전선 연대기 또는 마왕 의회 중 하나를 고르세요.", "Cycle %d · Pick Front Chronicle or Demon Council.", "第%d周目 · 请选择前线编年史或魔王议会。") % cycle_index, Rect2(180, 138, 1560, 44), 20, Color("#c9bfd2"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)

	_build_mode(
		CampaignModeServiceScript.FRONT_MODE_ID,
		_loc("기존 전선과 심장", "Existing Fronts & Castle Heart", "现有前线与城之心"),
		[
			_loc("레온·셀렌·로만 전선", "Leon · Selen · Roman Fronts", "里昂·塞伦·罗曼前线"),
			_loc("마왕성 심장과 합동기", "Castle Heart & Duo Links", "魔王城之心与合击技"),
			_loc("DAY 4부터 진행", "Starts on DAY 4", "从第4天开始")
		]
	)
	_build_mode(
		CampaignModeServiceScript.COUNCIL_MODE_ID,
		_loc("지역과 표결의 새 회차", "Regions & Council Votes", "区域与议会表决"),
		[
			_loc("5개 지역 중 3개 선택", "Choose 3 of 5 Regions", "5个区域中选3个"),
			_loc("전초기지·확장 구역·왕관", "Outpost · Expansion · Crown", "前哨·扩建区·王冠"),
			_loc("DAY 1부터 진행", "Starts on DAY 1", "从第1天开始")
		]
	)

	var cancel_h := 72.0 if UISettings.is_touch_ui() else 64.0
	var cancel_label := _loc("뒤로가기", "Back", "返回") if UISettings.is_mobile_input() else _loc("뒤로가기 · ESC", "Back · ESC", "返回 · ESC")
	var cancel_button := _add_button(content_root, cancel_label, Rect2(740, 912, 440, cancel_h), Callable(self, "_cancel"), false)
	cancel_button.name = "CampaignModeCancelButton"
	cancel_button.visible = allow_cancel

	modulate.a = 0.0
	content_root.position.y = 12.0
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 1.0, 0.2)
	tween.tween_property(content_root, "position:y", 0.0, 0.22)
	_fit_design_canvas()


func _loc(ko: String, en: String, zh: String) -> String:
	return zh if LanguageSettings.locale == "zh_CN" else en if LanguageSettings.locale == "en" else ko


func _build_mode(mode_id: String, kicker: String, features: Array[String]) -> void:
	var definition: Dictionary = catalog.get(mode_id, {})
	var reason := CampaignModeServiceScript.lock_reason(profile, mode_id, catalog)
	var locked := reason != ""
	var rect: Rect2 = MODE_RECTS[mode_id]
	var accent := Color(str(definition.get("accent", "#d6aa4f")))
	var button := Button.new()
	button.name = "CampaignModeButton_%s" % mode_id
	button.position = rect.position
	button.size = rect.size
	button.clip_contents = true
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.text = ""
	button.disabled = locked
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_stylebox_override("normal", _style(Color("#17101ff2"), accent.darkened(0.2), 2, 14))
	button.add_theme_stylebox_override("hover", _style(Color("#281a35f8"), accent.lightened(0.18), 4, 14))
	button.add_theme_stylebox_override("pressed", _style(Color("#0d0913fa"), Color("#fff0b0"), 4, 14))
	button.add_theme_stylebox_override("disabled", _style(Color("#100d16ec"), Color("#55465e"), 2, 14))
	button.pressed.connect(_choose_mode.bind(mode_id))
	button.tooltip_text = LanguageSettings.ui_text(reason if locked else str(definition.get("summary", "")))
	content_root.add_child(button)

	var body := VBoxContainer.new()
	body.name = "ModeCardBody_%s" % mode_id
	body.position = Vector2(38, 28)
	body.size = Vector2(rect.size.x - 76, rect.size.y - 56)
	body.clip_contents = true
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 10)
	button.add_child(body)

	var state_text := _loc("잠김", "Locked", "未解锁") if locked else _loc("선택 가능", "Available", "可选")
	_add_flow_label(body, state_text, 18, Color("#81768a") if locked else accent.lightened(0.18), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_flow_label(body, LanguageSettings.ui_text(str(definition.get("display_name", mode_id))), 34, Color("#938b99") if locked else Color("#fff6df"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_flow_label(body, kicker, 20, Color("#aaa1ae") if locked else accent, HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_flow_label(body, LanguageSettings.ui_text(str(definition.get("summary", ""))), 18, Color("#918996") if locked else Color("#d8d0df"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(rect.size.x - 76, 1)
	divider.color = Color("#5d4c67")
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(divider)

	for feature in features:
		_add_flow_label(body, "• %s" % feature, 18, Color("#88808d") if locked else Color("#e5dce8"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(spacer)

	var footer := LanguageSettings.ui_text(reason) if locked else _loc("이 모드로 시작", "Start this mode", "以此模式开始")
	_add_flow_label(body, footer, 18, Color("#786f80") if locked else accent.lightened(0.2), HORIZONTAL_ALIGNMENT_CENTER, UIFontScript.ROLE_EMPHASIS)


func _add_flow_label(parent: Control, text_value: String, font_size: int, color: Color, alignment: HorizontalAlignment, role: String) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_override("font", UIFontScript.font_for_role(role))
	label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(maxi(18, font_size)))
	label.add_theme_color_override("font_color", color)
	label.tooltip_text = label.text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _choose_mode(mode_id: String) -> void:
	mode_selected.emit(mode_id)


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
	label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(maxi(20, font_size)))
	label.add_theme_color_override("font_color", color)
	label.tooltip_text = label.text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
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


func _style(fill: Color, border: Color, width: int, radius: int) -> StyleBox:
	return UXTheme.panel(fill, border, width, radius)
