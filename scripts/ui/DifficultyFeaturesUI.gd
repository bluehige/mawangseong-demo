extends RefCounted
const Rules = preload("res://scripts/systems/Difficulty.gd")

static func caption(key: String) -> String: return Rules.text(key,LanguageSettings.locale)

static func lower_buttons(root: Node, parent: Control, origin: Vector2) -> void:
	if not Rules.feature("lowering"): return
	for id in Rules.lower_choices(GameState.difficulty):
		var index: int=Rules.lower_choices(GameState.difficulty).find(id)
		var button: Button=root.start_flow.button(parent,"↓ "+Rules.name_for(id,LanguageSettings.locale),Rect2(origin+Vector2(index*310,0),Vector2(300,56)),func(): confirm(root,id),"DifficultyLower_"+id)
		button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(22))
		button.tooltip_text=caption("lower")
		for state in ["normal","hover","pressed","disabled","focus"]:
			var style: StyleBox=button.get_theme_stylebox(state).duplicate()
			style.set_content_margin(SIDE_TOP,4); style.set_content_margin(SIDE_BOTTOM,4)
			button.add_theme_stylebox_override(state,style)
		button.size=Vector2(300,56)

static func confirm(root: Node, id: String) -> void:
	if id not in Rules.lower_choices(GameState.difficulty): return
	var previous: Node=root.ui_layer.get_node_or_null("DifficultyLowerConfirmation")
	if previous!=null: previous.free()
	var overlay: Panel=root.hud.panel(Rect2(0,0,1920,1080),Color("#08060bed"),Color.TRANSPARENT,"DifficultyLowerConfirmation","flat")
	overlay.name="DifficultyLowerConfirmation"; overlay.z_index=700
	var box: Panel=root.hud.panel(Rect2(450,300,1020,480),Color("#1a1326"),Color("#d7bd7a"),"DifficultyLowerBox","flat")
	box.reparent(overlay,false); box.position=Vector2(450,300)
	root.start_flow.label(box,caption("lower_title"),Rect2(40,28,940,62),36,"DifficultyLowerHeading")
	root.start_flow.label(box,caption("lower_warning")%[Rules.name_for(GameState.difficulty,LanguageSettings.locale),Rules.name_for(id,LanguageSettings.locale)],Rect2(40,114,940,180),28,"DifficultyLowerWarning")
	root.start_flow.button(box,caption("cancel_lower"),Rect2(40,350,440,84),func(): overlay.queue_free(),"DifficultyLowerCancel")
	root.start_flow.button(box,caption("confirm_lower"),Rect2(540,350,440,84),func():
		if root._lower_campaign_difficulty(id):
			if is_instance_valid(overlay): overlay.queue_free(),"DifficultyLowerConfirm")

static func comparison(root: Node, panel: Control) -> void:
	if not Rules.feature("comparison"): return
	var scroll:=ScrollContainer.new()
	scroll.name="DifficultyComparisonScroll"; scroll.position=Vector2(100,530); scroll.size=Vector2(1250,360)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus=true; panel.add_child(scroll)
	var body:=Control.new(); body.size=Vector2(1230,5000)
	scroll.add_child(body)
	for i in Rules.IDS.size():
		var id: String=Rules.IDS[i]
		root.start_flow.label(panel,caption("recommend_"+id),Rect2(106+i*414,200,400,90),22,"DifficultyRecommend_"+id)
	var y:=0.0
	for key in ["enemy","resources","growth","retry"]:
		var row: Array[Label]=[]
		var height:=0.0
		for i in Rules.IDS.size():
			var id: String=Rules.IDS[i]
			var label: Label=root.start_flow.label(body,caption(key)+"\n"+Rules.comparison(id,key,LanguageSettings.locale),Rect2(6+i*410,y,398,800),26,"DifficultyCompare_"+id+"_"+key)
			label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			height=maxf(height,preload("res://scripts/ui/DialogueLayout.gd").label_height(label,398)+16)
			row.append(label)
		for label in row: label.size.y=height
		y+=height+12
	body.custom_minimum_size=Vector2(1230,y); body.size=body.custom_minimum_size

static func defeat(root: Node, parent: Control) -> void:
	if not Rules.feature("retry_assistance"): return
	var report: Dictionary=root.result_summary.get("difficulty_report",{})
	var causes: Array[String]=[]
	for entry in report.get("causes",[]): causes.append(LanguageSettings.ui_text(str(DataRegistry.enemy(entry.id).get("display_name",entry.id)))+" · "+str(entry.amount))
	var down: Dictionary=report.get("first_down",{})
	var first: String=root._monster_companion_name(str(down.id))+" · %.1fs"%float(down.time) if not down.is_empty() else caption("no_record")
	var missed: Array[String]=[]
	for id in report.get("missed",[]): missed.append(LanguageSettings.ui_text(str(DataRegistry.enemy(id).get("display_name",id))))
	var values: Array=["\n".join(causes) if not causes.is_empty() else caption("no_record"),first,", ".join(missed) if not missed.is_empty() else caption("no_record")]
	var columns:=HBoxContainer.new(); columns.add_theme_constant_override("separation",24)
	parent.add_child(columns)
	for i in range(3):
		var value: Label=root.start_flow.label(columns,caption(["throne_causes","first_down","missed"][i])+"\n"+str(values[i]),Rect2(0,0,580,180),26,"DifficultyDefeat_"+str(i))
		value.remove_meta("dialogue_layout_managed")
		value.custom_minimum_size=Vector2(580,180); value.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var actions:=Control.new(); actions.custom_minimum_size=Vector2(1800,64); parent.add_child(actions)
	lower_buttons(root,actions,Vector2.ZERO)

static func seal(root: Node) -> void:
	var seals: Array=root.campaign_profile.get("difficulty_seals",[])
	if root.current_screen=="title": seals=root.campaign_save_v5_envelope.get("profile",{}).get("difficulty_seals",seals)
	if not Rules.feature("clear_seal") or seals.is_empty(): return
	root.start_flow.label(root.ui_layer,caption("hard_seal"),Rect2(1440,24,440,60),24,"DifficultyClearSeal")
