extends Node
## Targeted smoke using production UI actions in an isolated QA profile.
var game: Node
var checks := 0
var failures := []
var out := "user://0180/"
var natural_day1 := false

func _ready() -> void: run.call_deferred()
func frames(n: int = 5) -> void:
	for i in n: await get_tree().process_frame
func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message); push_error(message)
func press(id: String) -> void:
	var button := game.ui_layer.find_child(id,true,false) as BaseButton
	expect(button!=null and not button.disabled,"clickable "+id)
	if button!=null and not button.disabled: button.pressed.emit()
	await frames()
func dialogues() -> void:
	for i in 240:
		await frames(2)
		if game.current_screen!="dialogue": return
		if game.story_director.is_active(): game._story_advance_dialogue()
		else: game._onboarding_advance_dialogue()
	expect(false,"dialogue completes")
func capture(id: String) -> void:
	await frames(); await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	var factor := minf(1,960.0/maxi(picture.get_width(),picture.get_height()))
	picture.resize(roundi(picture.get_width()*factor),roundi(picture.get_height()*factor),Image.INTERPOLATE_LANCZOS)
	picture.save_png(out+id+".png")
	if OS.get_name()=="Android":
		FileAccess.open(out+"capture_ready.json",FileAccess.WRITE).store_string(JSON.stringify({"id":id}))
		for i in 200:
			if FileAccess.file_exists(out+"capture_done_"+id): break
			await get_tree().create_timer(.05).timeout
func run() -> void:
	if not OS.get_user_data_dir().contains("0180"):
		push_error("0180 isolated QA profile required"); get_tree().quit(2); return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="): out = arg.trim_prefix("out=").trim_suffix("/")+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	LanguageSettings.set_locale("ko",false)
	game = load("res://scenes/game/GameRoot.tscn").instantiate()
	game.campaign_save_enabled = false; game.campaign_auxiliary_save_enabled = false
	game.campaign_save_v5_enabled = false; game.campaign_save_v6_enabled = false
	add_child(game); await frames(10)
	expect(str(ProjectSettings.get_setting("application/config/version"))=="1.3.3","runtime version 1.3.3")
	expect(str(ProjectSettings.get_setting("application/config/icon"))=="res://assets/branding/app_icon.png","separate app icon")
	await capture("title")
	FileAccess.open(out+"native_capture_ready",FileAccess.WRITE).store_string("title")
	await get_tree().create_timer(12).timeout
	await press("TitleStartButton"); await press("CampaignNewGameButton")
	await press("Difficulty_normal"); await press("DifficultyStartButton")
	expect(game.current_screen=="prologue","new game starts prologue")
	for i in 7: await press("PrologueNext")
	await press("NamingNext"); await press("NamingNext")
	game.onboarding_name_input.text = "QA0180"; game._onboarding_name_changed("QA0180")
	await press("ConfirmNameButton"); await dialogues(); await frames(12)
	for i in 300:
		if game.current_screen=="management" and game.start_flow.intro_complete: break
		if game.current_screen=="dialogue": await dialogues()
		await frames(2)
	var view: Node = game.ui_layer.get_node_or_null("ApprovedMapManagement")
	expect(view!=null and GameState.day==1,"fresh DAY1 management")
	game.start_flow.advance_guide(); await frames()
	view.monster_ui.set_mode("place"); await frames()
	var ids: Array = []
	for id in view.monster_ui.members:
		if view.monster_ui.members[id].species_id in ["slime","goblin","imp"]: ids.append(id)
	var assignments: Dictionary = view.Monsters.auto_place(view.placement,view.monster_ui.members,ids,view.monster_ui.food_income)
	for id in assignments: expect(view.monster_ui.apply_drop(id,assignments[id]),"manual drop "+str(id))
	expect(view.monster_ui.assignments.size()==3,"three DAY1 companions manually deployed")
	print("0180_BEFORE_BATTLE ",JSON.stringify({"guide":game.start_flow.guide_step,"intro":game.start_flow.intro_complete,"assignments":view.monster_ui.assignments,"readiness":game._management_start_state(true)}))
	await frames(); view.start_battle(); await dialogues(); await frames(10)
	for i in 300:
		var active: Node = game.ui_layer.get_node_or_null("ApprovedMapManagement")
		if active!=null and active.battle!=null: break
		if game.current_screen=="dialogue": await dialogues()
		await frames(2)
	view = game.ui_layer.get_node_or_null("ApprovedMapManagement")
	expect(view!=null and view.battle!=null,"DAY1 battle starts")
	if view!=null and view.battle!=null:
		await press("StartGuideNext")
		await capture("battle")
		var battle = view.battle
		view.set_physics_process(false)
		for i in 18000:
			if not battle.running: break
			battle.physics_process(1.0/60)
			for unit in game.monster_units+game.enemy_units:
				if is_instance_valid(unit): unit.set_physics_process(false); unit._physics_process(1.0/60)
			if i%120==0: await frames(1)
		expect(not battle.running,"DAY1 reaches natural outcome")
		natural_day1 = not battle.running
		print("0180_NATURAL_RESULT ",battle.last_result)
		# Victory effects finish asynchronously before the real receipt appears.
		# Test the receipt while the post-battle dialogue is still on screen.
		for i in 300:
			if game.ui_layer.get_node_or_null("FoodSettlementPanel")!=null: break
			await frames(1)
		var food: Node = game.ui_layer.get_node_or_null("FoodSettlementPanel")
		expect(food!=null,"settlement panel exists")
		if food!=null:
			food.receipt.pressed.emit(); await frames()
			expect(food.expanded and food.detail.visible,"settlement button opens details")
		await capture("settlement")
		if food!=null: food.close_details()
	game._open_settings_screen(); game._select_settings_category("display"); await frames()
	var option: OptionButton = game.ui_layer.find_child("TextSizePresetOption",true,false)
	expect(option!=null and option.item_count==3,"text size menu has 3 options")
	if option!=null:
		option.get_popup().id_pressed.emit(2); await frames()
		expect(is_equal_approx(UISettings.text_scale,1.3),"extra large selected through UI")
		await capture("settings")
		game._apply_settings_changes(); await frames()
		UISettings.set_text_scale(1.0,false); UISettings._load_settings()
		expect(is_equal_approx(UISettings.text_scale,1.3) and not game.settings_write_failed,"text size persists in QA profile")
	var result := {"checks":checks,"failures":failures,"os":OS.get_name(),"version":ProjectSettings.get_setting("application/config/version"),"natural_day1":natural_day1}
	FileAccess.open(out+"result.json",FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
	print("0180_RESULT ",JSON.stringify(result))
	game.campaign_autosave_pending = false; game._shutdown_audio_for_exit(); game.queue_free(); await frames()
	get_tree().quit(0 if failures.is_empty() else 1)
