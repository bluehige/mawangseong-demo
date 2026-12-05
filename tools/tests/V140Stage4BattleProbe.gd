extends "res://tools/tests/V140Stage1BattleProbe.gd"
## Same seeded three-day bot, with an optional pre-0188 combat control.
func run() -> void:
	if OS.get_cmdline_user_args().has("legacy_facilities=true"):
		var legacy: Script=load("res://tmp/v140_stage1/Stage4LegacyFastController.gd")
		legacy.take_over_path("res://scripts/game/ApprovedBattleController.gd")
		fast=false # The substituted legacy subclass already strips raster work.
	await super.run()

func create_game() -> void:
	# The original observer was run once per process. This short comparison
	# deliberately uses three seeds serially, with one resource observer each.
	if SignalBus.resources_changed.is_connected(_resource_changed): SignalBus.resources_changed.disconnect(_resource_changed)
	await super.create_game()

func write_json(id: String, data) -> void:
	var folder: String="res://tmp/v140_stage1/stage4_battle_"+label+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	var file:=FileAccess.open(folder+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"\t")); file.close()
