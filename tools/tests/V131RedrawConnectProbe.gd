extends "res://tools/tests/V131CombatFeelStage2Probe.gd"
## Actual mixed DAY30 uses real attack clocks, with no actor mutations after FPS.
func _ready() -> void:
	if OS.get_cmdline_user_args().has("--redraw-colors"):
		get_tree().root.add_child.call_deferred(load("res://tools/tests/V131RedrawColorProbe.gd").new())
		return
	super._ready()

func stress_and_reduce() -> void:
	pass
