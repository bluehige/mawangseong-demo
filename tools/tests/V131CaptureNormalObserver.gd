extends Node
## Inert without the explicit flag. Only the disposable normal-export copy adds
## this observer beside its ordinary GameRoot; Main/GameRoot startup stays live.
func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--aspect-measure"): return
	for i in 5: await get_tree().process_frame
	get_tree().root.add_child(load("res://scripts/qa/V131CaptureAspectProbe.gd").new())
