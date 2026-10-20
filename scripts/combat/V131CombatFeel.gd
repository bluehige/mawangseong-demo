extends RefCounted
## Stage 0: opt-in pair only. Raster art is generated, never drawn or filtered.
const ATTACK_SECONDS := 0.42
const CONTACT_SECONDS := 0.16
const HITSTOP_SECONDS := 0.07
const HIT_SECONDS := 0.18
const FLASH_SECONDS := 0.045
const ATLAS_PATH := "res://assets/sprites/effects/v131_combat_feel_atlas.png"
const Art = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
static var atlas: Texture2D
static var atlas_info: Dictionary = {}
var unit: Node
var attack_elapsed := -1.0
var hit_left := 0.0
var stop_left := 0.0
var contact := Callable()
var flash: Sprite2D
var contact_count := 0

func setup(actor: Node) -> void:
	unit = actor
	if atlas == null:
		atlas = load(ATLAS_PATH)
		atlas_info = JSON.parse_string(FileAccess.get_file_as_string("res://data/v131_combat_feel_atlas.json"))
	flash = Sprite2D.new()
	flash.name = "V131RasterWhiteFlash"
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

func stop() -> void:
	stop_left = maxf(stop_left, HITSTOP_SECONDS)
	unit.sprite.pause()

func hit() -> void:
	if not unit.is_alive(): return
	hit_left = HIT_SECONDS
	stop()
	unit._apply_visual_pose()

func tick(delta: float) -> bool:
	if not unit.is_alive():
		contact = Callable(); attack_elapsed = -1.0; hit_left = 0.0
		flash.hide()
		return false
	if stop_left > 0.0:
		stop_left = maxf(0.0, stop_left-delta)
		if stop_left < .000001: stop_left = 0.0
		unit.sprite.pause()
		if stop_left <= 0.0 and attack_elapsed < 0.0: unit.sprite.play()
		return stop_left > 0.0
	hit_left = maxf(0.0, hit_left-delta*unit.simulation_speed)
	if attack_elapsed >= 0.0:
		attack_elapsed += delta*unit.simulation_speed
		sync_attack_frame()
		if attack_elapsed+0.00001 >= CONTACT_SECONDS and contact.is_valid():
			var pending := contact
			contact = Callable() # Clear before callbacks, including lethal/reentrant hits.
			contact_count += 1
			unit._apply_visual_pose()
			pending.call()
		if attack_elapsed >= ATTACK_SECONDS:
			attack_elapsed = -1.0
			unit.attack_anim_timer = 0.0
			unit.sprite.play()
	return stop_left > 0.0

func sync_attack_frame() -> void:
	if attack_elapsed < 0.0: return
	unit._play_animation("attack_down_ne" if unit.quarter_art and unit.facing.y<0 else "attack_down")
	unit.sprite.pause()
	unit.sprite.frame = 0 if attack_elapsed < .08 else 1 if attack_elapsed < CONTACT_SECONDS else 2 if attack_elapsed < .26 else 3
	unit.sprite.frame_progress = 0.0
	unit.attack_anim_timer = maxf(.001, ATTACK_SECONDS-attack_elapsed)

func apply_pose() -> void:
	if unit.down: flash.hide(); return
	if attack_elapsed >= 0.0:
		sync_attack_frame()
		var step: float
		if attack_elapsed < .10:
			step = lerpf(0.0,-3.0,smoothstep(0,.10,attack_elapsed))
		elif attack_elapsed < CONTACT_SECONDS:
			step = lerpf(-3.0,10.0,smoothstep(.10,CONTACT_SECONDS,attack_elapsed))
		else:
			step = lerpf(10.0,0.0,smoothstep(CONTACT_SECONDS,ATTACK_SECONDS,attack_elapsed))
		unit.visual_body.position += unit.action_direction*step
	if hit_left > 0.0:
		var strength := hit_left/HIT_SECONDS
		# Displacement is visual only; collision/navigation coordinates never move.
		unit.visual_body.position += unit.hit_direction*7.0*strength
		var squash := 0.07 if UISettings.reduce_combat_effects else 0.16
		unit.sprite.scale *= Vector2(1.0+squash*strength,1.0-squash*strength)
	flash.visible = hit_left > HIT_SECONDS-FLASH_SECONDS and not UISettings.reduce_combat_effects
	if flash.visible:
		var index := (4 if unit.unit_id=="goblin" else 6)+(1 if attack_elapsed>=CONTACT_SECONDS else 0)
		flash.texture = frame(index)
		var bounds: Array = atlas_info.bounds[index]
		var frame_texture: Texture2D = unit.sprite.sprite_frames.get_frame_texture(unit.sprite.animation,unit.sprite.frame)
		var live := Art.visible_bounds(frame_texture)
		var factor: float = live.size.y*unit.sprite.scale.y/maxf(1,float(bounds[3])-float(bounds[1]))
		flash.scale = Vector2.ONE*factor
		flash.flip_h = unit.sprite.flip_h
		flash.rotation = unit.sprite.rotation
		var center: Vector2 = (live.get_center()-frame_texture.get_size()/2.0)*unit.sprite.scale
		if unit.sprite.flip_h: center.x *= -1
		var overlay_center := (Vector2(float(bounds[0])+float(bounds[2]),float(bounds[1])+float(bounds[3]))/2.0-flash.texture.get_size()/2.0)*factor
		if flash.flip_h: overlay_center.x *= -1
		flash.position = (center-overlay_center).rotated(unit.sprite.rotation)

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
