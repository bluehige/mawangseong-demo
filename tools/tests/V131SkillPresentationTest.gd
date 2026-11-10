extends "res://tools/tests/V131CombatFeelProbe.gd"

func state(unit: Node) -> Array:
	return [unit.hp,unit.position,unit.attack_cooldown,unit.skill_cooldowns.duplicate(true),unit.root_timer,unit.new_skill_clock,unit.skill_anim_timer,game.combat_time,GameState.mana,Engine.time_scale]

func run() -> void:
	await prepare_pair()
	if not failures.is_empty(): finish(); return
	for unit in [gob,explorer]: unit.set_physics_process(false)
	var p: Node = battle.skill_presentation
	p.set_process(false)
	check(p.slots.size()==16 and p.textures.size()==4,"bounded static atlas marks")
	check(p.warning.mouse_filter==Control.MOUSE_FILTER_IGNORE,"warning never consumes inputs")
	for id in battle.monster_skills.definitions:
		if not bool(battle.monster_skills.definitions[id].passive): check(p.rules.skills.has(id),id+" new active skill explicitly mapped")
	for id in p.rules.skills:
		check(battle.combat_effects.frames.has(p.rules.skills[id].effect),id+" effect resolves")
		check(p.rules.skills[id].radius>0 and p.rules.skills[id].scale>0,id+" footprint and scale")
	var saved := state(gob)
	seed(1310144); var expected := randf(); seed(1310144)
	p.skill(gob,"quick_slash",[explorer])
	check(state(gob)==saved,"cast presentation has no gameplay mutation")
	check(randf()==expected,"cast presentation consumes no gameplay RNG")
	check(p.cast_count==1 and p.pending.size()==1,"one successful cast one pending burst")
	p.skill(gob,"quick_slash",[explorer])
	check(p.cast_count==1,"specialist and legacy notification deduplicated")
	p.skill(gob,"")
	check(p.cast_count==1,"non-skill specialist actions have no cast marker")
	var emitted: int = battle.combat_effects.emitted.get("slash",0)
	p.tick(.139)
	check(battle.combat_effects.emitted.get("slash",0)==emitted,"visual burst waits for 140ms charge")
	p.tick(.0011)
	check(battle.combat_effects.emitted.get("slash",0)==emitted+1,"visual burst after charge")
	check(state(gob)==saved,"visual charge/burst preserves all sampled clocks")
	# Real skill path: immediate damage and cooldown are identical, on and off.
	var caster: Node = battle.make_unit("candle_wisp",DataRegistry.monster("candle_wisp"),"monster","entrance")
	caster.position = gob.position; caster.set_physics_process(false)
	game.monster_units.append(caster)
	var values := []
	for enabled in [false,true]:
		battle.skill_presentation = p if enabled else null
		battle.sfx_cooldowns.clear()
		for unit in [caster,explorer]: unit.set_physics_process(false)
		explorer.hp = explorer.max_hp; caster.skill_cooldowns.clear()
		caster.skill_anim_timer = 0; caster.presentation_skill_anim_timer = 0
		seed(144)
		var hp: int = explorer.hp
		var ok: bool = battle.monster_skills.cast(caster,"wax_drip")
		values.append([ok,hp-explorer.hp,caster.skill_cooldowns.duplicate(true),randf()])
	battle.skill_presentation = p
	check(values[0]==values[1] and values[0][0],"real wax_drip same immediate damage/cooldown/RNG on/off")
	if values[0]!=values[1] or not values[0][0]: print("FEEL_SKILL_COMPARISON ",values)
	# Strong impacts add a visible hold without adding an action lock or local stop.
	gob.combat_feel.stop_left = 0; gob.combat_feel.attack_elapsed = -1
	saved = state(gob)
	p.impact(gob,true,true)
	check(p.poses.size()>0 and is_equal_approx(p.zoom_left,.12),"strong skill pose/120ms punch")
	check(gob.combat_feel.stop_left==0 and not gob.combat_feel.locked(),"extra hold does not gate actor actions")
	view.set_camera(view.camera_center,1.5)
	p.tick(.06)
	check(is_equal_approx(p.zoom_factor,1.03),"3 percent peak even at maximum logical zoom")
	check(is_equal_approx(view.camera_scale,1.5),"logical camera zoom preserved")
	check(state(gob)==saved,"strong visual hold preserves gameplay state")
	view.set_camera(view.camera_center+Vector2(15,0),.9)
	var center: Vector2 = view.camera_center
	p.tick(.061)
	check(view.camera_center==center and is_equal_approx(view.camera_scale,.9) and view.world.scale.is_equal_approx(Vector2.ONE*.9),"user pan/zoom retained after punch")
	p.tick(.05)
	check(p.poses.is_empty(),"visual pose expires")
	seed(144); expected=randf(); seed(144)
	p.throne_hit(); p.throne_hit(); p.throne_hit()
	check(p.warning_count==1 and is_equal_approx(p.warning_cooldown,1.25),"repeated throne hits share 1.25s warning limit")
	check(randf()==expected,"warning sound uses fixed pitch without gameplay RNG")
	p.tick(.25)
	check(p.warning.visible and p.warning.modulate.a>.6,"red edge pulse midpoint")
	p.tick(1.01); p.throne_hit()
	check(p.warning_count==2,"warning rearmed after cooldown")
	var arriving: Node = battle.make_unit("official_paladin_selen",DataRegistry.enemy("official_paladin_selen"),"enemy","entrance")
	arriving.set_physics_process(false); arriving.position=explorer.position
	var arrival_before: int = p.arrival_count
	p.arrival(arriving,{"boss":true}); p.arrival(arriving,{"boss":true})
	check(p.arrival_count==arrival_before+1,"special arrivals throttled")
	check(p.arrival_label.visible and p.arrival_label.mouse_filter==Control.MOUSE_FILTER_IGNORE,"offscreen arrival retains short nonblocking HUD caption")
	p.tick(.66)
	check(p.slots.all(func(slot): return slot.age<0) and not p.arrival_label.visible,"arrival fits within 650ms")
	arriving.queue_free()
	explorer.down=true; explorer.hp=0
	game.wave_manager.schedule=[{"time":game.wave_manager.elapsed+.1}]; game.wave_manager.next_index=0
	p.last_enemy(explorer)
	check(p.slow_left==0,"unfinished spawn cluster is not a wave clear")
	game.wave_manager.schedule.clear()
	p.last_enemy(explorer)
	check(is_equal_approx(p.slow_left,.4) and is_equal_approx(p.visual_scale(),.25),"last enemy starts 400ms visual slow")
	saved=state(gob)
	p.tick(.399)
	check(p.slow_left>0 and state(gob)==saved,"visual slow leaves simulation clocks intact")
	p.tick(.0011)
	check(p.slow_left==0 and p.visual_scale()==1,"slow clock restores at 400ms")
	UISettings.reduce_combat_effects=true
	p.impact(gob,true,true); p.last_enemy(explorer); p.tick(.01)
	check(p.zoom_left==0 and p.slow_left==0 and p.poses.is_empty(),"reduce suppresses zoom/freeze/slow")
	p.warning_cooldown=0; p.throne_hit(); p.tick(.25)
	check(p.warning.modulate.a<=.22,"reduce retains low brightness warning")
	UISettings.reduce_combat_effects=false
	p.slow_left=.4; p.zoom_left=.12
	battle.set_pause_state(true)
	p._process(.1)
	check(p.slow_left==.4 and p.zoom_left==.12,"pause freezes cosmetic clocks")
	battle.set_pause_state(false)
	for unit in game.monster_units+game.enemy_units: unit.set_physics_process(false)
	# The final result hold changes only wall time; settlement duration was committed.
	var finish_started := Time.get_ticks_usec()
	battle.finish_combat(true,"stage4 QA")
	check(not battle.running and game.combat_paused and is_equal_approx(battle.last_result.duration,game.combat_time),"last result freezes simulation before visual tail")
	check(p.finishing and is_instance_valid(p),"400ms final tail survives until result")
	check(game.effect_root.get_parent()==view.world,"last-enemy effects retain map transform during visual tail")
	while battle.skill_presentation!=null: await get_tree().process_frame
	var hold_ms := (Time.get_ticks_usec()-finish_started)/1000.0
	check(hold_ms>=390 and hold_ms<500,"last result adds only a bounded 400ms wall-clock hold")
	check(game.effect_root.get_parent()==battle.effects_home,"effect root restored after final visual tail")
	print("FEEL_STAGE4_TIMING charge_visual_ms=140 skill_gameplay_delay_ms=0 zoom_ms=120 slow_ms=400 result_hold_measured_ms=",hold_ms)
	await frames(3)
	print("FEEL_STAGE4_CHECKS ",checks," failures=",failures)
	finish()
