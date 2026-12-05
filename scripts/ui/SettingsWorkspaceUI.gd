extends "res://scripts/ui/MonsterWorkspaceUI.gd"

func build_settings() -> void:
	_background()
	root.ui_layer.get_node("MonsterCastleBackground").name = "SettingsCastleBackground"
	var shell := kit_panel(Rect2(144,44,1632,1000),"SettingsWorkspace")
	_glass(shell,0.82)
	var heading := kit_copy(shell,LanguageSettings.text("settings.title"),Rect2(700,14,660,100),42,GOLD,"SettingsHeading")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kit_copy(shell,"v"+str(ProjectSettings.get_setting("application/config/version","")),Rect2(1400,18,200,44),24,MUTED,"SettingsInstalledVersionLabel")
	var difficulty_id: String = GameState.difficulty
	if root.settings_return_screen == "title":
		difficulty_id = str(root.settings_profile_envelope.get("active_run", {}).get("legacy_payload", root.settings_profile_envelope.get("payload", {})).get("game_state", {}).get("difficulty", "normal"))
	var difficulty_label := kit_copy(shell,GameState.Difficulty.current(difficulty_id,LanguageSettings.locale),Rect2(44,14,400,64),24,MUTED,"SettingsDifficultyLabel")
	difficulty_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	if root.settings_return_screen in ["management","result","monster"]:
		preload("res://scripts/ui/DifficultyFeaturesUI.gd").lower_buttons(root,shell,Vector2(44,84))
	var navigation := Control.new()
	navigation.position = Vector2(28,158); navigation.size = Vector2(1576,160)
	shell.add_child(navigation)
	root._build_settings_navigation(navigation)
	var pane := kit_panel(Rect2(172,376,930,514),"SettingsFieldsPanel")
	_glass(pane,0.74)
	var scroll := ScrollContainer.new()
	scroll.name = "SettingsFieldsScroll"
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	pane.add_child(scroll)
	var content := Control.new()
	content.name = "SettingsFields"
	content.custom_minimum_size = Vector2(930,1142 if root.settings_category=="combat" else (840 if root.settings_category in ["general","accessibility","display"] else 710))
	scroll.add_child(content)
	match root.settings_category:
		"audio": root._build_settings_audio_category(content)
		"display": root._build_settings_display_category(content)
		"combat": root._build_settings_combat_category(content)
		"accessibility": root._build_settings_accessibility_category(content)
		_: root._build_settings_general_category(content)
	_style_fields(content)
	_fit_field_cards(content)
	_fit_field_cards.call_deferred(content)
	var preview := kit_panel(Rect2(1126,376,622,514),"SettingsPreviewPanel")
	_glass(preview,0.72)
	root._build_settings_preview(preview)
	kit_button(shell,LanguageSettings.text("settings.action.reset_category"),Rect2(28,860,310,64),Callable(root,"_reset_settings_category"),"ResetSettingsCategoryButton","utility","reset")
	kit_button(shell,loc("게임 메뉴","Game menu","游戏菜单"),Rect2(354,860,256,64),Callable(root.continuity,"settings_menu"),"SettingsGameMenuButton","utility","menu")
	kit_button(shell,LanguageSettings.text("settings.action.cancel"),Rect2(1030,860,270,64),Callable(root,"_cancel_settings_changes"),"CancelSettingsButton","utility","close")
	kit_button(shell,LanguageSettings.text("settings.action.apply"),Rect2(1322,860,282,64),Callable(root,"_apply_settings_changes"),"ApplySettingsButton","primary","check")
	if root.settings_write_failed:
		kit_copy(shell,loc("설정 저장 실패 · 다시 적용하거나 취소하세요.","Save failed · retry Apply or Cancel.","设置保存失败，请重试应用或取消。"),Rect2(28,858,1576,52),24,Color("#ffaaa4"),"SettingsWriteFailure")

func category(parent: Control, title: String, id: String, index: int, icon: String) -> void:
	var active: bool = root.settings_category == id
	var button := kit_button(parent,title,Rect2(index*318,0,304,116),Callable(root,"_select_settings_category").bind(id),"SettingsCategory_"+id,"primary" if active else "utility",icon)
	button.set_meta("kit_button_height",ManagementKit.Tokens.TAB_HEIGHT)
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width",32)
	button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(24))
	button._sync_surface()
	button.size = Vector2(304,116)
	preload("res://scripts/ui/FontReadability.gd").apply(button)
	button.set_meta("kit_selected",active)
	button.surface.sync(button)

func field_card(parent: Control, y: float, height: float, icon_id: String = "") -> void:
	var pane := Panel.new()
	pane.position = Vector2(22,y-18); pane.size = Vector2(886,height)
	pane.set_meta("settings_field_card",true)
	pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075,0.045,0.115,0.80)
	style.border_color = Color(0.47,0.35,0.55,0.8)
	style.set_border_width_all(1); style.set_corner_radius_all(18)
	pane.add_theme_stylebox_override("panel",style)
	parent.add_child(pane); parent.move_child(pane,0)
	if icon_id != "":
		var icon := ManagementKit.image(icon_id,32)
		icon.name = "SettingsRowIcon_"+str(int(y))
		icon.position = Vector2(38,y)
		icon.size = Vector2(32,32)
		parent.add_child(icon)
		for child in parent.get_children():
			if child is Label and absf(child.position.y-y)<10 and child.position.x<90:
				child.position.x = 84
				child.size.x -= 44
			elif child is CheckBox and absf(child.position.y-y)<10:
				child.position.x = 84
				child.size.x -= 44

func _fit_field_cards(parent: Control) -> void:
	if not is_instance_valid(parent): return
	var passes: int = parent.get_meta("readable_fields_passes",0)
	if passes>=2: return
	parent.set_meta("readable_fields_passes",passes+1)
	var origins: Dictionary = parent.get_meta("readable_field_origins",{})
	if origins.is_empty():
		for child in parent.get_children():
			if child is Control: origins[child.get_instance_id()] = child.position
		parent.set_meta("readable_field_origins",origins)
	else:
		for child in parent.get_children():
			if child is Control and origins.has(child.get_instance_id()): child.position = origins[child.get_instance_id()]
	preload("res://scripts/ui/FontReadability.gd").apply(parent)
	var cards: Array = []
	for child in parent.get_children():
		if child is Panel and child.has_meta("settings_field_card"): cards.append(child)
	cards.sort_custom(func(a,b): return a.position.y<b.position.y)
	var cursor := 0.0
	var first_top: float = Vector2(origins[cards[0].get_instance_id()]).y if not cards.is_empty() else INF
	for child in parent.get_children():
		if child is Label and child.position.y<first_top:
			child.position.y = maxf(child.position.y,cursor)
			cursor = child.position.y+child.size.y+12
	for index in cards.size():
		var pane: Panel = cards[index]
		var old_top: float = Vector2(origins[pane.get_instance_id()]).y
		var next_top: float = Vector2(origins[cards[index+1].get_instance_id()]).y if index+1<cards.size() else INF
		var items: Array = []
		for child in parent.get_children():
			if child is Control and not child is Panel:
				var original_y: float = Vector2(origins[child.get_instance_id()]).y
				if original_y>=old_top and original_y<next_top: items.append(child)
		items.sort_custom(func(a,b): return Vector2(origins[a.get_instance_id()]).y<Vector2(origins[b.get_instance_id()]).y)
		pane.position.y = maxf(old_top,cursor+8)
		var row_top := -INF
		var row_y := pane.position.y+18
		var row_bottom := row_y
		for child in items:
			var y: float = Vector2(origins[child.get_instance_id()]).y
			if y>row_top+24:
				row_y = maxf(pane.position.y+18+y-old_top,row_bottom+14)
				row_top = y
			child.position.y = row_y+maxf(0,y-row_top)
			row_bottom = maxf(row_bottom,child.position.y+child.size.y)
		pane.size.y = row_bottom-pane.position.y+18
		cursor = pane.position.y+pane.size.y+16
	parent.custom_minimum_size.y = maxf(parent.custom_minimum_size.y,cursor+18)

func _style_fields(node: Node) -> void:
	if node is BaseButton or node is Range:
		node.theme = kit_theme()
		for key in ["normal","hover","pressed","hover_pressed","disabled","focus","slider","grabber_area","grabber_area_highlight"]:
			node.remove_theme_stylebox_override(key)
		for key in ["arrow","grabber","grabber_highlight","grabber_disabled"]: node.remove_theme_icon_override(key)
		node.set_meta("uiux_external_button",true)
		if node is OptionButton:
			node.get_popup().theme = kit_theme()
		elif node is HSlider:
			for key in ["slider","grabber_area","grabber_area_highlight"]:
				var bar := kit_theme().get_stylebox(key,"HSlider").duplicate() as StyleBox
				bar.content_margin_top = 6; bar.content_margin_bottom = 6
				node.add_theme_stylebox_override(key,bar)
		elif node is Button and not node is CheckBox:
			node.theme_type_variation = "KitPrimary" if node.get_meta("ui_button_grade","")=="primary" else "Button"
	for child in node.get_children(): _style_fields(child)
