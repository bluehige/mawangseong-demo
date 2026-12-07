extends Control
class_name FrontSelectionScreen

signal front_selected(front_id: String)
signal invitation_selected(front_id: String)
signal front_rotation_changed(enabled: bool)
signal canceled

const FrontCampaignServiceScript = preload("res://scripts/systems/fronts/FrontCampaignService.gd")
const UXTheme = preload("res://scripts/ui/UIUXTheme.gd")
const UIFontScript = preload("res://scripts/ui/UIFont.gd")
const FRONT_ART_SHEET := preload("res://assets/ui/fronts/front_chronicle_sheet.png")
const DESIGN_SIZE := Vector2(1920, 1080)
const CARD_ORDER := [
	FrontCampaignServiceScript.HERO_FRONT_ID,
	FrontCampaignServiceScript.HOLY_FRONT_ID,
	FrontCampaignServiceScript.GUILD_FRONT_ID
]
const CARD_RECTS := {
	"front_hero_oath": Rect2(132, 300, 520, 576),
	"front_holy_purification": Rect2(700, 300, 520, 576),
	"front_guild_repossession": Rect2(1268, 300, 520, 576)
}
const RIVAL_NAMES := {"leon": "레온", "selen": "셀렌", "roman": "로만"}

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
	profile = FrontCampaignServiceScript.reconcile_unlocks(profile_value, catalog_value)
	catalog = catalog_value.duplicate(true)
	cycle_index = maxi(1, current_cycle)
	allow_cancel = cancel_enabled
	if is_node_ready():
		_build()


func layout_rects_for_viewport(viewport_size: Vector2) -> Dictionary:
	var factor := minf(viewport_size.x / DESIGN_SIZE.x, viewport_size.y / DESIGN_SIZE.y)
	var offset := (viewport_size - DESIGN_SIZE * factor) * 0.5
	var result: Dictionary = {}
	for front_id in CARD_RECTS.keys():
		var source: Rect2 = CARD_RECTS[front_id]
		result[front_id] = Rect2(offset + source.position * factor, source.size * factor)
	return result


func _build() -> void:
	if content_root != null and is_instance_valid(content_root):
		content_root.queue_free()
	content_root = Control.new()
	content_root.name = "DesignCanvas"
	content_root.position = Vector2.ZERO
	content_root.size = DESIGN_SIZE
	content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(content_root)

	var backdrop := TextureRect.new()
	backdrop.name = "FrontSelectionBackdrop"
	backdrop.position = Vector2.ZERO
	backdrop.size = DESIGN_SIZE
	backdrop.texture = load("res://assets/ui/onboarding/scenes/scene_demon_castle_dialogue.png")
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(backdrop)

	var shade := ColorRect.new()
	shade.position = Vector2.ZERO
	shade.size = DESIGN_SIZE
	shade.color = Color("#07040cdd")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(shade)

	_add_label(content_root, _loc("작전 전선 선택", "Choose Operation Front", "选择作战前线"), Rect2(132, 44, 1180, 62), 42, Color("#fff3d2"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_label(content_root, _loc("%d회차 · 이번 30일 동안 맞설 전선을 고르세요.", "Cycle %d · Pick the front for this 30-day run.", "第%d周目 · 选择本次30天战役面对的前线。") % cycle_index, Rect2(134, 112, 1180, 42), 20, Color("#c9bfd2"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)
	var rotation_unlocked := bool(profile.get("front_rotation_unlocked", false))
	var rotation_enabled := rotation_unlocked and bool(profile.get("front_rotation_enabled", false))
	var rotation_text := _loc("전선 순환 · 잠김", "Front Rotation · Locked", "前线轮换 · 未解锁")
	if rotation_unlocked:
		rotation_text = _loc("전선 순환 · 켜짐", "Front Rotation · On", "前线轮换 · 开启") if rotation_enabled else _loc("전선 순환 · 꺼짐 (기본)", "Front Rotation · Off (Default)", "前线轮换 · 关闭（默认）")
	var rot_h := 72.0 if UISettings.is_touch_ui() else 56.0
	var rotation_button := _add_button(content_root, rotation_text, Rect2(1368, 56, 420, rot_h), Callable(self, "_toggle_front_rotation"), not rotation_unlocked)
	rotation_button.name = "FrontRotationButton"
	rotation_button.tooltip_text = _loc("E16 대휴전 엔딩 보상입니다. 켜면 다음 회차 전선이 순환합니다.", "E16 Armistice reward. When enabled, fronts rotate on future cycles.", "E16大休战结局奖励。开启后下周目前线将轮换。") if rotation_unlocked else _loc("E16 대휴전 엔딩을 보면 해금됩니다.", "Unlocked by reaching ending E16.", "达成结局E16后解锁。")

	_build_invitation_strip()
	for front_id in CARD_ORDER:
		_build_front_card(front_id)

	var cancel_h := 72.0 if UISettings.is_touch_ui() else 64.0
	var cancel_label := _loc("나중에 선택", "Decide later", "稍后再选") if UISettings.is_mobile_input() else _loc("나중에 선택 · ESC", "Decide later · ESC", "稍后再选 · ESC")
	var cancel_button := _add_button(content_root, cancel_label, Rect2(740, 926, 440, cancel_h), Callable(self, "_cancel"), false)
	cancel_button.name = "FrontSelectionCancelButton"
	cancel_button.visible = allow_cancel

	modulate.a = 0.0
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 1.0, 0.18)
	_fit_design_canvas()


func _loc(ko: String, en: String, zh: String) -> String:
	return zh if LanguageSettings.locale == "zh_CN" else en if LanguageSettings.locale == "en" else ko


func _rival_name(rival_id: String) -> String:
	match rival_id:
		"leon": return _loc("레온", "Leon", "里昂")
		"selen": return _loc("셀렌", "Selen", "塞伦")
		"roman": return _loc("로만", "Roman", "罗曼")
		_: return LanguageSettings.ui_text(str(RIVAL_NAMES.get(rival_id, rival_id)))


func _build_invitation_strip() -> void:
	var required := FrontCampaignServiceScript.invitation_required(profile, catalog)
	if not required:
		return
	var strip := Panel.new()
	strip.name = "InvitationStrip"
	strip.position = Vector2(132, 168)
	strip.size = Vector2(1656, 108)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_theme_stylebox_override("panel", _style(Color("#1d1328ee"), Color("#9b6a27"), 2, 10))
	content_root.add_child(strip)
	var text := _loc("첫 진입 초대장 · 원하는 대체 전선 하나를 바로 해금하세요.", "First-entry invitation · Unlock one alternate front right away.", "首次进入邀请函 · 立即解锁一条替代前线。")
	_add_label(strip, text, Rect2(28, 16, 940, 76), 19, Color("#f4e7d2"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	var holy := _add_button(strip, _loc("성광 초대장", "Holy Invitation", "圣光邀请函"), Rect2(1000, 18, 300, 72), Callable(self, "_choose_invitation").bind(FrontCampaignServiceScript.HOLY_FRONT_ID), false)
	holy.name = "HolyInvitationButton"
	var guild := _add_button(strip, _loc("길드 소환장", "Guild Summons", "公会召唤函"), Rect2(1324, 18, 300, 72), Callable(self, "_choose_invitation").bind(FrontCampaignServiceScript.GUILD_FRONT_ID), false)
	guild.name = "GuildInvitationButton"


func _build_front_card(front_id: String) -> void:
	var definition: Dictionary = catalog.get(front_id, {})
	var lock_reason := FrontCampaignServiceScript.lock_reason(profile, front_id, catalog)
	var locked := lock_reason != ""
	var card := Button.new()
	card.name = "FrontCardButton_%s" % front_id
	var rect: Rect2 = CARD_RECTS[front_id]
	card.position = rect.position
	card.size = rect.size
	card.clip_contents = true
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.text = ""
	card.disabled = locked
	card.focus_mode = Control.FOCUS_ALL
	var accent := Color("#8f64ad") if locked else Color("#d3a84b")
	var normal_color := Color("#15101ddf") if locked else Color("#1a1124f2")
	card.add_theme_stylebox_override("normal", _style(normal_color, accent, 2, 12))
	card.add_theme_stylebox_override("hover", _style(Color("#2b1b39f5"), Color("#ffd36a"), 3, 12))
	card.add_theme_stylebox_override("pressed", _style(Color("#100a16f8"), Color("#fff0b0"), 3, 12))
	card.add_theme_stylebox_override("disabled", _style(Color("#100d16e8"), Color("#55465e"), 2, 12))
	card.pressed.connect(_choose_front.bind(front_id))
	content_root.add_child(card)
	var art_index := CARD_ORDER.find(front_id)
	var emblem := TextureRect.new()
	emblem.name = "FrontEmblem_%s" % front_id
	emblem.position = Vector2(394, 16)
	emblem.size = Vector2(104, 104)
	emblem.texture = _sheet_cell(FRONT_ART_SHEET, Vector2i(art_index, 0), Vector2i(4, 3))
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.material = _chroma_material()
	emblem.modulate.a = 0.78 if not locked else 0.28
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(emblem)
	var rival_art := TextureRect.new()
	rival_art.name = "RivalCrest_%s" % front_id
	rival_art.position = Vector2(332, 54)
	rival_art.size = Vector2(56, 56)
	rival_art.texture = _sheet_cell(FRONT_ART_SHEET, Vector2i(art_index, 1), Vector2i(4, 3))
	rival_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rival_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rival_art.material = _chroma_material()
	rival_art.modulate.a = 0.84 if not locked else 0.28
	rival_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(rival_art)

	var state_text := _loc("잠김", "Locked", "未解锁") if locked else _loc("선택 가능", "Available", "可选")
	var state_color := Color("#81768a") if locked else Color("#ffd36a")
	_add_label(card, state_text, Rect2(28, 18, 298, 26), 16, state_color, HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_label(card, LanguageSettings.ui_text(str(definition.get("display_name", front_id))), Rect2(28, 48, 298, 86), 24, Color("#938b99") if locked else Color("#fff6df"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_divider(card, 144)

	var body := VBoxContainer.new()
	body.name = "FrontCardBody_%s" % front_id
	body.position = Vector2(28, 150)
	body.size = Vector2(464, 414)
	body.clip_contents = true
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 4)
	card.add_child(body)

	_add_flow_label(body, LanguageSettings.ui_text(str(definition.get("summary", ""))), 15, Color("#918996") if locked else Color("#d8d0df"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)
	var rival_id := str(definition.get("final_rival_id", ""))
	_add_flow_label(body, "%s · %s" % [_loc("최종 라이벌", "Final Rival", "最终劲敌"), _rival_name(rival_id)], 16, Color("#b2aab7") if locked else Color("#f2d38b"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)

	var mid_div := ColorRect.new()
	mid_div.custom_minimum_size = Vector2(464, 1)
	mid_div.color = Color("#5d4c67")
	mid_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(mid_div)

	_add_flow_label(body, _loc("주요 위험", "Key Threats", "主要威胁"), 15, Color("#a899b2"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_flow_label(body, _join_labels(definition.get("danger_goals", [])), 15, Color("#aaa1ae") if locked else Color("#e5dce8"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)
	_add_flow_label(body, _loc("추천 역할", "Recommended Roles", "推荐定位"), 15, Color("#a899b2"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_EMPHASIS)
	_add_flow_label(body, _join_labels(definition.get("recommended_role_tags", [])), 15, Color("#aaa1ae") if locked else Color("#d7b3f0"), HORIZONTAL_ALIGNMENT_LEFT, UIFontScript.ROLE_BODY)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(spacer)

	var footer := LanguageSettings.ui_text(lock_reason) if locked else _loc("이 전선으로 시작", "Start this front", "以此前线开始")
	_add_flow_label(body, footer, 15, Color("#786f80") if locked else Color("#ffd36a"), HORIZONTAL_ALIGNMENT_CENTER, UIFontScript.ROLE_EMPHASIS)


func _add_flow_label(parent: Control, text_value: String, font_size: int, color: Color, alignment: HorizontalAlignment, role: String) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_override("font", UIFontScript.font_for_role(role))
	label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(maxi(15, font_size)))
	label.add_theme_color_override("font_color", color)
	label.tooltip_text = label.text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _choose_front(front_id: String) -> void:
	front_selected.emit(front_id)


func _choose_invitation(front_id: String) -> void:
	invitation_selected.emit(front_id)


func _toggle_front_rotation() -> void:
	if not bool(profile.get("front_rotation_unlocked", false)):
		return
	front_rotation_changed.emit(not bool(profile.get("front_rotation_enabled", false)))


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
	divider.position = Vector2(30, y)
	divider.size = Vector2(460, 1)
	divider.color = Color("#5d4c67")
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(divider)


func _style(fill: Color, border: Color, width: int, radius: int) -> StyleBox:
	return UXTheme.panel(fill, border, width, radius)


func _sheet_cell(sheet: Texture2D, cell: Vector2i, grid: Vector2i) -> AtlasTexture:
	var cell_size := Vector2(sheet.get_width() / float(grid.x), sheet.get_height() / float(grid.y))
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(Vector2(cell) * cell_size, cell_size)
	return atlas


func _chroma_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = "shader_type canvas_item; void fragment(){ vec4 c=texture(TEXTURE,UV); float m=min(c.r,c.b)-c.g; float balance=1.0-smoothstep(0.10,0.32,abs(c.r-c.b)); float k=smoothstep(0.10,0.34,m)*balance; c.a*=1.0-k; COLOR=c; }"
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _join_labels(values) -> String:
	if not (values is Array):
		return "-"
	var labels: Array[String] = []
	for value in values:
		labels.append(LanguageSettings.ui_text(str(value)))
	return "  ·  ".join(labels) if not labels.is_empty() else "-"
