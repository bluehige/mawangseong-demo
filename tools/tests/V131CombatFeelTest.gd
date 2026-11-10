extends "res://tools/tests/V131CombatFeelProbe.gd"

func run() -> void:
	await prepare_pair()
	if not failures.is_empty(): finish(); return
	for unit in [gob,explorer]: unit.set_physics_process(false)
	battle.set_combat_feel_enabled(false)
	var baseline_hp: int = explorer.hp
	var baseline: Dictionary = battle._perform_standard_attack(gob,explorer)
	var loss: int = baseline_hp-explorer.hp
	var interval: float = gob.attack_cooldown
	check(loss>0 and baseline.actual_hp_loss==loss,"flag off uses immediate baseline damage")
	explorer.hp = baseline_hp
	battle.set_combat_feel_enabled(true)
	var start: Vector2 = gob.position
	var target_start: Vector2 = explorer.position
	var event_count: int = battle.contact_feedback_events.size()
	var impact: Dictionary = battle._perform_standard_attack(gob,explorer)
	check(impact.get("queued",false) and explorer.hp==baseline_hp,"windup does not deal premature damage")
	check(is_equal_approx(gob.attack_cooldown,interval),"cooldown value unchanged")
	check(gob.sprite.frame==0,"windup starts at frame one")
	gob.combat_feel.tick(.08)
	check(gob.sprite.frame==1 and explorer.hp==baseline_hp,"second frame remains anticipation")
	gob.combat_feel.tick(.079)
	check(explorer.hp==baseline_hp,"no damage before 160ms")
	gob.combat_feel.tick(.001)
	check(gob.sprite.frame==2 and baseline_hp-explorer.hp==loss,"third frame applies unchanged damage")
	check(impact.actual_hp_loss==loss and gob.combat_feel.contact_count==1,"single contact and accounting")
	check(battle.contact_feedback_events.size()==event_count+1,"one synchronized feedback event")
	check(gob.combat_feel.stop_left==.07 and explorer.combat_feel.stop_left==.07,"70ms local hitstop on both actors")
	check(Engine.time_scale==1.0,"global simulation speed unchanged")
	check(explorer.combat_feel.flash.visible,"live alpha flash visible")
	check(explorer.combat_feel.flash.material is ShaderMaterial,"white flash uses permitted live alpha shader")
	check(game.effect_root.find_child("V131ContactSpark",false,false)!=null,"generated impact sheet connected")
	check(game.effect_root.find_child("V131DamagePop",false,false)!=null,"number pop connected")
	check(gob.position==start and explorer.position==target_start,"lunge/recoil never alter collision positions")
	gob._physics_process(.069)
	check(gob.sprite.frame==2 and explorer.hp==baseline_hp-loss,"hitstop holds contact without repeating damage")
	gob._physics_process(.001)
	check(is_zero_approx(gob.combat_feel.stop_left),"hitstop ends after 70ms")
	UISettings.reduce_combat_effects = true
	explorer._apply_visual_pose()
	check(not explorer.combat_feel.flash.visible,"accessibility suppresses white flash")
	UISettings.reduce_combat_effects = false
	var frozen: float = explorer.combat_feel.stop_left
	battle.set_pause_state(true)
	await frames(4)
	check(explorer.combat_feel.stop_left==frozen,"pause preserves local stop remainder")
	battle.set_pause_state(false)
	for unit in [gob,explorer]: unit.set_physics_process(false)
	gob.combat_feel.tick(.30); gob._apply_visual_pose()
	check(gob.combat_feel.attack_elapsed<0.0,"recovery finishes")
	# Every current species receives the same timing contract, including new IDs.
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_combat_timing.json")).units
	check(table.size()==57,"57 explicit species timing rows")
	for id in table:
		var profile = preload("res://scripts/audio/CombatAudioProfile.gd")
		check(profile.has_explicit_profile(id),id+" explicit weapon family")
		check(profile.attack_family(id,"melee")==table[id].attack_family and profile.impact_material(id)==table[id].impact_material,id+" audio table matches runtime")
		var monster: bool = DataRegistry.monsters.has(id)
		var stats: Dictionary = DataRegistry.monster(id) if monster else DataRegistry.enemy(id)
		var other = battle.make_unit(id,stats,"monster" if monster else "enemy","entrance")
		other.set_physics_process(false); other.position = gob.position
		check(other.combat_feel!=null,id+" common feel enabled")
		other.play_attack(explorer.position)
		var calls := [0]
		other.combat_feel.begin_attack(func(): calls[0]+=1)
		other.combat_feel.tick(.159)
		check(calls[0]==0,id+" no premature contact")
		other.combat_feel.tick(.001)
		check(calls[0]==1 and other.sprite.frame==2,id+" F3 exactly once")
		other.combat_feel.tick(.10)
		check(calls[0]==1,id+" no duplicate contact")
		other.hit_direction = Vector2.RIGHT
		other.combat_feel.hit(); other._apply_visual_pose()
		check(other.combat_feel.flash.texture==other.sprite.sprite_frames.get_frame_texture(other.sprite.animation,other.sprite.frame),id+" exact live frame alpha")
		for direction in [Vector2(1,1),Vector2(-1,-1)]:
			other.face_direction(direction); other._apply_visual_pose()
			check(other.combat_feel.flash.flip_h==other.sprite.flip_h and other.combat_feel.flash.transform==other.sprite.transform,id+" live direction transform")
		other.queue_free()
	await frames(2)
	# Projectile launch is delayed to F3; the unchanged travel clock owns damage.
	var imp = battle.make_unit("imp",DataRegistry.monster("imp"),"monster","entrance")
	game.monster_units.append(imp); imp.set_physics_process(false); imp.position = gob.position
	explorer.hp = explorer.max_hp
	var before_projectile: int = explorer.hp
	battle._clear_active_combat_tweens()
	var launch_audio_before: int=battle.combat_audio_variant_counters.get("fire_magic",0)
	battle._perform_standard_attack(imp,explorer)
	check(explorer.hp==before_projectile and battle.active_combat_tweens.is_empty(),"no early projectile or damage")
	imp.combat_feel.tick(.16)
	check(imp.sprite.frame==2 and not battle.active_combat_tweens.is_empty(),"projectile launches at F3")
	check(battle.combat_audio_variant_counters.get("fire_magic",0)==launch_audio_before+1,"projectile weapon sound at launch")
	for tween in battle.active_combat_tweens.duplicate():
		if tween.is_valid(): tween.pause(); tween.custom_step(.121)
	check(explorer.hp<before_projectile,"projectile damage at original 120ms arrival")
	check(battle.combat_audio_variant_counters.get("fire_magic",0)==launch_audio_before+1,"arrival does not duplicate the weapon layer")
	# Strong, blocked, healing and area feedback share numbers and local responses.
	gob.combat_feel.stop_left=0; explorer.combat_feel.stop_left=0
	battle._show_combat_hit_feedback(gob.position,"goblin",explorer,35,true,"area",gob)
	check(gob.combat_feel.stop_left==.11 and explorer.combat_feel.stop_left==.11,"110ms strong area local stop")
	battle._show_combat_hit_feedback(gob.position,"goblin",explorer,0,false,"melee",gob)
	gob.hp -= 5; check(gob.heal(5)>0,"production heal path")
	var kinds := []
	for child in game.effect_root.get_children():
		if child.has_meta("damage_kind"):
			kinds.append(child.get_meta("damage_kind"))
			check(not child.text.contains("?"),"damage pop text preserves Unicode")
	check("strong" in kinds and "blocked" in kinds and "heal" in kinds,"distinct number kinds")
	# Admission cap applies to actors, never Engine.time_scale or the entire scene.
	var crowd := []
	for i in 12:
		var actor = battle.make_unit("thief",DataRegistry.enemy("thief"),"enemy","entrance")
		actor.set_physics_process(false); game.enemy_units.append(actor); crowd.append(actor)
	for actor in game.monster_units+game.enemy_units: actor.combat_feel.stop_left=0
	for actor in crowd: battle._admit_local_stop(gob,actor,false)
	var frozen_count := 0
	for actor in game.monster_units+game.enemy_units: frozen_count += int(actor.combat_feel.stop_left>0)
	check(frozen_count==8 and Engine.time_scale==1,"crowd stop capped at eight actors")
	battle._tick_map_shake(.2)
	var camera_before: Vector2 = view.camera_center
	UISettings.reduce_combat_effects=true; battle.camera_kick(4)
	check(battle.camera_shake_left==0,"reduced effects suppress camera kick")
	UISettings.reduce_combat_effects=false; battle.camera_kick(4); battle._tick_map_shake(.02)
	check(view.camera_center!=camera_before,"map view camera actually moves")
	battle._tick_map_shake(.2)
	check(view.camera_center.is_equal_approx(camera_before),"map camera returns without drift")
	battle._clear_active_combat_tweens()
	battle._feel_contact_target=null
	battle.spawn_slash(explorer.position); battle.spawn_impact(explorer.position)
	var lifetimes := []
	for child in game.effect_root.get_children():
		if child.has_meta("sheet_lifetime"): lifetimes.append(float(child.get_meta("sheet_lifetime")))
	check(lifetimes.any(func(t): return t>=4.0/18.0) and lifetimes.any(func(t): return t>=.25),"existing sheets survive their complete duration")
	for actor in crowd: game.enemy_units.erase(actor); actor.queue_free()
	game.monster_units.erase(imp); imp.queue_free()
	gob.combat_feel.stop_left=0; gob.combat_feel.attack_elapsed=-1
	# Dead targets cancel a committed contact instead of producing late damage.
	var doomed = battle.make_unit("explorer",DataRegistry.enemy("explorer"),"enemy","entrance")
	doomed.set_physics_process(false); doomed.position=explorer.position
	var pending: Dictionary=battle._perform_standard_attack(gob,doomed)
	doomed.down=true
	gob.combat_feel.tick(.16)
	check(not pending.applied and pending.actual_hp_loss==0,"dead committed target cancels damage")
	doomed.queue_free()
	# A long frame consumes only the local freeze and advances its remainder.
	explorer.combat_feel.attack_elapsed=-1; explorer.combat_feel.contact=Callable()
	explorer.combat_feel.stop_left=.07; explorer.threat_timer=4.0
	explorer._physics_process(4.1)
	check(explorer.threat_timer<=0,"long frame preserves time after local freeze")
	gob.combat_feel.attack_elapsed=-1; gob.combat_feel.stop_left=0
	# Disabling the flag also cancels pending callbacks.
	var hp_before_cancel: int = explorer.hp
	battle._perform_standard_attack(gob,explorer)
	battle.set_combat_feel_enabled(false)
	check(gob.combat_feel==null and explorer.combat_feel==null,"flag off releases both local effects")
	await frames(4)
	check(explorer.hp==hp_before_cancel,"cancelled windup cannot cause a late hit")
	# Stealth's basic-attack replacement preserves its 1.8 damage multiplier.
	battle.set_combat_feel_enabled(true)
	var shadow=battle.make_unit("under_bed_shadow",DataRegistry.monster("under_bed_shadow"),"monster","entrance")
	game.monster_units.append(shadow); shadow.set_physics_process(false)
	shadow.position=gob.position; explorer.position=gob.position+Vector2(20,0)
	shadow.hidden_until=5; shadow.new_skill_clock=0
	explorer.hp=explorer.max_hp
	var shadow_hp: int=explorer.hp
	var shadow_damage: int=battle.monster_skills.damage_amount(shadow,explorer,1.8)
	battle._perform_standard_attack(shadow,explorer)
	check(explorer.hp==shadow_hp and shadow.combat_feel.attack_elapsed==0,"stealth replacement waits for F3")
	shadow.combat_feel.tick(.16)
	check(shadow_hp-explorer.hp==shadow_damage and shadow.sprite.frame==2,"stealth preserves committed damage at F3")
	game.monster_units.erase(shadow); shadow.queue_free()
	# The real crown chain waits for each queued contact before its next phase.
	battle.set_combat_feel_enabled(true)
	game.update4_active_run["campaign_mode_id"]="council_season"
	game.update4_active_run["crown"]={"crown_form_id":"crown_gob_midnight_marshal","selected_instance_id":"mon_core_gob"}
	game.update4_active_run["expansion"]={"crown_suppressed":false}
	game.update4_active_run["council_season"]={"crown_source_evolution_id":"goblin_ambush_captain"}
	var secondary = battle.make_unit("spore_doll",DataRegistry.enemy("spore_doll"),"enemy","entrance")
	game.enemy_units.append(secondary); secondary.set_physics_process(false)
	var center: Vector2=battle.map.world(battle.map.nearest_cell(gob.position))
	gob.position=center; explorer.position=center+Vector2(4,0); secondary.position=center+Vector2(8,0)
	for actor in [gob,explorer,secondary]:
		actor.stop_navigation(); actor.current_room=battle.map.room_at_world(actor.position)
	for actor in [explorer,secondary]: actor.def=0; actor.max_hp=10000; actor.hp=10000
	gob.attack_cooldown=0; gob.set_meta("royal_chain_uses",0)
	var runtime = battle.crown_command
	var plan: Dictionary=runtime.prepare(gob)
	check(not plan.is_empty(),"real crown chain prepares")
	if not plan.is_empty():
		check(plan.primary==explorer and plan.secondary==secondary,"crown chooses primary and support")
		runtime.begin(gob,plan)
		for strike in 2:
			var victim: Node=explorer if strike==0 else secondary
			var hp: int=victim.hp
			runtime.tick(.01)
			var state: Dictionary=runtime.chains[gob.get_instance_id()]
			check(state.in_flight and state.strikes==strike and victim.hp==hp,"crown phase waits for queued hit")
			gob.combat_feel.tick(.159)
			check(state.in_flight and victim.hp==hp,"crown no contact before F3")
			gob.combat_feel.tick(.001)
			check(victim.hp<hp and not state.in_flight and state.strikes==strike+1,"crown phase advances at actual F3")
			check(state.phase==("secondary" if strike==0 else "return"),"crown correct next phase")
			if strike==0:
				for tick in 90: gob._physics_process(1.0/60.0)
		check(gob.get_meta("royal_chain_uses",0)==1,"two real contacts consume one crown use")
	game.enemy_units.erase(secondary); secondary.queue_free()
	check(not game._has_defense_wave_for_day(29),"DAY29 remains preparation only")
	print("FEEL_DIRECT_TEST ",checks," failures=",failures)
	finish()
