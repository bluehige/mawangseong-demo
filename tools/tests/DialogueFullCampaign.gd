extends "res://tools/tests/V130RB04Campaign.gd"
## One production campaign for dialogue progression; no combat-stat overrides.
func write_json(id: String, data) -> void:
	DirAccess.make_dir_recursive_absolute("res://tmp/v131_text/full/campaign")
	var file:=FileAccess.open("res://tmp/v131_text/full/campaign/"+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"\t"));file.close()

func write_entry_snapshot(_v: Node) -> bool:return true

func campaign() -> void:
	await super.campaign()
	expect(game.campaign_completed and GameState.day==30,"full DAY1..30 campaign reaches the authored ending")
	write_json("completion",{"completed":game.campaign_completed,"day":GameState.day,"screen":game.current_screen,"ending":game.resolved_campaign_ending_id,"seed":run_seed})
