extends RefCounted
class_name UIKit
const Tokens = preload("res://scripts/ui/kit/UIKitTokens.gd")
const Fonts = preload("res://scripts/ui/UIFont.gd")
const Icons = preload("res://scripts/ui/kit/UIKitIcons.gd")
const THEME_PATH := "res://assets/ui/kit/StyleB.tres"
static var _base_theme: Theme
static var _design_bold: Dictionary={}
static var _scaled_arrow_cache: Dictionary={}

static func design_pixels(role: String) -> int:
	# The existing support path yields 22 (scaled_font_size(22) has a 26 floor).
	return UISettings.scaled_font_size(18 if role=="support" else int(Tokens.DESIGN_FONTS[role]))

static func design_text(node: Control, role: String, color: Color = Color.TRANSPARENT) -> void:
	node.set_meta("design_font_role",role)
	if color.a>0:node.set_meta("design_ink",color)
	var key: String="normal_font_size" if node is RichTextLabel else "font_size"
	node.add_theme_font_size_override(key,design_pixels(role))
	var font_key: String="normal_font" if node is RichTextLabel else "font"
	var font: Font=Fonts.font_for_role(Fonts.ROLE_EMPHASIS if role in ["title","key","section"] else Fonts.ROLE_BODY)
	if LanguageSettings.locale=="zh_CN" and role in ["title","key","section"]:
		if not _design_bold.has("zh_CN"):
			var bold:=FontVariation.new();bold.base_font=font;bold.variation_embolden=.5;_design_bold["zh_CN"]=bold
		font=_design_bold.zh_CN
	node.add_theme_font_override(font_key,font)
	var ink: Color=color if color.a>0 else Tokens.DESIGN_GOLD if role in ["title","section"] else Tokens.DESIGN_MUTED if role=="support" else Tokens.DESIGN_PAPER
	node.add_theme_color_override("default_color" if node is RichTextLabel else "font_color",ink)
	if node is Label:
		node.set_meta("reading_whole_words",true)
		node.autowrap_mode=TextServer.AUTOWRAP_WORD
		node.add_theme_constant_override("line_spacing",ceili(node.get_theme_font("font").get_height(design_pixels(role))*.3))

static func design_tree(node: Node) -> void:
	# Only called on the explicitly revised screen or feature, never the game root.
	if node is Label or node is RichTextLabel or node is Button or node is LineEdit:
		var role: String=str(node.get_meta("design_font_role","body"))
		if not node.has_meta("design_font_role"):
			var id:=str(node.name)
			if id in ["ResultTitle","DifficultyHeading"]:role="title"
			elif id in ["MonsterName","MonsterLevel","PromotionName","CodexIdentity"] or id.begins_with("RosterName_") or id.begins_with("TraitName_") or id.begins_with("ResultRewardValue_") or id.begins_with("PersonalRecordValue_") or id.begins_with("LevelUpTitle_"):role="key"
			elif id.ends_with("Title") or id.ends_with("Heading") or id in ["CareLimit","PromotionCapacity"]:role="section"
			elif id.begins_with("RosterState_") or id in ["MonsterRole","MonsterBond","MonsterDeployment","NicknameLabel","MonsterPersonality","TraitDeferNotice","TraitRespecCost","BondNextEffect","MemoryOrigin","MemorySource","DifficultyLockedHint"] or "Condition" in id or "Hint" in id or id.begins_with("LevelUpExp_") or id.begins_with("PromotionReason"):role="support"
		design_text(node,role,node.get_meta("design_ink",Color.TRANSPARENT))
	for child in node.get_children():design_tree(child)

static func design_button(button: BaseButton, primary: bool = false, skin: String = "glass") -> void:
	button.set_meta("design_primary",primary);button.set_meta("design_button",true)
	button.set_meta("design_skin",skin)
	button.focus_mode=Control.FOCUS_ALL
	if not button.get_meta("design_pad_hooked",false):
		button.set_meta("design_pad_hooked",true)
		button.gui_input.connect(design_pad.bind(button))
		button.focus_exited.connect(design_pad_clear.bind(button))
	if button is Button:design_text(button,"body")
	var navigation: bool=str(button.name).begins_with("MonsterTab_") or str(button.name).begins_with("MonsterScope_") or not button.find_children("RosterName_*","Label",true,false).is_empty()
	button.set_meta("design_navigation_selection",navigation)
	if navigation and button.get_meta("kit_selected",false):
		button.add_theme_color_override("font_color",Tokens.DESIGN_GOLD)
		button.add_theme_color_override("font_pressed_color",Tokens.DESIGN_GOLD)
		button.add_theme_color_override("font_hover_color",Tokens.DESIGN_GOLD)
		button.add_theme_color_override("font_hover_pressed_color",Tokens.DESIGN_GOLD)
		for copy in button.find_children("RosterName_*","Label",true,false):copy.add_theme_color_override("font_color",Tokens.DESIGN_GOLD)
	if button.has_method("_sync_surface") and skin=="glass":
		button.theme_type_variation="KitPrimary" if primary else "Button"
		button._sync_surface()
	else:
		if button.has_method("_sync_surface"):button.surface.hide()
		for state in ["normal","hover","pressed","disabled","focus"]:
			var style: StyleBox
			if skin!="glass":
				style=preload("res://scripts/ui/ObsidianStyleBox.gd").new()
				style.texture=load("res://assets/ui/uiux/obsidian_button.png");style.button_shape=true
				style.panel_texture=load("res://assets/ui/uiux/obsidian_panel.png")
				style.strong=primary or state=="focus";style.accent=Tokens.DESIGN_GOLD
				style.wash=Color(.6,.35,.08,.38) if primary and state!="disabled" else Color.TRANSPARENT
				style.tint=Color(.45,.42,.5) if state=="disabled" else Color(1.35,1.16,.75) if primary else Color(1.1,1.05,.95) if state=="hover" else Color(.68,.65,.7) if state=="pressed" else Color.WHITE
			else:
				style=StyleBoxFlat.new();style.set_corner_radius_all(Tokens.DESIGN_RADIUS)
				style.bg_color=Color("693599") if primary else Color("191323")
				if state=="disabled":style.bg_color=Color("292330")
				elif state=="hover":style.bg_color=style.bg_color.lightened(.14)
				elif state=="pressed":style.bg_color=style.bg_color.darkened(.2)
				style.border_color=Tokens.DESIGN_GOLD if state=="focus" else Tokens.BORDER
				style.set_border_width_all(3 if state=="focus" else 1)
			style.set_content_margin_all(12)
			button.add_theme_stylebox_override(state,style)
	var focus:=StyleBoxFlat.new();focus.bg_color=Color.TRANSPARENT;focus.border_color=Tokens.DESIGN_GOLD;focus.set_border_width_all(3);focus.set_corner_radius_all(Tokens.DESIGN_RADIUS)
	button.add_theme_stylebox_override("focus",focus)

static func design_pad_clear(button: BaseButton) -> void:
	button.set_meta("design_pad_down",false)
	button.queue_redraw()
	if button.get("surface")!=null:button.surface.sync(button)

static func design_pad(event: InputEvent, button: BaseButton) -> void:
	# This project maps ui_accept to keys only. Support the focused revised
	# control locally, without changing the global input map or old screens.
	if not event is InputEventJoypadButton or event.button_index!=JOY_BUTTON_A or event.is_action("ui_accept") or button.disabled:return
	var held: bool=button.get_meta("design_pad_down",false)
	button.set_meta("design_pad_down",event.pressed)
	button.queue_redraw()
	if button.get("surface")!=null:button.surface.sync(button)
	button.accept_event()
	if not event.pressed and held:button.emit_signal.call_deferred("pressed")

static func design_screen(scope: Node, primary_id: String, skin: String = "glass") -> void:
	scope.set_meta("design_scope",true)
	design_tree(scope)
	for button in scope.find_children("*","BaseButton",true,false):design_button(button,str(button.name)==primary_id,skin)

static func base_theme() -> Theme:
	if _base_theme == null: _base_theme = load(THEME_PATH)
	return _base_theme

static func label(text: String, role: String = "body", wrap: bool = false) -> Label:
	var result := Label.new()
	result.text = text
	result.theme_type_variation = {"title":"KitTitle", "support":"KitSupport", "number":"KitNumber"}.get(role, "Label")
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result

static func image(id: String, pixels: int = Tokens.ICON_SIZE) -> TextureRect:
	var result := TextureRect.new()
	result.texture = Icons.get_icon(id, pixels)
	result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.custom_minimum_size = Vector2.ONE * pixels
	result.set_meta("kit_image_pixels", pixels)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return result

static func scaled_theme(text_scale: float = 1.0, touch: bool = false) -> Theme:
	var result := base_theme().duplicate(true) as Theme
	var scale := Tokens.geometry_scale(text_scale, touch)
	result.set_meta("kit_geometry_scale", scale)
	result.default_font = Fonts.font_for_role(Fonts.ROLE_BODY)
	result.default_font_size = Tokens.font_size(Tokens.BODY_SIZE, text_scale, touch)
	# The source arrow is a 128px asset. Reserve a small, scaled icon slot so
	# large text is not ellipsized behind it in OptionButton.
	var arrow: Texture2D = result.get_icon("arrow","OptionButton")
	if arrow!=null:
		var pixels := roundi(28*scale)
		var arrow_key := "%d:%d" % [arrow.get_instance_id(), pixels]
		if not _scaled_arrow_cache.has(arrow_key):
			var bitmap := arrow.get_image()
			bitmap.resize(pixels,pixels,Image.INTERPOLATE_LANCZOS)
			_scaled_arrow_cache[arrow_key] = ImageTexture.create_from_image(bitmap)
		result.set_icon("arrow","OptionButton",_scaled_arrow_cache[arrow_key])
	for type in result.get_type_list():
		for item in result.get_font_size_list(type):
			result.set_font_size(item, type, Tokens.font_size(base_theme().get_font_size(item, type), text_scale, touch))
		for item in result.get_font_list(type):
			result.set_font(item, type, Fonts.font_for_role(Fonts.ROLE_BUTTON if type in ["Button", "TabBar", "OptionButton", "CheckBox", "KitTitle"] else Fonts.ROLE_BODY))
		for item in result.get_constant_list(type):
			if item in ["separation", "h_separation", "v_separation", "icon_max_width", "margin_left", "margin_right", "margin_top", "margin_bottom", "minimum_grab_thickness", "outline_size"]:
				result.set_constant(item, type, roundi(result.get_constant(item, type) * scale))
	# Shared styles must be scaled once, not once per theme key.
	var visited: Dictionary = {}
	for type in result.get_type_list():
		for item in result.get_stylebox_list(type):
			var style := result.get_stylebox(item, type)
			if visited.has(style.get_instance_id()): continue
			visited[style.get_instance_id()] = true
			for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
				style.set_content_margin(side, style.get_content_margin(side) * scale)
			if style is StyleBoxFlat:
				for corner in range(4): style.set_corner_radius(corner, roundi(style.get_corner_radius(corner) * scale))
				style.shadow_size = roundi(style.shadow_size * scale)
				style.shadow_offset *= scale
			elif style is StyleBoxTexture:
				for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: style.set_texture_margin(side, style.get_texture_margin(side) * scale)
	return result

static func apply_scale(root: Control, text_scale: float = 1.0, touch: bool = false) -> void:
	_apply_theme(root, scaled_theme(text_scale, touch), Tokens.geometry_scale(text_scale, touch))

static func inherit_theme(root: Control, shared: Theme) -> void:
	_apply_theme(root, shared, shared.get_meta("kit_geometry_scale", 1.0))

static func _apply_theme(node: Node, shared: Theme, scale: float) -> void:
	if node is Control:
		node.theme = shared
		if node.has_meta("kit_image_pixels"):
			node.custom_minimum_size = node.get_meta("kit_image_size", Vector2.ONE * node.get_meta("kit_image_pixels")) * scale
		if node is Button:
			node.custom_minimum_size = Vector2.ONE * Tokens.ICON_BUTTON_SIZE * scale if node.get_meta("kit_icon_button", false) else Vector2(0, node.get_meta("kit_button_height", Tokens.BUTTON_HEIGHT) * scale)
			# Text/font minimum is provided by Button; never freeze its Rect height.
		if node is ProgressBar:
			node.custom_minimum_size.y = Tokens.BAR_HEIGHT * scale
		if node.has_method("_sync_surface"): node._sync_surface()
	for child in node.get_children(): _apply_theme(child, shared, scale)
