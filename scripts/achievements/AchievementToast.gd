extends CanvasLayer
const FontKit = preload("res://scripts/ui/UIFont.gd")
const TextLayout = preload("res://scripts/ui/DialogueLayout.gd")
var service: Node
var queue: Array[String] = []
var current: Control
var seconds := 0.0
var game_ref: WeakRef

func obstructs_play() -> bool:
	var game = game_ref.get_ref() if game_ref!=null else null
	if not is_instance_valid(game): return false
	if game.current_screen=="dialogue" or game.story_combat_overlay_open: return true
	var targeting: Control = game.ui_layer.find_child("CommandTargetBanner",true,false)
	return targeting!=null and targeting.is_visible_in_tree()

func setup(owner_service: Node) -> void:
	service = owner_service; layer = 130
	service.unlocked.connect(enqueue)

func enqueue(id: String) -> void:
	queue.append(id)

func _process(delta: float) -> void:
	if obstructs_play():
		if is_instance_valid(current): current.hide()
		return # Retain the queue and remaining reading time during dialogue.
	if is_instance_valid(current):
		current.show()
		seconds -= delta
		current.modulate.a = minf(1.0,seconds*2)
		if seconds <= 0: current.queue_free(); current = null
	if not is_instance_valid(current) and not queue.is_empty(): show_next()

func show_next() -> void:
	if queue.is_empty() or obstructs_play(): return
	var id: String = queue.pop_front()
	var row: Dictionary = {}
	for item in service.catalog.achievements:
		if item.api_name == id: row = item; break
	if row.is_empty(): return
	current = Control.new(); current.name = "AchievementToast"; add_child(current)
	current.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	current.size = Vector2(800,236)
	current.position = Vector2((get_viewport().get_visible_rect().size.x-current.size.x)/2,196)
	var frame := NinePatchRect.new(); current.add_child(frame)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: frame.set_patch_margin(side,24)
	frame.texture = load("res://assets/achievements/v130/toast_frame.png"); frame.position = Vector2.ZERO; frame.size = current.size
	var icon := TextureRect.new(); current.add_child(icon); icon.position = Vector2(42,40); icon.size = Vector2(64,64)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; icon.texture = load(row.icon_path)
	var caption := Label.new(); current.add_child(caption); caption.position = Vector2(136,38)
	caption.text = {"ko":"도전과제 달성","en":"Achievement unlocked","zh_CN":"成就已解锁"}.get(LanguageSettings.locale,"")
	caption.add_theme_font_override("font",FontKit.font_for_role("body")); caption.add_theme_font_size_override("font_size",UISettings.scaled_font_size(32)); caption.modulate = Color("d8bd7a")
	var name_label := Label.new(); current.add_child(name_label); name_label.position = Vector2(136,64); name_label.size = Vector2(450,40)
	name_label.text = row["name_"+("zh_cn" if LanguageSettings.locale == "zh_CN" else LanguageSettings.locale)]; name_label.add_theme_font_override("font",FontKit.font_for_role("button"))
	name_label.add_theme_font_size_override("font_size",UISettings.scaled_font_size(32))
	var heading_height := caption.get_theme_font("font").get_height(caption.get_theme_font_size("font_size"))
	var name_top := 38+heading_height+12
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Apostrophes can invoke the bundled fallback and increase the whole line's
	# leading. Reserve that metric for every shaped line, without shrinking text.
	var pixels := UISettings.scaled_font_size(32)
	var name_width := current.size.x-name_label.position.x-56
	var shaped := TextLayout.paragraph(name_label.text,name_label.get_theme_font("font"),pixels,name_width-4)
	var line_height := maxf(name_label.get_theme_font("font").get_height(pixels),FontKit.font_for_role("fallback").get_height(pixels))
	var name_height := maxf(112,shaped.get_line_count()*line_height+16)
	TextLayout.fit_label(name_label,Rect2(136,name_top,name_width,name_height),UISettings.scaled_font_size(32))
	current.size.y = name_top+name_height+24; frame.size = current.size
	current.position.x = clampf(current.position.x,16,maxf(16,get_viewport().get_visible_rect().size.x-current.size.x-16))
	_ignore(current); seconds = 5.0

func _ignore(node: Node) -> void:
	if node is Control: node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children(): _ignore(child)
