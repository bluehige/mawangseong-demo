extends "res://tools/tests/V140Stage6UITest.gd"
## Inspect real running actors at the renderer boundary, never force a shader
## refresh from the observer (which hid the old idle-processing-order defect).
var drawing:=false
var draw_frames:=0
var draw_rows: Array=[]
var draw_counts: Dictionary={}
var draw_previous: Dictionary={}
var draw_view: Node
var draw_scenario:=""
var draw_capture:=false
var draw_shots: Array=[]

func run() -> void:
	if DisplayServer.get_name()=="headless":
		print("This regression requires a real renderer: python tools/run_v140_stage6f.py render")
		get_tree().quit(1);return
	draw_capture="draw_shots=true" in OS.get_cmdline_user_args()
	for flag in ["1","2","5","6","7","10"]:ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	for promoted in [false,true]:
		seed(193);await spawn();quiet_new_game();await settle(10)
		game.start_flow.fresh=false;game.start_flow.guide_step=5;game.start_flow.command_seen=true;game.start_flow.intro_complete=true
		if promoted:
			GameState.day=12;game.campaign_chapter_two_started=true
			for id in game.monster_roster:game.monster_roster[id].level=10
			game.monster_roster.slime.promotion_id="slime_rescue_alchemy_gel"
			game.monster_roster.imp.promotion_id="imp_ember_shaman"
			game._set_screen("management",false);await settle(5)
		draw_view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
		if promoted:
			var advanced: Dictionary=draw_view.set_preview_day(12)
			expect(advanced.ok and int(draw_view.placement.day)==12,"real DAY12 map and wave fixture")
		draw_view.monster_ui.auto_place()
		# Actual battle controller and units keep their normal physics/animation
		# processing. Bypass only the optional pre-battle story in this fixture.
		draw_view.battle=preload("res://scripts/game/ApprovedBattleController.gd").new();draw_view.battle.begin(draw_view)
		game.combat_paused=false;game.set_process(true)
		expect(not game.is_physics_processing() and draw_view.is_physics_processing(),"actual map owns the only battle tick")
		await settle(120)
		draw_scenario="day12_promoted" if promoted else "day1"
		draw_counts={"body":0,"shadow":0,"silhouette":0,"flip":0,"same_direction_flip":0,"wrong_promotion_texture":0,"empty_battle":0,"animations":{},"promotions":{},"units":0}
		draw_frames=0;draw_previous.clear()
		RenderingServer.frame_pre_draw.connect(inspect_draw);drawing=true
		if draw_capture:RenderingServer.frame_post_draw.connect(draw_screenshot)
		var safety_frames:=0
		while draw_frames<600 and safety_frames<1800:
			await get_tree().process_frame;safety_frames+=1
			if draw_frames in [200,300,450] and promoted:exercise_transition(draw_frames)
		drawing=false;RenderingServer.frame_pre_draw.disconnect(inspect_draw)
		if draw_capture:RenderingServer.frame_post_draw.disconnect(draw_screenshot)
		expect(draw_frames>=600,"renderer actually sampled 600 frames "+draw_scenario)
		for kind in ["body","shadow","silhouette","flip","same_direction_flip","wrong_promotion_texture","empty_battle"]:
			expect(int(draw_counts[kind])==0,"no drawn-frame mismatch "+draw_scenario+" "+kind+" "+str(draw_counts[kind]))
		expect(draw_counts.units>0,"live actor lists inspected "+draw_scenario)
		if promoted:
			expect(draw_counts.promotions.has("slime_rescue_alchemy_gel") and draw_counts.promotions.has("imp_ember_shaman"),"both promoted bodies rendered")
			for token in ["hit","skill","death"]:
				expect(draw_counts.animations.keys().any(func(id):return token in str(id)),"drawn transition observed "+token)
		draw_rows.append({"scenario":draw_scenario,"frames":draw_frames,"counts":draw_counts.duplicate(true)})
		check_outline_without_harmony()
		game._set_screen("title",false);await settle(3)
		await release()
	write_json("res://tmp/stage6f/render.json",{"checks":checks,"failures":failures,"mobile":UISettings.is_mobile_input(),"renderer":RenderingServer.get_current_rendering_method(),"rows":draw_rows,"shots":draw_shots})
	print("V140_STAGE6F_RENDER checks=",checks," failures=",failures.size()," rows=",JSON.stringify(draw_rows))
	get_tree().quit(0 if failures.is_empty() else 1)

func frame_region(frame: Texture2D) -> Vector4:
	var source: Texture2D=frame.atlas if frame is AtlasTexture else frame
	var uv:=Rect2(frame.region.position/source.get_size(),frame.region.size/source.get_size()) if frame is AtlasTexture else Rect2(0,0,1,1)
	return Vector4(uv.position.x,uv.position.y,uv.end.x,uv.end.y)

func frame_matches(material: Material, frame: Texture2D) -> bool:
	if not material is ShaderMaterial:return false
	var cached=material.get_shader_parameter("frame_uv")
	var source: Texture2D=frame.atlas if frame is AtlasTexture else frame
	return cached!=null and cached.is_equal_approx(frame_region(frame)) and material.get_shader_parameter("actor_texture")==source

func inspect_draw() -> void:
	if not drawing:return
	draw_frames+=1
	var errors: Dictionary={"body":false,"shadow":false,"silhouette":false,"flip":false,"same_direction_flip":false}
	if game.current_screen!="combat" or not draw_view.battle.running or not game.monster_units.any(func(unit):return is_instance_valid(unit) and unit.is_alive()):draw_counts.empty_battle+=1
	for actor in game.monster_units+game.enemy_units:
		if not is_instance_valid(actor):continue
		var sprite: AnimatedSprite2D=actor.sprite
		var frame: Texture2D=sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
		draw_counts.units+=1;draw_counts.animations[sprite.animation]=true
		var promotion: String=str(actor.get_meta("promotion_id",""))
		if promotion.is_empty() and game.monster_roster.has(actor.unit_id):promotion=str(game.monster_roster[actor.unit_id].get("promotion_id",""))
		if not promotion.is_empty():
			draw_counts.promotions[promotion]=true
			var rule: Dictionary=DataRegistry.evolution_rule(promotion)
			var direction: Dictionary=actor.unit_visual_profile.get("directions",{}).get("NE" if sprite.animation.ends_with("_ne") else "SE",{})
			var source: Texture2D=frame.atlas if frame is AtlasTexture else frame
			if actor.sprite_path!=str(rule.get("combat_sprite","")) or source.resource_path!=str(direction.get("sheet",actor.sprite_path)):draw_counts.wrong_promotion_texture+=1
		if not frame_matches(sprite.material,frame):errors.body=true
		var shadow: Sprite2D=actor.map_visual.get_node_or_null("HarmonyRasterContactShadow")
		if shadow==null or shadow.texture!=frame or shadow.flip_h!=sprite.flip_h or not frame_matches(shadow.material,frame):errors.shadow=true
		if actor.silhouette!=null and actor.silhouette.is_visible_in_tree() and (actor.silhouette.texture!=frame or actor.silhouette.flip_h!=sprite.flip_h or not frame_matches(actor.silhouette.material,frame)):errors.silhouette=true
		var rule_key: String=""
		if actor.quarter_art and not actor.unit_visual_profile.is_empty() and not actor.unit_visual_profile.has("legacy_pose"):
			var direction: Dictionary=actor.unit_visual_profile.directions.get("NE" if actor.facing.y<0 else "SE",{})
			rule_key=actor.sprite_path+str(direction.get("native_facing_right",true))+str(actor.facing.y<0)
			var expected: bool=actor.facing.x<0 if direction.get("native_facing_right",true) else actor.facing.x>0
			if sprite.flip_h!=expected:errors.flip=true
		var id: int=actor.get_instance_id()
		if not rule_key.is_empty() and draw_previous.has(id) and draw_previous[id].rule==rule_key and draw_previous[id].flip!=sprite.flip_h and draw_previous[id].facing.is_equal_approx(actor.facing):errors.same_direction_flip=true
		draw_previous[id]={"flip":sprite.flip_h,"facing":actor.facing,"rule":rule_key}
	for kind in errors:
		if errors[kind]:draw_counts[kind]+=1

func exercise_transition(sample: int) -> void:
	for actor in game.monster_units:
		if not is_instance_valid(actor) or not actor.is_alive():continue
		if sample==200:actor.play_hit(actor.position+Vector2(60,0))
		if sample==300:actor.play_skill_visual(actor.position+Vector2(60,0))
	for actor in game.enemy_units:
		if sample==450 and is_instance_valid(actor) and actor.is_alive():actor.receive_damage(100000);break

func check_outline_without_harmony() -> void:
	var harmony: Node=draw_view.battle.color_harmony
	harmony.set_enabled(false)
	for actor in game.monster_units:
		if not is_instance_valid(actor) or not actor.is_alive():continue
		var sprite: AnimatedSprite2D=actor.sprite
		sprite.frame=(sprite.frame+1)%sprite.sprite_frames.get_frame_count(sprite.animation)
		var frame: Texture2D=sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
		expect(actor.silhouette.texture==frame and frame_matches(actor.silhouette.material,frame),"outline immediately follows frame with harmony disabled")
	harmony.set_enabled(true)

func draw_screenshot() -> void:
	if not drawing or draw_frames not in [301,302,303]:return
	var sample:=draw_frames
	var path:=qa_path("res://tmp/stage6f/"+draw_scenario+"_"+str(sample)+".png")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	get_viewport().get_texture().get_image().save_png(path);draw_shots.append(path)
