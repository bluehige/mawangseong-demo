extends Node
## Final production layout, after the battle-result decorator; no test repairs.
const Layout = preload("res://scripts/ui/DialogueLayout.gd")
const BattleUI = preload("res://scripts/ui/ApprovedBattleUI.gd")
var game: Node
var output := "user://0181/"
var phase := "before"
var failures: Array = []
var rows: Array = []
var checks := 0
var corpus_path := "res://tmp/dialogue_overflow/corpus.json"
var capture_only := false
var natural := false

func _ready() -> void: run.call_deferred()
func frames(n: int = 6) -> void:
	for i in n: await get_tree().process_frame
func expect(ok: bool, detail: String) -> void:
	checks += 1
	if not ok and failures.size()<100: failures.append(detail)
func panel() -> Control:
	return game.story_presenter.page_body.get_parent().get_parent().get_parent()
func rect_data(rect: Rect2) -> Array:
	return [rect.position.x,rect.position.y,rect.size.x,rect.size.y]
func check_surface(id: String) -> void:
	var body: RichTextLabel = game.story_presenter.page_body
	var speaker: Label = game.story_presenter.speaker_label
	# Independent of content margins: shipped artwork has 18px nine-slice edges.
	var inner := panel().get_global_rect().grow_individual(-50,-28,-50,-28)
	expect(inner.grow(1).encloses(body.get_global_rect()),id+": body clears frame +32px")
	expect(inner.grow(1).encloses(speaker.get_global_rect()),id+": speaker clears frame +32px")
	expect(body.get_content_height()<=body.size.y+1,id+": actual content height")
	expect(body.get_visible_line_count()==body.get_line_count(),id+": all lines visible")
	for button_name in ["DialogueBacklogButton","LegacyStoryAutoButton","LegacyStorySkipButton","DialogueMenuButton"]:
		var button: Button = game.story_presenter.frame_parent.find_child(button_name,true,false)
		if button==null: continue
		var caption: Label = button.get_meta("caption_label")
		expect(caption.get_line_count()==1 and caption.get_visible_line_count()==1,id+": single line "+button_name)
	rows.append({"id":id,"body":rect_data(body.get_global_rect()),"speaker":rect_data(speaker.get_global_rect()),"panel":rect_data(panel().get_global_rect()),"height":body.get_content_height(),"lines":body.get_line_count(),"visible_lines":body.get_visible_line_count(),"font":body.get_theme_font_size("normal_font_size"),"scale":UISettings.text_scale})

func capture(id: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await frames(12); await RenderingServer.frame_post_draw
	var body: RichTextLabel = game.story_presenter.page_body
	var speaker: Label = game.story_presenter.speaker_label
	var before := get_viewport().get_texture().get_image()
	var picture := before.duplicate()
	var factor := minf(1,960.0/maxi(picture.get_width(),picture.get_height()))
	picture.resize(roundi(picture.get_width()*factor),roundi(picture.get_height()*factor),Image.INTERPOLATE_LANCZOS)
	picture.save_png(output+phase+"_"+id+".png")
	# Two actual frames isolate glyph pixels including outlines and shadows.
	body.self_modulate.a=0; speaker.self_modulate.a=0
	await frames(3); await RenderingServer.frame_post_draw
	var blank := get_viewport().get_texture().get_image()
	body.self_modulate.a=1; speaker.self_modulate.a=1
	var transform := get_viewport().get_screen_transform()
	var window := Vector2(DisplayServer.window_get_size())
	# Android's render texture excludes the window's letterbox bars. Desktop
	# canvas_items returns a window-sized texture; only that path needs stretch.
	if OS.get_name()=="Android":
		transform=Transform2D.IDENTITY.scaled(Vector2(before.get_size())/get_viewport().get_visible_rect().size)
	elif before.get_size()==Vector2i(get_viewport().get_visible_rect().size):
		transform=Transform2D.IDENTITY
	else:
		transform.origin *= Vector2(before.get_size())/window
		transform.x *= Vector2(before.get_size())/window
		transform.y *= Vector2(before.get_size())/window
	var safe := transform * panel().get_global_rect().grow_individual(-50,-28,-50,-28)
	var region := Rect2i(transform*panel().get_global_rect()).intersection(Rect2i(Vector2i.ZERO,before.get_size()))
	var lo := region.end; var hi := region.position; var pixels := 0; var outside := 0
	for y in range(region.position.y,region.end.y):
		for x in range(region.position.x,region.end.x):
			var a := before.get_pixel(x,y); var b := blank.get_pixel(x,y)
			if maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))<0.12: continue
			pixels+=1; lo=lo.min(Vector2i(x,y)); hi=hi.max(Vector2i(x,y))
			if not safe.grow(1).has_point(Vector2(x,y)): outside+=1
	expect(pixels>0,id+": rendered glyph pixels detected")
	expect(outside==0,id+": glyph pixels clear frame ("+str(outside)+")")
	rows.append({"id":id+"_pixels","image_size":str(before.get_size()),"window":str(window),"glyph_bounds":rect_data(Rect2(Vector2(lo),Vector2(hi-lo+Vector2i.ONE))),"safe":rect_data(safe),"glyph_pixels":pixels,"outside":outside})
	await frames()
	if OS.get_name()=="Android":
		FileAccess.open(output+"capture_ready.json",FileAccess.WRITE).store_string(JSON.stringify({"id":phase+"_"+id}))
		for i in 300:
			if FileAccess.file_exists(output+"capture_done_"+phase+"_"+id): break
			await get_tree().create_timer(.05).timeout

func day1() -> void:
	var day: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/story/v122_main/day_01.json"))
	for scene in day.scenes:
		if scene.id!="STORY_D01_RESULT_WIN": continue
		var lines: Array=[]
		for cue in scene.cues:
			lines.append({"id":cue.id,"speaker":cue.speaker_id,"speaker_name":cue.speaker_label,"text":LanguageSettings.story_text(cue,"마왕"),"v130r_text":true})
		game._onboarding_begin_dialogue(lines,"management","")
		await frames(15)
		# ApprovedPlacementView.show_battle_result calls this AFTER settle_result.
		BattleUI.prepare_result_controls(game.ui_layer); await frames(20)
		game._onboarding_advance_dialogue(); await frames(12)
		expect(game.story_presenter.source_text.begins_with("정확히는"),"same authored DAY1 Bati cue")
		check_surface("day1_bati"); await capture("day1_bati")
		for i in 200:
			if game.onboarding_dialogue_queue.is_empty(): break
			check_surface("day1_"+str(game.onboarding_dialogue_index)+"_"+str(game.story_presenter.page_index))
			game._onboarding_advance_dialogue(); await frames(3)

func localized(row: Dictionary) -> String:
	var raw: String=row.text
	if row.key=="text_key": raw=LanguageSettings.text(raw)
	elif row.key=="text_ko" and LanguageSettings.localized_story_catalogs.get(LanguageSettings.locale,{}).get("cues",{}).has(row.id):
		raw=str(LanguageSettings.localized_story_catalogs[LanguageSettings.locale].cues[row.id])
	elif str(row.locale)=="": raw=LanguageSettings.ui_text(raw)
	for token in ["{{player_name}}","{name}","{player_name}","{player}","{darklord_name}","<PLAYER_NAME>"]:
		raw=raw.replace(token,"W".repeat(12))
	return raw

func press(id: String) -> void:
	var button := game.ui_layer.find_child(id,true,false) as BaseButton
	expect(button!=null and not button.disabled,"natural clickable "+id)
	if button!=null and not button.disabled: button.pressed.emit()
	await frames()

func dialogues() -> void:
	for i in 300:
		if game.current_screen!="dialogue": return
		if game.story_director.is_active(): game._story_advance_dialogue()
		else: game._onboarding_advance_dialogue()
		await frames(2)
	expect(false,"natural dialogue completes")

func natural_day1() -> void:
	# Genuine new game and battle in this test's isolated user directory only.
	game.set_process(true); game.set_physics_process(true)
	game.start_flow.set_process(true)
	await press("TitleStartButton"); await press("CampaignNewGameButton")
	await press("Difficulty_normal"); await press("DifficultyStartButton")
	for i in 7: await press("PrologueNext")
	await press("NamingNext"); await press("NamingNext")
	game.onboarding_name_input.text="마왕"; game._onboarding_name_changed("마왕")
	await press("ConfirmNameButton"); await dialogues(); await frames(12)
	for i in 300:
		if game.current_screen=="management" and game.start_flow.intro_complete: break
		if game.current_screen=="dialogue": await dialogues()
		await frames(2)
	var view: Node=game.ui_layer.get_node_or_null("ApprovedMapManagement")
	expect(view!=null and GameState.day==1,"natural fresh DAY1")
	if view==null: return
	game.start_flow.advance_guide(); await frames()
	view.monster_ui.set_mode("place"); await frames()
	var ids: Array=[]
	for id in view.monster_ui.members:
		if view.monster_ui.members[id].species_id in ["slime","goblin","imp"]: ids.append(id)
	var assignments: Dictionary=view.Monsters.auto_place(view.placement,view.monster_ui.members,ids,view.monster_ui.food_income)
	for id in assignments: expect(view.monster_ui.apply_drop(id,assignments[id]),"natural deploy "+str(id))
	await frames(8) # Let the real guide observe all three drops before starting.
	print("0181_NATURAL_READY ",JSON.stringify({"assignments":view.monster_ui.assignments,"guide":game.start_flow.guide_step,"intro":game.start_flow.intro_complete,"readiness":game._management_start_state(true)}))
	view.start_battle(); await dialogues(); await frames(10)
	for i in 300:
		var active: Node=game.ui_layer.get_node_or_null("ApprovedMapManagement")
		if active!=null and active.battle!=null: break
		if game.current_screen=="dialogue": await dialogues()
		await frames(2)
	view=game.ui_layer.get_node_or_null("ApprovedMapManagement")
	expect(view!=null and view.battle!=null,"natural battle started")
	if view==null or view.battle==null: print("0181_NATURAL_BLOCK ",JSON.stringify({"screen":game.current_screen,"day":GameState.day,"guide":game.start_flow.guide_step,"queue":game.onboarding_dialogue_queue,"story":game.story_director.current_scene_id}))
	if view==null or view.battle==null: return
	await press("StartGuideNext")
	var battle=view.battle
	view.set_physics_process(false)
	for i in 18000:
		if not battle.running: break
		battle.physics_process(1.0/60)
		for unit in game.monster_units+game.enemy_units:
			if is_instance_valid(unit): unit.set_physics_process(false); unit._physics_process(1.0/60)
		if i%120==0: await frames(1)
	expect(not battle.running and battle.last_result.get("win",false),"natural DAY1 win")
	for i in 300:
		if game.ui_layer.get_node_or_null("FoodSettlementPanel")!=null: break
		await frames(1)
	var found := false
	for i in 200:
		if game.current_screen!="dialogue": break
		await frames(8)
		check_surface("natural_day1_"+str(i))
		if not found and game.story_presenter.page_body.text.begins_with("정확히는"):
			found=true; await capture("natural_day1_bati")
		if game.story_director.is_active(): game._story_advance_dialogue()
		else: game._onboarding_advance_dialogue()
		await frames(3)
	expect(found,"natural DAY1 reaches reported Bati cue")
	rows.append({"id":"natural_day1","found_bati":found,"result":battle.last_result,"day_after":GameState.day})
	game.start_flow.set_process(false)

func matrix() -> void:
	var corpus: Array=JSON.parse_string(FileAccess.get_file_as_string(corpus_path))
	for language in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(language,false)
		var texts: Dictionary={}
		var names: Dictionary={}
		for row in corpus:
			if str(row.locale)!="" and str(row.locale).to_lower()!=language.to_lower(): continue
			texts[localized(row)]=true
			if row.key in ["speaker_label","speaker_name"]: names[localized(row)]=true
		for name_text in ["W".repeat(12),"힣".repeat(12),"龘".repeat(12)]: names[name_text]=true
		for scale_value in [1.0,1.15,1.3]:
			UISettings.set_text_scale(scale_value,false)
			for combat in [false,true]:
				game._onboarding_begin_dialogue([{"speaker":"CHR_BATI","text":"Sample","v130r_text":true}],"management","")
				if combat:
					var overlay: Control=game._onboarding_screen_panel(Color.TRANSPARENT)
					game.story_presenter._build_shared_frame(overlay,"CHR_BATI","W".repeat(12),"dry","Sample",true,false)
				BattleUI.prepare_result_controls(game.ui_layer); await frames(24)
				var presenter = game.story_presenter
				var body: RichTextLabel=presenter.page_body
				check_surface(language+str(scale_value)+str(combat))
				var speaker: Label=presenter.speaker_label
				for name_text in names:
					speaker.text=name_text
					var needed:=Layout.label_height(speaker,speaker.size.x)
					expect(needed<=speaker.size.y+2,language+": full speaker name "+name_text)
				var count := 0; var page_count := 0; var worst_height := 0
				for text in texts:
					# Production paginator + actual RichTextLabel after final decoration.
					var parts := Layout.pages(text,body.get_theme_font("normal_font"),body.get_theme_font_size("normal_font_size"),body.size,6)
					expect("".join(parts)==text,language+": lossless source")
					for part in parts:
						body.text=part.strip_edges()
						var height := body.get_content_height()
						worst_height=maxi(worst_height,height); page_count+=1
						expect(height<=body.size.y+1,language+": content height "+text.left(40))
						# Visible-line count is cached until draw; querying it between
						# text assignments measures the previous frame. Actual shaped
						# content bounds are synchronous. Sample frames above also
						# check the drawn visible-line count after awaiting rendering.
						expect(body.get_content_width()<=body.size.x+1,language+": content width "+text.left(40))
					count+=1
					if count%500==0: await frames(1)
				rows.append({"locale":language,"scale":scale_value,"combat":combat,"unique_texts":count,"pages":page_count,"worst_height":worst_height,"available_height":body.size.y})
				print("0181_MATRIX ",language," ",scale_value," combat=",combat," texts=",count," failures=",failures.size())
			await auxiliary(language)

func auxiliary(language: String) -> void:
	# Real guide/receipt/toast factories at every language and size preset.
	game.start_flow.fresh=false; game.start_flow.intro_complete=true
	game._set_screen("management",false); await frames(12)
	var view: Node=game.ui_layer.get_node_or_null("ApprovedMapManagement")
	if view!=null:
		view.set_process(false); game.start_flow.set_process(false)
		game.start_flow.replaying=true
		game.start_flow.guide_step=1
		game.start_flow.show_guide(view,"0181",game.start_flow.text("guide_1"),Rect2(42,180,720,290),Callable())
		await frames(12)
		# HUDFactory registers StartGuideText as a target ID, not a node name.
		var guide_nodes: Array=game.start_flow.guide.find_children("*","RichTextLabel",true,false) if is_instance_valid(game.start_flow.guide) else []
		var guide: RichTextLabel=null if guide_nodes.is_empty() else guide_nodes[0]
		expect(guide!=null,language+": real guide exists")
		if guide!=null:
			var inner: Rect2=guide.get_parent().get_global_rect().grow_individual(-50,-24,-50,-24)
			expect(inner.grow(1).encloses(guide.get_global_rect()),language+": real tutorial frame inset")
			expect(guide.get_content_height()<=guide.size.y+1 or guide.scroll_active,language+": complete tutorial accessible")
		game.start_flow.clear_guide()
		game.start_flow.guide_step=5
		game.start_flow.replaying=false
	var food=preload("res://scripts/systems/MonsterFoodService.gd")
	game.result_summary["food_ledger"]=food.settle(30,1,food.COSTS.keys(),food.fresh()).ledger
	BattleUI.food_result_panel(game); await frames()
	var receipt: Node=game.ui_layer.get_node("FoodSettlementPanel")
	receipt.toggle_details(); await frames()
	expect(receipt.detail.get_global_rect().grow_individual(-34,-24,-34,-24).encloses(receipt.body.get_global_rect()),language+": real settlement inset")
	expect(receipt.body.scroll_active,language+": complete receipt scrollable")
	receipt.close_details()
	var toast=load("res://scripts/achievements/AchievementToast.gd").new()
	add_child(toast); toast.setup(AchievementService); toast.set_process(false)
	for achievement in AchievementService.catalog.achievements:
		toast.queue.append(str(achievement.api_name)); toast.show_next()
		await frames(1)
		var label: Label=toast.current.get_child(3)
		expect(toast.current.get_global_rect().grow_individual(-50,-24,-50,-24).grow(1).encloses(label.get_global_rect()),language+": real achievement inset "+achievement.api_name)
		expect(label.get_visible_line_count()==label.get_line_count(),language+": complete achievement "+achievement.api_name)
		toast.current.free(); toast.current=null
	toast.queue_free(); await frames()

func run() -> void:
	var storage:=OS.get_user_data_dir().replace("\\","/")
	var isolated:=storage.contains("/com.dklee.mawangcastle.qa0181/") if OS.get_name()=="Android" else (storage.contains("/tmp/") and storage.contains("/profiles/"))
	if not isolated:
		push_error("0181 requires the dedicated QA package/profile; player storage is forbidden")
		get_tree().quit(2); return
	phase=str(ProjectSettings.get_setting("debug/0181_phase","before"))
	natural=bool(ProjectSettings.get_setting("debug/0181_natural",false))
	if OS.get_name()=="Android": corpus_path="res://scripts/qa/corpus.json"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("phase="): phase=arg.trim_prefix("phase=")
		if arg.begins_with("out="): output=arg.trim_prefix("out=").trim_suffix("/")+"/"
		if arg=="capture-only": capture_only=true
		if arg=="natural": natural=true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	game=load("res://scenes/game/GameRoot.tscn").instantiate()
	game.campaign_save_enabled=false; game.campaign_auxiliary_save_enabled=false
	game.campaign_save_v5_enabled=false; game.campaign_save_v6_enabled=false
	add_child(game); await frames(12)
	game.set_process(false); game.set_physics_process(false); game.start_flow.set_process(false)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("size=") and OS.get_name()!="Android":
			var size_arg:=arg.trim_prefix("size=").split("x")
			DisplayServer.window_set_size(Vector2i(int(size_arg[0]),int(size_arg[1]))); await frames()
	LanguageSettings.set_locale("ko",false); UISettings.set_text_scale(1.0,false)
	GameState.player_name="마왕"
	if natural:
		await natural_day1()
		game.set_process(false); game.set_physics_process(false)
		game.start_flow.set_process(false)
		print("0181_NATURAL ",JSON.stringify({"failures":failures,"rows":rows}))
	await day1()
	if not capture_only: await matrix()
	var result := {"phase":phase,"os":OS.get_name(),"window":str(DisplayServer.window_get_size()),"dpi":DisplayServer.screen_get_dpi(),"checks":checks,"failures":failures,"rows":rows}
	FileAccess.open(output+"result.json",FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
	print("0181_RESULT checks=",checks," failures=",failures.size())
	game.campaign_autosave_pending=false; game._shutdown_audio_for_exit(); game.queue_free(); await frames(5)
	get_tree().quit(0 if failures.is_empty() else 1)
