extends "res://scripts/ui/ManagementWorkspaceUI.gd"
const Layout = preload("res://scripts/v122/ui/V122CombatResultViewModel.gd")
const GrowthView = preload("res://scripts/systems/monsters/GrowthPresentation.gd")
var expanded_levels := false
var details: Panel

func loc(ko: String, en: String, zh: String) -> String:
	return root.continuity.localized(ko,en,zh)

func _preserve(node: Node) -> void:
	root.management_scene.monster_ui._preserve_layout(node)

func _child(parent: Control, rect: Rect2, id: String) -> Panel:
	var pane := kit_panel(rect,id)
	pane.reparent(parent,false)
	pane.position = rect.position
	root.management_scene.monster_ui._glass(pane,0.84)
	return pane

func _portrait(parent: Control, id: String, rect: Rect2, victory: bool = false) -> void:
	var emotion: String = "victory" if victory else root.management_scene.result_portrait_emotion(id)
	var path: String = root.management_scene.monster_portrait_path(id,emotion)
	if path == "" or not ResourceLoader.exists(path):
		kit_copy(parent,loc("초상 없음","No portrait","无立绘"),rect,24,MUTED,"ResultMissingPortrait_"+id)
		return
	var art: TextureRect = root.management_scene.monster_ui._art(parent,id,rect.size,false,path)
	art.position = rect.position
	art.name = ("ResultVictory_" if victory else "ResultPortrait_")+id
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.set_meta("portrait_emotion",emotion)
	art.set_meta("source_path",path)

func build_result(model: Dictionary, title: String, final_battle: bool) -> void:
	shared_theme = null
	var layout := Layout.design_layout_contract(false,false,true)
	var win: bool = model.get("win",false)
	var body_font: Font = ManagementKit.Fonts.font_for_role(ManagementKit.Fonts.ROLE_BODY)
	var emph_font: Font = ManagementKit.Fonts.font_for_role(ManagementKit.Fonts.ROLE_EMPHASIS)
	var support_px: int = ManagementKit.design_pixels("support")
	var title_px: int = ManagementKit.design_pixels("title")
	var key_px: int = ManagementKit.design_pixels("key")
	var body_px: int = ManagementKit.design_pixels("body")
	var section_px: int = ManagementKit.design_pixels("section")
	var geo_scale: float = ManagementKit.Tokens.geometry_scale(UISettings.text_scale, UISettings.is_touch_ui())
	var day_h := ceilf(body_font.get_height(support_px)) + 4.0
	var title_h := ceilf(emph_font.get_height(title_px)) + 4.0
	var key_h := ceilf(emph_font.get_height(key_px)) + 4.0
	var body_h := ceilf(body_font.get_height(body_px)) + 4.0
	var line_gap := float(ceili(body_font.get_height(body_px) * 0.3))
	var heading_caption: String = loc("준비 완료","Ready","准备完成") if bool(root.result_summary.get("management_only",false)) else loc("최종 승리","Final victory","最终胜利") if win and final_battle else loc("방어 성공","Defense held","防守成功") if win else loc("방어 실패","Defense breached","防守失败")
	var title_width := roundf(clampf(emph_font.get_string_size(heading_caption,HORIZONTAL_ALIGNMENT_LEFT,-1,title_px).x + 112.0, 360.0, 760.0))
	var title_banner_h := roundf(maxf(114.0, 24.0 + day_h + 4.0 + title_h + 24.0))
	var core: Array[String] = []
	for row in model.get("core_metrics",[]):
		if bool(root.result_summary.get("management_only",false)): continue
		if str(row.id) == "final_breach_segment": continue
		if str(row.get("value","")) == "기록 없음": continue
		var caption := loc("생존","Survived","存活") if str(row.id) == "monster_survival" else LanguageSettings.ui_text(str(row.label))
		core.append(caption+" "+LanguageSettings.ui_text(str(row.value)))
	var core_text := " · ".join(core)
	var metrics_w := roundf(clampf(body_font.get_string_size(core_text,HORIZONTAL_ALIGNMENT_LEFT,-1,body_px).x + 72.0, 280.0, 560.0))
	var metrics_inner_w := metrics_w - 48.0
	var core_h := body_h
	if not core_text.is_empty():
		var para := TextParagraph.new()
		para.width = metrics_inner_w
		para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
		para.add_string(core_text, body_font, body_px, LanguageSettings.locale)
		var lines := maxi(1, para.get_line_count())
		core_h = ceilf(lines * body_font.get_height(body_px) + maxi(0, lines - 1) * line_gap + 4.0)
	var rewards: Dictionary = model.get("rewards",{})
	var reward_ids: Array[String] = ["gold","mana","infamy"]
	if int(rewards.get("food",0)) > 0: reward_ids.append("food")
	var active_rewards := reward_ids.filter(func(rid): return int(rewards.get(rid,0)) > 0)
	var rewards_w := 220.0
	if active_rewards.is_empty():
		rewards_w = roundf(clampf(body_font.get_string_size(loc("획득 없음","No rewards","未获得奖励"),HORIZONTAL_ALIGNMENT_LEFT,-1,body_px).x + 72.0, 196.0, 340.0))
	else:
		var max_val_w := 64.0
		for rid in active_rewards:
			max_val_w = maxf(max_val_w, emph_font.get_string_size("+%d" % int(rewards.get(rid,0)),HORIZONTAL_ALIGNMENT_LEFT,-1,key_px).x + 8.0)
		var slot_w := maxf(96.0, 34.0 + max_val_w + 18.0)
		rewards_w = roundf(clampf(active_rewards.size() * slot_w + 48.0, 260.0, 620.0))
	var sub_y := roundf(16.0 + title_banner_h + 10.0)
	var sub_h := roundf(maxf(76.0, 48.0 + maxf(key_h, core_h)))
	var board_w := 1180.0
	var board_x := roundf((1920.0 - board_w) * 0.5)
	var training_needed_h := key_h
	var train_label := loc("다음 DAY 훈련","Next DAY training","下一天训练")
	var train_para := TextParagraph.new()
	train_para.width = 240.0
	train_para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	train_para.add_string(train_label, emph_font, section_px, LanguageSettings.locale)
	var train_lines := maxi(1, train_para.get_line_count())
	var train_gap := float(ceili(emph_font.get_height(section_px) * 0.3))
	training_needed_h = ceilf(maxf(training_needed_h, train_lines * emph_font.get_height(section_px) + maxi(0, train_lines - 1) * train_gap + 4.0))
	var footer_h := roundf(maxf(80.0, 48.0 + maxf(training_needed_h, body_h + 12.0)))
	var footer_y := roundf(1080.0 - 24.0 - footer_h)
	var growth_y := roundf(sub_y + sub_h + 12.0)
	var growth_h := roundf(maxf(260.0, footer_y - 12.0 - growth_y))
	layout.hero = Rect2(24.0, 0.0, 1872.0, 1080.0)
	layout.growth_review = Rect2(board_x + 692.0, footer_y, 212.0, footer_h)
	layout.actions = Rect2(board_x + 920.0, footer_y, 260.0, footer_h)
	layout.training_preview = Rect2(board_x, footer_y, 676.0, footer_h)
	root.management_scene.monster_ui._background()
	var background: TextureRect = root.ui_layer.get_node("MonsterCastleBackground")
	background.name = "ResultCastleBackground"
	background.modulate = Color(0.42,0.38,0.48) if not win else Color(0.88,0.82,0.94)
	var screen := Panel.new()
	screen.name = "V122ResultScreen"; screen.size = Vector2(1920,1080)
	screen.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	root.ui_layer.add_child(screen)
	var hero := Panel.new()
	hero.name = "ResultHero"; hero.position = layout.hero.position; hero.size = layout.hero.size
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	screen.add_child(hero)
	var ids: Array = []
	for row in root.last_growth_summary: ids.append(str(row.get("monster_id","")))
	if ids.is_empty(): ids = root.monster_roster.keys()
	if not bool(root.result_summary.get("management_only",false)):
		var floor_bottom := growth_y + growth_h
		for i in range(mini(3,ids.size())):
			_portrait(hero,str(ids[i]),[Rect2(14,floor_bottom-156,148,138),Rect2(142,floor_bottom-292,196,274),Rect2(1540,floor_bottom-292,220,274)][i],win)
	var banner := _child(hero,Rect2((1872.0-title_width)*0.5,16.0,title_width,title_banner_h),"ResultTitleBanner")
	var day := kit_copy(banner,"DAY %d" % GameState.day,Rect2(24,24,title_width-48,day_h),16,MUTED,"ResultDay")
	day.set_meta("design_font_role","support")
	day.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	day.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var heading := kit_copy(banner,heading_caption,Rect2(24,24+day_h+4,title_width-48,title_h),44,ManagementKit.Tokens.DESIGN_GOLD if win else ManagementKit.Tokens.DESIGN_DOWN,"ResultTitle")
	heading.set_meta("design_ink",ManagementKit.Tokens.DESIGN_GOLD if win else ManagementKit.Tokens.DESIGN_DOWN)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var show_metrics := not core.is_empty()
	var total_sub_w := (metrics_w + 12.0 + rewards_w) if show_metrics else rewards_w
	var sub_start_x := (1872.0 - total_sub_w) * 0.5
	var metrics_rect := Rect2(sub_start_x, sub_y, metrics_w, sub_h)
	var metrics_pane := _child(hero,metrics_rect,"ResultMetricsBanner")
	var metrics := kit_copy(metrics_pane,core_text,Rect2(24,24,metrics_inner_w,sub_h-48),19,PAPER,"ResultCoreMetrics")
	metrics.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	metrics.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	metrics_pane.visible = show_metrics
	var rewards_rect := Rect2(sub_start_x + metrics_w + 12.0, sub_y, rewards_w, sub_h) if show_metrics else Rect2(sub_start_x, sub_y, rewards_w, sub_h)
	_rewards(hero,rewards,rewards_rect)
	_growth(screen,board_x,board_w,growth_y,growth_h)
	var details_caption := loc("상세 기록","Details","详细记录")
	var details_w := clampf(body_font.get_string_size(details_caption,HORIZONTAL_ALIGNMENT_LEFT,-1,body_px).x + 44.0 * geo_scale, 136.0, 210.0)
	var details_h := maxf(46.0, ceilf(body_font.get_height(body_px) + 22.0 * geo_scale))
	var toggle := kit_button(screen,details_caption,Rect2(),Callable(),"ResultDetailsButton")
	toggle.position = Vector2(1800.0 - details_w, 20.0)
	toggle.custom_minimum_size = Vector2(details_w, details_h)
	toggle.size = Vector2(details_w, details_h)
	toggle.tooltip_text = loc("동료 상세 성과·배치·시설·자원 순변동 기록","Companion details, placement, facilities and net resource changes","伙伴详细战绩、部署、设施与资源净变化记录")
	var actions: Array = model.get("actions",[])
	var action_rects: Array[Rect2] = []
	var first_action_x := board_x + board_w
	if actions.size() > 1:
		var specs: Array[Dictionary] = []
		for i in range(actions.size()):
			var action: Dictionary = actions[i]
			var id := str(action.id)
			var text := LanguageSettings.ui_text(str(action.label))
			if not win and id in ["edit_placement","retry_same_placement"] and GameState.Difficulty.feature("retry_assistance"):
				text = GameState.Difficulty.text("retry_edit" if id=="edit_placement" else "retry_same", LanguageSettings.locale)
			if id == "continue" and win:
				text = loc("엔딩 보기","View ending","查看结局") if final_battle else loc("다음 DAY","Next DAY","下一天")
			var is_primary := id in ["continue","edit_placement"]
			var measure_font: Font = emph_font if is_primary else body_font
			var measure_px: int = section_px if is_primary else body_px
			var btn_w: float = ceilf(maxf(280.0, measure_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, measure_px).x + 68.0 * geo_scale))
			specs.append({"w": btn_w})
		var cursor_x := board_x + board_w
		action_rects.resize(specs.size())
		for i in range(specs.size() - 1, -1, -1):
			var btn_w: float = float(specs[i].w)
			cursor_x -= btn_w
			action_rects[i] = Rect2(cursor_x, footer_y, btn_w, footer_h)
			cursor_x -= 16.0
		first_action_x = action_rects[0].position.x
	var preview_rect: Rect2 = layout.training_preview
	if actions.size() > 1:
		preview_rect.size.x = minf(590.0, maxf(320.0, first_action_x - board_x - 16.0))
	_training_preview(screen,preview_rect,final_battle)
	if win and not root.last_growth_summary.is_empty():
		var review := kit_button(screen,loc("확인 완료","Reviewed","已确认") if root.result_growth_reviewed else loc("성장 확인","Review","确认成长"),layout.growth_review,Callable(root,"_review_growth_from_result"),"GrowthReviewButton")
		review.disabled = root.result_growth_reviewed or (root._result_growth_choice_required() and not root.result_growth_choice_applied)
	for i in range(actions.size()):
		var action: Dictionary = actions[i]
		var id := str(action.id)
		var target := str({"continue":"NextDayButton","edit_placement":"ResultEditPlacement","retry_same_placement":"ResultRetrySamePlacement"}.get(id,id))
		var text := LanguageSettings.ui_text(str(action.label))
		if not win and id in ["edit_placement","retry_same_placement"] and GameState.Difficulty.feature("retry_assistance"): text=GameState.Difficulty.text("retry_edit" if id=="edit_placement" else "retry_same",LanguageSettings.locale)
		if id == "continue" and win: text = loc("엔딩 보기","View ending","查看结局") if final_battle else loc("다음 DAY","Next DAY","下一天")
		var rect: Rect2 = action_rects[i] if actions.size() > 1 else layout.actions
		var is_primary := id in ["continue","edit_placement"]
		var b := kit_button(screen,text,rect,Callable(root,str(action.callback)),target,"primary" if is_primary else "utility")
		if is_primary: b.set_meta("design_font_role","section")
		if id == "continue":
			b.disabled = (root._result_growth_choice_required() and (not root.result_growth_choice_applied or not root.result_growth_reviewed)) or (root.onboarding_enabled and root.tutorial_gate_enabled and root.tutorial_manager.is_active_for_stage(root.onboarding_stage_id) and root.tutorial_manager.expected_action() == "growth_reviewed")
		if i == 0 and not b.disabled: call_deferred("focus_if_visible",b)
	_details(screen,model)
	toggle.pressed.connect(Callable(details,"show"))
	ManagementKit.design_screen(screen,"NextDayButton" if win else "ResultEditPlacement")
	_preserve(screen)

func _rewards(hero: Control, rewards: Dictionary, rect: Rect2 = Rect2(896,176,360,78)) -> void:
	var resources: Array[String] = ["gold","mana","infamy"]
	if int(rewards.get("food",0)) > 0: resources.append("food")
	var pane := _child(hero,rect,"ResultRewards")
	var inner_w := rect.size.x - 48.0
	var inner_h := rect.size.y - 48.0
	var caption := kit_copy(pane,loc("획득 보상","Rewards","获得奖励"),Rect2(24,24,inner_w,inner_h),20,GOLD,"ResultRewardHeading")
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if resources.all(func(id):return int(rewards.get(id,0))==0):
		caption.hide()
		var empty := kit_copy(pane,loc("획득 없음","No rewards","未获得奖励"),Rect2(24,24,inner_w,inner_h),19,MUTED,"ResultNoRewards")
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pane.modulate.a = .78; return
	caption.hide()
	pane.tooltip_text = loc("획득 보상","Rewards","获得奖励")
	resources = resources.filter(func(id):return int(rewards.get(id,0))>0)
	var width := inner_w / resources.size()
	for i in range(resources.size()):
		var id := resources[i]
		var x := 24.0 + i * width
		var icon := ManagementKit.image(id,28)
		icon.name = "ResultRewardIcon_"+id; icon.position = Vector2(x + 2.0, (rect.size.y - 28.0) * 0.5)
		pane.add_child(icon)
		var value := kit_copy(pane,"+%d" % int(rewards.get(id,0)),Rect2(x+34.0,24.0,width-34.0,inner_h),28,PAPER,"ResultRewardValue_"+id)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _cell(parent: Control, text: String, rect: Rect2, id: String, color: Color = PAPER) -> Label:
	var label := kit_copy(parent,text,rect,24,color,id)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func _measured(value: int, count: bool = false) -> String:
	return (loc("%d회","%d uses","%d次") % value if count else str(value)) if value > 0 else "—"

func _compact_button(button: Button, extent: Vector2) -> void:
	for state in ["normal","hover","pressed","hover_pressed","disabled"]:
		var style: StyleBox = button.get_theme_stylebox(state).duplicate()
		style.set_content_margin(SIDE_TOP,2); style.set_content_margin(SIDE_BOTTOM,2)
		button.add_theme_stylebox_override(state,style)
	button.size = extent

func _row_details(row: Dictionary) -> String:
	var support: Dictionary = root.growth_feedback.normalize(row.get("support_contribution",{}))
	var lines: Array[String] = ["Lv.%d → %d" % [int(row.get("level_before",1)),int(row.get("level_after",1))],loc("공유 EXP +%d · 활약 EXP +%d","Shared EXP +%d · Activity EXP +%d","共享EXP +%d · 表现EXP +%d") % [int(row.get("shared_exp",0)),int(row.get("activity_exp",0))]]
	lines.append(loc("피해 %d · 회복 %d","Damage %d · Healing %d","伤害%d · 治疗%d") % [int(row.get("damage_dealt",0)),int(support.get("effective_healing",0))])
	lines.append(loc("보호 %d회 · 합동기 %d회","Protection %d uses · Duo %d uses","保护%d次 · 合击%d次") % [int(support.get("support_protection_applications",0)),int(support.get("duo_shared_commits",0))])
	for pair in [["damage_absorbed",loc("받은 피해 %d","Damage taken %d","承受伤害%d")],["shield_absorbed",loc("방어막 흡수 %d","Barrier absorbed %d","护盾吸收%d")],["redirect_actual_hp_taken",loc("대신 받은 피해 %d","Redirected HP %d","代受伤害%d")],["facility_value",loc("시설 지원 %d","Facility support %d","设施支援%d")]]:
		var value := int(row.get(pair[0],0)) if pair[0] in ["damage_absorbed","facility_value"] else int(support.get(pair[0],0))
		lines.append(pair[1] % value)
	lines.append(root.support_mastery.summary(str(row.get("monster_id",""))))
	var bond_service = preload("res://scripts/systems/monsters/MonsterBond.gd")
	for key in row.get("bond_effects",{}):
		if int(row.bond_effects[key])>0: lines.append(bond_service.text(key)+" "+str(int(row.bond_effects[key])))
	return "\n".join(lines)

func _preparation(id: String) -> String:
	return LanguageSettings.ui_text(root._result_growth_preparation_preview(id))

func _growth(screen: Control, panel_x: float = 370.0, panel_w: float = 1180.0, panel_y: float = 240.0, panel_h: float = 690.0) -> void:
	var pane := _child(screen,Rect2(panel_x,panel_y,panel_w,panel_h),"ResultGrowthPanel")
	var defeat_help: bool=not root.result_summary.get("win",false) and GameState.Difficulty.feature("retry_assistance")
	pane.tooltip_text = loc("동료 성과 · 승리 후 한 명 집중성장 +8 · 세부는 상세 기록","Companion performance · One free focus growth +8 after victory · Details in records","伙伴战绩 · 胜利后为一名伙伴集中成长+8 · 细节见详细记录")
	if defeat_help: kit_copy(pane,GameState.Difficulty.text("defeat_heading",LanguageSettings.locale),Rect2(24,20,panel_w-48.0,44),24,GOLD,"DifficultyDefeatHeading")
	var scroll := ScrollContainer.new()
	var top_inset := 76.0 if defeat_help else 24.0
	scroll.name = "ResultGrowthScroll"; scroll.position = Vector2(24,top_inset); scroll.size = Vector2(panel_w-48.0,maxf(140.0,panel_h-top_inset-24.0))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; scroll.follow_focus = true
	pane.add_child(scroll)
	var list := kit_flow(scroll,true)
	list.add_theme_constant_override("separation",16)
	if defeat_help: preload("res://scripts/ui/DifficultyFeaturesUI.gd").defeat(root,list)
	var facility_stats: Dictionary=root.result_summary.get("metrics",{}).get("facility_effects",{})
	if not facility_stats.is_empty(): kit_line(list,preload("res://scripts/systems/FacilityGrowth.gd").contribution(facility_stats),"ResultFacilityContribution",GOLD)
	_growth_report(list)
	_level_up_cards(list)
	_bond_cards(list)
	_trait_notices(list)
	if root.last_growth_summary.is_empty(): kit_line(list,loc("이번 전투 성장 기록이 없습니다.","No growth records for this battle.","本场无成长记录。"),"ResultEmptyGrowth",MUTED)
	if root._result_growth_choice_required():kit_line(list,loc("집중성장 · 한 명에게 EXP +8","Focus growth · One companion gets EXP +8","集中成长 · 一名伙伴EXP+8"),"ResultFocusHeading",GOLD)
	var geo_scale: float = ManagementKit.Tokens.geometry_scale(UISettings.text_scale, UISettings.is_touch_ui())
	var body_font: Font = ManagementKit.Fonts.font_for_role(ManagementKit.Fonts.ROLE_BODY)
	var body_px: int = ManagementKit.design_pixels("body")
	for row in root.last_growth_summary:
		var id := str(row.get("monster_id",""))
		var selected: bool = root.result_growth_choice_applied and root.result_growth_choice_monster_id == id
		var card := _child(list,Rect2(0,0,1080,68),"ResultCompanion_"+id)
		card.custom_minimum_size = Vector2(0,68)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_STOP; card.tooltip_text = _row_details(row)
		if selected:
			for child in card.get_children():
				if child is Surface: card.remove_child(child); child.queue_free()
			var highlight := StyleBoxFlat.new()
			highlight.bg_color = Color(0.16,0.12,0.22,0.90)
			highlight.border_color = ManagementKit.Tokens.DESIGN_GOLD
			highlight.set_border_width_all(2); highlight.set_corner_radius_all(ManagementKit.Tokens.DESIGN_RADIUS)
			card.add_theme_stylebox_override("panel",highlight)
		_portrait(card,id,Rect2(8,4,64,58))
		root._apply_companion_label(kit_copy(card,root._monster_companion_name(id),Rect2(84,2,180,64),20,PAPER,"ResultName_"+id),id)
		var support: Dictionary = root.growth_feedback.normalize(row.get("support_contribution",{}))
		for metric in [["Attack",300,150,int(row.get("damage_dealt",0)),false],["Healing",450,150,int(support.get("effective_healing",0)),false],["Protection",600,170,int(support.get("support_protection_applications",0)),true],["Duo",770,160,int(support.get("duo_shared_commits",0)),true]]:
			_cell(card,_measured(metric[3],metric[4]),Rect2(metric[1],18,metric[2],48),"Result%s_%s" % [metric[0],id])
			card.get_node("Result%s_%s" % [metric[0],id]).hide()
		var before_max: int = root._monster_exp_to_next(int(row.get("level_before",1)))
		var after_max: int = root._monster_exp_to_next(int(row.get("level_after",1)))
		var exp := _cell(card,"%d/%d → %d/%d" % [int(row.get("exp_before",0)),before_max,int(row.get("exp_after",0)),after_max],Rect2(500,2,250,30),"ResultExpTransition_"+id)
		exp.tooltip_text = _row_details(row)
		exp.mouse_filter = Control.MOUSE_FILTER_STOP
		_cell(card,"EXP +%d" % int(row.get("exp_gain",0)),Rect2(500,34,250,30),"ResultExpGain_"+id,GOLD)
		if root._result_growth_choice_required() and root._monster_available_for_defense(id):
			var btn_caption := loc("집중성장 선택됨","Focus growth selected","已选择集中成长") if selected else loc("집중성장 +8","Focus growth +8","集中成长+8")
			var btn_w := clampf(body_font.get_string_size(btn_caption,HORIZONTAL_ALIGNMENT_LEFT,-1,body_px).x + 42.0 * geo_scale, 168.0, 268.0)
			var btn_h := maxf(44.0, ceilf(body_font.get_height(body_px) + 18.0 * geo_scale))
			var b := kit_button(card,btn_caption,Rect2(),Callable(root,"_choose_result_growth").bind(id),"GrowthChoice_"+id,"tactical")
			b.disabled = root.result_growth_choice_applied
			if not root.result_growth_choice_applied: b.set_meta("design_ink",ManagementKit.Tokens.DESIGN_GOLD)
			b.custom_minimum_size = Vector2(btn_w, btn_h)
			b.size = Vector2(btn_w, btn_h)
			b.tooltip_text = LanguageSettings.ui_text(root.management_scene._growth_choice_preview_text(row,root._result_growth_choice_bonus()))+"\n"+LanguageSettings.ui_text(root._result_growth_preparation_summary(id))+"\n"+_row_details(row)
			if selected:
				b.add_theme_color_override("font_disabled_color",PAPER)
				b.surface._material.set_shader_parameter("top_color",Color("#6b4c1d"))
				b.surface._material.set_shader_parameter("bottom_color",Color("#38260c"))
				b.surface._material.set_shader_parameter("rim_color",ManagementKit.Tokens.DESIGN_GOLD)
			var preparation := "DAY %d · " % int(root.monster_roster[id].get("growth_preparation_day",GameState.day+1))+_preparation(id) if selected else ("—" if root.result_growth_choice_applied else loc("승리 후 1명 · 무료 +8","One after victory · Free +8","胜利后1名 · 免费+8"))
			var prep_lbl := _cell(card,preparation,Rect2(800,48,260,28),("GrowthChoicePreparation_" if selected else "GrowthChoicePreview_")+id,GOLD if selected else MUTED)
			prep_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		else:
			var note_lbl := _cell(card,"—",Rect2(800,18,260,36),"ResultNote_"+id,MUTED)
			note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_flow_companion_row(card,id)

func _flow_companion_row(card: Control, id: String) -> void:
	# Fixed columns stay aligned; their two-line cells determine row height.
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right"]: margin.add_theme_constant_override("margin_"+side,18)
	for side in ["top","bottom"]: margin.add_theme_constant_override("margin_"+side,12)
	card.add_child(margin)
	var columns := HBoxContainer.new(); columns.add_theme_constant_override("separation",14); margin.add_child(columns)
	var groups: Array=[
		[68,["ResultPortrait_"+id,"ResultMissingPortrait_"+id]],
		[228,["ResultName_"+id]],
		[252,["ResultExpTransition_"+id,"ResultExpGain_"+id]],
		[0,["GrowthChoice_"+id,"GrowthChoicePreparation_"+id,"GrowthChoicePreview_"+id,"ResultNote_"+id]]]
	for index in groups.size():
		var group: Array=groups[index]
		var column := VBoxContainer.new(); column.custom_minimum_size.x = group[0]
		if index == groups.size() - 1: column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.size_flags_vertical = Control.SIZE_SHRINK_CENTER; column.add_theme_constant_override("separation",6); columns.add_child(column)
		for child_name in group[1]:
			var child: Control = card.get_node_or_null(child_name)
			if child == null: continue
			child.reparent(column,false); child.position = Vector2.ZERO
			if child is Button and str(child.name).begins_with("GrowthChoice_"):
				child.size_flags_horizontal = Control.SIZE_SHRINK_END
			else:
				child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if child is Label: child.custom_minimum_size = Vector2.ZERO
	margin.minimum_size_changed.connect(func():card.custom_minimum_size.y=maxf(68,margin.get_combined_minimum_size().y))

func _bond_cards(parent: Control) -> void:
	var service = preload("res://scripts/systems/monsters/MonsterBond.gd")
	var rows: Array = service.result_rows(root.last_growth_summary)
	for id in root.result_summary.get("bond_effects",{}):
		if rows.any(func(row): return str(row.get("monster_id",""))==str(id)): continue
		var bond: int = int(root.monster_roster.get(id,{}).get("bond",0))
		rows.append({"monster_id":id,"bond_before":bond,"bond_after":bond,"bond_gain":0,"bond_effects":root.result_summary.bond_effects[id]})
	var expanded: bool = root.get_meta("result_bond_cards_expanded",false)
	var limit: int = rows.size() if expanded else mini(int(service.catalog.bundle_size),rows.size())
	if limit > 0:
		var geo_scale: float = ManagementKit.Tokens.geometry_scale(UISettings.text_scale, UISettings.is_touch_ui())
		var body_font: Font = ManagementKit.Fonts.font_for_role(ManagementKit.Fonts.ROLE_BODY)
		var body_px: int = ManagementKit.design_pixels("body")
		var mem_w: float = body_font.get_string_size(service.text("memory"),HORIZONTAL_ALIGNMENT_LEFT,-1,body_px).x + 40.0 * geo_scale + 56.0
		var cols: int = clampi(floori(1118.0 / maxf(280.0, mem_w)), 1, mini(3, limit))
		var grid := GridContainer.new()
		grid.name = "ResultBondGrid"
		grid.columns = cols
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation",14)
		grid.add_theme_constant_override("v_separation",12)
		parent.add_child(grid)
		for index in range(limit):
			var row: Dictionary = rows[index]
			var id := str(row.monster_id)
			var body: VBoxContainer = root.management_scene.monster_ui.card(grid,"ResultBondCard_"+id,24)
			var panel_box: Control = body.get_parent()
			panel_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
			panel_box.set_meta("bond_card",row.duplicate(true))
			var header_row := kit_flow(body)
			header_row.add_theme_constant_override("separation",10)
			var mini_art := _art_thumb(header_row,id)
			if mini_art != null: mini_art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var caption: String = service.text("change") % [root._monster_companion_name(id),int(row.get("bond_gain",0)),int(row.get("bond_before",0)),int(row.get("bond_after",0))]
			var bond_label := kit_line(header_row,caption,"ResultBondChange_"+id,GOLD)
			bond_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			root._apply_companion_label(bond_label,id,caption)
			for key in row.get("bond_effects",{}):
				if int(row.bond_effects[key])>0: kit_line(body,service.text(key)+" "+str(int(row.bond_effects[key])),"ResultBondEffect_"+id+"_"+key)
			if int(row.get("bond_before",0))/25 < int(row.get("bond_after",0))/25:
				kit_line(body,service.text("rank") % [service.rank_name(int(row.bond_before)),service.rank_name(int(row.bond_after))],"ResultBondRank_"+id)
			var memories: Array = row.get("new_memory_ids",[]).duplicate()
			var memory_id := str(row.get("unlocked_memory_id",""))
			if memories.is_empty() and memory_id!="": memories.append(memory_id)
			for unlocked in memories:
				var button := kit_button(body,service.text("memory"),Rect2(),Callable(root,"_open_result_memory").bind(id,str(unlocked)),"ResultMemory_"+id+"_"+str(unlocked))
				button.tooltip_text = LanguageSettings.ui_text(str(DataRegistry.memory_entry(str(unlocked)).get("title","")))
	if rows.size()>int(service.catalog.bundle_size):
		var more_bonds := kit_button(parent,service.text("less") if expanded else service.text("more") % (rows.size()-limit),Rect2(),Callable(root,"_toggle_result_bond_cards"),"ResultMoreBonds")
		more_bonds.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		more_bonds.custom_minimum_size.x = 240

func _art_thumb(parent: Control, id: String) -> TextureRect:
	var path: String = root.management_scene.monster_portrait_path(id)
	if path == "" or not ResourceLoader.exists(path): return null
	var thumb: TextureRect = root.management_scene.monster_ui._art(parent,id,Vector2(34,34),false,path)
	thumb.name = "ResultBondIcon_"+id
	thumb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return thumb

func _level_up_cards(parent: Control) -> void:
	expanded_levels=bool(root.get_meta("result_level_cards_expanded",false))
	var rows := GrowthView.level_rows(root.last_growth_summary)
	var limit: int = rows.size() if expanded_levels else mini(int(GrowthView.catalog.bundle_size),rows.size())
	for index in range(limit): _build_growth_card(parent,rows[index])
	if rows.size() > int(GrowthView.catalog.bundle_size):
		var more_lv := kit_button(parent,GrowthView.text("less") if expanded_levels else GrowthView.text("more") % (rows.size()-limit),Rect2(),Callable(root,"_toggle_result_level_cards"),"ResultMoreLevelUps")
		more_lv.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		more_lv.custom_minimum_size.x = 240

func _build_growth_card(parent: Control, row: Dictionary) -> void:
	var model := GrowthView.level_card(root,row)
	var id: String=model.monster_id
	var body: VBoxContainer=root.management_scene.monster_ui.card(parent,"ResultLevelUpCard_"+id,24)
	body.get_parent().set_meta("level_card",model)
	var columns:=HBoxContainer.new();columns.add_theme_constant_override("separation",16);body.add_child(columns)
	_portrait(columns,id,Rect2(0,0,56,60))
	var summary:=VBoxContainer.new();summary.size_flags_horizontal=Control.SIZE_EXPAND_FILL;summary.size_flags_stretch_ratio=1.6;columns.add_child(summary)
	var progress:=VBoxContainer.new();progress.size_flags_horizontal=Control.SIZE_EXPAND_FILL;columns.add_child(progress)
	var caption: String = GrowthView.text("level_up") % [root._monster_companion_name(id),model.before_level,model.after_level]
	root._apply_companion_label(kit_line(summary,caption,"LevelUpTitle_"+id,GOLD),id,caption)
	kit_line(summary,GrowthView.text("stats") % [model.before.max_hp,model.after.max_hp,model.before.atk,model.after.atk,model.before.def,model.after.def],"LevelUpStats_"+id).set_meta("design_ink",ManagementKit.Tokens.DESIGN_UP)
	if GrowthView.Growth.catalog.species_types.get(id,"")=="support":
		kit_line(summary,GrowthView.text("support") % [roundi(model.before.support_effect_multiplier*100),roundi(model.after.support_effect_multiplier*100)],"LevelUpSupport_"+id).set_meta("design_ink",ManagementKit.Tokens.DESIGN_UP)
	var exp_row:=HBoxContainer.new();exp_row.add_theme_constant_override("separation",20);progress.add_child(exp_row)
	var exp_copy:=kit_line(exp_row,"EXP %d / %d" % [model.exp,model.next_exp],"LevelUpExp_"+id)
	exp_copy.custom_minimum_size.x=exp_copy.get_theme_font("font").get_string_size(exp_copy.text,HORIZONTAL_ALIGNMENT_LEFT,-1,ManagementKit.Tokens.font_size(26,UISettings.text_scale,UISettings.is_touch_ui())).x+4
	var bar := ProgressBar.new()
	bar.show_percentage=false; bar.custom_minimum_size.y=14
	bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bar.size_flags_vertical=Control.SIZE_SHRINK_CENTER;bar.custom_minimum_size.x=80
	bar.max_value=model.next_exp; bar.value=model.exp
	exp_row.add_child(bar)
	ManagementKit.inherit_theme(bar,kit_theme())
	_trait_notice(progress,id)

func _trait_notice(parent: Control, id: String) -> void:
	var pending: Array=GrowthView.Growth.Traits.pending(id,root.monster_roster.get(id,{}))
	if pending.is_empty(): return
	var tiers: Array[String]=[]
	for tier in pending: tiers.append(str(tier))
	var actions:=HBoxContainer.new();actions.add_theme_constant_override("separation",24);parent.add_child(actions)
	var notice:=kit_line(actions,loc("특성 · Lv.%s","Traits · Lv.%s","特性 · Lv.%s") % "/".join(tiers),"ResultTraitNotice_"+id,GOLD)
	notice.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	notice.tooltip_text=GrowthView.text("pending") % "/".join(tiers)
	var names: Array[String]=[]
	for entry in GrowthView.Growth.Traits.choices(id,int(pending[0])): names.append(GrowthView.Growth.Traits.text(entry,"name")+": "+GrowthView.Growth.Traits.text(entry,"description"))
	var choice := kit_button(actions,loc("특성 고르기","Choose trait","选择特性"),Rect2(),Callable(root,"_open_result_trait_choices").bind(id),"ResultTraitChoice_"+id)
	choice.custom_minimum_size.x=choice.get_theme_font("font").get_string_size(choice.text,HORIZONTAL_ALIGNMENT_LEFT,-1,maxi(choice.get_theme_font_size("font_size"),UISettings.scaled_font_size(26))).x+choice.get_theme_stylebox("normal").get_minimum_size().x+8
	choice.tooltip_text=" / ".join(names)

func _trait_notices(parent: Control) -> void:
	# Cards already carry their own notice; older pending choices remain reachable.
	var shown: Array=[]
	var rows := GrowthView.level_rows(root.last_growth_summary)
	var limit: int=rows.size() if expanded_levels else mini(int(GrowthView.catalog.bundle_size),rows.size())
	for index in range(limit): shown.append(str(rows[index].monster_id))
	for pending in root._pending_trait_choices():
		var id: String=pending.monster_id
		if id in shown: continue
		shown.append(id); _trait_notice(parent,id)

func _growth_report(parent: Control) -> void:
	var report: Dictionary=root.result_summary.get("growth_report",{})
	if not report.is_empty(): kit_line(parent,GrowthView.report_text(report),"ResultGrowthReport",GOLD)
	var review := GrowthView.retrospect(root)
	if review.is_empty(): return
	var body: VBoxContainer=root.management_scene.monster_ui.card(parent,"ResultGrowthRetrospect",16)
	kit_line(body,GrowthView.text("retrospect") % GameState.day,"GrowthRetrospectTitle",GOLD)
	var row:=HBoxContainer.new();row.add_theme_constant_override("separation",24);body.add_child(row)
	for item in [[loc("평균 레벨","Average level","平均等级"),"%.1f → %.1f"%[review.before,review.after],"Average"],[loc("가장 큰 성장","Most growth","成长最多"),root._monster_companion_name(review.best_id)+" +"+str(review.gain) if review.best_id!="" else "—","Most"],[loc("고른 특성","Chosen traits","已选特性"),str(review.traits),"Traits"]]:
		var cell: VBoxContainer=root.management_scene.monster_ui.card(row,"GrowthStat"+str(item[2]))
		kit_line(cell,str(item[0]),"GrowthRetrospectLabel"+str(item[2]),MUTED).set_meta("design_font_role","support")
		kit_line(cell,str(item[1]),"GrowthRetrospect"+str(item[2])).set_meta("design_font_role","key")

func _training_preview(screen: Control, rect: Rect2, final_battle: bool) -> void:
	var pane := _child(screen,rect,"ResultTrainingPreview")
	var id: String = root.result_growth_choice_monster_id
	if not root.monster_roster.has(id):
		id = str(root.last_growth_summary[0].get("monster_id","")) if not root.last_growth_summary.is_empty() else ""
	var available: bool = root.monster_roster.has(id)
	if available: _portrait(pane,id,Rect2(24,(rect.size.y-44.0)*0.5,44,44))
	var width := rect.size.x-104.0
	var win: bool = root.result_summary.get("win",false)
	if final_battle or not win or not available:
		# The action buttons already explain how to proceed.
		pane.hide()
		return
	var body := HBoxContainer.new(); body.position = Vector2(80,24); body.size = Vector2(width,rect.size.y-48.0)
	body.add_theme_constant_override("separation",14); pane.add_child(body)
	var companion := kit_line(body,loc("다음 DAY 훈련","Next DAY training","下一天训练"),"ResultTrainingCompanion",GOLD)
	companion.size_flags_horizontal = Control.SIZE_EXPAND_FILL; companion.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	companion.set_meta("design_font_role","section")
	var cost_row := HBoxContainer.new(); cost_row.add_theme_constant_override("separation",10); body.add_child(cost_row)
	cost_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var icon := ManagementKit.image("gold",24)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER; cost_row.add_child(icon)
	var price := kit_line(cost_row,str(root.MONSTER_TRAINING_COST.gold),"ResultTrainingCost")
	price.set_meta("design_font_role","key")
	var experience := kit_line(cost_row,"EXP +%d" % root.MONSTER_TRAINING_EXP,"ResultTrainingExperience",MUTED)
	experience.set_meta("design_font_role","support")
	experience.custom_minimum_size.x = experience.get_theme_font("font").get_string_size(experience.text,HORIZONTAL_ALIGNMENT_LEFT,-1,ManagementKit.design_pixels("support")).x+8
	price.custom_minimum_size.x = price.get_theme_font("font").get_string_size(price.text,HORIZONTAL_ALIGNMENT_LEFT,-1,ManagementKit.design_pixels("key")).x+8
	pane.tooltip_text = root._monster_companion_name(id)+" · "+loc("다음 DAY 준비에서 훈련","Train during next DAY preparation","下一天备战时训练")
	if root.result_growth_choice_applied:
		var next: Dictionary = root.management_scene.monster_ui.training_preview(id)
		var roster: Dictionary = root.monster_roster[id]
		pane.tooltip_text += "\nLv.%d → %d · EXP %d → %d" % [int(roster.level),int(next.level),int(roster.exp),int(next.exp)]
		var day: int = int(roster.get("growth_preparation_day",GameState.day+1))
		pane.tooltip_text += "\nDAY %d · " % day+LanguageSettings.ui_text(root._result_growth_preparation_summary(id))

func _details(screen: Control, model: Dictionary) -> void:
	details = _child(screen,Rect2(340,130,1240,780),"ResultDetailsPanel")
	root.management_scene.monster_ui._glass(details,0.95)
	details.z_index = 40
	var column := kit_content(details,24)
	var header := kit_flow(column)
	var title_lbl := kit_line(header,loc("상세 기록","Battle details","详细记录"),"ResultDetailsHeading",GOLD)
	title_lbl.set_meta("design_font_role","section")
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var close_btn := kit_button(header,loc("닫기","Close","关闭"),Rect2(),Callable(details,"hide"),"ResultDetailsClose")
	close_btn.custom_minimum_size.x = 180
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var body := kit_flow(scroll,true)
	kit_line(body,LanguageSettings.ui_text(str(model.get("primary_cause_label",""))),"ResultObservation",GOLD)
	kit_line(body,LanguageSettings.ui_text(str(model.get("decision_feedback",{}).get("summary",""))),"ResultDecisionFeedback",MUTED)
	kit_line(body,LanguageSettings.ui_text(str(model.get("facility_feedback",""))),"ResultFacilityFeedback",PAPER)
	for metric in model.get("core_metrics",[]):
		kit_line(body,LanguageSettings.ui_text(str(metric.label))+" "+LanguageSettings.ui_text(str(metric.value)))
	for row in root.last_growth_summary:
		var id: String=str(row.get("monster_id",""))
		var card: VBoxContainer=root.management_scene.monster_ui.card(body,"ResultDetailCard_"+id)
		root._apply_companion_label(kit_line(card,root._monster_companion_name(id),"ResultDetailName_"+id,GOLD),id)
		kit_line(card,_row_details(row),"ResultDetail_"+id,MUTED)
	for row in model.get("conditional_alerts",[]): kit_line(body,LanguageSettings.ui_text(str(row.label)+" "+str(row.value)))
	var balance: Dictionary = model.get("resource_balance",{})
	if not balance.is_empty():
		var delta: Dictionary = balance.get("delta",{})
		kit_line(body,LanguageSettings.ui_text("최종 순변동" if bool(model.get("win",false)) else "재도전 복구 후 순변동")+" · "+LanguageSettings.ui_text("금화 %+d / 마력 %+d" % [int(delta.get("gold",0)),int(delta.get("mana",0))]),"ResultResourceBalance",GOLD)
		kit_line(body,LanguageSettings.ui_text("전투 시작부터 결산 완료까지의 변화입니다. 다음 날 수입은 포함하지 않습니다."))
		for item in [["gold","금화"],["mana","마력"],["food","식량"],["infamy","악명"]]:
			kit_line(body,"%s: %d → %d (%+d)" % [LanguageSettings.ui_text(item[1]),int(balance.get("before",{}).get(item[0],0)),int(balance.get("after",{}).get(item[0],0)),int(delta.get(item[0],0))])
	if str(model.get("retry_action_label","")) != "": kit_line(body,LanguageSettings.ui_text(str(model.retry_action_label)),"ResultRetryAction",GOLD)
	var next_text: String = root.growth_feedback.next_choice() if root._is_regular_campaign_final_battle() and bool(model.get("win",false)) else ""
	if next_text != "": kit_line(body,next_text,"ResultNextBuildChoice",GOLD)
	details.hide()
