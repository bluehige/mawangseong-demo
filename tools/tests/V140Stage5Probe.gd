extends "res://tools/tests/V140Stage45BBattleProbe.gd"
const Difficulty=preload("res://scripts/systems/Difficulty.gd")
const Traits=preload("res://scripts/systems/monsters/MonsterTraits.gd")
const Waves=preload("res://scripts/combat/WaveManager.gd")
var days: Array=[10,12,20,28,30]
var variant: Dictionary={}
var root_label:="probe"
var reference_path:=""

func run() -> void:
	started=Time.get_ticks_msec()
	var config_path:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("config="): config_path=arg.get_slice("=",1)
		if arg.begins_with("label="): root_label=arg.get_slice("=",1)
		if arg.begins_with("seeds="): run_seed=int(arg.get_slice("=",1))
		if arg.begins_with("reference="): reference_path=arg.get_slice("=",1)
		if arg.begins_with("days="):
			days=[]
			for day in arg.get_slice("=",1).split(","): days.append(int(day))
	var configs: Array=JSON.parse_string(FileAccess.get_file_as_string(config_path))
	var original:=Difficulty.catalog.duplicate(true)
	cosmetic_controller=load("res://tools/tests/V130RB04FastController.gd")
	cosmetic_controller.take_over_path("res://scripts/game/ApprovedBattleController.gd")
	for config in configs:
		variant=config; rows=[]; purchases=[]
		Difficulty.catalog=original.duplicate(true)
		var level: String=config.get("difficulty","normal")
		for rule in config.get("combat_rules",{}):
			Difficulty.catalog.levels[level].combat_rules[rule].merge(config.combat_rules[rule],true)
			for key in config.combat_rules[rule]:
				expect(Difficulty.catalog.levels[level].combat_rules[rule][key]==config.combat_rules[rule][key],"probe combat rule override "+str(rule)+str(key))
		if config.has("hp") or config.has("attack"):
			Difficulty.catalog.levels[level].date_ranges=[{"from_day":1,"to_day":30,"scales":{"hp":config.get("hp",1.0),"attack":config.get("attack",1.0)}}]
		label=root_label+"/"+str(config.id)
		await create_game(); await campaign()
		write_json("checks",{"checks":checks,"failures":failures,"config":config})
		game._shutdown_audio_for_exit(); game.campaign_autosave_pending=false
		game.queue_free(); await frames(5)
	Difficulty.catalog=original
	get_tree().quit(0 if failures.is_empty() else 1)

func trial_days() -> Array: return days

func trial_reference_path() -> String:
	return reference_path if reference_path!="" else super.trial_reference_path()

func place_defenders(v: Node) -> void:
	GameState.difficulty=variant.get("difficulty","normal")
	# Recorded DAY30 entry already passed DAY29; this gate grants no reward.
	if GameState.day==30: game.campaign_final_preparation_confirmed=true
	var ids: Array=game.monster_roster.keys(); ids.sort()
	for id in ids:
		for tier in Traits.pending(id,game.monster_roster[id]):
			var choice: Dictionary=Traits.choices(id,int(tier))[0]
			expect(game._choose_monster_trait(id,choice.id),"probe fixed trait "+id)
	await super.place_defenders(v)

func configure_trial_battle(b: RefCounted) -> void:
	seed(run_seed+GameState.day*1000)
	var entries: Array=[]
	# Original 0182 normal schedules are neutral. Other references must declare
	# the scales already baked into their packets, so candidates apply once.
	expect(current_reference.difficulty=="normal" or current_reference.has("probe_source_scales"),"non-normal probe reference declares recorded scales")
	var source: Dictionary=current_reference.get("probe_source_scales",{"hp":1.0,"attack":1.0})
	for packet in current_reference.schedule:
		if packet.get("difficulty_elite",false): continue
		var entry: Dictionary=packet.duplicate(true)
		entry.hp_scale=float(entry.get("hp_scale",1.0))/float(source.hp)
		entry.atk_scale=float(entry.get("atk_scale",1.0))/float(source.attack)
		for route in entry.get("grade_routes",{}).values():
			if route.has("hp_scale"): route.hp_scale=float(route.hp_scale)/float(source.hp)
			if route.has("atk_scale"): route.atk_scale=float(route.atk_scale)/float(source.attack)
		entry.count=1; entry.spawn_delay=float(packet.time); entry.spawn_jitter=0.0
		entries.append(entry)
	game.wave_manager.setup(GameState.day,{"day_"+str(GameState.day):entries},{},GameState.difficulty_scales())
	var budget:=0
	for entry in current_reference.schedule:
		if not entry.get("difficulty_elite",false): budget+=maxi(5,int(b._scaled_enemy_stats(entry.enemy_id,entry).get("exp",0))/3)
	game.battle_shared_exp_budget=budget; game.battle_earned_shared_exp=0
	game.battle_schedule_exp_weight=float(budget)/maxf(1.0,float(_schedule_weight(b)))
	if variant.get("isolate_false_goal",false):
		var keep: Array=[]
		for unit in game.monster_units:
			if unit.unit_id in ["crumpled_map","slime","imp","bridge_troll"]:
				keep.append(unit)
				if unit.unit_id=="crumpled_map" and variant.get("disable_wrong_way",false): unit.set_skill_cooldown("wrong_way",10000)
			else: unit.free()
		game.monster_units=keep
		var count:=int(variant.get("isolate_enemy_count",1))
		game.wave_manager.schedule=[]
		for index in range(count): game.wave_manager.schedule.append({"enemy_id":"explorer","time":0})
		game.wave_manager.next_index=count; game.wave_manager.total_to_spawn=count
		for index in range(count):
			b.spawn_enemy("explorer",{})
			var foe: Node=game.enemy_units[-1]
			foe.hp=int(variant.get("isolate_enemy_hp",89)); foe.max_hp=maxi(foe.max_hp,foe.hp)
			foe.position=b.map.world(Vector2i(44,int(variant.get("isolate_cell_y",9))))+Vector2(0,index*12)
			foe.goal_room="throne"
			foe.set_meta("throne_door",str(variant.get("throne_door","W")))
			b.move_unit_to_room(foe,"throne")
		b.set_meta("record_navigation_trace",true)

func _schedule_weight(b: RefCounted) -> int:
	var total:=0
	for entry in game.wave_manager.schedule: total+=maxi(5,int(b._scaled_enemy_stats(entry.enemy_id,entry).get("exp",0))/3)
	return total

func write_json(id: String,data) -> void:
	var folder: String="res://tmp/v140_stage5/"+label+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	var file:=FileAccess.open(folder+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"\t",false)); file.close()
