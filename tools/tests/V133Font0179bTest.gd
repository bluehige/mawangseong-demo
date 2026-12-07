extends Node
## Runtime census uses actual inherited theme sizes and the final canvas transform.
var game: Node
var output := "res://tmp/v133_0179b/"
var phase := "after"
var rows: Array = []
var failures: Array = []
var captures := false
var checks := 0
var text_rects: Array = []

func _ready() -> void: run.call_deferred()
func frames(n: int = 12) -> void:
	for i in n: await get_tree().process_frame
func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message)
func capture(id: String) -> void:
	if not captures or DisplayServer.get_name()=="headless": return
	if OS.get_name()=="Android" and id!="settings_display": return
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	var factor := minf(1,960.0/maxi(picture.get_width(),picture.get_height()))
	picture.resize(roundi(picture.get_width()*factor),roundi(picture.get_height()*factor),Image.INTERPOLATE_LANCZOS)
	picture.save_png(output+phase+"_"+id+".png")
	if OS.get_name()=="Android":
		FileAccess.open(output+"capture_ready.json",FileAccess.WRITE).store_string(JSON.stringify({"id":id}))
		for i in 400:
			if FileAccess.file_exists(output+"capture_done"): break
			await get_tree().create_timer(.05).timeout
		expect(FileAccess.file_exists(output+"capture_done"),"native Android screenshot captured")

func census(node: Node, screen: String, language: String, scale_value: float) -> void:
	if node is Label or node is RichTextLabel or node is Button:
		var rich := node is RichTextLabel
		var key := "normal_font_size" if rich else "font_size"
		var pixels: int = node.get_theme_font_size(key)
		var transform: Transform2D = node.get_global_transform_with_canvas()
		var reference := transform.y.length()*1080.0/get_viewport().get_visible_rect().size.y
		var text: String = node.get_parsed_text() if rich else node.text
		text = LanguageSettings.ui_text(text)
		var visible: bool = node.is_visible_in_tree() and not text.strip_edges().is_empty()
		var active := visible
		var content_height := float(node.get_content_height()) if rich else float(node.get_line_count()*node.get_line_height()) if node is Label else 0.0
		var scrolling: bool = rich and node.scroll_active
		var clipped := false
		var rect: Rect2 = node.get_global_rect()
		var ancestor: Node = node.get_parent()
		var in_scroll := false
		while ancestor!=null:
			if ancestor is ScrollContainer: in_scroll = true
			if ancestor is Control and ancestor.clip_contents:
				var parent_rect: Rect2 = ancestor.get_global_rect()
				if not parent_rect.intersects(rect): visible = false
				elif not in_scroll and not parent_rect.grow(2).encloses(rect): clipped = true
			ancestor = ancestor.get_parent()
		if not in_scroll and not get_viewport().get_visible_rect().grow(2).encloses(rect): clipped = true
		var too_tall: bool = content_height>node.size.y+2 and not scrolling
		var too_wide := false
		if node is Button and not text.is_empty():
			var font: Font = node.get_theme_font("font")
			var needed: Vector2 = font.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels)
			var reserved: float = node.icon.get_width() if node.icon!=null and not node.expand_icon else 0
			if node is OptionButton:
				reserved += node.get_theme_icon("arrow").get_width()+node.get_theme_constant("arrow_margin")*2
			too_wide = needed.x+node.get_theme_stylebox("normal").get_minimum_size().x+reserved>node.size.x+2
		elif node is Label and node.autowrap_mode==TextServer.AUTOWRAP_OFF:
			too_wide = node.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>node.size.x+2
		var floor_px := 26 if node is Button or str(node.name).contains("Number") or str(node.name).contains("Speaker") else 22
		var row := {"screen":screen,"locale":language,"scale":scale_value,"node":str(node.get_path()).trim_prefix(str(game.get_path())),"type":node.get_class(),"text":text,"font_px":pixels,"reference_px":snappedf(pixels*reference,.01),"visible":visible,"scroll":in_scroll,"height":snappedf(node.size.y,.1),"width":snappedf(node.size.x,.1),"content_height":content_height,"clipped":clipped,"too_tall":too_tall,"too_wide":too_wide,"floor":floor_px}
		rows.append(row)
		row["scroll"] = in_scroll or scrolling
		row["autowrap"] = node.autowrap_mode if node is Label else -1
		row["minimum"] = str(node.get_combined_minimum_size())
		row["slot"] = str(node.get_meta("ux0176_slot",Vector2.ZERO))
		if visible:
			var ink := rect
			if node is Label:
				var h := content_height
				var w: float = preload("res://scripts/ui/DialogueLayout.gd").paragraph(text,node.get_theme_font("font"),pixels,node.size.x).get_size().x
				var local := Rect2(Vector2.ZERO,Vector2(minf(w,node.size.x),minf(h,node.size.y)))
				if node.vertical_alignment==VERTICAL_ALIGNMENT_CENTER: local.position.y = maxf(0,(node.size.y-h)/2)
				if node.vertical_alignment==VERTICAL_ALIGNMENT_BOTTOM: local.position.y = maxf(0,node.size.y-h)
				if node.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER: local.position.x = maxf(0,(node.size.x-w)/2)
				if node.horizontal_alignment==HORIZONTAL_ALIGNMENT_RIGHT: local.position.x = maxf(0,node.size.x-w)
				ink = node.get_global_transform()*local
			var clip_parent: Node = node.get_parent()
			while clip_parent!=null:
				if clip_parent is Control and clip_parent.clip_contents: ink = ink.intersection(clip_parent.get_global_rect())
				clip_parent = clip_parent.get_parent()
			text_rects.append({"node":str(node.get_path()),"rect":ink,"text":text})
		if phase=="after" and active:
			expect(float(row.reference_px)+.6>=floor_px*scale_value*(1.15 if UISettings.is_mobile_input() else 1.0),screen+": font "+str(node.name))
			expect(not too_tall and not too_wide and not clipped,screen+": overflow "+str(node.name))
	for child in node.get_children(): census(child,screen,language,scale_value)

func screen_check(id: String, language: String, value: float, take_picture: bool) -> void:
	await frames(15)
	text_rects.clear()
	var target: Node = game.ui_layer.get_node("DifficultySelection") if id=="difficulty" else game.ui_layer
	census(target,id,language,value)
	if phase=="after":
		for i in text_rects.size():
			for j in i:
				var a: Dictionary = text_rects[i]; var b: Dictionary = text_rects[j]
				var hit: Rect2 = a.rect.intersection(b.rect)
				expect(hit.size.x<=2 or hit.size.y<=2,id+" "+language+" "+str(value)+": overlap "+a.text+" / "+b.text+" "+str(a.rect)+" / "+str(b.rect))
	if take_picture: await capture(id)
	if phase=="after":
		for scroll in game.ui_layer.find_children("*","ScrollContainer",true,false):
			if not scroll.is_visible_in_tree(): continue
			var vertical: ScrollBar = scroll.get_v_scroll_bar()
			var horizontal: ScrollBar = scroll.get_h_scroll_bar()
			if vertical.max_value>vertical.page+1: scroll.scroll_vertical = roundi(vertical.max_value)
			if horizontal.max_value>horizontal.page+1: scroll.scroll_horizontal = roundi(horizontal.max_value)
		await frames(3)
		census(target,id+"_end",language,value)

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="): output = arg.trim_prefix("out=").trim_suffix("/")+"/"
		if arg.begins_with("phase="): phase = arg.trim_prefix("phase=")
	captures = OS.get_cmdline_user_args().has("--capture") or OS.get_name()=="Android"
	if OS.get_name()=="Android": output = "user://0179b/"
	elif not OS.get_user_data_dir().replace("\\","/").contains("v133_0179b"): get_tree().quit(2); return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	if phase=="after":
		var snapshot := UISettings.snapshot()
		UISettings.set_text_scale(1.3,true)
		var saved := ConfigFile.new()
		expect(saved.load(UISettings.SETTINGS_PATH)==OK and is_equal_approx(float(saved.get_value("interface","text_scale",0)),1.3),"isolated cfg saves extra large")
		UISettings.set_text_scale(1.0,false); UISettings._load_settings()
		expect(is_equal_approx(UISettings.text_scale,1.3),"extra large survives settings reload")
		UISettings.apply_snapshot(snapshot,false)
	Engine.max_fps = 120
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	game = load("res://scenes/game/GameRoot.tscn").instantiate()
	game.campaign_save_enabled = false; game.campaign_auxiliary_save_enabled = false
	game.campaign_save_v5_enabled = false; game.campaign_save_v6_enabled = false
	add_child(game); await frames()
	if OS.get_name()!="Android":
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("size="):
				var parts := arg.trim_prefix("size=").split("x"); get_window().size = Vector2i(int(parts[0]),int(parts[1]))
	game.set_process(false); game.set_physics_process(false); game.start_flow.set_process(false)
	GameState.reset(); GameState.player_name = "QA0179b"
	game.start_flow.fresh = false; game.start_flow.guide_step = 5; game.start_flow.intro_complete = true
	game._onboarding_reset_game(); game.campaign_autosave_pending = false
	game.set_process(false); game.set_physics_process(false)
	game.start_flow.fresh = false; game.start_flow.guide_step = 5; game.start_flow.intro_complete = true; game.start_flow.command_seen = true
	var scales := [1.0] if phase=="before" else [1.0,1.15,1.3]
	var languages := ["ko","en","zh_CN"]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("language="): languages = [arg.trim_prefix("language=")]
		if arg.begins_with("scale="): scales = [float(arg.trim_prefix("scale="))]
	for language in languages:
		for value in scales:
			LanguageSettings.set_locale(language,false); UISettings.set_text_scale(value,false)
			var shot: bool = (language=="en" and value==1.3) if OS.get_name()=="Android" else (language=="ko" and value==1.0)
			game._set_screen("management",false)
			await screen_check("build",language,value,shot)
			var view = game.ui_layer.get_node_or_null("ApprovedMapManagement")
			if is_instance_valid(view):
				view.monster_ui.set_mode("place"); await screen_check("deploy",language,value,false)
				view.monster_ui.auto_place()
				# Exercise production combat controls without story/unlock gates.
				view.monster_ui.set_mode("battle"); view.monster_ui.unit_layer.hide()
				view.battle = load("res://scripts/game/ApprovedBattleController.gd").new()
				view.battle.begin(view); view.show_battle_controls(); await frames(8)
				if view.battle!=null:
					view.set_physics_process(false)
					await screen_check("battle",language,value,shot)
					view.battle_ui.choose_command("hold_ground")
					await screen_check("battle_timer",language,value,false)
					view.battle_ui.choose_command("focus_attack")
					await screen_check("battle_target",language,value,false)
					view.battle_ui.cancel_command()
			game.onboarding_dialogue_queue = [{"speaker":"CHR_HERO_LEON","text":game.continuity.localized("졌다. 다음엔 매뉴얼에 너희 마왕성 항목을 새로 만들어서 오겠다.","I lost. Next time, I will add your Demon Castle to the manual.","我输了。下次我会在手册里新增你们魔王城的条目。"),"v130r_text":true}]
			game.onboarding_dialogue_index = 0; game.onboarding_dialogue_return_screen = "management"
			game._set_screen("dialogue",false); await screen_check("dialogue",language,value,shot)
			game.onboarding_dialogue_queue.clear()
			for category in ["display","general","combat","audio","accessibility"]:
				game.settings_accessibility_persistable = false
				game.settings_category = category; game._set_screen("settings",false)
				await screen_check("settings_"+category,language,value,shot and category=="display")
				if phase=="after" and category=="display":
					var preset: OptionButton = game.ui_layer.find_child("TextSizePresetOption",true,false)
					expect(preset!=null and preset.item_count==3,"three translated size presets")
					if preset!=null:
						var expected := {"ko":["보통","크게","아주 크게"],"en":["Normal","Large","Extra large"],"zh_CN":["标准","大","特大"]}
						for i in 3: expect(preset.get_item_text(i)==expected[language][i],"localized preset "+language)
						expect(is_equal_approx(float(preset.get_item_metadata(preset.selected)),value),"current size preset selected")
			game.management_scene.monster_ui.list_mode = "codex"; game.management_scene.monster_ui.codex_id = "slime"
			game._set_screen("monster",false); await screen_check("codex",language,value,shot)
			var achievement = load("res://scripts/achievements/AchievementScreen.gd").new()
			add_child(achievement); achievement.setup(AchievementService); await frames(15)
			census(achievement,"achievements",language,value)
			if phase=="after":
				for scroll in achievement.find_children("*","ScrollContainer",true,false): scroll.scroll_vertical = roundi(scroll.get_v_scroll_bar().max_value)
				await frames(3); census(achievement,"achievements_end",language,value)
			achievement.free()
			var tip := preload("res://scripts/ui/UIStandard.gd").tooltip_label(game.continuity.localized("설명 · 긴 도움말을 스크롤하여 읽습니다. ","Help · Scroll to read the complete explanation. ","说明 · 滚动以阅读完整说明。 ").repeat(24))
			game.ui_layer.add_child(tip); await frames(3)
			census(tip,"tooltip",language,value)
			if phase=="after": expect(tip.scroll_active,"long tooltip scrolls at readable size")
			tip.free()
			game.start_flow.naming = false
			game._set_screen("name_entry",false); await screen_check("name_entry",language,value,false)
			game._set_screen("title",false); await screen_check("title",language,value,false)
			game.start_flow.open_difficulty(); await screen_check("difficulty",language,value,false)
			game.start_flow.cancel_difficulty()
			print("0179b_CASE ",language," ",value," rows=",rows.size()," issues=",failures.size())
	if phase=="after":
		game._set_screen("title",false); UISettings.set_text_scale(1.0,false)
		game._open_settings_screen(); await frames()
		var option: OptionButton = game.ui_layer.find_child("TextSizePresetOption",true,false)
		option.get_popup().id_pressed.emit(2); await frames()
		expect(is_equal_approx(UISettings.text_scale,1.3),"option previews extra large")
		game._cancel_settings_changes(); await frames()
		expect(is_equal_approx(UISettings.text_scale,1.0),"Cancel restores previous size")
		game._open_settings_screen(); await frames()
		option = game.ui_layer.find_child("TextSizePresetOption",true,false)
		option.get_popup().id_pressed.emit(1); await frames()
		game._apply_settings_changes(); await frames()
		UISettings.set_text_scale(1.0,false); UISettings._load_settings()
		expect(not game.settings_write_failed and is_equal_approx(UISettings.text_scale,1.15),"Apply persists selected size")
	var result := {"phase":phase,"os":OS.get_name(),"resolution":str(DisplayServer.window_get_size()),"checks":checks,"failures":failures,"rows":rows}
	FileAccess.open(output+"result.json",FileAccess.WRITE).store_string(JSON.stringify(result))
	print("0179b_RESULT rows=",rows.size()," checks=",checks," failures=",failures.size())
	game.campaign_autosave_pending = false; game._shutdown_audio_for_exit(); game.queue_free(); await frames(5)
	get_tree().quit(0 if failures.is_empty() else 1)
