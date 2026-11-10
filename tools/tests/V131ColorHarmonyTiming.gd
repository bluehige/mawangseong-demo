extends "res://tools/tests/V131UnitScaleProbe.gd"
## One paired DAY1 timing check, not a campaign/balance review.
func run() -> void:
	await boot()
	if not failures.is_empty(): finish(); return
	var color_on := OS.get_cmdline_user_args().has("--color-A")
	battle.color_harmony.set_enabled(color_on)
	view.set_physics_process(false); battle.set_pause_state(false)
	var steps := 0
	while battle.running and game.combat_time<120:
		battle.physics_process(1.0/60.0)
		for unit in game.monster_units+game.enemy_units:
			unit.set_physics_process(false); unit._physics_process(1.0/60.0)
		for tween in battle.active_combat_tweens.duplicate():
			if tween!=null and tween.is_valid(): tween.pause(); tween.custom_step(1.0/60.0)
		steps += 1
		if steps%300==0: await frames(1)
	check(not battle.running,"DAY1 finishes")
	var file := FileAccess.open("user://color-timing.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"A":color_on,"duration":game.combat_time,"steps":steps,"result":battle.last_result,"hp":GameState.demon_lord_hp,"checks":checks,"failures":failures},"\t")); file.close()
	print("COLOR_TIMING A=",color_on," duration=",game.combat_time," steps=",steps," result=",battle.last_result)
	finish()
