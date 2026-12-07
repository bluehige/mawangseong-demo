extends "res://scripts/ui/ManagementWorkspaceUI.gd"
const Tabs = preload("res://scripts/ui/kit/KitTabs.gd")
const StatBar = preload("res://scripts/ui/kit/KitStatBar.gd")
const Contracts = preload("res://scripts/systems/contracts/ContractRosterService.gd")
var active_tab := "growth"

static func normalize_tab(tab: String) -> String:
	match tab:
		"training","traits","growth": return "growth"
		"skills","promotion","combat": return "combat"
		"care","records","family": return "family"
		"memory","duo","bonds": return "bonds"
	return "growth"
var list_mode := "owned"
var inspected_id := ""
var codex_id := ""
var last_training: Dictionary = {}
var promotion_choice := 0
var promotion_stats_open := false
var trait_pending_id := ""
var trait_pending_monster := ""
var action_footer: VBoxContainer
var nickname_input: LineEdit

func loc(ko: String, en: String, zh: String) -> String:
	return root.continuity.localized(ko,en,zh)

func build_monster() -> void:
	shared_theme = null
	action_footer = null
	_background()
	root._ensure_selected_monster_available_for_defense()
	if inspected_id == "" or not root.monster_roster.has(inspected_id) or root._monster_available_for_defense(inspected_id): inspected_id = root.selected_monster_id
	var rail_height := maxf(58,ceilf(ManagementKit.base_theme().default_font.get_height(ManagementKit.design_pixels("key"))+22))
	var pane_top := 16+rail_height+12
	var rail_w := 1040.0
	var rail := kit_panel(Rect2((1920.0-rail_w)*0.5,16,rail_w,rail_height),"MonsterResourceRail")
	for i in range(4):
		var resource: String = ["gold","mana","food","infamy"][i]
		var icon := ManagementKit.image(resource,30)
		icon.position = Vector2(24+i*204,(rail_height-30)/2)
		rail.add_child(icon)
		var res_label := kit_copy(rail,str(GameState.get(resource)),Rect2(62+i*204,10,158,rail_height-20),28,PAPER,"MonsterResource_"+resource)
		res_label.set_meta("design_font_role","key")
		res_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var day_copy := kit_copy(rail,"DAY %02d" % GameState.day,Rect2(856,10,160,rail_height-20),22,GOLD)
	day_copy.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	day_copy.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_preserve_layout(rail)
	var left := kit_panel(Rect2(230,pane_top,312,1056-pane_top),"MonsterRosterPanel")
	var column := kit_content(left,16)
	kit_line(column,loc("동료","Companions","伙伴"),"",GOLD)
	var scopes := HFlowContainer.new()
	scopes.name = "MonsterListScopes"
	scopes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(scopes)
	for scope in [["owned",loc("보유","Owned","持有")],["codex",loc("도감","Codex","图鉴")]]:
		var b := kit_button(scopes,scope[1],Rect2(),_scope.bind(scope[0]),"MonsterScope_"+scope[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_meta("readable_compact_padding",true); b._sync_surface()
		b.set_meta("kit_selected",list_mode == scope[0])
		b.selected_marker=list_mode == scope[0]
		b.theme_type_variation = "KitPrimary" if list_mode == scope[0] else "Button"
		b.surface.sync(b)
	var scroll := ScrollContainer.new()
	scroll.name = "MonsterRosterScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	column.add_child(scroll)
	var list := kit_flow(scroll,true)
	var ids: Array = root.monster_roster.keys() if list_mode == "owned" else DataRegistry.update2_contracts.keys()
	if list_mode == "codex": ids = root.monster_roster.keys() + ids.filter(func(value): return not root.monster_roster.has(value))
	for value in ids:
		var id := str(value)
		var owned: bool = root.monster_roster.has(id)
		var caption: String = root._monster_companion_name(id) if owned else "???"
		var status: Dictionary = root._monster_roster_status(id) if owned else {}
		var detail := "Lv.%d · %s" % [int(root.monster_roster[id].get("level",1)),loc("대기","Bench","待命") if str(status.state)=="reserve" else loc("지원","Support","支援") if str(status.state)=="support" else loc("휴식","Away","休整") if str(status.state)=="unavailable" else loc("출전","Field","出战")] if owned else loc("다음 회차","Next run","下周目")
		if owned and not root.MonsterGrowth.Traits.pending(id, root.monster_roster[id]).is_empty():
			detail += " ◇"
		var target: String = root.management_scene._tutorial_monster_target_id(id) if list_mode == "owned" and root._monster_available_for_defense(id) else "MonsterRoster_"+id
		if target == "": target = "MonsterRoster_"+id
		var row := kit_button(list,"",Rect2(),_select_owned.bind(id) if list_mode == "owned" else _select_codex.bind(id),target,"tactical")
		row.custom_minimum_size.y = 88 if UISettings.is_touch_ui() else 74
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var content := kit_content(row,12)
		var h := kit_flow(content)
		var art := _art(h,id,Vector2(44,50),not owned)
		art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var words := kit_flow(h,true)
		words.add_theme_constant_override("separation",2)
		var name_copy := kit_line(words,caption,"RosterName_"+id,GOLD if id == inspected_id else PAPER)
		name_copy.set_meta("reading_single_line",true)
		if owned: root._apply_companion_label(name_copy,id)
		var state_copy:=kit_line(words,detail,"RosterState_"+id,MUTED)
		state_copy.set_meta("reading_single_line",true)
		row.tooltip_text=name_copy.text+" · "+state_copy.text
		if detail.ends_with("◇"):row.tooltip_text+=loc("\n◇ 고를 특성 있음","\n◇ Trait available","\n◇ 有特性可选")
		var row_margin: Control=content.get_parent()
		row_margin.minimum_size_changed.connect(func():row.custom_minimum_size.y=maxf(88 if UISettings.is_touch_ui() else 74,row_margin.get_combined_minimum_size().y))
		row.set_meta("kit_selected",id == (codex_id if list_mode == "codex" else inspected_id))
		row.selected_marker=row.get_meta("kit_selected",false)
		row.theme_type_variation = "KitPrimary" if row.get_meta("kit_selected",false) else "Button"
		row.surface.sync(row)
	if root._contract_roster_available():
		var roster_button := kit_button(column,loc("편성","Roster","编组"),Rect2(),Callable(root,"_open_contract_roster"),"MonsterContractRoster")
		roster_button.tooltip_text = loc("계약 동료 · 출전·예비 편성","Contract companions · Deployment and reserves","契约伙伴 · 出战与待命编组")
	var back_text := preload("res://scripts/systems/monsters/GrowthPresentation.gd").text("back_result") if root.result_trait_return else (loc("기록실로","Records","返回记录室") if root.records_companion_return else loc("관리로","Back","返回管理"))
	var back_btn := kit_button(column,back_text,Rect2(),Callable(root,"_return_from_monster_records"),"MonsterBackButton","utility","close")
	back_btn.custom_minimum_size.y = 50
	_glass(left,0.85)
	_preserve_layout(left)
	if list_mode == "codex":
		_codex()
		ManagementKit.design_screen(left,"")
		return
	var id: String = inspected_id
	var pane := kit_panel(Rect2(558,pane_top,1132,1056-pane_top),"MonsterGrowthTools")
	if id == "" or not root.monster_roster.has(id): return
	var roster: Dictionary = root.monster_roster[id]
	var data := DataRegistry.monster(id)
	_glass(pane,0.48)
	var main := kit_content(pane,24)
	if GameState.day in [2,3]:
		kit_line(main,loc("DAY 2~3: 몬스터 1명 특화를 고르면 전투 가능", "DAY 2–3: Choose a specialization for one monster to start battle.", "第2~3天：为1名怪物选择专精后即可战斗。"),"RequiredSpecializationNotice",GOLD)
	var columns := kit_flow(main)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation",20)
	var display_name: String=root._monster_companion_name(id)
	if str(roster.get("nickname",""))=="":display_name=LanguageSettings.ui_text(display_name)
	var hero_width := 304.0
	var name_font: Font=ManagementKit.Fonts.font_for_role(ManagementKit.Fonts.ROLE_EMPHASIS)
	for word in display_name.split(" ",false):hero_width=maxf(hero_width,name_font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,ManagementKit.design_pixels("key")).x+56)
	hero_width=ceilf(hero_width/8)*8
	var hero := Panel.new()
	var hero_style:=StyleBoxFlat.new();hero_style.bg_color=Color("151020df");hero_style.border_color=LINE;hero_style.set_border_width_all(1);hero_style.set_corner_radius_all(ManagementKit.Tokens.DESIGN_RADIUS)
	hero.add_theme_stylebox_override("panel",hero_style)
	hero.name = "MonsterHero"
	hero.custom_minimum_size.x = hero_width
	hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_child(hero)
	# S1/tutorial callers read the first label of this named detail.
	var header := VBoxContainer.new()
	header.name = "MonsterSelectedDetail"
	header.position = Vector2(24,24)
	header.size = Vector2(hero_width-48,260)
	header.add_theme_constant_override("separation",14)
	hero.add_child(header)
	root._apply_companion_label(kit_copy(header,root._monster_companion_name(id),Rect2(0,0,hero_width-48,60),42,GOLD,"MonsterName"),id)
	var status: Dictionary = root._monster_roster_status(id)
	var role_copy: String=LanguageSettings.presentation_text(hud.role_display_name(str(root._monster_promotion_rule(id).get("role_tag",roster.get("role_tag",data.get("role",""))))))
	kit_copy(header,role_copy.replace("·","\n").replace("、","\n").replace("，","\n").replace(",","\n"),Rect2(0,70,hero_width-48,70),30,PAPER,"MonsterRole")
	kit_copy(header,"Lv.%d" % int(roster.get("level",1)),Rect2(0,150,hero_width-48,54),36,GOLD,"MonsterLevel")
	kit_copy(header,loc("유대 %d/100 · %s","Bond %d/100 · %s","羁绊 %d/100 · %s") % [int(roster.get("bond",0)),LanguageSettings.ui_text(root._monster_bond_rank_name(int(roster.get("bond",0))))],Rect2(0,210,hero_width-48,54),26,MUTED,"MonsterBond")
	kit_copy(header,LanguageSettings.ui_text(str(status.label)),Rect2(0,0,hero_width-48,48),22,MUTED,"MonsterDeployment")
	var art := _art(hero,id,Vector2(260,280))
	var fit_portrait := func():
		var bottom_y: float = maxf(header.position.y + header.size.y + 80.0, hero.size.y - 24.0)
		var available: float = maxf(32.0, bottom_y - (header.position.y + header.size.y + 18.0))
		var extent: Vector2 = art.texture.get_size() * minf((hero_width - 48.0) / art.texture.get_width(), minf(290.0, available) / art.texture.get_height())
		art.custom_minimum_size = extent; art.size = extent
		art.position = Vector2((hero_width - extent.x) * 0.5, bottom_y - extent.y - 12.0)
	header.resized.connect(fit_portrait); hero.resized.connect(fit_portrait); fit_portrait.call()
	var tools := kit_flow(columns,true)
	tools.add_theme_constant_override("separation",16)
	var tabs := Tabs.new()
	tabs.name = "MonsterTabs"
	tabs.add_theme_constant_override("v_separation",10)
	tabs.add_theme_constant_override("h_separation",8)
	tools.add_child(tabs)
	var current_tab := normalize_tab(active_tab)
	var has_pending_traits: bool = not root.MonsterGrowth.Traits.pending(id, roster).is_empty()
	var entries: Array = [
		{"id":"growth","label":loc("성장","Growth","成长")+(" ◇" if has_pending_traits else ""),"icon":"experience"},
		{"id":"combat","label":loc("전투","Combat","战斗"),"icon":"tactics"},
		{"id":"family","label":loc("식구","Family","家人"),"icon":"log"},
		{"id":"bonds","label":loc("인연","Bonds","羁绊"),"icon":"encyclopedia"},
	]
	tabs.set_tabs(entries,current_tab)
	tabs.tab_selected.connect(_tab)
	ManagementKit.inherit_theme(tabs,kit_theme())
	var tab_font: Font = ManagementKit.Fonts.font_for_role(ManagementKit.Fonts.ROLE_BODY)
	var tab_px: int = ManagementKit.design_pixels("body")
	for key in tabs._buttons:
		var tab: Button = tabs._buttons[key]
		tab.name = "MonsterTab_"+key
		tab.add_theme_font_size_override("font_size",tab_px)
		tab.add_theme_constant_override("icon_max_width",24)
		tab.set_meta("readable_compact_padding",true)
		# Measure with the exact design body size so all 4 tabs stay on one clean row.
		var caption: String=entries.filter(func(entry):return str(entry.id)==str(key))[0].label
		tab.set_meta("authored_caption",caption)
		tab.custom_minimum_size.x=tab_font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,tab_px).x+tab.get_theme_stylebox("normal").get_minimum_size().x+24+tab.get_theme_constant("h_separation")+10
	var body_scroll := ScrollContainer.new()
	body_scroll.name = "MonsterGrowthScroll"
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_scroll.follow_focus = true
	tools.add_child(body_scroll)
	var body := kit_flow(body_scroll,true)
	action_footer = kit_flow(tools,true) as VBoxContainer
	action_footer.name = "MonsterActionFooter"
	match current_tab:
		"growth":
			_training(body,id,roster,root._scaled_monster_stats(id))
			_traits(body,id,roster)
		"combat":
			if active_tab == "promotion" or GameState.day >= 12:
				_promotion(body,id)
				_skills(body,id)
				_specialization(body,id)
			else:
				_skills(body,id)
				_specialization(body,id)
				_promotion(body,id)
		"family":
			var bond_service = preload("res://scripts/systems/monsters/MonsterBond.gd")
			kit_line(body,bond_service.text("personality") % bond_service.personality(id),"MonsterPersonality",MUTED)
			_care(body,id)
			_nickname(body,id,roster)
			_personal_records(body,id,roster)
		"bonds":
			root.management_scene.memory_archive_ui.build_tab(body,id)
			_duo(body,id)
	var primary_id: String = ""
	if current_tab == "growth":
		primary_id = "TraitConfirmButton" if active_tab == "traits" or (has_pending_traits and trait_pending_id != "") else "MonsterTrainingButton"
	elif current_tab == "combat":
		primary_id = "PromotionOption%d" % promotion_choice
	elif current_tab == "family":
		primary_id = "MonsterNicknameSave"
	ManagementKit.design_screen(root.ui_layer,primary_id)
	_preserve_layout(pane)

func _nickname(parent: Control, id: String, roster: Dictionary) -> void:
	var service = preload("res://scripts/systems/monsters/MonsterBond.gd")
	kit_line(parent,loc("별명 · 최대 6자","Nickname · Up to 6 letters","昵称 · 最多6字"),"NicknameLabel",MUTED)
	var row := kit_flow(parent)
	nickname_input = LineEdit.new()
	nickname_input.name = "MonsterNicknameInput"
	nickname_input.text = str(roster.get("nickname",""))
	nickname_input.placeholder_text = root._monster_companion_name(id)
	nickname_input.max_length = 24
	nickname_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nickname_input.add_theme_font_size_override("font_size",UISettings.scaled_font_size(26))
	row.add_child(nickname_input)
	nickname_input.tooltip_text=service.text("nickname")
	var save_name:=kit_button(row,loc("저장","Save","保存"),Rect2(),_save_nickname.bind(id),"MonsterNicknameSave")
	save_name.custom_minimum_size.x=140
	nickname_input.text_submitted.connect(func(_value): _save_nickname(id))

func _care(parent: Control, id: String) -> void:
	var service = preload("res://scripts/systems/monsters/MonsterBond.gd")
	var used: int = int(root.bond_care_state.get("used",0)) if int(root.bond_care_state.get("day",0))==GameState.day else 0
	kit_line(parent,loc("오늘 돌보기","Care today","今日照料")+"  "+("● ".repeat(maxi(0,int(service.catalog.care.daily_limit)-used))+"○ ".repeat(mini(used,int(service.catalog.care.daily_limit)))),"CareLimit",GOLD)
	var actions:=HBoxContainer.new();actions.add_theme_constant_override("separation",16);parent.add_child(actions)
	for action in service.catalog.care.actions:
		var button := kit_button(actions,service.text(str(action)),Rect2(),_care_action.bind(id,str(action)),"Care_"+str(action))
		button.set_meta("design_equal_height_group","care")
		button.custom_minimum_size.y=58 if UISettings.is_touch_ui() else 50
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.disabled = used>=int(service.catalog.care.daily_limit) or root.result_trait_return or (root.records_companion_return and root.records_return_screen!=Constants.SCREEN_MANAGEMENT) or (action=="snack" and GameState.food<int(service.catalog.care.actions.snack.food))
	var rank:=clampi(int(root.monster_roster[id].get("bond",0))/25,0,4)
	var effects: Array[String]=[loc("전투 효과 없음","No battle effect","暂无战斗效果"),loc("전투 시작 시 보호막 8%","8% max HP shield at start","开战时获得8%生命护盾"),loc("첫 공격 피해 -25%","First hit -25% damage","首次受击伤害-25%"),loc("HP 35% 이하 치명타 1회 버팀","Survive 1 fatal hit <=35% HP","HP35%以下抵挡1次致命伤"),loc("위기 시 체력 12% 회복","Heal 12% HP in danger","危急时恢复12%生命")]
	var buff_val = root.monster_roster[id].get("care_battle_buff",{})
	if buff_val is Dictionary and not buff_val.is_empty():
		kit_line(parent,service.text("care_snack_buff"),"CareSnackBuff",GOLD)
	var now:=kit_line(parent,loc("지금 · %s","Now · %s","当前 · %s") % effects[rank],"BondEffectsHint",GOLD)
	now.tooltip_text=service.text("effects_hint");now.mouse_filter=Control.MOUSE_FILTER_PASS
	kit_line(parent,loc("다음 · 유대 %d에서 %s","Next · At %d bond: %s","下阶段 · 羁绊%d：%s") % [(rank+1)*25,effects[rank+1]] if rank<4 else loc("마지막 유대 단계입니다","Highest bond rank","已达最高羁绊阶段"),"BondNextEffect",MUTED)
	if int(root.bond_care_state.get("day",0))==GameState.day and str(root.bond_care_state.get("monster_id",""))==id:
		kit_line(parent,root._monster_companion_name(id)+" · "+str(root.bond_care_state.get("response","")),"CareResponse",PAPER)

func _care_action(id: String, action: String) -> void:
	if root._care_for_monster(id,action).get("ok",false): root._set_screen(Constants.SCREEN_MONSTER,false)

func _personal_records(parent: Control, id: String, roster: Dictionary) -> void:
	var service = preload("res://scripts/systems/monsters/MonsterBond.gd")
	var record: Dictionary = roster.get("personal_record",{})
	var body := card(parent,"MonsterPersonalRecord_"+id,16)
	kit_line(body,service.text("records"),"PersonalRecordTitle",GOLD)
	if not record.has("days_together") and not record.has("joined_day"):
		kit_line(body,service.text("no_records"),"PersonalRecordEmpty",MUTED)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",24)
	grid.add_theme_constant_override("v_separation",8)
	body.add_child(grid)
	for key in ["days_together","kills","blocked_damage","healing","mvp_count","joined_day","promotion_day"]:
		var row:=kit_flow(grid);row.add_theme_constant_override("separation",12)
		var caption: String=loc("함께한 날","Days together","相伴天数") if key=="days_together" else service.text(key)
		var label:=kit_line(row,caption,"PersonalRecord_"+key,MUTED);label.set_meta("design_font_role","support")
		label.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		var value:=kit_line(row,str(int(record[key])) if record.has(key) else "—","PersonalRecordValue_"+key)
		value.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var best_body:=card(parent,"PersonalBestCard")
	kit_line(best_body,loc("최고 기록","Personal best","最佳纪录"),"PersonalBestTitle",GOLD)
	for key in ["damage","kills","healing","blocked"]:
		var best: Dictionary = record.get("best",{}).get(key,{})
		if not best.is_empty():kit_line(best_body,service.text("best_"+key) % [int(best.value),int(best.day)],"PersonalBest_"+key,PAPER)

func _save_nickname(id: String) -> void:
	root._set_monster_nickname(id,nickname_input.text)

func _traits(parent: Control, id: String, roster: Dictionary) -> void:
	var service = root.MonsterGrowth.Traits
	kit_line(parent,loc("나중에 골라도 돼요", "You can choose later", "可以稍后选择"),"TraitDeferNotice",MUTED)
	kit_line(parent,loc("첫 선택 무료 · 변경 %d금화", "First choice free · Change: %d gold", "首次免费 · 更换%d金币") % int(service.catalog.respec_gold),"TraitRespecCost",GOLD)
	var selected: Array = service.selected(id, int(roster.get("level",1)), roster.get("selected_traits",[]))
	for tier in service.catalog.tiers:
		var unlocked: bool = int(roster.get("level",1)) >= int(tier)
		var group := card(parent,"TraitTier_"+str(int(tier)),12)
		kit_line(group,"Lv.%d · %s" % [int(tier),loc("선택 가능", "Available", "可选择") if unlocked else loc("미도달", "Locked", "未达到")],"",GOLD)
		var alternatives:=HBoxContainer.new();alternatives.add_theme_constant_override("separation",32);group.add_child(alternatives)
		for entry in service.choices(id,int(tier)):
			var taken: bool = selected.has(entry)
			var replace: bool = selected.any(func(value): return int(value.level)==int(tier))
			var choice := kit_button(alternatives,"",Rect2(),_preview_trait.bind(id,str(entry.id)),"TraitChoice_"+str(entry.id))
			choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL;choice.set_meta("design_equal_height_group","tier"+str(tier))
			choice.set_meta("kit_selected",taken or (trait_pending_monster==id and trait_pending_id==str(entry.id)))
			var option:=kit_content(choice,24)
			fit_choice_card(choice,option)
			kit_line(option,service.text(entry,"name")+(" ✓" if taken else ""),"TraitName_"+str(entry.id))
			kit_line(option,service.text(entry,"description"),"TraitDescription_"+str(entry.id),PAPER)
			choice.disabled = not unlocked or taken or (replace and GameState.gold < int(service.catalog.respec_gold))
	var footer_row: Control = action_footer.get_node_or_null("GrowthFooterActions")
	var confirm_parent: Control = footer_row if footer_row != null else action_footer
	var confirm:=kit_button(confirm_parent,loc("선택 확정","Confirm trait","确认特性"),Rect2(),_confirm_trait.bind(id),"TraitConfirmButton","primary")
	confirm.custom_minimum_size = Vector2(210, 60 if UISettings.is_touch_ui() else 54)
	confirm.size_flags_horizontal = Control.SIZE_SHRINK_END
	confirm.disabled=trait_pending_monster!=id or trait_pending_id==""

func _preview_trait(id: String, trait_id: String) -> void:
	trait_pending_monster=id;trait_pending_id=trait_id
	root._set_screen(Constants.SCREEN_MONSTER,false)

func _confirm_trait(id: String) -> void:
	var choice:=trait_pending_id;trait_pending_id="";trait_pending_monster=""
	_choose_trait(id,choice)

func fit_choice_card(button: Button, content: Control) -> void:
	var margin: Control=content.get_parent()
	var floor_h: float = 64.0 if UISettings.is_touch_ui() else 54.0
	margin.minimum_size_changed.connect(func():button.custom_minimum_size.y=maxf(floor_h,margin.get_combined_minimum_size().y))

func _choose_trait(id: String, trait_id: String) -> void:
	if root._choose_monster_trait(id,trait_id): root._set_screen(Constants.SCREEN_MONSTER)

func _background() -> void:
	var art := TextureRect.new()
	art.name = "MonsterCastleBackground"
	art.texture = load("res://assets/ui/onboarding/scenes/scene_demon_castle_dialogue.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.size = Vector2(1920,1080)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.ui_layer.add_child(art)

func _glass(pane: Control, opacity: float) -> void:
	for child in pane.get_children():
		if child is Surface:
			child._material.set_shader_parameter("top_color",Color(0.16,0.10,0.23,opacity))
			child._material.set_shader_parameter("bottom_color",Color(0.05,0.03,0.09,opacity))

func card(parent: Control, id: String, padding: int = 18) -> VBoxContainer:
	padding=maxi(ManagementKit.Tokens.DESIGN_INSET,padding)
	var pane := PanelContainer.new()
	pane.name = id
	pane.set_meta("reading_panel",true)
	pane.theme = kit_theme()
	pane.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pane.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075,0.045,0.115,0.80)
	style.border_color = Color(0.47,0.35,0.55,0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(ManagementKit.Tokens.DESIGN_RADIUS)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: style.set_content_margin(side,padding)
	pane.add_theme_stylebox_override("panel",style)
	parent.add_child(pane)
	return kit_flow(pane,true) as VBoxContainer

func chip(parent: Control, text: String, id: String = "", color: Color = PAPER, icon: String = "") -> void:
	var content := card(parent,id+"Chip",10)
	var row := kit_flow(content)
	if icon != "": row.add_child(ManagementKit.image(icon,32))
	var copy:=kit_line(row,text,id,color)
	if id.begins_with("MemoryLocked"):copy.set_meta("design_font_role","support");copy.set_meta("design_ink",ManagementKit.Tokens.DESIGN_MUTED)

func _preserve_layout(node: Node) -> void:
	if node is Label:
		node.set_meta("hud_text_fit",true);node.set_meta("reading_whole_words",true)
		if str(node.name)=="MonsterRole":node.set_meta("reading_role_lines",true);node.set_meta("authored_copy",node.text)
		node.autowrap_mode=TextServer.AUTOWRAP_WORD
		node.add_theme_constant_override("line_spacing",ceili(node.get_theme_font("font").get_height(node.get_theme_font_size("font_size"))*.3))
	if node is Button:node.set_meta("reading_whole_words",true)
	if node is VBoxContainer:node.add_theme_constant_override("separation",maxi(ManagementKit.Tokens.DESIGN_GAP,node.get_theme_constant("separation")))
	for child in node.get_children(): _preserve_layout(child)

func _scope(mode: String) -> void:
	list_mode = mode
	root._set_screen(Constants.SCREEN_MONSTER)

func _select_owned(id: String) -> void:
	inspected_id = id
	if root._monster_available_for_defense(id): root._select_monster(id)
	else: root._set_screen(Constants.SCREEN_MONSTER)

func _select_codex(id: String) -> void:
	codex_id = id
	root._set_screen(Constants.SCREEN_MONSTER)

func _tab(id: String) -> void:
	active_tab = id
	root._set_screen(Constants.SCREEN_MONSTER)

func _art(parent: Control, id: String, dimensions: Vector2, silhouette: bool = false, path: String = "") -> TextureRect:
	var art := TextureRect.new()
	art.name = "MonsterPortrait_"+id
	var actual_path: String = path if path != "" else root.management_scene.monster_portrait_path(id)
	art.texture = load(actual_path) if actual_path != "" and ResourceLoader.exists(actual_path) else root.management_scene.monster_identity_texture(id)
	var regions := {"pudding_base.png":Rect2(48,276,1168,789),"gob_base.png":Rect2(55,12,1145,1281),"pynn_base.png":Rect2(68,42,1171,1184),"mori_base.png":Rect2(131,136,1052,994)}
	if regions.has(actual_path.get_file()):
		var detail := AtlasTexture.new()
		detail.atlas = art.texture
		detail.region = regions[actual_path.get_file()]
		art.texture = detail
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = dimensions
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if silhouette: art.modulate = Color(0.02,0.015,0.035,1)
	parent.add_child(art)
	return art

func training_preview(id: String) -> Dictionary:
	var roster: Dictionary = root.monster_roster[id]
	var level := int(roster.get("level",1))
	var exp: int = int(roster.get("exp",0))+root.MONSTER_TRAINING_EXP
	var guard := 0
	while exp >= root._monster_exp_to_next(level) and guard < 50:
		exp -= root._monster_exp_to_next(level)
		level += 1
		guard += 1
	return {"level":level,"exp":exp,"stats":root._scaled_monster_stats(id,level)}

func _bar(parent: Control, caption: String, exp: int, level: int, name: String) -> void:
	var bar := StatBar.new().configure(caption,exp,root._monster_exp_to_next(level))
	bar.name = name
	bar.progress.tooltip_text = "%s · EXP %d / %d · Lv.%d" % [caption,exp,root._monster_exp_to_next(level),level]
	parent.add_child(bar)
	ManagementKit.inherit_theme(bar,kit_theme())

func _training(parent: Control, id: String, roster: Dictionary, current: Dictionary) -> void:
	if root._early_specialization_required_for_current_day():
		var required := kit_button(parent,LanguageSettings.text("feedback.specialization_heading"),Rect2(),_tab.bind("skills"),"RequiredGrowthHeading")
		preload("res://scripts/ui/TutorialButtonGlow.gd").attach(required)
	var after := training_preview(id)
	var count := int(roster.get("training_count_today",0)) if int(roster.get("training_day",0)) == GameState.day else 0
	var reason: String = root._training_block_reason(id)
	if not root._monster_available_for_defense(id): reason = loc("지원 전용 · 훈련 불가","Support only · Training unavailable","仅支援 · 无法训练")
	elif reason == "" and not GameState.can_pay(root.MONSTER_TRAINING_COST): reason = loc("금화 부족","Not enough gold","金币不足")
	var preview := card(parent,"TrainingPreviewCard")
	var top_bar := kit_flow(preview)
	kit_line(top_bar,loc("훈련 미리보기","Training preview","训练预览"),"",GOLD).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var exp_title := kit_line(top_bar,"Lv.%d → Lv.%d" % [int(roster.level),int(after.level)],"TrainingExpPreview",GOLD)
	exp_title.set_meta("design_font_role","section")
	exp_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var split := kit_flow(preview)
	split.add_theme_constant_override("separation",20)
	var bars := kit_flow(split,true)
	bars.size_flags_stretch_ratio = 1.15
	bars.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bar(bars,loc("현재","Current","当前"),int(roster.exp),int(roster.level),"TrainingBeforeBar")
	_bar(bars,loc("훈련 후","After","训练后"),int(after.exp),int(after.level),"TrainingAfterBar")
	var stats := card(split,"TrainingStatsCard")
	stats.get_parent().size_flags_stretch_ratio = 1.0
	stats.add_theme_constant_override("separation",8)
	for key in [["max_hp",loc("체력","HP","生命"),"hp"],["atk",loc("공격","Attack","攻击"),"attack"],["def",loc("방어","Defense","防御"),"shield"]]:
		var line := kit_flow(stats)
		line.add_child(ManagementKit.image(key[2],28))
		var label := kit_line(line,"%s  %d → %d  (+%d)" % [key[1],current[key[0]],after.stats[key[0]],int(after.stats[key[0]])-int(current[key[0]])],"TrainingStats_"+key[0])
		label.mouse_filter = Control.MOUSE_FILTER_PASS
		label.tooltip_text = loc("같은 현재 준비 효과를 포함한 수치 비교","Both values include the same active preparation","两侧数值均包含当前相同的备战效果")
	var cost := card(preview,"TrainingCostCard")
	var cost_row := kit_flow(cost)
	cost_row.add_theme_constant_override("separation",20)
	var price := kit_flow(cost_row)
	price.add_theme_constant_override("separation",8)
	price.add_child(ManagementKit.image("gold",28))
	kit_line(price,loc("금화 %d","Gold %d","金币 %d") % root.MONSTER_TRAINING_COST.gold,"TrainingPrice",GOLD)
	var exp_gain_lbl := kit_line(cost_row,"EXP +%d" % root.MONSTER_TRAINING_EXP,"TrainingGain")
	exp_gain_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exp_gain_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kit_line(cost_row,loc("오늘 %d/2회","Today %d/2","今日 %d/2次") % count,"TrainingLimits",MUTED).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	chip(parent,loc("훈련 도움말","Training help","训练说明"),"FocusGrowthExplanation",PAPER,"experience")
	var growth_label: Label = parent.find_child("FocusGrowthExplanation",true,false)
	growth_label.mouse_filter = Control.MOUSE_FILTER_PASS
	growth_label.tooltip_text = loc("훈련: 유료 EXP +20. 집중성장: 승리 결과에서 1명, 무료 EXP +8. EXP는 날짜가 지나도 유지됩니다.","Training: paid EXP +20. Focus growth: one companion after victory, free EXP +8. EXP persists across days.","训练：付费 EXP +20。集中成长：胜利后选择1名伙伴，免费 EXP +8。经验跨日保留。")
	chip(parent,loc("다음 전투 준비","Next battle preparation","下次战斗准备"),"FocusPreparation",MUTED,"tactics")
	var prep: Dictionary = root._result_growth_preparation_rule(id)
	var text: String = root._active_growth_preparation_line(id)
	var prep_label: Label = parent.find_child("FocusPreparation",true,false)
	prep_label.mouse_filter = Control.MOUSE_FILTER_PASS
	prep_label.tooltip_text = (LanguageSettings.ui_text(text) if text != "" else loc("집중성장의 준비 효과는 지정된 다음 방어 DAY에만 적용됩니다.","Focus preparation applies only on the designated next defense day.","集中成长的备战效果仅用于指定的下次防御日。"))+"\n"+LanguageSettings.ui_text(str(prep.get("preview","")))
	if last_training.has(id) and int(last_training[id].day) == GameState.day:
		var result: Dictionary = last_training[id]
		kit_line(parent,loc("이번 훈련 완료 · EXP +%d · Lv.%d → %d","Last training · EXP +%d · Lv.%d → %d","本次训练完成 · EXP +%d · %d级 → %d级") % [result.gain,result.before.level,result.after.level],"TrainingReceipt",GOLD)
	var cap_copy := kit_line(action_footer,loc("현재 장 훈련 상한 Lv.%d","Chapter training cap Lv.%d","当前章节训练上限 %d级") % root._training_level_cap(),"TrainingCap",MUTED)
	cap_copy.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var footer_row := HBoxContainer.new()
	footer_row.name = "GrowthFooterActions"
	footer_row.alignment = BoxContainer.ALIGNMENT_END
	footer_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_row.add_theme_constant_override("separation",14)
	action_footer.add_child(footer_row)
	var b := kit_button(footer_row,"",Rect2(),_train.bind(id),"MonsterTrainingButton","primary")
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.custom_minimum_size = Vector2(260, 60 if UISettings.is_touch_ui() else 54)
	b.tooltip_text = loc("훈련하기","Train","训练")+(" · "+LanguageSettings.ui_text(reason) if reason != "" else "")
	b.disabled = reason != ""
	var button_words := kit_content(b,10)
	fit_choice_card(b,button_words)
	var caption := kit_line(button_words,loc("훈련하기","Train","训练"),"TrainingButtonCaption",MUTED if b.disabled else PAPER)
	caption.set_meta("design_font_role","section")
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if reason != "":
		var blocked := kit_line(button_words,LanguageSettings.ui_text(reason),"TrainingBlockReason",MUTED)
		blocked.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _train(id: String) -> void:
	if id != root.selected_monster_id or not root._monster_available_for_defense(id): return
	var before: Dictionary = root.monster_roster[id].duplicate(true)
	root._train_selected_monster()
	var after: Dictionary = root.monster_roster[id].duplicate(true)
	if int(after.get("training_count_today",0)) != int(before.get("training_count_today",0)) or int(after.get("training_day",0)) != int(before.get("training_day",0)):
		last_training[id] = {"day":GameState.day,"gain":root.MONSTER_TRAINING_EXP,"before":before,"after":after}
		root._set_screen(Constants.SCREEN_MONSTER,false)

func _skills(parent: Control, id: String) -> void:
	kit_line(parent,loc("보유 기술","Skills","已有技能"),"SkillAvailability",GOLD)
	for value in DataRegistry.monster(id).get("skill_slots",[]):
		if value == null:
			var crowns: Array = []
			for crown_id in DataRegistry.update4_crown_evolutions:
				var crown: Dictionary = DataRegistry.update4_crown_evolutions[crown_id]
				if str(crown.get("monster_id","")) == id: crowns.append(crown)
			if crowns.is_empty():
				kit_line(card(parent,"SkillLockedCard"),loc("잠금 슬롯 · 조건 미정","Locked slot · Condition unspecified","锁定槽位 · 条件未定"),"SkillUnspecified",MUTED)
			for crown in crowns:
				var royal_card := card(parent,"RoyalSkillCard")
				var royal: String = str(crown.get("royal_skill_id",""))
				var rule: Dictionary = DataRegistry.skill(royal)
				kit_line(royal_card,loc("왕관 기술 · 별도 왕관 이벤트","Royal skill · Separate crown event","王冠技能 · 独立王冠事件")+" · "+LanguageSettings.ui_text(str(rule.get("display_name",royal))),"CrownSkillPreview",GOLD)
				kit_line(royal_card,LanguageSettings.ui_text(str(rule.get("description",""))),"",MUTED)
				kit_line(royal_card,loc("Lv.%d · 유대 %d · 성장 단계 %d · 특화 · 1차 진화 · 의회 인장 또는 대체 자원","Lv.%d · Bond %d · Growth stage %d · Specialization · First evolution · Council seals or alternative resource","%d级 · 羁绊 %d · 成长阶段 %d · 专精 · 首次进化 · 议会印记或替代资源") % [int(crown.get("required_level",0)),int(crown.get("required_bond",0)),int(crown.get("required_growth_stage",0))],"CrownSkillCondition",MUTED)
			continue
		var skill := DataRegistry.skill(str(value))
		var row := kit_flow(card(parent,"SkillCard_"+str(value)))
		var icon := ManagementKit.image(ManagementKit.Icons.action_icon(str(value)),40)
		row.add_child(icon)
		var words := kit_flow(row,true)
		kit_line(words,LanguageSettings.ui_text(str(skill.get("display_name",value)))+" · "+loc("보유","Owned","已拥有"),"Skill_"+str(value),GOLD)
		kit_line(words,LanguageSettings.ui_text(str(skill.get("description",""))),"",MUTED)
		kit_line(words,loc("마력 %d · 재사용 %s초","Mana %d · Cooldown %ss","魔力 %d · 冷却 %s秒") % [int(skill.get("cost_mana",0)),str(skill.get("cooldown",0))],"",MUTED)

func _specialization(parent: Control, id: String) -> void:
	kit_line(parent,loc("전술 특화 · 팀 선택 %d/%d · 선택 후 변경 불가","Specialization · Team %d/%d · Permanent choice","战术专精 · 全队 %d/%d · 选择后不可更改") % [root._early_specialization_count(),root._early_specialization_limit()],"SpecializationCapacity",GOLD)
	if GameState.day < 4: kit_line(parent,loc("DAY2 해금 · 추가 선택 DAY4","Unlocks DAY2 · More choices DAY4","第2天解锁 · 第4天可追加选择"),"",MUTED)
	var active: Dictionary = root._monster_specialization(id)
	if not active.is_empty():
		parent.add_child(ManagementKit.image(str(active.get("badge","")),52))
		kit_line(parent,LanguageSettings.ui_text(str(active.get("display_name",""))),"",GOLD)
		var base: Dictionary = DataRegistry.monster(id).duplicate(true)
		kit_line(parent," · ".join(preload("res://scripts/systems/SpecializationEffects.gd").preview(active,base)),"SpecializationStatArrows",GOLD)
		kit_line(parent,LanguageSettings.ui_text(str(active.get("description",""))))
		return
	for option in root._specializations_for_monster(id):
		var content := card(parent,"SpecializationCard_"+str(option.id))
		kit_line(content,LanguageSettings.ui_text(str(option.get("display_name",""))),"",GOLD)
		kit_line(content,LanguageSettings.ui_text(str(option.get("description",""))),"",MUTED)
		var reason: String = root._specialization_block_reason(id,str(option.id))
		var b := kit_button(content,loc("특화 선택 · 변경 불가","Choose specialization · Permanent","选择专精 · 不可更改"),Rect2(),Callable(root,"_choose_early_specialization").bind(id,str(option.id)),"MonsterSpecialization_"+str(option.id))
		b.disabled = not root._can_choose_early_specialization(id,str(option.id))
		if GameState.day in [2,3] and root._early_specialization_required_for_current_day() and not b.disabled:
			preload("res://scripts/ui/TutorialButtonGlow.gd").attach(b)
		if reason != "": kit_line(content,LanguageSettings.ui_text(reason),"",MUTED)

func promotion_capacity() -> String:
	if GameState.day<12: return loc("승급 DAY12 해금","Promotions unlock DAY12","晋升于第12天解锁")
	var done: int = root._promotion_count()
	var limit: int = root._promotion_limit_for_current_day()
	var text := loc("승급 완료 %d명 / 허용 총 %d명","Promoted %d / Total allowed %d","已晋升 %d名 / 允许总计 %d名") % [done,limit] if limit > 0 else loc("승급 완료 %d명 · 인원 제한 없음","Promoted %d · No roster limit","已晋升 %d名 · 人数不限") % done
	var ready := 0
	for id in root.monster_roster:
		for rule in root._evolution_rules_for_monster(id):
			if root._can_promote_monster(id,str(rule.id)): ready += 1; break
	text += loc(" · 현재 조건 충족 %d명"," · Eligible now %d"," · 当前符合条件 %d名") % ready
	if limit > 0:
		for day in range(GameState.day+1,31):
			var future := preload("res://scripts/systems/monsters/PromotionRules.gd").team_limit(day)
			if future == 0 or future > limit:
				text += loc(" · 다음 확대 DAY%d (%s)"," · Next expansion DAY%d (%s)"," · 下次扩充 第%d天 (%s)") % [day,str(future) if future > 0 else loc("제한 없음","Unlimited","无限制")]
				break
	return text

func condition(parent: Control, text: String, met: bool, name: String = "") -> void:
	chip(parent,("✓ " if met else "○ ")+text,name,ManagementKit.Tokens.HP if met else MUTED)

func _choose_promotion(index: int) -> void:
	promotion_choice = index
	promotion_stats_open = false
	root._set_screen(Constants.SCREEN_MONSTER,false)

func _toggle_promotion_stats() -> void:
	promotion_stats_open=not promotion_stats_open
	root._set_screen(Constants.SCREEN_MONSTER,false)
	reveal_content("PromotionStatChanges" if promotion_stats_open else "PromotionStatsToggle")

func reveal_content(id: String) -> void:
	# Rebuilding a tab replaces its ScrollContainer. Reveal the requested detail
	# after both container layout passes, keeping the full small card in view.
	var scroll: ScrollContainer=root.ui_layer.find_child("MonsterGrowthScroll",true,false)
	var target: Control=root.ui_layer.find_child(id,true,false)
	if scroll==null or target==null:return
	var card: Node=target
	while card!=scroll:
		if card is Control and card.get_meta("reading_panel",false):target=card;break
		card=card.get_parent()
		if card==null:break
	preload("res://scripts/ui/FontReadability.gd").reveal_when_ready(scroll,target)

func _promotion(parent: Control, id: String) -> void:
	var limit: int=root._promotion_limit_for_current_day()
	var overview := kit_flow(parent)
	var capacity := kit_line(overview,loc("승급 %d / %s","Promoted %d / %s","已晋升 %d / %s") % [root._promotion_count(),str(limit) if limit>0 else "∞"],"PromotionCapacity",GOLD)
	capacity.tooltip_text = promotion_capacity()+"\n"+loc("선택 후 변경 불가","Permanent choice","选择后不可更改")
	var active: Dictionary = root._monster_promotion_rule(id)
	capacity.mouse_filter = Control.MOUSE_FILTER_PASS
	capacity.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	kit_button(overview,loc("▾ 능력치 접기","▾ Hide stats","▾ 收起能力") if promotion_stats_open else loc("▸ 능력치 보기","▸ View stats","▸ 查看能力"),Rect2(),_toggle_promotion_stats,"PromotionStatsToggle").size_flags_vertical=Control.SIZE_SHRINK_CENTER
	if not active.is_empty(): capacity.tooltip_text += "\n"+loc("진화 완료","Evolution complete","已进化")+" · "+LanguageSettings.ui_text(str(active.get("display_name","")))
	var options: Array = root._evolution_rules_for_monster(id)
	if options.is_empty():
		kit_line(parent,loc("승급 규칙이 없습니다.","No promotion rule available.","暂无晋升规则。"))
		return
	promotion_choice = clampi(promotion_choice,0,options.size()-1)
	var choices := HBoxContainer.new()
	choices.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	choices.add_theme_constant_override("separation",24)
	parent.add_child(choices)
	for index in range(options.size()):
		var choice: Button = kit_button(choices,"",Rect2(),_choose_promotion.bind(index),"PromotionChoice%d" % index)
		choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL;choice.set_meta("kit_selected",index==promotion_choice);choice.set_meta("design_equal_height_group","promotions")
		var content:=kit_content(choice,24)
		fit_choice_card(choice,content)
		var name_copy:=kit_line(content,LanguageSettings.ui_text(str(options[index].get("display_name",""))),"PromotionChoiceName%d"%index)
		name_copy.set_meta("design_font_role","key")
	var option: Dictionary = options[promotion_choice]
	var preview := card(parent,"PromotionPreviewCard",14)
	var row := kit_flow(preview)
	_art(row,id,Vector2(160,160),false,str(option.get("portrait","")))
	var words := kit_flow(row,true)
	kit_line(words,LanguageSettings.ui_text(str(option.get("display_name",""))),"PromotionName",GOLD)
	var role := kit_line(words,LanguageSettings.ui_text(root._promotion_role_display_name(str(option.get("role_tag","")))).replace("·","\n").replace("、","\n").replace("，","\n").replace(",","\n"))
	role.mouse_filter = Control.MOUSE_FILTER_PASS
	role.tooltip_text += "\n"+LanguageSettings.ui_text(str(option.get("role_summary","")))
	var changes: Array[String] = []
	for key in option.get("stat_multipliers",{}): changes.append("%s %+d%%" % [LanguageSettings.ui_text({"max_hp":"체력","atk":"공격","def":"방어","move_speed":"이동 속도"}.get(key,key)),roundi((float(option.stat_multipliers[key])-1)*100)])
	for key in option.get("stat_bonuses",{}): changes.append("%s %+d" % [LanguageSettings.ui_text({"max_hp":"체력","atk":"공격","def":"방어"}.get(key,key)),int(option.stat_bonuses[key])])
	var upgrade: Dictionary = option.get("skill_upgrade",{})
	var summary_key: String="role_summary" if LanguageSettings.locale=="ko" else "role_summary_"+LanguageSettings.locale
	var skill_copy: String=str(option.get(summary_key,option.get("role_summary",upgrade.get("summary",""))))
	var skill:=kit_line(preview,LanguageSettings.ui_text(skill_copy),"PromotionSkill",PAPER)
	var detail_key: String="summary" if LanguageSettings.locale=="ko" else "summary_"+LanguageSettings.locale
	skill.tooltip_text=LanguageSettings.ui_text(str(upgrade.get(detail_key,upgrade.get("summary","")))).trim_prefix("초안: ").trim_prefix("Draft: ").trim_prefix("草案：")
	skill.mouse_filter=Control.MOUSE_FILTER_PASS
	if promotion_stats_open:chip(preview," · ".join(changes),"PromotionStatChanges",GOLD,"shield")
	var conditions := GridContainer.new()
	conditions.name = "PromotionConditions"
	conditions.columns = 2
	conditions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conditions.add_theme_constant_override("h_separation",12)
	conditions.add_theme_constant_override("v_separation",8)
	parent.add_child(conditions)
	var roster: Dictionary = root.monster_roster[id]
	condition(conditions,"Lv.%d / %d" % [roster.get("level",1),option.get("required_level",1)],int(roster.get("level",1)) >= int(option.get("required_level",1)),"PromotionLevelCondition")
	condition(conditions,"DAY %d / %d" % [GameState.day,option.get("unlock_day",1)],root._promotion_unlocked() and GameState.day >= int(option.get("unlock_day",1)),"PromotionDayCondition")
	if int(option.get("required_bond",0)) > 0:
		condition(conditions,loc("유대 %d / %d","Bond %d / %d","羁绊 %d / %d") % [roster.get("bond",0),option.get("required_bond",0)],int(roster.get("bond",0)) >= int(option.get("required_bond",0)),"PromotionBondCondition")
	for flag in option.get("required_flags",[]):
		var names := {"campaign_chapter_two_started":loc("2장 시작","Chapter 2 started","第二章开始"),"campaign_chapter_one_clear":loc("1장 완료","Chapter 1 cleared","第一章完成"),"campaign_stage_two_prepared":loc("2장 준비 완료","Chapter 2 prepared","第二章准备完成"),"campaign_stage_two_unlock_ready":loc("2장 해금 준비","Chapter 2 unlock ready","第二章解锁准备")}
		condition(conditions,str(names.get(str(flag),flag)),root._promotion_flags_met({"required_flags":[flag]}))
	for resource in option.get("cost",{}):
		if int(option.cost[resource]) > 0: condition(conditions,"%s %d / %d" % [LanguageSettings.ui_text({"gold":"금화","mana":"마력","infamy":"악명","food":"식량"}.get(resource,resource)),GameState.get(resource),int(option.cost[resource])],int(GameState.get(resource)) >= int(option.cost[resource]))
	var reason: String = root._promotion_block_reason(id,str(option.id))
	if reason.begins_with("오늘은"): reason = capacity.text
	var promo_row := HBoxContainer.new()
	promo_row.alignment = BoxContainer.ALIGNMENT_END
	promo_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	promo_row.add_theme_constant_override("separation",16)
	action_footer.add_child(promo_row)
	if reason != "":
		var reason_lbl := kit_line(promo_row,LanguageSettings.ui_text(reason),"PromotionReason%d" % promotion_choice,MUTED)
		reason_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		reason_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var b := kit_button(promo_row,loc("승급하기","Promote","晋升"),Rect2(),Callable(root,"_promote_monster").bind(id,str(option.id)),"PromotionOption%d" % promotion_choice,"primary")
	b.disabled = not root._can_promote_monster(id,str(option.id))
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.custom_minimum_size = Vector2(210, 58 if UISettings.is_touch_ui() else 52)

func _duo(parent: Control, id: String) -> void:
	var b := kit_button(parent,loc("팀 합동기 편성","Edit team duo links","编组合击"),Rect2(),Callable(root,"_open_update3_duo_link_loadout"),"MonsterDuoEditButton")
	b.disabled = not root._update3_duo_loadout_edit_available()
	if b.disabled: kit_line(parent,loc("편성: 1회차 DAY 8 이후 또는 합동기 1개 해금 시 · 포스트게임 제외","Editing: Cycle 1 DAY 8+ or 1+ unlocked duo · Outside postgame","编组：第1周目第8天起或解锁1个合击技 · 非通关后模式"),"DuoEditLock",MUTED)

	var screen: Control = load("res://scenes/ui/screens/DuoLinkLoadoutScreen.gd").new()
	screen.profile = root.update3_profile.duplicate(true)
	screen.active_run = root.update3_active_run.duplicate(true)
	screen.catalog = DataRegistry.update3_duo_links
	screen.deployed_instance_ids = root.deployed_instance_ids
	screen.member_progress = root._update3_duo_member_progress()
	for member in screen.member_progress:
		screen.member_progress[member]["owned"] = root.monster_roster.has(str(DataRegistry.monster_instance(member).get("species_id","")))
	screen.selected_member_id = Contracts.instance_id_for_species(id,DataRegistry.monster_instances)
	screen.editable = false
	# A read-only tab shares the exact card builder with the signal-based team editor.
	screen.build_embedded(parent)
	screen.free()

func _codex() -> void:
	var rail_height := maxf(58,ceilf(ManagementKit.base_theme().default_font.get_height(ManagementKit.design_pixels("key"))+22))
	var pane_top := 16+rail_height+12
	var pane := kit_panel(Rect2(558,pane_top,1132,1056-pane_top),"MonsterCodex")
	_glass(pane,0.55)
	var column := kit_content(pane,32)
	var id: String = codex_id if codex_id != "" else root.selected_monster_id
	var owned: bool = root.monster_roster.has(id)
	var contract := DataRegistry.update2_contract(id)
	kit_line(column,loc("동료 도감","Companion codex","伙伴图鉴"),"",GOLD)
	var row := kit_flow(column)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_art(row,id,Vector2(560,560),not owned)
	var details := card(row,"CodexIdentityCard",28)
	kit_line(details,root._monster_companion_name(id) if owned else "???","CodexIdentity",GOLD).add_theme_font_size_override("font_size",UISettings.scaled_font_size(42))
	chip(details,LanguageSettings.ui_text(str(contract.get("role",DataRegistry.monster(id).get("role","")))),"CodexRole",PAPER,"monster")
	chip(details,loc("이미 만난 동료","Companion met","已结识的伙伴") if owned else loc("만나는 조건 · 다음 회차 계약 후보에서 선택","Encounter condition · Select from next cycle contracts","相遇条件 · 在下周目契约候选中选择"),"CodexCondition",MUTED,"lock" if not owned else "check")
	kit_line(details,loc("다음 회차에서도 새 동료를 만나 보세요.","Meet new companions in future cycles.","在下周目结识新伙伴。"),"",MUTED)
	_preserve_layout(pane)

func portrait(parent: Control, id: String, rect: Rect2) -> void:
	# Large art has its own resolution and follows the currently active form.
	var path: String = root.management_scene.monster_portrait_path(id)
	var art: TextureRect
	if path != "" and ResourceLoader.exists(path):
		art = hud.texture(parent, path, rect)
	else:
		var actual: Texture2D = root.management_scene.monster_identity_texture(id)
		if actual == null: return
		art = TextureRect.new()
		art.texture = actual
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.position = rect.position
		art.size = rect.size
		parent.add_child(art)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.name = "MonsterPortrait_" + id
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func room_name(room_id: String) -> String:
	return str(root.rooms.get(room_id, {}).get("display_name", "미배치"))
