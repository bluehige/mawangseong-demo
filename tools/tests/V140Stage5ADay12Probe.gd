extends "res://tools/tests/V140Stage45BBattleProbe.gd"
var order_mode := "sorted"

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("order="): order_mode=arg.get_slice("=",1)
	await super.run()

func trial_days() -> Array: return [12]

func place_defenders(v: Node) -> void:
	if order_mode=="original":
		var ordered: Dictionary={}
		for unit in current_reference.units_after:
			if unit.faction!="monster": continue
			for id in frozen_assignments:
				if v.monster_ui.members[id].species_id==unit.id: ordered[id]=frozen_assignments[id]
		for id in frozen_assignments:
			if not ordered.has(id): ordered[id]=frozen_assignments[id]
		frozen_assignments=ordered
	await super.place_defenders(v)

func write_json(id: String,data) -> void:
	var folder: String="res://tmp/v140_stage5a/day12_"+order_mode+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	var file:=FileAccess.open(folder+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"\t",false)); file.close()
