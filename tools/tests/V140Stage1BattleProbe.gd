extends "res://tools/tests/V140Baseline.gd"
## Three-day targeted combat comparison; never a full campaign or a GUI capture.
func run() -> void:
	if OS.get_cmdline_user_args().has("legacy_growth=true"):
		var growth = preload("res://scripts/systems/monsters/MonsterGrowth.gd")
		growth.catalog = growth.catalog.duplicate(true)
		for key in growth.catalog.types:
			growth.catalog.types[key] = {"max_hp":20,"atk":3,"def":1,"skill_effect_per_level":0.0}
		growth.catalog.reward.reserve = 1.0
		growth.catalog.reward.mvp_bonus = 0.0
	await super.run()

func write_json(id: String, data) -> void:
	var folder := "res://tmp/v140_stage1/battle_"+label+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	var file := FileAccess.open(folder+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"\t")); file.close()
