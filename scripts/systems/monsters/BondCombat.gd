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
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_font_size_override("font_size",UISettings.scaled_font_size(22))
	badge.add_theme_color_override("font_color",Color("#ffd5a1"))
	badge.add_theme_color_override("font_outline_color",Color("#18101c"))
	badge.add_theme_constant_override("outline_size",3)
	unit.name_label.add_child(badge)
	badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	label_text(Bond.text("bond_barrier_absorbed")+" "+str(barrier))

func label_text(value: String) -> void:
	if not is_instance_valid(badge): return
	badge.text = value
	var pixels := badge.get_theme_font_size("font_size")
	var width := maxf(200,badge.get_theme_font("font").get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x+8)
	badge.offset_left=-width/2; badge.offset_right=width/2
	badge.offset_top=32; badge.offset_bottom=32+badge.get_theme_font("font").get_height(pixels)+4

func record(unit: Node, key: String, amount: int) -> void:
	if amount<=0: return
	var root = unit._game_root()
	if root!=null: root._record_monster_contribution(unit.unit_id,key,amount)
	if is_instance_valid(badge): badge.show()
	label_text(Bond.text(key)+" "+str(amount))

func _play_endure_visual(unit: Node) -> void:
	if not is_instance_valid(unit) or not unit.is_inside_tree(): return
	var sprite = unit.get("sprite")
	if sprite != null and is_instance_valid(sprite):
		sprite.modulate = Color(1.4, 1.25, 0.7)
		var st := unit.create_tween()
		st.tween_property(sprite, "modulate", Color.WHITE, 0.45)
	if is_instance_valid(badge):
		badge.add_theme_color_override("font_color", Color("#ffe98a"))
		badge.pivot_offset = badge.size * 0.5
		badge.scale = Vector2(1.25, 1.25)
		var bt := badge.create_tween()
		bt.tween_property(badge, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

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
	if barrier <= 0 and is_instance_valid(badge) and badge.text.begins_with(Bond.text("bond_barrier_absorbed")):
		badge.hide()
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
			_play_endure_visual(unit)
			var root = unit._game_root()
			if root!=null:
				root._log(root._monster_companion_name(unit.unit_id)+": "+Bond.endure_line(unit.unit_id))
				root.v130r_story.bark(root,unit,"hp_below_30")
	return remaining
