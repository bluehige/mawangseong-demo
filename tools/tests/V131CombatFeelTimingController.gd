extends "res://scripts/game/ApprovedBattleController.gd"
## Keep the production map, AI, effects, RNG and all clocks. Omit actor raster UI.
func make_unit(id: String, stats: Dictionary, faction: String, room_id: String) -> Node:
	var unit = preload("res://tools/tests/V130RB04FastUnit.gd").new()
	unit.battle_map=map; unit.battle_runtime=self
	actors.add_child(unit); unit.setup(id,stats,faction,room_id)
	unit.attach_map_visuals(visuals)
	_configure_combat_feel(unit)
	root._connect_combat_unit(unit)
	return unit
