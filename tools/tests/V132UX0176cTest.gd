extends "res://tools/tests/V132UX0176bTest.gd"
## Regression: a visible notice must follow locale changes, including zh_CN -> ko.
const EXPECTED_NOTICES := {
	"ko": ["집결! 6초","집중! 6초","사수! 6초","후퇴! 6초"],
	"en": ["Rally! 6s","Focus! 6s","Hold! 6s","Retreat! 6s"],
	"zh_CN": ["集结！6秒","集火！6秒","坚守！6秒","撤退！6秒"]
}
const EXPECTED_COPY := {
	"ko": [["모여!","공격!","지켜!","후퇴!"],["집결 · 길 선택","집중 · 적 선택","사수 · 제자리","회복 둥지로"],"대상","즉시","속도","정지","배","× 취소","모일 길을 누르세요","공격할 적을 누르세요"],
	"en": [["Rally!","Attack!","Hold!","Retreat!"],["Gather · choose road","Focus · choose enemy","Defend · stay at post","To recovery nest"],"Target","Instant","Speed","Pause","×","× Cancel","Choose a road to rally","Choose an enemy to attack"],
	"zh_CN": [["集合！","攻击！","坚守！","撤退！"],["集结 · 选择道路","集火 · 选择敌人","防守 · 守住原位","返回恢复巢穴"],"目标","即时","速度","暂停","倍","× 取消","点击要集结的道路","点击要攻击的敌人"]
}
var notice_results := []
var native_sequence := 0

func construction_inputs() -> void:
	await super.construction_inputs()
	if UISettings.is_mobile_input():
		await gesture_checks()
		# The inherited safe-area fixture must not affect later native tap coordinates.
		game.get_node("MobileTouchUI").free()
		var touch := preload("res://scripts/core/MobileTouchUI.gd").new()
		game.add_child(touch); touch.setup(game); await frames(6)

func measure_commands(language: String) -> void:
	await super.measure_commands(language)
	var ui = view().battle_ui
	var copy: Array = EXPECTED_COPY[language]
	for i in ui.TACTICS.size():
		var control: Control = ui.command_buttons[ui.TACTICS[i]]
		expect(control.get_node("CommandName").text==copy[0][i],language+": localized command name "+str(i))
		expect(control.get_node("CommandDescription").text==copy[1][i],language+": localized command description "+str(i))
		expect(control.get_node("CommandMode").text==("◎ "+copy[2] if i<2 else "ϟ "+copy[3]),language+": localized command mode "+str(i))
	expect(ui.speed_heading.text==copy[4],language+": localized speed heading")
	for id in ui.speed_buttons:
		expect(ui.speed_buttons[id].get_node("SpeedName").text==(copy[5] if id=="pause" else id+copy[6]),language+": localized speed "+id)
	for i in 2:
		ui.choose_command(ui.TACTICS[i]); await frames(2)
		expect(ui.target_label.text==copy[8+i],language+": localized target banner "+str(i))
		expect(ui.target_banner.get_node("CancelTarget").text==copy[7],language+": localized cancel")
		ui.cancel_command()
	for key in ["guide_2","commands"]:
		var flow = game.start_flow
		flow.show_guide(view(),"command",flow.text(key),Rect2(600,580,900,330) if key=="commands" else flow.guide_rect(view()),flow.ack_commands)
		await frames(3)
		var body: Label = flow.guide.find_child("StartGuideText",true,false)
		expect(body!=null and body.text==str(flow.catalog[language][key]),language+": guide exact locale "+key)
		if body!=null: expect(body.get_line_count()*body.get_theme_font("font").get_height(body.get_theme_font_size("font_size"))<=body.size.y+2,language+": guide overflow zero "+key)
		flow.clear_guide(); await frames(2)
	for i in ui.TACTICS.size():
		ui.show_command_notice(ui.TACTICS[i]); await frames(2)
		expect(ui.command_notice.text==EXPECTED_NOTICES[language][i],language+": exact notice "+ui.TACTICS[i])
		expect(ui.command_notice.tr(ui.command_notice.text)==EXPECTED_NOTICES[language][i],language+": rendered notice "+ui.TACTICS[i])
		for next_language in ["zh_CN","ko","en",language]:
			LanguageSettings.set_locale(next_language,false); await frames(1)
			expect(ui.command_notice.text==EXPECTED_NOTICES[next_language][i],next_language+": visible notice follows locale "+ui.TACTICS[i])
		notice_results.append({"locale":language,"id":ui.TACTICS[i],"text":ui.command_notice.text})
	write_json("notice_matrix",notice_results)

func capture(id: String) -> void:
	if id not in ["construction","deployment","command_bar","targeting","activated"] or DisplayServer.get_name()=="headless": return
	await frames(3); await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var factor := minf(1,960.0/maxi(image.get_width(),image.get_height()))
	image.resize(roundi(image.get_width()*factor),roundi(image.get_height()*factor),Image.INTERPOLATE_LANCZOS)
	expect(image.save_png(evidence+id+".png")==OK,"capture "+id)
	if not captured_ids.has(id): captured_ids[id] = true; captures += 1
	if OS.get_name()=="Android":
		write_json("capture_ready",{"id":id})
		for i in 600:
			if FileAccess.file_exists(evidence+"capture_done_"+id): break
			await get_tree().create_timer(.05).timeout
		expect(FileAccess.file_exists(evidence+"capture_done_"+id),"physical Android OS capture "+id)
		write_json("capture_ready",{})

func pointer(point: Vector2, action: String) -> void:
	if OS.get_name()!="Android":
		await super.pointer(point,action); return
	# The host performs the Android OS touch only while this package has focus.
	native_sequence += 1
	var physical: Vector2 = get_viewport().get_screen_transform()*point
	write_json("native_input",{"sequence":native_sequence,"action":action,"x":physical.x,"y":physical.y})
	for i in 600:
		if FileAccess.file_exists(evidence+"input_done_"+str(native_sequence)): break
		await get_tree().create_timer(.05).timeout
	expect(FileAccess.file_exists(evidence+"input_done_"+str(native_sequence)),"native touch "+str(native_sequence))
	await frames(3)

func command_checks() -> void:
	var ui = view().battle_ui
	var geometry := {}
	for id in ui.command_buttons: geometry[id] = touch_rect(ui.command_buttons[id])
	for id in ui.speed_buttons: geometry["speed_"+id] = touch_rect(ui.speed_buttons[id])
	geometry["viewport"] = str(get_viewport().get_visible_rect())
	geometry["density_dpi"] = DisplayServer.screen_get_dpi()
	write_json("touch_geometry",geometry)
	await super.command_checks()
	if UISettings.is_mobile_input():
		await dialogue_touch_checks()

func touch_rect(control: Control) -> Dictionary:
	var visual := control.get_global_rect(); var hit := visual
	if UISettings.is_mobile_input(): hit = game.get_node("MobileTouchUI").hit_rect(control)
	if OS.get_name()=="Android":
		visual = get_viewport().get_screen_transform()*visual
		hit = get_viewport().get_screen_transform()*hit
	return {"visual_px":[visual.position.x,visual.position.y,visual.size.x,visual.size.y],"hit_px":[hit.position.x,hit.position.y,hit.size.x,hit.size.y]}
