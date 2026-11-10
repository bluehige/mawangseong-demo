extends "res://tools/tests/V131CombatFeelProbe.gd"
## One subject per fresh actual release EXE process; product map and shaders.
func run() -> void:
	await prepare_pair()
	if not failures.is_empty():finish();return
	var v := view
	v.battle.set_pause_state(true)
	for actor in game.monster_units+game.enemy_units:
		actor.set_physics_process(false)
		actor.map_visual.hide(); actor.vitals.hide()
	var observations := []
	var subject := "slime"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--subject="):subject=arg.get_slice("=",1)
	for current_subject in [subject]:
		var actors := []
		for id in ["goblin",subject,"imp","bridge_troll"]:
			print("REDRAW_COLOR_ACTOR ",id)
			if not game.monster_roster.has(id):game.monster_roster[id]={"level":1,"exp":0}
			var actor: Node = v.battle.make_unit(id,game._monster_combat_stats(id),"monster","throne")
			game.monster_units.append(actor)
			actor.position=v.camera_center+Vector2((actors.size()-1.5)*180,0)
			actor.set_physics_process(false); actor.stop_navigation()
			actor.velocity=Vector2.ZERO
			actor.face_direction(Vector2(1,1));actor._play_animation("idle_down",true)
			actor.sprite.pause();actor.sprite.frame=0;actor._apply_visual_pose();actor.refresh_depth_slot()
			actors.append(actor)
		print("COLOR_WAIT_RENDER")
		await frames(3);await RenderingServer.frame_post_draw
		print("COLOR_RENDER_READY")
		var raw := get_viewport().get_texture().get_image()
		print("COLOR_READBACK_READY")
		var row := {"subject":subject,"raw":[raw.get_width(),raw.get_height()],"actors":[]}
		for actor in actors:
			var texture: AtlasTexture=actor.sprite.sprite_frames.get_frame_texture(actor.sprite.animation,0)
			row.actors.append({"id":actor.unit_id,"sheet":texture.atlas.resource_path,
				"region":[texture.region.position.x,texture.region.position.y,texture.region.size.x,texture.region.size.y],
				"centered":actor.sprite.centered,"flip_h":actor.sprite.flip_h,"flip_v":actor.sprite.flip_v,
				"canvas":matrix(actor.sprite.get_global_transform_with_canvas()),
				"stretch":matrix(get_viewport().get_stretch_transform()),
				"offset":[actor.sprite.offset.x,actor.sprite.offset.y]})
		preload("res://scripts/qa/V131Capture.gd").fit(raw).save_png("user://color-"+subject+".png")
		observations.append(row)
		print("COLOR_PNG_SAVED")
	var f:=FileAccess.open("user://color-samples.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(observations,"\t"));f.close()
	print("REDRAW_COLORS_COMPLETE ",subject)
	finish()

static func matrix(value: Transform2D) -> Array:
	return [value.x.x,value.x.y,value.y.x,value.y.y,value.origin.x,value.origin.y]
