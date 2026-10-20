extends "res://tools/tests/V131CombatFeelProbe.gd"

func run() -> void:
	await prepare_pair()
	if not failures.is_empty(): finish(); return
	for unit in [gob,explorer]: unit.set_physics_process(false)
	battle.set_combat_feel_prototype(false)
	var baseline_hp: int = explorer.hp
	var baseline: Dictionary = battle._perform_standard_attack(gob,explorer)
	var loss: int = baseline_hp-explorer.hp
	var interval: float = gob.attack_cooldown
	check(loss>0 and baseline.actual_hp_loss==loss,"flag off uses immediate baseline damage")
	explorer.hp = baseline_hp
	battle.set_combat_feel_prototype(true)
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
	check(explorer.combat_feel.flash.visible,"generated white raster flash visible")
	check(explorer.combat_feel.flash.material==null,"white flash uses no shader/filter")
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
	# An unrelated species never opts in, and baseline contacts remain immediate.
	var other = battle.make_unit("thief",DataRegistry.enemy("thief"),"enemy","entrance")
	other.set_physics_process(false); other.position = explorer.position
	check(other.combat_feel==null,"unrelated enemy has no prototype flag")
	var hp_other: int = other.hp
	var immediate: Dictionary = battle._perform_standard_attack(gob,other)
	check(not immediate.get("queued",false) and other.hp<hp_other,"nonprototype pair remains immediate")
	# Disabling the flag also cancels pending callbacks.
	var hp_before_cancel: int = explorer.hp
	battle._perform_standard_attack(gob,explorer)
	battle.set_combat_feel_prototype(false)
	check(gob.combat_feel==null and explorer.combat_feel==null,"flag off releases both local effects")
	await frames(4)
	check(explorer.hp==hp_before_cancel,"cancelled windup cannot cause a late hit")
	other.queue_free()
	check(not game._has_defense_wave_for_day(29),"DAY29 remains preparation only")
	print("FEEL_DIRECT_TEST ",checks," failures=",failures)
	finish()
