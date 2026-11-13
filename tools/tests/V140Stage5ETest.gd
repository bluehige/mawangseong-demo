extends Node
const Waves=preload("res://scripts/combat/WaveManager.gd")
const Difficulty=preload("res://scripts/systems/Difficulty.gd")
var checks:=0
var failures: Array[String]=[]
func expect(ok: bool,message: String) -> void:
	checks+=1
	if not ok:failures.append(message);print("FAIL ",message)
func _ready() -> void:
	var entries:={"day_12":[{"enemy_id":"explorer","count":3,"spawn_delay":10.0,"spawn_interval":4.0,"hp_scale":1.2,"atk_scale":1.3}]}
	var neutral:=Waves.new();neutral.setup(12,entries)
	var explicit:=Waves.new();explicit.setup(12,entries,{}, {"timeline":1.0})
	expect(neutral.schedule==explicit.schedule,"missing timeline preserves exact legacy neutral packets")
	var compressed:=Waves.new();compressed.setup(12,entries,{}, {"timeline":.5})
	expect(compressed.total_to_spawn==neutral.total_to_spawn,"timeline never removes enemies")
	for i in neutral.schedule.size():
		var before: Dictionary=neutral.schedule[i].duplicate(true)
		var after: Dictionary=compressed.schedule[i].duplicate(true)
		expect(is_equal_approx(float(after.time),float(before.time)*.5),"authored delays and intervals compressed together "+str(i))
		before.erase("time");after.erase("time")
		expect(before==after,"timeline changes no stats/roles/rewards "+str(i))
	var intervals:=Waves.new();intervals.setup(12,entries,{}, {"interval":.5})
	expect(is_equal_approx(float(intervals.schedule[0].time),10.0),"legacy interval still leaves first authored delay intact")
	expect(is_equal_approx(float(intervals.schedule[-1].time),14.0),"legacy interval still scales only spacing")
	var original:=Difficulty.catalog.duplicate(true)
	Difficulty.catalog.levels.normal.date_ranges=[{"from_day":12,"to_day":12,"scales":{"timeline":.6}}]
	expect(not Difficulty.scales("normal",11).has("timeline"),"date pacing absent before interval")
	expect(is_equal_approx(float(Difficulty.scales("normal",12).timeline),.6),"date pacing reader passes optional timeline")
	expect(not Difficulty.scales("normal",13).has("timeline"),"date pacing absent after interval")
	Difficulty.catalog=original
	for id in Difficulty.IDS:
		for day in range(1,31):
			var matching:=0
			for period in Difficulty.definition(id).get("date_ranges",[]):
				if day>=int(period.from_day) and day<=int(period.to_day):matching+=1
			expect(matching==1,"exactly one tuned date range "+id+str(day))
			var scales: Dictionary=Difficulty.scales(id,day)
			for axis in ["hp","attack","count","interval","timeline"]:expect(float(scales.get(axis,1))>0,"positive tuned axis "+id+str(day)+axis)
	var output:=OS.get_environment("MAWANG_QA_OUTPUT")
	var folder: String="res://"+(output if output!="" else "tmp/v140_stage5e")+"/pacing_checks/"
	DirAccess.make_dir_recursive_absolute(folder)
	var file:=FileAccess.open(folder+"checks.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures},"\t"));file.close()
	print("V140Stage5ETest ",checks," checks / ",failures.size()," failures")
	get_tree().quit(0 if failures.is_empty() else 1)
