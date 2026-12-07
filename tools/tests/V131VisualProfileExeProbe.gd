extends "res://tools/tests/V131CombatFeelStage2Probe.gd"
## Same deterministic warmup before/after. Only QA copies contain this autoload.
func run() -> void:
	await super.run()
	if not ready_for_replay: return
	var v := view()
	v.battle.combat_effects.tick(5)
	for actor in game.monster_units+game.enemy_units:
		actor.set_physics_process(false)
		actor.velocity = Vector2.ZERO; actor.attack_anim_timer = 0; actor.hit_anim_timer = 0
		actor.skill_anim_timer = 0; actor.presentation_skill_anim_timer = 0
		actor.walk_phase = 0; actor.visual_phase = 0
		if actor.combat_feel!=null:
			actor.combat_feel.attack_elapsed = -1; actor.combat_feel.stop_left = 0; actor.combat_feel.hit_left = 0
		actor._play_animation("down" if actor.down else "idle_down",true)
		actor.sprite.pause(); actor._apply_visual_pose()
	await frames(4)
	v.battle_ui.layout_vitals()
	var anchors := []
	for actor in game.monster_units+game.enemy_units:
		anchors.append({"id":actor.unit_id,"position":str(actor.position),"scale":str(actor.sprite.scale),"pivot":str(actor.visual_body.position),"head":str(actor.combat_anchor_local("head")),"hp":str(actor.desired_vitals_position(v.camera_scale))})
	write_json("anchors",anchors)
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image(); image = preload("res://scripts/qa/V131Capture.gd").fit(image)
	image.save_png("user://scene.png")
	# Separate capture-free natural battle sample, no synthetic effect stress.
	live_playback = true; v.set_physics_process(true); v.battle.set_pause_state(false)
	for tween in v.battle.active_combat_tweens.duplicate():
		if tween.is_valid(): tween.play()
	samples.clear(); last_draw = 0; measuring = true
	await get_tree().create_timer(10).timeout
	measuring = false; samples.sort()
	var total := 0.0
	for sample in samples: total += sample
	write_json("fps",{"fps":1000.0/(total/maxi(1,samples.size())),"samples":samples.size(),"p95_ms":samples[clampi(ceili(samples.size()*.95)-1,0,samples.size()-1)],"failures":failures})
	finish()
