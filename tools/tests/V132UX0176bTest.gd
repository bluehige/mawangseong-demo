extends "res://tools/tests/V132UX0176Test.gd"
## Identical input scenario on the Windows executable and Android OS.
var command_results := []
var captured_ids := {}

func measure_layout(language: String) -> void:
	await super.measure_layout(language)
	var v := view()
	for button in v.phase_steps+[v.phase_button]:
		var font: Font = button.get_theme_font("font")
		var px: int = button.get_theme_font_size("font_size")
		expect(font.get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<=button.size.x-8,language+": phase button fits "+button.text)
	var cave: Sprite2D = v.world.get_node("DynamicCaveBackground")
	var background := Rect2(cave.position,cave.texture.get_size()*cave.scale)
	var viewport_world := Rect2(-v.world.position/v.camera_scale,v.size/v.camera_scale)
	expect(background.encloses(viewport_world),language+": cave covers all viewport edges")

func capture(id: String) -> void:
	if id not in ["construction","deployment","command_bar","targeting","activated"] or DisplayServer.get_name()=="headless": return
	if OS.get_name()=="Android" and id in ["command_bar","targeting"]: return
	await frames(3); await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var factor := minf(1,960.0/maxi(image.get_width(),image.get_height()))
	image.resize(roundi(image.get_width()*factor),roundi(image.get_height()*factor),Image.INTERPOLATE_LANCZOS)
	expect(image.save_png(evidence+id+".png")==OK,"capture "+id)
	if not captured_ids.has(id): captured_ids[id] = true; captures += 1
	if OS.get_name()=="Android":
		write_json("capture_ready",{"id":id})
		for i in 300:
			if FileAccess.file_exists(evidence+"capture_done_"+id): break
			await get_tree().create_timer(.05).timeout
		expect(FileAccess.file_exists(evidence+"capture_done_"+id),"physical Android OS capture "+id)

func command_overflow() -> Array:
	var v := view(); var overflow := []
	for control in v.chrome.find_children("*","Label",true,false):
		if not control.is_visible_in_tree() or not control.has_meta("ux0176_slot"): continue
		var px: int = control.get_theme_font_size("font_size")
		var font: Font = control.get_theme_font("font")
		var slot: Vector2 = control.get_meta("ux0176_slot")
		if font.get_string_size(control.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>slot.x+1: overflow.append(str(control.get_path())+":width")
		if font.get_height(px)*control.get_line_count()>slot.y+2: overflow.append(str(control.get_path())+":height")
	return overflow

func measure_commands(language: String) -> void:
	var v := view(); var ui = v.battle_ui; var overflow := command_overflow()
	for id in ["rally","focus_attack"]:
		ui.choose_command(id); await frames(3)
		overflow.append_array(command_overflow())
		var cancel: Button = ui.target_banner.get_node("CancelTarget")
		var font: Font = cancel.get_theme_font("font")
		expect(font.get_string_size(cancel.text,HORIZONTAL_ALIGNMENT_LEFT,-1,cancel.get_theme_font_size("font_size")).x<cancel.size.x-8,language+": cancel text fits")
		ui.cancel_command()
	for id in ui.TACTICS:
		ui.show_command_notice(id); await frames(2)
		overflow.append_array(command_overflow())
	expect(overflow.is_empty(),language+": command text overflow zero "+str(overflow))
	expect(ui.command_buttons.size()==4 and not ui.command_buttons.has("lure_retreat"),language+": exactly four visible commands")
	for id in ui.TACTICS:
		var button: Control = ui.command_buttons[id]
		expect(button.size.is_equal_approx(Vector2(240,192) if UISettings.is_mobile_input() else Vector2(200,160)),language+": command size "+id)
		expect(button.get_node("CommandName").visible,language+": persistent name "+id)
	layout_measurements.append({"locale":language,"phase":"combat","overflow":overflow,"bar":str(ui.bar.get_global_rect())})

func map_click(point: Vector2) -> void:
	await pointer(point,"down"); await pointer(point,"up")

func command_checks() -> void:
	var v := view(); var b = v.battle; var ui = v.battle_ui
	if not game.start_flow.command_seen: game.start_flow.ack_commands()
	game.start_flow.set_process(false)
	b.set_pause_state(false,false)
	for i in 180:
		if game.enemy_units.any(func(e): return e.is_alive()): break
		await frames(1)
	b.set_pause_state(true,false); await frames(5)
	if UISettings.is_mobile_input():
		await pointer(center(ui.command_buttons.rally),"down")
		await get_tree().create_timer(.7).timeout
		var touch := game.get_node("MobileTouchUI")
		expect(is_instance_valid(touch.tooltip) and touch.tooltip.visible,"command long press retains detail description")
		await pointer(center(ui.command_buttons.rally),"up")
		expect(ui.pending_command=="","long press does not issue or select a command")
	await capture("command_bar")
	await click(ui.command_buttons.rally)
	expect(ui.pending_command=="rally" and ui.target_banner.visible,"rally opens target banner")
	await map_click(Vector2(20,400)*v.ui_unit)
	expect(ui.pending_command=="","empty map cancels targeting")
	await click(ui.command_buttons.rally)
	var escape := InputEventKey.new(); escape.keycode = KEY_ESCAPE; escape.pressed = true
	get_viewport().push_input(escape,true); await frames(3)
	expect(ui.pending_command=="","ESC/back cancels targeting")
	if OS.get_name()=="Android":
		await click(ui.command_buttons.rally)
		write_json("back_ready",{"pending":ui.pending_command})
		for i in 300:
			if ui.pending_command=="": break
			await get_tree().create_timer(.05).timeout
		expect(ui.pending_command=="","actual Android OS Back cancels target without quitting")
	await click(ui.command_buttons.focus_attack)
	await capture("targeting")
	await click(ui.target_banner.get_child(ui.target_banner.get_child_count()-1))
	expect(ui.pending_command=="","banner cancel clears targeting")
	for id in ui.TACTICS:
		await click(ui.command_buttons[id])
		if id=="rally":
			var road := Vector2.INF
			for cell in v.placement.road_cells:
				var p: Vector2 = v.screen_cell(Vector2(cell)+Vector2(.5,.5))
				if p.y>250*v.ui_unit and p.y<ui.bar.position.y*v.ui_unit-30 and p.x>350*v.ui_unit and p.x<v.size.x-350*v.ui_unit: road = p; break
			expect(road!=Vector2.INF,"visible selectable rally road")
			if road!=Vector2.INF: await map_click(road)
		elif id=="focus_attack":
			var enemies: Array = game.enemy_units.filter(func(e): return e.is_alive())
			expect(not enemies.is_empty(),"live attack candidate")
			if not enemies.is_empty():
				var enemy = enemies[0]
				await map_click(v.world.position+enemy.visible_body_rect().get_center()*v.camera_scale)
		expect(b.command==id and b.command_remaining()>5.5,"actual command issued: "+id)
		expect(ui.pending_command=="","target mode cleared: "+id)
		expect(ui.command_rings[id].remaining>5.5,"six second circular timer: "+id)
		command_results.append({"id":id,"actual":b.command,"remaining":b.command_remaining()})
		if id=="rally": await capture("activated")
	var before: float = b.command_remaining(); await frames(10)
	expect(is_equal_approx(before,b.command_remaining()),"pause freezes countdown")
	for speed in ["1","2","3","pause"]:
		await click(ui.speed_buttons[speed])
		expect(game.combat_paused if speed=="pause" else not game.combat_paused and is_equal_approx(game.combat_speed,float(speed)),"speed group input "+speed)
	# Exercise a player-built nest instance ID without mutating a saved layout.
	var source_buildings: Array = b.map.layout.buildings.duplicate(true)
	var source_doors: Dictionary = b.map.layout.doors.duplicate(true)
	var source_nest := {}
	for building in source_buildings:
		if source_doors.has(building.id): source_nest = building.duplicate(true); break
	if not source_nest.is_empty():
		var door: Dictionary = source_doors[source_nest.id].duplicate(true)
		source_nest.id = "recovery_nest_0176b_fixture"; source_nest.kind = "recovery_nest"
		b.map.layout.buildings = source_buildings.filter(func(building): return building.kind!="recovery_nest")
		b.map.layout.buildings.append(source_nest); b.map.layout.doors[source_nest.id] = door
		expect(b.issue_command("emergency_retreat") and b.command_point.is_equal_approx(b.map.center(source_nest.id)),"retreat resolves dynamic recovery nest instance")
		b.map.layout.buildings = source_buildings; b.map.layout.doors = source_doors
	# Legacy identifier remains an internal compatibility path, never a UI entry.
	expect(b.issue_command("lure_retreat"),"legacy lure identifier remains load/caller compatible")
	b.reset_command(); b.set_pause_state(false,false); b.set_speed(3)
	v.set_physics_process(false)
	for i in 18000:
		if not b.running: break
		if game.story_combat_overlay_open and game.story_director.is_active():
			game._story_advance_dialogue(); await frames(2); continue
		b.physics_process(1.0/60)
		for unit in game.monster_units+game.enemy_units:
			if is_instance_valid(unit): unit.set_physics_process(false); unit._physics_process(1.0/60)
		if i%24==0: await frames(1)
	print("0176b_SETTLEMENT_STATE ",JSON.stringify({"running":b.running,"time":game.combat_time,"paused":game.combat_paused,"screen":game.current_screen,"overlay":game.story_combat_overlay_open,"story":game.story_director.is_active(),"spawned":game.spawned_count,"enemies":game.enemy_units.size()}))
	# Settlement may retain the final skill's 400ms visual tail before navigation.
	for i in 120:
		if game.current_screen!="combat": break
		await frames(2)
	await drain(); await frames(6)
	expect(game.current_screen=="result","combat reaches actual settlement")
	if game.current_screen=="result":
		if bool(game.result_summary.get("win",false)):
			if game._result_growth_choice_required():
				for growth in game.last_growth_summary:
					if game._choose_result_growth(str(growth.get("monster_id",""))): break
				game._review_growth_from_result(); await frames(3)
			game._continue_from_result(); await drain(); await frames(6); await auxiliary()
		else: game._edit_placement_from_result(); await drain(); await frames(6)
	game._schedule_campaign_autosave("management")
	expect(game._flush_campaign_autosave(),"actual campaign saved to isolated sandbox")
	var saved_day: int = GameState.day
	game._continue_campaign_save(); await drain(); await frames(8)
	expect(game.current_screen=="management" and GameState.day==saved_day,"new command session save reloads into the same management day")
	expect(game.graph.validation_summary().ok,"reloaded command session graph remains valid")

func run() -> void:
	if OS.get_name()!="Android" and not OS.get_user_data_dir().replace("\\","/").contains("v132_ux"):
		get_tree().quit(2); return
	evidence = "user://0176b/"; DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(evidence))
	Engine.max_fps = 60; run_seed = 13171; seed(run_seed); started = Time.get_ticks_msec()
	await create_game()
	game._set_campaign_save_path_for_tests("user://0176b/v1.json","user://0176b/v2.json","user://0176b/v3.json","user://0176b/v4.json","user://0176b/v5.json","user://0176b/v6.json")
	game.continuity.acknowledge_update(); await new_game()
	expect(view()!=null and GameState.day==1,"title new game reaches DAY1")
	if view()!=null:
		await construction_inputs()
		for language in ["ko","en","zh_CN"]:
			LanguageSettings.set_locale(language,false); game._set_screen("management",false); await frames(10)
			measure_layout(language)
			view().monster_ui.set_mode("place"); await frames(5); measure_layout(language+"_deploy")
		LanguageSettings.set_locale("ko",false); game._set_screen("management",false); await frames(8)
		var v := view(); v.monster_ui.set_mode("place"); v.monster_ui.auto_place(); await frames(5); await capture("deployment")
		for i in 8:
			if view().battle!=null: break
			await click(view().phase_button); await drain(); await frames(6)
		expect(view()!=null and view().battle!=null,"actual CTA starts combat")
		if view()!=null and view().battle!=null:
			for language in ["ko","en","zh_CN"]:
				LanguageSettings.set_locale(language,false); view().battle_ui.refresh(); await frames(6)
				await measure_commands(language)
			LanguageSettings.set_locale("ko",false); view().battle_ui.refresh(); await frames(3)
			await command_checks()
	write_json("result",{"platform":OS.get_name(),"checks":checks,"failures":failures,"layouts":layout_measurements,"commands":command_results,"captures":captures,"seconds":(Time.get_ticks_msec()-started)/1000.0})
	print("0176b_RESULT ",JSON.stringify({"checks":checks,"failures":failures,"seconds":(Time.get_ticks_msec()-started)/1000.0}))
	game._shutdown_audio_for_exit(); game.campaign_autosave_pending = false; game.queue_free(); await frames(5)
	get_tree().quit(0 if failures.is_empty() else 1)
