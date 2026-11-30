extends "res://scripts/ui/ManagementWorkspaceUI.gd"
const ContractService = preload("res://scripts/systems/contracts/ContractRosterService.gd")
var screen: Control
var detail: Control
var list: VBoxContainer
var action: Button
var notice: Label
var selected_id := ""
var expected_screen := ""
var kind := ""
var ids: Array = []
var entries: Dictionary = {}
var committed := false
var contract_selection := false

func frame(title: String, subtitle: String) -> void:
	if kind == "contract":
		contract_frame(title,subtitle)
		return
	expected_screen = root.current_screen
	screen = panel(Rect2(0,0,1920,1080),"CampaignWorkspace")
	copy(screen,title,Rect2(40,28,1840,66),40,GOLD)
	copy(screen,subtitle,Rect2(42,108,1836,56),24,MUTED)
	var nav := panel(Rect2(40,184,556,748),"CampaignChoiceList")
	list = scrolling(nav,Rect2(16,16,524,716),"CampaignChoiceScroll")
	detail = panel(Rect2(620,184,1260,748),"CampaignChoiceDetail")
	notice = copy(screen,"",Rect2(414,966,1040,86),22,MUTED,"CampaignActionNotice")
	action = button(screen,"확정",Rect2(1480,976,400,64),confirm,"CampaignConfirmButton","primary")
	var cancel_text: String = root.continuity.localized("선택 지우기","Clear selection","清除选择") if UISettings.is_mobile_input() else root.continuity.localized("선택 지우기 · ESC","Clear selection · ESC","清除选择 · ESC")
	button(screen,cancel_text,Rect2(40,976,344,64),cancel,"CampaignCancelButton")

func contract_frame(title: String, subtitle: String) -> void:
	expected_screen = root.current_screen
	shared_theme = null
	screen = kit_panel(Rect2(24,24,1872,1032),"CampaignWorkspace")
	var column := kit_content(screen,24)
	kit_line(column,LanguageSettings.ui_text(title),"",GOLD)
	kit_line(column,LanguageSettings.ui_text(subtitle),"",MUTED)
	var row := kit_flow(column)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left := VBoxContainer.new()
	left.name = "CampaignChoiceList"
	left.custom_minimum_size.x = 460
	row.add_child(left)
	var scroll := ScrollContainer.new()
	scroll.name = "CampaignChoiceScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	list = kit_flow(scroll,true)
	detail = Control.new()
	detail.name = "CampaignChoiceDetail"
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(detail)
	notice = kit_line(column,"","CampaignActionNotice",GOLD)
	var footer := kit_flow(column)
	action = kit_button(footer,root.continuity.localized("확정","Confirm","确认"),Rect2(),confirm,"CampaignConfirmButton","primary")
	kit_button(footer,root.continuity.localized("선택 지우기","Clear selection","清除选择"),Rect2(),cancel,"CampaignCancelButton")

func scrolling(parent: Control, rect: Rect2, id: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = id
	scroll.position = rect.position
	scroll.size = rect.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	parent.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation",18)
	scroll.add_child(box)
	return box

func paragraph(parent: Control, text: String, width: float, font_size: int = 24, color: Color = PAPER, id: String = "") -> Label:
	var label := copy(parent,text,Rect2(0,0,width,40),font_size,color,id)
	var font: Font = label.get_theme_font("font")
	var actual: int = label.get_theme_font_size("font_size")
	var measured := font.get_multiline_string_size(LanguageSettings.ui_text(text),HORIZONTAL_ALIGNMENT_LEFT,width,actual)
	label.custom_minimum_size = Vector2(width,maxf(font.get_height(actual),measured.y)+16)
	return label

func detail_content() -> VBoxContainer:
	if kind == "contract":
		for child in detail.get_children():
			detail.remove_child(child)
			child.queue_free()
		var scroll := ScrollContainer.new()
		scroll.name = "CampaignDetailScroll"
		scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		detail.add_child(scroll)
		return kit_flow(scroll,true) as VBoxContainer
	for child in detail.get_children():
		if kind == "archive" and child is Surface: continue
		detail.remove_child(child)
		child.queue_free()
	return scrolling(detail,Rect2(32,24,1196,656 if kind=="archive" else 700),"CampaignDetailScroll")

func active() -> bool:
	return is_instance_valid(root) and not root.is_queued_for_deletion() and is_instance_valid(screen) and screen.is_inside_tree() and not screen.is_queued_for_deletion() and root.current_screen == expected_screen and not committed

func entry(id: String, title: String, subtitle: String, portrait: Texture2D = null) -> void:
	if kind in ["contract","archive"]:
		var row := kit_button(list,"",Rect2(),select.bind(id),"CampaignChoice_"+id,"tactical")
		row.custom_minimum_size.y = 160
		row.set_meta("choice_id",id)
		row.tooltip_text = LanguageSettings.ui_text(title+" · "+subtitle)
		var box := kit_content(row,12)
		kit_line(box,LanguageSettings.ui_text(title),"",GOLD)
		kit_line(box,LanguageSettings.ui_text(subtitle),"",MUTED)
		box.minimum_size_changed.connect(func():
			if is_instance_valid(row): row.custom_minimum_size.y = maxf(160,box.get_combined_minimum_size().y+24))
		return
	var b := button(list,"",Rect2(0,0,496,168),select.bind(id),"CampaignChoice_"+id,"tactical")
	b.custom_minimum_size = Vector2(496,168)
	b.set_meta("choice_id",id)
	var x := 20.0
	if portrait != null:
		var art: TextureRect = hud.texture(b,"",Rect2(12,8,112,126))
		art.texture = portrait
		x = 138
	copy(b,title,Rect2(x,12,476-x,64),24,PAPER)
	copy(b,subtitle,Rect2(x,86,476-x,68),20,MUTED)

func select(id: String) -> void:
	if not active() or not ids.has(id):
		return
	selected_id = id
	root.secondary_selection_ids[expected_screen] = id
	for b in list.get_children():
		if kind in ["contract","archive"]:
			b.theme_type_variation = "KitPrimary" if str(b.get_meta("choice_id","")) == id else "Button"
			b.set_meta("kit_selected",str(b.get_meta("choice_id","")) == id)
			b.surface.sync(b)
		else: hud.apply_button_state(b,"selected" if str(b.get_meta("choice_id","")) == id else "default")
	match kind:
		"archive": archive_detail()
		"contract": contract_detail()
		_: cycle_detail()

func restore_selection() -> void:
	var saved := str(root.secondary_selection_ids.get(expected_screen,""))
	if ids.is_empty():
		paragraph(detail_content(),"표시할 항목이 없습니다.",1160,28,MUTED)
		action.disabled = true
		return
	select(saved if ids.has(saved) else str(ids[0]))
	var b := list.find_child("CampaignChoice_"+selected_id,false,false) as Button
	if b != null:
		_restore_focus.call_deferred(b)

func _restore_focus(control: Control) -> void:
	if active() and is_instance_valid(control) and control.is_inside_tree() and not control.is_queued_for_deletion():
		control.grab_focus()

func build_cycle(choice_kind: String, choice_ids: Array, title: String, intro: String) -> void:
	kind = choice_kind
	ids = choice_ids.duplicate()
	frame("%d회차 · %s" % [root.campaign_cycle_index,title],intro)
	for value in ids:
		var id := str(value)
		var data: Dictionary = root._update2_cycle_choice_data(kind,id)
		entries[id] = data
		entry(id,str(data.get("counter_title",data.get("title",title))),str(data.get("kingdom_title",data.get("effect_label",root._challenge_seal_reward_label(data)))))
	notice.text = "목록에서 항목을 선택한 뒤 확정하세요. 확정 후에는 이번 회차에서 바꿀 수 없습니다."
	restore_selection()
	# A new mandatory step needs its own selection; repeated confirm clicks must not select the next step.
	action.disabled = true

func cycle_detail() -> void:
	var data: Dictionary = entries.get(selected_id,{})
	var content := detail_content()
	paragraph(content,str(data.get("kingdom_title","회차 운영 원칙" if kind == "decree" else "DAY 30 도전")),1160,22,MUTED)
	paragraph(content,str(data.get("counter_title",data.get("title",""))),1160,38,GOLD)
	paragraph(content,str(data.get("description","")),1160,28)
	paragraph(content,"적용 효과" if kind != "seal" else "완수 보상",1160,24,MUTED)
	paragraph(content,str(data.get("effect_label",root._challenge_seal_reward_label(data))),1160,30,GOLD)
	paragraph(content,"지금은 검토 중입니다. 확정 버튼을 눌렀을 때 적용됩니다.",1160,22,MUTED)
	action.text = "도전 확정" if kind == "seal" else "선택 확정"
	action.disabled = data.is_empty()

func build_archive() -> void:
	kind = "archive"
	entries = root._ending_archive_snapshot()
	ids = root._ending_catalog_ids()
	var discovered_count := 0
	var first_discovered := ""
	for ending_id_val in ids:
		var eid: String = str(ending_id_val)
		if entries.has(eid):
			discovered_count += 1
			if first_discovered == "": first_discovered = eid
	expected_screen = root.current_screen
	root.management_scene.monster_ui._background()
	root.ui_layer.get_node("MonsterCastleBackground").name = "RecordsCastleBackground"
	screen = kit_panel(Rect2(0,0,1920,1080),"CampaignWorkspace")
	screen.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	for child in screen.get_children():
		if child is Surface: child.hide()
	var banner := kit_panel(Rect2(54,16,1812,98),"RecordsTitleBanner")
	root.management_scene.monster_ui._glass(banner,0.82)
	var title := kit_copy(banner,root.continuity.localized("기록실 · 엔딩","Records · Endings","记录室 · 结局"),Rect2(20,4,1772,76),48,GOLD,"RecordsHeading")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kit_button(screen,root.continuity.localized("엔딩","Endings","结局"),Rect2(54,132,892,62),Callable(),"RecordsEndingTab","primary")
	kit_button(screen,root.continuity.localized("연대기","Chronicle","编年史"),Rect2(960,132,906,62),Callable(root,"_open_chronicle"),"RecordsChronicleTab")
	var nav := kit_panel(Rect2(40,220,556,704),"CampaignChoiceList")
	root.management_scene.monster_ui._glass(nav,0.78)
	list = scrolling(nav,Rect2(16,16,524,672),"CampaignChoiceScroll")
	detail = kit_panel(Rect2(620,220,1260,704),"CampaignChoiceDetail")
	root.management_scene.monster_ui._glass(detail,0.78)
	notice = kit_copy(screen,root.continuity.localized("발견한 엔딩 %d / %d · 미발견 결말을 고르면 해금 경로 힌트를 볼 수 있습니다.","Discovered %d / %d endings · Select a locked ending to view its route hint.","已发现结局 %d / %d · 选择未发现结局可查看解锁路线提示。") % [discovered_count,ids.size()],Rect2(40,950,1200,72),24,MUTED,"CampaignActionNotice")
	action = kit_button(screen,root.continuity.localized("돌아가기","Back","返回"),Rect2(1480,976,400,64),Callable(root,"_return_from_records"),"CampaignConfirmButton","primary")
	for value in ids:
		var id := str(value)
		var data := DataRegistry.ending_rule(id)
		var code: String = str(data.get("catalog_code","?"))
		if entries.has(id):
			entry(id,LanguageSettings.ui_text(str(data.get("display_name",id))),code+root.continuity.localized(" · 발견"," · Discovered"," · 已发现"))
		else:
			entry(id,"???",code+root.continuity.localized(" · 미발견"," · Locked"," · 未发现"))
	if ids.is_empty():
		paragraph(detail_content(),root.continuity.localized("아직 발견한 엔딩이 없습니다.","No endings discovered yet.","尚未发现结局。"),1160,28,MUTED)
	else:
		if not ids.has(selected_id): selected_id = first_discovered if first_discovered != "" else str(ids[0])
		restore_selection()

func _ending_route_hint(code: String) -> String:
	var num: int = int(code.substr(1)) if code.begins_with("E") and code.substr(1).is_valid_int() else -1
	if num >= 0 and num <= 4:
		return root.continuity.localized("해금 경로: 1회차 기본 캠페인 DAY 30 승리 (성향·유대·악명·레온 호감도 및 DAY 29 최후 선언에 따라 결정)","Unlock Route: Clear Cycle 1 Main Campaign DAY 30 (determined by style tendencies, bonds, infamy, Leon relation & DAY 29 choice).","解锁路线：第1周目主线战役第30天胜利（取决于倾向、羁绊、恶名、里昂好感与第29天宣言）。")
	if num >= 5 and num <= 11:
		return root.continuity.localized("해금 경로: 2회차 이상 전선 연대기 (계약 동료·교리·칙령·도전 인장·에블린/레온 대응 또는 도감 11종 수집 후 승리)","Unlock Route: Cycle 2+ Front Chronicle (clear via Contract Allies, Doctrine/Decree, Challenge Seal, Evelyn/Leon counters, or 11 endings collected).","解锁路线：第2周目起前线编年史（通过契约魔物、教义/敕令、挑战印章、伊芙琳/里昂应对或收集11个结局通关）。")
	if num >= 12 and num <= 16:
		return root.continuity.localized("해금 경로: 2회차 이상 전선 연대기 (성광 정화·길드 회수 전선 완주, 성의 심장 발동, 합동기 활용, 3전선 모두 클리어)","Unlock Route: Cycle 2+ Front Chronicle (Holy Purification / Guild Repossession fronts, Castle Heart activations, Duo Links, or all 3 fronts cleared).","解锁路线：第2周目起前线编年史（通关圣光净化/公会回收前线、发动城之心、使用联合技或通关全部3条前线）。")
	if num >= 17 and num <= 22:
		return root.continuity.localized("해금 경로: 3회차 이상 마왕 의회 시즌 (전선 연대기 1회 승리 시 해금 · 의회 표·확장 구역·왕관 진화·전초기지·경쟁 마왕 루트)","Unlock Route: Cycle 3+ Demon Council Season (unlocks after clearing any Front Chronicle; Council votes, Expansion Wing, Crown Evolution, Outpost, or Rival Lords).","解锁路线：第3周目起魔王议会赛季（任意前线通关后解锁；通过议会票数、扩建区域、王冠进化、前哨或竞争魔王路线解锁）。")
	return root.continuity.localized("새 결말을 발견하면 이곳에서 그림과 기록을 다시 볼 수 있습니다.","Discover this ending during a campaign to unlock its illustration and log.","在战役中发现此结局后即可在此查看插画与记录。")

func archive_detail() -> void:
	var content := detail_content()
	var data := DataRegistry.ending_rule(selected_id)
	var code: String = str(data.get("catalog_code","?"))
	if not entries.has(selected_id):
		paragraph(content,code,1160,64,GOLD)
		paragraph(content,root.continuity.localized("아직 발견하지 못한 결말","Undiscovered ending","尚未发现的结局"),1160,32)
		paragraph(content,_ending_route_hint(code),1160,24,MUTED)
		return
	paragraph(content,"%s · %s" % [code,LanguageSettings.ui_text(str(data.get("display_name",selected_id)))],1160,34,GOLD,"EndingDetailTitle")
	var art: TextureRect = hud.texture(content,str(data.get("illustration",data.get("thumbnail",""))),Rect2(0,0,1160,432))
	art.name = "EndingDetailArt"
	art.custom_minimum_size = Vector2(1160,432)
	var record: Dictionary = entries[selected_id]
	paragraph(content,root.continuity.localized("발견 %d회 · 최초 %d회차 · 최근 %d회차","Seen %d× · First Cycle %d · Latest Cycle %d","已发现 %d次 · 首次第%d周目 · 最近第%d周目") % [record.get("seen_count",1),record.get("first_seen_cycle",1),record.get("last_seen_cycle",1)],1160,22,MUTED)
	if str(data.get("sign_text","")) != "":
		paragraph(content,LanguageSettings.ui_text(str(data.sign_text)),1160,28)
	for value in data.get("lines",[]):
		paragraph(content,LanguageSettings.ui_text(str(value)),1160,24)

func build_contract(selection_open: bool) -> void:
	kind = "contract"
	contract_selection = selection_open
	if selection_open:
		ids = root.contract_board_offer_ids.duplicate()
	else:
		root._sync_contract_reserves()
		ids = root._contract_owned_instance_ids(false)
	frame("%d회차 · 계약 동료" % root.campaign_cycle_index if selection_open else "출전·예비 편성","이번 회차에 함께할 두 동료를 선택하세요." if selection_open else "편성 변경은 즉시 적용됩니다. 출전은 방어전에 등장하고, 예비는 성장과 계약을 유지합니다.")
	for value in ids:
		var id := str(value)
		var instance_id := str(DataRegistry.update2_contract(id).get("instance_id","")) if selection_open else id
		var instance := DataRegistry.monster_instance(instance_id)
		var species := str(instance.get("species_id",id))
		var selected: bool = root.contract_board_pending_ids.has(id) if selection_open else root.deployed_instance_ids.has(id)
		var status: Dictionary = root._monster_roster_status(species)
		var location := "계약 후보에 포함" if selected and selection_open else "후보 선택 가능"
		if not selection_open:
			location = ("출전 · " + str(status.location)) if selected else ("예비 · 전투 미참가" if root._monster_available_for_defense(species) else str(status.label))
		var name := str(DataRegistry.update2_contract(id).get("display_name",id)) if selection_open else str(instance.get("display_name",species))
		entry(id,name,location,contract_portrait(species))
	if not selection_open:
		screen.find_child("CampaignCancelButton",true,false).hide()
		action.text = "편성 완료"
	else:
		action.text = "두 계약 확정"
	action.text = LanguageSettings.ui_text(action.text)
	refresh_contract_notice()
	restore_selection()

func refresh_contract_notice() -> void:
	if contract_selection:
		var count: int = root.contract_board_pending_ids.size()
		notice.text = "선택 %d / 2 · 확정 뒤 계약 상대는 회차가 끝날 때까지 유지됩니다." % count
		action.disabled = count != ContractService.REQUIRED_CONTRACT_COUNT
	else:
		var errors: Array = ContractService.validate_deployment(root.deployed_instance_ids,root._contract_owned_instance_ids(true),root.castle_art_stage,root._current_contract_deployment_limit()-ContractService.stage_deployment_limit(root.castle_art_stage))
		var reserve_count := 0
		var support_count := 0
		var unavailable_count := 0
		for species in root.monster_roster:
			if root._monster_available_for_defense(species):
				var instance_id := ContractService.instance_id_for_species(species,DataRegistry.monster_instances)
				if not root.deployed_instance_ids.has(instance_id): reserve_count += 1
			elif bool(root.monster_roster[species].get("raid_support",false)):
				support_count += 1
			else:
				unavailable_count += 1
		notice.text = str(errors[0]) if not errors.is_empty() else "출전 %d / 최대 %d명 · 예비 %d명 · 지원 %d명" % [root.deployed_instance_ids.size(),root._current_contract_deployment_limit(),reserve_count,support_count]
		if errors.is_empty() and unavailable_count > 0: notice.text += " · 출전 불가 %d명" % unavailable_count
		action.disabled = not errors.is_empty()

	notice.text = LanguageSettings.ui_text(notice.text)

func contract_portrait(species: String) -> Texture2D:
	var path: String = root.management_scene.monster_portrait_path(species)
	return load(path) as Texture2D if path != "" and ResourceLoader.exists(path) else root.management_scene.monster_identity_texture(species)

func contract_detail() -> void:
	var content := detail_content()
	var contract := DataRegistry.update2_contract(selected_id) if contract_selection else {}
	var instance_id := str(contract.get("instance_id","")) if contract_selection else selected_id
	var instance := DataRegistry.monster_instance(instance_id)
	var species := str(instance.get("species_id",selected_id))
	var monster := DataRegistry.monster(species)
	kit_line(content,LanguageSettings.ui_text(str(contract.get("display_name",instance.get("display_name",species)))),"",GOLD)
	var selected: bool = root.contract_board_pending_ids.has(selected_id) if contract_selection else root.deployed_instance_ids.has(selected_id)
	var ready: bool = root._contract_combat_asset_ready(selected_id) if contract_selection else root._monster_available_for_defense(species)
	var status: Dictionary = root._monster_roster_status(species)
	var state_text := ("함께할 후보" if selected else "계약 후보") if contract_selection else ("출전 · " + str(status.location) if selected else ("예비 · 전투 미참가" if ready else str(status.label)))
	var row := kit_flow(content)
	var art := TextureRect.new()
	art.name = "ContractDetailArt"
	art.texture = contract_portrait(species)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = Vector2(230,240)
	row.add_child(art)
	var words := kit_flow(row,true)
	kit_line(words,LanguageSettings.ui_text(state_text),"",GOLD)
	kit_line(words,LanguageSettings.ui_text(str(contract.get("role",monster.get("role","")))))
	kit_line(words,LanguageSettings.ui_text(str(contract.get("description",monster.get("description","")))),"",MUTED)
	if not contract_selection and ready:
		var mastery: String = root.support_mastery.summary(species)
		if mastery != "": kit_line(content,LanguageSettings.ui_text(mastery),"ContractMastery",GOLD)
		kit_line(content,LanguageSettings.ui_text("저장된 배치 · "+str(status.location)),"ContractSavedRoom")
		kit_line(content,LanguageSettings.ui_text("예비로 전환해도 배치 자리는 유지되며 방 정원에 포함됩니다."),"",MUTED)
	var text := ("후보에서 빼기" if selected else "함께할 후보로 선택") if contract_selection else ("예비로 전환" if selected else "출전으로 전환")
	var toggle := kit_button(content,LanguageSettings.ui_text(text),Rect2(),toggle_contract,"ContractToggleButton","tactical")
	var full: bool = root.contract_board_pending_ids.size() >= 2 if contract_selection else root.deployed_instance_ids.size() >= root._current_contract_deployment_limit()
	toggle.disabled = not ready or (full and not selected)
	var reason := "정원이 찼습니다. 다른 동료를 해제한 뒤 선택하세요." if full and not selected else ("후보 선택은 확정 전까지 바꿀 수 있습니다." if contract_selection else "버튼을 누르면 편성에 즉시 반영됩니다.")
	if not ready: reason = "원정·정찰 지원 전용입니다. 방어전에는 출전하지 않습니다." if status.state == "support" else "현재 방어에 출전할 수 없는 동료입니다."
	kit_line(content,LanguageSettings.ui_text(reason),"ContractToggleReason",MUTED)

func toggle_contract() -> void:
	if not active() or not ids.has(selected_id):
		return
	if contract_selection:
		root._toggle_contract_candidate(selected_id)
	else:
		root._toggle_contract_deployment(selected_id)

func confirm() -> void:
	if not active() or action.disabled:
		return
	if kind == "archive":
		committed = true
		root._return_from_records()
	elif kind == "contract":
		committed = true
		if contract_selection:
			root._confirm_contract_selection()
		else:
			root._confirm_contract_roster()
	elif ids.has(selected_id):
		committed = true
		var method := "_select_cycle_doctrine" if kind == "doctrine" else ("_select_cycle_decree" if kind == "decree" else "_select_challenge_seal")
		root.call(method,selected_id)

func cancel() -> void:
	if not active():
		return
	if kind == "archive":
		confirm()
	elif kind == "contract" and not contract_selection:
		confirm()
	elif kind == "contract":
		root.contract_board_pending_ids.clear()
		root._set_screen(expected_screen)
	else:
		selected_id = ""
		root.secondary_selection_ids.erase(expected_screen)
		for b in list.get_children():
			hud.apply_button_state(b,"default")
		paragraph(detail_content(),"선택을 지웠습니다. 목록에서 이번 회차의 방향을 다시 골라 주세요.",1160,28,MUTED)
		action.disabled = true
