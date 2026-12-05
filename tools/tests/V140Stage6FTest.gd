extends "res://tools/tests/V140Stage6UITest.gd"
## Real GUI hit-testing, including the visible card body and overwrite route.
var input_cases: Array=[]
class ButtonSoundSpy extends RefCounted:
	var events: Array=[]
	func play_event(id: String, _volume: float, _category: String, _priority: int, _group: String, _instance: String) -> Dictionary:
		events.append(id);return {"accepted":true}

func run() -> void:
	for flag in ["1","2","5","6","7","10"]:ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn();game.set_process(false);game.set_physics_process(false);game.start_flow.set_process(false)
	use_paths("user://stage6f_input/")
	quiet_new_game()
	var languages: Array=["ko","en","zh_CN"]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("language="):languages=[arg.trim_prefix("language=")]
	for locale in languages:
		for scale_value in [1.0,1.15,1.3]:
			LanguageSettings.set_locale(locale,false);UISettings.set_text_scale(scale_value,false)
			for saved in [false,true]:
				for id in Difficulty.IDS:
					for touch in [false,true]:
						for slot in ["header","description","features","bottom"]:
							await check_card_input(locale,scale_value,id,touch,slot,saved)
							if not failures.is_empty():
								write_json("res://tmp/stage6f/input.json",{"checks":checks,"failures":failures,"cases":input_cases})
								get_tree().quit(1);return
			print("STAGE6F_INPUT ",locale," ",scale_value," cases=",input_cases.size())
	await check_card_navigation()
	await check_texture_audio()
	await release()
	write_json("res://tmp/stage6f/input.json",{"checks":checks,"failures":failures,"cases":input_cases})
	print("V140_STAGE6F checks=",checks," failures=",failures.size()," input_cases=",input_cases.size())
	get_tree().quit(0 if failures.is_empty() else 1)

func point_event(point: Vector2, touch: bool, emulate: bool=true) -> void:
	var motion:=InputEventMouseMotion.new();motion.position=point;motion.global_position=point;get_viewport().push_input(motion,true)
	for pressed in [true,false]:
		if touch:
			var event:=InputEventScreenTouch.new();event.position=point;event.index=0;event.pressed=pressed
			get_viewport().push_input(event,true)
		# Native buttons use Godot's OS mouse-from-touch adapter. Viewport injection
		# bypasses that adapter, so reproduce it for buttons, never for card bodies.
		if not touch or emulate:
			var mouse:=InputEventMouseButton.new();mouse.position=point;mouse.global_position=point
			mouse.button_index=MOUSE_BUTTON_LEFT;mouse.pressed=pressed;mouse.device=-1 if touch else 0
			get_viewport().push_input(mouse,true)
	await settle(2)

func click_control(control: Control, touch: bool=false) -> void:
	await point_event(control.get_global_transform_with_canvas()*(control.size/2),touch)

func check_card_input(locale: String, scale_value: float, id: String, touch: bool, slot: String, saved: bool) -> void:
	game.campaign_save_enabled=true;game.pending_title_reset_mode="";game._delete_campaign_save()
	game.story_director.cancel_active_scene();game.onboarding_dialogue_queue.clear()
	game.onboarding_enabled=false;game.tutorial_gate_enabled=false;game.tutorial_manager.active=false;game.story_feature_enabled=false
	game.set_process(false);game.set_physics_process(false);game.start_flow.set_process(false)
	if saved:
		GameState.onboarding_complete=true;GameState.player_name="InputFixture"
		game.start_flow.fresh=false;game.start_flow.intro_complete=true
		game._set_screen("management",false)
		game._schedule_campaign_autosave("management")
		expect(game._flush_campaign_autosave(),"actual existing save fixture")
	game.start_flow.open_difficulty();await settle(2)
	game.start_flow.select_difficulty("normal" if id=="easy" else "easy")
	var card: Control=game.ui_layer.find_child("DifficultyCard_"+id,true,false)
	var local: Vector2={"header":Vector2(192,76),"description":Vector2(192,192),"features":Vector2(192,350),"bottom":Vector2(192,502)}[slot]
	await point_event(card.get_global_transform_with_canvas()*local,touch,slot=="header")
	var context: String=str([locale,scale_value,id,touch,slot,saved])
	expect(game.start_flow.selected_difficulty==id,"card actual input "+context)
	var style: StyleBoxFlat=card.get_theme_stylebox("panel")
	expect(style.border_width_left==3 and card.scale.x>1,"selected card keeps gold border and scale "+context)
	await click_control(game.ui_layer.find_child("DifficultyStartButton",true,false),touch)
	if saved:
		var confirm: Control=game.ui_layer.find_child("TitleResetConfirmButton",true,false)
		expect(confirm!=null,"existing save opens overwrite confirmation "+context)
		if confirm!=null:await click_control(confirm,touch)
	expect(GameState.difficulty==id and game.current_screen=="prologue","actual start retains chosen difficulty "+context)
	input_cases.append({"locale":locale,"scale":scale_value,"id":id,"touch":touch,"slot":slot,"overwrite":saved,"started":GameState.difficulty})

func check_card_navigation() -> void:
	game._delete_campaign_save();game.start_flow.open_difficulty();await settle(2)
	var normal: Button=game.ui_layer.find_child("Difficulty_normal",true,false)
	var hard: Button=game.ui_layer.find_child("Difficulty_hard",true,false)
	normal.grab_focus()
	for pressed in [true,false]:
		var key:=InputEventKey.new();key.keycode=KEY_RIGHT;key.pressed=pressed;get_viewport().push_input(key,true)
	await settle(2)
	expect(get_viewport().gui_get_focus_owner()==hard,"keyboard right reaches hard card header")
	for pressed in [true,false]:
		var key:=InputEventKey.new();key.keycode=KEY_ENTER;key.pressed=pressed;get_viewport().push_input(key,true)
	await settle(2);expect(game.start_flow.selected_difficulty=="hard","keyboard confirm selects hard")
	normal.grab_focus();await push_pad(JOY_BUTTON_DPAD_LEFT)
	var easy: Button=game.ui_layer.find_child("Difficulty_easy",true,false)
	expect(get_viewport().gui_get_focus_owner()==easy,"pad left reaches easy card header")
	await push_pad(JOY_BUTTON_A);expect(game.start_flow.selected_difficulty=="easy","pad confirm selects easy")
	var primary:=0
	for button in game.ui_layer.find_children("*","BaseButton",true,false):
		if button.is_visible_in_tree() and button.get_meta("design_primary",false):primary+=1
	expect(primary==1,"difficulty start remains sole primary button")
	var card: Control=game.ui_layer.find_child("DifficultyCard_hard",true,false)
	var idle: Color=card.get_theme_stylebox("panel").bg_color
	var motion:=InputEventMouseMotion.new();motion.position=card.get_global_transform_with_canvas()*Vector2(192,350);motion.global_position=motion.position;get_viewport().push_input(motion,true)
	await settle(2)
	expect(card.get_theme_stylebox("panel").bg_color!=idle and card.mouse_default_cursor_shape==Control.CURSOR_POINTING_HAND,"card body hover visibly invites clicking")

func check_texture_audio() -> void:
	game._set_screen("title",false);await settle(2)
	# Exercise the connected pressed callback on the same readable TextureButton
	# class used by the real desktop picture controls, with an actual mouse hit.
	var texture_button:=preload("res://scripts/ui/ReadableTooltipTextureButton.gd").new()
	texture_button.name="Stage6FTextureAudio";texture_button.position=Vector2(40,40)
	texture_button.texture_normal=load("res://assets/ui/uiux/obsidian_button.png")
	texture_button.ignore_texture_size=true;texture_button.size=Vector2(240,100)
	game.ui_layer.add_child(texture_button)
	game._wire_ui_audio_node(texture_button)
	var presses: Array=[];texture_button.pressed.connect(func():presses.append(true))
	var original=game.audio_director
	var spy:=ButtonSoundSpy.new();game.audio_director=spy
	for row in [["","legacy","default","click"],["Back","legacy","default","cancel"],["Confirm","primary","default","confirm"],["","danger","default","danger"],["","legacy","error","fail"],["","tactical","selected","select"]]:
		texture_button.tooltip_text=row[0];texture_button.set_meta("ui_button_grade",row[1]);texture_button.set_meta("ui_semantic_state",row[2])
		await click_control(texture_button)
		expect(not spy.events.is_empty() and spy.events[-1]=="ui."+row[3],"TextureButton preserves sound classification "+row[3])
	game.audio_director=original
	expect(presses.size()==6,"actual TextureButton presses run audio callback without text access")
	texture_button.queue_free()
