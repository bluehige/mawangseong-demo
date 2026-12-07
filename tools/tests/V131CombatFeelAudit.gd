extends Node
const Actor = preload("res://scripts/units/ApprovedBattleUnit.gd")
const Audio = preload("res://scripts/audio/CombatAudioProfile.gd")

func _ready() -> void:
	call_deferred("run")

func run() -> void:
	var rows: Array = []
	var active: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v130r/upkeep.json")).monsters
	for faction in ["monster","enemy"]:
		var definitions: Dictionary = DataRegistry.monsters if faction=="monster" else DataRegistry.enemies
		var ids: Array = active.keys() if faction=="monster" else definitions.keys()
		ids.sort()
		for id in ids:
			var unit := Actor.new()
			add_child(unit)
			unit.unit_id = str(id); unit.faction = faction
			unit._configure_combat_sprite(str(definitions[id].get("sprite","")))
			unit.set_physics_process(false)
			var frames: SpriteFrames = unit.sprite.sprite_frames
			var animations := {}
			for animation in ["attack_down","attack_down_ne","down","down_ne"]:
				if not frames.has_animation(animation): continue
				var seconds := 0.0
				for i in frames.get_frame_count(animation): seconds += frames.get_frame_duration(animation,i)/frames.get_animation_speed(animation)
				animations[animation] = {"frames":frames.get_frame_count(animation),"fps":frames.get_animation_speed(animation),"seconds":seconds,"loop":frames.get_animation_loop(animation)}
			var kind := "projectile" if id=="imp" and faction=="monster" else "melee"
			rows.append({"id":id,"name":definitions[id].get("display_name",id),"faction":faction,
				"path":unit.sprite_path,"quarter_art":unit.quarter_art,"animations":animations,
				"attack_family":Audio.attack_family(id,kind),"impact_material":Audio.impact_material(id),
				"contact_kind":kind,"attack_interval":definitions[id].get("attack_interval",1.0),"max_hp":definitions[id].get("max_hp",100),"atk":definitions[id].get("atk",10),"def":definitions[id].get("def",0)})
			unit.free()
	var out := FileAccess.open("res://tmp/v131_feel/audit-rows.json",FileAccess.WRITE)
	out.store_string(JSON.stringify(rows,"\t")); out.close()
	print("FEEL_AUDIT monsters=",active.size()," enemies=",DataRegistry.enemies.size()," rows=",rows.size())
	get_tree().quit()
