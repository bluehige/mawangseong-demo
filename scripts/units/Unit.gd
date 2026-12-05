extends CharacterBody2D
class_name UnitActor
const MapStatusLabel = preload("res://scripts/ui/MapStatusLabel.gd")
var map_status_label_layouts: Array[Dictionary] = []
var requires_sprite_chroma := false
var ground_visual: Node2D
const UIUXActorArtScript = preload("res://scripts/ui/UIUXActorArt.gd")
const VisualProfiles = preload("res://scripts/units/UnitVisualProfiles.gd")
var unit_visual_profile: Dictionary = {}

const Constants = preload("res://scripts/core/Constants.gd")
const UI_FONT = preload("res://assets/fonts/NotoSansCJKkr-Regular.otf")

const PATH_POINT_REACHED_RADIUS = 12.0
const NAVIGATION_STALL_TIMEOUT = 0.75
const NAVIGATION_PROGRESS_EPSILON = 0.05
const FALLBACK_UNIT_DEPTH_MIN := 1
const FALLBACK_UNIT_DEPTH_MAX := 44
const COMBAT_ANCHOR_HEAD_GAP := 6.0
const COMBAT_NAME_ANCHOR_OFFSET := Vector2(-100.0, -32.0)
const COMBAT_HP_ANCHOR_OFFSET := Vector2(-24.0, 8.0)
const GROUNDED_VISUAL_SCALE = 0.42
const FLYING_VISUAL_SCALE = 0.44
const GROUNDED_SPRITE_Y = -37.0
const FLYING_SPRITE_Y = -44.0
const CONTACT_SHADOW_COLOR = Color("#09070bb8")
const CONTACT_BOUNCE_COLOR = Color("#6e587f2e")
const SELECTION_GROUND_COLOR = Color("#b38add")
const ATTACK_ANIM_DURATION = 0.42
const SKILL_ANIM_DURATION = 0.56
const HIT_REACTION_DURATION = 0.18
const ATTACK_LUNGE_DISTANCE = 11.0
const HIT_RECOIL_DISTANCE = 9.0
const ACTION_FOCUS_DURATION = 0.52
const HIT_FOCUS_DURATION = 0.36
const COMMAND_RESPONSE_DEADLINE_SECONDS = 0.3
const GROWTH_PREPARATION_INTRO_DURATION = 2.4
const SOFT_COUNTER_MAX_STRENGTH = 0.35

signal hp_changed(unit: UnitActor)
signal downed(unit: UnitActor)
signal effective_healed(unit: UnitActor, amount: int, event_token: String)
signal damage_redirected(protector: UnitActor, amount: int)
signal first_heart_control_applied(unit: UnitActor)

var unit_id: String = ""
var display_name: String = ""
var faction: String = ""
var role: String = ""
var simulation_speed := 1.0
var current_room: String = ""
var assigned_room: String = ""
var goal_room: String = ""

var crown_base_body:Dictionary={}
var crown_body_descriptor:Dictionary={}
var _crown_body_active:=false
var _crown_body_syncing:=false
var max_hp: int = 1:
	get:
		_sync_crown_body()
		return max_hp
var hp: int = 1
var atk: int = 1:
	get:
		_sync_crown_body()
		return atk
var def: int = 0:
	get:
		_sync_crown_body()
		return def
var heart_def_bonus: int = 0
var heart_move_multiplier: float = 1.0
var heart_healing_multiplier: float = 1.0
var heart_skill_recovery_multiplier: float = 1.0
var heart_first_control_multiplier: float = 1.0
var heart_first_control_available: bool = false
var move_speed: float = 100.0:
	get:
		_sync_crown_body()
		return move_speed
var v122_command_move_multiplier: float = 1.0
var attack_range: float = 48.0
var attack_interval: float = 1.0
var morale: int = 0
var exp_reward: int = 0
var infamy_reward: int = 0

var level: int = 1
var exp: int = 0
var target: UnitActor = null
var attack_cooldown: float = 0.0
var skill_cooldowns: Dictionary = {}
var path_points: Array = []
var movement_facing := "front"
var navigation_stall_time := 0.0
var selected: bool = false
var down: bool = false
var tactical_state: String = Constants.UNIT_STATE_IDLE
var intent_text: String = "대기"
var target_text: String = ""
var state_age: float = 0.0
var attack_anim_timer: float = 0.0
var skill_anim_timer: float = 0.0
var presentation_skill_anim_timer: float = 0.0
var presentation_skill_immediate_contact := false
var hit_anim_timer: float = 0.0
var target_focus_timer: float = 0.0
var hit_focus_timer: float = 0.0
var visual_phase: float = 0.0
var walk_phase: float = 0.0
var action_direction: Vector2 = Vector2.RIGHT
var hit_direction: Vector2 = Vector2.ZERO
var slow_timer: float = 0.0
var slow_factor: float = 1.0
var shield_timer: float = 0.0
var damage_reduction: float = 0.0
var royal_jelly_timer: float = 0.0
var night_relay_buffs: Dictionary = {}
const GrowthTraits = preload("res://scripts/systems/monsters/MonsterTraits.gd")
var trait_effects: Dictionary = {}
var support_effect_multiplier := 1.0
var growth_aura: Node2D
var growth_name_frame: Panel
var growth_band := 0
var outgoing_healing_multiplier := 1.0
var mori_barrier:=0
var mori_barrier_timer:=0.0
var mori_barrier_source_id:=0
var mori_healing_penalty_timer:=0.0
var mori_healing_penalty_multiplier:=1.0
var crown_forge_bonus:=0
var crown_forge_room:=""
var crown_plating_move_timer:=0.0
var crown_plating_move_multiplier:=1.0
var crown_anchor_pending:=false
var crown_anchor_fixed:=false
var crown_courier_sources:Dictionary={}
var night_relay_move_multiplier := 1.0
var night_relay_attack_multiplier := 1.0
var royal_jelly_damage_reduction: float = 0.0
var royal_jelly_redirect_timer: float = 0.0
var royal_jelly_redirect_fraction: float = 0.0
var royal_jelly_redirect_target: UnitActor = null
var guard_timer: float = 0.0
var guard_bonus: int = 0
var threat_unit: UnitActor = null
var threat_timer: float = 0.0
var threat_forced: bool = false
var loot_bonus_active: bool = false
var escaped: bool = false
var growth_preparation_name: String = ""
var growth_preparation_summary: String = ""
var growth_preparation_intro_timer: float = 0.0
var skill_preview_active: bool = false
var skill_preview_range: float = 0.0
var skill_preview_targets: Array = []
var skill_preview_label: String = ""
var royal_rally_move_multiplier: float = 1.0
var royal_rally_attack_interval_multiplier: float = 1.0
var soft_counter_effects: Dictionary = {}
var soft_counter_move_multiplier: float = 1.0
var soft_counter_healing_multiplier: float = 1.0
var soft_counter_shield_multiplier: float = 1.0
var soft_counter_skill_recovery_multiplier: float = 1.0
var soft_counter_damage_taken_multiplier: float = 1.0
var soft_counter_attack_interval_multiplier: float = 1.0
var duo_barrier: int = 0
var duo_action_lock_timer: float = 0.0
var duo_move_lock_timer: float = 0.0
var duo_march_buff_timer: float = 0.0
var duo_march_move_multiplier: float = 1.0
var duo_mark_timer: float = 0.0
var duo_mark_source_id: String = ""
var duo_penalty_timer: float = 0.0
var duo_penalty_move_multiplier: float = 1.0
var duo_damage_taken_multiplier: float = 1.0
var duo_redirect_timer: float = 0.0
var duo_redirect_fraction: float = 0.0
var duo_redirect_target: UnitActor = null
var damage_redirect_in_progress := false
var rescue_phase_timer: float = 0.0
var action_interrupt_timer: float = 0.0
var fear_timer: float = 0.0
var fear_immunity_timer: float = 0.0
var seal_move_lock_timer: float = 0.0
var seal_skill_lock_timer: float = 0.0
var seal_target_immunity_timer: float = 0.0
var seal_telegraph_timer: float = 0.0
var seal_telegraph_source: UnitActor = null
var seal_chain_cooldown_timer: float = 0.0
var seal_chain_cast_timer: float = 0.0
var seal_chain_target: UnitActor = null
var scent_mark_target: UnitActor = null
var scent_mark_timer: float = 0.0
var scent_tracking_active: bool = false
var scent_tracking_move_multiplier: float = 1.0
var scent_marked_attack_multiplier: float = 1.0
var return_scent_timer: float = 0.0
var return_scent_move_multiplier: float = 1.0
var return_scent_damage_reduction: float = 0.0
var home_guard_reduction_timer: float = 0.0
var home_guard_damage_reduction: float = 0.0
var bounty_target: UnitActor = null
var bounty_evaluation_timer: float = 5.0
var bounty_target_timer: float = 0.0
var bounty_mark_source: UnitActor = null
var bounty_mark_timer: float = 0.0
var bounty_damage_taken_multiplier: float = 1.0
var armor_break_amount: int = 0
var armor_break_timer: float = 0.0
var armor_break_source_id: String = ""
var crown_ember_sources:Dictionary={}
var patch_plate_barrier: int = 0
var patch_plate_barrier_timer: float = 0.0
var scrap_stacks: int = 0
var acid_zone_timer: float = 0.0
var acid_def_penalty: int = 0
var acid_repair_multiplier: float = 1.0
var intrinsic_move_multiplier: float = 1.0
var relic_aura_timer: float = 0.0
var relic_aura_magic_multiplier: float = 1.0
var relic_aura_status_multiplier: float = 1.0
var relic_aura_morale_multiplier: float = 1.0
var consecrated_status_multiplier: float = 1.0
var boss_damage_taken_multiplier: float = 1.0
var boss_move_multiplier: float = 1.0
var boss_attack_interval_multiplier: float = 1.0
var purifying_hymn_cast_timer: float = 0.0
var ledger_mark_cast_timer: float = 0.0

var sprite_path: String = ""
var visual_body: Node2D
var sprite: AnimatedSprite2D
var name_label: Label
var bond_combat: RefCounted
var combat_visual_profile: Dictionary = {}
static var _animation_frames_cache: Dictionary = {}
static var _sheet_chroma_shader: Shader = null
static var _sheet_chroma_requirement_cache: Dictionary = {}

func setup(source_id: String, stats: Dictionary, unit_faction: String, room_id: String) -> void:
	crown_base_body.clear();crown_body_descriptor.clear()
	_ensure_visuals()
	unit_id = source_id
	var source_sprite_path := str(stats.get("sprite", stats.get("sprite_sheet", "")))
	display_name = stats.get("display_name", source_id)
	faction = unit_faction
	role = stats.get("role", stats.get("goal_type", ""))
	current_room = room_id
	assigned_room = room_id
	goal_room = room_id
	max_hp = int(stats.get("max_hp", 100))
	hp = max_hp
	atk = int(stats.get("atk", 10))
	def = int(stats.get("def", 0))
	move_speed = float(stats.get("move_speed", 100))
	intrinsic_move_multiplier = clampf(float(stats.get("move_speed_multiplier", 1.0)), 0.0, 2.0)
	attack_range = float(stats.get("attack_range", 48))
	attack_interval = float(stats.get("attack_interval", 1.0))
	trait_effects = stats.get("trait_effects", {}).duplicate(true)
	support_effect_multiplier = float(stats.get("support_effect_multiplier",1.0))
	outgoing_healing_multiplier = float(stats.get("outgoing_healing_multiplier",1.0))
	crown_base_body=Dictionary(stats.get("crown_base_body",{})).duplicate(true)
	crown_body_descriptor=Dictionary(stats.get("crown_body_descriptor",{})).duplicate(true)
	_crown_body_active=bool(stats.get("crown_applied_at_setup",false))
	morale = int(stats.get("morale", stats.get("loyalty", 0)))
	exp_reward = int(stats.get("exp", 0))
	infamy_reward = int(stats.get("infamy", 0))
	_configure_combat_sprite(source_sprite_path)
	_apply_visual_pose()
	name_label.text = display_name
	name_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED if bool(stats.get("nickname_literal",false)) else Node.AUTO_TRANSLATE_MODE_INHERIT
	_update_label_color()
	_configure_growth_marker(int(stats.get("growth_level",1)))
	if bond_combat!=null and is_instance_valid(bond_combat.badge): bond_combat.badge.queue_free()
	bond_combat = preload("res://scripts/systems/monsters/BondCombat.gd").new()
	bond_combat.setup(self,int(stats.get("bond_effect_rank",0)) if faction=="monster" else 0)
	_sync_combat_label_visibility()
	set_tactical_state(Constants.UNIT_STATE_IDLE, "대기")
	_play_animation("idle_down")
	refresh_depth_slot()
	queue_redraw()

func _configure_combat_sprite(source_sprite_path:String)->void:
	# Setup and live form changes share the original native frame/chroma kernel.
	unit_visual_profile = VisualProfiles.for_unit(unit_id,source_sprite_path)
	combat_visual_profile = DataRegistry.combat_visual_profile_for_unit(unit_id, source_sprite_path)
	sprite_path = source_sprite_path
	var normalized_runtime_path := str(combat_visual_profile.get("runtime_path", ""))
	if normalized_runtime_path != "":
		sprite_path = normalized_runtime_path
	if not unit_visual_profile.is_empty():
		sprite_path = unit_visual_profile.directions.SE.sheet
		if not unit_visual_profile.has("legacy_pose"):
			var direction: Dictionary = unit_visual_profile.directions.SE
			var cell: Array = direction.grid.cell_size
			var pivot: Array = direction.pivot
			combat_visual_profile = {"render_scale":float(unit_visual_profile.display_height)/float(direction.body_height),"source_frame_px":cell,"motion_mode":unit_visual_profile.get("motion_mode","grounded"),"motion_entry":{"foot_anchor":[float(pivot[0])/float(cell[0]),float(pivot[1])/float(cell[1])],"bob_limit_px":2.0},"requires_chroma_key":false}
	if sprite_path != "":
		var frames := warm_animation_frames(sprite_path,not unit_visual_profile.is_empty())
		if frames != null:
			sprite.sprite_frames = frames
		# Dictionary.get evaluates its default eagerly; avoid a GPU image readback when the profile already declares alpha.
		requires_sprite_chroma = bool(combat_visual_profile["requires_chroma_key"]) if combat_visual_profile.has("requires_chroma_key") else _sheet_requires_chroma_key(sprite_path)
		if requires_sprite_chroma:
			sprite.material = _make_sheet_chroma_material()
		else:
			sprite.material = null
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	_ensure_visuals()
	add_to_group("units")
	_refresh_combat_ui_anchors()
	refresh_depth_slot()

func _physics_process(delta: float) -> void:
	_sync_crown_body()
	var step_speed := simulation_speed
	if has_meta("action_resume_delta"):
		delta = float(get_meta("action_resume_delta"))
		step_speed = float(get_meta("action_resume_speed"))
		remove_meta("action_resume_delta")
		remove_meta("action_resume_speed")
	var frame_delta := delta
	delta *= step_speed
	crown_plating_move_timer=maxf(0.0,crown_plating_move_timer-delta)
	if crown_plating_move_timer<=0.0:crown_plating_move_multiplier=1.0
	mori_barrier_timer=maxf(0.0,mori_barrier_timer-delta)
	if mori_barrier_timer<=0.0:clear_mori_barrier()
	mori_healing_penalty_timer=maxf(0.0,mori_healing_penalty_timer-delta)
	if mori_healing_penalty_timer<=0.0:mori_healing_penalty_multiplier=1.0
	_sync_combat_label_visibility()
	if down:
		velocity = Vector2.ZERO
		refresh_depth_slot()
		return

	attack_cooldown = max(0.0, attack_cooldown - delta)
	duo_action_lock_timer = max(0.0, duo_action_lock_timer - delta)
	duo_move_lock_timer = max(0.0, duo_move_lock_timer - delta)
	duo_mark_timer = max(0.0, duo_mark_timer - delta)
	duo_penalty_timer = maxf(0.0, duo_penalty_timer - delta)
	duo_redirect_timer = maxf(0.0, duo_redirect_timer - delta)
	royal_jelly_timer = maxf(0.0, royal_jelly_timer - delta)
	for source in night_relay_buffs.keys():
		if night_relay_buffs[source].has("combat_deadline"):
			var game_root=_game_root()
			night_relay_buffs[source].remaining=maxf(0.0,float(night_relay_buffs[source].combat_deadline)-float(game_root.combat_time)) if game_root!=null else 0.0
		else:
			night_relay_buffs[source].remaining = maxf(0.0, float(night_relay_buffs[source].remaining)-delta)
		if float(night_relay_buffs[source].remaining) <= 0.0: night_relay_buffs.erase(source)
	_refresh_night_relay_multipliers()
	royal_jelly_redirect_timer = maxf(0.0, royal_jelly_redirect_timer - delta)
	action_interrupt_timer = maxf(0.0, action_interrupt_timer - delta)
	fear_timer = maxf(0.0, fear_timer - delta)
	fear_immunity_timer = maxf(0.0, fear_immunity_timer - delta)
	seal_move_lock_timer = maxf(0.0, seal_move_lock_timer - delta)
	seal_skill_lock_timer = maxf(0.0, seal_skill_lock_timer - delta)
	seal_target_immunity_timer = maxf(0.0, seal_target_immunity_timer - delta)
	seal_telegraph_timer = maxf(0.0, seal_telegraph_timer - delta)
	scent_mark_timer = maxf(0.0, scent_mark_timer - delta)
	return_scent_timer = maxf(0.0, return_scent_timer - delta)
	home_guard_reduction_timer = maxf(0.0, home_guard_reduction_timer - delta)
	bounty_target_timer = maxf(0.0, bounty_target_timer - delta)
	bounty_mark_timer = maxf(0.0, bounty_mark_timer - delta)
	armor_break_timer = maxf(0.0, armor_break_timer - delta)
	patch_plate_barrier_timer = maxf(0.0, patch_plate_barrier_timer - delta)
	acid_zone_timer = maxf(0.0, acid_zone_timer - delta)
	relic_aura_timer = maxf(0.0, relic_aura_timer - delta)
	purifying_hymn_cast_timer = maxf(0.0, purifying_hymn_cast_timer - delta)
	ledger_mark_cast_timer = maxf(0.0, ledger_mark_cast_timer - delta)
	if bounty_target_timer <= 0.0 and bounty_target != null:
		clear_bounty_target()
	if bounty_mark_timer <= 0.0:
		bounty_mark_source = null
		bounty_damage_taken_multiplier = 1.0
	if armor_break_timer <= 0.0:
		armor_break_amount = 0
		armor_break_source_id = ""
	if patch_plate_barrier_timer <= 0.0:
		patch_plate_barrier = 0
	if acid_zone_timer <= 0.0:
		acid_def_penalty = 0
		acid_repair_multiplier = 1.0
	if relic_aura_timer <= 0.0:
		relic_aura_magic_multiplier = 1.0
		relic_aura_status_multiplier = 1.0
		relic_aura_morale_multiplier = 1.0
	if return_scent_timer <= 0.0:
		return_scent_move_multiplier = 1.0
		return_scent_damage_reduction = 0.0
	if home_guard_reduction_timer <= 0.0:
		home_guard_damage_reduction = 0.0
	if seal_telegraph_timer <= 0.0:
		seal_telegraph_source = null
	if rescue_phase_timer > 0.0:
		rescue_phase_timer = maxf(0.0, rescue_phase_timer - delta)
	if duo_mark_timer <= 0.0:
		duo_mark_source_id = ""
	if duo_penalty_timer <= 0.0:
		duo_penalty_move_multiplier = 1.0
		duo_damage_taken_multiplier = 1.0
	if duo_redirect_timer <= 0.0 or duo_redirect_target == null or not is_instance_valid(duo_redirect_target) or not duo_redirect_target.is_alive():
		duo_redirect_fraction = 0.0
		duo_redirect_target = null
	if duo_march_buff_timer > 0.0:
		duo_march_buff_timer = max(0.0, duo_march_buff_timer - delta)
		if duo_march_buff_timer <= 0.0:
			duo_march_move_multiplier = 1.0
	attack_anim_timer = max(0.0, attack_anim_timer - delta)
	skill_anim_timer = max(0.0, skill_anim_timer - delta)
	presentation_skill_anim_timer = maxf(0.0, presentation_skill_anim_timer - delta)
	hit_anim_timer = max(0.0, hit_anim_timer - delta)
	target_focus_timer = max(0.0, target_focus_timer - delta)
	hit_focus_timer = max(0.0, hit_focus_timer - delta)
	growth_preparation_intro_timer = max(0.0, growth_preparation_intro_timer - delta)
	visual_phase = fmod(visual_phase + delta, TAU * 100.0)
	state_age += delta
	if target != null and (not is_instance_valid(target) or not target.is_alive()):
		target = null
		target_focus_timer = 0.0
	for key in skill_cooldowns.keys():
		skill_cooldowns[key] = max(0.0, float(skill_cooldowns[key]) - delta * soft_counter_skill_recovery_multiplier * heart_skill_recovery_multiplier * float(trait_effects.get("cooldown_recovery_multiplier", 1)))
	_update_soft_counter_effects(delta)
	if slow_timer > 0.0:
		slow_timer -= delta
		if slow_timer <= 0.0:
			slow_factor = 1.0
	if shield_timer > 0.0:
		shield_timer -= delta
		if shield_timer <= 0.0:
			damage_reduction = 0.0
	if guard_timer > 0.0:
		guard_timer -= delta
		if guard_timer <= 0.0:
			guard_bonus = 0
	if threat_timer > 0.0:
		threat_timer -= delta
		if threat_timer <= 0.0:
			threat_unit = null
			threat_forced = false
	_update_command_forced_move_override()
	if duo_action_lock_timer > 0.0 or action_interrupt_timer > 0.0:
		velocity = Vector2.ZERO
		_update_animation()
		queue_redraw()
		return

	var destination = _next_destination()
	var destination_distance_before := global_position.distance_to(destination) if not path_points.is_empty() else INF
	var scent_move_multiplier := return_scent_move_multiplier if return_scent_timer > 0.0 else (scent_tracking_move_multiplier if scent_tracking_active and scent_mark_timer > 0.0 else 1.0)
	var speed := effective_move_speed(scent_move_multiplier) * simulation_speed
	if duo_move_lock_timer > 0.0 or seal_move_lock_timer > 0.0:
		speed = 0.0
	var old_position := global_position
	var remaining := speed * frame_delta
	var points_before := path_points.size()
	# Carry unused distance through exact corners instead of idling for one tick.
	# Clamp each segment separately so a turn never cuts through the wall between it.
	while remaining > 0.001 and not path_points.is_empty():
		var offset: Vector2 = path_points[0] - global_position
		var distance := offset.length()
		if distance < 0.05:
			path_points.pop_front()
			continue
		var travel := minf(remaining, distance)
		var next_position := _clamp_to_dungeon_point(global_position + offset / distance * travel)
		var actual_travel := global_position.distance_to(next_position)
		global_position = next_position
		remaining -= travel
		if global_position.distance_to(path_points[0]) < 0.05:
			path_points.pop_front()
		elif actual_travel < travel * 0.5:
			break
	velocity = (global_position - old_position) / maxf(frame_delta, 0.0001)
	if points_before == path_points.size():
		_update_navigation_stall(destination, destination_distance_before, speed > 0.0 and points_before > 0, delta)
	else:
		navigation_stall_time = 0.0
	walk_phase = fmod(walk_phase + global_position.distance_to(old_position) * 0.18, TAU * 100.0)
	_update_animation()
	refresh_depth_slot()
	queue_redraw()

func refresh_depth_slot() -> void:
	var game_root := _game_root()
	var renderer = game_root.get("quarter_renderer") if game_root != null else null
	if renderer != null and renderer.has_method("unit_depth_slot_for_position"):
		z_index = int(renderer.unit_depth_slot_for_position(global_position))
		renderer.update_unit_wall_occlusion(self)
		return
	# 렌더러가 아직 준비되지 않은 순간에도 정적 바닥 위·FrontWallLayer 아래의
	# 같은 깊이 계약을 적용한다.
	z_index = clampi(roundi(global_position.y), FALLBACK_UNIT_DEPTH_MIN, FALLBACK_UNIT_DEPTH_MAX)

func debug_depth_slot() -> int:
	return z_index

func set_simulation_speed(value: float) -> void:
	simulation_speed = clampf(value, 0.25, 4.0)
	if sprite != null:
		sprite.speed_scale = simulation_speed

func _path_point_reach_radius(frame_delta: float, movement_speed: float) -> float:
	# Fast-forward can cross a short waypoint in one physics frame. Consume it
	# before movement instead of oscillating around it indefinitely.
	return maxf(PATH_POINT_REACHED_RADIUS, movement_speed * frame_delta * 1.05)

func set_path(points: Array) -> void:
	path_points.clear()
	for point_value in points:
		if not (point_value is Vector2):
			continue
		var safe_point := _clamp_to_dungeon_point(point_value)
		if path_points.is_empty() or path_points[-1].distance_to(safe_point) > 1.0:
			path_points.append(safe_point)
	if not path_points.is_empty() and path_points[0].distance_to(global_position) < 0.05:
		path_points.pop_front()
	navigation_stall_time = 0.0

func stop_navigation() -> void:
	path_points.clear()
	velocity = Vector2.ZERO
	navigation_stall_time = 0.0


func _update_navigation_stall(destination: Vector2, distance_before: float, movement_requested: bool, delta: float) -> void:
	if not movement_requested or path_points.is_empty() or not is_finite(distance_before):
		navigation_stall_time = 0.0
		return
	var distance_after := global_position.distance_to(destination)
	if distance_after < distance_before - NAVIGATION_PROGRESS_EPSILON:
		navigation_stall_time = 0.0
		return
	navigation_stall_time += delta
	if navigation_stall_time < NAVIGATION_STALL_TIMEOUT:
		return
	path_points.pop_front()
	velocity = Vector2.ZERO
	navigation_stall_time = 0.0

func _record_blocked_damage(amount: int) -> void:
	var game = _game_root()
	if faction=="monster" and game!=null and amount>0:
		game._record_monster_contribution(unit_id,"blocked_damage",amount)

func apply_interrupt(seconds: float) -> void:
	action_interrupt_timer = maxf(action_interrupt_timer, seconds)

func apply_fear(seconds: float, immunity_after: float = 4.0) -> bool:
	if fear_immunity_timer > 0.0 or seconds <= 0.0:
		return false
	fear_timer = maxf(fear_timer, seconds)
	fear_immunity_timer = maxf(fear_immunity_timer, seconds + immunity_after)
	stop_navigation()
	return true

func is_alive() -> bool:
	_sync_crown_body()
	return not down and hp > 0

func is_targetable_by(observer:Node=null)->bool:
	if down or hp<=0 or is_queued_for_deletion():return false
	if unit_id!="shadow_duelist":return true
	var game_root=_game_root()
	return game_root.combat_scene.native_objectives.targetable(self,observer) if game_root!=null else true
func effective_atk()->int:
	var game_root=_game_root()
	return roundi(atk*game_root.combat_scene.native_objectives.attack_factor(self)) if game_root!=null else atk
func _native_incoming_factor()->float:
	var game_root=_game_root()
	return game_root.combat_scene.native_objectives.incoming_factor(self) if game_root!=null else 1.0

func _trait_incoming_factor() -> float:
	var value := GrowthTraits.aura(self, "ally_damage_multiplier", 1.0)
	if float(hp) / maxf(1, max_hp) <= float(trait_effects.get("low_hp_threshold", -1)):
		value *= float(trait_effects.get("low_hp_damage_multiplier", 1))
	return value

func receive_damage(amount: int) -> int:
	_sync_crown_body()
	# A cancelled or rounded-to-zero hit must not consume HP or barriers.
	if down or amount <= 0:
		return 0
	set_meta("redirect_actual_hp_loss",0)
	var redirect_target: UnitActor = duo_redirect_target if duo_redirect_timer > 0.0 and is_instance_valid(duo_redirect_target) and duo_redirect_target.is_alive() else null
	var redirect_fraction := duo_redirect_fraction if redirect_target != null else 0.0
	if redirect_target!=null and redirect_target.has_meta("promotion_plush_active") and (not bool(redirect_target.get_meta("promotion_plush_active")) or redirect_target.hp<=redirect_target.max_hp*.15):
		redirect_target=null; redirect_fraction=0
	if royal_jelly_redirect_timer > 0.0 and is_instance_valid(royal_jelly_redirect_target) and royal_jelly_redirect_target.is_alive() and royal_jelly_redirect_fraction > redirect_fraction:
		redirect_target = royal_jelly_redirect_target
		redirect_fraction = royal_jelly_redirect_fraction
	if not damage_redirect_in_progress and redirect_target != null and redirect_target != self:
		var redirected := clampi(int(round(float(maxi(0, amount)) * redirect_fraction)), 0, maxi(0, amount - 1))
		amount -= redirected
		if redirected > 0:
			damage_redirect_in_progress = true
			var redirect_hp_before:int=redirect_target.hp
			var receiving: bool=bool(redirect_target.get_meta("promotion_plush_active",false))
			var previous_redirect: bool=redirect_target.damage_redirect_in_progress
			if receiving: redirect_target.damage_redirect_in_progress=true
			var redirected_dealt := redirect_target.receive_damage(redirected)
			if receiving:
				redirect_target.damage_redirect_in_progress=previous_redirect
				redirect_target.set_meta("promotion_redirect_loss",int(redirect_target.get_meta("promotion_redirect_loss",0))+maxi(0,redirect_hp_before-int(redirect_target.hp)))
				if redirect_target.hp<=redirect_target.max_hp*.15 and redirect_target.has_method("promotion_end_proxy"): redirect_target.promotion_end_proxy()
			set_meta("redirect_actual_hp_loss",maxi(0,redirect_hp_before-int(redirect_target.hp)))
			damage_redirect_in_progress = false
			if redirected_dealt > 0:
				damage_redirected.emit(redirect_target, redirected_dealt)
	var status_reduction := return_scent_damage_reduction if return_scent_timer > 0.0 else 0.0
	if home_guard_reduction_timer > 0.0:
		status_reduction = maxf(status_reduction, home_guard_damage_reduction)
	if royal_jelly_timer > 0.0:
		status_reduction = maxf(status_reduction, royal_jelly_damage_reduction)
	var final_amount = max(1, int(round(float(amount) * (1.0 - damage_reduction) * (1.0 - clampf(status_reduction, 0.0, 0.8)) * soft_counter_damage_taken_multiplier * boss_damage_taken_multiplier * duo_damage_taken_multiplier * _native_incoming_factor() * _trait_incoming_factor())))
	if patch_plate_barrier > 0 and patch_plate_barrier_timer > 0.0:
		var patch_blocked := mini(patch_plate_barrier, final_amount)
		patch_plate_barrier -= patch_blocked
		final_amount -= patch_blocked
		if patch_plate_barrier <= 0:
			patch_plate_barrier_timer = 0.0
		if final_amount <= 0:
			_record_blocked_damage(amount)
			hp_changed.emit(self)
			queue_redraw()
			return 0
	if mori_barrier > 0 and mori_barrier_timer>0.0:
		var game_root=_game_root()
		if game_root==null or not game_root.combat_scene.royal_support.barrier_active(mori_barrier_source_id):clear_mori_barrier()
	if mori_barrier > 0 and mori_barrier_timer>0.0:
		var blocked:=mini(mori_barrier,final_amount)
		mori_barrier-=blocked;final_amount-=blocked
		var game_root=_game_root()
		if game_root!=null:game_root.combat_scene.royal_support.record_absorbed(mori_barrier_source_id,blocked)
		if mori_barrier<=0:clear_mori_barrier()
		if final_amount<=0:
			_record_blocked_damage(amount)
			hp_changed.emit(self);queue_redraw();return 0
	if duo_barrier > 0:
		var blocked := mini(duo_barrier, final_amount)
		duo_barrier -= blocked
		final_amount -= blocked
		if final_amount <= 0:
			_record_blocked_damage(amount)
			hp_changed.emit(self)
			queue_redraw()
			return 0
	if bond_combat!=null: final_amount = bond_combat.incoming(self,final_amount)
	if hp-final_amount<=0:
		var game_root=_game_root()
		if game_root!=null and game_root.combat_scene.royal_support.prevent_fatal(self,final_amount):final_amount=maxi(0,hp-1)
	if unit_id == "slime" and amount > final_amount:
		var blocked: int = int(get_meta("ach_blocked",0))+maxi(0,amount-final_amount)
		set_meta("ach_blocked",blocked)
		AchievementService.record("monster_moment",{"pudding_blocked":blocked})
	var native_hp_before:int=hp
	_record_blocked_damage(maxi(0,amount-final_amount))
	hp = max(0, hp - final_amount)
	if hp > 0 and is_instance_valid(redirect_target) and redirect_target.unit_id == "curse_doll" and int(get_meta("redirect_actual_hp_loss",0)) > 0 and native_hp_before <= final_amount+int(get_meta("redirect_actual_hp_loss",0)):
		var ach_game = _game_root()
		if ach_game != null and ach_game.enemy_units.any(func(u): return is_instance_valid(u) and (bool(DataRegistry.enemies.get(u.unit_id,{}).get("boss",false)) or "leon" in str(u.unit_id))):
			AchievementService.record("monster_moment",{"doll_saved_ally_in_boss":true})
	var native_root=_game_root()
	if native_root!=null and native_hp_before>hp:
		native_root.combat_scene.native_objectives.damage_received(self,native_hp_before,hp)
		native_root.support_mastery.record_hp_loss(self,native_hp_before-hp)
	hp_changed.emit(self)
	if hp <= 0:
		down = true
		target = null
		target_focus_timer = 0.0
		path_points.clear()
		set_tactical_state(Constants.UNIT_STATE_DOWN, "전투 불능")
		modulate = Color(0.35, 0.35, 0.38, 0.85)
		name_label.text = "%s DOWN" % display_name
		_sync_combat_label_visibility()
		_play_animation("down")
		_apply_visual_pose()
		downed.emit(self)
	queue_redraw()
	return final_amount
func apply_royal_jelly_guard(seconds: float, reduction: float) -> void:
	royal_jelly_timer = maxf(royal_jelly_timer, maxf(0.0, seconds))
	royal_jelly_damage_reduction = clampf(reduction, 0.0, 0.8)
	queue_redraw()

func apply_royal_jelly_redirect(protector: UnitActor, seconds: float, fraction: float) -> void:
	if not is_instance_valid(protector) or protector == self or not protector.is_alive(): return
	royal_jelly_redirect_target = protector
	royal_jelly_redirect_timer = maxf(0.0, seconds)
	royal_jelly_redirect_fraction = clampf(fraction, 0.0, 0.5)

func receive_magic_damage(amount: int) -> int:
	var adjusted := maxi(0, int(round(float(maxi(0, amount)) * relic_aura_magic_multiplier)))
	return receive_damage(adjusted)


func outgoing_heal_amount(amount: int, crown_enabled:bool=true) -> int:
	_sync_crown_body()
	var multiplier:float=(outgoing_healing_multiplier if crown_enabled else 1.0) * support_effect_multiplier * float(trait_effects.get("healing_multiplier", 1.0))
	if mori_healing_penalty_timer>0.0:multiplier*=mori_healing_penalty_multiplier
	return maxi(0,roundi(float(amount)*multiplier))

func resolved_heal_amount(amount:int,ignore_healing_fatigue:bool=false)->int:
	var fatigue_multiplier:=1.0 if ignore_healing_fatigue else soft_counter_healing_multiplier*heart_healing_multiplier
	return maxi(1,roundi(float(amount)*fatigue_multiplier)) if amount>0 else 0

func grant_mori_barrier(amount:int,seconds:float,source_id:int)->void:
	mori_barrier=maxi(mori_barrier,maxi(0,amount));mori_barrier_timer=maxf(0.0,seconds);mori_barrier_source_id=source_id
	hp_changed.emit(self);queue_redraw()

func clear_mori_barrier()->void:
	mori_barrier=0;mori_barrier_timer=0.0;mori_barrier_source_id=0

func heal(amount: int, heart_event_token: String = "", ignore_healing_fatigue: bool = false) -> int:
	_sync_crown_body()
	if down:
		return 0
	var before := hp
	var adjusted_amount:=resolved_heal_amount(amount,ignore_healing_fatigue)
	hp = min(max_hp, hp + adjusted_amount)
	var effective := maxi(0, hp - before)
	hp_changed.emit(self)
	_sync_combat_label_visibility()
	if effective > 0:
		effective_healed.emit(self, effective, heart_event_token)
	queue_redraw()
	return effective


func grant_duo_barrier(amount: int) -> void:
	duo_barrier = maxi(duo_barrier, maxi(0, amount))
	hp_changed.emit(self)
	queue_redraw()


func grant_patch_plate_barrier(amount: int, seconds: float) -> int:
	var granted := maxi(0, amount)
	patch_plate_barrier = maxi(patch_plate_barrier, granted)
	patch_plate_barrier_timer = maxf(patch_plate_barrier_timer, maxf(0.0, seconds))
	hp_changed.emit(self)
	queue_redraw()
	return patch_plate_barrier


func apply_armor_break(amount: int, seconds: float, source_id: String = "") -> bool:
	var reduction := maxi(0, amount)
	var duration := _hostile_status_duration(maxf(0.0, seconds))
	if reduction <= 0 or duration <= 0.0:
		return false
	if armor_break_timer <= 0.0:
		armor_break_amount = reduction
		armor_break_source_id = source_id
	armor_break_timer = duration
	queue_redraw()
	return true


func add_scrap_stack(amount: int = 1, maximum: int = 3) -> int:
	scrap_stacks = clampi(scrap_stacks + maxi(0, amount), 0, maxi(0, maximum))
	queue_redraw()
	return scrap_stacks


func consume_scrap_stacks() -> int:
	var consumed := scrap_stacks
	scrap_stacks = 0
	queue_redraw()
	return consumed


func apply_acid_zone(seconds: float, defense_penalty: int, repair_multiplier: float) -> void:
	acid_zone_timer = maxf(acid_zone_timer, maxf(0.0, seconds))
	acid_def_penalty = clampi(maxi(acid_def_penalty, defense_penalty), 0, 2)
	acid_repair_multiplier = maxf(0.6, minf(acid_repair_multiplier, repair_multiplier))
	queue_redraw()


func apply_relic_aura(seconds: float, magic_multiplier: float, status_multiplier: float, morale_multiplier: float) -> void:
	relic_aura_timer = maxf(relic_aura_timer, maxf(0.0, seconds))
	relic_aura_magic_multiplier = minf(relic_aura_magic_multiplier, clampf(magic_multiplier, 0.0, 1.0))
	relic_aura_status_multiplier = minf(relic_aura_status_multiplier, clampf(status_multiplier, 0.0, 1.0))
	relic_aura_morale_multiplier = minf(relic_aura_morale_multiplier, clampf(morale_multiplier, 0.0, 1.0))
	queue_redraw()


func has_relic_aura() -> bool:
	return relic_aura_timer > 0.0


func repair_output_multiplier() -> float:
	return acid_repair_multiplier if acid_zone_timer > 0.0 else 1.0


func apply_duo_action_lock(seconds: float) -> void:
	duo_action_lock_timer = maxf(duo_action_lock_timer, maxf(0.0, seconds))
	stop_navigation()


func duo_action_locked() -> bool:
	return duo_action_lock_timer > 0.0


func command_movement_block_reason() -> String:
	if down:
		return "전투 불능"
	if seal_move_lock_timer > 0.0:
		return "이동 봉인"
	if action_interrupt_timer > 0.0:
		return "경직"
	if duo_action_lock_timer > 0.0:
		return "합동 행동 중"
	if duo_move_lock_timer > 0.0:
		return "합동 이동 잠금"
	return ""


func command_forced_move_response() -> Dictionary:
	var forced_move := bool(get_meta("v122_command_forced_move", false))
	if not forced_move:
		return {"active": false, "ready": true, "reason": ""}
	var issued_at_msec := int(get_meta("v122_command_forced_move_issued_at_msec", Time.get_ticks_msec()))
	var elapsed_seconds := maxf(0.0, float(Time.get_ticks_msec() - issued_at_msec) / 1000.0)
	var reason := command_movement_block_reason()
	var friendly_lock := duo_action_lock_timer > 0.0 or duo_move_lock_timer > 0.0
	var hostile_lock := action_interrupt_timer > 0.0 or seal_move_lock_timer > 0.0
	# A friendly linked action is preempted by this order on this physics tick.
	# Report it as ready so the controller does not surface a stale "waiting" toast
	# before this unit releases the lock below.
	if friendly_lock and not hostile_lock and elapsed_seconds >= COMMAND_RESPONSE_DEADLINE_SECONDS:
		return {
			"active": true,
			"ready": true,
			"reason": "",
			"elapsed_seconds": elapsed_seconds,
			"deadline_missed": false,
			"preempting_friendly_lock": true
		}
	return {
		"active": true,
		"ready": reason == "",
		"reason": reason,
		"elapsed_seconds": elapsed_seconds,
		"deadline_missed": reason != "" and elapsed_seconds > COMMAND_RESPONSE_DEADLINE_SECONDS
	}


func _update_command_forced_move_override() -> void:
	if not bool(get_meta("v122_command_forced_move", false)):
		remove_meta("v122_command_forced_move_issued_at_msec")
		remove_meta("v122_command_forced_move_preempted")
		return
	if not has_meta("v122_command_forced_move_issued_at_msec"):
		set_meta("v122_command_forced_move_issued_at_msec", Time.get_ticks_msec())
	var issued_at_msec := int(get_meta("v122_command_forced_move_issued_at_msec", Time.get_ticks_msec()))
	var elapsed_seconds := maxf(0.0, float(Time.get_ticks_msec() - issued_at_msec) / 1000.0)
	# Hostile control effects remain legitimate hard constraints. A linked friendly
	# action is different: let it finish briefly, then yield to the player order.
	if elapsed_seconds < COMMAND_RESPONSE_DEADLINE_SECONDS or action_interrupt_timer > 0.0 or seal_move_lock_timer > 0.0:
		return
	if duo_action_lock_timer > 0.0 or duo_move_lock_timer > 0.0:
		duo_action_lock_timer = 0.0
		duo_move_lock_timer = 0.0
		set_meta("v122_command_forced_move_preempted", true)


func apply_duo_move_lock(seconds: float) -> void:
	duo_move_lock_timer = maxf(duo_move_lock_timer, maxf(0.0, seconds))


func apply_duo_march_buff(seconds: float, defense_bonus: int, move_multiplier: float) -> void:
	activate_guard(seconds, defense_bonus)
	duo_march_buff_timer = maxf(duo_march_buff_timer, seconds)
	duo_march_move_multiplier = maxf(duo_march_move_multiplier, move_multiplier)


func apply_duo_penalty(seconds: float, move_multiplier: float = 1.0, damage_taken_multiplier: float = 1.0) -> void:
	duo_penalty_timer = maxf(duo_penalty_timer, maxf(0.0, seconds))
	duo_penalty_move_multiplier = minf(duo_penalty_move_multiplier, clampf(move_multiplier, 0.1, 1.0))
	duo_damage_taken_multiplier = maxf(duo_damage_taken_multiplier, clampf(damage_taken_multiplier, 1.0, 1.25))


func apply_duo_damage_redirect(protector: UnitActor, seconds: float, fraction: float) -> void:
	if protector == null or not is_instance_valid(protector) or not protector.is_alive() or protector == self:
		return
	duo_redirect_target = protector
	duo_redirect_timer = maxf(duo_redirect_timer, maxf(0.0, seconds))
	duo_redirect_fraction = maxf(duo_redirect_fraction, clampf(fraction, 0.0, 0.5))


func receive_morale_damage(amount: int) -> int:
	var before := morale
	var adjusted := maxi(0, int(round(float(maxi(0, amount)) * relic_aura_morale_multiplier)))
	morale = maxi(0, morale - adjusted)
	return before - morale


func apply_duo_mark(seconds: float, source_instance_id: String) -> void:
	duo_mark_timer = maxf(duo_mark_timer, maxf(0.0, seconds))
	duo_mark_source_id = source_instance_id


func apply_rescue_phase(seconds: float) -> void:
	rescue_phase_timer = maxf(rescue_phase_timer, maxf(0.0, seconds))


func apply_action_interrupt(seconds: float) -> void:
	action_interrupt_timer = maxf(action_interrupt_timer, _hostile_status_duration(maxf(0.0, seconds)))
	if action_interrupt_timer > 0.0:
		purifying_hymn_cast_timer = 0.0


func start_scent_mark(target_unit: UnitActor, seconds: float, move_multiplier: float, attack_multiplier: float) -> void:
	scent_mark_target = target_unit
	scent_mark_timer = maxf(0.0, seconds)
	scent_tracking_move_multiplier = maxf(1.0, move_multiplier)
	scent_marked_attack_multiplier = maxf(1.0, attack_multiplier)
	scent_tracking_active = target_unit != null
	end_return_scent()
	queue_redraw()


func has_active_scent_mark() -> bool:
	return scent_mark_timer > 0.0 and scent_mark_target != null and is_instance_valid(scent_mark_target) and scent_mark_target.is_alive()


func preferred_attack_target(opponents: Array, attack_distance: float) -> UnitActor:
	if bounty_target_timer > 0.0 and bounty_target != null and is_instance_valid(bounty_target) and bounty_target.is_alive() and opponents.has(bounty_target) and global_position.distance_to(bounty_target.global_position) <= attack_distance:
		return bounty_target
	if not has_active_scent_mark() or not opponents.has(scent_mark_target):
		return null
	if global_position.distance_to(scent_mark_target.global_position) > attack_distance:
		return null
	return scent_mark_target


func attack_multiplier_against(target_unit: UnitActor) -> float:
	if has_active_scent_mark() and target_unit == scent_mark_target:
		return scent_marked_attack_multiplier
	return 1.0


func apply_bounty_target(target_unit: UnitActor, seconds: float, damage_multiplier: float) -> void:
	clear_bounty_target()
	bounty_target = target_unit
	bounty_target_timer = maxf(0.0, seconds)
	if bounty_target != null:
		bounty_target.bounty_mark_source = self
		bounty_target.bounty_mark_timer = bounty_target_timer
		bounty_target.bounty_damage_taken_multiplier = clampf(damage_multiplier, 1.0, 1.15)
		bounty_target.queue_redraw()
	queue_redraw()


func clear_bounty_target() -> void:
	if bounty_target != null and is_instance_valid(bounty_target) and bounty_target.bounty_mark_source == self:
		bounty_target.bounty_mark_source = null
		bounty_target.bounty_mark_timer = 0.0
		bounty_target.bounty_damage_taken_multiplier = 1.0
		bounty_target.queue_redraw()
	bounty_target = null
	bounty_target_timer = 0.0
	queue_redraw()


func damage_taken_multiplier_from(attacker: UnitActor) -> float:
	if bounty_mark_timer > 0.0 and bounty_mark_source == attacker:
		return clampf(bounty_damage_taken_multiplier, 1.0, 1.15)
	return 1.0


func begin_return_scent(seconds: float, move_multiplier: float, reduction: float) -> void:
	scent_tracking_active = false
	scent_mark_timer = 0.0
	scent_mark_target = null
	return_scent_timer = maxf(return_scent_timer, maxf(0.0, seconds))
	return_scent_move_multiplier = maxf(1.0, move_multiplier)
	return_scent_damage_reduction = clampf(reduction, 0.0, 0.8)
	queue_redraw()


func end_return_scent() -> void:
	return_scent_timer = 0.0
	return_scent_move_multiplier = 1.0
	return_scent_damage_reduction = 0.0
	queue_redraw()


func apply_home_guard_reduction(seconds: float, reduction: float) -> void:
	home_guard_reduction_timer = maxf(home_guard_reduction_timer, maxf(0.0, seconds))
	home_guard_damage_reduction = maxf(home_guard_damage_reduction, clampf(reduction, 0.0, 0.8))


func begin_seal_chain_telegraph(source: UnitActor, seconds: float) -> void:
	seal_telegraph_source = source
	seal_telegraph_timer = maxf(seal_telegraph_timer, maxf(0.0, seconds))
	queue_redraw()


func cancel_seal_chain_telegraph(source: UnitActor = null) -> void:
	if source != null and seal_telegraph_source != source:
		return
	seal_telegraph_source = null
	seal_telegraph_timer = 0.0
	queue_redraw()


func apply_seal_chain(move_seconds: float, skill_seconds: float, immunity_seconds: float) -> void:
	# The authored mail-route capture weakness belongs only to hostile sealing,
	# never the friendly immunity timer. Sample current crown once per application.
	var capture_multiplier:=1.15 if _current_crown_body_active() and str(crown_body_descriptor.get("form_id",""))=="crown_popo_grand_night_courier" else 1.0
	seal_move_lock_timer = maxf(seal_move_lock_timer, _heart_control_duration(maxf(0.0, move_seconds))*capture_multiplier)
	seal_skill_lock_timer = maxf(seal_skill_lock_timer, _hostile_status_duration(maxf(0.0, skill_seconds))*capture_multiplier)
	seal_target_immunity_timer = maxf(seal_target_immunity_timer, maxf(0.0, immunity_seconds))
	cancel_seal_chain_telegraph()
	set_tactical_state(Constants.UNIT_STATE_SEEK_TARGET, "봉인 사슬", "이동·스킬 제한")
	queue_redraw()


func active_skills_locked() -> bool:
	return seal_skill_lock_timer > 0.0


func reduce_seal_move_lock(multiplier: float = 0.5) -> bool:
	if seal_move_lock_timer <= 0.0:
		return false
	seal_move_lock_timer *= clampf(multiplier, 0.0, 1.0)
	queue_redraw()
	return true


func cleanse_one_negative_status() -> bool:
	if armor_break_timer > 0.0:
		armor_break_timer = 0.0
		armor_break_amount = 0
		armor_break_source_id = ""
		queue_redraw()
		return true
	if reduce_seal_move_lock(0.5):
		return true
	if slow_timer > 0.0:
		slow_timer = 0.0
		slow_factor = 1.0
		return true
	if threat_timer > 0.0:
		threat_timer = 0.0
		threat_unit = null
		threat_forced = false
		return true
	if not soft_counter_effects.is_empty():
		soft_counter_effects.erase(soft_counter_effects.keys()[0])
		return true
	return false


func negative_status_count() -> int:
	var count := 0
	count += 1 if armor_break_timer > 0.0 else 0
	count += 1 if seal_move_lock_timer > 0.0 else 0
	count += 1 if slow_timer > 0.0 else 0
	count += 1 if threat_timer > 0.0 else 0
	count += soft_counter_effects.size()
	return count

func cleanse_all_negative_status()->int:
	var count:=royal_cleansable_status_count()
	armor_break_timer=0.0;armor_break_amount=0;armor_break_source_id=""
	seal_move_lock_timer=0.0;seal_skill_lock_timer=0.0;seal_telegraph_timer=0.0;seal_telegraph_source=null
	slow_timer=0.0;slow_factor=1.0
	if threat_forced:threat_timer=0.0;threat_unit=null;threat_forced=false
	soft_counter_effects.clear();_refresh_soft_counter_multipliers()
	queue_redraw();return count

func royal_cleansable_status_count()->int:
	var count:=negative_status_count()
	if threat_timer>0.0 and not threat_forced:count-=1
	if seal_skill_lock_timer>0.0 and seal_move_lock_timer<=0.0:count+=1
	return maxi(0,count)


func begin_purifying_hymn(seconds: float) -> void:
	purifying_hymn_cast_timer = maxf(0.0, seconds)
	skill_anim_timer = maxf(skill_anim_timer, purifying_hymn_cast_timer)
	set_tactical_state(Constants.UNIT_STATE_CAST_SKILL, "정화 성가", "시전 중")
	queue_redraw()


func cancel_purifying_hymn() -> void:
	purifying_hymn_cast_timer = 0.0
	queue_redraw()


func begin_ledger_mark_cast(seconds: float, room_name: String) -> void:
	ledger_mark_cast_timer = maxf(0.0, seconds)
	skill_anim_timer = maxf(skill_anim_timer, ledger_mark_cast_timer)
	set_tactical_state(Constants.UNIT_STATE_CAST_SKILL, "부채 표식 예고", room_name)
	queue_redraw()


func cancel_ledger_mark_cast() -> void:
	ledger_mark_cast_timer = 0.0
	queue_redraw()

func apply_slow(seconds: float, factor: float) -> void:
	var duration := _heart_control_duration(seconds)
	slow_timer = max(slow_timer, duration)
	slow_factor = min(slow_factor, factor)

func apply_root(seconds: float) -> void:
	var duration := _heart_control_duration(seconds)
	slow_timer = max(slow_timer, duration)
	slow_factor = 0.0

func apply_taunt(attacker: UnitActor, seconds: float = 4.0) -> void:
	mark_threat(attacker, _heart_control_duration(seconds), true)

func _heart_control_duration(seconds: float) -> float:
	var duration := _hostile_status_duration(seconds)
	if heart_first_control_available and heart_first_control_multiplier > 1.0:
		duration *= heart_first_control_multiplier
		heart_first_control_available = false
		first_heart_control_applied.emit(self)
	return duration


func _hostile_status_duration(seconds: float) -> float:
	var resistance:=1.0
	if _current_crown_body_active():resistance=maxf(1.0,float(crown_body_descriptor.get("multipliers",{}).get("status_resistance",1.0)))
	# NEW_DESIGN: normalized resistance1.06 means duration/1.06. Existing
	# timers are not rescaled when the sanctuary changes state.
	var courier:=1.0
	if not crown_courier_sources.is_empty():
		var game_root=_game_root()
		if game_root!=null:courier=game_root.combat_scene.crown_mobility.resistance_factor(self)
	return maxf(0.0, seconds) * relic_aura_status_multiplier * consecrated_status_multiplier / resistance * courier * float(trait_effects.get("hostile_duration_multiplier", 1.0))

func _current_crown_body_active()->bool:
	if crown_body_descriptor.is_empty() or faction!=Constants.FACTION_MONSTER:return false
	var game_root=_game_root()
	return game_root!=null and game_root.combat_scene!=null and game_root.combat_scene._active_crown_id(self)==str(crown_body_descriptor.get("form_id",""))

func _sync_crown_body()->void:
	if _crown_body_syncing or crown_base_body.is_empty():return
	var active:bool=_current_crown_body_active()
	if active==_crown_body_active:return
	_crown_body_syncing=true
	_crown_body_active=active
	var multipliers:Dictionary=crown_body_descriptor.get("multipliers",{}) if active else {}
	max_hp=maxi(1,roundi(float(crown_base_body.max_hp)*float(multipliers.get("max_hp",1.0))))
	atk=roundi(float(crown_base_body.atk)*float(multipliers.get("atk",1.0)))
	def=roundi(float(crown_base_body.def)*float(multipliers.get("def",1.0)))
	move_speed=float(crown_base_body.move_speed)*float(multipliers.get("move_speed",1.0))
	outgoing_healing_multiplier=float(crown_base_body.get("outgoing_healing_multiplier",1.0))*float(multipliers.get("healing",1.0))
	var source_sprite_path:String=str(crown_body_descriptor.get("crown_sprite" if active else "base_sprite",""))
	if source_sprite_path!="" and source_sprite_path!=sprite_path:
		var previous_animation:String=str(sprite.animation)
		_configure_combat_sprite(source_sprite_path)
		_play_animation(previous_animation if sprite.sprite_frames.has_animation(previous_animation) else "down" if down else "idle_down")
		_apply_visual_pose()
		# Rebind native chroma + wall-depth immediately; the wall canvas consumes
		# registered bodies before the actor's next physics frame.
		refresh_depth_slot()
	# NEW_POLICY: preserve absolute living HP, clip only the lower maximum.
	# A layer transition is neither damage nor healing and never revives.
	hp=clampi(hp,1,max_hp) if not down and hp>0 else 0
	hp_changed.emit(self)
	_crown_body_syncing=false
	queue_redraw()

func activate_shield(seconds: float, reduction: float, status_label: String = "점액 방패") -> void:
	shield_timer = max(shield_timer, seconds)
	damage_reduction = max(damage_reduction, reduction * soft_counter_shield_multiplier)
	set_tactical_state(Constants.UNIT_STATE_CAST_SKILL, status_label)
	skill_anim_timer = max(skill_anim_timer, 0.45)
	queue_redraw()

func activate_guard(seconds: float, bonus: int) -> void:
	guard_timer = max(guard_timer, seconds)
	guard_bonus = max(guard_bonus, bonus)
	set_tactical_state(Constants.UNIT_STATE_CAST_SKILL, "통로 막기")
	skill_anim_timer = max(skill_anim_timer, 0.45)
	queue_redraw()

func effective_def() -> int:
	var forge:=0
	if crown_forge_bonus>0:
		var game_root=_game_root()
		if game_root!=null:forge=game_root.combat_scene.crown_facilities.forge_bonus(self)
	var value:int=maxi(0, def + roundi(GrowthTraits.aura(self, "ally_def_bonus", 0)) + guard_bonus + heart_def_bonus + forge + _crown_anchor_bonus() - armor_break_amount - acid_def_penalty - _crown_ember_def_penalty())
	var game_root=_game_root()
	return roundi(value*game_root.combat_scene.crown_command.defense_factor(self)*game_root.combat_scene.native_objectives.defense_factor(self)) if game_root!=null else value

func _crown_ember_def_penalty()->int:
	if crown_ember_sources.is_empty():return 0
	var game_root=_game_root()
	return game_root.combat_scene.crown_flame.def_penalty(self) if game_root!=null else 0
func _crown_ember_slow_factor()->float:
	if crown_ember_sources.is_empty():return 1.0
	var game_root=_game_root()
	return game_root.combat_scene.crown_flame.slow_factor(self) if game_root!=null else 1.0

func _crown_anchor_bonus()->int:
	if not crown_anchor_pending:return 0
	var game_root=_game_root()
	return game_root.combat_scene.crown_mobility.anchor_bonus(self) if game_root!=null else 0
func _validate_courier_buffs()->void:
	if crown_courier_sources.is_empty():return
	var game_root=_game_root()
	if game_root!=null:game_root.combat_scene.crown_mobility.validate_buffs(self)

func mark_threat(attacker: UnitActor, seconds: float = 4.0, forced: bool = false) -> void:
	# Ordinary retaliation memory must not replace an active explicit taunt.
	if threat_forced and threat_timer > 0.0 and not forced:
		return
	threat_unit = attacker
	threat_timer = max(threat_timer, seconds)
	threat_forced = forced

func forced_attack_target(opponents: Array, attack_distance: float) -> UnitActor:
	if not threat_forced or threat_timer <= 0.0:
		return null
	if threat_unit == null or not is_instance_valid(threat_unit) or not threat_unit.is_alive():
		return null
	if not opponents.has(threat_unit) or global_position.distance_to(threat_unit.global_position) > attack_distance:
		return null
	return threat_unit

func mark_action_target(unit: UnitActor, seconds: float = ACTION_FOCUS_DURATION) -> void:
	if unit == null or not is_instance_valid(unit) or not unit.is_alive():
		target = null
		target_focus_timer = 0.0
		queue_redraw()
		return
	target = unit
	target_focus_timer = max(target_focus_timer, seconds)
	queue_redraw()

func set_selected(value: bool) -> void:
	selected = value
	if not selected:
		clear_skill_preview()
	_sync_combat_label_visibility()
	queue_redraw()

func set_skill_preview(range_value: float, preview_targets: Array, preview_label: String) -> void:
	skill_preview_active = true
	skill_preview_range = max(0.0, range_value)
	skill_preview_targets.clear()
	for preview_target in preview_targets:
		if preview_target != null and is_instance_valid(preview_target) and preview_target.is_alive():
			skill_preview_targets.append(preview_target)
	skill_preview_label = preview_label
	queue_redraw()

func clear_skill_preview() -> void:
	skill_preview_active = false
	skill_preview_range = 0.0
	skill_preview_targets.clear()
	skill_preview_label = ""
	queue_redraw()

func skill_ready(skill_id: String) -> bool:
	return float(skill_cooldowns.get(skill_id, 0.0)) <= 0.0

func set_skill_cooldown(skill_id: String, seconds: float) -> void:
	skill_cooldowns[skill_id] = seconds

func play_attack(target_position: Vector2 = Vector2.ZERO) -> void:
	if target_position != Vector2.ZERO:
		var direction = (target_position - global_position).normalized()
		if direction != Vector2.ZERO:
			action_direction = direction
	attack_anim_timer = ATTACK_ANIM_DURATION
	_play_animation("attack_down")

func play_skill(target_position: Vector2 = Vector2.ZERO) -> void:
	if target_position != Vector2.ZERO:
		var direction = (target_position - global_position).normalized()
		if direction != Vector2.ZERO:
			action_direction = direction
	skill_anim_timer = SKILL_ANIM_DURATION
	_play_animation("skill_down", true)

func play_hit(source_position: Vector2) -> void:
	if down:
		return
	var direction = (global_position - source_position).normalized()
	hit_direction = direction if direction != Vector2.ZERO else -action_direction
	hit_anim_timer = HIT_REACTION_DURATION
	hit_focus_timer = HIT_FOCUS_DURATION
	queue_redraw()

func play_skill_visual(target_position: Vector2 = Vector2.ZERO, immediate_contact: bool = false) -> void:
	# Separate from skill_anim_timer: enemy interruption/cast rules read that
	# gameplay-facing timer and must never be changed by presentation.
	if target_position != Vector2.ZERO:
		var direction := (target_position - global_position).normalized()
		if direction != Vector2.ZERO: action_direction = direction
	presentation_skill_anim_timer = SKILL_ANIM_DURATION
	presentation_skill_immediate_contact = immediate_contact
	_play_animation("skill_down", true)
	if immediate_contact and sprite.sprite_frames.get_frame_count("skill_down") >= 3:
		sprite.frame = 2
	_apply_visual_pose()

func activate_growth_preparation(preparation_name: String, preparation_summary: String) -> void:
	growth_preparation_name = preparation_name
	growth_preparation_summary = preparation_summary
	growth_preparation_intro_timer = GROWTH_PREPARATION_INTRO_DURATION
	queue_redraw()

func has_growth_preparation() -> bool:
	return growth_preparation_name != ""

func set_tactical_state(state: String, intent: String = "", target_name: String = "") -> void:
	if tactical_state != state:
		tactical_state = state
		state_age = 0.0
	if intent != "":
		intent_text = intent
	target_text = target_name

func state_label() -> String:
	match tactical_state:
		Constants.UNIT_STATE_IDLE:
			return "대기"
		Constants.UNIT_STATE_MOVE_TO_ROOM:
			return "이동"
		Constants.UNIT_STATE_SEEK_TARGET:
			return "탐색"
		Constants.UNIT_STATE_MOVE_TO_TARGET:
			return "접근"
		Constants.UNIT_STATE_ATTACK:
			return "공격"
		Constants.UNIT_STATE_CAST_SKILL:
			return "스킬"
		Constants.UNIT_STATE_RETREAT:
			return "후퇴"
		Constants.UNIT_STATE_STUNNED:
			return "기절"
		Constants.UNIT_STATE_LOOTING:
			return "약탈"
		Constants.UNIT_STATE_DOWN:
			return "불능"
		_:
			return "상태"

func status_line() -> String:
	if ledger_mark_cast_timer > 0.0:
		return "위험: 부채 표식 %.1f초 · 시전자 처치로 차단" % ledger_mark_cast_timer
	if purifying_hymn_cast_timer > 0.0:
		return "위험: 정화 성가 %.1f초 · 빗자루로 중단 가능" % purifying_hymn_cast_timer
	if seal_telegraph_timer > 0.0:
		return "위험: 봉인 사슬 예고 %.1f초 · 빗자루로 중단 가능" % seal_telegraph_timer
	if seal_move_lock_timer > 0.0 or seal_skill_lock_timer > 0.0:
		return "봉인: 이동 %.1f초 · 스킬 %.1f초" % [seal_move_lock_timer, seal_skill_lock_timer]
	if return_scent_timer > 0.0:
		return "복귀: 돌아가는 냄새 %.1f초 · 이동 +35%% · 피해 -8%%" % return_scent_timer
	if has_active_scent_mark():
		return "추적: %s 냄새 고정 %.1f초" % [scent_mark_target.display_name, scent_mark_timer]
	if bounty_mark_timer > 0.0:
		return "위험: 현상금 표적 %.1f초 · 추적자 피해 +15%%" % bounty_mark_timer
	if bounty_target_timer > 0.0 and bounty_target != null and is_instance_valid(bounty_target):
		return "추적: 현상금 표적 %s %.1f초" % [bounty_target.display_name, bounty_target_timer]
	if armor_break_timer > 0.0 and armor_break_amount > 0:
		return "약화: 방어력 -%d · %.1f초" % [armor_break_amount, armor_break_timer]
	if patch_plate_barrier > 0 and patch_plate_barrier_timer > 0.0:
		return "판금 보호막 %d · %.1f초" % [patch_plate_barrier, patch_plate_barrier_timer]
	if acid_zone_timer > 0.0:
		return "위험: 산성 구역 · 방어 -%d · 수리 -40%%" % acid_def_penalty
	if relic_aura_timer > 0.0:
		return "성물 오라: 마법 피해 -15% · 상태·사기 피해 -25%"
	if scrap_stacks > 0:
		return "고철 등딱지 %d/3" % scrap_stacks
	var target_suffix = ""
	if target_text != "":
		target_suffix = " -> %s" % target_text
	return "%s: %s%s" % [state_label(), intent_text, target_suffix]

func threat_warning_text() -> String:
	if down or faction != Constants.FACTION_ENEMY:
		return ""
	if unit_id == "selen_trainee_paladin" and role == "commander":
		return "진군 지휘"
	if unit_id == "engineer" and role == "facility":
		return "시설 교란"
	if unit_id != "thief" or role != "treasure":
		return ""
	if goal_room == "entrance":
		return ""
	if tactical_state == Constants.UNIT_STATE_LOOTING:
		return "약탈 중"
	return "보물방 침투"

func effective_attack_interval() -> float:
	_validate_courier_buffs()
	return attack_interval * royal_rally_attack_interval_multiplier * soft_counter_attack_interval_multiplier * boss_attack_interval_multiplier * night_relay_attack_multiplier


func effective_move_speed(extra_multiplier: float = 1.0) -> float:
	_validate_courier_buffs()
	var anchor_factor:=0.0 if _crown_anchor_bonus()>0 else 1.0
	var strongest_slow:=minf(minf(slow_factor,_crown_ember_slow_factor()),float(get_meta("facility_move_factor",1.0)))
	return move_speed * intrinsic_move_multiplier * strongest_slow * royal_rally_move_multiplier * soft_counter_move_multiplier * heart_move_multiplier * duo_march_move_multiplier * duo_penalty_move_multiplier * boss_move_multiplier * v122_command_move_multiplier * extra_multiplier * night_relay_move_multiplier * crown_plating_move_multiplier * anchor_factor

func apply_night_relay_buff(source: String, seconds: float, movement: float, interval: float) -> void:
	night_relay_buffs[source] = {"remaining":maxf(0.0,seconds),"movement":movement,"interval":interval}
	_refresh_night_relay_multipliers()

func clear_night_relay_buffs() -> void:
	night_relay_buffs.clear()
	_refresh_night_relay_multipliers()

func _refresh_night_relay_multipliers() -> void:
	night_relay_move_multiplier = 1.0; night_relay_attack_multiplier = 1.0
	for buff in night_relay_buffs.values():
		night_relay_move_multiplier = maxf(night_relay_move_multiplier,float(buff.movement))
		night_relay_attack_multiplier = minf(night_relay_attack_multiplier,float(buff.interval))

func apply_soft_counter(mode: String, seconds: float, strength: float, source_id: String = "") -> float:
	if mode not in ["movement", "healing", "shield", "skill_recovery", "exposure", "attack_speed"]:
		return 0.0
	var clamped_strength := clampf(strength, 0.0, SOFT_COUNTER_MAX_STRENGTH)
	if clamped_strength <= 0.0 or seconds <= 0.0:
		return 0.0
	var current: Dictionary = soft_counter_effects.get(mode, {})
	soft_counter_effects[mode] = {
		"strength": maxf(float(current.get("strength", 0.0)), clamped_strength),
		"remaining": maxf(float(current.get("remaining", 0.0)), seconds),
		"source_id": source_id
	}
	_refresh_soft_counter_multipliers()
	return clamped_strength

func soft_counter_max_strength() -> float:
	var result := 0.0
	for effect_value in soft_counter_effects.values():
		if effect_value is Dictionary:
			result = maxf(result, float(effect_value.get("strength", 0.0)))
	return result

func _update_soft_counter_effects(delta: float) -> void:
	if soft_counter_effects.is_empty():
		return
	for mode_value in soft_counter_effects.keys():
		var mode := str(mode_value)
		var effect: Dictionary = soft_counter_effects.get(mode, {})
		effect["remaining"] = maxf(0.0, float(effect.get("remaining", 0.0)) - delta)
		if float(effect.get("remaining", 0.0)) <= 0.0:
			soft_counter_effects.erase(mode)
		else:
			soft_counter_effects[mode] = effect
	_refresh_soft_counter_multipliers()

func _refresh_soft_counter_multipliers() -> void:
	soft_counter_move_multiplier = 1.0
	soft_counter_healing_multiplier = 1.0
	soft_counter_shield_multiplier = 1.0
	soft_counter_skill_recovery_multiplier = 1.0
	soft_counter_damage_taken_multiplier = 1.0
	soft_counter_attack_interval_multiplier = 1.0
	for mode_value in soft_counter_effects.keys():
		var mode := str(mode_value)
		var strength := clampf(float(soft_counter_effects.get(mode, {}).get("strength", 0.0)), 0.0, SOFT_COUNTER_MAX_STRENGTH)
		match mode:
			"movement":
				soft_counter_move_multiplier = minf(soft_counter_move_multiplier, 1.0 - strength)
			"healing":
				soft_counter_healing_multiplier = minf(soft_counter_healing_multiplier, 1.0 - strength)
			"shield":
				soft_counter_shield_multiplier = minf(soft_counter_shield_multiplier, 1.0 - strength)
			"skill_recovery":
				soft_counter_skill_recovery_multiplier = minf(soft_counter_skill_recovery_multiplier, 1.0 - strength)
			"exposure":
				soft_counter_damage_taken_multiplier = maxf(soft_counter_damage_taken_multiplier, 1.0 + strength)
			"attack_speed":
				soft_counter_attack_interval_multiplier = maxf(soft_counter_attack_interval_multiplier, 1.0 + strength)

func _next_destination() -> Vector2:
	if not path_points.is_empty():
		return path_points[0]
	return Vector2.ZERO

func _draw() -> void:
	map_status_label_layouts.clear()
	if is_instance_valid(ground_visual): ground_visual.queue_redraw()
	if ledger_mark_cast_timer > 0.0 and not down:
		var ledger_ratio := clampf(ledger_mark_cast_timer, 0.0, 1.0)
		draw_arc(Vector2.ZERO, 40.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - ledger_ratio), 48, Color("#e7a95f"), 4.0)
		draw_string(UI_FONT, Vector2(-54, -116), LanguageSettings.ui_text("부채 표식 %.1f") % ledger_mark_cast_timer, HORIZONTAL_ALIGNMENT_CENTER, 108, 12, Color("#ffe1b0"))
	if purifying_hymn_cast_timer > 0.0 and not down:
		var hymn_ratio := clampf(purifying_hymn_cast_timer / 1.2, 0.0, 1.0)
		draw_arc(Vector2.ZERO, 38.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - hymn_ratio), 48, Color("#fff2a8"), 4.0)
		draw_string(UI_FONT, Vector2(-48, -116), LanguageSettings.ui_text("정화 성가 %.1f") % purifying_hymn_cast_timer, HORIZONTAL_ALIGNMENT_CENTER, 96, 12, Color("#fff5c8"))
	if unit_id == "reliquary_guard" and not down:
		draw_arc(Vector2.ZERO, 155.0, 0.0, TAU, 72, Color(0.95, 0.84, 0.43, 0.72), 2.5)
		draw_arc(Vector2.ZERO, 151.0, 0.0, TAU, 72, Color(0.72, 0.84, 1.0, 0.28), 1.0)
		draw_string(UI_FONT, Vector2(-58, -126), LanguageSettings.ui_text("성물 오라 155"), HORIZONTAL_ALIGNMENT_CENTER, 116, 12, Color("#fff0a8"))
	elif relic_aura_timer > 0.0 and not down:
		draw_arc(Vector2.ZERO, 29.0, 0.0, TAU, 40, Color("#efd98a"), 2.0)
	if acid_zone_timer > 0.0 and not down:
		draw_arc(Vector2.ZERO, 32.0, 0.0, TAU, 48, Color("#a8d64f"), 3.0)
		draw_string(UI_FONT, Vector2(-56, -112), LanguageSettings.ui_text("산성 · DEF -%d") % acid_def_penalty, HORIZONTAL_ALIGNMENT_CENTER, 112, 12, Color("#dff5a0"))
	if armor_break_timer > 0.0 and armor_break_amount > 0 and not down:
		draw_arc(Vector2.ZERO, 30.0, PI * 0.12, PI * 0.88, 28, Color("#ff9b55"), 3.0)
		draw_string(UI_FONT, Vector2(-44, -76), LanguageSettings.ui_text("방어 -%d") % armor_break_amount, HORIZONTAL_ALIGNMENT_CENTER, 88, 12, Color("#ffd8ae"))
	if patch_plate_barrier > 0 and patch_plate_barrier_timer > 0.0 and not down:
		draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 48, Color("#d8b36d"), 3.0)
	if scrap_stacks > 0 and not down:
		draw_string(UI_FONT, Vector2(-38, -94), LanguageSettings.ui_text("고철 %d/3") % scrap_stacks, HORIZONTAL_ALIGNMENT_CENTER, 76, 12, Color("#e7c788"))
	if bounty_mark_timer > 0.0 and not down:
		var bounty_color := Color("#ff5f45")
		var bounty_pulse := (sin(visual_phase * 10.0) + 1.0) * 0.5
		var diamond := PackedVector2Array([Vector2(0, -112 - bounty_pulse * 3.0), Vector2(9, -103 - bounty_pulse * 3.0), Vector2(0, -94 - bounty_pulse * 3.0), Vector2(-9, -103 - bounty_pulse * 3.0)])
		draw_colored_polygon(diamond, Color(bounty_color.r, bounty_color.g, bounty_color.b, 0.82))
		draw_polyline(PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]]), Color("#fff0d8"), 1.5)
		var bounty_rect := Rect2(Vector2(-42, -142), Vector2(84, 22))
		_draw_map_status_label(Vector2(bounty_rect.get_center().x,bounty_rect.end.y+8),"현상금",bounty_color)
	if has_active_scent_mark() and not down:
		var scent_color := Color("#72b9ff")
		var scent_pulse := (sin(visual_phase * 8.0) + 1.0) * 0.5
		draw_arc(Vector2.ZERO, 27.0 + scent_pulse * 2.0, 0.0, TAU, 48, scent_color, 2.5)
		draw_line(Vector2(0, -28), to_local(scent_mark_target.global_position) + Vector2(0, -28), Color(0.45, 0.73, 1.0, 0.48), 1.5, true)
	if return_scent_timer > 0.0 and not down:
		draw_arc(Vector2.ZERO, 31.0, -PI * 0.75, PI * 0.75, 40, Color("#8ee6c4"), 3.0)
	if seal_telegraph_timer > 0.0 and not down:
		var seal_skill: Dictionary = DataRegistry.skill("seal_chain")
		var telegraph_total := maxf(0.01, float(seal_skill.get("telegraph_seconds", 0.9)))
		var seal_ratio := clampf(seal_telegraph_timer / telegraph_total, 0.0, 1.0)
		var seal_pulse := (sin(visual_phase * 12.0) + 1.0) * 0.5
		var seal_color := Color("#ff496f")
		draw_circle(Vector2.ZERO, 38.0, Color(seal_color.r, seal_color.g, seal_color.b, 0.08 + seal_pulse * 0.04))
		draw_arc(Vector2.ZERO, 34.0 + seal_pulse * 3.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - seal_ratio), 64, seal_color, 4.0)
		if seal_telegraph_source != null and is_instance_valid(seal_telegraph_source):
			draw_line(Vector2(0, -30), to_local(seal_telegraph_source.global_position) + Vector2(0, -30), Color(1.0, 0.29, 0.44, 0.78), 2.0, true)
		var seal_rect := Rect2(Vector2(-74, -120), Vector2(148, 24))
		_draw_map_status_label(Vector2(seal_rect.get_center().x,seal_rect.end.y+8),"봉인 사슬 %.1f초" % seal_telegraph_timer,seal_color)
	if seal_move_lock_timer > 0.0 and not down:
		draw_arc(Vector2.ZERO, 29.0, 0.0, TAU, 48, Color("#bd72e8"), 3.0)
	if skill_preview_active and selected and not down:
		var preview_color := Color("#ffd36a")
		if skill_preview_range > 0.0:
			draw_circle(Vector2.ZERO, skill_preview_range, Color(preview_color.r, preview_color.g, preview_color.b, 0.035))
			draw_arc(Vector2.ZERO, skill_preview_range, 0.0, TAU, 96, Color(preview_color.r, preview_color.g, preview_color.b, 0.72), 2.0)
		for preview_target in skill_preview_targets:
			if preview_target == null or not is_instance_valid(preview_target) or not preview_target.is_alive():
				continue
			var target_point := to_local(preview_target.global_position)
			var is_self_target: bool = preview_target == self
			var target_color: Color = preview_color if is_self_target else Color("#ff735d")
			draw_circle(target_point, 25.0, Color(target_color.r, target_color.g, target_color.b, 0.10))
			draw_arc(target_point, 29.0, 0.0, TAU, 48, target_color, 3.0)
			if not is_self_target:
				draw_line(Vector2.ZERO, target_point, Color(1.0, 0.76, 0.32, 0.52), 1.5, true)
		if skill_preview_label != "":
			var preview_rect := Rect2(Vector2(-100, -132), Vector2(200, 24))
			_draw_map_status_label(Vector2(preview_rect.get_center().x,preview_rect.end.y+8),skill_preview_label,Color("#d5a64b"))
	if has_growth_preparation() and not down:
		var preparation_pulse = (sin(visual_phase * 4.0) + 1.0) * 0.5
		var intro_ratio = clamp(growth_preparation_intro_timer / GROWTH_PREPARATION_INTRO_DURATION, 0.0, 1.0)
		var ring_alpha = 0.34 + preparation_pulse * 0.18 + intro_ratio * 0.28
		var ring_radius = 34.0 + preparation_pulse * 2.0 + intro_ratio * 4.0
		draw_circle(Vector2.ZERO, ring_radius, Color(1.0, 0.76, 0.24, 0.035 + intro_ratio * 0.045))
		draw_arc(Vector2.ZERO, ring_radius, 0.0, TAU, 64, Color(1.0, 0.76, 0.24, ring_alpha), 2.5)
		draw_arc(Vector2.ZERO, ring_radius - 4.0, -PI * 0.35, PI * 0.35, 20, Color(1.0, 0.92, 0.58, 0.42 + intro_ratio * 0.30), 1.5)
	if target_focus_timer > 0.0 and target != null and is_instance_valid(target) and target.is_alive():
		var focus_ratio = clamp(target_focus_timer / ACTION_FOCUS_DURATION, 0.0, 1.0)
		var source_point = Vector2(0, -34)
		var target_point = to_local(target.global_position) + Vector2(0, -34)
		var focus_color = Color(1.0, 0.73, 0.24, 0.48 * focus_ratio) if faction == "monster" else Color(1.0, 0.22, 0.20, 0.42 * focus_ratio)
		draw_line(source_point, target_point, focus_color, 2.0, true)
		draw_circle(target_point, 7.0 + (1.0 - focus_ratio) * 5.0, Color(focus_color.r, focus_color.g, focus_color.b, 0.16 * focus_ratio))
		draw_arc(target_point, 12.0 + (1.0 - focus_ratio) * 5.0, 0.0, TAU, 48, Color(focus_color.r, focus_color.g, focus_color.b, 0.72 * focus_ratio), 2.0)
	if shield_timer > 0.0:
		draw_arc(Vector2.ZERO, 31.0, 0.0, TAU, 64, Color(0.25, 0.7, 1.0, 0.7), 2.5)
	if hit_focus_timer > 0.0:
		var hit_ratio = clamp(hit_focus_timer / HIT_FOCUS_DURATION, 0.0, 1.0)
		draw_arc(Vector2.ZERO, 27.0 + (1.0 - hit_ratio) * 7.0, 0.0, TAU, 64, Color(1.0, 0.28, 0.22, 0.76 * hit_ratio), 3.0)

	if _should_show_hp_bar():
		_draw_hp_bar()
	_draw_threat_warning()

func _draw_contact_shadow(target: CanvasItem = self) -> void:
	if down:
		target.draw_set_transform(Vector2(4.0, 7.0), 0.0, Vector2(1.12, 0.34))
		target.draw_circle(Vector2.ZERO, 28.0, Color("#08070aaa"))
		target.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var profile_motion_entry: Dictionary = combat_visual_profile.get("motion_entry", {})
	var flying := _is_flying_unit()
	var default_shadow_scale := Vector2(0.72, 0.20) if flying else Vector2(1.0, 0.31)
	var shadow_scale_value = profile_motion_entry.get("shadow_scale", default_shadow_scale)
	var shadow_scale := Vector2(shadow_scale_value[0], shadow_scale_value[1]) if shadow_scale_value is Array and shadow_scale_value.size() == 2 else default_shadow_scale
	var default_shadow_offset := Vector2(2.0, 6.0)
	var shadow_offset_value = profile_motion_entry.get("shadow_offset_px", default_shadow_offset)
	var shadow_offset := Vector2(shadow_offset_value[0], shadow_offset_value[1]) if shadow_offset_value is Array and shadow_offset_value.size() == 2 else default_shadow_offset
	var shadow_alpha := 0.48 if flying else 0.72
	target.draw_set_transform(shadow_offset, 0.0, shadow_scale)
	target.draw_circle(Vector2.ZERO, 29.0, Color(CONTACT_SHADOW_COLOR.r, CONTACT_SHADOW_COLOR.g, CONTACT_SHADOW_COLOR.b, shadow_alpha))
	target.draw_arc(Vector2.ZERO, 27.0, 0.0, TAU, 48, CONTACT_BOUNCE_COLOR, 2.0)
	target.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_selection_ground_marker(target: CanvasItem = self) -> void:
	var pulse := (sin(visual_phase * 4.0) + 1.0) * 0.5
	target.draw_set_transform(Vector2(0.0, 5.0), 0.0, Vector2(1.0, 0.34))
	target.draw_circle(Vector2.ZERO, 32.0 + pulse, Color(SELECTION_GROUND_COLOR.r, SELECTION_GROUND_COLOR.g, SELECTION_GROUND_COLOR.b, 0.08))
	target.draw_arc(Vector2.ZERO, 31.0 + pulse, 0.0, TAU, 64, Color(SELECTION_GROUND_COLOR.r, SELECTION_GROUND_COLOR.g, SELECTION_GROUND_COLOR.b, 0.92), 2.5)
	target.draw_arc(Vector2.ZERO, 27.0, PI * 0.12, PI * 0.88, 24, Color("#eee1ffb8"), 1.5)
	target.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _should_show_hp_bar() -> bool:
	if down:
		return false
	if selected or hit_focus_timer > 0.0 or threat_warning_text() != "":
		return true
	return hp < max_hp

func _should_show_unit_name() -> bool:
	# HP and hit feedback already describe ordinary exchanges; names identify priorities.
	if selected or threat_warning_text() != "": return true
	if faction == Constants.FACTION_MONSTER:
		return down or hp * 4 <= max_hp
	return false

func _draw_hp_bar() -> void:
	var bar_width := 48.0
	var ratio := clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	var hp_rect := Rect2(combat_anchor_local("head") + COMBAT_HP_ANCHOR_OFFSET, Vector2(bar_width, 6.0))
	draw_rect(hp_rect.grow(1.0), Color("#08070bd9"), true)
	var hp_color := Color("#5ea66b") if faction == Constants.FACTION_MONSTER else Color("#c85b5e")
	if ratio <= 0.25:
		hp_color = Color("#f05e67")
	elif ratio <= 0.50:
		hp_color = Color("#d99b4e")
	draw_rect(Rect2(hp_rect.position, Vector2(bar_width * ratio, hp_rect.size.y)), hp_color)

func map_hp_bar_screen_rect() -> Rect2:
	if not _should_show_hp_bar():
		return Rect2()
	return get_global_transform_with_canvas() * Rect2(combat_anchor_local("head") + COMBAT_HP_ANCHOR_OFFSET, Vector2(48, 6)).grow(3)

func _draw_map_status_label(anchor: Vector2, text: String, color: Color) -> void:
	var info:=MapStatusLabel.layout(self,anchor,text,UI_FONT,16)
	var blockers: Array[Rect2]=[]
	var game_root:=_game_root()
	if game_root != null and game_root.get("combat_map_label_blockers") is Array:
		blockers.assign(game_root.get("combat_map_label_blockers"))
	if game_root != null:
		for unit in game_root.monster_units + game_root.enemy_units:
			if is_instance_valid(unit):
				var bar: Rect2 = unit.map_hp_bar_screen_rect()
				if bar.has_area() and info.rect.grow(64).intersects(bar):
					blockers.append(bar)
	if name_label != null and name_label.is_visible_in_tree():
		blockers.append(name_label.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,name_label.size))
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(sprite.animation):
		var frame: Texture2D=sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
		if frame != null:
			var body:=UIUXActorArtScript.visible_bounds(frame)
			body.position-=frame.get_size()*0.5
			if sprite.flip_h: body.position.x=-body.end.x
			blockers.append(sprite.get_global_transform_with_canvas()*body)
	for earlier in map_status_label_layouts: blockers.append(earlier.rect)
	info.rect=MapStatusLabel.place(info.rect,get_viewport_rect().grow(-8),blockers)
	map_status_label_layouts.append(info)
	MapStatusLabel.draw(self,info,color,UI_FONT)

func _draw_threat_warning() -> void:
	var warning_text := threat_warning_text()
	if warning_text == "":
		return
	var looting := tactical_state == Constants.UNIT_STATE_LOOTING
	var warning_color := Color("#ff625f") if looting else Color("#ffb347")
	var pulse := (sin(visual_phase * 5.0) + 1.0) * 0.5
	draw_arc(Vector2.ZERO, 29.0 + pulse * 3.0, 0.0, TAU, 48, Color(warning_color.r, warning_color.g, warning_color.b, 0.72 + pulse * 0.20), 2.5)
	var warning_rect := Rect2(Vector2(-46, -116), Vector2(92, 22))
	_draw_map_status_label(Vector2(warning_rect.get_center().x,warning_rect.end.y+8),warning_text,warning_color)

func _ensure_visuals() -> void:
	if not is_instance_valid(ground_visual):
		ground_visual = preload("res://scripts/units/UnitGroundVisual.gd").new()
		ground_visual.name = "GroundVisual"
		ground_visual.unit = self
		ground_visual.show_behind_parent = true
		add_child(ground_visual)
	if visual_body == null:
		visual_body = Node2D.new()
		visual_body.name = "VisualBody"
		visual_body.position = Vector2.ZERO
		add_child(visual_body)
	if sprite == null:
		sprite = AnimatedSprite2D.new()
		sprite.position = Vector2.ZERO
		sprite.scale = Vector2(GROUNDED_VISUAL_SCALE, GROUNDED_VISUAL_SCALE)
		visual_body.add_child(sprite)
	elif sprite.get_parent() != visual_body:
		var previous_position := sprite.position
		sprite.get_parent().remove_child(sprite)
		visual_body.add_child(sprite)
		sprite.position = previous_position
	if name_label == null:
		name_label = Label.new()
		name_label.position = combat_anchor_local("head") + COMBAT_NAME_ANCHOR_OFFSET
		name_label.size = Vector2(200, 36)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.add_theme_font_override("font", UI_FONT)
		name_label.add_theme_font_size_override("font_size", preload("res://scripts/ui/UIStandard.gd").text_size(18))
		name_label.add_theme_color_override("font_outline_color", Color("#09070bd9"))
		name_label.add_theme_constant_override("outline_size", 3)
		add_child(name_label)

func _configure_growth_marker(level: int) -> void:
	if faction != Constants.FACTION_MONSTER: return
	var view = preload("res://scripts/systems/monsters/GrowthPresentation.gd")
	growth_band=view.band(level)
	if not is_instance_valid(growth_aura):
		growth_aura=preload("res://scripts/units/GrowthBandAura.gd").new()
		growth_aura.name="GrowthBandAura"; growth_aura.z_index=-1
		add_child(growth_aura)
	growth_aura.configure(level)
	if not is_instance_valid(growth_name_frame):
		growth_name_frame=Panel.new(); growth_name_frame.name="GrowthBandNameFrame"
		growth_name_frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
		name_label.add_child(growth_name_frame)
		growth_name_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.bg_color=Color(0,0,0,0); style.border_color=view.band_color(growth_band)
	style.set_border_width_all(growth_band+1); style.set_corner_radius_all(3)
	growth_name_frame.add_theme_stylebox_override("panel",style)

func _update_label_color() -> void:
	if name_label == null:
		return
	if faction == "monster":
		name_label.add_theme_color_override("font_color", Color("#c5dfc5"))
	else:
		name_label.add_theme_color_override("font_color", Color("#edc1bd"))

func _sync_combat_label_visibility() -> void:
	if is_instance_valid(growth_aura): growth_aura.visible=is_alive()
	if name_label == null:
		return
	name_label.visible = _should_show_unit_name()

static func _load_png(path: String) -> Texture2D:
	var texture = ResourceLoader.load(path)
	if texture is Texture2D:
		return texture
	push_warning("Could not load texture: %s" % path)
	return null

static func _make_sheet_chroma_material() -> ShaderMaterial:
	if _sheet_chroma_shader == null:
		_sheet_chroma_shader = Shader.new()
		_sheet_chroma_shader.code = """
shader_type canvas_item;

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	float magenta = min(color.r, color.b) - color.g;
	float red_blue_balance = 1.0 - smoothstep(0.10, 0.32, abs(color.r - color.b));
	float key = smoothstep(0.10, 0.34, magenta) * red_blue_balance;
	color.a *= 1.0 - key;
	COLOR = color;
}
"""
	var material := ShaderMaterial.new()
	material.shader = _sheet_chroma_shader
	return material


static func _sheet_requires_chroma_key(path: String) -> bool:
	if not path.ends_with("_sheet.png"):
		return false
	if _sheet_chroma_requirement_cache.has(path):
		return bool(_sheet_chroma_requirement_cache[path])
	var texture := _load_png(path)
	# A transparent runtime sheet has already had its background removed. The
	# chroma shader would erase legitimate purple art a second time. Only a
	# completely opaque legacy sheet still needs runtime chroma removal.
	var requires_key := true
	if texture != null:
		var image := texture.get_image()
		if image != null and not image.is_empty():
			requires_key = image.detect_alpha() == Image.ALPHA_NONE
	_sheet_chroma_requirement_cache[path] = requires_key
	return requires_key

static func warm_animation_frames(path: String, profile_enabled: bool = true) -> SpriteFrames:
	if path == "":
		return null
	var cache_key := path if profile_enabled else path+":legacy"
	if _animation_frames_cache.has(cache_key):
		return _animation_frames_cache[cache_key]
	var fallback_texture := _load_png(path)
	if fallback_texture == null:
		return null
	var direction := VisualProfiles.direction_for_path(path) if profile_enabled else {}
	var frames: SpriteFrames
	if not direction.is_empty():
		frames = VisualProfiles.build_frames(fallback_texture,direction)
	else:
		frames = _build_sheet_animation_frames(fallback_texture,profile_enabled) if path.ends_with("_sheet.png") or path.ends_with("_sheet_ne.png") else _build_animation_frames(path, fallback_texture,profile_enabled)
	_animation_frames_cache[cache_key] = frames
	return frames


static func _build_sheet_animation_frames(sheet: Texture2D, profile_enabled: bool = true) -> SpriteFrames:
	var direction := VisualProfiles.direction_for_path(sheet.resource_path) if profile_enabled else {}
	if not direction.is_empty(): return VisualProfiles.build_frames(sheet,direction)
	var frames := SpriteFrames.new()
	var cell_size := Vector2(sheet.get_width() / 4.0, sheet.get_height() / 4.0)
	var cell_map := {
		"idle_down": [Vector2i(0, 0), Vector2i(1, 0)],
		"down": [Vector2i(2, 0), Vector2i(3, 0)],
		"move_down": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)],
		"attack_down": [Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)],
		"skill_down": [Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3)]
	}
	for animation_name in cell_map.keys():
		frames.add_animation(animation_name)
		frames.set_animation_loop(animation_name, animation_name in ["idle_down", "move_down"])
		frames.set_animation_speed(animation_name, 5.0 if animation_name == "idle_down" else 7.0 if animation_name == "down" else 8.0 if animation_name == "skill_down" else 10.0)
		for cell_value in cell_map[animation_name]:
			var cell: Vector2i = cell_value
			var frame := UIUXActorArtScript.frame(sheet,cell.y*4+cell.x)
			frames.add_frame(animation_name, frame)
	return frames


static func _build_animation_frames(path: String, fallback_texture: Texture2D, profile_enabled: bool = true) -> SpriteFrames:
	var direction := VisualProfiles.direction_for_path(path) if profile_enabled else {}
	if not direction.is_empty(): return VisualProfiles.build_frames(fallback_texture,direction)
	var frames = SpriteFrames.new()
	var base_path = path.replace("_idle_down_00.png", "")
	for animation_name in ["idle_down", "move_down", "attack_down", "skill_down", "down"]:
		frames.add_animation(animation_name)
		frames.set_animation_loop(animation_name, animation_name in ["idle_down", "move_down"])
		var animation_speed = 5.0
		match animation_name:
			"move_down":
				animation_speed = 10.0
			"attack_down":
				animation_speed = 10.0
			"skill_down":
				animation_speed = 8.0
			"down":
				animation_speed = 7.0
		frames.set_animation_speed(animation_name, animation_speed)
		var added = false
		for index in range(8):
			var frame_path = "%s_%s_%02d.png" % [base_path, animation_name, index]
			if ResourceLoader.exists(frame_path):
				var frame_texture = _load_png(frame_path)
				if frame_texture != null:
					frames.add_frame(animation_name, frame_texture)
					added = true
		if not added:
			frames.add_frame(animation_name, fallback_texture)
	return frames

func _update_animation() -> void:
	if down:
		_play_animation("down" if faction==Constants.FACTION_MONSTER else "death")
	elif hit_anim_timer>0.0 and sprite.sprite_frames.has_animation("hit"):
		_play_animation("hit")
	elif skill_anim_timer > 0.0 or presentation_skill_anim_timer > 0.0:
		_play_animation("skill_down")
	elif attack_anim_timer > 0.0:
		_play_animation("attack_down")
	else:
		var moving := velocity.length() > 1.0
		var directions: Dictionary = UIUXActorArtScript.entry(sprite_path).get("directional_move_frames", {})
		_play_animation("move_down" if moving or not directions.is_empty() else "idle_down")
		if moving:
			_update_movement_facing()
		if not directions.is_empty():
			sprite.pause()
			sprite.frame = int(directions.get(movement_facing, 0))
	_apply_visual_pose()

# Angular dead zones prevent tiny route corrections from flipping the entire body.
# Keep facing at rest; attacks still turn immediately toward their actual target.
func _update_movement_facing() -> void:
	var horizontal := absf(velocity.x)
	var vertical := absf(velocity.y)
	if horizontal > maxf(2.0, vertical * 0.24):
		sprite.flip_h = velocity.x < 0.0
	if movement_facing == "side" and horizontal > vertical * 1.6:
		return
	if horizontal > vertical * 2.4:
		movement_facing = "side"
	elif velocity.y < -horizontal * 0.35:
		movement_facing = "back"
	elif velocity.y > horizontal * 0.15:
		movement_facing = "front"


func _apply_visual_pose() -> void:
	var profile_motion_entry: Dictionary = combat_visual_profile.get("motion_entry", {})
	var profile_anchor: Array = profile_motion_entry.get("foot_anchor", [])
	if down:
		var down_anchor_value = profile_motion_entry.get("down_foot_anchor", profile_anchor)
		if down_anchor_value is Array and down_anchor_value.size() == 2:
			profile_anchor = down_anchor_value
	var profile_source_frame: Array = combat_visual_profile.get("source_frame_px", [])
	var base_scale := float(combat_visual_profile.get("render_scale", 0.0))
	if base_scale <= 0.0:
		base_scale = FLYING_VISUAL_SCALE if _is_flying_unit() else GROUNDED_VISUAL_SCALE
	var pose_scale = Vector2(base_scale, base_scale)
	var pose_rotation := 0.0
	var pose_offset := Vector2.ZERO
	if velocity.length() > 1.0:
		var move_wave = walk_phase
		var move_strength = 1.25 if unit_id == "slime" else 1.0
		if _is_flying_unit():
			pose_offset.y -= abs(sin(move_wave)) * 4.0 * move_strength
		pose_scale.x *= 1.0 + sin(move_wave) * 0.06 * move_strength
		pose_scale.y *= 1.0 - sin(move_wave) * 0.075 * move_strength
		pose_rotation = sin(move_wave) * 0.04
	elif _is_flying_unit():
		pose_offset.y += sin(visual_phase * 4.0) * 3.0
	if presentation_skill_anim_timer > 0.0 and presentation_skill_immediate_contact:
		var contact_progress := 1.0 - presentation_skill_anim_timer / SKILL_ANIM_DURATION
		var contact_strength := 1.0 - smoothstep(0.0, 0.65, contact_progress)
		pose_offset += action_direction * ATTACK_LUNGE_DISTANCE * contact_strength
		pose_scale.x *= 1.0 + contact_strength * 0.10
		pose_scale.y *= 1.0 - contact_strength * 0.05
		pose_rotation += action_direction.x * contact_strength * 0.06
	elif attack_anim_timer > 0.0:
		var attack_progress = clamp(1.0 - attack_anim_timer / ATTACK_ANIM_DURATION, 0.0, 1.0)
		var attack_offset := 0.0
		var attack_strength := 0.0
		if attack_progress < 0.24:
			var anticipation = smoothstep(0.0, 0.24, attack_progress)
			attack_offset = -3.5 * anticipation
			pose_scale.x *= 1.0 - anticipation * 0.06
			pose_scale.y *= 1.0 + anticipation * 0.09
			pose_rotation -= action_direction.x * anticipation * 0.05
		elif attack_progress < 0.52:
			attack_strength = smoothstep(0.24, 0.52, attack_progress)
			attack_offset = lerp(-3.5, ATTACK_LUNGE_DISTANCE, attack_strength)
			pose_scale.x *= 1.0 + attack_strength * 0.15
			pose_scale.y *= 1.0 - attack_strength * 0.09
			pose_rotation += action_direction.x * attack_strength * 0.10
		else:
			attack_strength = 1.0 - smoothstep(0.52, 1.0, attack_progress)
			attack_offset = ATTACK_LUNGE_DISTANCE * attack_strength
			pose_scale.x *= 1.0 + attack_strength * 0.08
			pose_scale.y *= 1.0 - attack_strength * 0.05
			pose_rotation += action_direction.x * attack_strength * 0.05
		pose_offset += action_direction * attack_offset
		if abs(action_direction.x) > 0.05:
			sprite.flip_h = action_direction.x < 0.0
	elif skill_anim_timer > 0.0:
		var skill_progress = 1.0 - skill_anim_timer / SKILL_ANIM_DURATION
		var skill_pulse = sin(clamp(skill_progress, 0.0, 1.0) * PI)
		pose_offset.y -= skill_pulse * 4.0
		pose_scale *= 1.0 + skill_pulse * 0.08
	if hit_anim_timer > 0.0:
		var hit_strength = hit_anim_timer / HIT_REACTION_DURATION
		pose_offset += hit_direction * HIT_RECOIL_DISTANCE * hit_strength
		pose_scale.x *= 1.0 + hit_strength * 0.08
		pose_scale.y *= 1.0 - hit_strength * 0.08
		sprite.modulate = Color(1.45, 1.15, 1.15, 1.0)
	else:
		sprite.modulate = Color.WHITE
	var bob_limit := float(profile_motion_entry.get("bob_limit_px", 2.0))
	if not _is_flying_unit():
		pose_offset.y = clampf(pose_offset.y, -bob_limit, bob_limit)
	var pose_position := Vector2.ZERO
	if profile_anchor.size() == 2 and profile_source_frame.size() == 2:
		pose_position = Vector2(
			-(float(profile_anchor[0]) - 0.5) * float(profile_source_frame[0]) * pose_scale.x,
			-(float(profile_anchor[1]) - 0.5) * float(profile_source_frame[1]) * pose_scale.y
		) + pose_offset
	else:
		pose_position = Vector2(0.0, FLYING_SPRITE_Y if _is_flying_unit() else GROUNDED_SPRITE_Y) + pose_offset
	visual_body.position = pose_position
	sprite.position = Vector2.ZERO
	sprite.scale = pose_scale
	sprite.rotation = pose_rotation
	_refresh_combat_ui_anchors()

func combat_anchor_local(anchor_name: String) -> Vector2:
	var body_position: Vector2 = visual_body.position if visual_body != null else Vector2(0.0, FLYING_SPRITE_Y if _is_flying_unit() else GROUNDED_SPRITE_Y)
	var half_height := _visual_frame_half_height()
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation("idle_down") and sprite.sprite_frames.get_frame_count("idle_down") > 0 and not UIUXActorArtScript.entry(sprite_path).is_empty():
		var frame: Texture2D = sprite.sprite_frames.get_frame_texture("idle_down",0)
		var bounds := UIUXActorArtScript.visible_bounds(frame)
		var center_offset := (bounds.get_center()-frame.get_size()*0.5)*sprite.scale
		if sprite.flip_h: center_offset.x *= -1
		body_position += center_offset
		half_height = bounds.size.y*sprite.scale.y*0.5
	match anchor_name:
		"foot":
			return Vector2.ZERO
		"body":
			return body_position
		"head":
			return body_position + Vector2(0.0, -half_height - COMBAT_ANCHOR_HEAD_GAP)
	return body_position

func combat_anchor_global(anchor_name: String) -> Vector2:
	return to_global(combat_anchor_local(anchor_name))

func debug_ui_anchor_contract() -> Dictionary:
	return {
		"foot": combat_anchor_local("foot"),
		"body": combat_anchor_local("body"),
		"head": combat_anchor_local("head"),
		"name_anchor": "head",
		"hp_anchor": "head",
		"damage_anchor": "head"
	}

func _visual_frame_half_height() -> float:
	var source_frame: Array = combat_visual_profile.get("source_frame_px", [])
	var render_scale := float(combat_visual_profile.get("render_scale", 0.0))
	if source_frame.size() == 2 and render_scale > 0.0:
		return maxf(28.0, float(source_frame[1]) * render_scale * 0.5)
	return 37.0

func _refresh_combat_ui_anchors() -> void:
	if name_label == null:
		return
	var offset: Array = unit_visual_profile.get("base_name_offset",[COMBAT_NAME_ANCHOR_OFFSET.x,COMBAT_NAME_ANCHOR_OFFSET.y])
	name_label.position = combat_anchor_local("head") + Vector2(offset[0],offset[1])

func _is_flying_unit() -> bool:
	if not combat_visual_profile.is_empty():
		return str(combat_visual_profile.get("motion_mode", "grounded")) == "flying"
	return unit_id == "imp"

func _clamp_to_dungeon_floor() -> void:
	global_position = _clamp_to_dungeon_point(global_position)

func _clamp_to_dungeon_point(point: Vector2) -> Vector2:
	var game_root = _game_root()
	if game_root != null and game_root.has_method("_clamp_unit_to_combat_walkable"):
		return game_root._clamp_unit_to_combat_walkable(point, self)
	if game_root != null and game_root.has_method("_clamp_to_combat_walkable"):
		return game_root._clamp_to_combat_walkable(point)
	return point

func _game_root() -> Node:
	var node = get_parent()
	while node != null:
		if node.has_method("_clamp_to_combat_walkable"):
			return node
		node = node.get_parent()
	return null

func _play_animation(animation_name: String, restart: bool = false) -> void:
	animation_name = visual_animation(animation_name)
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(animation_name):
		return
	if sprite.animation != animation_name or restart:
		sprite.play(animation_name)
		if restart:
			sprite.frame = 0
			sprite.frame_progress = 0.0

func visual_animation(requested: String) -> String:
	if sprite.sprite_frames==null: return requested
	if sprite.sprite_frames.has_animation(requested): return requested
	var suffix := "_ne" if requested.ends_with("_ne") else ""
	var slot := requested.trim_suffix("_ne")
	var fallback := {"hit":["idle_down"],"death":["down"],"vanish":["death","down"],"down":["death"]}
	for candidate in fallback.get(slot,[]):
		if sprite.sprite_frames.has_animation(str(candidate)+suffix): return str(candidate)+suffix
	return requested

