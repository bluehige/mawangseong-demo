extends RefCounted
## Shared local timing and visual transforms. No collision displacement.
const ATTACK_SECONDS := 0.42
const CONTACT_SECONDS := 0.16
const HITSTOP_SECONDS := 0.07
const STRONG_HITSTOP_SECONDS := 0.11
const HIT_SECONDS := 0.18
const FLASH_SECONDS := 0.045
const ATLAS_PATH := "res://assets/sprites/effects/v131_combat_feel_atlas.png"
static var atlas: Texture2D
static var atlas_info: Dictionary = {}
static var timing_info: Dictionary = {}
static var flash_frame := -1
static var flashing_units := {}
var unit: Node
var attack_elapsed := -1.0
var hit_left := 0.0
var stop_left := 0.0
var contact := Callable()
var flash: Sprite2D
var contact_count := 0
var timing: Dictionary
var remaining_delta := 0.0

func setup(actor: Node) -> void:
	unit = actor
	if timing_info.is_empty(): timing_info = JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_combat_timing.json")).units
	timing = timing_info.get(unit.unit_id,{"strike_frame":3,"frame_seconds":[.08,.08,.10,.16]})
	if not unit.unit_visual_profile.is_empty():
		var attack: Dictionary = unit.unit_visual_profile.directions.SE.animations.get("attack",{})
		if attack.has("strike_frame"):
			var durations: Array = attack.get("frame_seconds",[]).duplicate()
			if durations.is_empty():
				for _frame in attack.frames: durations.append(1.0/float(attack.fps))
			timing = {"strike_frame":int(attack.strike_frame)+1,"frame_seconds":durations}
	if atlas == null:
		atlas = load(ATLAS_PATH)
		atlas_info = JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_combat_feel_atlas.json"))
	flash = Sprite2D.new()
	flash.name = "V131AlphaWhiteFlash"
	var material := ShaderMaterial.new()
	material.shader = preload("res://scripts/combat/v131_hit_flash.gdshader")
	material.set_shader_parameter("chroma_key",unit.requires_sprite_chroma)
	flash.material = material
	flash.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	flash.hide()
	unit.visual_body.add_child(flash)

func dispose() -> void:
	contact = Callable()
	if is_instance_valid(unit) and is_instance_valid(unit.sprite): unit.sprite.play()
	if is_instance_valid(flash): flash.queue_free()

func locked() -> bool:
	return stop_left > 0.0 or attack_elapsed >= 0.0

func begin_attack(callback: Callable) -> void:
	attack_elapsed = 0.0
	contact = callback
	sync_attack_frame()
	unit._apply_visual_pose()

func stop(seconds: float = HITSTOP_SECONDS) -> void:
	# Repeated contacts cannot extend a freeze indefinitely.
	if stop_left>0.0: return
	stop_left = seconds
	unit.sprite.pause()

func hit() -> void:
	if not unit.is_alive(): return
	hit_left = HIT_SECONDS
	var hit_animation: String = "hit_ne" if unit.quarter_art and unit.facing.y<0 else "hit"
	if unit.sprite.sprite_frames.has_animation(hit_animation): unit._play_animation(hit_animation,true)
	unit._apply_visual_pose()

func contact_seconds() -> float:
	var seconds := 0.0
	for i in int(timing.strike_frame)-1: seconds += float(timing.frame_seconds[i])
	return seconds

func attack_seconds() -> float:
	# Preserve the established action window exactly for every migrated species.
	if unit.unit_visual_profile.is_empty() or unit.unit_visual_profile.has("legacy_pose"): return ATTACK_SECONDS
	var seconds := 0.0
	for value in timing.frame_seconds: seconds += float(value)
	return seconds

func tick(delta: float) -> bool:
	remaining_delta = delta
	if not unit.is_alive():
		contact = Callable(); attack_elapsed = -1.0; hit_left = 0.0; stop_left = 0.0
		flash.hide()
		return false
	if stop_left > 0.0:
		var frozen := minf(delta,stop_left)
		stop_left = maxf(0.0, stop_left-frozen)
		delta -= frozen; remaining_delta = delta
		if stop_left < .000001: stop_left = 0.0
		unit.sprite.pause()
		if stop_left <= 0.0 and attack_elapsed < 0.0: unit.sprite.play()
		if stop_left>0.0 or delta<.000001: return true
	hit_left = maxf(0.0, hit_left-delta*unit.simulation_speed)
	if attack_elapsed >= 0.0:
		attack_elapsed += delta*unit.simulation_speed
		sync_attack_frame()
		if attack_elapsed+0.00001 >= contact_seconds() and contact.is_valid():
			var pending := contact
			contact = Callable() # Clear before callbacks, including lethal/reentrant hits.
			contact_count += 1
			unit._apply_visual_pose()
			pending.call()
		if attack_elapsed >= attack_seconds():
			attack_elapsed = -1.0
			unit.attack_anim_timer = 0.0
			unit.sprite.play()
	return stop_left > 0.0

func sync_attack_frame() -> void:
	if attack_elapsed < 0.0: return
	unit._play_animation("attack_down_ne" if unit.quarter_art and unit.facing.y<0 else "attack_down")
	unit.sprite.pause()
	var elapsed := attack_elapsed
	var index := 0
	for seconds in timing.frame_seconds:
		if elapsed+0.000001 < float(seconds): break
		elapsed -= float(seconds); index += 1
	unit.sprite.frame = mini(index,unit.sprite.sprite_frames.get_frame_count(unit.sprite.animation)-1)
	unit.sprite.frame_progress = 0.0
	unit.attack_anim_timer = maxf(.001, attack_seconds()-attack_elapsed)

func apply_pose() -> void:
	if unit.down: flash.hide(); return
	if UISettings.combat_effect_strength()==0: flash.hide(); return
	if attack_elapsed >= 0.0:
		sync_attack_frame()
		var step: float
		if attack_elapsed < .10:
			step = lerpf(0.0,-3.0,smoothstep(0,.10,attack_elapsed))
		elif attack_elapsed < contact_seconds():
			step = lerpf(-3.0,10.0,smoothstep(.10,contact_seconds(),attack_elapsed))
		else:
			step = lerpf(10.0,0.0,smoothstep(contact_seconds(),attack_seconds(),attack_elapsed))
		if unit.unit_id=="imp": step *= -.45 # Recoil on the existing projectile species.
		unit.visual_body.position += unit.action_direction*step*UISettings.combat_effect_strength()
	if hit_left > 0.0:
		var strength := hit_left/HIT_SECONDS
		# Displacement is visual only; collision/navigation coordinates never move.
		unit.visual_body.position += unit.hit_direction*7.0*strength
		var squash := 0.07 if UISettings.reduce_combat_effects else 0.16
		unit.sprite.scale *= Vector2(1.0+squash*strength,1.0-squash*strength)
	if flash_frame!=Engine.get_process_frames():
		flash_frame=Engine.get_process_frames(); flashing_units.clear()
	var wants_flash := hit_left > HIT_SECONDS-FLASH_SECONDS and not UISettings.reduce_combat_effects and not UISettings.is_mobile_input()
	if wants_flash and (flashing_units.has(unit.get_instance_id()) or flashing_units.size()<4):
		flashing_units[unit.get_instance_id()]=true
		flash.show()
	else: flash.hide()
	if wants_flash:
		flash.texture = unit.sprite.sprite_frames.get_frame_texture(unit.sprite.animation,unit.sprite.frame)
		flash.transform = unit.sprite.transform
		flash.offset = unit.sprite.offset
		flash.centered = unit.sprite.centered
		flash.flip_h = unit.sprite.flip_h
		flash.flip_v = unit.sprite.flip_v

static func frame(index: int) -> AtlasTexture:
	var result := AtlasTexture.new()
	result.atlas = atlas
	var region: Array = atlas_info.regions[index]
	result.region = Rect2(region[0],region[1],region[2],region[3])
	result.filter_clip = true
	return result

static func impact(controller: RefCounted, target: Node) -> void:
	var effect := AnimatedSprite2D.new()
	effect.name = "V131ContactSpark"
	var frames := SpriteFrames.new()
	frames.set_animation_loop("default",false)
	frames.set_animation_speed("default",24.0)
	for i in 4: frames.add_frame("default",frame(i))
	effect.sprite_frames = frames
	effect.position = target.position+target.combat_anchor_local("body")
	effect.scale = Vector2.ONE*(96.0/(atlas.get_width()/4.0))
	if UISettings.reduce_combat_effects: effect.scale *= .65
	effect.z_index = 3600-controller.root.effect_root.z_index
	controller.root.effect_root.add_child(effect)
	effect.play()
	# Use the controller's pause-aware lifetime; no global time_scale or camera.
	var tween: Tween = controller._create_combat_tween().bind_node(effect)
	tween.tween_interval(controller._visual_seconds(4.0/24.0))
	tween.tween_callback(effect.queue_free)
