extends Control
## Compact receipt in the empty centre gutter. Details replace, rather than
## cover, the dialogue portraits; closing restores the exact existing controls.
const Fonts = preload("res://scripts/ui/UIFont.gd")
var root: Node
var ledger := {}
var receipt: Button
var detail: Panel
var body: RichTextLabel
var expanded := false
var seconds := 0.0
var covered: Array[Control] = []
var resume_legacy_auto := false
var resume_story_auto := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	receipt = Button.new(); receipt.name = "FoodSettlementReceipt"
	receipt.pressed.connect(toggle_details); add_child(receipt)
	detail = Panel.new(); detail.name = "FoodSettlementDrawer"; detail.hide(); add_child(detail)
	detail.mouse_filter = Control.MOUSE_FILTER_STOP
	var close := Button.new(); close.name = "CloseSettlement"
	close.pressed.connect(close_details); detail.add_child(close)
	body = RichTextLabel.new(); body.name = "FoodSettlementDetails"; body.bbcode_enabled = true
	body.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	body.add_theme_font_override("normal_font",Fonts.font_for_role(Fonts.ROLE_BODY))
	body.add_theme_color_override("default_color",Color("eee3cf"))
	body.add_theme_constant_override("line_separation",10)
	preload("res://scripts/ui/DialogueLayout.gd").scrolling_text(body)
	detail.add_child(body)
	LanguageSettings.locale_changed.connect(refresh.unbind(1))
	refresh()

func panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new(); style.bg_color = Color("191b1e")
	style.border_color = Color("a88a58"); style.set_border_width_all(2); style.set_corner_radius_all(10)
	style.set_content_margin_all(16)
	return style

func refresh() -> void:
	var pixels := maxi(32,UISettings.scaled_font_size(32))
	for button in [receipt,detail.get_node("CloseSettlement")]:
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.add_theme_font_override("font",Fonts.font_for_role(Fonts.ROLE_BUTTON))
		button.add_theme_font_size_override("font_size",pixels)
		button.add_theme_color_override("font_color",Color("e0c28b"))
		for state in ["normal","hover","pressed","focus"]: button.add_theme_stylebox_override(state,panel_style())
	detail.add_theme_stylebox_override("panel",panel_style())
	receipt.text = LanguageSettings.text("map.food_daily_settlement")+"  ▾"
	detail.get_node("CloseSettlement").text = LanguageSettings.text("map.close")+"  ×"
	body.add_theme_font_override("normal_font",Fonts.font_for_role(Fonts.ROLE_BODY))
	body.add_theme_font_size_override("normal_font_size",pixels)
	var lines := "\n".join(preload("res://scripts/systems/MonsterFoodService.gd").lines(ledger))
	# Only numeric runs are highlighted. Authored names never become BBCode.
	lines = lines.replace("[","[lb]")
	var numbers := RegEx.new(); numbers.compile("[0-9]+")
	body.text = numbers.sub(lines,"[color=#e0c28b]$0[/color]",true)
	layout_receipt()

func dialogue_active() -> bool:
	return root.current_screen=="dialogue" or root.ui_layer.find_child("DialogueToolbar",true,false)!=null

func layout_receipt() -> void:
	var area := get_viewport_rect().size
	# The centre top is clear of the portrait heads and right toolbar. The map
	# uses a left inset below its resource strip, away from minimap and trays.
	var font: Font = receipt.get_theme_font("font")
	var width := font.get_string_size(receipt.text,HORIZONTAL_ALIGNMENT_LEFT,-1,receipt.get_theme_font_size("font_size")).x+40
	receipt.size = Vector2(width,72)
	receipt.position = Vector2((area.x-width)/2,12) if dialogue_active() else Vector2(24,218)
	var top := 210.0
	var bottom := area.y-160
	if dialogue_active():
		var toolbar: Control = root.ui_layer.find_child("DialogueToolbar",true,false)
		if toolbar!=null: top = maxf(top,toolbar.get_global_rect().end.y+16)
		var strip: Control = root.ui_layer.find_child("DialogueTextPanel",true,false)
		if strip==null: strip = root.ui_layer.find_child("StoryDialogueTextPanel",true,false)
		if strip!=null: bottom = strip.get_global_rect().position.y-16
	detail.position = Vector2(48,top); detail.size = Vector2(area.x-96,maxf(200,bottom-top))
	var close: Button = detail.get_node("CloseSettlement")
	close.position = Vector2(detail.size.x-260,16); close.size = Vector2(236,64)
	body.position = Vector2(32,88); body.size = detail.size-Vector2(64,112)

func _process(delta: float) -> void:
	layout_receipt()
	seconds += delta
	if seconds>=6 and not expanded:
		receipt.text = LanguageSettings.text("map.food_receipt")+"  ▾"

func toggle_details() -> void:
	if expanded: close_details(); return
	expanded = true; seconds = 0
	mouse_filter = Control.MOUSE_FILTER_STOP
	# A deliberately opened receipt uses the portrait area as a reading surface.
	# Pause auto advance and hide the portraits while it is open.
	if dialogue_active():
		resume_legacy_auto = root.story_presenter.legacy_auto_enabled
		resume_story_auto = root.story_director.auto_enabled
		root.story_presenter.legacy_auto_enabled = false; root.story_director.auto_enabled = false
		for control in root.ui_layer.find_children("*","TextureRect",true,false):
			if control.has_meta("portrait_path") and control.is_visible_in_tree():
				covered.append(control); control.hide()
	detail.show(); move_to_front()

func close_details() -> void:
	if not expanded: return
	expanded = false; seconds = 0; detail.hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for control in covered:
		if is_instance_valid(control): control.show()
	covered.clear()
	root.story_presenter.legacy_auto_enabled = resume_legacy_auto
	root.story_director.auto_enabled = resume_story_auto

func _input(event: InputEvent) -> void:
	if not expanded: return
	if event is InputEventKey and event.pressed:
		if event.keycode==KEY_ESCAPE: close_details()
		# A receipt being read must not advance the underlying dialogue.
		get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	if is_instance_valid(root): close_details()
