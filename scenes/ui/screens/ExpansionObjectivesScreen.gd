extends Control
signal closed
signal move_requested(room_id: String)

const UXTheme = preload("res://scripts/ui/UIUXTheme.gd")
const DESIGN_SIZE := Vector2(1920, 1080)

var state: Dictionary = {}
var modules: Dictionary = {}
var content_root: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_fit_design_canvas)

func setup(value: Dictionary, catalog: Dictionary) -> void:
	state = value.duplicate(true); modules = catalog
	add_theme_font_override("font",preload("res://assets/fonts/NotoSansCJKkr-Regular.otf"))
	_build()

func l(ko: String, en: String, zh: String) -> String:
	return zh if LanguageSettings.locale == "zh_CN" else en if LanguageSettings.locale == "en" else ko

func _build() -> void:
	if is_instance_valid(content_root):
		remove_child(content_root)
		content_root.queue_free()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content_root = Control.new()
	content_root.name = "DesignCanvas"
	content_root.size = DESIGN_SIZE
	content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(content_root)

	var bg := ColorRect.new()
	bg.color = Color("#100c16")
	bg.size = DESIGN_SIZE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(bg)

	var panel := Panel.new()
	panel.name = "ObjectivesPanel"
	panel.position = Vector2(160, 64)
	panel.size = Vector2(1600, 952)
	panel.add_theme_stylebox_override("panel", UXTheme.panel(UXTheme.INK, UXTheme.GOLD, 2, 14))
	content_root.add_child(panel)

	var header := VBoxContainer.new()
	header.position = Vector2(44, 36)
	header.size = Vector2(1512, 196)
	header.add_theme_constant_override("separation", 12)
	panel.add_child(header)

	var title := Label.new()
	title.text = l("확장 구역 목표", "Expansion objectives", "扩展区域目标")
	title.add_theme_font_size_override("font_size", UISettings.scaled_font_size(38))
	title.add_theme_color_override("font_color", UXTheme.GOLD)
	header.add_child(title)

	var help := Label.new()
	help.text = l("성 등급이 오르면 부지가 넓어집니다. 왕관실과 금고는 같은 1층의 자동 길로 연결됩니다.", "Castle grades expand the plot. The Crown Chamber and vault share automatic first-floor paths.", "城堡升级会扩展地块。王冠室与金库通过同一层的自动道路连接。")
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_font_size_override("font_size", UISettings.scaled_font_size(22))
	help.add_theme_color_override("font_color", UXTheme.PAPER)
	header.add_child(help)

	var status := Label.new()
	status.name = "ObjectivePlacementStatus"
	status.text = l("기존 부지 임시 배치 · 등급 확장 후 새 구역으로 이전", "Temporary placement · relocates after grade expansion", "现有地块临时部署 · 等级扩建后迁入新区域") if bool(state.get("temporary", true)) else l("확장 구역 배치 · 자유 이동·회전 가능", "Expansion placement · move and rotate freely", "扩展区域部署 · 可自由移动、旋转")
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", UISettings.scaled_font_size(22))
	status.add_theme_color_override("font_color", UXTheme.MUTED)
	header.add_child(status)

	var scroll := ScrollContainer.new()
	scroll.name = "ObjectivesScroll"
	scroll.position = Vector2(44, 248)
	scroll.size = Vector2(1512, 572)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	panel.add_child(scroll)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 24)
	scroll.add_child(column)

	for id in ["crown_sanctum", "seal_vault"]:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_style := StyleBoxFlat.new()
		card_style.bg_color = Color("#1a1326")
		card_style.border_color = UXTheme.LINE
		card_style.set_border_width_all(1)
		card_style.set_corner_radius_all(12)
		card_style.content_margin_left = 20
		card_style.content_margin_right = 20
		card_style.content_margin_top = 20
		card_style.content_margin_bottom = 20
		card.add_theme_stylebox_override("panel", card_style)
		column.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 28)
		card.add_child(row)

		var art := TextureRect.new()
		art.custom_minimum_size = Vector2(160, 160)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.name = "ObjectiveArt_" + id
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var path := str(modules.get(id, {}).get("art_states", {}).get("empty" if id == "crown_sanctum" else "normal", ""))
		if ResourceLoader.exists(path):
			art.texture = load(path)
		row.add_child(art)

		var label := Label.new()
		label.custom_minimum_size.x = 580
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(24))
		label.add_theme_color_override("font_color", UXTheme.PAPER)
		label.text = l("왕관실", "Crown Chamber", "王冠室") + " · HP %d" % int(state.get("objective_hp", {}).get(id, 0)) if id == "crown_sanctum" else l("인장 금고 · 경고 3초 / 수거 4초 / 손실 최대 1회", "Seal Vault · 3s warning / 4s channel / one loss per battle", "印章金库 · 警告3秒 / 收取4秒 / 每战最多损失一次")
		row.add_child(label)

		var move := Button.new()
		move.name = "ObjectiveMove_" + id
		move.text = l("배치 이동", "Move placement", "移动部署")
		move.tooltip_text = l("관리 화면에서 목표 방을 이동·회전합니다.", "Move or rotate the objective room in management.", "在管理画面移动、旋转目标房间。")
		move.custom_minimum_size = Vector2(220, 72)
		move.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		move.add_theme_font_size_override("font_size", UISettings.scaled_font_size(24))
		_style_button(move)
		move.disabled = str(state.get("rooms", {}).get(id, "")) != id
		move.pressed.connect(func(): move_requested.emit(id))
		row.add_child(move)

	var back := Button.new()
	back.name = "ExpansionObjectivesBackButton"
	back.text = l("관리로 돌아가기", "Return to management", "返回管理")
	back.position = Vector2(580, 848)
	back.size = Vector2(440, 72)
	back.add_theme_font_size_override("font_size", UISettings.scaled_font_size(26))
	_style_button(back)
	back.pressed.connect(func(): closed.emit())
	panel.add_child(back)
	_fit_design_canvas()

func _style_button(button: Button) -> void:
	for state_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		var border := UXTheme.GOLD if state_name in ["hover", "focus", "pressed"] else UXTheme.LINE
		var fill := Color("#2a1e3c") if state_name == "hover" else (Color("#120d1b") if state_name == "disabled" else UXTheme.INK)
		button.add_theme_stylebox_override(state_name, UXTheme.panel(fill, border, 2 if state_name in ["hover", "focus", "pressed"] else 1, 10))
	button.add_theme_color_override("font_color", UXTheme.PAPER)
	button.add_theme_color_override("font_hover_color", UXTheme.GOLD)
	button.add_theme_color_override("font_disabled_color", UXTheme.MUTED)

func _fit_design_canvas() -> void:
	if not is_instance_valid(content_root) or size.x <= 0.0 or size.y <= 0.0:
		return
	var factor := minf(size.x / DESIGN_SIZE.x, size.y / DESIGN_SIZE.y)
	content_root.scale = Vector2.ONE * factor
	content_root.position = (size - DESIGN_SIZE * factor) * 0.5
