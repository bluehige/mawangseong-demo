extends RefCounted
## Cosmetic clock and fixed sprite pool. Never changes actors or gameplay RNG.
const DATA_PATH := "res://data/v131_combat_effects.json"
var data: Dictionary
var frames: Dictionary = {}
var slots: Array[Dictionary] = []
var trails: Array[Dictionary] = []
var deaths: Array[Dictionary] = []
var emitted := {}
var peak_active := 0
var dropped := 0
var reused := 0
var priority_replaced := 0
var spatial_dropped := 0

func visible_limit() -> int:
	if UISettings.is_mobile_input(): return 10 if UISettings.reduce_combat_effects else 16
	return 12 if UISettings.reduce_combat_effects else 32 if UISettings.combat_effect_intensity=="strong" else 24

func setup(parent: Node2D) -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	for id in data.sheets:
		var entry: Dictionary = data.sheets[id]
		var texture: Texture2D = load(entry.path)
		var animation := SpriteFrames.new()
		animation.set_animation_loop("default",false)
		animation.set_animation_speed("default",4.0/float(entry.seconds))
		for index in 4:
			var frame := AtlasTexture.new()
			frame.atlas = texture
			frame.region = Rect2(Vector2(index%2,index/2)*texture.get_size()/2,texture.get_size()/2)
			frame.filter_clip = true
			animation.add_frame("default",frame)
		frames[id] = animation
	for index in int(data.pool_limit):
		var sprite := AnimatedSprite2D.new()
		sprite.name = "V131ContactSpark" if index==0 else "V131Effect%02d" % index
		sprite.z_index = 3600-parent.z_index
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sprite.hide(); parent.add_child(sprite)
		slots.append({"sprite":sprite,"age":-1.0,"id":"","uses":0,"seconds":0.0,"priority":0})

func profile(attacker_id: String, material: String, outcome: String, contact_kind: String) -> Dictionary:
	var family := CombatAudioProfile.attack_family(attacker_id,contact_kind)
	var id: String = data.families.get(family,"slash")
	if data.elements.has(attacker_id): id = data.elements[attacker_id]
	for keyword in data.contact_elements:
		if keyword in contact_kind: id = data.contact_elements[keyword]; break
	var result := {"base":id,"secondary":data.materials.get(material,""),"scale":1.0}
	if outcome=="blocked":
		result.base = data.outcomes.blocked; result.secondary = ""; result.scale = .65
	elif outcome=="strong":
		result.secondary = data.outcomes.strong; result.scale = 1.15
	# Death retains the weapon hit. Smoke follows two down frames, separately.
	return result

func emit(id: String, point: Vector2, body_height: float, multiplier: float = 1.0, angle: float = 0.0, priority: int = 1) -> AnimatedSprite2D:
	if not frames.has(id) or UISettings.combat_effect_strength()==0: return null
	if id in ["dust","projectile_tail"]: priority = 0
	var nearby: Array[Dictionary] = []
	for slot in slots:
		if float(slot.age)>=0 and slot.sprite.position.distance_squared_to(point)<14400: nearby.append(slot)
	var local_limit := 2 if UISettings.reduce_combat_effects else 4
	if nearby.size()>=local_limit or active_count()>=visible_limit():
		var candidates: Array = nearby if nearby.size()>=local_limit else slots
		var replace: Dictionary = {}
		for slot in candidates:
			if float(slot.age)<0 or int(slot.priority)>=priority: continue
			if replace.is_empty() or int(slot.priority)<int(replace.priority): replace=slot
		if replace.is_empty():
			dropped+=1; spatial_dropped+=int(nearby.size()>=local_limit); return null
		replace.age=-1.0; replace.sprite.hide(); priority_replaced+=1
	for slot in slots:
		if float(slot.age)>=0.0: continue
		var sprite: AnimatedSprite2D = slot.sprite
		if int(slot.uses)>0: reused += 1
		slot.uses += 1; slot.age = 0.0; slot.id = id
		slot.priority = priority
		sprite.set_meta("effect_lease",int(slot.uses))
		slot.seconds = float(data.sheets[id].seconds)
		sprite.sprite_frames = frames[id]; sprite.frame = 0; sprite.pause()
		sprite.position = point; sprite.rotation = angle
		var width: float = body_height*float(data.sheets[id].body_width)*multiplier*sqrt(UISettings.combat_effect_strength())
		if UISettings.reduce_combat_effects: width *= float(data.reduce.size)
		sprite.scale = Vector2.ONE*width/sprite.sprite_frames.get_frame_texture("default",0).get_width()
		sprite.modulate = Color(1,1,1,float(data.reduce.brightness) if UISettings.reduce_combat_effects else 1.0)
		sprite.set_meta("sheet_lifetime",slot.seconds); sprite.set_meta("effect_id",id)
		sprite.show()
		emitted[id] = int(emitted.get(id,0))+1
		peak_active = maxi(peak_active,active_count())
		return sprite
	dropped += 1
	return null

func active_count() -> int:
	var count := 0
	for slot in slots:
		if float(slot.age)>=0.0: count += 1
	return count

func release(sprite: AnimatedSprite2D) -> void:
	for slot in slots:
		if slot.sprite==sprite: slot.age = -1.0; sprite.hide(); return

func contact(target: Node, attacker_id: String, outcome: String, kind: String, source: Vector2) -> void:
	var rule := profile(attacker_id,CombatAudioProfile.impact_material(target.unit_id),outcome,kind)
	var point: Vector2 = target.position+target.combat_anchor_local("body")
	var height: float = target.Presentation.battle_height(target.unit_id)
	var angle := 0.0
	if rule.base in ["slash","claw_bite"]: angle = clampf((target.position-source).angle()*.2,-.4,.4)
	emit(rule.base,point,height,float(rule.scale),angle,3 if outcome=="strong" or kind.begins_with("skill") else 2)
	if str(rule.secondary)!="": emit(rule.secondary,point,height,1.2 if outcome=="strong" else .45,0,2 if outcome=="strong" else 1)
	if outcome=="strong": emit("dust",target.position,height,.65)
	elif outcome=="normal" and kind in ["melee","skill_melee","counter"]: emit("dust",target.position,height,.32)

func trail(projectile: Node2D, body_height: float) -> void:
	if trails.size()>=int(data.trail_limit): return
	trails.append({"projectile":weakref(projectile),"lease":projectile.get_meta("effect_lease",0),"height":body_height,"clock":0.0})

func down(unit: Node) -> void:
	if unit.escaped: return
	if deaths.any(func(entry): return entry.unit.get_ref()==unit): return
	deaths.append({"unit":weakref(unit),"age":0.0,"smoke":false,"monster":unit.faction=="monster"})
	unit.sprite.pause(); unit.sprite.frame = 0
	unit.map_visual.modulate = Color.WHITE
	emit("dust",unit.position,unit.Presentation.battle_height(unit.unit_id),.6)

func tick(delta: float) -> void:
	if active_count()>visible_limit():
		var ordered := slots.duplicate()
		ordered.sort_custom(func(a,b): return int(a.priority)>int(b.priority))
		var count := 0
		for slot in ordered:
			if float(slot.age)<0: continue
			count+=1
			if count>visible_limit(): slot.age=-1.0; slot.sprite.hide()
	if UISettings.combat_effect_strength()==0:
		for slot in slots: slot.age=-1.0; slot.sprite.hide()
		trails.clear()
	for slot in slots:
		if float(slot.age)<0.0: continue
		slot.age += delta
		if float(slot.age)+.000001>=float(slot.seconds):
			slot.sprite.hide(); slot.age = -1.0
		else:
			slot.sprite.frame = mini(3,int(float(slot.age)/float(slot.seconds)*4))
	for index in range(trails.size()-1,-1,-1):
		var entry: Dictionary = trails[index]
		var projectile: Node2D = entry.projectile.get_ref()
		if not is_instance_valid(projectile) or not projectile.visible or projectile.get_meta("effect_lease",0)!=entry.lease:
			trails.remove_at(index); continue
		entry.clock -= delta
		if float(entry.clock)<=0.0:
			entry.clock = float(data.trail_interval)
			if projectile.visible: emit(data.outcomes.projectile_tail,projectile.position,float(entry.height),.24,projectile.rotation+PI)
	for index in range(deaths.size()-1,-1,-1):
		var entry: Dictionary = deaths[index]
		var unit: Node = entry.unit.get_ref()
		if not is_instance_valid(unit) or not unit.down:
			if is_instance_valid(unit): unit.map_visual.modulate = Color.WHITE; unit.sprite.play()
			deaths.remove_at(index); continue
		entry.age += delta
		unit.sprite.pause()
		var custom: bool = unit.sprite.animation.begins_with("death") or unit.sprite.animation.begins_with("vanish")
		var down_seconds := 2.0*float(data.death.frame_seconds)
		if custom:
			var suffix := "_ne" if unit.sprite.animation.ends_with("_ne") else ""
			var death_name := "death"+suffix
			var death_seconds: float = unit.sprite.sprite_frames.get_frame_count(death_name)/unit.sprite.sprite_frames.get_animation_speed(death_name)
			var vanish_name := "vanish"+suffix
			var has_vanish: bool = unit.sprite.sprite_frames.has_animation(vanish_name)
			down_seconds = death_seconds
			var elapsed := float(entry.age)
			if has_vanish and elapsed>=death_seconds:
				unit._play_animation(vanish_name); unit.sprite.pause()
				elapsed -= death_seconds
			if has_vanish: down_seconds += unit.sprite.sprite_frames.get_frame_count(vanish_name)/unit.sprite.sprite_frames.get_animation_speed(vanish_name)
			unit.sprite.frame = mini(unit.sprite.sprite_frames.get_frame_count(unit.sprite.animation)-1,int(elapsed*unit.sprite.sprite_frames.get_animation_speed(unit.sprite.animation)))
		else:
			unit.sprite.frame = mini(1,unit.sprite.sprite_frames.get_frame_count(unit.sprite.animation)-1) if float(entry.age)>=float(data.death.frame_seconds) else 0
		if float(entry.age)<down_seconds: continue
		if bool(entry.monster):
			# Recoverable allies remain readable; do not present a permanent death.
			unit.map_visual.modulate = Color(.64,.78,.75,.85)
			deaths.remove_at(index); continue
		if not bool(entry.smoke):
			emit(data.outcomes.death,unit.position+unit.combat_anchor_local("body"),unit.Presentation.battle_height(unit.unit_id))
			entry.smoke = true
		var alpha := 1.0-clampf((float(entry.age)-down_seconds)/float(data.death.fade_seconds),0,1)
		unit.map_visual.modulate.a = alpha
		if is_instance_valid(unit.silhouette): unit.silhouette.hide()
		if alpha<=0.0: deaths.remove_at(index)

func dispose() -> void:
	for slot in slots:
		if is_instance_valid(slot.sprite): slot.sprite.queue_free()
	slots.clear(); trails.clear(); deaths.clear()
