extends Node
## Runs against isolated profiles on Windows and in a dedicated emulator-only APK.
const Game = preload("res://scenes/game/GameRoot.tscn")
class InsetTouch:
	extends "res://scripts/core/MobileTouchUI.gd"
	func content_safe_rect() -> Rect2: return Rect2(105,0,1815,1080)
var game: Node
var touch: Node
var checks := 0
var failures: Array[String] = []
var measurements := []
var mobile := false
var out := "user://0171/"

func _ready() -> void: run.call_deferred()
func frames(n: int = 5) -> void:
	for i in n: await get_tree().process_frame
func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message); print("0171 FAIL ",message)
func view() -> Node: return game.ui_layer.get_node_or_null("ApprovedMapManagement")
func point(c: Control) -> Vector2: return (c.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,c.size)).get_center()
func finger(id: int, position: Vector2, down: bool, canceled: bool = false) -> void:
	var event := InputEventScreenTouch.new(); event.index = id; event.position = position; event.pressed = down; event.canceled = canceled
	get_viewport().push_input(event,true); await frames(2)
func drag(id: int, position: Vector2) -> void:
	var event := InputEventScreenDrag.new(); event.index = id; event.position = position
	get_viewport().push_input(event,true); await frames(2)
func tap(c: Control) -> void:
	var p := point(c)
	if mobile: await finger(0,p,true); await finger(0,p,false)
	else:
		for down in [true,false]:
			var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down
			get_viewport().push_input(e,true); await frames(2)
	await frames()
func mouse_event(p: Vector2, kind: String) -> void:
	if kind=="move":
		var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; e.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(e,true)
	else:
		var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = kind=="down"
		get_viewport().push_input(e,true)
	await frames(2)
func visible_tooltip(node: Node) -> bool:
	if node is PopupPanel and node.visible: return true
	for child in node.get_children(true):
		if visible_tooltip(child): return true
	return false
func capture(id: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var factor := minf(1,960.0/maxi(image.get_width(),image.get_height()))
	image.resize(roundi(image.get_width()*factor),roundi(image.get_height()*factor),Image.INTERPOLATE_LANCZOS)
	expect(image.save_png(out+id+".png")==OK,"capture "+id)

func measure(id: String) -> void:
	var rows := []; var small := 0; var overflow := []
	for c in game.ui_layer.find_children("*","Control",true,false):
		if not c.is_visible_in_tree(): continue
		if mobile and touch.eligible(c):
			var r: Rect2 = touch.hit_rect(c)
			if not r.has_area(): continue
			if r.size.x+0.1<touch.minimum_target() or r.size.y+0.1<touch.minimum_target(): small += 1
			rows.append({"path":str(game.get_path_to(c)),"rect":[r.position.x,r.position.y,r.size.x,r.size.y]})
		if c is Label and not c.text.is_empty():
			var rect: Rect2 = c.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,c.size)
			if not get_viewport().get_visible_rect().intersects(rect): continue
			var h: float = c.get_theme_font("font").get_height(c.get_theme_font_size("font_size"))*c.get_line_count()
			if h>c.size.y+3: overflow.append(str(game.get_path_to(c)))
	measurements.append({"screen":id,"small_targets":small,"label_vertical_overflow":overflow,"targets":rows})
	expect(small==0,id+" minimum touch bounds")
	expect(overflow.is_empty(),id+" text at 1.35 scale has no vertical overflow")

func enter_day1() -> void:
	game._onboarding_reset_game()
	GameState.player_name = "Touch Tester"
	game.start_flow.fresh = true; game.start_flow.intro_complete = true; game.start_flow.command_seen = true
	game.start_flow.guide_step = 99
	game.onboarding_enabled = false; game.story_feature_enabled = false
	game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
	game.tutorial_manager.active = false; game.tutorial_gate_enabled = false
	game._set_screen("management",false); await frames(12)
	game.start_flow.set_process(false)

func run() -> void:
	mobile = UISettings.is_mobile_input()
	if OS.get_name()!="Android" and not ProjectSettings.globalize_path("user://").contains("android_0171"):
		print("0171 requires an isolated profile"); get_tree().quit(2); return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	Engine.max_fps = 30
	game = Game.instantiate(); add_child(game); await frames(15)
	game._set_campaign_save_path_for_tests("user://0171/v1.json","user://0171/v2.json","user://0171/v3.json","user://0171/v4.json","user://0171/v5.json","user://0171/v6.json")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-size="):
			var dimensions := arg.trim_prefix("--test-size=").split("x")
			get_window().size = Vector2i(int(dimensions[0]),int(dimensions[1])); await frames(8)
	game.continuity.acknowledge_update()
	touch = game.get_node_or_null("MobileTouchUI")
	if mobile and OS.get_cmdline_user_args().has("--safe-fixture"):
		touch.free(); touch = InsetTouch.new(); game.add_child(touch); touch.setup(game); await frames(5)
	expect((touch!=null)==mobile,"mobile input exists only in mobile mode")
	expect(game.ui_layer.get_node_or_null("TouchPortraitOrientationNotice")==null,"all landscape ratios remain interactive")
	await capture("01_title")
	if mobile:
		var test_button := Button.new(); test_button.name = "HoldFixture"; test_button.text = "?"; test_button.position = Vector2(900,450); test_button.size = Vector2(40,40)
		test_button.tooltip_text = "길게 누르기 설명 / Hold description / 长按说明"
		var taps := [0]; test_button.pressed.connect(func(): taps[0]+=1)
		game.ui_layer.add_child(test_button); await frames(5); touch.apply_safe_area()
		var p := point(test_button)
		await finger(0,p,true); await get_tree().create_timer(.5).timeout
		print("0171 HOLD_STATE ",JSON.stringify({"primary":touch.primary,"age":touch.age,"target":str(touch.target.get_path()) if is_instance_valid(touch.target) else "none","held":touch.held,"point":str(p),"safe":str(touch.safe_rect),"pick":str(touch.pick(p).get_path()) if touch.pick(p)!=null else "none"}))
		expect(touch.held and is_instance_valid(touch.tooltip),"0.45 second hold opens description")
		await finger(0,p,false)
		expect(taps[0]==0 and not is_instance_valid(touch.tooltip),"release closes hold without activation")
		var expanded_offset: float = (touch.control_rect(test_button).size.x+touch.minimum_target())/4
		await finger(0,p+Vector2(expanded_offset,0),true); await finger(0,p+Vector2(expanded_offset,0),false)
		Input.flush_buffered_events(); await frames(5)
		print("0171 TAP_STATE ",JSON.stringify({"taps":taps[0],"hover":str(get_viewport().gui_get_hovered_control().get_path()) if get_viewport().gui_get_hovered_control()!=null else "none","viewport":str(get_viewport().get_visible_rect()),"screen_transform":str(get_viewport().get_screen_transform()),"stretch":str(get_viewport().get_stretch_transform())}))
		expect(taps[0]==1,"expanded invisible target activates once")
		test_button.free()
		if OS.get_cmdline_user_args().has("--fixture-only"): get_tree().quit(0 if taps[0]==1 else 1); return
	await enter_day1()
	for locale in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(locale,false); game._set_screen("management",false); await frames(12)
		measure("management_"+locale)
	LanguageSettings.set_locale("ko",false); game._set_screen("management",false); await frames(12)
	var v := view()
	expect(v!=null and int(v.placement.day)==1,"latest DAY1 free-placement map")
	if mobile:
		await tap(v.chrome.find_child("frame_selected",true,false))
		expect(v.build_kind=="","touch map view icon and its audio callback complete")
	await capture("03_day1")
	if v!=null:
		var old_center: Vector2 = v.camera_center; var old_zoom: float = v.camera_scale
		if mobile:
			await finger(0,Vector2(800,420),true); await finger(1,Vector2(1100,420),true)
			await drag(0,Vector2(700,450)); await drag(1,Vector2(1230,480))
			await finger(1,Vector2(1230,480),false); await drag(0,Vector2(710,460)); await finger(0,Vector2(710,460),false)
			expect(v.camera_scale>old_zoom and v.camera_center!=old_center,"map two-finger pinch and pan")
			expect(v.build_kind=="" and not v.pointer_down,"remaining finger never places a building")
			var enlarged: float = v.camera_scale
			await finger(0,Vector2(750,430),true); await finger(1,Vector2(1200,430),true); await drag(1,Vector2(1000,430))
			await finger(1,Vector2(1000,430),false); await finger(0,Vector2(750,430),false)
			expect(v.camera_scale<enlarged,"map inward pinch zooms out")
		else:
			var wheel := InputEventMouseButton.new(); wheel.position = Vector2(800,420); wheel.button_index = MOUSE_BUTTON_WHEEL_UP; wheel.pressed = true
			get_viewport().push_input(wheel,true); await frames()
			wheel.pressed = false; get_viewport().push_input(wheel,true); await frames()
			expect(v.camera_scale>old_zoom,"PC mouse wheel zoom unchanged")
			var popup: Object = v.palette_buttons.barracks._make_custom_tooltip("PC hover description")
			expect(popup is RichTextLabel and popup.text=="PC hover description","PC custom hover tooltip unchanged")
			popup.free()
			var hover := InputEventMouseMotion.new(); hover.position = point(v.palette_buttons.barracks); hover.global_position = hover.position
			Input.parse_input_event(hover.xformed_by(get_viewport().get_screen_transform()))
			await get_tree().create_timer(.8).timeout
			expect(get_viewport().gui_get_hovered_control()==v.palette_buttons.barracks,"PC native hover targets the existing construction card")
			expect(visible_tooltip(get_tree().root),"PC native hover still opens a tooltip popup")
		if mobile:
			await tap(v.palette_buttons.spikes)
			expect(v.build_kind=="spikes","touch selects a construction card")
			var free := Vector2i(-1,-1)
			for road in v.placement.road_cells:
				var screen: Vector2 = v.screen_cell(Vector2(road)+Vector2(.5,.5))
				if not Rect2(160,230,1300,470).has_point(screen): continue
				var covered := false
				for rect in v.ui_rects.values():
					if rect.has_point(screen): covered = true
				var physical: Vector2 = v.get_global_transform_with_canvas()*screen
				if not covered and touch.pick(physical)==null and v.Placement.preview(v.placement,"spikes",road).get("ok",false): free = road; break
			expect(free!=Vector2i(-1,-1),"fixture has a legal trap location")
			if free!=Vector2i(-1,-1):
				var p: Vector2 = v.get_global_transform_with_canvas()*v.screen_cell(Vector2(free)+Vector2(.5,.5))
				print("0171_PREVIEW_POINT ",str(free)," screen=",str(p)," pick=",str(touch.pick(p).get_path()) if touch.pick(p)!=null else "none")
				await finger(0,p,true); await finger(0,p,false)
				print("0171_PREVIEW_STATE ",v.build_kind," ",str(v.hover_cell)," ",str(v.preview.get("errors",[])))
				var before_count: int = v.placement.traps.size()
				expect(v.preview.get("ok",false),"touch map updates placement preview")
				await tap(v.mobile_confirm)
				expect(v.placement.traps.size()==before_count+1,"screen confirm commits one trap")
			v.begin_build("barracks")
			await frames(4)
			var facing: String = v.mobile_facing
			v.hover_cell = Vector2i(0,0); await tap(v.mobile_rotate)
			expect(v.mobile_facing!=facing,"screen rotate changes preview entrance direction")
			await tap(v.mobile_cancel)
			expect(v.build_kind=="","screen cancel discards construction")
			v.begin_build("barracks"); await frames()
			var back := InputEventKey.new(); back.keycode = KEY_ESCAPE; back.pressed = true
			get_viewport().push_input(back,true); await frames()
			expect(v.build_kind=="" and not game.pause_menu_open,"Android back path cancels placement before opening a menu")
		v.show_default(); v.monster_ui.set_mode("place"); await frames(5)
		if mobile:
			var scroll: ScrollContainer = v.monster_ui.roster_panel.find_child("MobileRosterScroll",true,false)
			await finger(0,Vector2(900,950),true); await drag(0,Vector2(500,950)); await finger(0,Vector2(500,950),false)
			expect(scroll.scroll_horizontal>0 and v.monster_ui.drag_id=="","roster horizontal swipe scrolls without placing a card")
			scroll.scroll_horizontal = 0; await frames()
		var id: String = v.monster_ui.unlocked()[0]
		var c: Control = v.monster_ui.cards[id]
		var dest := {}
		for b in v.placement.buildings:
			if v.placement.defense_points[b.id].size()>0: dest = {"building":b.id,"slot":0}; break
		var cell: Vector2i = v.monster_ui.Model.cell(v.placement,dest)
		var drop: Vector2 = v.get_global_transform_with_canvas()*v.screen_cell(Vector2(cell)+Vector2(.5,.5))
		if mobile:
			print("0171 CARD_STATE ",str(point(c))," pick=",str(touch.pick(point(c)).get_path()) if touch.pick(point(c))!=null else "none"," drop=",str(drop))
			await finger(0,point(c),true); await drag(0,point(c)+Vector2(0,-100)); await drag(0,drop); await finger(0,drop,false)
		else:
			await mouse_event(point(c),"down"); await mouse_event(point(c)+Vector2(0,-100),"move"); await mouse_event(drop,"move"); await mouse_event(drop,"up")
		expect(v.monster_ui.assignments.has(id),"card to map placement")
		await capture("04_placement")
		game._schedule_campaign_autosave("management")
		await frames(5)
		expect(FileAccess.file_exists(game.campaign_save_v6_path),"DAY1 safe checkpoint saved in isolated storage")
		var saved_assignments: Dictionary = v.monster_ui.assignments.duplicate(true)
		game._set_screen("title",false); await frames(5)
		game._continue_campaign_save(); await frames(15)
		v = view()
		expect(v!=null and v.monster_ui.assignments==saved_assignments,"saved DAY1 deployment restores from title")
		if v==null:
			await enter_day1(); v = view()
		v.monster_ui.auto_place(); v.start_battle(); await frames(20)
		expect(v.battle!=null,"DAY1 battle starts")
		if v.battle!=null:
			v.battle.set_pause_state(true)
			var zoom: float = v.camera_scale
			if mobile:
				await finger(0,Vector2(700,450),true); await finger(1,Vector2(1100,450),true); await drag(1,Vector2(1250,450))
				await finger(1,Vector2(1250,450),false); await finger(0,Vector2(700,450),false)
				expect(v.camera_scale>zoom,"battle pinch zoom")
				var command: Control = v.battle_ui.command_buttons.rally
				await finger(0,point(command),true); await get_tree().create_timer(.5).timeout
				expect(touch.held and is_instance_valid(touch.tooltip),"actual combat command long press description")
				await capture("02_hold")
				await finger(0,point(command),false)
				expect(v.battle_ui.pending_command=="","combat description never activates a command")
				v.battle_ui.choose_command("rally"); await frames()
				await tap(v.mobile_cancel)
				expect(v.battle_ui.pending_command=="","touch command cancel")
				if not game.monster_units.is_empty():
					var unit: Node = game.monster_units[0]
					v.battle_ui.select_unit(unit); await frames()
					await tap(v.battle_ui.direct_button)
					expect(v.battle.direct_unit==unit,"touch enables direct control without a keyboard")
					await tap(v.battle_ui.direct_button)
					expect(v.battle.direct_unit==null,"touch returns a unit to automatic defense")
			await capture("05_combat")
			measure("combat")
			game._open_pause_menu(); await frames(5)
			game._close_pause_menu(); await frames(5)
			expect(game.current_screen=="combat","pause and return retain live battle")
	await capture("06_return")
	var result := {"checks":checks,"failures":failures,"measurements":measurements,"mobile":mobile,"platform":OS.get_name(),"window":str(get_window().size),"safe_area":str(DisplayServer.get_display_safe_area()),"user_path":ProjectSettings.globalize_path(out)}
	var file := FileAccess.open(out+"result.json",FileAccess.WRITE); file.store_string(JSON.stringify(result,"\t")); file.close()
	print("ANDROID_0171_RESULT ",JSON.stringify({"checks":checks,"failures":failures,"mobile":mobile}))
	game.queue_free(); await frames(3)
	get_tree().quit(0 if failures.is_empty() else 1)
