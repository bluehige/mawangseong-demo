extends "res://scripts/qa/Android0172Base.gd"
## Device probe: all storage is redirected by the staging builder before startup.
var cycles: Array = []
var flicker := {"frames":0,"alive_samples":0,"hidden":0,"alpha_zero":0,"missing_frames":0,"uv_mismatch":0,"white_flash":0}
var baseline := false
var dialogue_results: Array = []
class ResultRoot:
	extends Node
	var effect_root: Node2D
class ResultView:
	extends Control
	var settled := false
	func show_battle_result(_win: bool, _reason: String) -> void: settled = true

func result_cleanup_check() -> void:
	if not UISettings.is_mobile_input(): return
	# Exercise the real deferred result boundary with a minimal view receiver.
	var owner := ResultRoot.new(); add_child(owner)
	var receiver := ResultView.new(); owner.add_child(receiver)
	owner.effect_root = Node2D.new(); receiver.add_child(owner.effect_root)
	var controller = load("res://scripts/game/ApprovedBattleController.gd").new()
	controller.root = owner; controller.view = receiver; controller.effects_home = owner
	controller.skill_cutins.setup(owner)
	controller.call_deferred_result(true,"cleanup probe")
	await frames(5)
	check(receiver.settled and controller.skill_cutins.layer==null and owner.find_children("*","CanvasLayer",true,false).is_empty(),"normal result releases cutin canvas")
	owner.queue_free(); await frames(3)

func finish_battle() -> void:
	super.finish_battle()
	# The inherited fixture normally resets synchronously. Clean-state sampling
	# yields frames; do not let the restored legacy controller tick a stale HUD.
	game.current_screen = "management"

func checkpoint(id: String) -> void:
	if OS.get_name()=="Android":
		await super.checkpoint(id)
	else:
		if id in ["record_end","dialogue_ko"]: await capture("windows_"+id)
		await frames(3)

func coverage_check() -> void:
	var unit: Node = game.monster_units[0]
	var frameset: SpriteFrames = unit.sprite.sprite_frames
	var old: AtlasTexture = frameset.get_frame_texture("idle_down",0)
	var changed: Texture2D = frameset.get_frame_texture("attack_down",mini(1,frameset.get_frame_count("attack_down")-1))
	var viewport := SubViewport.new()
	viewport.size = Vector2i(160,160); viewport.transparent_bg = true; viewport.disable_3d = true
	viewport.world_2d = World2D.new(); add_child(viewport)
	var actor := Sprite2D.new(); actor.texture = changed
	actor.position = Vector2(80,80); actor.scale = Vector2.ONE*140.0/maxf(changed.get_width(),changed.get_height())
	viewport.add_child(actor)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await RenderingServer.frame_post_draw
	var reference := alpha_pixels(viewport.get_texture().get_image())
	var material: ShaderMaterial = unit.sprite.material.duplicate()
	material.set_shader_parameter("chroma_key",false)
	material.set_shader_parameter("actor_texture",old.atlas)
	var uv := Rect2(old.region.position/old.atlas.get_size(),old.region.size/old.atlas.get_size())
	material.set_shader_parameter("frame_uv",Vector4(uv.position.x,uv.position.y,uv.end.x,uv.end.y))
	actor.material = material
	await frames(2); await RenderingServer.frame_post_draw
	var actual := alpha_pixels(viewport.get_texture().get_image())
	write_json("coverage.json",{"native_pixels":reference,"stale_frame_pixels":actual,"live_actor_alpha":false if baseline else material.get_shader_parameter("live_actor_alpha"),"baseline":baseline})
	if not baseline and UISettings.is_mobile_input(): check(reference>0 and actual>=reference*.98,"native alpha survives stale atlas uniform")
	viewport.queue_free(); await frames(3)

func alpha_pixels(image: Image) -> int:
	image.convert(Image.FORMAT_RGBA8)
	var pixels := image.get_data()
	var count := 0
	for index in range(3,pixels.size(),4):
		if pixels[index]>24: count += 1
	return count

func silhouette_cache_check() -> void:
	if not UISettings.is_mobile_input(): return
	var unit: Node = game.monster_units[0]
	var world: Node2D = view().world
	var old_position: Vector2 = unit.position
	var old_camera: Vector2 = world.position
	unit.update_silhouette()
	var material: ShaderMaterial = unit.silhouette.material
	var before := [material.get_shader_parameter("foot_depth"),material.get_shader_parameter("map_x"),material.get_shader_parameter("map_y")]
	unit.update_silhouette()
	var same := before==[material.get_shader_parameter("foot_depth"),material.get_shader_parameter("map_x"),material.get_shader_parameter("map_y")]
	unit.position.y += 2.0; world.position += Vector2(3,4)
	unit.update_silhouette()
	var inverse := world.global_transform.affine_inverse()
	check(is_equal_approx(float(material.get_shader_parameter("foot_depth")),float(unit.Presentation.depth(unit.position))),"silhouette cache follows actor depth")
	check(material.get_shader_parameter("map_x")==Vector3(inverse.x.x,inverse.y.x,inverse.origin.x) and material.get_shader_parameter("map_y")==Vector3(inverse.x.y,inverse.y.y,inverse.origin.y),"silhouette cache follows camera transform")
	unit.position = old_position; world.position = old_camera; unit.update_silhouette()
	check(same and before==[material.get_shader_parameter("foot_depth"),material.get_shader_parameter("map_x"),material.get_shader_parameter("map_y")],"silhouette repeated sync and restoration preserve values")

func check(ok: bool, id: String) -> void:
	dialogue_results.append({"id":id,"ok":ok})
	if not ok: failures.append(id)
	write_json("dialogue_checks.json",dialogue_results)

func dialogue_state() -> Dictionary:
	var presenter = game.story_presenter
	return {"index":game.onboarding_dialogue_index,"page":presenter.page_index,"characters":presenter.page_body.visible_characters,"text":presenter.page_body.text,"body":str(presenter.page_body.get_global_rect()),"font":presenter.page_body.get_theme_font_size("normal_font_size"),"next":str(presenter.next_button.get_global_rect()),"auto":presenter.legacy_auto_enabled}

func input_checkpoint(id: String, point: Vector2 = Vector2(220,430), kind: String = "tap") -> void:
	write_json("input.json",{"id":id,"point":[point.x,point.y],"kind":kind,"state":dialogue_state()})
	if OS.get_name()=="Android": await checkpoint(id)
	else:
		var press := InputEventScreenTouch.new(); press.index = 0; press.position = point; press.pressed = true
		get_viewport().push_input(press,true); await frames(2)
		if kind in ["hold","drag"]: await get_tree().create_timer(.65).timeout
		if kind=="drag":
			var drag := InputEventScreenDrag.new(); drag.index = 0; drag.position = point+Vector2(180,0)
			get_viewport().push_input(drag,true); await frames(2)
		var release := InputEventScreenTouch.new(); release.index = 0; release.position = point+Vector2(180,0) if kind=="drag" else point; release.pressed = false
		get_viewport().push_input(release,true)
	await frames(12)

func touch_tests() -> void:
	var presenter = game.story_presenter
	var initial: int = game.onboarding_dialogue_index
	presenter.page_body.visible_characters = 3
	await input_checkpoint("tap_reveal")
	check(presenter.page_body.visible_characters==-1 and game.onboarding_dialogue_index==initial,"typing tap reveals only")
	await input_checkpoint("tap_next")
	check(game.onboarding_dialogue_index==initial+1,"background tap advances once")
	var index: int = game.onboarding_dialogue_index
	await input_checkpoint("tap_hold",Vector2(220,430),"hold")
	check(game.onboarding_dialogue_index==index,"hold does not advance")
	await input_checkpoint("tap_drag",Vector2(220,430),"drag")
	check(game.onboarding_dialogue_index==index,"drag does not advance")
	var auto: Control = game.ui_layer.find_child("LegacyStoryAutoButton",true,false)
	await input_checkpoint("tap_auto",auto.get_global_rect().get_center())
	check(presenter.legacy_auto_enabled and game.onboarding_dialogue_index==index,"auto button toggles without advancing")
	presenter.legacy_auto_enabled = false
	var log_button: Control = game.ui_layer.find_child("DialogueBacklogButton",true,false)
	await input_checkpoint("tap_log",log_button.get_global_rect().get_center())
	check(game.continuity.backlog_open and game.onboarding_dialogue_index==index,"log opens without advancing")
	game.continuity.close_backlog(); await frames(5)
	var menu: Control = game.ui_layer.find_child("DialogueMenuButton",true,false)
	await input_checkpoint("tap_menu",menu.get_global_rect().get_center())
	check(game.pause_menu_open and game.onboarding_dialogue_index==index,"menu opens without advancing")
	game._close_pause_menu(); await frames(6)
	var choice := Button.new(); choice.text = "Choice"; choice.position = Vector2(120,180); choice.size = Vector2(220,90)
	var selected := [0]
	choice.pressed.connect(func(): selected[0]+=1)
	presenter.frame_parent.add_child(choice); await frames(4)
	await input_checkpoint("tap_choice",choice.get_global_rect().get_center())
	check(selected[0]==1 and game.onboarding_dialogue_index==index,"choice button acts without advancing")
	choice.queue_free(); await frames(3)
	await input_checkpoint("tap_nextbutton",presenter.next_button.get_global_rect().get_center())
	check(game.onboarding_dialogue_index==index+1,"next button advances exactly once")
	game.campaign_cycle_index = 2; game._story_refresh_dialogue_ui(); await frames(6)
	var skip: Control = game.ui_layer.find_child("LegacyStorySkipButton",true,false)
	await input_checkpoint("tap_skip",skip.get_global_rect().get_center())
	check(game.onboarding_dialogue_queue.is_empty(),"skip button completes its own action")

func telemetry(id: String) -> Dictionary:
	var counts := {"nodes":get_tree().get_node_count(),"particles":0,"projectiles":0,"labels":0,"audio":0,"effects":game.effect_root.get_child_count(),"simulation_roots":game.unit_root.get_child_count(),"tweens":get_tree().get_processed_tweens().size(),"static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),"vram_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"orphans":Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),"id":id,"classes":{}}
	counts.process_ms = Performance.get_monitor(Performance.TIME_PROCESS)*1000.0
	counts.physics_ms = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0
	for node in get_tree().root.find_children("*","Node",true,false):
		var kind := node.get_class()
		counts.classes[kind] = int(counts.classes.get(kind,0))+1
		if node is GPUParticles2D or node is CPUParticles2D: counts.particles += 1
		if node is Label or node is RichTextLabel: counts.labels += 1
		if node is AudioStreamPlayer or node is AudioStreamPlayer2D: counts.audio += 1
		if node is AnimatedSprite2D and node.name.to_lower().contains("projectile"): counts.projectiles += 1
	if view()!=null and view().battle!=null and view().battle.combat_effects!=null:
		counts.projectiles = view().battle.combat_effects.trails.size()
		counts.active_effects = view().battle.combat_effects.active_count()
	cycles.append(counts); write_json("cycles.json",cycles)
	return counts

func inspect_actors() -> void:
	flicker.frames += 1
	for unit in game.monster_units+game.enemy_units:
		if not is_instance_valid(unit) or not unit.is_alive(): continue
		flicker.alive_samples += 1
		if not unit.sprite.is_visible_in_tree() or not unit.map_visual.is_visible_in_tree(): flicker.hidden += 1
		if unit.sprite.modulate.a<=0.001 or unit.map_visual.modulate.a<=0.001: flicker.alpha_zero += 1
		var texture: Texture2D = unit.sprite.sprite_frames.get_frame_texture(unit.sprite.animation,unit.sprite.frame)
		if texture==null: flicker.missing_frames += 1; continue
		var material: ShaderMaterial = unit.sprite.material
		if material!=null and material.shader.resource_path.ends_with("v131_color_harmony.gdshader") and texture is AtlasTexture:
			var region := Rect2(texture.region.position/texture.atlas.get_size(),texture.region.size/texture.atlas.get_size())
			var expected := Vector4(region.position.x,region.position.y,region.end.x,region.end.y)
			if material.get_shader_parameter("frame_uv")!=expected: flicker.uv_mismatch += 1
		if unit.combat_feel!=null and unit.combat_feel.flash.visible: flicker.white_flash += 1

func active_sample(id: String, day: int, seconds: float, warmup: float = 4.0, inspect: bool = false) -> void:
	var wall_start := Time.get_ticks_usec()
	if warmup>0: await get_tree().create_timer(warmup).timeout
	var active_usec := 0
	var durations: Array[float] = []
	var calls: Array[float] = []
	var restarts := 0
	var cycle_start := Time.get_ticks_usec()
	var segment_seconds := 60.0 if inspect else 5.0 if day==1 else 15.0
	telemetry(id+"_start")
	var previous := Time.get_ticks_usec()
	while active_usec<int(seconds*1000000):
		var was_running: bool = view()!=null and view().battle!=null and view().battle.running
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		if was_running:
			active_usec += now-previous; durations.append(float(now-previous)/1000.0)
			calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		previous = now
		if inspect:
			await RenderingServer.frame_post_draw
			inspect_actors()
		if view()==null or view().battle==null or not view().battle.running or now-cycle_start>=int(segment_seconds*1000000):
			telemetry(id+"_live_%02d" % restarts)
			finish_battle(); await frames(4); telemetry(id+"_clean_%02d" % restarts)
			await enter_day(day)
			if not begin_battle(): failures.append(id+" restart failed"); break
			if warmup>0: await get_tree().create_timer(warmup).timeout
			restarts += 1; cycle_start = Time.get_ticks_usec()
			previous = Time.get_ticks_usec()
		if now-wall_start>int((seconds*2+120)*1000000): failures.append(id+" timeout"); break
	durations.sort(); calls.sort()
	var active_seconds := float(active_usec)/1000000
	rows.append({"id":id,"day":day,"frames":durations.size(),"seconds":active_seconds,"wall_seconds":float(Time.get_ticks_usec()-wall_start)/1000000,"restarts":restarts,"fps":durations.size()/maxf(.001,active_seconds),"frame_p95_ms":durations[mini(durations.size()-1,int(durations.size()*.95))] if not durations.is_empty() else 0,"draw_calls_median":calls[calls.size()/2] if not calls.is_empty() else 0,"static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),"vram_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)})
	write_json("samples.json",rows); write_json("flicker.json",flicker)
	if active_seconds<seconds: failures.append(id+" duration")

func paused_checkpoint(id: String) -> void:
	if view()!=null and view().battle!=null: view().battle.set_pause_state(true)
	await frames(3); await checkpoint(id)

func dialogue_checks() -> void:
	finish_battle()
	var localized := {"ko":"보상 정산 완료. 악명 +1, 골드 소량. 위엄은 장부상 무형자산입니다. 다음 방어 준비까지 확인하겠습니다.","en":"Rewards accounted for. Infamy +1 and a little gold. Your dignity remains an intangible asset in our ledger. We will prepare for the next defense.","zh_CN":"奖励结算完毕。恶名增加一点，金币少量。您的威严在账本上属于无形资产。我们将继续准备下一次防御。"}
	for locale in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(locale,false)
		game.onboarding_dialogue_queue = [{"speaker":"CHR_GOLDIN","emotion":"accounting","text":localized[locale],"v130r_text":true,"trigger":"opening_start"},{"speaker":"CHR_GOLDIN","text":"두 번째 대사입니다.","v130r_text":true,"trigger":"opening_start"},{"speaker":"CHR_GOLDIN","text":"마지막 대사입니다.","v130r_text":true,"trigger":"opening_start"}]
		game.onboarding_dialogue_index = 0; game._set_screen("dialogue",false); await frames(15)
		game.onboarding_dialogue_return_screen = "title"; game.onboarding_dialogue_complete_action = ""
		await checkpoint("dialogue_"+locale)
		var body: RichTextLabel = game.story_presenter.page_body
		var panel: Control = body.find_parent("DialogueTextPanel")
		var body_rect := body.get_global_rect()
		var next_rect: Rect2 = game.story_presenter.next_button.get_global_rect()
		check(body.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART and body_rect.position.x>=panel.get_global_rect().position.x+(70 if UISettings.is_mobile_input() else 40),"inner padding "+locale)
		check(body_rect.end.x+(20 if UISettings.is_mobile_input() else 0)<=next_rect.position.x,"next button clearance "+locale)
		if UISettings.is_mobile_input():
			var touch: Node = game.get_node("MobileTouchUI")
			touch.origin = Vector2(1820,1020)
			touch.show_description(str(localized[locale]).repeat(5)); await frames(4)
			check(touch.safe_rect.encloses(touch.control_rect(touch.tooltip)),"tooltip stays inside safe bounds "+locale)
			var text: RichTextLabel = touch.tooltip.get_child(0)
			check(text.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART and text.size.x+60<=touch.tooltip.size.x,"tooltip wrapped with padding "+locale)
			touch.close_description()
		if locale=="ko" and UISettings.is_mobile_input(): await touch_tests()
		elif locale=="ko":
			var event := InputEventMouseButton.new()
			event.position = body_rect.get_center(); event.button_index = MOUSE_BUTTON_LEFT; event.pressed = true
			get_viewport().push_input(event,true); await frames(5)
			check(game.onboarding_dialogue_index==1,"PC dialogue mouse advances")
	# Longest authored main-story line; no per-line edits or synthetic repetition.
	var longest := ""
	var longest_locale := "ko"
	for day in range(1,31):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/v122_main/day_%02d.json" % day))
		longest = longest_in(parsed,longest)
	for locale in ["en","zh_CN"]:
		var path := "res://data/localization/story_en.json" if locale=="en" else "res://data/localization/story_zh_cn.json"
		var translated: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		for words in translated.get("cues",{}).values():
			if str(words).length()>longest.length(): longest = str(words); longest_locale = locale
	LanguageSettings.set_locale(longest_locale,false)
	write_json("longest.json",{"characters":longest.length(),"locale":longest_locale,"text":longest})
	game.onboarding_dialogue_queue = [{"speaker":"CHR_GOLDIN","text":longest,"v130r_text":true}]
	game.onboarding_dialogue_index = 0; game._set_screen("dialogue",false); await frames(15)
	await checkpoint("dialogue_long")
	check(not longest.is_empty() and "".join(game.story_presenter.text_pages)==longest,"longest line preserves all characters")

func longest_in(value, current: String) -> String:
	if value is Dictionary:
		for key in value:
			if str(key) in ["text","text_ko","text_en","text_zh_cn"] and value[key] is String and value[key].length()>current.length(): current = value[key]
			elif value[key] is Array or value[key] is Dictionary: current = longest_in(value[key],current)
	elif value is Array:
		for entry in value: current = longest_in(entry,current)
	return current

func run() -> void:
	baseline = bool(ProjectSettings.get_setting("application/config/0172h_baseline",false))
	var desktop := OS.get_name()!="Android"
	if desktop and not ProjectSettings.globalize_path("user://").contains("0172h"): get_tree().quit(2); return
	out = "user://0172b_sandbox/0172h/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	get_tree().create_timer(2400).timeout.connect(func(): get_tree().quit(2))
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	Engine.max_fps = 60
	UISettings.set_skill_cutscene_policy("off",false); UISettings.set_combat_cutin_mode("off",false)
	UISettings.set_color_harmony_enabled(true,false)
	UISettings.preferred_combat_speed = 1.0
	game = Game.instantiate()
	game.campaign_save_enabled = false; game.campaign_auxiliary_save_enabled = false
	game.campaign_save_v4_enabled = false; game.campaign_save_v5_enabled = false; game.campaign_save_v6_enabled = false
	add_child(game); await frames(12)
	game.continuity.acknowledge_update(); LanguageSettings.set_locale("ko",false)
	await result_cleanup_check()
	await checkpoint("title")
	await enter_day(27)
	if not begin_battle(): failures.append("DAY27 start")
	silhouette_cache_check()
	await checkpoint("record")
	await active_sample("flicker_20s",27,3 if desktop else 20,0,true)
	await paused_checkpoint("record_end")
	await coverage_check()
	finish_battle()
	if not baseline: await dialogue_checks()
	await enter_day(1)
	if not begin_battle(): failures.append("DAY1 start")
	await active_sample("day1",1,3 if desktop else 30)
	finish_battle(); await enter_day(27)
	if not begin_battle(): failures.append("DAY27 start")
	await active_sample("day27",27,3 if desktop else 30)
	await paused_checkpoint("thermal_start")
	view().battle.set_pause_state(false)
	await active_sample("resource_90s" if baseline else "thermal_10min",27,15 if desktop else 90 if baseline else 600,0)
	await active_sample("day27_after_10min",27,3 if desktop else 30)
	await paused_checkpoint("thermal_end")
	finish_battle(); await frames(5); telemetry("final_clean")
	write_json("result.json",{"failures":failures,"samples":rows,"flicker":flicker,"baseline":baseline,"desktop":desktop})
	game.campaign_autosave_pending = false; game._shutdown_audio_for_exit(); game.queue_free(); await frames(4)
	get_tree().quit(0 if failures.is_empty() else 1)
