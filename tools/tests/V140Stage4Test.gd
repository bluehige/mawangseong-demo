extends "res://tools/tests/V140Stage3Test.gd"
const Facilities = preload("res://scripts/map_builder/ApprovedPlacement.gd")
var facility_proof: Dictionary = {}

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false)
	check_space()
	check_refunds()
	check_traps()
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

func check_refunds() -> void:
	var initial:=Facilities.initial(game,"F")
	expect(Facilities.refund(Facilities.building(initial,"barracks"),initial).is_empty(),"free initial barracks refunds zero")
	var legacy:=Facilities.snapshot(initial)
	for row in legacy.buildings:
		row.erase("payment_recorded"); row.erase("free_initial")
		row.paid=initial.catalog.get(row.kind,{}).get("cost",{}).duplicate()
	var restored:=Facilities.restore(legacy,initial)
	expect(restored.ok and int(Facilities.refund(Facilities.building(restored,"barracks"),restored).get("gold",0))==0,"legacy free building purchase component removed")
	restored.day=7
	var cost:=Facilities.upgrade_cost(restored,Facilities.building(restored,"barracks"))
	var upgraded:=Facilities.upgrade(restored,"barracks")
	expect(upgraded.ok,"free building upgrade allowed")
	for key in cost: expect(Facilities.refund(Facilities.building(upgraded,"barracks"),upgraded)[key]==int(cost[key])/2,"only real upgrade cost refunded "+key)
	var twice:=Facilities.restore(Facilities.snapshot(upgraded),initial)
	expect(Facilities.refund(Facilities.building(twice,"barracks"),twice)==Facilities.refund(Facilities.building(upgraded,"barracks"),upgraded),"migration is idempotent")
	var bought:=Facilities.preview(initial,"watchtower",Vector2i(8,0))
	var purchased: Dictionary=bought.buildings[-1]
	expect(Facilities.refund(purchased,bought).gold==int(initial.catalog.watchtower.cost.gold)/2,"purchased building refunds half actual price")
	var old_upgraded:=legacy.duplicate(true)
	for row in old_upgraded.buildings:
		if row.id=="barracks":
			row.level=2; row.capacity+=1
			for key in cost: row.paid[key]=int(row.paid.get(key,0))+int(cost[key])
	var migrated:=Facilities.restore(old_upgraded,initial)
	for key in cost: expect(Facilities.refund(Facilities.building(migrated,"barracks"),migrated)[key]==int(cost[key])/2,"old upgraded grant refunds upgrades only "+key)

func check_traps() -> void:
	for pair in [[1,14],[2,18],[3,21],[4,25]]: expect(Facilities.Effects.spike_damage(pair[0])==pair[1],"spikes scale with castle stage "+str(pair))
	var s:=Facilities.initial(game,"F")
	var routes:=Facilities.Effects.enemy_route_cells(s)
	var off_route:=0
	for c in s.road_cells:
		if routes.has(c): expect(Facilities.Effects.trap_warning(s,c)=="","route trap has no warning")
		else:
			off_route+=1
			expect(not Facilities.Effects.trap_warning(s,c).is_empty(),"unused side branch warns")
	expect(off_route>0,"F side-road warning is reachable")
	expect(s.catalog.spikes.cost.gold==40 and s.catalog.sticky.cost.gold==60,"established trap prices retained")
