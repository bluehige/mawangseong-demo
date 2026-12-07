extends Node
## Four persistent commands using existing kit art and restrained gold feedback.
const ART := "res://assets/maps/v130r_step4/"
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
const TACTICS := ["rally","focus_attack","hold_ground","emergency_retreat"]
const TITLES := ["map.rally_choose_a_road_tile","map.focus_fire_choose_an_enemy","map.hold_ground_return_to_post","map.emergency_retreat_recovery_nest"]
const NOTICES := ["map.command_notice_rally","map.command_notice_focus_attack","map.command_notice_hold_ground","map.command_notice_emergency_retreat"]
var view: Control
var battle
var bar: Control
var skills: Control
var skill_buttons: Array[TextureButton] = []
var command_buttons := {}
var command_timers := {}
var speed_buttons := {}
var battle_status: Label
var health_status: Label
var selected: Node
var direct_button: TextureButton
var pending_command := ""
var refresh_clock := 0.0
var mobile_vitals_clock := 0.0
var command_rings := {}
var target_banner: Control
var target_label: Label
var command_notice: Label
var notice_until := 0.0
var notice_command := ""
var feedback: Control
var gold_material: ShaderMaterial
var command_hint: Label
var speed_heading: Label
var previous_back_quit := true
var fitted_locale := ""
var power_bar: Control
var power_mana_label: Label
var power_buttons := {}
var pending_power := ""
var heart_panel: Control
var heart_button: Button
var heart_icon: TextureRect
var heart_name_label: Label
var heart_meta_label: Label
var heart_charge_fill: ColorRect
var heart_charge_width := 0.0
var heart_icon_id := ""
var fixed_hp_panel: Control

func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_GO_BACK_REQUEST: handle_back_request()

func handle_back_request() -> void:
	if pending_command!="" or pending_power!="": cancel_command()

func _exit_tree() -> void:
	if pending_command!="" or pending_power!="": get_tree().quit_on_go_back = previous_back_quit

func words(ko: String, en: String, zh: String) -> String:
	return view.root.continuity.localized(ko,en,zh)

func command_name(id: String) -> String:
	return [words("모여!","Rally!","集合！"),words("공격!","Attack!","攻击！"),words("지켜!","Hold!","坚守！"),words("후퇴!","Retreat!","撤退！")][TACTICS.find(id)]

func descriptions() -> Array:
	return [words("집결 · 길 선택","Gather · choose road","集结 · 选择道路"),words("집중 · 적 선택","Focus · choose enemy","集火 · 选择敌人"),words("사수 · 제자리","Defend · stay at post","防守 · 守住原位"),words("회복 둥지로","To recovery nest","返回恢复巢穴")]

func command_style(active: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("393329") if active else Color("1d1c1c")
	style.border_color = Color("e0c28b") if active else Color("88734e")
	style.set_border_width_all(4 if active else 2); style.set_corner_radius_all(8)
	return style

func text_button(parent: Node, rect: Rect2, text: String, action: Callable) -> Button:
	var control := Button.new(); control.text = text; control.position = rect.position; control.size = rect.size
	control.add_theme_font_override("font",view.TITLE_FONT); control.add_theme_font_size_override("font_size",UISettings.scaled_font_size(26))
	for state in ["normal","hover","pressed","focus"]: control.add_theme_stylebox_override(state,command_style(state!="normal"))
	control.add_theme_color_override("font_color",Color("eee0c3")); control.pressed.connect(action)
	parent.add_child(control); return control

func setup(owner_view: Control, controller) -> void:
	view = owner_view; battle = controller
	previous_back_quit = get_tree().quit_on_go_back
	get_window().go_back_requested.connect(handle_back_request)
	var factor := UISettings.text_scale * (1.15 if UISettings.is_mobile_input() else 1.0)
	gold_material = ShaderMaterial.new(); gold_material.shader = preload("res://scripts/ui/CommandGold.gdshader")
	var width := 1260*factor
	bar = view.panel_image(view.chrome,Rect2((view.size.x/view.ui_unit-width)/2,view.size.y/view.ui_unit-150*factor-12,width,150*factor)); bar.name = "BattleCommandBar"
	power_bar = view.panel_image(view.chrome,Rect2(bar.position.x,bar.position.y-72*factor,width,66*factor)); power_bar.name = "DemonPowerBar"
	heart_panel = view.panel_image(view.chrome,Rect2(power_bar.position.x,power_bar.position.y-68*factor,340*factor,62*factor)); heart_panel.name = "CastleHeartPanel"
	heart_button = text_button(heart_panel,Rect2(Vector2(6,5)*factor,Vector2(328,52)*factor),"",Callable(self,"activate_heart"))
	heart_button.name = "CombatHeartActivate"
	heart_icon = TextureRect.new()
	heart_icon.position = Vector2(8,6)*factor
	heart_icon.size = Vector2(40,40)*factor
	heart_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	heart_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	heart_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heart_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	heart_button.add_child(heart_icon)
	heart_name_label = view.tray_label(heart_button,"",Rect2(Vector2(54,2)*factor,Vector2(168,34)*factor),18,true)
	heart_name_label.name = "HeartName"
	heart_meta_label = view.tray_label(heart_button,"",Rect2(Vector2(224,2)*factor,Vector2(96,34)*factor),17,false)
	heart_meta_label.name = "HeartMeta"
	heart_meta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	heart_charge_width = 266.0*factor
	var heart_track := ColorRect.new()
	heart_track.name = "HeartChargeTrack"
	heart_track.position = Vector2(54,38)*factor
	heart_track.size = Vector2(heart_charge_width,6*factor)
	heart_track.color = Color("#0d0a14")
	heart_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heart_button.add_child(heart_track)
	heart_charge_fill = ColorRect.new()
	heart_charge_fill.name = "HeartChargeFill"
	heart_charge_fill.size = Vector2(0,6*factor)
	heart_charge_fill.color = Color("#e8bd76")
	heart_charge_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heart_track.add_child(heart_charge_fill)
	heart_panel.hide()
	power_mana_label = view.tray_label(power_bar,words("마력 %d","MP %d","魔力 %d") % GameState.mana,Rect2(Vector2(14,8)*factor,Vector2(174,50)*factor),21,true)
	power_mana_label.name = "DemonPowerManaLabel"
	if battle != null and battle.demon_powers != null:
		var order: Array = battle.demon_powers.order()
		for i in range(order.size()):
			var pid := str(order[i])
			var def: Dictionary = battle.demon_powers.definition(pid)
			var pbtn := text_button(power_bar,Rect2(Vector2(198+i*264,6)*factor,Vector2(254,54)*factor),"",func(): choose_power(pid))
			pbtn.name = "Power_" + pid
			power_buttons[pid] = pbtn
			var picon: TextureRect = view.art_at(pbtn,str(def.get("icon",ART+"tactic_guard.png")),Rect2(Vector2(8,5)*factor,Vector2(44,44)*factor)); picon.material = gold_material
			view.tray_label(pbtn,battle.demon_powers.localized_text(def.get("name",{})),Rect2(Vector2(56,5)*factor,Vector2(124,44)*factor),18,true).name = "PowerName"
			var meta_lbl: Label = view.tray_label(pbtn,"%d MP" % int(def.get("mana",0)),Rect2(Vector2(182,5)*factor,Vector2(66,44)*factor),17,false)
			meta_lbl.name = "PowerMeta"; meta_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	command_hint = view.tray_label(bar,words("전술 명령 · 6초","Tactics · 6s","战术指令 · 6秒"),Rect2(14*factor,4*factor,868*factor,28*factor),18)
	command_hint.name = "CommandHint"
	for i in range(TACTICS.size()):
		var id: String = TACTICS[i]
		var control := text_button(bar,Rect2(Vector2(14+i*218,34)*factor,Vector2(210,108)*factor),"",func(): choose_command(id))
		control.name = "Command_"+id; control.tooltip_text = LanguageSettings.text(TITLES[i])
		command_buttons[id] = control
		var icon: TextureRect = view.art_at(control,ART+"tactic_"+id+".png",Rect2(Vector2(8,6)*factor,Vector2(42,42)*factor)); icon.material = gold_material
		var tag: Label = view.tray_label(control,words("대상","Target","目标") if i<2 else words("즉시","Instant","即时"),Rect2(Vector2(54,30)*factor,Vector2(88,24)*factor),18,true)
		tag.name = "CommandMode"; tag.add_theme_color_override("font_color",Color("d6bf92"))
		view.tray_label(control,command_name(id),Rect2(Vector2(54,4)*factor,Vector2(148,26)*factor),20,true).name = "CommandName"
		view.tray_label(control,descriptions()[i],Rect2(Vector2(6,52)*factor,Vector2(198,50)*factor),15).name = "CommandDescription"
		var timer: Label = view.tray_label(control,"",Rect2(Vector2(144,30)*factor,Vector2(58,24)*factor),18,true)
		timer.name = "CommandRemaining"
		command_timers[id] = timer
		var ring := preload("res://scripts/ui/CommandTimer.gd").new(); ring.position = Vector2(4,3)*factor; ring.size = Vector2(50,50)*factor
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE; control.add_child(ring); command_rings[id] = ring
	var divider := ColorRect.new(); divider.color = Color("88734e"); divider.position = Vector2(890,34)*factor; divider.size = Vector2(2,108)*factor; divider.mouse_filter = Control.MOUSE_FILTER_IGNORE; bar.add_child(divider)
	speed_heading = view.tray_label(bar,words("속도","Speed","速度"),Rect2(Vector2(902,4)*factor,Vector2(344,28)*factor),20,true)
	for i in range(4):
		var id: String = ["pause","1","2","3"][i]
		var speed := text_button(bar,Rect2(Vector2(904+i*86,34)*factor,Vector2(80,108)*factor),"",func(): choose_speed(id))
		speed_buttons[id] = speed
		var icon: TextureRect = view.art_at(speed,ART+"speed_"+id+".png",Rect2(Vector2(12,6)*factor,Vector2(56,56)*factor)); icon.material = gold_material
		view.tray_label(speed,words("정지","Pause","暂停") if i==0 else words(id+"배",id+"×",id+"倍"),Rect2(Vector2(2,68)*factor,Vector2(76,34)*factor),21,true).name = "SpeedName"
	feedback = preload("res://scripts/ui/CommandMapFeedback.gd").new(); feedback.name = "CommandMapFeedback"; feedback.ui = self
	feedback.mouse_filter = Control.MOUSE_FILTER_IGNORE; view.chrome.add_child(feedback); view.chrome.move_child(feedback,0)
	target_banner = view.panel_image(view.chrome,Rect2(view.size.x/view.ui_unit-544,320,520,230)); target_banner.name = "CommandTargetBanner"
	target_label = view.tray_label(target_banner,"",Rect2(20,12,480,130),28,true)
	text_button(target_banner,Rect2(20,150,480,64),words("× 취소","× Cancel","× 取消"),cancel_command).name = "CancelTarget"
	target_banner.hide()
	command_notice = view.tray_label(view.chrome,"",Rect2(view.size.x/view.ui_unit-620,320,596,120),24,true); command_notice.hide()
	command_notice.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	LanguageSettings.locale_changed.connect(update_command_notice)
	battle_status = view.label_at(view.chrome,"",Vector2(24,218 if view.food_enabled() else 154),20,true)
	health_status = view.label_at(view.chrome,"",Vector2(24,284 if view.food_enabled() else 220),18)
	fixed_hp_panel = preload("res://scripts/ui/BattleFixedHPPanel.gd").new()
	view.chrome.add_child(fixed_hp_panel)
	fixed_hp_panel.setup(self, view, battle)
	skills = Control.new(); skills.name = "SelectedMonsterSkills"; skills.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.chrome.add_child(skills)
	view.update_phase_controls()
	view.ui_rects.erase("tabs")
	view.ui_rects.build = Rect2(bar.position*view.ui_unit,bar.size*view.ui_unit)
	view.ui_rects["demon_powers"] = Rect2(power_bar.position*view.ui_unit,power_bar.size*view.ui_unit)
	view.ui_rects["battle_status"] = Rect2(Vector2(20,125 if view.food_enabled() else 100)*view.ui_unit,Vector2(490,85)*view.ui_unit)
	battle.root._build_update3_duo_link_combat_hud()
	refresh()

func button(parent: Control, path: String, point: Vector2, width: float, action: Callable, hint: String) -> TextureButton:
	var control := preload("res://scripts/ui/ReadableTooltipTextureButton.gd").new(); control.texture_normal = view.texture(path)
	control.ignore_texture_size = true; control.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	control.position = point; control.size = Vector2.ONE*width; control.tooltip_text = LanguageSettings.ui_text(hint)
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	control.pressed.connect(action); parent.add_child(control); return control

func choose_speed(id: String) -> void:
	if id=="pause": battle.set_pause_state(not battle.root.combat_paused)
	else: battle.set_speed(float(id))
	refresh()

func choose_command(id: String) -> void:
	if id not in TACTICS: return
	pending_power = ""
	if id in ["emergency_retreat","hold_ground"]:
		if battle.issue_command(id): show_command_notice(id)
		pending_command = ""
	else: pending_command = "" if pending_command==id else id
	update_back_behavior()
	refresh()

func choose_power(id: String) -> void:
	if battle == null or battle.demon_powers == null or not battle.demon_powers.can_cast(id): return
	var def: Dictionary = battle.demon_powers.definition(id)
	pending_command = ""
	if str(def.get("mode","instant")) == "instant":
		if battle.demon_powers.cast(id):
			show_power_notice(battle.demon_powers.localized_text(def.get("name",{})))
		pending_power = ""
	else:
		pending_power = "" if pending_power == id else id
	update_back_behavior()
	refresh()

func _apply_heart_icon(heart_id: String) -> void:
	heart_icon_id = heart_id
	var heart_def: Dictionary = DataRegistry.update3_castle_hearts.get(heart_id, {})
	var art: Dictionary = heart_def.get("art", {})
	var sheet_path: String = str(art.get("icon_sheet", ""))
	if sheet_path != "" and ResourceLoader.exists(sheet_path):
		var sheet: Texture2D = load(sheet_path) as Texture2D
		if sheet != null:
			var grid: Array = art.get("grid", [3, 2])
			var cell: Array = art.get("icon_cell", [0, 0])
			var cols: int = maxi(1, int(grid[0]) if grid.size() > 0 else 3)
			var rows: int = maxi(1, int(grid[1]) if grid.size() > 1 else 2)
			var col: int = clampi(int(cell[0]) if cell.size() > 0 else 0, 0, cols - 1)
			var row: int = clampi(int(cell[1]) if cell.size() > 1 else 0, 0, rows - 1)
			var cell_size: Vector2 = sheet.get_size() / Vector2(float(cols), float(rows))
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(Vector2(float(col) * cell_size.x, float(row) * cell_size.y), cell_size)
			heart_icon.texture = atlas
			var unit_script = preload("res://scripts/units/Unit.gd")
			heart_icon.material = unit_script._make_sheet_chroma_material() if unit_script._sheet_requires_chroma_key(sheet_path) else null
			return
	heart_icon.material = null
	heart_icon.texture = preload("res://assets/ui/kit/icons/icon_throne_64.png")

func activate_heart() -> void:
	if battle == null or not battle.running or battle.root.combat_paused: return
	pending_command = ""; pending_power = ""; update_back_behavior()
	var result: Dictionary = battle.root._activate_update3_heart()
	var heart_id: String = str(battle.root.update3_active_run.get("heart", {}).get("heart_id", ""))
	var hname: String = LanguageSettings.ui_text(str(DataRegistry.update3_castle_hearts.get(heart_id, {}).get("display_name", words("성의 심장", "Castle Heart", "城之心"))))
	if bool(result.get("ok", false)):
		show_power_notice("%s · %s" % [hname, words("발동!", "Activated!", "已发动！")])
	else:
		show_power_notice(LanguageSettings.ui_text(str(result.get("error", words("심장을 발동할 수 없습니다.", "Heart is not ready.", "暂时无法发动城之心。")))))
	refresh()

func cancel_command() -> void:
	pending_command = ""; pending_power = ""; update_back_behavior(); refresh()

func update_back_behavior() -> void:
	# Intercept Android Back only while choosing a target; restore its prior policy.
	if (pending_command!="" or pending_power!="") and get_tree().quit_on_go_back:
		previous_back_quit = true; get_tree().quit_on_go_back = false
	elif pending_command=="" and pending_power=="": restore_back_behavior.call_deferred()

func restore_back_behavior() -> void:
	if pending_command=="" and pending_power=="": get_tree().quit_on_go_back = previous_back_quit

func show_power_notice(text_value: String, seconds: float = 1.8) -> void:
	notice_command = ""
	command_notice.text = text_value
	notice_until = Time.get_ticks_msec()/1000.0 + seconds
	command_notice.show()

func notify_telegraph_started(_kind: String) -> void:
	if battle == null or not battle.running or not is_instance_valid(view) or not view.has_method("show_feature_guide"):
		return
	view.show_feature_guide(
		TutorialGuidanceHistory.GUIDE_COUNTER_TELEGRAPH,
		words("특수 행동 저지 (COUNTER!)", "Interrupt Warning (COUNTER!)", "打断特殊行动（拦截成功！）"),
		words(
			"적 머리 위 경고 시 집중 공격 · 넉백/스턴 · 어둠 충격파 · 폭발 지뢰로 저지하면 기절과 추가 마력을 얻습니다.",
			"When a warning bar appears, interrupt with Focus Attack, knockback/stun, Dark Shockwave, or Blast Mine for stun + bonus Mana.",
			"敌方头顶出现蓄力警告时，用集火、击退/眩晕、暗影冲击波或爆炸地雷打断，可造成眩晕并获得额外魔力。"
		),
		false,
		6.0
	)

func _maybe_show_combat_feature_guides() -> void:
	if battle == null or not battle.running or not is_instance_valid(view) or not view.has_method("show_feature_guide"):
		return
	var flow = battle.root.get("start_flow")
	if flow != null and (is_instance_valid(flow.guide) or not flow.command_seen):
		return
	var day_val: int = int(GameState.day)
	var cycle_val: int = int(battle.root.campaign_cycle_index)
	if battle.demon_powers != null and battle.demon_powers.unlocked("dark_shockwave") and battle.demon_powers.available_mana() >= battle.demon_powers.cost("dark_shockwave"):
		if TutorialGuidanceHistory.should_show_feature_guide(TutorialGuidanceHistory.GUIDE_DEMON_POWERS, day_val, cycle_val, false):
			var body_power: String = words(
				"남은 마력으로 권능 4종을 발동할 수 있습니다. 아이콘 터치 후 목표 위치 탭 · 취소 버튼으로 해제.",
				"Spend Mana to cast Demon Powers. Tap an icon, then tap a target · use Cancel to clear.",
				"消耗魔力可施放魔王权能。点击图标后再点目标位置 · 点击取消按钮退出。"
			) if UISettings.is_mobile_input() else words(
				"남은 마력으로 권능 4종을 발동할 수 있습니다. [1]~[4] 단축키 · ESC 취소.",
				"Spend Mana to cast Demon Powers. Keys [1]–[4] to cast · ESC to cancel.",
				"消耗魔力可施放4种魔王权能。快捷键 [1]～[4] · ESC 取消。"
			)
			if view.show_feature_guide(TutorialGuidanceHistory.GUIDE_DEMON_POWERS, words("마왕 권능 사용법", "Using Demon Powers", "魔王权能用法"), body_power, false):
				battle.root.set_meta("v150_power_hint_shown", true)
				return
	if is_instance_valid(heart_panel) and heart_panel.visible and is_instance_valid(heart_button):
		if TutorialGuidanceHistory.should_show_feature_guide(TutorialGuidanceHistory.GUIDE_CASTLE_HEART, day_val, cycle_val, true):
			var body_heart: String = words(
				"게이지가 100% 차면 좌하단 성의 심장 버튼을 터치해 전투 중 1회 발동할 수 있습니다.",
				"At 100% charge, tap the Castle Heart button on the lower left to activate once per battle.",
				"充能满100%后，点击左下角城之心按钮即可每场战斗发动1次。"
			) if UISettings.is_mobile_input() else words(
				"게이지가 100% 차면 좌하단 심장 버튼 클릭 또는 [H] 키로 전투 중 1회 발동할 수 있습니다.",
				"At 100% charge, click the Heart button or press [H] to activate once per battle.",
				"充能满100%后，点击左下角城之心按钮或按 [H] 键即可每场战斗发动1次。"
			)
			if view.show_feature_guide(TutorialGuidanceHistory.GUIDE_CASTLE_HEART, words("성의 심장 전투 발동", "Castle Heart Activation", "城之心战斗发动"), body_heart, true):
				preload("res://scripts/ui/TutorialButtonGlow.gd").attach(heart_button, TutorialGuidanceHistory.GUIDE_CASTLE_HEART)

func show_command_notice(id: String) -> void:
	notice_command = id
	update_command_notice()
	notice_until = Time.get_ticks_msec()/1000.0+1.8; command_notice.show()

func update_command_notice(_locale: String = "") -> void:
	if notice_command!="": command_notice.text = LanguageSettings.text(NOTICES[TACTICS.find(notice_command)])

func select_unit(unit: Node) -> void:
	if is_instance_valid(selected): selected.set_selected(false)
	selected = unit; battle.root.selected_unit = unit
	for c in skills.get_children(): c.free()
	skill_buttons.clear()
	if not is_instance_valid(unit) or not unit.is_alive(): skills.hide(); return
	unit.set_selected(true); skills.show()
	var slots: Array = battle.skill_slots_for(unit)
	var panel: Control = view.panel_image(skills,Rect2(0,0,252,148 if bool(unit.get_meta("food_hungry",false)) else 98)); panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UISettings.is_mobile_input(): panel.size = Vector2(548,230 if bool(unit.get_meta("food_hungry",false)) else 180)
	view.label_at(panel,LanguageSettings.ui_text(unit.display_name)+" · HP %d/%d" % [unit.hp,unit.max_hp],Vector2(12,5),15,true).name = "SelectedVitals"
	if bool(unit.get_meta("food_hungry",false)):
		var hungry_text: Label = view.label_at(panel,LanguageSettings.text("map.hungry_atk_20_ncannot_heal_at_recovery_nests"),Vector2(12,99),16)
		if UISettings.is_mobile_input(): hungry_text.position.y = 152
		hungry_text.name = "HungryStatus"; hungry_text.modulate = Color(1,.65,.4)
	var count := 0
	for slot in range(slots.size()):
		if slots[slot]==null: continue
		var definition: Dictionary = DataRegistry.skill(str(slots[slot]))
		if bool(definition.get("passive",false)): continue
		var b := button(panel,str(definition.get("icon",ART+"skill_block.png")),Vector2(10+count*60,30),56,
			func(): battle.request_unit_skill(unit,slot),str(definition.get("display_name",slots[slot])))
		if UISettings.is_mobile_input(): b.position = Vector2(38+count*132,58)
		b.set_meta("slot",slot); b.set_meta("skill_id",str(slots[slot])); skill_buttons.append(b); count += 1
	direct_button = button(panel,ART+"skill_direct_control_v2.png",Vector2(10+count*60,30),56,func():
		battle.direct_unit = null if battle.direct_unit==unit else unit
		unit.stop_navigation(),
		LanguageSettings.text("map.direct_control_right_click_a_road_to_move_click_again_for_auto_defense"))
	if UISettings.is_mobile_input():
		direct_button.position = Vector2(38+count*132,58)
		direct_button.tooltip_text = view.root.continuity.localized("직접 조종: 도로를 터치해 이동합니다. 다시 누르면 자동 방어로 돌아갑니다.","Direct control: tap a road to move. Tap again for automatic defense.","直接操控：点击道路移动，再次点击恢复自动防御。")
	position_skills()

func position_skills() -> void:
	if not is_instance_valid(selected) or not selected.is_alive(): skills.hide(); return
	var point: Vector2 = view.world.to_global(selected.position)/view.ui_unit
	var screen: Vector2 = view.size/view.ui_unit
	var factor: float = view.camera_scale/view.ui_unit*Presentation.ui_scale(selected.unit_id)
	if UISettings.is_mobile_input():
		point = (view.world.position+selected.position*view.camera_scale)/view.ui_unit
		factor = 1.0
	skills.scale = Vector2.ONE*factor
	# Follow the monster, and choose the side away from the nearest screen edge.
	var x: float = point.x+42*factor if point.x+300*factor<screen.x else point.x-294*factor
	x = clampf(x,8,maxf(8,screen.x-252*factor-8))
	var y: float = clampf(point.y-116*factor,190,maxf(190,screen.y-220-148*factor))
	if UISettings.is_mobile_input():
		x = clampf(point.x+42 if point.x+590<screen.x else point.x-590,8,screen.x-556)
		y = clampf(point.y-196,190,screen.y-430)
	skills.position = Vector2(x,y)
	var label: Label = skills.find_child("SelectedVitals",true,false)
	if label!=null: label.text = LanguageSettings.ui_text(selected.display_name)+" · HP %d/%d" % [selected.hp,selected.max_hp]
	for b in skill_buttons:
		var available: bool = selected.skill_ready(b.get_meta("skill_id")) and not battle.root.combat_paused
		b.modulate = Color.WHITE if available else Color(.4,.4,.5)

func map_input(event: InputEvent) -> bool:
	if not event is InputEventMouseButton or not event.pressed: return false
	if event.button_index==MOUSE_BUTTON_RIGHT and (pending_command!="" or pending_power!=""):
		cancel_command(); return true
	var point: Vector2 = view.world.to_local(event.position)
	if UISettings.is_mobile_input(): point = (event.position-view.world.position)/view.camera_scale
	if event.button_index==MOUSE_BUTTON_LEFT and pending_command=="" and pending_power=="" and battle.promotions.click_portal(point,selected): return true
	if UISettings.is_mobile_input() and is_instance_valid(battle.direct_unit) and pending_command=="" and pending_power=="":
		if battle.map.is_walkable(point): battle.move_unit_to_point(battle.direct_unit,point,true)
		return true
	if event.button_index==MOUSE_BUTTON_RIGHT and is_instance_valid(battle.direct_unit):
		if battle.map.is_walkable(point): battle.move_unit_to_point(battle.direct_unit,point,true)
		return true
	if event.button_index!=MOUSE_BUTTON_LEFT: return false
	if pending_power!="":
		var pdef: Dictionary = battle.demon_powers.definition(pending_power)
		if battle.demon_powers.cast(pending_power, point):
			show_power_notice(battle.demon_powers.localized_text(pdef.get("name",{})))
		cancel_command(); return true
	if pending_command!="":
		var target: Node
		if pending_command=="focus_attack":
			target = pick_display_unit(battle.root.enemy_units,point,true)
			if target==null: cancel_command(); return true
		elif not battle.map.is_walkable(point): cancel_command(); return true
		if battle.issue_command(pending_command,point,target): show_command_notice(pending_command)
		cancel_command(); return true
	var unit: Node = pick_display_unit(battle.root.monster_units,point)
	if unit!=null: select_unit(unit); return true
	return false

func pick_display_unit(candidates: Array, point: Vector2, feet_fallback: bool = false) -> Node:
	var result: Node
	var nearest := 80.0
	var on_body := false
	for candidate in candidates:
		if not candidate.is_alive(): continue
		var rect: Rect2 = candidate.visible_body_rect()
		var inside := rect.has_point(point)
		if inside:
			if not on_body or candidate.map_visual.z_index>result.map_visual.z_index:
				result = candidate; on_body = true
		elif not on_body:
			var distance: float = (candidate.position if feet_fallback else rect.get_center()).distance_to(point)
			if distance<nearest: nearest = distance; result = candidate
	return result

func refresh() -> void:
	if not battle.running: return
	command_hint.text = words("전술 명령 · 6초","Tactics · 6s","战术指令 · 6秒")
	speed_heading.text = words("속도","Speed","速度")
	target_banner.get_node("CancelTarget").text = words("× 취소","× Cancel","× 取消")
	var alive := 0
	for enemy in battle.root.enemy_units:
		if enemy.is_alive(): alive += 1
	battle_status.text = LanguageSettings.text("map.day_d_wave_d_d_enemies_d") % [GameState.day,battle.root.spawned_count,battle.root.wave_manager.total_to_spawn,alive]
	health_status.text = LanguageSettings.text("map.throne_d_d_gold_stolen_d_s") % [GameState.demon_lord_hp,GameState.demon_lord_max_hp,battle.root.treasure_gold_stolen_this_battle,
		LanguageSettings.text("map.paused") if battle.root.combat_paused else LanguageSettings.text("map.d_1fs") % [battle.root.combat_speed,battle.root.combat_time]]
	var remaining: float = battle.command_remaining()
	target_banner.visible = pending_command!="" or pending_power!=""
	if target_banner.visible:
		if pending_power!="":
			target_label.text = words("권능을 시전할 위치를 누르세요","Choose a target area for the power","点击要施放权能的位置")
		else:
			target_label.text = words("모일 길을 누르세요","Choose a road to rally","点击要集结的道路") if pending_command=="rally" else words("공격할 적을 누르세요","Choose an enemy to attack","点击要攻击的敌人")
		view.ui_rects["command_target"] = Rect2(target_banner.position*view.ui_unit,target_banner.size*view.ui_unit)
	else: view.ui_rects.erase("command_target")
	for id in command_buttons:
		var control: Control = command_buttons[id]
		control.get_node("CommandName").text = command_name(id)
		control.get_node("CommandDescription").text = descriptions()[TACTICS.find(id)]
		control.get_node("CommandMode").text = words("대상","Target","目标") if TACTICS.find(id)<2 else words("즉시","Instant","即时")
		var active: bool = id==battle.command and remaining>0
		command_buttons[id].add_theme_stylebox_override("normal",command_style(active or id==pending_command))
		command_timers[id].text = "%.1fs"%remaining if active else ""
		command_timers[id].visible = active
		command_rings[id].remaining = remaining if active else 0.0; command_rings[id].queue_redraw()
	for id in speed_buttons:
		speed_buttons[id].get_node("SpeedName").text = words("정지","Pause","暂停") if id=="pause" else words(id+"배",id+"×",id+"倍")
		var active: bool = battle.root.combat_paused if id=="pause" else not battle.root.combat_paused and int(id)==int(battle.root.combat_speed)
		speed_buttons[id].add_theme_stylebox_override("normal",command_style(active))
	if battle != null and battle.demon_powers != null and is_instance_valid(power_mana_label):
		power_mana_label.text = words("마력 %d","MP %d","魔力 %d") % battle.demon_powers.available_mana()
		var power_order: Array = battle.demon_powers.order()
		for pid in power_buttons:
			var pbtn: Button = power_buttons[pid]
			var pdef: Dictionary = battle.demon_powers.definition(pid)
			var pname: String = battle.demon_powers.localized_text(pdef.get("name",{}))
			pbtn.get_node("PowerName").text = pname
			var unlocked_flag: bool = battle.demon_powers.unlocked(pid)
			var cd_left: float = battle.demon_powers.cooldown_left(pid)
			if not unlocked_flag:
				pbtn.disabled = true
				pbtn.get_node("PowerMeta").text = words("성%d","S%d","城%d") % int(pdef.get("unlock_stage",1))
			elif cd_left > 0.0:
				pbtn.disabled = true
				pbtn.get_node("PowerMeta").text = "%.0fs" % ceilf(cd_left)
			else:
				pbtn.disabled = not battle.demon_powers.can_cast(pid)
				pbtn.get_node("PowerMeta").text = "%d MP" % battle.demon_powers.cost(pid)
			var key_hint: String = "[%d] " % (power_order.find(pid) + 1) if not UISettings.is_mobile_input() else ""
			pbtn.tooltip_text = "%s%s (%d MP)\n%s" % [key_hint, pname, battle.demon_powers.cost(pid), battle.demon_powers.localized_text(pdef.get("desc",{}))]
			var active_power: bool = pid == pending_power or (pid == "demon_rally" and battle.demon_powers.rally_left > 0.0) or (pid == "throne_aegis" and battle.demon_powers.aegis_left > 0.0)
			pbtn.add_theme_stylebox_override("normal", command_style(active_power))
	if is_instance_valid(heart_panel):
		var heart: Dictionary = battle.root.update3_active_run.get("heart", {})
		var heart_id: String = str(heart.get("heart_id", ""))
		var show_heart: bool = heart_id != "" and bool(heart.get("awakened", false))
		heart_panel.visible = show_heart
		if show_heart:
			view.ui_rects["castle_heart"] = Rect2(heart_panel.position * view.ui_unit, heart_panel.size * view.ui_unit)
			if heart_icon_id != heart_id:
				_apply_heart_icon(heart_id)
			var heart_def: Dictionary = DataRegistry.update3_castle_hearts.get(heart_id, {})
			var hname: String = LanguageSettings.ui_text(str(heart_def.get("display_name", words("성의 심장", "Castle Heart", "城之心"))))
			heart_name_label.text = hname
			var charge: int = clampi(int(heart.get("charge", 0)), 0, 100)
			var used: bool = bool(heart.get("active_used_this_battle", false))
			var disabled_heart: bool = bool(heart.get("disabled_this_battle", false))
			var active_rem: float = float(heart.get("active_remaining", 0.0))
			var lock_rem: float = float(heart.get("active_locked_remaining", 0.0))
			var debt_rem: float = float(heart.get("debt_disabled_remaining", 0.0))
			var hungry_hp_ok: bool = heart_id != "heart_hungry_maw" or GameState.demon_lord_hp >= 36
			var can_activate: bool = not battle.root.combat_paused and not used and not disabled_heart and lock_rem <= 0.0 and debt_rem <= 0.0 and charge >= 100 and hungry_hp_ok
			if active_rem > 0.05:
				heart_meta_label.text = "%.1fs" % active_rem
			elif disabled_heart:
				heart_meta_label.text = words("파괴", "Down", "损坏")
			elif lock_rem > 0.05:
				heart_meta_label.text = "%.0fs" % ceilf(lock_rem)
			elif used:
				heart_meta_label.text = words("완료", "Used", "已用")
			elif charge >= 100 and not hungry_hp_ok:
				heart_meta_label.text = words("HP부족", "Low HP", "HP不足")
			elif charge >= 100:
				heart_meta_label.text = words("발동!", "Ready!", "发动！")
			else:
				heart_meta_label.text = "%d%%" % charge
			heart_button.disabled = not can_activate
			heart_button.add_theme_stylebox_override("normal", command_style(can_activate or active_rem > 0.05))
			heart_charge_fill.size = Vector2(heart_charge_width * float(charge) / 100.0, heart_charge_fill.size.y)
			heart_charge_fill.color = Color("#ffe08a") if (can_activate or active_rem > 0.05) else Color("#b89558")
			var skill_id: String = str(heart_def.get("active_skill_id", ""))
			var skill_desc: String = LanguageSettings.ui_text(str(DataRegistry.skill(skill_id).get("description", ""))) if skill_id != "" else ""
			var input_hint: String = words("터치하여 발동", "Tap to activate", "点击发动") if UISettings.is_mobile_input() else words("클릭 또는 H 키로 발동", "Click or press H to activate", "点击或按 H 键发动")
			heart_button.tooltip_text = "%s (%d/100)\n%s%s" % [hname, charge, (skill_desc + "\n") if skill_desc != "" else "", input_hint]
		else:
			view.ui_rects.erase("castle_heart")
	if fitted_locale!=LanguageSettings.locale:
		preload("res://scripts/ui/FontReadability.gd").apply(bar)
		if is_instance_valid(power_bar):
			preload("res://scripts/ui/FontReadability.gd").apply(power_bar)
		if is_instance_valid(heart_panel) and heart_panel.visible:
			preload("res://scripts/ui/FontReadability.gd").apply(heart_panel)
		fitted_locale = LanguageSettings.locale
	feedback.queue_redraw()
	command_notice.visible = pending_command=="" and pending_power=="" and Time.get_ticks_msec()/1000.0<notice_until
	if is_instance_valid(fixed_hp_panel):
		fixed_hp_panel.sync(0.0, true)
	view.placement.resources.mana = GameState.mana; view.placement.resources.gold = GameState.gold
	view.update_wallet()
	_maybe_show_combat_feature_guides()

func _process(delta: float) -> void:
	# Approved combat disables GameRoot's physics loop. Keep nonblocking story
	# expiry and dialogue auto timing alive under the same modal input owner.
	if battle.root.current_screen==Constants.SCREEN_COMBAT:
		battle.root._suspended_interface_tick(delta)
	# Settings keep this battle view alive while hiding it. Resume the visual
	# layout on the first visible frame, before it is drawn again.
	if not view.is_visible_in_tree():
		mobile_vitals_clock = 0.0
		return
	position_skills()
	if is_instance_valid(fixed_hp_panel):
		fixed_hp_panel.sync(delta)
	# Mobile HUD placement may run at 30Hz; actors and combat keep every tick.
	# Carry the remainder so a 60Hz display does not drift to a 20Hz schedule.
	var mobile := UISettings.is_mobile_input()
	if mobile: mobile_vitals_clock -= delta
	if not mobile or mobile_vitals_clock<=0.000001:
		layout_vitals()
		if mobile: mobile_vitals_clock = maxf(0.0,mobile_vitals_clock+1.0/30.0)
	refresh_clock += delta
	if refresh_clock>=.1: refresh_clock = 0; refresh()

func layout_vitals() -> void:
	var units: Array = battle.root.monster_units+battle.root.enemy_units
	var alive_count := 0
	for actor in units:
		if actor.is_alive(): alive_count += 1
	units.sort_custom(func(a,b):
		if a.selected!=b.selected: return a.selected
		return a.position.y<b.position.y if a.position.y!=b.position.y else a.get_instance_id()<b.get_instance_id())
	var occupied: Array[Rect2] = []
	if is_instance_valid(view.mini_clip): occupied.append(view.world.global_transform.affine_inverse()*view.mini_clip.get_global_rect())
	var screen_bounds := Rect2(Vector2.ZERO,view.size)
	var top_bar_y: float = power_bar.position.y if is_instance_valid(power_bar) else bar.position.y
	var safe: Rect2 = view.world.global_transform.affine_inverse()*Rect2(Vector2(12,354)*view.ui_unit,Vector2(view.size.x-24*view.ui_unit,maxf(80,(top_bar_y-368)*view.ui_unit)))
	var avoid: Array = [battle_status,health_status,target_banner,command_notice]
	if is_instance_valid(fixed_hp_panel) and fixed_hp_panel.is_visible_in_tree(): avoid.append(fixed_hp_panel)
	if is_instance_valid(power_bar): avoid.append(power_bar)
	if is_instance_valid(heart_panel) and heart_panel.visible: avoid.append(heart_panel)
	if is_instance_valid(view.get("feature_guide_toast")): avoid.append(view.feature_guide_toast)
	if battle.root.get("combat_story_feed")!=null: avoid.append(battle.root.combat_story_feed.panel)
	if battle.root.get("v130r_story")!=null: avoid.append(battle.root.v130r_story.bark_panel)
	for control in avoid:
		if is_instance_valid(control) and control.is_visible_in_tree(): occupied.append(view.world.global_transform.affine_inverse()*control.get_global_rect())
	var bodies: Array[Rect2] = []
	for actor in units:
		if actor.is_alive(): bodies.append(actor.visible_body_rect())
	if skills.visible and is_instance_valid(selected):
		occupied.append(Rect2(view.world.to_local(skills.global_position),Vector2(252,148 if bool(selected.get_meta("food_hungry",false)) else 98)*skills.scale*view.ui_unit/view.camera_scale).grow(8))
	for unit in units:
		# Separate nearly coincident feet only in presentation space. Never feed
		# this offset into navigation, body blocking, ranges or combat timers.
		var offset := Vector2.ZERO
		if unit.is_alive():
			for other in units:
				if other==unit or not other.is_alive(): continue
				var separation: Vector2 = unit.position-other.position
				if separation.length_squared()>=24.0*24.0: continue
				var side := -1.0 if unit.get_instance_id()<other.get_instance_id() else 1.0
				offset += Vector2(side*8,side*3)*(1.0-separation.length()/24.0)
			offset = offset.clamp(Vector2(-10,-4),Vector2(10,4))
		if not unit.display_offset.is_equal_approx(offset):
			unit.display_offset = offset; unit._apply_visual_pose()
		unit.health.set_crowded(alive_count>=10)
		unit.vitals.visible = unit.health.should_show() and screen_bounds.intersects(view.world.global_transform*unit.visible_body_rect())
		unit.update_silhouette()
		if not unit.vitals.visible: unit.vitals_link.hide(); continue
		if unit.health.simple_overhead:
			unit.set_vitals_position(unit.fixed_overhead_position())
			continue
		var desired: Vector2 = unit.desired_vitals_position(view.camera_scale)
		var chosen := desired
		var extent: Vector2 = unit.vitals_rect().size+Vector2(8,8)
		var placed := false
		for slot in range(25):
			# Keep connectors local: five nearby rows and columns, never a bar
			# on the far side of the map. Overflow is available through selection.
			var column := ceili(float(slot/5)/2)*(1 if (slot/5)%2==0 else -1)
			var row := ceili(float(slot%5)/2)*(1 if slot%2==0 else -1)
			var point: Vector2 = desired+Vector2(column*extent.x,row*extent.y)
			var local: Rect2 = unit.vitals_rect_at(Vector2.ZERO)
			point = point.clamp(safe.position-local.position,safe.end-local.end)
			var rect: Rect2 = unit.vitals_rect_at(point).grow(3)
			var blocked := false
			for body in bodies:
				if rect.intersects(body): blocked = true; break
			if blocked: continue
			for other in occupied:
				if rect.intersects(other): blocked = true; break
			if not blocked: chosen = point; occupied.append(rect); placed = true; break
		# Extremely crowded off-camera edges keep their body visible without a
		# misleading bar outside the view. Selecting still exposes exact HP.
		if not placed: unit.vitals.hide(); unit.vitals_link.hide(); continue
		unit.set_vitals_position(chosen)

static func prepare_result_controls(node: Node) -> void:
	# Keep existing result actions/signals and layout, using the existing GPT kit art.
	if node.get_script()!=null and node.get_script().resource_path=="res://scripts/ui/kit/KitSurface.gd":
		node.hide(); return
	if node.has_method("apply_dialogue_frame"):
		node.apply_dialogue_frame()
	elif node is Panel or node is PanelContainer or node is Button:
		var panel := StyleBoxTexture.new()
		panel.texture = preload("res://assets/ui/uiux/obsidian_button.png") if node is Button else preload("res://assets/ui/uiux/obsidian_panel.png")
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
			panel.set_texture_margin(side,24); panel.set_content_margin(side,12)
		if node is Button:
			for key in ["normal","hover","pressed","disabled","focus"]: node.add_theme_stylebox_override(key,panel)
		else: node.add_theme_stylebox_override("panel",panel)
	if node is Label or node is RichTextLabel:
		node.add_theme_font_override("font",preload("res://assets/fonts/NEXON_Maplestory_Light.otf"))
		if node is RichTextLabel:
			for key in ["normal_font","italics_font","mono_font"]: node.add_theme_font_override(key,preload("res://assets/fonts/NEXON_Maplestory_Light.otf"))
			node.add_theme_font_override("bold_font",preload("res://assets/fonts/NEXON_Maplestory_Bold.otf"))
	if node is Button:
		if node.text!="": node.tooltip_text = node.text
		node.text = ""
		if node.has_method("set_label"): node.set_label("")
		if "selected_marker" in node: node.selected_marker = false
		if "jewel" in node: node.jewel = false
		if node.icon==null: node.icon = preload("res://assets/maps/v130r_step2/ui/menu_info.png")
		if LanguageSettings.text("map.next") in node.tooltip_text or LanguageSettings.text("map.continue") in node.tooltip_text or node.name=="LegacyNextButton": node.icon = preload("res://assets/maps/v130r_step4/speed_1.png")
		elif LanguageSettings.text("map.title") in node.tooltip_text: node.icon = preload("res://assets/ui/kit/icons/icon_close_128.png")
		node.expand_icon = true
	for child in node.get_children(): prepare_result_controls(child)

static func food_result_panel(root: Node) -> void:
	var ledger: Dictionary = root.result_summary.get("food_ledger",{})
	if ledger.is_empty(): return
	var panel := preload("res://scripts/ui/FoodSettlementToast.gd").new()
	panel.name = "FoodSettlementPanel"
	panel.ledger = ledger.duplicate(true)
	panel.root = root
	root.ui_layer.add_child(panel)
