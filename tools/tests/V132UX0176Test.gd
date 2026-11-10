extends "res://tools/tests/V130RBattleButtonHotfixTest.gd"
## Real viewport input, localized geometry, DAY2 gate and copied saves.
var evidence := "user://0176/"
var layout_measurements := []
var captures := 0
class InsetTouch:
	extends "res://scripts/core/MobileTouchUI.gd"
	func content_safe_rect() -> Rect2:
		return get_viewport().get_visible_rect().grow_individual(-105,0,-24,0)

func write_json(id: String, value) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(evidence))
	var file := FileAccess.open(evidence+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(value,"\t"))

func capture(id: String) -> void:
	if id not in ["construction","drag","deployment","before_battle"] or DisplayServer.get_name()=="headless": return
	await frames(3); await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var factor := minf(1,960.0/maxi(image.get_width(),image.get_height()))
	image.resize(roundi(image.get_width()*factor),roundi(image.get_height()*factor),Image.INTERPOLATE_LANCZOS)
	expect(image.save_png(evidence+id+".png")==OK,"capture "+id); captures += 1

func center(control: Control) -> Vector2:
	return (control.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,control.size)).get_center()

func pointer(point: Vector2, action: String) -> void:
	if UISettings.is_mobile_input():
		if action=="move":
			var event := InputEventScreenDrag.new(); event.index = 0; event.position = point
			get_viewport().push_input(event,true)
		else:
			var event := InputEventScreenTouch.new(); event.index = 0; event.position = point; event.pressed = action=="down"
			get_viewport().push_input(event,true)
	elif action=="move":
		var event := InputEventMouseMotion.new(); event.position = point; event.global_position = point; event.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(event,true)
	else:
		var event := InputEventMouseButton.new(); event.position = point; event.global_position = point; event.button_index = MOUSE_BUTTON_LEFT; event.pressed = action=="down"
		get_viewport().push_input(event,true)
	await frames(3)

func click(control: Control) -> void:
	var point := center(control)
	await pointer(point,"down"); await pointer(point,"up")

func valid_point(kind: String) -> Vector2:
	var v := view()
	var best := Vector2(-1,-1); var distance := INF
	for y in v.Placement.dimensions(v.placement).y:
		for x in v.Placement.dimensions(v.placement).x:
			var cell := Vector2i(x,y)
			if not v.Placement.preview(v.placement,kind,cell).get("ok",false): continue
			var p: Vector2 = v.screen_cell(Vector2(cell)+Vector2(.5,.5))
			var blocked := false
			for r in v.ui_rects.values():
				if r.grow(12).has_point(p): blocked = true
			if not Rect2(Vector2(0,130),Vector2(v.size.x,v.ui_rects.build.position.y-150)).has_point(p): blocked = true
			var d: float = p.distance_to(v.size*Vector2(.48,.45))
			if not blocked and d<distance: best = v.get_global_transform_with_canvas()*p; distance = d
	return best

func measure_layout(language: String) -> void:
	var v := view(); var overflow := []
	for control in v.chrome.find_children("*","Control",true,false):
		if control is Label and control.has_meta("ux0176_slot"):
			var needed: float = control.get_theme_font("font").get_height(control.get_theme_font_size("font_size"))*control.get_line_count()
			if needed>control.size.y+2: overflow.append(str(control.get_path())+":height")
			if control.autowrap_mode==TextServer.AUTOWRAP_OFF and control.get_theme_font("font").get_string_size(control.text,HORIZONTAL_ALIGNMENT_LEFT,-1,control.get_theme_font_size("font_size")).x>control.size.x+1: overflow.append(str(control.get_path())+":width")
		elif control is Button and control.is_visible_in_tree():
			if control.get_theme_font("font").get_string_size(control.text,HORIZONTAL_ALIGNMENT_LEFT,-1,control.get_theme_font_size("font_size")).x>control.size.x-8: overflow.append(str(control.get_path())+":button")
	var tray_rect: Rect2 = v.ui_rects.build
	expect(not tray_rect.intersects(v.ui_rects.tabs),language+": tray excludes CTA")
	expect(not v.ui_rects.minimap.intersects(v.ui_rects.tools),language+": minimap excludes settings")
	expect(v.local_ui("tabs").position.y>650,language+": stages in thumb region")
	expect(overflow.is_empty(),language+": text overflow zero "+str(overflow))
	layout_measurements.append({"locale":language,"mobile":UISettings.is_mobile_input(),"screen":str(v.size),"overflow":overflow,"tray":str(tray_rect),"action":str(v.ui_rects.tabs)})

func construction_inputs() -> void:
	var v := view()
	if game.start_flow.guide_step==1: game.start_flow.advance_guide()
	game.start_flow.set_process(false)
	await capture("construction")
	for index in 2:
		var kind := "barracks" if index==0 else "watchtower"
		var point := valid_point(kind)
		if point.x<0: kind = "spikes"; point = valid_point(kind)
		expect(point.x>=0,"visible legal site for "+kind)
		if point.x<0: continue
		var before: int = v.placement.buildings.size()+v.placement.traps.size()
		var card: Control = v.palette_buttons[kind]
		if index==0:
			await click(card)
			expect(v.build_kind==kind and card.get_node("SelectedFrame").visible,"full card tap selects with gold frame")
			await pointer(point,"down"); await pointer(point,"up")
		else:
			await pointer(center(card),"down")
			await pointer(point,"move")
			expect(v.build_drag_ghost.visible,"drag ghost visible above pointer")
			expect(center(v.build_drag_ghost).y<point.y-90*v.ui_unit,"ghost clears pointer")
			await capture("drag")
			await pointer(point,"up")
		expect(v.placement.buildings.size()+v.placement.traps.size()==before+1,"placement commits exactly once "+kind)
		await frames(8)
	v.cancel_build()
	await click(v.phase_button)
	expect(v.monster_ui.mode=="place","primary CTA opens deployment")
	await click(v.phase_steps[0]); expect(v.monster_ui.mode=="build","completed stage returns to build")
	await click(v.phase_button)
	game.start_flow.guide_step = 4; game.start_flow.intro_complete = true; game.start_flow.fresh = false
	var id: String = v.monster_ui.unlocked()[0]
	var target := {}; var point := Vector2.ZERO
	for building in v.placement.defense_points:
		if not v.placement.defense_points[building].is_empty():
			target = {"building":building,"slot":0}; break
	expect(not target.is_empty(),"defense slot exists")
	if not target.is_empty():
		point = v.get_global_transform_with_canvas()*v.screen_cell(Vector2(v.monster_ui.Model.cell(v.placement,target))+Vector2(.5,.5))
		await click(v.monster_ui.cards[id]); expect(v.monster_ui.tap_selected==id,"monster tap selects")
		await pointer(point,"down"); await pointer(point,"up")
		expect(v.monster_ui.assignments.has(id),"monster tap floor assigns")
	v.monster_ui.auto_place(); await frames(5)
	await capture("deployment")
	await capture("before_battle")

func gesture_checks() -> void:
	var v := view(); var tray: ScrollContainer = v.monster_ui.tray
	var origin := center(tray)
	await pointer(origin,"down"); await pointer(origin-Vector2(230,0),"move"); await pointer(origin-Vector2(230,0),"up")
	await get_tree().create_timer(.6).timeout
	expect(tray.scroll_horizontal>0,"horizontal swipe scrolls the roster")
	expect(v.monster_ui.drag_id=="","swipe never places a card")
	tray.velocity = 0; tray.settling = false; tray.scroll_horizontal = 0; await frames(3)
	var card: Control = v.monster_ui.cards[v.monster_ui.unlocked()[0]]
	await click(card)
	var escape := InputEventKey.new(); escape.keycode = KEY_ESCAPE; escape.pressed = true
	get_viewport().push_input(escape,true); await frames(3)
	expect(v.monster_ui.drag_id=="" and v.monster_ui.tap_selected=="","ESC/back cancels selection")
	if not UISettings.is_mobile_input(): return
	var touch: Node = game.get_node("MobileTouchUI")
	var old_zoom: float = v.camera_scale
	for id in 2:
		var event := InputEventScreenTouch.new(); event.index = id; event.pressed = true; event.position = Vector2(700+id*300,380)
		get_viewport().push_input(event,true); await frames(2)
	var pinch := InputEventScreenDrag.new(); pinch.index = 1; pinch.position = Vector2(1150,410)
	get_viewport().push_input(pinch,true); await frames(3)
	for id in [1,0]:
		var event := InputEventScreenTouch.new(); event.index = id; event.pressed = false; event.position = Vector2(700+id*450,410)
		get_viewport().push_input(event,true); await frames(2)
	expect(v.camera_scale>old_zoom,"0171 two-finger pinch retained")
	expect(v.monster_ui.drag_id=="" and v.build_kind=="","pinch cannot place a card")
	await pointer(center(card),"down"); await get_tree().create_timer(.5).timeout
	expect(touch.held and is_instance_valid(touch.tooltip),"0171 long press description retained")
	await pointer(center(card),"up")
	expect(v.monster_ui.drag_id=="","long press never selects or deploys")
	v.show_default()
	# Exercise the same 0171 safe-area transform with a camera-cutout fixture.
	touch.free(); touch = InsetTouch.new(); game.add_child(touch); touch.setup(game); await frames(6); touch.apply_safe_area()
	for control in [v.phase_panel,v.monster_ui.roster_panel,v.chrome.find_child("Minimap",true,false)]:
		expect(touch.safe_rect.grow(1).encloses(touch.control_rect(control)),"0171 safe bounds "+str(control.name))

func dialogue_touch_checks() -> void:
	if not UISettings.is_mobile_input(): return
	game.onboarding_dialogue_queue = [{"speaker":"CHR_GOLDIN","text":"보상 정산 완료. 다음 방어를 준비하겠습니다.","v130r_text":true},{"speaker":"CHR_GOLDIN","text":"두 번째 대사입니다.","v130r_text":true},{"speaker":"CHR_GOLDIN","text":"마지막 대사입니다.","v130r_text":true}]
	for line in game.onboarding_dialogue_queue: line["trigger"] = "opening_start"
	game.onboarding_dialogue_index = 0; game._set_screen("dialogue",false); await frames(12)
	var presenter = game.story_presenter
	var body: RichTextLabel = presenter.page_body
	var point := center(body)
	presenter.page_body.visible_characters = 3
	await pointer(point,"down"); await pointer(point,"up"); await frames(5)
	expect(body.visible_characters==-1 and game.onboarding_dialogue_index==0,"0172h tap reveals typing only")
	await pointer(point,"down"); await pointer(point,"up"); await frames(5)
	expect(game.onboarding_dialogue_index==1,"0172h background tap advances once")
	await pointer(point,"down"); await get_tree().create_timer(.65).timeout; await pointer(point,"up")
	expect(game.onboarding_dialogue_index==1,"0172h hold does not advance dialogue")
	await pointer(point,"down"); await pointer(point+Vector2(180,0),"move"); await pointer(point+Vector2(180,0),"up")
	expect(game.onboarding_dialogue_index==1,"0172h drag does not advance dialogue")
	presenter.legacy_auto_enabled = false
	var auto: Control = game.ui_layer.find_child("LegacyStoryAutoButton",true,false)
	var touch: Node = game.get_node("MobileTouchUI")
	var picked: Control = touch.pick(center(auto))
	print("0176_AUTO_BEFORE ",JSON.stringify({"button":str(center(auto)),"pick":str(picked.get_path()) if picked!=null else "none","index":game.onboarding_dialogue_index,"visible":auto.is_visible_in_tree(),"safe":str(touch.safe_rect)}))
	await click(auto)
	print("0176_AUTO_AFTER ",JSON.stringify({"enabled":presenter.legacy_auto_enabled,"index":game.onboarding_dialogue_index,"screen":game.current_screen,"held":touch.held,"background":touch.dialogue_background}))
	expect(presenter.legacy_auto_enabled and game.onboarding_dialogue_index==1,"0172h auto button remains separate")
	presenter.legacy_auto_enabled = false
	game.onboarding_dialogue_queue.clear()

func run() -> void:
	if OS.get_name()!="Android" and not OS.get_user_data_dir().replace("\\","/").contains("v132_ux"):
		get_tree().quit(2); return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(evidence))
	Engine.max_fps = 60; run_seed = 13171; seed(run_seed); started = Time.get_ticks_msec()
	await create_game()
	if UISettings.is_mobile_input():
		get_window().size = Vector2i(2340,1080); await frames(8)
	if OS.get_cmdline_user_args().has("--dialogue-only"):
		await dialogue_touch_checks(); print("0176_DIALOGUE_ONLY ",JSON.stringify(failures)); game._shutdown_audio_for_exit(); get_tree().quit(0 if failures.is_empty() else 1); return
	game._set_campaign_save_path_for_tests("user://0176/v1.json","user://0176/v2.json","user://0176/v3.json","user://0176/v4.json","user://0176/v5.json","user://0176/v6.json")
	game.continuity.acknowledge_update()
	await new_game()
	expect(view()!=null and GameState.day==1,"actual title new game reaches DAY1")
	if view()!=null:
		await construction_inputs()
		await gesture_checks()
		for language in ["ko","en","zh_CN"]:
			LanguageSettings.set_locale(language,false); game._set_screen("management",false); await frames(10)
			measure_layout(language)
			view().monster_ui.set_mode("place"); await frames(5); measure_layout(language+"_deploy")
		LanguageSettings.set_locale("ko",false); game._set_screen("management",false); await frames(8)
		view().monster_ui.set_mode("place")
		var day1 := await battle_day(); rows.append(day1)
		expect(not day1.has("error"),"DAY1 actual combat settles")
		if game.current_screen=="result":
			if game._result_growth_choice_required():
				for growth in game.last_growth_summary:
					if game._choose_result_growth(str(growth.get("monster_id",""))): break
				game._review_growth_from_result(); await frames(3)
			game._continue_from_result(); await drain(); await frames(8); await auxiliary()
		if view()!=null and GameState.day==2:
			await required_specialization()
			view().monster_ui.set_mode("place")
			var day2 := await battle_day(); rows.append(day2)
			expect(not day2.has("error"),"DAY2 actual combat settles")
			if game.current_screen=="result": game._edit_placement_from_result(); await drain(); await frames(6)
			if view()!=null:
				game._schedule_campaign_autosave("management"); expect(game._flush_campaign_autosave(),"DAY2 saved to sandbox")
		else: expect(false,"DAY1 progresses to DAY2 specialization")
	await dialogue_touch_checks()
	write_json("result",{"checks":checks,"failures":failures,"layouts":layout_measurements,"days":rows,"captures":captures,"seconds":(Time.get_ticks_msec()-started)/1000.0})
	print("0176_RESULT ",JSON.stringify({"checks":checks,"failures":failures,"seconds":(Time.get_ticks_msec()-started)/1000.0}))
	game._shutdown_audio_for_exit(); game.campaign_autosave_pending = false; game.queue_free(); await frames(5)
	get_tree().quit(0 if failures.is_empty() else 1)
