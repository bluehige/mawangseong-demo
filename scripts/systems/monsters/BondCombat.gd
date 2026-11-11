extends RefCounted
const Bond = preload("res://scripts/systems/monsters/MonsterBond.gd")
var effects: Dictionary = {}
var barrier := 0
var first_used := false
var endure_used := false
var rally_used := false
var badge: Label

func setup(unit: Node, rank: int) -> void:
	effects = Bond.catalog.effects.get(str(clampi(rank,0,4)),{}).duplicate(true)
	barrier = roundi(unit.max_hp*float(effects.get("barrier_ratio",0)))
	if rank<=0: return
	badge = Label.new()
	badge.name = "BondEffectBadge"
	badge.position = Vector2(0,32); badge.size = Vector2(200,36)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_font_size_override("font_size",22)
	badge.add_theme_color_override("font_color",Color("#ffd5a1"))
	badge.add_theme_color_override("font_outline_color",Color("#18101c"))
	badge.add_theme_constant_override("outline_size",3)
	unit.name_label.add_child(badge)
	badge.text = Bond.text("bond_barrier_absorbed")+" "+str(barrier)

func record(unit: Node, key: String, amount: int) -> void:
	if amount<=0: return
	var root = unit._game_root()
	if root!=null: root._record_monster_contribution(unit.unit_id,key,amount)
	if is_instance_valid(badge): badge.text = Bond.text(key)+" "+str(amount)

func incoming(unit: Node, amount: int) -> int:
	if amount<=0 or effects.is_empty(): return amount
	var remaining := amount
	if not first_used and float(effects.get("first_hit_reduction",0))>0:
		first_used = true
		var blocked := roundi(remaining*float(effects.first_hit_reduction))
		remaining -= blocked
		record(unit,"bond_first_guard",blocked)
	var blocked := mini(barrier,remaining)
	barrier -= blocked; remaining -= blocked
	record(unit,"bond_barrier_absorbed",blocked)
	if float(unit.hp)/maxi(1,unit.max_hp)<=float(effects.get("low_hp_threshold",0)):
		if not rally_used and float(effects.get("rally_heal_ratio",0))>0:
			rally_used = true
			var healed := mini(unit.max_hp-unit.hp,roundi(unit.max_hp*float(effects.rally_heal_ratio)))
			unit.hp += healed
			record(unit,"bond_rally_healing",healed)
		if not endure_used and bool(effects.get("endure",false)) and remaining>=unit.hp:
			endure_used = true
			remaining = maxi(0,unit.hp-1)
			record(unit,"bond_endure",1)
			var root = unit._game_root()
			if root!=null:
				root._log(root._monster_companion_name(unit.unit_id)+": "+Bond.text("endure_line"))
				root.v130r_story.bark(root,unit,"hp_below_30")
	return remaining
