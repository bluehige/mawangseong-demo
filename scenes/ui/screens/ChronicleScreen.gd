extends Control
class_name ChronicleScreen

signal canceled
signal settings_requested
signal ending_requested
signal companion_requested(id: String, codex: bool)

const ChronicleServiceScript = preload("res://scripts/systems/chronicle/ChronicleService.gd")
const CouncilChronicleScript = preload("res://scripts/systems/chronicle/CouncilChronicleService.gd")
const UXTheme = preload("res://scripts/ui/UIUXTheme.gd")
const UIFontScript = preload("res://scripts/ui/UIFont.gd")
const FRONT_ART_SHEET := preload("res://assets/ui/fronts/front_chronicle_sheet.png")
const BREAKPOINT_WIDTH := 1600.0
const TAB_NAMES := ["전선·심장", "라이벌·합동 기억", "회차·후일담", "엔딩"]
const Kit = preload("res://scripts/ui/kit/UIKit.gd")
const Surface = preload("res://scripts/ui/kit/KitSurface.gd")
var companions: Array = []
var selected_companion := ""

var view_model: Dictionary = {}
var update4_catalogs: Dictionary = {}
var active_tab := 0
var section_by_tab: Dictionary = {}
var scroll_by_tab: Dictionary = {}
var focus_after_build := ""
var content_root: Control
var _rebuild_queued := false
var _physical_width_override := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_queue_rebuild)
	get_viewport().size_changed.connect(_queue_rebuild)
	_queue_rebuild()


func setup(profile: Dictionary, catalogs: Dictionary, goals: Dictionary, council_profile: Dictionary = {}, council_catalogs: Dictionary = {}) -> void:
	view_model = ChronicleServiceScript.build_view_model(profile, catalogs, goals)
	update4_catalogs = council_catalogs.duplicate(true)
	view_model["update4"] = CouncilChronicleScript.build_view_model(council_profile, council_catalogs)
	if is_node_ready():
		_queue_rebuild()


func set_physical_width_override_for_tests(width: float) -> void:
	_physical_width_override = maxf(0.0, width)


func layout_mode_for_viewport(_viewport_size: Vector2) -> String:
	return "tabs"

func layout_contract(viewport_size: Vector2) -> Dictionary:
	return _layout_contract_for_mode(viewport_size,"tabs")

func _layout_contract_for_mode(viewport_size: Vector2,_mode: String) -> Dictionary:
	var margin:=54.0 if viewport_size.x>=BREAKPOINT_WIDTH else 24.0
	var gap:=12.0
	var banner_h:=82.0 if viewport_size.y<800.0 else 96.0
	var tab_h:=72.0 if UISettings.is_touch_ui() else 60.0
	var footer_h:=72.0 if UISettings.is_touch_ui() else 56.0
	var tab_y:=16.0+banner_h+12.0
	var content_y:=tab_y+tab_h+12.0
	var footer_y:=viewport_size.y-footer_h-16.0
	var content_h:=maxf(240.0,footer_y-content_y-12.0)
	var width:=(viewport_size.x-margin*2-gap*3)/4
	var rects: Dictionary={"content":Rect2(margin,content_y,viewport_size.x-margin*2,content_h)}
	for index in range(4): rects["tab_%d"%index]=Rect2(margin+(width+gap)*index,tab_y,width,tab_h)
	return rects

func _queue_rebuild() -> void:
	if _rebuild_queued:
		return
	_rebuild_queued = true
	call_deferred("_build")


func _build() -> void:
	_rebuild_queued = false
	if size.x < 10 or size.y < 10: return
	if is_instance_valid(content_root):
		remove_child(content_root); content_root.queue_free()
	content_root = Control.new()
	content_root.name = "ChronicleCanvas"
	content_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.theme = Kit.scaled_theme(UISettings.text_scale,UISettings.is_touch_ui())
	add_child(content_root)
	var backdrop := TextureRect.new()
	backdrop.name = "RecordsCastleBackground"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.texture = load("res://assets/ui/onboarding/scenes/scene_demon_castle_dialogue.png")
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(backdrop)
	var margin := 54.0 if size.x >= BREAKPOINT_WIDTH else 24.0
	var gap := 12.0
	var banner_h := 82.0 if size.y < 800.0 else 96.0
	var footer_h := 72.0 if UISettings.is_touch_ui() else 56.0
	var footer_y := size.y - footer_h - 16.0
	var banner := _glass_panel(content_root,Rect2(margin,16,size.x-margin*2,banner_h),"RecordsTitleBanner")
	_add_label(banner,_loc("기록실 · 연대기","Records · Chronicle","记录室 · 编年史"),Rect2(20,4,banner.size.x-40,banner_h-8),34 if size.y<800.0 else 44,UXTheme.GOLD,HORIZONTAL_ALIGNMENT_CENTER,UIFontScript.ROLE_EMPHASIS)
	var rects := layout_contract(size)
	var tab_captions := [
		_loc("전선·심장","Fronts · Hearts","前线·城之心"),
		_loc("라이벌·합동 기억","Rivals · Duo Links","劲敌·合击记忆"),
		_loc("회차·후일담","Runs · Epilogues","周目·后日谈"),
		_loc("엔딩","Endings","结局")
	]
	for index in 4:
		var caption: String = tab_captions[index]
		var button := _add_button(content_root,caption,rects["tab_%d"%index],_open_record_tab.bind(index))
		button.name = "ChronicleTab%d"%index
		if index == active_tab:
			button.theme_type_variation = "KitPrimary"
			button.set_meta("kit_selected",true); button.surface.sync(button)
	_build_page_panel(rects.content,mini(active_tab,2))
	# Responsive bottom toolbar: guarantee zero horizontal overlap at 1280px+ and touch height >= 72px.
	var avail_w := size.x - margin * 2.0 - gap * 4.0
	var w0 := floorf(avail_w * 0.22)
	var w1 := floorf(avail_w * 0.22)
	var w2 := floorf(avail_w * 0.18)
	var w3 := floorf(avail_w * 0.18)
	var x0 := margin
	var x1 := x0 + w0 + gap
	var x2 := x1 + w1 + gap
	var x3 := x2 + w2 + gap
	var x4 := x3 + w3 + gap
	var w4 := maxf(140.0, size.x - margin - x4)
	_build_accessibility_controls(content_root,Rect2(x0,footer_y,w0,footer_h))
	var choice := OptionButton.new()
	choice.name = "RecordCompanionOption"
	choice.position = Vector2(x1,footer_y); choice.size = Vector2(w1,footer_h)
	choice.tooltip_text = _loc("동료 기록 선택","Choose companion records","选择伙伴记录")
	content_root.add_child(choice)
	choice.add_theme_font_size_override("font_size",UISettings.scaled_font_size(20 if size.y<800.0 else 22))
	for id in companions:
		choice.add_item(LanguageSettings.ui_text(str(DataRegistry.monster(id).get("display_name",id))))
		choice.set_item_metadata(choice.item_count-1,id)
		if id == selected_companion: choice.select(choice.item_count-1)
	choice.item_selected.connect(func(index: int): selected_companion = str(choice.get_item_metadata(index)))
	if selected_companion == "" and not companions.is_empty(): selected_companion = str(companions[0])
	var memory := _add_button(content_root,_loc("동료 기억","Memories","伙伴记忆"),Rect2(x2,footer_y,w2,footer_h),func(): companion_requested.emit(selected_companion,false))
	memory.name = "RecordsMemoryButton"; memory.disabled = companions.is_empty()
	var codex := _add_button(content_root,_loc("동료 도감","Companions","伙伴图鉴"),Rect2(x3,footer_y,w3,footer_h),func(): companion_requested.emit(selected_companion,true))
	codex.name = "RecordsCompanionButton"
	var close_label := _loc("돌아가기","Back","返回") if UISettings.is_mobile_input() else _loc("돌아가기 · ESC","Back · ESC","返回 · ESC")
	var close := _add_button(content_root,close_label,Rect2(x4,footer_y,w4,footer_h),_cancel)
	close.name = "ChronicleCloseButton"
	if focus_after_build != "":
		var focused := content_root.find_child(focus_after_build,true,false) as Control
		if focused != null: focused.grab_focus()
		focus_after_build = ""

func _loc(ko: String, en: String, zh: String) -> String:
	return en if LanguageSettings.locale == "en" else (zh if LanguageSettings.locale == "zh_CN" else ko)

func _open_record_tab(index: int) -> void:
	if index == 3: ending_requested.emit()
	else: _select_tab(index)

func _glass_panel(parent: Control, rect: Rect2, id: String) -> Panel:
	var pane := Panel.new()
	pane.theme = content_root.theme
	pane.name = id; pane.position = rect.position; pane.size = rect.size
	pane.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	parent.add_child(pane)
	var surface := Surface.new()
	pane.add_child(surface); surface.sync(pane)
	surface._material.set_shader_parameter("top_color",Color(0.16,0.10,0.23,0.82))
	surface._material.set_shader_parameter("bottom_color",Color(0.05,0.03,0.09,0.82))
	return pane

func _build_page_panel(rect: Rect2,page_index: int) -> void:
	var panel:=_glass_panel(content_root,rect,"ChroniclePage%d"%page_index)
	panel.name="ChroniclePage%d"%page_index
	panel.position=rect.position
	panel.size=rect.size
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE

	var sections:=_sections(page_index)
	var selected:=clampi(int(section_by_tab.get(page_index,0)),0,maxi(0,sections.size()-1))
	section_by_tab[page_index]=selected
	var nav_w:=clampf(rect.size.x*0.24,240.0,340.0)
	var nav:=ScrollContainer.new()
	nav.name="ChronicleSectionList"
	nav.position=Vector2(20,20)
	nav.size=Vector2(nav_w,rect.size.y-40)
	nav.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	nav.follow_focus=true
	panel.add_child(nav)
	var list:=VBoxContainer.new()
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",10)
	nav.add_child(list)
	var btn_h:=78.0 if UISettings.is_touch_ui() else 72.0
	for index in sections.size():
		var b:=_add_button(list,str(sections[index].title),Rect2(0,0,nav_w-16,btn_h),Callable(self,"_select_section").bind(index))
		b.name="ChronicleSection%d"%index
		b.custom_minimum_size=Vector2(nav_w-16,btn_h)
		b.clip_contents=true
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if index==selected:
			b.theme_type_variation="KitPrimary"
			b.set_meta("kit_selected",true); b.surface.sync(b)
	var detail_x:=nav_w+42.0
	_add_label(panel,str(sections[selected].title),Rect2(detail_x,22,rect.size.x-detail_x-28,56),26 if size.y<800.0 else 32,UXTheme.GOLD,HORIZONTAL_ALIGNMENT_LEFT,UIFontScript.ROLE_EMPHASIS)
	var scroll:=ScrollContainer.new()
	scroll.name="ChronicleScroll%d"%page_index
	scroll.position=Vector2(detail_x,94)
	scroll.size=Vector2(rect.size.x-detail_x-32,rect.size.y-114)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.focus_mode=Control.FOCUS_ALL
	panel.add_child(scroll)
	scroll.set_deferred("scroll_vertical",int(scroll_by_tab.get("%d:%d"%[page_index,selected],0)))
	var label:=Label.new()
	label.name="ChroniclePageText%d"%page_index
	label.custom_minimum_size.x=maxf(260,scroll.size.x-28)
	label.text=LanguageSettings.ui_text(str(sections[selected].body))
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font",UIFontScript.font_for_role(UIFontScript.ROLE_BODY))
	label.add_theme_font_size_override("font_size",UISettings.scaled_font_size(22 if size.y<800.0 else 24))
	label.add_theme_color_override("font_color",UXTheme.PAPER)
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	scroll.add_child(label)

func _sections(page_index: int) -> Array:
	var result: Array=[]
	var current: Dictionary={}
	for line in _page_text(page_index).split("\n"):
		var clean:=line.strip_edges()
		if clean.begins_with("[") and clean.ends_with("]"):
			if not current.is_empty(): result.append(current)
			current={"title":clean.trim_prefix("[").trim_suffix("]"),"body":""}
		elif not current.is_empty(): current.body+=line+"\n"
	if not current.is_empty(): result.append(current)
	var fallback_titles := [_loc("전선·심장","Fronts · Hearts","前线·城之心"),_loc("라이벌·합동 기억","Rivals · Duo Links","劲敌·合击记忆"),_loc("회차·후일담","Runs · Epilogues","周目·后日谈"),_loc("엔딩","Endings","结局")]
	if result.is_empty(): result.append({"title":fallback_titles[clampi(page_index,0,3)],"body":_loc("아직 기록이 없습니다.","No records yet.","暂无记录。")})
	for section in result: section.body=str(section.body).strip_edges()
	return result

func _select_section(index: int) -> void:
	remember_scroll()
	section_by_tab[active_tab]=index
	focus_after_build="ChronicleSection%d"%index
	_queue_rebuild()

func _sheet_cell(sheet: Texture2D, cell: Vector2i, grid: Vector2i) -> AtlasTexture:
	var cell_size := Vector2(sheet.get_width() / float(grid.x), sheet.get_height() / float(grid.y))
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(Vector2(cell) * cell_size, cell_size)
	return atlas


func _chroma_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = "shader_type canvas_item; void fragment(){ vec4 c=texture(TEXTURE,UV); float m=min(c.r,c.b)-c.g; float balance=1.0-smoothstep(0.10,0.32,abs(c.r-c.b)); float k=smoothstep(0.10,0.34,m)*balance; c.a*=1.0-k; COLOR=c; }"
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _page_text(page_index: int) -> String:
	match page_index:
		0:
			return _front_heart_text()
		1:
			return _rival_link_text()
		_:
			return _run_epilogue_text()


func _front_heart_text() -> String:
	var lines: Array[String] = ["[%s]" % _loc("전선 숙련","Front Mastery","前线熟练")]
	for entry_value in view_model.get("fronts", []):
		var entry: Dictionary = entry_value
		var state := _loc("%d%% · 클리어 %d회","%d%% · Cleared %d","%d%% · 通关%d次") % [int(entry.get("mastery", 0)), int(entry.get("clear_count", 0))] if bool(entry.get("unlocked", false)) else _loc("잠김 · %s","Locked · %s","未解锁 · %s") % LanguageSettings.ui_text(str(entry.get("lock_hint", "")))
		lines.append("• %s\n  %s" % [LanguageSettings.ui_text(str(entry.get("name", ""))), state])
	lines.append("\n[%s]" % _loc("심장 숙련","Heart Mastery","城之心熟练"))
	for entry_value in view_model.get("hearts", []):
		var entry: Dictionary = entry_value
		var state := "%d%%" % int(entry.get("mastery", 0)) if bool(entry.get("unlocked", false)) else _loc("잠김 · %s","Locked · %s","未解锁 · %s") % LanguageSettings.ui_text(str(entry.get("lock_hint", "")))
		lines.append("• %s\n  %s" % [LanguageSettings.ui_text(str(entry.get("name", ""))), state])
	lines.append("\n[%s]" % _loc("의회 지역 숙련 · 0~3등급","Council Region Mastery · Lv.0–3","议会区域熟练 · 0~3级"))
	for entry_value in view_model.get("update4", {}).get("regions", []):
		var entry: Dictionary = entry_value
		lines.append("• %s  Lv.%d\n  %s" % [LanguageSettings.ui_text(str(entry.get("name", ""))), int(entry.get("mastery_level", 0)), LanguageSettings.ui_text(str(entry.get("benefit_text", "")))])
	lines.append("\n" + _loc("숙련 보상은 문패·기록 카드 같은 꾸미기와 이야기뿐이며, 공격력·체력 같은 전투 수치는 오르지 않습니다.","Mastery rewards unlock cosmetics and stories only; combat stats never increase.","熟练奖励仅限名牌与记录等装饰和故事，不会提升攻击或生命等战斗数值。"))
	return "\n\n".join(lines)


func _rival_link_text() -> String:
	var lines: Array[String] = ["[%s]" % _loc("라이벌 관계","Rival Relations","劲敌关系")]
	for entry_value in view_model.get("rivals", []):
		var entry: Dictionary = entry_value
		lines.append("• %s  %d/100\n  %s" % [LanguageSettings.ui_text(str(entry.get("name", ""))), int(entry.get("relation", 0)), LanguageSettings.ui_text(str(entry.get("lock_hint", "")))])
	lines.append("\n[%s]" % _loc("합동 기억","Duo Memories","合击记忆"))
	for entry_value in view_model.get("links", []):
		var entry: Dictionary = entry_value
		lines.append("• %s\n  %s" % [LanguageSettings.ui_text(str(entry.get("name", ""))), _loc("기억 확인·합동기 해금","Memory viewed · Duo link unlocked","记忆已确认 · 合击技已解锁") if bool(entry.get("unlocked", false)) else _loc("잠김 · %s","Locked · %s","未解锁 · %s") % LanguageSettings.ui_text(str(entry.get("lock_hint", "")))])
	lines.append("\n[%s]" % _loc("경쟁 마왕 서신 · 각 5개","Rival Demon Letters · 5 each","竞争魔王书信 · 各5封"))
	for entry_value in view_model.get("update4", {}).get("rival_letters", []):
		var entry: Dictionary = entry_value
		if not bool(entry.get("unlocked",false)): continue
		lines.append("• %s · %s\n  %s" % [LanguageSettings.ui_text(str(entry.get("rival_name", ""))), LanguageSettings.ui_text(str(entry.get("subject", "???"))), LanguageSettings.ui_text(str(entry.get("body", "")))])
	return "\n\n".join(lines)


func _run_epilogue_text() -> String:
	var lines: Array[String] = ["[%s]" % _loc("최근 5회차","Recent 5 Cycles","最近5次周目")]
	var recent: Array = view_model.get("recent_runs", [])
	if recent.is_empty():
		lines.append("• " + _loc("아직 완료한 회차가 없습니다.","No completed cycles yet.","尚无已完成周目。"))
	else:
		for index in range(recent.size() - 1, -1, -1):
			var entry: Dictionary = recent[index]
			lines.append(_loc("• %d회차 · %s\n  %s %s","• Cycle %d · %s\n  %s %s","• 第%d周目 · %s\n  %s %s") % [int(entry.get("cycle_index", 0)), LanguageSettings.ui_text(str(entry.get("front_name", entry.get("front_id", "")))), str(entry.get("ending_code", "")), LanguageSettings.ui_text(str(entry.get("ending_title", entry.get("ending_id", ""))))])
	lines.append("\n[%s]" % _loc("최근 5회 의회 회차 비교","Recent 5 Council Runs","最近5次议会周目对比"))
	var council_recent: Array = view_model.get("update4", {}).get("recent_runs", [])
	if council_recent.is_empty():
		lines.append("• " + _loc("아직 완료한 의회 회차가 없습니다.","No completed council runs yet.","尚无已完成议会周目。"))
	else:
		for index in range(council_recent.size() - 1, -1, -1):
			var entry: Dictionary = council_recent[index]
			var day30: Dictionary = entry.get("day30", {})
			var outpost_state := _loc("생존","Survived","幸存") if bool(entry.get("outpost_survived", false)) else _loc("파괴","Destroyed","被毁")
			var zone_state := (_loc("임시 배치","Temporary","临时部署") if bool(entry.get("expansion_temporary", true)) else _loc("확장 배치","Expanded","扩建部署")) if int(entry.get("zone_record_version",0)) == 1 else _loc("이전 회차 기록","Prior record","旧周目记录")
			lines.append(_loc(
				"• %d회차 · %s %s\n  지역 %s · 전초 %s/%s · 구역 %s\n  대표 %s · 관계 %s\n  왕관 %s · 인장 %d · 표 %d · 독립 %d\n  DAY30 %.1f초 · 본성 생존 %d/확장 생존 %d · 구역 피해 %s",
				"• Cycle %d · %s %s\n  Regions %s · Outpost %s/%s · Wing %s\n  Rep %s · Relations %s\n  Crown %s · Seals %d · Votes %d · Indep %d\n  DAY30 %.1fs · Keep alive %d/Wing alive %d · Zone dmg %s",
				"• 第%d周目 · %s %s\n  区域 %s · 前哨 %s/%s · 区域 %s\n  代表 %s · 关系 %s\n  王冠 %s · 印章 %d · 票数 %d · 独立 %d\n  第30天 %.1f秒 · 主城存活 %d/扩建存活 %d · 区域伤害 %s"
			) % [
				int(entry.get("cycle_index", 0)), str(entry.get("ending_code", "")), _council_ending_title(entry),
				_region_names(entry.get("region_order", [])), _catalog_name("outpost_types",str(entry.get("outpost_type_id", ""))), outpost_state, zone_state,
				_catalog_name("rival_lords",str(entry.get("representative_id", ""))), _relation_text(entry.get("rival_relations", {})), _catalog_name("crown_evolutions",str(entry.get("crown_form_id", ""))), int(entry.get("council_seals", 0)), int(entry.get("council_votes", 0)), int(entry.get("independence", 0)),
				float(day30.get("time_seconds", 0.0)), int(day30.get("original_survivors", 0)), int(day30.get("expansion_survivors", 0)), _zone_damage_text(day30.get("damage_by_zone", {}))
			])
	lines.append("\n[%s]" % _loc("왕관 진화 도감","Crown Evolution Codex","王冠进化图鉴"))
	for entry_value in view_model.get("update4", {}).get("crowns", []):
		var entry: Dictionary = entry_value
		lines.append("• %s\n  %s" % [LanguageSettings.ui_text(str(entry.get("name", "???"))) if bool(entry.get("seen", false)) else "???", _loc("%s · 약점: %s","%s · Weakness: %s","%s · 弱点：%s") % [LanguageSettings.ui_text(str(entry.get("role", ""))), LanguageSettings.ui_text(str(entry.get("weakness", "")))] if bool(entry.get("seen", false)) else _loc("잠김 · %s","Locked · %s","未解锁 · %s") % LanguageSettings.ui_text(str(entry.get("lock_hint", "")))])
	lines.append("\n[%s]" % _loc("후일담 카드","Epilogue Cards","后日谈卡片"))
	for entry_value in view_model.get("epilogues", []):
		var entry: Dictionary = entry_value
		if bool(entry.get("unlocked", false)):
			lines.append("• %s\n  %s" % [LanguageSettings.ui_text(str(entry.get("title", ""))), LanguageSettings.ui_text(str(entry.get("text", "")))])
	return "\n\n".join(lines)


func _build_accessibility_controls(panel: Control, rect: Rect2) -> void:
	var button := _add_button(panel,_loc("접근성 설정","Accessibility","辅助设置"),rect,func(): settings_requested.emit())
	button.name = "ChronicleSettingsShortcut"


func _select_tab(index: int) -> void:
	remember_scroll()
	active_tab = clampi(index, 0, 3)
	focus_after_build="ChronicleTab%d"%active_tab
	_queue_rebuild()

func remember_scroll() -> void:
	if not is_instance_valid(content_root): return
	var scroll := content_root.find_child("ChronicleScroll%d"%active_tab,true,false) as ScrollContainer
	if scroll!=null: scroll_by_tab["%d:%d"%[active_tab,int(section_by_tab.get(active_tab,0))]]=scroll.scroll_vertical


func _cancel() -> void:
	canceled.emit()


func _add_label(parent: Control, text_value: String, rect: Rect2, font_size: int, color: Color, alignment: HorizontalAlignment, role: String) -> Label:
	var label := Label.new()
	label.position = rect.position
	label.size = rect.size
	label.text = LanguageSettings.ui_text(text_value)
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", UIFontScript.font_for_role(role))
	label.add_theme_font_size_override("font_size", UISettings.scaled_font_size(maxi(20, font_size)))
	label.add_theme_color_override("font_color", color)
	label.tooltip_text = label.text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _add_button(parent: Control, text_value: String, rect: Rect2, callback: Callable) -> Button:
	var button: Button = load("res://scripts/ui/kit/KitButton.gd").new()
	button.configure(LanguageSettings.ui_text(text_value),0,"",LanguageSettings.ui_text(text_value))
	button.position = rect.position; button.size = rect.size
	parent.add_child(button)
	Kit.inherit_theme(button,content_root.theme)
	button.custom_minimum_size = rect.size
	button.add_theme_font_size_override("font_size",UISettings.scaled_font_size(20 if size.y<800.0 else 22))
	button.pressed.connect(callback)
	return button

func _style(fill: Color, border: Color, width: int, radius: int) -> StyleBox:
	return UXTheme.panel(fill, border, width, radius)

func _catalog_name(catalog: String,id: String) -> String:
	if id=="" or id=="없음": return _loc("없음","None","无")
	return LanguageSettings.ui_text(str(update4_catalogs.get(catalog,{}).get(id,{}).get("display_name",_loc("기록된 항목","Recorded","已记录"))))

func _region_names(ids: Array) -> String:
	var names: Array[String]=[]
	for id in ids: names.append(_catalog_name("regions",str(id)))
	return " → ".join(names) if not names.is_empty() else _loc("기록 없음","No record","无记录")

func _relation_text(relations: Dictionary) -> String:
	var parts: Array[String]=[]
	for id in relations: parts.append("%s %d"%[_catalog_name("rival_lords",str(id)),int(relations[id])])
	return " · ".join(parts) if not parts.is_empty() else _loc("기록 없음","No record","无记录")

func _zone_damage_text(damage: Dictionary) -> String:
	var parts: Array[String]=[]
	for floor_id in ["original","expansion"]:
		if damage.has(floor_id): parts.append("%s %.0f"%[_loc("본성","Keep","主城") if floor_id=="original" else _loc("확장","Wing","扩建"),float(damage[floor_id])])
	return " · ".join(parts) if not parts.is_empty() else _loc("기록 없음","No record","无记录")

func _council_ending_title(entry: Dictionary) -> String:
	var id := str(entry.get("ending_id",""))
	if str(entry.get("ending_code","")) == "E18": id = "ending_two_floors_one_throne"
	return LanguageSettings.ui_text(str(DataRegistry.update4_council_endings.get(id,{}).get("display_name",entry.get("ending_title",id))))
