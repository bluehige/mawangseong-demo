extends Panel
## Fixed left-side combat HP monitor (allies & enemies) so unit motion never hides HP.

const PORTRAIT_SHADER := preload("res://scripts/ui/hpbar_portrait.gdshader")
const Presentation := preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
const MAX_POOL := 7
const PANEL_WIDTH := 456.0
const COL_WIDTH := 214.0
const ROW_H := 44.0
const ROW_GAP := 4.0
const ROW_STEP := 48.0
const HEADER_H := 26.0
const FIRST_ROW_Y := 36.0

var battle_ui
var view: Control
var battle
var _font: Font
var _heading_font: Font
var _font_px := 14
var _header_px := 15
var _text_clock := 0.0
var _last_locale := ""
var _visible_rows := MAX_POOL
var _ally_title: Label
var _ally_count: Label
var _enemy_title: Label
var _enemy_count: Label
var _divider: ColorRect
var _ally_rows: Array[Dictionary] = []
var _enemy_rows: Array[Dictionary] = []
var _ghost_by_id: Dictionary = {}
var _prev_ratio_by_id: Dictionary = {}
var _ghost_wait_by_id: Dictionary = {}
var _row_styles: Dictionary = {}


func setup(owner_ui, owner_view: Control, owner_battle) -> void:
	battle_ui = owner_ui
	view = owner_view
	battle = owner_battle
	name = "BattleFixedHPPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_font = view.BODY_FONT
	_heading_font = view.TITLE_FONT
	_font_px = clampi(UISettings.scaled_font_size(13), 13, 17)
	_header_px = clampi(UISettings.scaled_font_size(14), 14, 18)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.065, 0.052, 0.095, 0.86)
	style.border_color = Color("#7d6846")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 2)
	add_theme_stylebox_override("panel", style)

	_build_styles()
	_build_contents()
	_relayout_bounds()
	sync(0.0, true)


func _build_styles() -> void:
	_row_styles["ally"] = _make_row_style(Color(0.10, 0.085, 0.15, 0.90), Color("#46645a"), 1)
	_row_styles["ally_selected"] = _make_row_style(Color(0.18, 0.145, 0.12, 0.96), Color("#ffe28a"), 2)
	_row_styles["ally_down"] = _make_row_style(Color(0.08, 0.07, 0.10, 0.55), Color("#362f3f"), 1)
	_row_styles["enemy"] = _make_row_style(Color(0.13, 0.075, 0.11, 0.90), Color("#6b3b44"), 1)
	_row_styles["enemy_boss"] = _make_row_style(Color(0.18, 0.10, 0.08, 0.95), Color("#e5a94e"), 2)
	_row_styles["summary"] = _make_row_style(Color(0.09, 0.075, 0.13, 0.72), Color("#4a3f59"), 1)


func _make_row_style(bg: Color, border: Color, border_w: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(border_w)
	st.set_corner_radius_all(6)
	return st


func _make_label(parent: Control, rect: Rect2, px: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, heading: bool = false) -> Label:
	var lbl := Label.new()
	lbl.position = rect.position
	lbl.size = rect.size
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	lbl.add_theme_font_override("font", _heading_font if heading else _font)
	lbl.add_theme_font_size_override("font_size", px)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_shadow_color", Color.BLACK)
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	parent.add_child(lbl)
	return lbl


func _build_contents() -> void:
	_ally_title = _make_label(self, Rect2(14, 6, 138, HEADER_H), _header_px, Color("#7ef0b8"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_ally_count = _make_label(self, Rect2(154, 6, 66, HEADER_H), _font_px, Color("#cfead8"), HORIZONTAL_ALIGNMENT_RIGHT, false)
	_enemy_title = _make_label(self, Rect2(236, 6, 138, HEADER_H), _header_px, Color("#ff8f8f"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_enemy_count = _make_label(self, Rect2(376, 6, 66, HEADER_H), _font_px, Color("#f2c8c8"), HORIZONTAL_ALIGNMENT_RIGHT, false)

	_divider = ColorRect.new()
	_divider.position = Vector2(227, 8)
	_divider.size = Vector2(2, 200)
	_divider.color = Color("#4d3f5a")
	_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_divider)

	for i in range(MAX_POOL):
		_ally_rows.append(_create_row("ally", i, 10.0, FIRST_ROW_Y + float(i) * ROW_STEP))
		_enemy_rows.append(_create_row("enemy", i, 232.0, FIRST_ROW_Y + float(i) * ROW_STEP))


func _create_row(faction_tag: String, index: int, x: float, y: float) -> Dictionary:
	var btn := Button.new()
	btn.name = "FixedHPRow_%s_%d" % [faction_tag, index]
	btn.position = Vector2(x, y)
	btn.size = Vector2(COL_WIDTH, ROW_H)
	btn.text = ""
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	for st_key in ["normal", "hover", "pressed", "disabled", "focus"]:
		btn.add_theme_stylebox_override(st_key, _row_styles[faction_tag])
	add_child(btn)

	var portrait := TextureRect.new()
	portrait.position = Vector2(6, 7)
	portrait.size = Vector2(30, 30)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = PORTRAIT_SHADER
	portrait.material = mat
	btn.add_child(portrait)

	var name_lbl := _make_label(btn, Rect2(42, 3, 102, 22), _font_px, Color("#f5ecdc"), HORIZONTAL_ALIGNMENT_LEFT, false)
	var hp_lbl := _make_label(btn, Rect2(146, 3, 62, 22), _font_px, Color("#ded6e8"), HORIZONTAL_ALIGNMENT_RIGHT, false)

	var track := ColorRect.new()
	track.position = Vector2(42, 27)
	track.size = Vector2(166, 11)
	track.color = Color(0.08, 0.06, 0.12, 0.96)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(track)

	var ghost := ColorRect.new()
	ghost.size = Vector2(166, 11)
	ghost.color = Color("#ff9d47")
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(ghost)

	var fill := ColorRect.new()
	fill.size = Vector2(166, 11)
	fill.color = Color("#38d996") if faction_tag == "ally" else Color("#eb4b4b")
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(fill)

	var shield := ColorRect.new()
	shield.size = Vector2(0, 3.0)
	shield.color = Color("#7ce8ff")
	shield.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shield.hide()
	track.add_child(shield)

	var summary_lbl := _make_label(btn, Rect2(8, 10, COL_WIDTH - 16, 24), _font_px, Color("#cbbdd6"), HORIZONTAL_ALIGNMENT_CENTER, false)
	summary_lbl.hide()

	var row := {
		"button": btn,
		"portrait": portrait,
		"name": name_lbl,
		"hp": hp_lbl,
		"track": track,
		"ghost": ghost,
		"fill": fill,
		"shield": shield,
		"summary": summary_lbl,
		"unit": null,
		"style_key": faction_tag,
		"last_name": "",
		"last_hp": "",
		"last_summary": "",
	}
	btn.pressed.connect(func() -> void: _on_row_pressed(row))
	return row


func _on_row_pressed(row: Dictionary) -> void:
	if battle_ui == null or battle == null or not battle.running:
		return
	var unit = row.get("unit")
	if not is_instance_valid(unit) or not unit.is_alive():
		return
	if str(unit.faction) == "monster":
		battle_ui.select_unit(unit)
		battle_ui.refresh()
	elif str(unit.faction) == "enemy" and battle_ui.pending_command == "focus_attack":
		if battle.issue_command("focus_attack", unit.position, unit):
			battle_ui.show_command_notice("focus_attack")
		battle_ui.cancel_command()


func _relayout_bounds() -> void:
	if battle_ui == null or not is_instance_valid(view):
		return
	var top_y := 326.0
	if is_instance_valid(battle_ui.health_status):
		var hs_h := maxf(32.0, battle_ui.health_status.get_combined_minimum_size().y)
		top_y = maxf(320.0, battle_ui.health_status.position.y + hs_h + 8.0)
	var bottom_limit := 740.0
	if is_instance_valid(battle_ui.power_bar):
		bottom_limit = minf(bottom_limit, battle_ui.power_bar.position.y - 10.0)
	elif is_instance_valid(battle_ui.bar):
		bottom_limit = minf(bottom_limit, battle_ui.bar.position.y - 10.0)
	if is_instance_valid(battle_ui.heart_panel) and battle_ui.heart_panel.visible:
		bottom_limit = minf(bottom_limit, battle_ui.heart_panel.position.y - 10.0)
	var max_avail := clampf(bottom_limit - top_y, 176.0, 390.0)
	_visible_rows = clampi(int(floor((max_avail - FIRST_ROW_Y - 4.0) / ROW_STEP)), 3, MAX_POOL)
	var panel_h := FIRST_ROW_Y + float(_visible_rows) * ROW_STEP + 4.0
	position = Vector2(16.0, top_y)
	size = Vector2(PANEL_WIDTH, panel_h)
	_divider.size.y = maxf(40.0, panel_h - 16.0)
	view.ui_rects["battle_vitals"] = Rect2(position * view.ui_unit, size * view.ui_unit)


func sync(delta: float, force: bool = false) -> void:
	if battle == null or not is_instance_valid(battle.root):
		return
	_relayout_bounds()
	if _last_locale != LanguageSettings.locale or force:
		_last_locale = LanguageSettings.locale
		_ally_title.text = battle_ui.words("아군", "Allies", "我方")
		_enemy_title.text = battle_ui.words("적군", "Enemies", "敌方")

	var allies: Array = battle.root.monster_units
	var alive_allies := 0
	for a in allies:
		if is_instance_valid(a) and a.is_alive():
			alive_allies += 1

	var alive_enemies: Array = []
	for e in battle.root.enemy_units:
		if is_instance_valid(e) and e.is_alive():
			alive_enemies.append(e)
	# Keep boss enemies first while preserving stable spawn order among normal enemies.
	var bosses: Array = []
	var normals: Array = []
	for e in alive_enemies:
		if e.unit_id in Presentation.BOSSES:
			bosses.append(e)
		else:
			normals.append(e)
	var ordered_enemies: Array = bosses + normals

	_text_clock += delta
	var refresh_text := force or _text_clock >= 0.1
	if refresh_text:
		_text_clock = 0.0
		_ally_count.text = "%d/%d" % [alive_allies, allies.size()]
		_enemy_count.text = "%d" % ordered_enemies.size()

	_sync_column(_ally_rows, allies, "ally", delta, refresh_text)
	_sync_column(_enemy_rows, ordered_enemies, "enemy", delta, refresh_text)


func _sync_column(rows: Array[Dictionary], units: Array, faction_tag: String, delta: float, refresh_text: bool) -> void:
	var total := units.size()
	var overflow := maxi(0, total - _visible_rows)
	var display_slots := _visible_rows - 1 if overflow > 0 else mini(total, _visible_rows)
	for i in range(MAX_POOL):
		var row: Dictionary = rows[i]
		var btn: Button = row["button"]
		if i >= _visible_rows:
			btn.visible = false
			row["unit"] = null
			continue
		if overflow > 0 and i == _visible_rows - 1:
			_show_summary_row(row, overflow + 1)
			continue
		if i >= display_slots:
			if faction_tag == "enemy" and total == 0 and i == 0:
				_show_empty_enemy_row(row)
			else:
				btn.visible = false
				row["unit"] = null
			continue
		var unit = units[i]
		if not is_instance_valid(unit):
			btn.visible = false
			row["unit"] = null
			continue
		_show_unit_row(row, unit, faction_tag, delta, refresh_text)


func _show_summary_row(row: Dictionary, extra_count: int) -> void:
	var btn: Button = row["button"]
	btn.visible = true
	btn.disabled = true
	btn.modulate.a = 1.0
	row["unit"] = null
	_set_row_style(row, "summary")
	row["portrait"].hide()
	row["name"].hide()
	row["hp"].hide()
	row["track"].hide()
	var summary_lbl: Label = row["summary"]
	summary_lbl.show()
	var txt: String = battle_ui.words("외 +%d", "+%d more", "另有 +%d") % extra_count
	if row["last_summary"] != txt:
		row["last_summary"] = txt
		summary_lbl.text = txt


func _show_empty_enemy_row(row: Dictionary) -> void:
	var btn: Button = row["button"]
	btn.visible = true
	btn.disabled = true
	btn.modulate.a = 0.72
	row["unit"] = null
	_set_row_style(row, "summary")
	row["portrait"].hide()
	row["name"].hide()
	row["hp"].hide()
	row["track"].hide()
	var summary_lbl: Label = row["summary"]
	summary_lbl.show()
	var txt: String = battle_ui.words("대기 중", "No enemies", "暂无敌人")
	if row["last_summary"] != txt:
		row["last_summary"] = txt
		summary_lbl.text = txt


func _show_unit_row(row: Dictionary, unit: Node, faction_tag: String, delta: float, refresh_text: bool) -> void:
	var btn: Button = row["button"]
	btn.visible = true
	var alive: bool = unit.is_alive()
	btn.disabled = not alive
	btn.modulate.a = 1.0 if alive else 0.45
	row["unit"] = unit
	row["portrait"].show()
	row["name"].show()
	row["hp"].show()
	row["track"].show()
	row["summary"].hide()

	var is_boss: bool = unit.unit_id in Presentation.BOSSES
	var style_key := "ally_selected" if (faction_tag == "ally" and alive and unit.selected) else ("ally_down" if (faction_tag == "ally" and not alive) else ("enemy_boss" if is_boss else faction_tag))
	_set_row_style(row, style_key)

	if is_instance_valid(unit.get("health")) and is_instance_valid(unit.health.portrait) and row["portrait"].texture != unit.health.portrait.texture:
		row["portrait"].texture = unit.health.portrait.texture

	var uid := unit.get_instance_id()
	var ratio := clampf(float(unit.hp) / float(maxi(1, unit.max_hp)), 0.0, 1.0) if alive else 0.0
	var prev: float = float(_prev_ratio_by_id.get(uid, ratio))
	var ghost: float = float(_ghost_by_id.get(uid, ratio))
	var wait: float = float(_ghost_wait_by_id.get(uid, 0.0))
	if ratio < prev:
		ghost = maxf(ghost, prev)
		wait = 0.4
	elif ratio > prev:
		ghost = ratio
		wait = 0.0
	else:
		var rem := maxf(0.0, delta - wait)
		wait = maxf(0.0, wait - delta)
		if wait <= 0.0:
			ghost = move_toward(ghost, ratio, rem * 1.8)
	_prev_ratio_by_id[uid] = ratio
	_ghost_by_id[uid] = ghost
	_ghost_wait_by_id[uid] = wait

	var bar_w := 166.0
	row["fill"].size = Vector2(bar_w * ratio, 11.0)
	row["fill"].color = Color("#38d996") if faction_tag == "ally" else (Color("#f08a24") if is_boss else Color("#eb4b4b"))
	row["ghost"].size = Vector2(bar_w * ghost, 11.0)

	var barrier: int = int(unit.duo_barrier) + (int(unit.patch_plate_barrier) if unit.patch_plate_barrier_timer > 0.0 else 0) + (int(unit.mori_barrier) if unit.mori_barrier_timer > 0.0 else 0)
	if unit.bond_combat != null:
		barrier += int(unit.bond_combat.barrier)
	var shield_ratio := clampf(float(barrier) / float(maxi(1, unit.max_hp)) if barrier > 0 else float(unit.damage_reduction), 0.0, 1.0)
	var show_shield: bool = alive and (barrier > 0 or unit.shield_timer > 0.0)
	row["shield"].visible = show_shield
	row["shield"].size = Vector2(bar_w * shield_ratio, 3.0)

	if refresh_text:
		var raw_name := LanguageSettings.ui_text(str(unit.name_label.text if is_instance_valid(unit.name_label) and unit.name_label.text != "" else unit.display_name))
		if row["last_name"] != raw_name:
			row["last_name"] = raw_name
			row["name"].text = _fit_text(raw_name, 100.0, _font_px)
		var hp_txt := "KO" if not alive else ("%d/%d" % [unit.hp, unit.max_hp])
		if alive and _font.get_string_size(hp_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_px).x > 60.0:
			hp_txt = "%d" % unit.hp
		if row["last_hp"] != hp_txt:
			row["last_hp"] = hp_txt
			row["hp"].text = _fit_text(hp_txt, 60.0, _font_px)


func _set_row_style(row: Dictionary, style_key: String) -> void:
	if row["style_key"] == style_key:
		return
	row["style_key"] = style_key
	var btn: Button = row["button"]
	var st: StyleBoxFlat = _row_styles[style_key]
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		btn.add_theme_stylebox_override(state, st)


func _fit_text(value: String, max_width: float, px: int) -> String:
	if _font == null or value == "":
		return value
	if _font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x <= max_width:
		return value
	var trimmed := value
	while trimmed.length() > 1 and _font.get_string_size(trimmed + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > max_width:
		trimmed = trimmed.substr(0, trimmed.length() - 1)
	return trimmed + "…"
