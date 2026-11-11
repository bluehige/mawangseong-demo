extends "res://tools/tests/V140Stage3Test.gd"
const Facilities = preload("res://scripts/map_builder/ApprovedPlacement.gd")
var facility_proof: Dictionary = {}

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false)
	check_space()
	await release()
	facility_proof["checks"]=checks; facility_proof["failures"]=failures
	write_json("res://tmp/v140_stage1/stage4_checks.json",facility_proof)
	print("V140_STAGE4 checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_space() -> void:
	var initial := Facilities.initial(game,"F")
	expect(initial.ok and initial.buildings.size()==6,"F baseline six buildings intact")
	var candidate := initial.duplicate(true)
	expect(Facilities.construction_count(initial)==3,"fixed infrastructure excluded from six-site cap")
	var origins := [Vector2i(8,0),Vector2i(11,0),Vector2i(0,0)]
	for origin in origins:
		candidate=Facilities.preview(candidate,"watchtower",origin)
		expect(candidate.get("ok",false),"three simultaneous road-safe sites "+str(origin)+str(candidate.get("errors",[])))
		if not candidate.get("ok",false): break
	expect(Facilities.construction_count(candidate)==6,"three additional facilities fill cap")
	expect(not Facilities.preview(candidate,"watchtower",Vector2i(0,11)).ok,"new construction respects revised cap")
	var restored:=Facilities.restore(Facilities.snapshot(candidate),initial)
	expect(restored.ok and restored.buildings.size()==9,"old/new full roster restores without deleting buildings")
	Facilities.stage_rule(restored).area_room_count=2
	expect(Facilities.rebuild(restored).ok,"legacy layout above revised cap remains usable")
	facility_proof["space"]={"size":[22,16],"original_buildings":6,"fixed":3,"extra":candidate.get("buildings",[]).size()-6,"origins":str(origins)}
