extends "res://tools/tests/V130RB04Campaign.gd"
## Observe the existing bot. Never replace product growth or combat methods.
var day_start := {}
var resource_events: Array = []
var previous_wallet := {}

func create_game() -> void:
	await super.create_game()
	previous_wallet={"gold":GameState.gold,"mana":GameState.mana,"food":GameState.food,"infamy":GameState.infamy}
	SignalBus.resources_changed.connect(_resource_changed)

func _resource_changed() -> void:
	var now := {"gold":GameState.gold,"mana":GameState.mana,"food":GameState.food,"infamy":GameState.infamy}
	var delta := {}
	for key in now: delta[key]=int(now[key])-int(previous_wallet.get(key,now[key]))
	resource_events.append({"day":GameState.day,"screen":game.current_screen,"delta":delta,"after":now})
	previous_wallet=now

func state_snapshot() -> Dictionary:
	var v := view()
	return {"day":GameState.day,"roster":game.monster_roster.duplicate(true),
		"wallet":{"gold":GameState.gold,"mana":GameState.mana,"food":GameState.food,"infamy":GameState.infamy},
		"layout":Buildings.snapshot(v.placement) if v!=null else {},
		"facility_stats":game.facility_effect_stats.duplicate(true),
		"promotion_limit":game._promotion_limit_for_current_day(),
		"screen":game.current_screen}

func new_game() -> void:
	await super.new_game()
	day_start=state_snapshot()

func auxiliary() -> void:
	await super.auxiliary()
	if game.current_screen=="management":
		day_start=state_snapshot()

func write_entry_snapshot(_v: Node) -> bool:
	# No RNG scans or checkpoint serialization are needed for this continuous run.
	return true

func battle_day() -> Dictionary:
	var entry := state_snapshot()
	var event_start := resource_events.size()
	var result: Dictionary=await super.battle_day()
	result["resource_event_start"]=event_start
	result["resource_event_end"]=resource_events.size()
	result["day_start"]=day_start.duplicate(true)
	result["entry"]=entry
	result["growth"]=game.last_growth_summary.duplicate(true)
	result["contributions"]=game.battle_contribution_stats.duplicate(true)
	result["rewards_pending_after"]=game.rewards_pending.duplicate(true)
	result["post_battle"]=state_snapshot()
	result["killed_observed"]=game._count_downed_enemies() if not result.get("preparation_only",false) else 0
	result["facility_labels"]=[]
	for kind in ["Label","RichTextLabel"]:
		for node in game.ui_layer.find_children("*",kind,true,false):
			if str(node.text).contains("시설 기여"):
				result.facility_labels.append({"text":node.text,"visible":node.is_visible_in_tree(),"path":str(node.get_path())})
	var feedback: Node = game.ui_layer.find_child("ResultFacilityFeedback",true,false)
	result["facility_feedback_label"]={"text":feedback.text,"visible":feedback.is_visible_in_tree()} if feedback!=null else {}
	return result

func _capture_day_end() -> void:
	if rows.is_empty() or not is_instance_valid(game): return
	var row: Dictionary=rows[-1]
	if row.day!=GameState.day: return
	row["day_end"]=state_snapshot()
	row["growth_final"]=game.last_growth_summary.duplicate(true)
	row["focus_applied"]=game.result_growth_choice_applied
	row["focus_monster"]=game.result_growth_choice_monster_id
	# The inherited campaign calls drain immediately after its normal focus choice,
	# before continuing. Persist that final state without changing its choices.

func drain() -> void:
	_capture_day_end()
	await super.drain()
	_capture_day_end()
	if not rows.is_empty(): write_json("days",rows)

func frames(n: int = 4) -> void:
	_capture_day_end()
	await super.frames(n)
	_capture_day_end()

func write_json(id: String, data) -> void:
	var folder := "res://tmp/v140_baseline/"+label+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	var f := FileAccess.open(folder+id+".json",FileAccess.WRITE)
	f.store_string(JSON.stringify(data,"\t")); f.close()
	if id=="days":
		var events := FileAccess.open(folder+"resource_events.json",FileAccess.WRITE)
		events.store_string(JSON.stringify(resource_events,"\t")); events.close()
