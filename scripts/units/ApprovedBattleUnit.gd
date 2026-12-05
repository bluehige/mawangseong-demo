extends "res://scripts/units/Unit.gd"
## Existing Unit movement/status/combat math; raster-only branch presentation.
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
var battle_map: RefCounted
var battle_runtime: RefCounted
var selection_art: Sprite2D
const HPBar = preload("res://scripts/ui/PortraitHealthBar.gd")
var health: TextureProgressBar
var map_visual: Node2D
var vitals: Node2D
var idle_bounds := Rect2()
var idle_frame: Texture2D
var body_factor := 1.0
var display_offset := Vector2.ZERO
var legacy_factor := 1.0
var silhouette: Sprite2D
var vitals_link: Line2D
var head_raster_key: Array = []
var head_raster_y := 0.0
var quarter_art := false
var facing := Vector2(-1,1)
var hidden_until := 0.0
var quiet_seconds := 0.0
var stealth_broken_at := 0.0
var new_skill_clock := 0.0
var reassemble_pending := -1.0
var reassemble_used := false
var root_timer := 0.0
var silhouette_depth := -1
var silhouette_map_bound := false
var silhouette_map_transform := Transform2D.IDENTITY
var first_paper_hit := true
var incoming_source: Node
var incoming_area := false
var incoming_fire := false
var combat_feel: RefCounted

func enable_combat_feel(enabled: bool) -> void:
	if combat_feel != null: combat_feel.dispose()
	combat_feel = null
	if enabled:
		combat_feel = preload("res://scripts/combat/V131CombatFeel.gd").new()
		combat_feel.setup(self)

func setup(source_id: String, stats: Dictionary, unit_faction: String, room_id: String) -> void:
	super.setup(source_id,stats,unit_faction,room_id)
	# Keep each boss's identifying name visible inside the compact overhead label.
	if source_id=="official_hero_leon": name_label.text = "레온"
	elif source_id=="selen_trainee_paladin": name_label.text = "셀렌"
	health.setup(self)

func attach_map_visuals(parent: Node2D) -> void:
	# Simulation coordinates stay independent of management zoom/pan. Only the
	# existing live sprite/labels are parented to the map's presentation transform.
	map_visual = Node2D.new(); parent.add_child(map_visual)
	for child in [visual_body,selection_art]: child.reparent(map_visual,false)
	if is_instance_valid(growth_aura): growth_aura.reparent(map_visual,false)
	vitals = Node2D.new(); parent.add_child(vitals); vitals.z_index = 3800
	health.reparent(vitals,false)
	vitals.scale = Vector2.ONE*Presentation.ui_scale(unit_id)
	vitals_link = Line2D.new(); parent.add_child(vitals_link); vitals_link.z_index = 3799
	vitals_link.default_color = Color(.3,1,.8,.55) if faction=="monster" else Color(1,.47,.44,.55)
	silhouette = Sprite2D.new(); parent.add_child(silhouette); silhouette.z_index = 3700
	silhouette_depth = -1; silhouette_map_bound = false
	var material := ShaderMaterial.new()
	material.shader = preload("res://scripts/units/approved_battle_silhouette.gdshader")
	silhouette.material = material
	battle_runtime.occlusion.bind(self)
	# Wall contours also sample an atlas cell. Keep their texture/coverage in
	# step with desktop animation transitions, even when harmony is switched off.
	if not UISettings.is_mobile_input():
		sprite.frame_changed.connect(update_silhouette)
		sprite.animation_changed.connect(update_silhouette)
	map_visual.position = position
	if is_instance_valid(health) and health.simple_overhead:
		set_vitals_position(fixed_overhead_position())
	refresh_depth_slot()

func _exit_tree() -> void:
	if combat_feel != null: combat_feel.dispose(); combat_feel = null
	if is_instance_valid(map_visual): map_visual.queue_free()
	if is_instance_valid(vitals): vitals.queue_free()
	if is_instance_valid(silhouette): silhouette.queue_free()
	if is_instance_valid(vitals_link): vitals_link.queue_free()

func _ready() -> void:
	super._ready()
	ground_visual.hide()
	name_label.add_theme_font_override("font",preload("res://assets/fonts/NEXON_Maplestory_Light.otf"))
	name_label.add_theme_font_size_override("font_size",UISettings.scaled_font_size(18))
	name_label.size = Vector2(116,24)
	name_label.clip_text = true; name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	selection_art = Sprite2D.new()
	selection_art.texture = preload("res://assets/maps/v130r_step2/ui/cell_highlight.png")
	selection_art.modulate = Color(.3,1,.8,.8); selection_art.show_behind_parent = true
	add_child(selection_art); selection_art.hide()
	health = HPBar.new(); add_child(health)

func _configure_combat_sprite(source_sprite_path: String) -> void:
	unit_visual_profile = VisualProfiles.for_unit(unit_id,source_sprite_path)
	quarter_art = unit_visual_profile.directions.has("NE") if not unit_visual_profile.is_empty() else faction=="monster" and source_sprite_path.contains("/quarter_final/")
	if quarter_art:
		sprite_path = unit_visual_profile.directions.SE.sheet if not unit_visual_profile.is_empty() else source_sprite_path
		combat_visual_profile = unit_visual_profile.get("legacy_pose",{})
		sprite.material = null
		if unit_visual_profile.has("saturation"):
			var material := ShaderMaterial.new()
			material.shader = preload("res://scripts/units/profile_saturation.gdshader")
			material.set_shader_parameter("saturation",float(unit_visual_profile.saturation))
			sprite.material = material
		var frames := warm_animation_frames(sprite_path,not unit_visual_profile.is_empty()).duplicate() as SpriteFrames
		var ne := warm_animation_frames(unit_visual_profile.directions.NE.sheet if not unit_visual_profile.is_empty() else source_sprite_path.replace("_sheet.png","_sheet_ne.png"),not unit_visual_profile.is_empty())
		for animation in ne.get_animation_names():
			if animation=="default": continue
			var name := animation+"_ne"
			frames.add_animation(name); frames.set_animation_loop(name,ne.get_animation_loop(animation))
			frames.set_animation_speed(name,ne.get_animation_speed(animation))
			for index in range(ne.get_frame_count(animation)): frames.add_frame(name,ne.get_frame_texture(animation,index))
		sprite.sprite_frames = frames
	else:
		super._configure_combat_sprite(source_sprite_path)
	# Atlas frames carry padding; mip sampling across their trimmed edges can
	# erase a few head pixels and detach labels from the measured alpha outline.
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	idle_frame = sprite.sprite_frames.get_frame_texture("idle_down",0)
	idle_bounds = profile_frame_bounds("idle_down",0) if not unit_visual_profile.is_empty() else Presentation.visible_bounds(idle_frame)
	body_factor = declared_display_height()/maxf(1,idle_bounds.size.y)
	legacy_factor = float(combat_visual_profile.get("render_scale",0))
	if legacy_factor<=0: legacy_factor = FLYING_VISUAL_SCALE if _is_flying_unit() else GROUNDED_VISUAL_SCALE

func _draw() -> void: pass
func _draw_contact_shadow(_target: CanvasItem = self) -> void: pass
func _draw_selection_ground_marker(_target: CanvasItem = self) -> void: pass

func _clamp_to_dungeon_point(point: Vector2) -> Vector2:
	return battle_map.clamp_to_walkable(point) if battle_map!=null else point

func _apply_visual_pose() -> void:
	var saved_attack := attack_anim_timer
	var saved_hit := hit_anim_timer
	if combat_feel != null:
		if combat_feel.attack_elapsed >= 0.0: attack_anim_timer = 0.0
		if combat_feel.hit_left > 0.0: hit_anim_timer = 0.0
	super._apply_visual_pose()
	attack_anim_timer = saved_attack; hit_anim_timer = saved_hit
	if quarter_art:
		_sync_facing_flip()
	if sprite==null or idle_frame==null: return
	# Preserve motion/squash/recoil from Unit, but normalize the visible idle body.
	var ratio := body_factor/legacy_factor
	var motion: Dictionary = combat_visual_profile.get("motion_entry",{})
	var foot: Array = motion.get("down_foot_anchor",motion.get("foot_anchor",[])) if down else motion.get("foot_anchor",[])
	var source: Array = combat_visual_profile.get("source_frame_px",[])
	var motion_offset := Vector2.ZERO
	if foot.size()==2 and source.size()==2:
		motion_offset = visual_body.position+Vector2((float(foot[0])-.5)*float(source[0])*sprite.scale.x,(float(foot[1])-.5)*float(source[1])*sprite.scale.y)
	sprite.scale *= ratio
	var frame: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
	if frame==null: frame = idle_frame
	var geometry := current_frame_geometry()
	var bounds := profile_frame_bounds(sprite.animation,sprite.frame) if not unit_visual_profile.is_empty() else Presentation.visible_bounds(frame)
	if not down:
		# Different source frames and squash/rotation must not turn a readable
		# actor back into a tiny attack pose (or overshoot during a skill pulse).
		var extent := absf(sin(sprite.rotation))*bounds.size.x*sprite.scale.x+absf(cos(sprite.rotation))*bounds.size.y*sprite.scale.y
		var target := declared_display_height()
		sprite.scale *= clampf(extent,target,target*1.06)/maxf(1,extent)
	var pivot: Array = geometry.get("pivot",[])
	var declared_foot := Vector2(pivot[0],pivot[1]) if pivot.size()==2 else Vector2(bounds.get_center().x,bounds.end.y)
	var anchor := (declared_foot-frame.get_size()/2)*sprite.scale
	if sprite.flip_h: anchor.x *= -1
	visual_body.position = -anchor.rotated(sprite.rotation)+motion_offset*ratio
	if combat_feel != null: combat_feel.apply_pose()
	visual_body.position += display_offset
	update_silhouette()
	_refresh_combat_ui_anchors()

func combat_anchor_local(anchor_name: String) -> Vector2:
	if idle_frame==null: return Vector2.ZERO
	var rect := visible_body_rect()
	match anchor_name:
		"head": return Vector2(rect.get_center().x,rect.position.y)-position
		"body": return rect.get_center()-position
	return Vector2.ZERO

func _refresh_combat_ui_anchors() -> void:
	# Vitals are laid out together by the battle UI, never by each pose update.
	pass

func _sync_combat_label_visibility() -> void:
	if name_label!=null:
		name_label.visible = is_alive() and not (is_instance_valid(health) and health.simple_overhead)
	if is_instance_valid(growth_aura): growth_aura.visible=is_alive()

func vitals_rect() -> Rect2:
	return vitals_rect_at(vitals.position)

func vitals_rect_at(point: Vector2) -> Rect2:
	var bounds: Rect2 = health.readable_bounds()
	return Rect2(point+bounds.position*vitals.scale,bounds.size*vitals.scale)

func desired_vitals_position(zoom: float) -> Vector2:
	var body := visible_body_rect()
	var top := raster_head_world_y()
	var offset: Array = unit_visual_profile.get("hp_offset",[0,-6])
	return Vector2(body.get_center().x+float(offset[0])/zoom,top+float(offset[1])/zoom-HPBar.BOUNDS.end.y*vitals.scale.y)

func raster_head_world_y() -> float:
	# Mobile uses the authored live-frame outline. Scanning interpolated alpha
	# pixels for a subpixel antenna correction on every moving actor is costly.
	if UISettings.is_mobile_input(): return visible_body_rect().position.y
	var declared_coverage := VisualProfiles.head_coverage(current_frame_geometry())
	if not unit_visual_profile.is_empty() and declared_coverage.is_empty():
		return visible_body_rect().position.y
	# At this zoom a one-pixel antenna may fall between screen samples. Match
	# the actual linear alpha sampling rather than anchoring to an invisible tip.
	var frame: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
	if frame==null: return position.y
	var screen := sprite.get_global_transform_with_canvas()
	var map_screen: Transform2D = battle_runtime.view.world.get_global_transform_with_canvas()
	var key := [frame.get_instance_id(),screen,map_screen,sprite.flip_h,sprite.flip_v]
	if key==head_raster_key: return head_raster_y
	head_raster_key = key
	var rect: Rect2 = map_screen*visible_body_rect()
	var inverse := screen.affine_inverse()
	# Migrated sheets project declared coverage; no runtime texture alpha readback.
	var image := declared_coverage if not declared_coverage.is_empty() else Presentation.pixels(frame)
	var data: PackedByteArray = image.data
	var width: int = image.width; var height: int = image.height
	var stride := int(image.get("stride",4)); var alpha_offset := int(image.get("alpha_offset",3))
	var margin: Vector2 = frame.margin.position if frame is AtlasTexture else Vector2.ZERO
	var top := rect.position.y
	var found := false
	for y in range(floori(rect.position.y),ceili(rect.end.y)):
		for x in range(floori(rect.position.x),ceili(rect.end.x)):
			var point: Vector2 = inverse*Vector2(x+.5,y+.5)
			if sprite.flip_h: point.x *= -1
			if sprite.flip_v: point.y *= -1
			point += frame.get_size()/2-margin
			if point.x<0 or point.y<0 or point.x>=width or point.y>=height: continue
			point -= Vector2(.5,.5)
			var start := Vector2i(point.floor()); var weight := point-Vector2(start)
			var alpha := 0.0
			for row in range(2):
				for column in range(2):
					var px := clampi(start.x+column,0,width-1); var py := clampi(start.y+row,0,height-1)
					alpha += data[(py*width+px)*stride+alpha_offset]*(weight.x if column==1 else 1-weight.x)*(weight.y if row==1 else 1-weight.y)
			if alpha>=.5: top = y; found = true; break
		if found: break
	head_raster_y = (map_screen.affine_inverse()*Vector2(rect.get_center().x,top)).y
	return head_raster_y

func fixed_overhead_position() -> Vector2:
	return Vector2(position.x + display_offset.x, position.y + display_offset.y - declared_display_height() - 8.0)

func set_vitals_position(point: Vector2) -> void:
	vitals.position = point
	if is_instance_valid(health) and health.simple_overhead:
		vitals_link.hide()
		return
	var head := position+combat_anchor_local("head")
	var edge := Vector2(point.x,point.y+HPBar.BOUNDS.end.y*vitals.scale.y)
	vitals_link.points = PackedVector2Array([head,edge])
	vitals_link.visible = vitals.visible and is_alive() and point.distance_to(desired_vitals_position(battle_runtime.view.camera_scale))>1
	vitals_link.width = 1.5/battle_runtime.view.camera_scale

func visible_body_rect() -> Rect2:
	if sprite==null or sprite.sprite_frames==null: return Rect2(position,Vector2.ZERO)
	var frame: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
	if frame==null: return Rect2(position,Vector2.ZERO)
	var transform := Transform2D(0,position+visual_body.position)*sprite.transform
	var rect := Rect2(); var first := true
	var geometry := current_frame_geometry()
	var outline := PackedVector2Array()
	if geometry.has("outline"):
		for point in geometry.outline: outline.append(Vector2(point[0],point[1]))
	elif not unit_visual_profile.is_empty():
		var bounds := profile_frame_bounds(sprite.animation,sprite.frame)
		outline = PackedVector2Array([bounds.position,Vector2(bounds.end.x,bounds.position.y),bounds.end,Vector2(bounds.position.x,bounds.end.y)])
	else:
		outline = Presentation.visible_outline(frame)
	for pixel in outline:
		var point: Vector2 = pixel-frame.get_size()/2
		if sprite.flip_h: point.x *= -1
		if sprite.flip_v: point.y *= -1
		point = transform*point
		if first: rect = Rect2(point,Vector2.ZERO); first = false
		else: rect = rect.expand(point)
	return rect

func declared_display_height() -> float:
	return Presentation.scaled_display_height(unit_visual_profile,unit_id)

func current_frame_geometry() -> Dictionary:
	return frame_geometry(sprite.animation,sprite.frame)

func frame_geometry(animation: String, index: int) -> Dictionary:
	if unit_visual_profile.is_empty(): return {}
	var direction: Dictionary = unit_visual_profile.directions.get("NE" if animation.ends_with("_ne") else "SE",{})
	var spec: Dictionary = direction.get("animations",{}).get(VisualProfiles.animation_slot(animation),{})
	var indices: Array = spec.get("frames",[])
	if index>=indices.size(): return {}
	var key := str(indices[index]) if indices[index] is String else str(int(indices[index]))
	return direction.get("frame_geometry",{}).get(key,{})

func profile_frame_bounds(animation: String, index: int) -> Rect2:
	var geometry := frame_geometry(animation,index)
	if geometry.has("bounds"): return VisualProfiles.rect(geometry.bounds)
	var direction: Dictionary = unit_visual_profile.directions.get("NE" if animation.ends_with("_ne") else "SE",{})
	var pivot: Array = direction.get("pivot",[0,0])
	var height := float(direction.get("body_height",1))
	var width := float(direction.get("body_width",height))
	return Rect2(float(pivot[0])-width/2,float(pivot[1])-height,width,height)

func update_silhouette() -> void:
	if silhouette==null or sprite.sprite_frames==null: return
	var mobile := UISettings.is_mobile_input()
	var frame: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
	if not mobile or silhouette.texture!=frame:
		silhouette.texture = frame
		var uv := Rect2(0,0,1,1)
		var source: Texture2D = frame
		if frame is AtlasTexture:
			uv = Rect2(frame.region.position/frame.atlas.get_size(),frame.region.size/frame.atlas.get_size())
			source = frame.atlas
		silhouette.material.set_shader_parameter("actor_texture",source)
		silhouette.material.set_shader_parameter("frame_uv",Vector4(uv.position.x,uv.position.y,uv.end.x,uv.end.y))
	silhouette.texture_filter = sprite.texture_filter
	# Use the exact live pose, including parent rotation/scale and atlas padding.
	silhouette.transform = Transform2D(0,position)*visual_body.transform*sprite.transform
	silhouette.centered = sprite.centered; silhouette.offset = sprite.offset
	silhouette.flip_h = sprite.flip_h; silhouette.flip_v = sprite.flip_v
	silhouette.visible = is_alive() and sprite.visible
	var depth := Presentation.depth(position)
	if not mobile or depth!=silhouette_depth:
		silhouette.material.set_shader_parameter("foot_depth",float(depth))
		silhouette_depth = depth
	var world_transform: Transform2D = battle_runtime.view.world.global_transform
	if not mobile or not silhouette_map_bound or world_transform!=silhouette_map_transform:
		var inverse := world_transform.affine_inverse()
		silhouette.material.set_shader_parameter("map_x",Vector3(inverse.x.x,inverse.y.x,inverse.origin.x))
		silhouette.material.set_shader_parameter("map_y",Vector3(inverse.x.y,inverse.y.y,inverse.origin.y))
		silhouette_map_transform = world_transform; silhouette_map_bound = true

func refresh_depth_slot() -> void:
	z_index = Presentation.depth(position)
	if map_visual!=null: map_visual.position = position; map_visual.z_index = z_index
	update_silhouette()

func _physics_process(delta: float) -> void:
	if has_meta("promotion_swallowed_by"): velocity=Vector2.ZERO; return
	if combat_feel != null and combat_feel.tick(delta):
		velocity = Vector2.ZERO
		refresh_depth_slot()
		return
	if combat_feel!=null: delta = combat_feel.remaining_delta
	root_timer = maxf(0,root_timer-delta*simulation_speed)
	var previous := position
	if faction==Constants.FACTION_ENEMY and battle_runtime!=null: battle_runtime.hold_enemy_contact(self)
	super._physics_process(delta)
	if battle_runtime!=null and battle_runtime.promotions.contracts.immobilized(self):
		position=previous; stop_navigation()
	if faction==Constants.FACTION_ENEMY and battle_runtime!=null and is_alive():
		battle_runtime.block_enemy_step(self,previous)
		refresh_depth_slot()
	if health!=null:
		health.sync(0.0 if battle_runtime!=null and battle_runtime.root.combat_paused else delta*simulation_speed)
		selection_art.visible = selected and is_alive()

func set_simulation_speed(value: float) -> void:
	super.set_simulation_speed(value)
	if combat_feel != null and combat_feel.stop_left > 0.0: sprite.pause()

func get_cell_tags(target_unit: Node = null) -> Dictionary:
	var tags: Dictionary=battle_map.tags_for(self,target_unit) if battle_map!=null else {}
	var point: Vector2=target_unit.position if is_instance_valid(target_unit) else position
	if battle_runtime!=null and battle_runtime.promotions.water_references(point)>0: tags["water_adjacent"]=true
	return tags

func create_temporary_trap(c: Vector2i, kind: String, seconds: float, source_id: String = "") -> Dictionary:
	return battle_runtime.create_temporary_trap(c,kind,seconds,source_id)

func trap_duration_multiplier(c: Vector2i) -> float:
	return battle_runtime.trap_duration_multiplier(c)

func face_direction(direction: Vector2) -> void:
	if direction.length()>0.01: facing = direction
	_sync_facing_flip()

func _sync_facing_flip() -> void:
	if quarter_art and not unit_visual_profile.is_empty() and not unit_visual_profile.has("legacy_pose"):
		var direction: Dictionary = unit_visual_profile.directions.get("NE" if facing.y<0 else "SE",{})
		sprite.flip_h = facing.x<0 if direction.get("native_facing_right",true) else facing.x>0
	else:
		sprite.flip_h = facing.x>0 if facing.y>=0 else facing.x<0
	if not UISettings.is_mobile_input() and is_instance_valid(silhouette) and silhouette.flip_h!=sprite.flip_h:
		update_silhouette()

func _update_animation() -> void:
	if not quarter_art: super._update_animation(); return
	if not down:
		if skill_anim_timer>0 or attack_anim_timer>0: face_direction(action_direction)
		elif velocity.length()>1: face_direction(velocity)
	var hit_name := "hit_ne" if facing.y<0 else "hit"
	var taking_hit: bool = hit_anim_timer>0 or (combat_feel!=null and combat_feel.hit_left>0)
	if taking_hit and combat_feel!=null and combat_feel.attack_elapsed>=0: taking_hit = false
	var animation := ("down" if faction==Constants.FACTION_MONSTER else "death") if down else "hit" if taking_hit and sprite.sprite_frames.has_animation(hit_name) else "skill_down" if skill_anim_timer>0 or presentation_skill_anim_timer>0 else "attack_down" if attack_anim_timer>0 else "move_down" if velocity.length()>1 else "idle_down"
	if facing.y<0: animation += "_ne"
	_play_animation(animation)
	_apply_visual_pose()

func stealthed() -> bool:
	return unit_id=="under_bed_shadow" and (hidden_until>new_skill_clock or quiet_seconds>=5.0)

func break_stealth() -> void:
	if battle_runtime!=null: battle_runtime.promotions.stealth_released(self)
	hidden_until = 0; quiet_seconds = 0; stealth_broken_at = new_skill_clock

func is_targetable_by(observer: Node = null) -> bool:
	if has_meta("promotion_swallowed_by"): return false
	if not is_alive(): return false
	if float(get_meta("revealed_until",0))>new_skill_clock: return true
	if stealthed():
		if observer==null: return false
		var definition: Dictionary = DataRegistry.enemies.get(observer.unit_id,{})
		return bool(definition.get("ignore_stealth_and_false_goals",false)) or bool(observer.get_meta("ignore_monster_stealth",false))
	return super.is_targetable_by(observer)

func effective_atk() -> int:
	var factor := 1.0
	if unit_id=="river_frog" and get_cell_tags().get("water_adjacent",false): factor = 1.1
	if unit_id=="candle_wisp" and get_cell_tags().get("water_adjacent",false): factor = .8
	if float(get_meta("curse_until",0))>new_skill_clock: factor *= float(get_meta("curse_attack_multiplier",.85))
	return roundi(super.effective_atk()*factor)

func effective_attack_interval() -> float:
	var tempo: float=float(get_meta("promotion_tempo",1)) if new_skill_clock<float(get_meta("promotion_tempo_until",0)) else 1.0
	return super.effective_attack_interval()/tempo/(1.2 if unit_id=="rat_union" and hp<=max_hp*.5 else 1.0)*(float(get_meta("spec_interval_multiplier",1)) if new_skill_clock<float(get_meta("spec_interval_until",0)) else 1.0)

func damage_taken_multiplier_from(attacker: UnitActor) -> float:
	var factor := super.damage_taken_multiplier_from(attacker)
	if unit_id=="hollow_armor" and ("hero" in str(attacker.unit_id) or attacker.unit_id=="official_hero_leon"): factor *= .8
	return factor

func receive_damage(amount: int) -> int:
	if has_meta("promotion_swallowed_by"): return 0
	if battle_runtime!=null and battle_runtime.has_method("facility_incoming_damage"): amount=battle_runtime.facility_incoming_damage(self,amount)
	var adjusted := float(amount)
	if float(get_meta("curse_until",0))>new_skill_clock: adjusted *= float(get_meta("curse_damage_multiplier",1.2))
	if unit_id=="crumpled_map" and amount>0:
		if incoming_fire: adjusted *= 1.3
		if first_paper_hit: adjusted *= .5; first_paper_hit = false
	if unit_id=="mole_digger" and incoming_area: adjusted *= .75
	incoming_fire = false; incoming_area = false
	if battle_runtime!=null: adjusted=battle_runtime.promotions.incoming(self,roundi(adjusted))
	var lost := super.receive_damage(roundi(adjusted))
	if lost>0: break_stealth()
	return lost

func promotion_end_proxy() -> void:
	if battle_runtime!=null: battle_runtime.promotions.stop_proxy(self)

func apply_root(seconds: float) -> void:
	if new_skill_clock<float(get_meta("spec_immunity_until",0)): return
	root_timer = maxf(root_timer,_heart_control_duration(seconds))

func effective_move_speed(extra_multiplier: float = 1.0) -> float:
	return 0.0 if root_timer>0 else super.effective_move_speed(extra_multiplier)*(float(get_meta("spec_team_move",1)) if new_skill_clock<float(get_meta("spec_team_until",0)) else 1.0)

func receive_context_damage(amount: int, source: Node = null, area: bool = false, fire: bool = false) -> int:
	incoming_source = source; incoming_area = area; incoming_fire = fire
	if source!=null and unit_id=="hollow_armor" and ("hero" in str(source.unit_id) or source.unit_id=="official_hero_leon"): amount = roundi(amount*.8)
	return receive_magic_damage(amount) if fire else receive_damage(amount)

func cleanse_one_negative_status() -> bool:
	if root_timer>0: root_timer = 0; return true
	return super.cleanse_one_negative_status()

func negative_status_count() -> int:
	return super.negative_status_count()+(1 if root_timer>0 else 0)

func cleanse_all_negative_status() -> int:
	var extra := 1 if root_timer>0 else 0
	root_timer = 0
	return super.cleanse_all_negative_status()+extra

func effective_def() -> int:
	return super.effective_def()+int(get_meta("spec_position_def",0))

func _heart_control_duration(seconds: float) -> float:
	if new_skill_clock<float(get_meta("spec_immunity_until",0)): return 0.0
	return super._heart_control_duration(seconds)

func _hostile_status_duration(seconds: float) -> float:
	if new_skill_clock<float(get_meta("spec_immunity_until",0)): return 0.0
	return super._hostile_status_duration(seconds)

func heal(amount: int, heart_event_token: String = "", ignore_healing_fatigue: bool = false) -> int:
	if has_meta("promotion_swallowed_by"): return 0
	var healed := super.heal(amount,heart_event_token,ignore_healing_fatigue)
	if healed>0 and battle_runtime!=null and battle_runtime.combat_feel_enabled:
		battle_runtime.spawn_damage_number(position,-healed,faction,self)
	return healed
