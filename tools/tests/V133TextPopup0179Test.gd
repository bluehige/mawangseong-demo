extends Node
## Targeted production controls, real fonts and renderer. No user save access.
const Food = preload("res://scripts/systems/MonsterFoodService.gd")
var game: Node
var checks := 0
var failures := []
var layouts := []
var output := "res://tmp/v133_0179/"
var captures := false
var formatted_samples := []

func _ready() -> void: run.call_deferred()
func frames(n: int = 4) -> void:
	for i in n: await get_tree().process_frame
func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message); push_error(message)
func click(control: Control) -> void:
	var point := control.get_global_transform_with_canvas()*(control.size/2)
	for down in [true,false]:
		if UISettings.is_mobile_input():
			var event := InputEventScreenTouch.new(); event.index = 0; event.position = point; event.pressed = down
			get_viewport().push_input(event,true)
		else:
			var event := InputEventMouseButton.new(); event.button_index = MOUSE_BUTTON_LEFT
			event.position = point; event.global_position = point; event.pressed = down
			get_viewport().push_input(event,true)
		await frames(3)
func capture(id: String) -> void:
	if not captures or DisplayServer.get_name()=="headless": return
	await frames(); await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var factor := minf(1,960.0/maxi(image.get_width(),image.get_height()))
	image.resize(roundi(image.get_width()*factor),roundi(image.get_height()*factor),Image.INTERPOLATE_LANCZOS)
	image.save_png(output+id+".png")
	if OS.get_name()=="Android":
		FileAccess.open(output+"capture_ready.json",FileAccess.WRITE).store_string(JSON.stringify({"id":id}))
		for i in 400:
			if FileAccess.file_exists(output+"capture_done_"+id): break
			await get_tree().create_timer(.05).timeout
		expect(FileAccess.file_exists(output+"capture_done_"+id),"OS screencap "+id)

func settlement_checks() -> void:
	var expression := RegEx.new(); expression.compile("(-?[0-9]+)[^0-9]+([0-9]+)[^0-9]+([0-9]+) = (-?[0-9]+)")
	for day in [1,15,20,27]:
		for before in [0,3,30,75]:
			for deployed in [[],["slime","goblin","imp"],Food.COSTS.keys()]:
				var ledger: Dictionary = Food.settle(before,day,deployed,Food.fresh()).ledger
				for language in ["ko","en","zh_CN"]:
					LanguageSettings.set_locale(language,false)
					var lines := Food.lines(ledger)
					formatted_samples.append({"file":"scripts/systems/MonsterFoodService.gd","locale":language,"rendered":"\n".join(lines)})
					var matched := expression.search(lines[0])
					expect(matched!=null,language+": rendered equation found")
					if matched!=null:
						expect(int(matched.get_string(1))+int(matched.get_string(2))-int(matched.get_string(3))==int(matched.get_string(4)),language+": rendered arithmetic")
					expect(int(ledger.after)+int(ledger.overflow)==maxi(0,before)+int(ledger.income)-int(ledger.paid),"cap and discard conserve food")
					expect("%d" not in "".join(lines) and "%s" not in "".join(lines),"no unresolved format tokens")
	var sample: Dictionary = Food.settle(30,1,["slime","goblin","imp"],Food.fresh()).ledger
	expect(sample.after==30 and sample.overflow==12,"reported S23 values reproduced")
	var rules = preload("res://scripts/map_builder/PlotDecorationRules.gd")
	var decor = preload("res://scripts/map_builder/PlotDecorationSession.gd")
	var reverse := RegEx.new(); reverse.compile("([0-9]+) = [^0-9]+([0-9]+) \\+ [^0-9]+([0-9]+)")
	for stage in range(4):
		for count in [0,2,20]:
			var source := {"decorations":[]}
			for i in count: source.decorations.append({"id":rules.data().items[0].id})
			var value: Dictionary = rules.evaluation(source,stage)
			for language in ["ko","en","zh_CN"]:
				LanguageSettings.set_locale(language,false)
				var text: String = decor.appraisal_text(value,"QA")
				var matched := reverse.search(text)
				expect(matched!=null,language+": appraisal equation found")
				if matched!=null: expect(int(matched.get_string(1))==int(matched.get_string(2))+int(matched.get_string(3)),"appraisal arithmetic and cap")
				formatted_samples.append({"file":"scripts/map_builder/PlotDecorationSession.gd","locale":language,"rendered":text})

func make_toast(ledger: Dictionary):
	game.result_summary = {"food_ledger":ledger}
	preload("res://scripts/ui/ApprovedBattleUI.gd").food_result_panel(game)
	return game.ui_layer.get_node("FoodSettlementPanel")

func geometry_checks(language: String, resolution: Vector2i, scale_value: float) -> void:
	LanguageSettings.set_locale(language,false); UISettings.set_text_scale(scale_value,false)
	game.onboarding_dialogue_queue = [{"speaker":"CHR_HERO_LEON","text":game.continuity.localized("졌다. 다음엔 매뉴얼에 너희 마왕성 항목을 새로 만들어서 오겠다.","I lost. Next time, I'll add a whole entry about your castle to the manual.","我输了。下次我会在手册里给你们的魔王城单开一条。"),"v130r_text":true}]
	game.onboarding_dialogue_index = 0; game.onboarding_dialogue_return_screen = "management"
	game._set_screen("dialogue",false); await frames(12)
	var ledger: Dictionary = Food.settle(30,1,["slime","goblin","imp"],Food.fresh()).ledger
	var toast = make_toast(ledger); await frames(6)
	var toolbar: Control = game.ui_layer.find_child("DialogueToolbar",true,false)
	var strip: Control = game.ui_layer.find_child("DialogueTextPanel",true,false)
	var rect: Rect2 = toast.receipt.get_global_rect()
	expect(not rect.intersects(toolbar.get_global_rect()),language+": receipt excludes toolbar")
	expect(not rect.intersects(strip.get_global_rect()),language+": receipt excludes dialogue")
	# The empty top gutter is between the two head centres. The entire portrait
	# texture bounds include transparent padding and cannot define a face box.
	expect(rect.position.x>=650 and rect.end.x<=1270 and rect.end.y<=160,language+": top gutter receipt")
	toast.seconds = 6.1; await frames(2)
	expect(toast.receipt.text==LanguageSettings.text("map.food_receipt")+"  ▾",language+": timed compact receipt")
	if language=="ko" and scale_value==1.0 and resolution==Vector2i(1920,1080): await capture("after_dialogue")
	await click(toast.receipt); await frames(5)
	print("0179_GEOMETRY ",language," scale=",scale_value," toolbar=",toolbar.get_global_rect()," strip=",strip.get_global_rect()," drawer=",toast.detail.get_global_rect()," body=",toast.body.size," content=",toast.body.get_content_height())
	expect(toast.expanded and toast.detail.visible,language+": tap opens receipt")
	expect(not toast.detail.get_global_rect().intersects(toolbar.get_global_rect()),language+": drawer excludes toolbar")
	expect(not toast.detail.get_global_rect().intersects(strip.get_global_rect()),language+": drawer excludes dialogue")
	var hidden_portraits := 0
	for portrait in game.ui_layer.find_children("*","TextureRect",true,false):
		if portrait.has_meta("portrait_path") and not portrait.visible: hidden_portraits += 1
	expect(hidden_portraits==2,language+": both portraits replaced while receipt open")
	expect(toast.body.get_content_height()<=toast.body.size.y+1,language+": receipt text height fits")
	expect(toast.body.get_theme_font_size("normal_font_size")>=UISettings.scaled_font_size(32),language+": body minimum size")
	game.story_presenter.page_body.visible_characters = -1
	await click(strip)
	expect(game.current_screen=="dialogue" and game.onboarding_dialogue_index==0,language+": expanded receipt blocks background advance")
	if UISettings.is_mobile_input():
		var touch := game.get_node("MobileTouchUI")
		expect(touch.dialogue_surface()==null,language+": drawer touch cannot advance dialogue")
		expect(touch.pick(toast.detail.get_global_rect().get_center())!=toolbar,language+": drawer input stays modal")
	if language=="en" and scale_value==1.0 and OS.get_name()=="Android": await capture("after_android_details")
	await click(toast.detail.get_node("CloseSettlement")); await frames(2)
	expect(not toast.expanded and not toast.detail.visible,language+": close restores portrait scene")
	toast.queue_free(); await frames(3)
	layouts.append({"locale":language,"resolution":str(resolution),"scale":scale_value,"receipt":str(rect),"overflow":0})

func tray_checks() -> void:
	GameState.day = 30
	game._set_screen("management",false); await frames(12)
	var view: Control = game.ui_layer.get_node("ApprovedMapManagement")
	view.monster_ui.set_mode("place")
	var tray: ScrollContainer = view.monster_ui.tray
	await frames(8)
	expect(tray.next_page.visible,"tray right affordance visible with overflow")
	expect(not tray.previous_page.visible,"tray no previous arrow at first card")
	var before := tray.scroll_horizontal
	await click(tray.next_page); await frames(12)
	expect(tray.scroll_horizontal>before,"arrow scrolls real tray")
	tray.settling = false; tray.velocity = 0
	tray.scroll_horizontal = roundi(tray.get_h_scroll_bar().max_value); await frames(5)
	expect(not tray.next_page.visible and tray.previous_page.visible,"last card reachable and right arrow disappears")
	var content: Control = tray.get_node("Cards")
	var final_card: Control = content.get_child(content.get_child_count()-1)
	expect(final_card.get_global_rect().end.x<=tray.get_global_rect().end.x+1,"last card fully visible")
	tray.scroll_horizontal = 0; await frames(4)
	if OS.get_name()!="Android": await capture("after_pc_tray")
	var toast = make_toast(Food.settle(30,1,[],Food.fresh()).ledger); await frames(4)
	for slot in [view.ui_rects.minimap,view.ui_rects.build,view.ui_rects.tabs]:
		expect(not toast.receipt.get_global_rect().intersects(Rect2(view.get_global_transform_with_canvas()*slot.position,slot.size)),"map receipt excludes minimap/tray/phases")
	toast.queue_free()
	var notification = AchievementService.toast
	notification.game_ref = weakref(game)
	if is_instance_valid(notification.current): notification.current.free(); notification.current = null
	notification.queue.clear()
	game.current_screen = "dialogue"
	notification.enqueue(str(AchievementService.catalog.achievements[0].api_name))
	notification.show_next()
	expect(notification.current==null and notification.queue.size()==1,"achievement retained during dialogue")
	game.current_screen = "management"; notification.show_next(); await frames(3)
	expect(is_instance_valid(notification.current),"achievement resumes after dialogue")
	if is_instance_valid(notification.current):
		for slot in [view.ui_rects.minimap,view.ui_rects.build,view.ui_rects.tabs]:
			expect(not notification.current.get_global_rect().intersects(slot),"notification excludes map controls")
		var remaining: float = notification.seconds
		game.current_screen = "dialogue"; await frames(2)
		expect(not notification.current.visible and notification.seconds==remaining,"active notification hides and pauses during dialogue")
		game.current_screen = "management"; notification.current.free(); notification.current = null
	for language in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(language,false)
		for scale_value in [1.0,1.15,1.3]:
			UISettings.set_text_scale(scale_value,false)
			for row in AchievementService.catalog.achievements:
				notification.enqueue(str(row.api_name)); notification.show_next()
				var heading: Label = notification.current.get_child(2)
				var name_label: Label = notification.current.get_child(3)
				if preload("res://scripts/ui/DialogueLayout.gd").label_height(name_label,name_label.size.x)>name_label.size.y:
					print("0179_NAME_SIZE ",row.api_name," ",language," scale=",scale_value," slot=",name_label.size," needed=",preload("res://scripts/ui/DialogueLayout.gd").label_height(name_label,name_label.size.x)," font=",name_label.get_theme_font_size("font_size")," lines=",name_label.get_line_count())
				expect(heading.position.y+heading.get_minimum_size().y<name_label.position.y,language+": notification lines separated")
				expect(preload("res://scripts/ui/DialogueLayout.gd").label_height(name_label,name_label.size.x)<=name_label.size.y,language+": achievement name fits "+str(row.api_name))
				expect(heading.get_minimum_size().x<=620,language+": notification heading width")
				notification.current.free(); notification.current = null
	UISettings.set_text_scale(1.0,false); LanguageSettings.set_locale("ko",false)

func run() -> void:
	if OS.get_name()=="Android": output = "user://0179/"
	else:
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("out="): output = arg.trim_prefix("out=").trim_suffix("/")+"/"
		if not OS.get_user_data_dir().replace("\\","/").contains("v133_0179"): get_tree().quit(2); return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	captures = OS.get_cmdline_user_args().has("--capture") or OS.get_name()=="Android"
	Engine.max_fps = 60
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	game = load("res://scenes/game/GameRoot.tscn").instantiate()
	game.campaign_save_enabled = false; game.campaign_auxiliary_save_enabled = false
	game.campaign_save_v5_enabled = false; game.campaign_save_v6_enabled = false
	add_child(game); await frames(10)
	if OS.get_name()!="Android":
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("size="):
				var parts := arg.trim_prefix("size=").split("x")
				get_window().size = Vector2i(int(parts[0]),int(parts[1]))
		if OS.get_cmdline_user_args().has("--fullscreen"): get_window().mode = Window.MODE_EXCLUSIVE_FULLSCREEN
		await frames(8)
	game.set_process(false); game.set_physics_process(false); game.start_flow.set_process(false)
	GameState.reset(); GameState.player_name = "QA0179"
	await settlement_checks()
	var resolution := DisplayServer.window_get_size()
	for language in ["ko","en","zh_CN"]:
		for scale_value in [1.0,1.15,1.3]: await geometry_checks(language,resolution,scale_value)
	UISettings.set_text_scale(1.0,false); LanguageSettings.set_locale("ko",false)
	await tray_checks()
	var fingerprint := ""
	for file in ["scripts/systems/MonsterFoodService.gd","data/localization/v130r_map_ui.json","scripts/map_builder/PlotDecorationSession.gd"]:
		fingerprint += FileAccess.get_file_as_string("res://"+file)
	var result := {"checks":checks,"failures":failures,"layouts":layouts,"os":OS.get_name(),"resolution":str(resolution),"formatted_samples":formatted_samples,"source_fingerprint":fingerprint.sha256_text()}
	FileAccess.open(output+"result.json",FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
	print("0179_RESULT checks=",checks," failures=",JSON.stringify(failures)," samples=",formatted_samples.size())
	game.campaign_autosave_pending = false; game._shutdown_audio_for_exit(); game.queue_free(); await frames(5)
	get_tree().quit(0 if failures.is_empty() else 1)
