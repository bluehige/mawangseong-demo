extends Node
## One owner for title -> prologue -> naming -> first-day guidance.
const Grade = preload("res://scripts/map_builder/ApprovedGradeProgression.gd")
const Buildings = preload("res://scripts/map_builder/ApprovedPlacement.gd")
const Members = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")
const UIFont = preload("res://scripts/ui/UIFont.gd")
const Obsidian = preload("res://scripts/ui/ObsidianStyleBox.gd")
const ButtonGlow = preload("res://scripts/ui/TutorialButtonGlow.gd")
const TEXT_PATH := "res://data/v130r/start_flow.json"
var root: Node
var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEXT_PATH))
var menu_open := false
var selected_difficulty := "normal"
var difficulty_open := false
var prologue_index := 0
var naming_turn := 0
var naming := false
var fresh := false
var intro_complete := true
var guide_step := 5
var command_seen := true
var play_seconds := 0.0
var guide: Control
var guide_key := ""
var command_paused := false
var command_pause_owned := false
var replaying := false
var replay_on_continue := false
var suspended_map: Control
var suspended_battle_paused := false
var _highlight_sig := ""

func has_live_battle_view() -> bool:
	var view: Node = root.ui_layer.get_node_or_null("ApprovedMapManagement")
	return view != null and view.get("battle") != null and view.battle.running

func setup(game: Node) -> void:
	root = game
	var entry: String = game.get_tree().current_scene.scene_file_path if game.get_tree().current_scene!=null else ""
	if entry=="res://scenes/main/Main.tscn":
		for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
		ProjectSettings.set_setting("debug/start_flow14",true)
	LanguageSettings.locale_changed.connect(locale_changed)

func before_screen_change(destination: String) -> void:
	if is_instance_valid(suspended_map):
		if destination not in ["settings","dialogue","combat"]: abandon_battle(suspended_map); suspended_map.queue_free(); suspended_map = null
		return
	var view: Node = root.ui_layer.get_node_or_null("ApprovedMapManagement") if root.ui_layer!=null else null
	if view!=null and view.get("battle")==null and root.current_screen=="management" and GameState.day==int(view.placement.day):
		view.sync_campaign_wallet()
	if view==null or view.get("battle")==null or not view.battle.running or destination=="combat": return
	if destination in ["settings","dialogue"]:
		Grade.stash(root,view.placement,view.monster_ui.assignments)
		suspended_battle_paused = root.combat_paused
		view.battle.set_pause_state(true,false)
		view.get_parent().remove_child(view); root.add_child(view)
		view.hide(); view.set_physics_process(false); suspended_map = view
		root.set_process_input(true)
	else: abandon_battle(view)

func restore_battle_view() -> bool:
	if not is_instance_valid(suspended_map): return false
	suspended_map.get_parent().remove_child(suspended_map); root.ui_layer.add_child(suspended_map)
	suspended_map.show(); suspended_map.set_physics_process(true); suspended_map = null
	root.world_overlay_layer.hide()
	if root.quarter_renderer!=null: root.quarter_renderer.set_world_layers_visible(false)
	# Dialogue, settings and their rebuilds all resume the same simulation.
	root.combat_scene.set_pause_state(suspended_battle_paused,false)
	root.set_physics_process(false); root.set_process_input(false)
	return true

func abandon_battle(view: Node) -> void:
	var battle = view.battle
	if battle==null: return
	battle.running = false; battle._clear_active_combat_tweens()
	if UISettings.is_mobile_input(): battle.dispose_mobile_presentation()
	root.graph = battle.original_graph; root.rooms = battle.original_rooms; root.combat_scene = battle.original_controller
	if root.effect_root.get_parent()!=battle.effects_home: root.effect_root.reparent(battle.effects_home,false)
	root.effect_root.position = Vector2.ZERO; root._clear_units()
	root.set_physics_process(true); root.set_process_input(true)

func text(key: String) -> String:
	return str(catalog[LanguageSettings.locale].get(key,key))

func _commands_guide_text() -> String:
	if UISettings.is_mobile_input():
		return root.continuity.localized(
			"모여!·공격!·지켜!·후퇴! 명령은 6초간 유지됩니다. 취소 버튼으로 해제하며 확인 시 재개됩니다.",
			"Rally!, Attack!, Hold!, Retreat! last 6s. Use Cancel to clear, then tap Got it to resume.",
			"集合、攻击、坚守、撤退持续6秒，点取消按钮退出，确认后继续。"
		)
	return text("commands")

func locale_changed(_locale: String) -> void:
	if root.current_screen=="title" or root.current_screen=="prologue" or root.current_screen=="name_entry": root._set_screen(root.current_screen,false)
	guide_key = ""

func open_menu() -> void:
	menu_open = true; root._onboarding_set_stage("LV00_START_MENU"); root._set_screen("title",false)

func reset_run() -> void:
	AchievementService.fresh_campaign()
	fresh = true; intro_complete = false; guide_step = 1; command_seen = false
	play_seconds = 0.0; naming = false; prologue_index = 0; replaying = false; replay_on_continue = false
	if root.has_meta(Grade.SESSION): root.remove_meta(Grade.SESSION)
	if Buildings.enabled():
		var initial := Buildings.initial(root,"F")
		Grade.stash(root,initial,{})
	root.tutorial_manager.active = false
	root.tutorial_gate_enabled = false

func start_prologue() -> void:
	root.get_viewport().set_input_as_handled()
	reset_run()
	root._onboarding_set_stage("LV00_PROLOGUE")
	root._set_screen("prologue",false)

func build_prologue() -> void:
	var screen := ColorRect.new(); screen.color = Color.BLACK; screen.size = Vector2(1920,1080)
	root.ui_layer.add_child(screen)
	screen.name = "StartPrologue"; screen.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var lines: Array = catalog[LanguageSettings.locale].prologue
	var text := label(screen,str(lines[prologue_index]),Rect2(270,400,1380,250),38,"PrologueText")
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button(screen,text("skip"),Rect2(1640,50,220,64),begin_naming,"PrologueSkip")
	button(screen,text("next"),Rect2(760,840,400,76),next_prologue,"PrologueNext")
	var hint := label(screen,text("advance_hint"),Rect2(510,940,900,50),22,"PrologueHint")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hint.modulate.a = .6
	screen.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: next_prologue())
	root._shutdown_audio_for_exit()

func next_prologue() -> void:
	if root.current_screen!="prologue": return
	if prologue_index<6:
		prologue_index += 1
		var lbl: Label = root.ui_layer.find_child("PrologueText",true,false) as Label
		if is_instance_valid(lbl):
			lbl.text = str(catalog[LanguageSettings.locale].prologue[prologue_index])
		else:
			root._set_screen("prologue",false)
	else: begin_naming()

func begin_naming() -> void:
	root.get_viewport().set_input_as_handled()
	naming = true; naming_turn = 0
	root._onboarding_set_stage("LV01_NAME_ENTRY")
	root._set_screen("name_entry",false)

func next_naming() -> void:
	preload("res://scripts/achievements/AchievementGameplay.gd").read_line("START_NAME_QUESTION_"+str(naming_turn),"CHR_BATI")
	naming_turn += 1
	if naming_turn == 1:
		var lbl: Label = root.ui_layer.find_child("NamingTalk",true,false) as Label
		if is_instance_valid(lbl):
			lbl.text = str(catalog[LanguageSettings.locale].name_talk[1])
			return
	root._set_screen("name_entry",false)

func build_naming_talk() -> void:
	var screen: Panel = root.hud.panel(Rect2(0,0,1920,1080),Color("#08060d"),Color.TRANSPARENT,"NamingConversation","flat")
	screen.name = "NamingConversation"
	screen.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	root._onboarding_add_scene_illustration(screen,Rect2(0,0,1920,1080),root.ONBOARDING_START_SCENE)
	var art: TextureRect = root.hud.texture(screen,root._onboarding_speaker_portrait_path("CHR_BATI","dry"),Rect2(650,160,620,530))
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var box := raster_panel(screen,Rect2(310,700,1300,285),"NamingTalkPanel")
	label(box,text("bati"),Rect2(42,24,400,44),28,"NamingSpeaker")
	label(box,str(catalog[LanguageSettings.locale].name_talk[mini(naming_turn,1)]),Rect2(42,82,1216,100),32,"NamingTalk")
	button(box,text("next"),Rect2(950,198,300,62),next_naming,"NamingNext")
	screen.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			screen.accept_event()
			next_naming())

func input(event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE,KEY_ENTER]:
		if event.keycode==KEY_ENTER and root.get_viewport().gui_get_focus_owner() is BaseButton: return false
		if root.current_screen=="prologue": next_prologue(); return true
		if root.current_screen=="name_entry" and naming and naming_turn<2: next_naming(); return true
	return false

func valid_name(value: String) -> bool:
	var name_text := value.strip_edges()
	if name_text.length()<1 or name_text.length()>12: return false
	for c in name_text:
		if c in "<>:{}[]/\\|\"*?" or c.unicode_at(0)<32 or c.unicode_at(0)==127: return false
	return true

func confirm_name() -> void:
	naming = false
	root._onboarding_set_stage("LV02_NAME_CONFIRMED")
	var text := text("name_confirm").replace("{name}",GameState.player_name)
	root._onboarding_begin_dialogue([{"id":"START_NAME_CONFIRMED","speaker":"CHR_BATI","text":text,"v130r_text":true}],"management","start_day1")

func enter_day1() -> void:
	GameState.day = 1
	root._onboarding_set_stage("LV03_DAY01_MANAGEMENT_TUTORIAL")
	if fresh and not intro_complete and root._story_begin_trigger("management_entered",{},"management","start_guide",false,1):
		return
	root._set_screen("management",false)
	management_intro.call_deferred()

func management_intro() -> void:
	if not fresh or intro_complete or root.current_screen!="management": return
	if root._story_begin_trigger("management_entered",{},"management","start_guide",false,1): return
	after_intro()

func after_intro() -> void:
	if root.story_director.is_active() or not root.onboarding_dialogue_queue.is_empty(): return
	if root.v130r_story.management(root): return
	intro_complete = true
	root._schedule_campaign_autosave("management")
	guide_key = ""

func _process(delta: float) -> void:
	if root==null or root.ui_layer==null: return
	if root.current_screen not in ["title","settings","prologue","name_entry"] and not root.pause_menu_open: play_seconds += delta
	if root.current_screen not in ["management","combat"] or root.pause_menu_open or not intro_complete:
		clear_guide(); return
	var view: Node = root.ui_layer.get_node_or_null("ApprovedMapManagement")
	if view==null: clear_guide(); return
	if view.battle!=null:
		if not command_seen and view.battle.running:
			if guide_key!="command":
				clear_guide()
				if not command_pause_owned: command_paused = root.combat_paused; command_pause_owned = true
				view.battle.set_pause_state(true)
				var view_w: float = view.size.x / view.ui_unit
				show_guide(view,"command",_commands_guide_text(),Rect2((view_w-760.0)*0.5,410.0,760.0,248.0),ack_commands)
		else: clear_guide()
		return
	if guide_step>4 or not (replaying or (fresh and GameState.day==1)): clear_guide(); return
	if guide_step==2 and view.placement.buildings.any(func(b): return not b.fixed): advance_guide(); return
	if guide_step==3:
		if view.monster_ui.mode!="place" and guide_key=="":
			view.monster_ui.set_mode("place")
			view.focus_day1_entrance()
		var placed := 0
		for id in view.monster_ui.assignments:
			if view.monster_ui.members[id].species_id in ["slime","goblin","imp"]: placed += 1
		if placed>=3: advance_guide(); return
	var key := "%d:%s:%s" % [guide_step,LanguageSettings.locale,view.monster_ui.mode]
	if key!=guide_key: show_guide(view,key,text("guide_"+str(guide_step)),guide_rect(view),advance_guide if guide_step==1 else Callable())
	if is_instance_valid(guide):
		var hsig := "%d:%s:%s:%s:%s:%s:%.2f:%s" % [guide_step,LanguageSettings.locale,str(view.size),str(view.ui_unit),str(view.camera_center.round()),str(view.local_ui("build").position),snappedf(view.camera_scale,0.01),view.monster_ui.mode]
		if hsig != _highlight_sig:
			_highlight_sig = hsig
			update_highlights(view)

func guide_rect(view: Node) -> Rect2:
	var view_w: float = view.size.x / view.ui_unit
	var dock_y: float = view.local_ui("build").position.y
	if guide_step == 1 or guide_step == 4:
		var w := 740.0 if guide_step == 1 else 720.0
		var h := 286.0 if guide_step == 1 else 240.0
		var x := (view_w - w) * 0.5
		var y := clampf((dock_y - h) * 0.5, 48.0, dock_y - h - 24.0)
		return Rect2(x, y, w, h)
	var w := 860.0
	return Rect2((view_w - w) * 0.5, 16.0, w, 204.0)

func _guide_pill_style(bg: Color = Color(0.08,0.065,0.12,0.94), border: Color = Color("#c8a86b"), radius: int = 12, border_w: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg; style.border_color = border
	style.set_border_width_all(border_w); style.set_corner_radius_all(radius)
	style.shadow_color = Color(0,0,0,0.46); style.shadow_size = 8; style.shadow_offset = Vector2(0,2)
	return style

func _guide_label(parent: Node, content: String, rect: Rect2, font_size: int, id: String) -> Label:
	var result := Label.new()
	result.name = id; result.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.add_theme_font_override("font",UIFont.font_for_role(UIFont.ROLE_BODY))
	result.add_theme_font_size_override("font_size",UISettings.scaled_font_size(font_size))
	result.add_theme_color_override("font_color",Color("#f4eadc"))
	result.text = content; result.position = rect.position; result.size = rect.size
	parent.add_child(result)
	return result

func show_guide(view: Node, key: String, content: String, rect: Rect2, callback: Callable) -> void:
	clear_guide(); guide_key = key; _highlight_sig = ""
	guide = Control.new(); guide.name = "StartGuide"; guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	guide.z_as_relative = false; guide.z_index = 3940
	guide.scale = Vector2.ONE*view.ui_unit
	view.add_child(guide)
	var box := Panel.new(); box.name = "StartGuidePanel"; box.position = rect.position; box.size = rect.size
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.add_theme_stylebox_override("panel",_guide_pill_style(Color(0.075,0.062,0.115,0.95),Color("#c8a86b"),12,1))
	guide.add_child(box)
	var accent := ColorRect.new(); accent.color = Color("#d8b672"); accent.position = Vector2(14,0); accent.size = Vector2(rect.size.x-28,2)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(accent)
	var step_label := ""
	if key == "command":
		step_label = text("battle")
	elif view.placement.buildings.any(func(b): return not b.fixed):
		step_label = "1 / 3" if guide_step == 1 else "2 / 3" if guide_step == 3 else "3 / 3"
	else:
		step_label = str(guide_step)+" / 4"
	var heading := _guide_label(box,text("guide_title")+"  ·  "+step_label,Rect2(24,16,rect.size.x-48,36),24,"StartGuideHeading")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_override("font",UIFont.font_for_role(UIFont.ROLE_EMPHASIS))
	heading.add_theme_color_override("font_color",Color("#f2d590"))
	var body_h: float = rect.size.y - 126.0 if callback.is_valid() else rect.size.y - 108.0
	var body := _guide_label(box,content,Rect2(32,58,rect.size.x-64,body_h),22,"StartGuideText")
	body.add_theme_color_override("font_color",Color("#fff6e8"))
	body.add_theme_constant_override("line_spacing",6)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.hud._register_target("StartGuideText",body)
	if callback.is_valid():
		var next_btn := Button.new(); next_btn.name = "StartGuideNext"; next_btn.text = text("understood")
		next_btn.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		next_btn.position = Vector2((rect.size.x-184)*0.5,rect.size.y-62); next_btn.size = Vector2(184,48)
		next_btn.add_theme_font_override("font",UIFont.font_for_role(UIFont.ROLE_BUTTON))
		next_btn.add_theme_font_size_override("font_size",UISettings.scaled_font_size(20))
		next_btn.add_theme_color_override("font_color",Color("#ffe6ab"))
		next_btn.add_theme_stylebox_override("normal",_guide_pill_style(Color("#2a221b"),Color("#e6c373"),8,2))
		next_btn.add_theme_stylebox_override("hover",_guide_pill_style(Color("#3b3024"),Color("#ffe7a3"),8,2))
		next_btn.add_theme_stylebox_override("pressed",_guide_pill_style(Color("#211a14"),Color("#ffe7a3"),8,2))
		next_btn.add_theme_stylebox_override("focus",_guide_pill_style(Color("#3b3024"),Color("#ffe7a3"),8,2))
		next_btn.pressed.connect(callback); box.add_child(next_btn)
	else:
		var action_lbl := _guide_label(box,text("guide_do"),Rect2(24,rect.size.y-38,rect.size.x-48,28),17,"StartGuideAction")
		action_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		action_lbl.add_theme_color_override("font_color",Color("#e6c98a"))
	if key!="command": update_highlights(view)

func update_highlights(view: Node) -> void:
	if not is_instance_valid(guide): return
	var old := guide.get_node_or_null("Targets")
	if old!=null: old.free()
	var targets := Control.new(); targets.name = "Targets"; targets.mouse_filter = Control.MOUSE_FILTER_IGNORE
	targets.z_as_relative = false; targets.z_index = 3850 if guide_step == 1 else 3945
	guide.add_child(targets)
	if guide_step==1:
		var play_area := Rect2(Vector2(20,20),Vector2(view.size.x/view.ui_unit-40,view.local_ui("build").position.y-40))
		for id in ["throne","entrance","vault"]:
			var b := Buildings.building(view.placement,id)
			var point: Vector2 = view.screen_cell(Vector2(b.rect.position)+Vector2(b.rect.size)/2)/view.ui_unit
			var mark := Panel.new(); mark.name = "Highlight_"+id
			mark.position = point-Vector2(51,44); mark.size = Vector2(102,32)
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mark.visible = (id == "entrance") or play_area.has_point(point)
			mark.add_theme_stylebox_override("panel",_guide_pill_style(Color(0.08,0.065,0.12,0.92),Color("#deb974"),16,1))
			targets.add_child(mark)
			var ml := _guide_label(mark,text(id),Rect2(6,3,90,26),15,"MapLabel_"+id)
			ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ml.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			ml.add_theme_font_override("font",UIFont.font_for_role(UIFont.ROLE_EMPHASIS))
			ml.add_theme_color_override("font_color",Color("#ffe7a8"))
	elif guide_step==2:
		var bh := _guide_label(targets,"▼ "+text("build"),Rect2(view.local_ui("build").position-Vector2(0,34),Vector2(560,28)),16,"BuildHighlight")
		bh.add_theme_color_override("font_color",Color("#ffe29a"))
		ButtonGlow.attach(view.chrome.find_child("BuildTab",true,false))
		for control in view.palette_buttons.values(): ButtonGlow.attach(control)
	elif guide_step==3:
		var ph := _guide_label(targets,"▼ "+text("place"),Rect2(view.local_ui("tabs").position-Vector2(20,36),Vector2(360,28)),16,"PlaceHighlight")
		ph.add_theme_color_override("font_color",Color("#ffe29a"))
		ButtonGlow.attach(view.phase_button)
		ButtonGlow.attach(view.chrome.find_child("PlaceTab",true,false))
		ButtonGlow.attach(view.monster_ui.roster_panel.find_child("place_auto",true,false))
		# The live placement mode owns its glowing legal defense cells.
	elif guide_step==4:
		var btl := _guide_label(targets,"▼ "+text("battle"),Rect2(view.local_ui("tabs").position-Vector2(20,36),Vector2(360,28)),16,"BattleHighlight")
		btl.add_theme_color_override("font_color",Color("#ffe29a"))
		ButtonGlow.attach(view.chrome.find_child("ApprovedDayAction",true,false))

func advance_guide() -> void:
	guide_step += 1; guide_key = ""; clear_guide()
	root._schedule_campaign_autosave("management")

func ack_commands() -> void:
	command_seen = true; guide_step = 5; replaying = false; clear_guide()
	var view: Node = root.ui_layer.get_node_or_null("ApprovedMapManagement")
	if view!=null and view.battle!=null: view.battle.set_pause_state(command_paused)
	command_pause_owned = false

func clear_guide() -> void:
	_highlight_sig = ""
	if is_instance_valid(guide): guide.queue_free()
	if is_instance_valid(guide) and root != null and root.ui_layer != null:
		for glow in root.ui_layer.find_children("TutorialButtonGlow","",true,false):
			glow.hide(); glow.queue_free()
	guide = null; guide_key = ""

func before_battle(view: Node) -> bool:
	if (replaying or (fresh and GameState.day==1)) and (not intro_complete or guide_step<4):
		view.status_text.text = text("finish_guide"); return true
	if root.story_director.is_active() or not root.onboarding_dialogue_queue.is_empty(): return true
	if root._story_begin_trigger("precombat_confirmed",{},"management","start_map_battle",false): return true
	return false

func resume_battle() -> void:
	root._set_screen("management",false)
	var view: Node = root.ui_layer.get_node_or_null("ApprovedMapManagement")
	if view!=null: view.start_battle.call_deferred()

func replay_guide() -> void:
	replaying = true; intro_complete = true; guide_step = 1; command_seen = false; guide_key = ""
	replay_on_continue = root.settings_return_screen=="title"
	UISettings.set_tutorial_guidance_level(UISettings.TUTORIAL_GUIDANCE_FULL,false)
	var note: Node = root.ui_layer.find_child("ReplayStartGuideButton",true,false)
	if note!=null: note.text = text("replay_ready")

func snapshot() -> Dictionary:
	var view: Node = root.ui_layer.get_node_or_null("ApprovedMapManagement") if root.ui_layer!=null else null
	if view!=null: Grade.stash(root,view.placement,view.monster_ui.assignments)
	return {"version":1,"fresh":fresh,"replaying":replaying,"replay_on_continue":replay_on_continue,"intro_complete":intro_complete,"guide_step":guide_step,"command_seen":command_seen,"play_seconds":play_seconds,"map":root.get_meta(Grade.SESSION,{}).duplicate(true)}

func restore(value: Dictionary) -> void:
	clear_guide(); naming = false
	fresh = bool(value.get("fresh",false)); intro_complete = bool(value.get("intro_complete",true))
	replaying = bool(value.get("replaying",false))
	replay_on_continue = bool(value.get("replay_on_continue",false))
	guide_step = clampi(int(value.get("guide_step",5)),1,5); command_seen = bool(value.get("command_seen",true))
	play_seconds = maxf(0,float(value.get("play_seconds",0)))
	if root.has_meta(Grade.SESSION): root.remove_meta(Grade.SESSION)
	if value.get("map") is Dictionary and not value.map.is_empty(): root.set_meta(Grade.SESSION,value.map.duplicate(true))
	elif Buildings.enabled():
		# Older campaigns had no free-placement snapshot. Derive a safe map at
		# their saved day and preserve their wallet, roster and name.
		var baseline := Buildings.initial(root,"F")
		var grade := Grade.grade_for_stage(Grade.stage_for_day(GameState.day,baseline.stage_rules),baseline.stage_rules)
		var layout := Buildings.initial(root,grade); layout.day = GameState.day
		layout.resources = {"gold":GameState.gold,"mana":GameState.mana,"food":GameState.food}
		layout["food_state"] = GameState.food_state.duplicate(true)
		var members := Members.roster(); var owned: Array = []
		for id in members:
			if root.monster_roster.has(members[id].species_id): owned.append(id)
		Grade.stash(root,layout,Members.auto_place(layout,members,owned,GameState.food_income))
	root.tutorial_manager.active = false; root.tutorial_gate_enabled = false

func build_reset_confirmation() -> void:
	var overlay: Panel = root.hud.panel(Rect2(0,0,1920,1080),Color("#000000c0"),Color.TRANSPARENT,"TitleResetConfirmation","flat")
	overlay.name = "TitleResetConfirmation"; overlay.z_as_relative = false; overlay.z_index = 4080
	var box := raster_panel(overlay,Rect2(520,320,880,430),"OverwritePanel")
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	label(box,text("overwrite_title"),Rect2(48,38,784,60),36,"OverwriteHeading")
	label(box,text("overwrite_body"),Rect2(48,120,784,130),28,"OverwriteDescription")
	button(box,text("overwrite_yes"),Rect2(48,305,430,76),Callable(root,"_onboarding_start_new_game").bind(selected_difficulty),"TitleResetConfirmButton")
	button(box,text("cancel"),Rect2(510,305,322,76),Callable(root,"_cancel_title_reset_confirmation"),"TitleResetCancelButton").grab_focus()

func label(parent: Node, content: String, rect: Rect2, font_size: int, id: String) -> Label:
	var result := Label.new()
	result.name = id; result.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.add_theme_font_override("font",UIFont.font_for_role(UIFont.ROLE_BODY))
	result.add_theme_font_size_override("font_size",UISettings.scaled_font_size(font_size))
	result.add_theme_color_override("font_color",Color("#f4eadc"))
	result.set_meta("hud_text_fit",true)
	result.text = content; result.position = rect.position; result.size = rect.size
	parent.add_child(result)
	if id.begins_with("Difficulty"):
		result.set_meta("dialogue_layout_managed",true)
		result.autowrap_mode=TextServer.AUTOWRAP_WORD
		result.add_theme_constant_override("line_spacing",ceili(result.get_theme_font("font").get_height(result.get_theme_font_size("font_size"))*.3))
	else:preload("res://scripts/ui/DialogueLayout.gd").fit_label(result,rect,20)
	return result

func raster_panel(parent: Control, rect: Rect2, id: String) -> Panel:
	var panel := Panel.new(); panel.name = id; panel.position = rect.position; panel.size = rect.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(panel)
	var style := Obsidian.new(); style.texture = load("res://assets/ui/uiux/obsidian_panel.png")
	panel.add_theme_stylebox_override("panel",style)
	return panel

func button(parent: Control, content: String, rect: Rect2, callback: Callable, id: String) -> Button:
	var result := Button.new(); result.text = content
	result.add_theme_font_override("font",UIFont.font_for_role(UIFont.ROLE_BUTTON))
	result.add_theme_font_size_override("font_size",UISettings.scaled_font_size(26))
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style := Obsidian.new(); style.texture = load("res://assets/ui/uiux/obsidian_button.png"); style.button_shape = true
		style.tint = Color(.45,.45,.5) if state=="disabled" else Color(1.25,1.16,.85) if state in ["hover","focus"] else Color.WHITE
		result.add_theme_stylebox_override(state,style)
	result.name = id; result.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	result.set_meta("uiux_external_button",true)
	if id.begins_with("Difficulty"):
		result.set_meta("reading_whole_words",true);result.set_meta("authored_caption",content)
	parent.add_child(result); result.position = rect.position; result.custom_minimum_size = rect.size; result.size = rect.size
	result.pressed.connect(callback)
	return result

func open_difficulty() -> void:
	selected_difficulty = "normal"
	difficulty_open = true
	root._set_screen("title", false)
	var title: Node = root.ui_layer.find_child("TitleWorkspace", true, false)
	if title != null:
		for child in title.find_children("*", "BaseButton", true, false):
			child.disabled = true
	var overlay := Control.new()
	overlay.name = "DifficultySelection"
	overlay.size = Vector2(1920,1080)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.ui_layer.add_child(overlay)
	var panel := Control.new()
	panel.name = "DifficultyPanel"; panel.position = Vector2(240,20); panel.size = Vector2(1440,1040)
	overlay.add_child(panel)
	var art := TextureRect.new()
	art.texture = load("res://assets/ui/v131/difficulty_panel.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.size = panel.size; art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(art)
	var heading := label(panel, difficulty_text("title"),Rect2(120,90,1200,100),44,"DifficultyHeading")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in GameState.Difficulty.IDS.size():
		var id: String = GameState.Difficulty.IDS[i]
		var card := Panel.new()
		card.name="DifficultyCard_"+id;card.position=Vector2(112+i*416,254);card.size=Vector2(384,520)
		card.mouse_filter=Control.MOUSE_FILTER_STOP;card.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		card.gui_input.connect(difficulty_card_input.bind(id,card))
		card.mouse_entered.connect(difficulty_card_hover.bind(id,true))
		card.mouse_exited.connect(difficulty_card_hover.bind(id,false))
		panel.add_child(card)
		var choice := button(card,difficulty_text(id),Rect2(24,32,336,88),select_difficulty.bind(id),"Difficulty_"+id)
		choice.toggle_mode = true
		choice.add_theme_color_override("font_pressed_color",Color("#ffe09a"))
		choice.add_theme_color_override("font_hover_pressed_color",Color("#ffe09a"))
		choice.set_pressed_no_signal(id == selected_difficulty)
		var description := label(card,difficulty_text(id+"_desc"),Rect2(24,140,336,68),26,"DifficultyDescription_"+id)
		description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var hint := label(panel,difficulty_text("locked"),Rect2(120,820,1200,72),26,"DifficultyLockedHint")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button(panel,difficulty_text("cancel"),Rect2(190,948,420,64),cancel_difficulty,"DifficultyCancelButton")
	button(panel,difficulty_text("start"),Rect2(830,948,420,64),confirm_difficulty,"DifficultyStartButton")
	preload("res://scripts/ui/DifficultyFeaturesUI.gd").comparison(root,panel)
	preload("res://scripts/ui/kit/UIKit.gd").design_screen(overlay,"DifficultyStartButton","ornate")
	heading.set_meta("design_font_role","title")
	for difficulty in GameState.Difficulty.IDS:
		preload("res://scripts/ui/kit/UIKit.gd").design_text(panel.find_child("Difficulty_"+difficulty,true,false),"key")
	select_difficulty(selected_difficulty)
	panel.find_child("Difficulty_normal",true,false).grab_focus()

func difficulty_text(key: String) -> String:
	return GameState.Difficulty.text(key,LanguageSettings.locale)

func select_difficulty(id: String) -> void:
	selected_difficulty = id
	for candidate in GameState.Difficulty.IDS:
		var choice := root.ui_layer.find_child("Difficulty_"+candidate,true,false) as Button
		if choice != null: choice.set_pressed_no_signal(candidate == id)
		var card: Control=root.ui_layer.find_child("DifficultyCard_"+candidate,true,false)
		if card!=null: style_difficulty_card(card,candidate)

func difficulty_card_input(event: InputEvent, id: String, card: Control) -> void:
	if (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		select_difficulty(id)
		var choice: Control=card.get_node("Difficulty_"+id)
		choice.grab_focus()
		card.accept_event()

func difficulty_card_hover(id: String, hovered: bool) -> void:
	var card: Control=root.ui_layer.find_child("DifficultyCard_"+id,true,false)
	if card==null:return
	card.set_meta("difficulty_hovered",hovered)
	style_difficulty_card(card,id)

func style_difficulty_card(card: Control, id: String) -> void:
	var selected: bool=id==selected_difficulty
	var hovered: bool=card.get_meta("difficulty_hovered",false)
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("25172ce8") if selected else Color("211a2be8") if hovered else Color("110f1ad9")
	style.border_color=Color("e8bd76") if selected or hovered else Color("67546e")
	style.set_border_width_all(3 if selected else 2 if hovered else 1);style.set_corner_radius_all(16)
	card.add_theme_stylebox_override("panel",style)
	card.pivot_offset=card.size/2;card.scale=Vector2.ONE*(1.025 if selected else 1.0)

func cancel_difficulty() -> void:
	difficulty_open = false
	root._set_screen("title",false)

func confirm_difficulty() -> void:
	difficulty_open = false
	root._onboarding_start_new_game(selected_difficulty)
