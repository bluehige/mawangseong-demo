extends RefCounted
const Rules = preload("res://scripts/systems/Difficulty.gd")

static func caption(key: String) -> String: return Rules.text(key,LanguageSettings.locale)

static func lower_buttons(root: Node, parent: Control, origin: Vector2) -> void:
	if not Rules.feature("lowering"): return
	for id in Rules.lower_choices(GameState.difficulty):
		var index: int=Rules.lower_choices(GameState.difficulty).find(id)
		var button: Button=root.start_flow.button(parent,"↓ "+Rules.name_for(id,LanguageSettings.locale),Rect2(origin+Vector2(index*232,0),Vector2(216,48)),func(): confirm(root,id),"DifficultyLower_"+id)
		preload("res://scripts/ui/kit/UIKit.gd").design_button(button,false)
		button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(22))
		button.tooltip_text=caption("lower")
		for state in ["normal","hover","pressed","disabled","focus"]:
			var style: StyleBox=button.get_theme_stylebox(state).duplicate()
			style.set_content_margin(SIDE_TOP,4); style.set_content_margin(SIDE_BOTTOM,4)
			button.add_theme_stylebox_override(state,style)
		button.size=Vector2(216,48)

static func confirm(root: Node, id: String) -> void:
	if id not in Rules.lower_choices(GameState.difficulty): return
	var previous: Node=root.ui_layer.get_node_or_null("DifficultyLowerConfirmation")
	if previous!=null: previous.free()
	var overlay: Panel=root.hud.panel(Rect2(0,0,1920,1080),Color("#08060bed"),Color.TRANSPARENT,"DifficultyLowerConfirmation","flat")
	overlay.name="DifficultyLowerConfirmation"; overlay.z_index=700
	var box: Panel=root.hud.panel(Rect2(590,345,740,360),Color("#171221"),Color("#d8b674"),"DifficultyLowerBox","flat")
	box.reparent(overlay,false); box.position=Vector2(590,345)
	root.start_flow.label(box,caption("lower_title"),Rect2(36,24,668,48),36,"DifficultyLowerHeading")
	var warning: PackedStringArray=(caption("lower_warning")%[Rules.name_for(GameState.difficulty,LanguageSettings.locale),Rules.name_for(id,LanguageSettings.locale)]).split("\n",true,1)
	var change: Label=root.start_flow.label(box,warning[0],Rect2(36,88,668,58),42,"DifficultyLowerChange")
	change.set_meta("design_font_role","key")
	root.start_flow.label(box,warning[1] if warning.size()>1 else "",Rect2(36,162,668,96),28,"DifficultyLowerWarning")
	var cancel: Button=root.start_flow.button(box,caption("cancel_lower"),Rect2(84,276,260,56),func(): overlay.queue_free(),"DifficultyLowerCancel")
	root.start_flow.button(box,caption("confirm_lower"),Rect2(396,276,260,56),func():
		if root._lower_campaign_difficulty(id):
			if is_instance_valid(overlay): overlay.queue_free(),"DifficultyLowerConfirm")
	var kit=preload("res://scripts/ui/kit/UIKit.gd")
	kit.design_screen(overlay,"DifficultyLowerConfirm")
	kit.design_text(box.find_child("DifficultyLowerHeading",true,false),"section")
	var confirm_button: Button=box.find_child("DifficultyLowerConfirm",true,false)
	for state in ["normal","hover","pressed"]:
		var style: StyleBoxFlat=confirm_button.get_theme_stylebox(state).duplicate()
		style.bg_color=Color("672b43") if state=="normal" else Color("82405a") if state=="hover" else Color("4c1b30")
		style.border_color=kit.Tokens.DESIGN_DOWN;confirm_button.add_theme_stylebox_override(state,style)
	cancel.grab_focus()


static func comparison(root: Node, panel: Control) -> void:
	if not Rules.feature("comparison"): return
	for id in Rules.IDS:
		var card: Control=panel.find_child("DifficultyCard_"+id,true,false)
		var label: Label=root.start_flow.label(card,Rules.comparison(id,"summary",LanguageSettings.locale),Rect2(24,218,336,260),26,"DifficultyCompare_"+id)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label.add_theme_constant_override("line_spacing",14)

static func defeat(root: Node, parent: Control) -> void:
	if not Rules.feature("retry_assistance"): return
	var report: Dictionary=root.result_summary.get("difficulty_report",{})
	var causes: Array[String]=[]
	for entry in report.get("causes",[]): causes.append(LanguageSettings.ui_text(str(DataRegistry.enemy(entry.id).get("display_name",entry.id)))+" · "+str(entry.amount))
	var down: Dictionary=report.get("first_down",{})
	var first: String=root._monster_companion_name(str(down.id))+" · %.1fs"%float(down.time) if not down.is_empty() else caption("no_record")
	var missed: Array[String]=[]
	for id in report.get("missed",[]): missed.append(LanguageSettings.ui_text(str(DataRegistry.enemy(id).get("display_name",id))))
	var values: Array=["\n".join(causes) if not causes.is_empty() else caption("no_record"),first,"\n".join(missed) if not missed.is_empty() else caption("no_record")]
	var columns:=HBoxContainer.new(); columns.size_flags_horizontal=Control.SIZE_EXPAND_FILL; columns.add_theme_constant_override("separation",20)
	parent.add_child(columns)
	for i in range(3):
		var value: Label=root.start_flow.label(columns,caption(["throne_causes","first_down","missed"][i])+"\n"+str(values[i]),Rect2(0,0,340,180),26,"DifficultyDefeat_"+str(i))
		value.remove_meta("dialogue_layout_managed")
		value.custom_minimum_size=Vector2(0,0); value.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		value.vertical_alignment=VERTICAL_ALIGNMENT_TOP;value.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	# A scroll page ends between complete lines even with the largest font.
	var viewport: ScrollContainer=parent.get_parent() as ScrollContainer
	if viewport!=null:
		var limit: float=viewport.size.y
		var fit_page:=func():
			var sample: Label=columns.get_child(0)
			var spacing: int=sample.get_theme_constant("line_spacing")
			var height: float=sample.get_line_height()
			var rows: int=maxi(1,floori((limit+spacing-2)/(height+spacing)))
			viewport.size.y=rows*height+(rows-1)*spacing+2
		columns.resized.connect(fit_page,CONNECT_DEFERRED);fit_page.call_deferred()
	var gap:=Control.new();gap.custom_minimum_size.y=14;parent.add_child(gap)
	var min_btn_h := maxf(76.0, ceilf(float(UISettings.scaled_font_size(22)) * 2.4))
	var actions:=Control.new(); actions.custom_minimum_size=Vector2(0,min_btn_h); actions.size_flags_horizontal=Control.SIZE_EXPAND_FILL; parent.add_child(actions)
	lower_buttons(root,actions,Vector2.ZERO)
	for child in actions.get_children():
		if child is Control: actions.custom_minimum_size.y=maxf(actions.custom_minimum_size.y,ceilf(maxf(child.size.y,child.get_combined_minimum_size().y))+4.0)

static func seal(root: Node) -> void:
	var seals: Array=root.campaign_profile.get("difficulty_seals",[])
	if root.current_screen=="title": seals=root.campaign_save_v5_envelope.get("profile",{}).get("difficulty_seals",seals)
	if not Rules.feature("clear_seal") or seals.is_empty(): return
	root.start_flow.label(root.ui_layer,caption("hard_seal"),Rect2(1440,24,440,60),24,"DifficultyClearSeal")
