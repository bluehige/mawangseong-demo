extends Node
const Waves = preload("res://scripts/combat/WaveManager.gd")
var checks := 0
var failures: Array = []

func expect(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message); push_error(message)

func _ready() -> void:
	var original := {"enemy_id":"explorer","count":3,"spawn_delay":4.0,"spawn_interval":2.0,"hp_scale":2.0,"atk_scale":.8,"grade_routes":{"C":{"hp_scale":4.0,"atk_scale":1.6,"waypoint_room_id":"watchtower"}}}
	var unchanged: Dictionary=original.duplicate(true)
	expect(Waves.entry_for_difficulty(original,{})==original,"normal boundary preserves every field")
	expect(Waves.entry_for_difficulty(original,{"count":1,"interval":1,"hp":1,"attack":1})==original,"explicit neutral scales preserve every field")
	var scaled: Dictionary=Waves.entry_for_difficulty(original,{"count":2,"interval":.5,"hp":1.5,"attack":1.25})
	expect(scaled.count==6 and scaled.spawn_interval==1,"count and interval scale at one boundary")
	expect(is_equal_approx(scaled.hp_scale,3) and is_equal_approx(scaled.atk_scale,1),"base wave enemy stats scale")
	expect(is_equal_approx(scaled.grade_routes.C.hp_scale,6) and is_equal_approx(scaled.grade_routes.C.atk_scale,2),"C route overrides receive the same enemy stat multipliers")
	expect(scaled.spawn_delay==4 and scaled.enemy_id=="explorer","timing origin and composition remain intact")
	var manager = Waves.new()
	manager.setup(30,{"day_30":[original]},{},{"count":2,"interval":.5})
	expect(manager.total_to_spawn==6 and manager.schedule[5].time==9,"scaled schedule has six distinct authored times")
	var saved: Array=manager.schedule.duplicate(true)
	manager.setup_from_schedule(saved)
	expect(manager.schedule==saved and manager.total_to_spawn==6,"prepared schedule restore does not apply scaling twice")
	manager.setup(29,{"day_29":[]},{},{"count":3,"hp":3})
	expect(manager.schedule.is_empty(),"DAY29 remains empty under non-neutral scales")
	expect(original==unchanged,"difficulty preparation never mutates catalog")
	var route_only := {"hp_scale":4.0,"atk_scale":2.0,"grade_routes":{"C":{"waypoint_room_id":"barracks"},"D":{"hp_scale":6.0}}}
	var inherited: Dictionary=Waves.entry_for_difficulty(route_only,{"hp":1.5,"attack":2})
	expect(inherited.hp_scale==6 and inherited.atk_scale==4,"base stats remain available to route-only grades")
	expect(inherited.grade_routes.C==route_only.grade_routes.C,"route-only override cannot shadow inherited stats")
	expect(inherited.grade_routes.D.hp_scale==9 and not inherited.grade_routes.D.has("atk_scale"),"partial stat override scales only its authored key")
	for path in ["res://data/waves.json","res://data/v122/dual_front_day01_05_waves.json"]:
		var catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
		for day in catalog:
			for entry in catalog[day]:
				expect(Waves.entry_for_difficulty(entry,{})==entry,"every current normal entry is preserved exactly")
	var file := FileAccess.open("user://wave_checks.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures})); file.close()
	print("BALANCE_WAVES checks=",checks," failures=",failures.size())
	get_tree().quit(0 if failures.is_empty() else 1)
