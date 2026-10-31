extends Node
## Wall-clock presentation only. Never owns an action callback or simulation timer.
const ATLAS := "res://assets/sprites/effects/v131_stage4/presentation.png"
const RULES := "res://data/v131_skill_presentation.json"
var battle_ref: WeakRef
var battle: RefCounted:
	get: return battle_ref.get_ref()
var rules: Dictionary
var textures: Array[AtlasTexture] = []
var slots: Array[Dictionary] = []
var pending: Array[Dictionary] = []
var warning: TextureRect
var arrival_label: Label
var arrival_left := 0.0
var warning_left := 0.0
var warning_cooldown := 0.0
var warning_count := 0
var zoom_left := 0.0
var zoom_factor := 1.0
var zoom_count := 0
var slow_left := 0.0
var slow_count := 0
var finishing := false
var cast_count := 0
var arrival_count := 0
var arrival_cooldown := 0.0
var seen_casts := {}
var poses := {}

func setup(controller: RefCounted) -> void:
	battle_ref = weakref(controller)
	process_priority = 100
	rules = JSON.parse_string(FileAccess.get_file_as_string(RULES))
	var atlas: Texture2D = load(ATLAS)
	for index in 4:
		var texture := AtlasTexture.new()
		texture.atlas = atlas
		texture.region = Rect2(Vector2(index%2,index/2)*atlas.get_size()/2,atlas.get_size()/2)
		texture.filter_clip = true
		textures.append(texture)
	for index in 16:
		var sprite := Sprite2D.new()
		sprite.name = "V131SkillMark%02d" % index
		sprite.z_index = 3599-controller.root.effect_root.z_index
		sprite.hide()
		controller.root.effect_root.add_child(sprite)
		slots.append({"sprite":sprite,"age":-1.0,"seconds":0.0,"scale":Vector2.ONE,"kind":0})
	warning = TextureRect.new()
	warning.name = "V131ThroneWarning"
	warning.texture = textures[2]
	warning.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
	warning.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	warning.hide()
	controller.view.add_child(warning)
	warning.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arrival_label = Label.new()
	arrival_label.name = "V131SpecialArrival"
	arrival_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrival_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrival_label.add_theme_font_override("font",controller.UI_FONT)
	arrival_label.add_theme_font_size_override("font_size",UISettings.scaled_font_size(24))
	arrival_label.add_theme_color_override("font_color",Color("ffe2a0"))
	arrival_label.add_theme_color_override("font_outline_color",Color("241522"))
	arrival_label.add_theme_constant_override("outline_size",4)
	arrival_label.hide()
	controller.view.add_child(arrival_label)
	arrival_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	arrival_label.position.y = 85*controller.view.ui_unit

func enabled() -> bool:
	return battle!=null and battle.combat_feel_enabled and UISettings.combat_effect_strength()>0

func mark(kind: int, point: Vector2, width: float, seconds: float) -> void:
	if not enabled(): return
	var near := 0
	var active := 0
	for slot in slots:
		if float(slot.age)<0: continue
		active+=1
		if slot.sprite.position.distance_squared_to(point)<14400: near+=1
	if active>=(4 if UISettings.reduce_combat_effects else 8) or near>=2: return
	for slot in slots:
		if float(slot.age)>=0: continue
		var sprite: Sprite2D = slot.sprite
		sprite.texture = textures[kind]
		sprite.position = point
		var scale := width/textures[kind].get_width()
		if UISettings.reduce_combat_effects: scale *= .75
		slot.scale = Vector2(scale,scale*.5 if kind==0 else scale)
		slot.age = 0.0; slot.seconds = seconds; slot.kind = kind
		sprite.scale = slot.scale
		sprite.modulate = Color(1,1,1,.4 if UISettings.reduce_combat_effects else .85)
		sprite.show()
		return

func skill(caster: Node, id: String, recipients: Array = []) -> void:
	if not enabled() or not is_instance_valid(caster) or id=="": return
	var key := "%d:%s" % [caster.get_instance_id(),id]
	if seen_casts.get(key,-1.0)==battle.root.combat_time: return
	seen_casts[key] = battle.root.combat_time
	cast_count += 1
	var rule: Dictionary = rules.skills.get(id,rules.fallback)
	var height: float = caster.Presentation.battle_height(caster.unit_id)
	mark(0,caster.position,float(rule.radius)*2,.30)
	mark(1,caster.position+caster.combat_anchor_local("body"),height*1.2,.14)
	# Instant skills keep instant gameplay; only the extra visual burst waits.
	var points: Array[Vector2] = []
	for recipient in recipients:
		if is_instance_valid(recipient): points.append(recipient.position+recipient.combat_anchor_local("body"))
	if points.is_empty(): points.append(caster.position+caster.combat_anchor_local("body"))
	if pending.size()<16:
		pending.append({"left":.14,"points":points.slice(0,6),"height":height,"rule":rule})

func impact(target: Node, strong: bool, skill_hit: bool) -> void:
	if not enabled() or UISettings.reduce_combat_effects or not is_instance_valid(target): return
	if strong or skill_hit:
		# Hold the visible pose, not V131CombatFeel.stop_left or action clocks.
		if target.is_alive():
			poses[target.get_instance_id()] = {"unit":weakref(target),"left":.14 if skill_hit else .125,"animation":target.sprite.animation,"frame":target.sprite.frame}
	if strong and zoom_left<=0:
		zoom_left = .12; zoom_count += 1

func arrival(unit: Node, stats: Dictionary) -> void:
	if not enabled() or arrival_cooldown>0: return
	if not bool(stats.get("boss",false)) and not rules.special_enemies.has(unit.unit_id): return
	arrival_cooldown = .8; arrival_count += 1
	arrival_left = .65
	arrival_label.text = battle.root.continuity.localized("특수 적 등장 · ","Special enemy · ","特殊敌人 · ")+LanguageSettings.ui_text(str(stats.get("display_name",unit.display_name)))
	arrival_label.show()
	mark(3,unit.position+unit.combat_anchor_local("body"),unit.Presentation.battle_height(unit.unit_id)*2.0,.65)
	mark(0,unit.position,210,.65)

func throne_hit() -> void:
	if not enabled() or warning_cooldown>0: return
	warning_left = .5; warning_cooldown = 1.25; warning_count += 1
	warning.show()
	# Existing catalog/bus/volume routing. Fixed pitch consumes no gameplay RNG.
	if battle.root.audio_director!=null:
		battle.root.audio_director.play_event("update4.floor_intrusion.alarm",-13.0,"",-1,"combat.v131_throne_warning","v131-throne",1.0)

func last_enemy(unit: Node) -> void:
	if not enabled() or unit.faction!="enemy" or unit.escaped or slow_left>0: return
	if battle.root.enemy_units.any(func(enemy): return is_instance_valid(enemy) and enemy.is_alive()): return
	# A temporary empty lane while a cluster is still spawning is not a wave clear.
	var manager: RefCounted = battle.root.wave_manager
	if not manager.is_done() and float(manager.schedule[manager.next_index].time)-manager.elapsed<.4: return
	slow_count += 1
	slow_left = 0.0 if UISettings.reduce_combat_effects else .4
	mark(3,unit.position+unit.combat_anchor_local("body"),unit.Presentation.battle_height(unit.unit_id)*1.7,.4)

func visual_scale() -> float:
	return .25 if slow_left>0 and not UISettings.reduce_combat_effects else 1.0

func _process(delta: float) -> void:
	if battle==null or not is_instance_valid(battle.view): return
	if UISettings.reduce_combat_effects and zoom_left>0:
		reset_camera(); slow_left=0; poses.clear()
	if not finishing and (not battle.running or battle.root.combat_paused or battle.root.current_screen!="combat"): return
	tick(delta)
	if slow_left>0 and not finishing:
		for unit in battle.root.monster_units+battle.root.enemy_units:
			if is_instance_valid(unit) and unit.is_alive(): unit.sprite.speed_scale=battle.root.combat_speed*visual_scale()
	if finishing and battle.combat_effects!=null: battle.combat_effects.tick(delta*battle.root.combat_speed*visual_scale())

func tick(delta: float) -> void:
	if not enabled():
		reset_camera(); slow_left=0; poses.clear(); pending.clear()
		warning_left=0; arrival_left=0; warning.hide(); arrival_label.hide()
		for slot in slots: slot.age=-1.0; slot.sprite.hide()
		return
	if UISettings.reduce_combat_effects:
		zoom_left = 0; slow_left = 0; poses.clear()
	else:
		slow_left = maxf(0,slow_left-delta)
	zoom_left = maxf(0,zoom_left-delta)
	var factor := 1.0+.03*UISettings.combat_effect_strength()*sin(PI*(1.0-zoom_left/.12)) if zoom_left>0 else 1.0
	apply_camera(factor)
	warning_cooldown = maxf(0,warning_cooldown-delta)
	arrival_cooldown = maxf(0,arrival_cooldown-delta)
	arrival_left = maxf(0,arrival_left-delta)
	arrival_label.visible = arrival_left>0
	arrival_label.modulate.a = minf(1.0,arrival_left/.15)
	warning_left = maxf(0,warning_left-delta)
	warning.visible = warning_left>0
	warning.modulate.a = (0.22 if UISettings.reduce_combat_effects else .65)*sin(PI*(1-warning_left/.5))
	for slot in slots:
		if float(slot.age)<0: continue
		slot.age += delta
		var progress := clampf(float(slot.age)/float(slot.seconds),0,1)
		slot.sprite.scale = slot.scale*(1.0+.16*progress)
		slot.sprite.modulate.a = (.4 if UISettings.reduce_combat_effects else .85)*(1.0-progress)
		if progress>=1: slot.age = -1.0; slot.sprite.hide()
	for index in range(pending.size()-1,-1,-1):
		var entry: Dictionary = pending[index]
		entry.left -= delta
		if float(entry.left)>0: continue
		for point in entry.points:
			battle.combat_effects.emit(entry.rule.effect,point,float(entry.height),float(entry.rule.scale),0,3)
			if entry.rule.get("secondary","")!="": battle.combat_effects.emit(entry.rule.secondary,point,float(entry.height),.65)
		pending.remove_at(index)
	for key in poses.keys():
		var pose: Dictionary = poses[key]
		var unit: Node = pose.unit.get_ref()
		pose.left -= delta
		if not is_instance_valid(unit) or not unit.is_alive() or float(pose.left)<=0:
			if is_instance_valid(unit) and unit.is_alive(): unit.sprite.play()
			poses.erase(key); continue
		unit.sprite.animation = pose.animation; unit.sprite.frame = pose.frame; unit.sprite.pause()

func apply_camera(factor: float) -> void:
	# Derive from the current map transform on every frame: user zoom/pan survives.
	# The map's logical scale/bounds remain unchanged, even at its maximum zoom.
	var view: Control = battle.view
	view.world.scale = Vector2.ONE*view.camera_scale*factor
	view.world.position = view.size/2-view.camera_center*view.camera_scale*factor
	zoom_factor = factor

func reset_camera() -> void:
	if battle!=null and is_instance_valid(battle.view): apply_camera(1.0)
	zoom_left = 0.0

func dispose() -> void:
	reset_camera()
	for slot in slots:
		if is_instance_valid(slot.sprite): slot.sprite.queue_free()
	if is_instance_valid(warning): warning.queue_free()
	if is_instance_valid(arrival_label): arrival_label.queue_free()
	slots.clear(); pending.clear(); poses.clear()
	queue_free()
