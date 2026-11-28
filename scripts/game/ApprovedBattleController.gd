extends "res://scripts/game/CombatSceneController.gd"
## Branch-only spatial adapter. Attacks, AI decisions, skills and settlement reuse
## CombatSceneController; road topology replaces the former room navigation.
const BattleMap = preload("res://scripts/map_builder/ApprovedBattleMap.gd")
const BattleUnit = preload("res://scripts/units/ApprovedBattleUnit.gd")
const Members = preload("res://scripts/map_builder/ApprovedMonsterPlacement.gd")
const MapLayout = preload("res://scripts/map_builder/ApprovedMapLayout.gd")
const Presentation = preload("res://scripts/map_builder/ApprovedActorPresentation.gd")
const Occlusion = preload("res://scripts/map_builder/ApprovedBattleOcclusion.gd")
const FacilityGrowth = preload("res://scripts/systems/FacilityGrowth.gd")
var occlusion: RefCounted
var map := BattleMap.new()
var view: Control
var actors: Node2D
var visuals: Node2D
var color_harmony: Node
var assignments := {}
var members := {}
var homes := {}
const COMMAND_SECONDS := 6.0
const OBJECTIVE_ROLES := ["thief","engineer"]
const BODY_BLOCK_RADIUS := 32.0
const INTERCEPT_RADIUS := 48.0
const BATTLE_START_ZOOM := .86
var command := ""
var command_point := Vector2.ZERO
var command_target: Node
var command_until := 0.0
var direct_unit: Node
var temporary_traps: Array[Dictionary] = []
var duration_modifiers: Array[Dictionary] = []
var trap_next_hits := {}
var trap_charges := {}
var telegraphs = preload("res://scripts/combat/EnemyTelegraphRuntime.gd").new()
var demon_powers = preload("res://scripts/combat/DemonPowerRuntime.gd").new()
var decoration_bonuses: Dictionary = {}
var trap_events: Array[Dictionary] = []
var skill_events: Array[Dictionary] = []
var goal_events: Array[Dictionary] = []
var contacts: Array[Dictionary] = []
var running := false
var last_result := {}
var ai_accumulator := 0.0
var ai_interval := .12
var effects_home: Node
var original_controller
var original_graph
var original_rooms: Dictionary
var spec_effects = preload("res://scripts/systems/SpecializationEffects.gd").new()
var monster_skills = preload("res://scripts/combat/V130RMonsterSkills.gd").new()
var promotions = preload("res://scripts/combat/V140PromotionCombat.gd").new()
const Ach = preload("res://scripts/achievements/AchievementGameplay.gd")
var achievement_state := {}
var duos = preload("res://scripts/combat/V130RDuoRuntime.gd").new()
## Shared presentation setting; independent of campaign save data.
var combat_feel_enabled := true
var _feel_contact_target: Node
const MAX_LOCAL_STOPS := 8
var number_slots: Array[Dictionary] = []
var numbers_merged := 0
var numbers_dropped := 0
var number_peak := 0
var contact_number_kind := "normal"
var camera_shake_left := 0.0
var camera_shake_offset := Vector2.ZERO
var camera_shake_amount := 0.0
var combat_effects: RefCounted
var skill_presentation: Node
var _effect_contact := {}
var daily_nest_ids: Array=[]

func facility_experience_multiplier(species: String) -> float:
	if not is_instance_valid(view): return 1.0
	return float(FacilityGrowth.catalog.daily.barracks_experience) if FacilityGrowth.stationed_kind(view.placement,assignments,members,species)=="barracks" else 1.0

func settle_facility_day() -> void:
	daily_nest_ids=[]
	if not is_instance_valid(view): return
	var reward:=FacilityGrowth.claim_daily(view.placement,assignments,members)
	if reward.is_empty(): return
	daily_nest_ids=reward.nest_ids
	root.rewards_pending.gold=int(root.rewards_pending.get("gold",0))+int(reward.gold)
	root._record_facility_effect_stat("decoy_income",int(reward.gold))
	view.Grade.stash(root,view.placement,assignments)

func facility_bond_bonus(species: String) -> int:
	return int(FacilityGrowth.catalog.daily.nest_bond) if species in daily_nest_ids else 0

func set_combat_feel_enabled(enabled: bool) -> void:
	combat_feel_enabled = enabled
	for unit in root.monster_units+root.enemy_units:
		if not enabled and crown_command.owned(unit): crown_command.cancel(unit)
		_configure_combat_feel(unit)

func _configure_combat_feel(unit: Node) -> void:
	unit.enable_combat_feel(combat_feel_enabled)

func _feel_pair(attacker: Node, target: Node) -> bool:
	return combat_feel_enabled and is_instance_valid(attacker) and is_instance_valid(target) and attacker.get("combat_feel")!=null and target.get("combat_feel")!=null

func activate_v130r_duo(id: String) -> bool:
	return duos.activate(id)

func build_combat_ui() -> void:
	# Inherited command/selection refreshes may request a HUD rebuild. This
	# controller's HUD is owned by view.battle_ui, never CombatWorkspaceUI.
	root.start_flow.restore_battle_view()

func _create_combat_tween() -> Tween:
	var tween := super._create_combat_tween()
	# A finished tween can remain valid until the next frame; dialogue resume
	# must not play it again in that interval.
	tween.finished.connect(_forget_finished_tween.bind(tween.get_instance_id()),CONNECT_ONE_SHOT)
	return tween

func _forget_finished_tween(tween_id: int) -> void:
	for index in range(active_combat_tweens.size()-1,-1,-1):
		if active_combat_tweens[index].get_instance_id()==tween_id:
			active_combat_tweens.remove_at(index)

func begin(map_view: Control) -> void:
	view = map_view; root = view.root
	original_controller = root.combat_scene; original_graph = root.graph; original_rooms = root.rooms
	setup(root,original_controller.hud)
	map.setup(view.placement); assignments = view.monster_ui.assignments.duplicate(true); members = view.monster_ui.members
	root.combat_scene = self; root.graph = map; root.rooms = map.rooms
	root.set_physics_process(false); root.set_process_input(false)
	root.world_overlay_layer.hide()
	if root.quarter_renderer!=null: root.quarter_renderer.set_world_layers_visible(false)
	root.current_screen = Constants.SCREEN_COMBAT
	root._update_combat_music(Constants.SCREEN_MANAGEMENT, Constants.SCREEN_COMBAT)
	reset_command()
	trap_next_hits.clear(); trap_charges.clear()
	root.combat_time = 0.0; root.combat_speed = UISettings.preferred_combat_speed if UISettings.remember_combat_speed else 1.0; root.combat_paused = false
	root.spawned_count = 0; root.thief_steal_timers.clear(); root.treasure_gold_stolen_this_battle = 0
	root.thieves_spawned_this_battle = 0; root.thieves_escaped_this_battle = 0
	root.thieves_reached_treasure_this_battle = 0; root.thieves_completed_theft_this_battle = 0
	root.rewards_pending = {"gold":0,"mana":0,"food":0,"infamy":0}
	GameState.day = int(view.placement.day); GameState.gold = int(view.placement.resources.gold)
	GameState.mana = int(view.placement.resources.mana); GameState.food = int(view.placement.resources.food)
	if view.food_enabled():
		GameState.food_state = GameState.Food.migrate(view.placement.get("food_state",{}),GameState.day)
		GameState.food_income = GameState.Food.income(GameState.day)
	GameState.defeat = false; GameState.victory = false
	root.battle_resource_start = _resource_balance_snapshot()
	root.monster_units.clear(); root.enemy_units.clear(); root.selected_unit = null
	actors = Node2D.new(); actors.name = "LiveBattleSimulation"; root.unit_root.add_child(actors)
	visuals = Node2D.new(); visuals.name = "LiveBattleActors"; view.world.add_child(visuals)
	occlusion = Occlusion.new(); occlusion.build(view,visuals)
	color_harmony = preload("res://scripts/combat/V131ColorHarmony.gd").new()
	visuals.add_child(color_harmony); color_harmony.setup(view)
	# VFX share the same world transform as live units and map pieces.
	effects_home = root.effect_root.get_parent(); root.effect_root.reparent(view.world,false)
	root.effect_root.position = Vector2.ZERO; root.effect_root.z_index = 3501
	root.effect_root.show()
	combat_effects = preload("res://scripts/combat/V131CombatEffects.gd").new()
	combat_effects.setup(root.effect_root)
	skill_presentation = preload("res://scripts/combat/V131SkillPresentation.gd").new()
	view.add_child(skill_presentation)
	skill_presentation.setup(self)
	prepare_battle_systems()
	spawn_monsters()
	root._capture_battle_deployment()
	root._prepare_update4_council_battle()
	for unit in root.monster_units: root._update3_refresh_monster_heart_position(unit)
	monster_skills.setup(self)
	promotions.setup(self)
	spec_effects.setup(self)
	duos.setup(self)
	telegraphs.setup(self)
	demon_powers.setup(self)
	decoration_bonuses = preload("res://scripts/map_builder/PlotDecorationRules.gd").combat_bonuses(view.placement.get("decorations", []))
	demon_powers.bonus_mana = int(decoration_bonuses.get("mana_bonus", 0))
	root.v130r_story.reset_battle()
	for unit in root.monster_units:
		if not root._retry_skip_presentation(): root.v130r_story.bark(root,unit,"deployed")
		if unit.get_meta("food_hungry",false): root.v130r_story.bark(root,unit,"hungry")
	# Small seeded timing variation belongs to the approved map's wave entries.
	for entry in root.wave_manager.schedule:
		var jitter := maxf(0,float(entry.get("spawn_jitter",0)))
		if jitter>0: entry.time = maxf(0,float(entry.time)+randf_range(-jitter,jitter))
	root.wave_manager.schedule.sort_custom(func(a,b): return float(a.time)<float(b.time))
	achievement_state = Ach.begin(self)
	running = true
	focus_opening_engagement()

func focus_opening_engagement() -> void:
	# A one-time opening view; subsequent user zoom/pan and overview stay manual.
	if root.monster_units.is_empty(): return
	var entrance: Vector2 = map.center("entrance")
	var defenders: Array = root.monster_units.duplicate()
	defenders.sort_custom(func(a,b): return a.position.distance_squared_to(entrance)<b.position.distance_squared_to(entrance))
	var focus := Vector2.ZERO
	var first_distance: float = defenders[0].position.distance_to(entrance)
	var count := 0
	for defender in defenders:
		if count>=3 or defender.position.distance_to(entrance)>first_distance+200.0: break
		focus += defender.position; count += 1
	focus /= count
	focus.y -= Presentation.battle_height(defenders[0].unit_id)*.5
	# Leave space for the roster on the left and battle commands below.
	var zoom := maxf(view.camera_scale,BATTLE_START_ZOOM*view.ui_unit)
	var workspace: Vector2 = Vector2(1120,530)*view.ui_unit
	view.set_camera(focus+(view.size/2-workspace)/zoom,zoom)

func make_unit(id: String, stats: Dictionary, faction: String, room_id: String) -> Node:
	var unit = BattleUnit.new(); unit.battle_map = map; unit.battle_runtime = self
	actors.add_child(unit); unit.setup(id,stats,faction,room_id)
	unit.attach_map_visuals(visuals)
	color_harmony.bind(unit)
	_configure_combat_feel(unit)
	root._connect_combat_unit(unit)
	return unit

func spawn_monsters() -> void:
	for id in assignments:
		var row: Dictionary = members[id]; var species := str(row.species_id)
		var is_road := Members.is_road_target(assignments[id])
		var home_pos := defense_home(assignments[id])
		var building := str(assignments[id].get("building",""))
		var room_id := map.room_at_world(home_pos) if building=="" else building
		if not root.monster_roster.has(species): root.monster_roster[species] = {"level":1,"exp":0}
		var stats: Dictionary = root._monster_combat_stats(species)
		var unit = make_unit(species,stats,Constants.FACTION_MONSTER,room_id)
		unit.set_meta("road_deployed",is_road)
		unit.set_meta("food_hungry",GameState.is_hungry(species))
		if root._growth_preparation_active(species):
			unit.activate_growth_preparation(root._growth_preparation_combat_name(species),root._result_growth_preparation_preview(species))
		unit.display_name = root._monster_companion_name(species)
		var suffix: String = LanguageSettings.text("map.hungry") if GameState.is_hungry(species) else ""
		unit.name_label.text = LanguageSettings.ui_text(unit.display_name)+suffix
		root._apply_companion_label(unit.name_label,species,unit.display_name+suffix)
		unit.set_meta("instance_id",id); unit.set_meta("base_attack_range",unit.attack_range)
		_configure_combat_feel(unit)
		unit.position = home_pos
		homes[unit.get_instance_id()] = unit.position
		root.monster_roster[species] = root.monster_roster.get(species,{"level":1,"exp":0}).duplicate(true)
		root.monster_roster[species]["room"] = room_id
		unit.face_direction(map.center("entrance")-unit.position)
		root.monster_units.append(unit)

func spawn_enemy(enemy_id: String, wave_entry: Dictionary = {}) -> void:
	if map.layout.get("grade","") in ["D","C"]:
		wave_entry = wave_entry.duplicate(true)
		wave_entry.merge(wave_entry.get("grade_routes",{}).get(str(map.layout.grade),{}),true)
	var stats := _scaled_enemy_stats(enemy_id,wave_entry)
	if stats.is_empty(): return
	var unit = make_unit(enemy_id,stats,Constants.FACTION_ENEMY,"entrance")
	unit.set_meta("difficulty_elite",bool(wave_entry.get("difficulty_elite",false)))
	if unit.get_meta("difficulty_elite",false):
		unit.display_name=GameState.Difficulty.text("elite",LanguageSettings.locale)%unit.display_name
		unit.name_label.text=unit.display_name
	var front: Array = map.layout.doors.entrance.front
	var lane: int = randi_range(0,front.size()-1) if bool(wave_entry.get("route_variation",false)) else root.spawned_count%front.size()
	unit.position = map.world(front[lane])
	unit.set_meta("approved_route_lane",lane)
	unit.set_meta("approved_route_variation",bool(wave_entry.get("route_variation",false)))
	if map.layout.get("grade","")=="C": unit.set_meta("throne_door",str(wave_entry.get("throne_door","W" if lane==0 else "S")))
	unit.goal_room = map.goal_for(stats,unit.position,str(wave_entry.get("target_room_id","")))
	# Recon thieves may take the other branch directly to the real vault.
	if enemy_id=="thief" and bool(wave_entry.get("route_variation",false)) and randf()<.5 and str(wave_entry.get("target_room_id",""))=="": unit.goal_room = "vault"
	var objective_room := str(unit.goal_room)
	if enemy_id=="investigator" and bool(wave_entry.get("route_variation",false)) and randf()<.5 and map.layout.doors.has("ward_core"):
		unit.set_meta("next_objective",unit.goal_room); unit.goal_room = "ward_core"
	# An explicit flank preserves the final objective and the default RNG draws.
	var waypoint_id := str(wave_entry.get("waypoint_room_id",""))
	var lane_waypoints: Array = wave_entry.get("waypoint_room_ids",[]) if map.layout.get("grade","") in ["D","C"] and wave_entry.get("waypoint_room_ids",[]) is Array else []
	if not lane_waypoints.is_empty(): waypoint_id = str(lane_waypoints[lane%lane_waypoints.size()])
	var waypoint := map.resolve_site(waypoint_id)
	# Authored waypoints work on every grade; specialist targets remain final.
	if enemy_id not in ["engineer","thief"] and map.layout.doors.has(waypoint) and waypoint!=objective_room:
		unit.set_meta("next_objective",objective_room); unit.goal_room = waypoint
	unit.set_meta("goal_type",str(stats.get("goal_type","throne")))
	var objective_chance := clampf(float(wave_entry.get("objective_priority",0)),0,1)
	unit.set_meta("objective_priority",enemy_id in OBJECTIVE_ROLES and objective_chance>0 and randf()<objective_chance)
	# Explicit siege priority is authored per wave and lane on every map grade.
	unit.set_meta("attack_throne",bool(wave_entry.get("attack_throne",false)) and int(wave_entry.get("attack_throne_lane",lane))==lane)
	unit.set_meta("base_attack_range",unit.attack_range)
	unit.set_path(route_path(unit,goal_point(unit)))
	unit.set_meta("growth_exp_weight", root.battle_schedule_exp_weight if wave_entry.has("time") else 1.0)
	root.enemy_units.append(unit); root.spawned_count += 1
	if skill_presentation!=null and not root._retry_skip_presentation(): skill_presentation.arrival(unit,stats)
	root._update3_refresh_enemy_heart_control(unit)
	council_objectives.spawn(unit)
	if enemy_id=="thief": root.thieves_spawned_this_battle += 1
	if enemy_id=="engineer":
		root.engineers_spawned_this_battle += 1
		if unit.goal_room!="throne": root.engineer_targeted_facility_rooms[unit.goal_room] = true
	goal_events.append({"time":root.combat_time,"id":enemy_id,"goal":unit.goal_room,"spawn_cell":str(map.cell(unit.position)),"throne_door":unit.get_meta("throne_door","")})

func goal_point(unit: Node) -> Vector2:
	return promotions.contracts.goal_point(unit,map.target_point(unit.goal_room,unit.position,str(unit.get_meta("throne_door","")) if unit.goal_room=="throne" else ""))

func route_path(unit: Node, desired: Vector2) -> Array:
	# D has two legal final crossings to one throne. Retain the seeded entrance
	# lane while pursuing the throne; taunts and facility goals still move directly.
	if unit.faction==Constants.FACTION_ENEMY and unit.goal_room=="throne" and map.layout.get("grade","")=="D" and bool(map.layout.get("branch_routes",false)) and bool(unit.get_meta("approved_route_variation",false)) and int(unit.get_meta("approved_route_lane",0))==1:
		var crossing: Vector2i = map.lower_throne_exit
		if map.is_road(crossing) and map.cell(unit.position).x<crossing.x and desired.distance_to(goal_point(unit))<1:
			var via: Vector2 = map.world(crossing)
			var first: Array = map.path_to_point(unit.position,via)
			var last: Array = map.path_to_point(via,desired)
			if not first.is_empty() and not last.is_empty(): first.append_array(last); return promotions.contracts.route(unit,first,desired)
	return promotions.contracts.route(unit,map.path_to_point(unit.position,desired),desired)

func physics_process(delta: float) -> void:
	if not running or root.current_screen!=Constants.SCREEN_COMBAT or root.combat_paused: return
	_tick_map_shake(delta)
	Ach.tick(self)
	var sim_delta: float = delta*root.combat_speed
	combat_effects.tick(sim_delta*(skill_presentation.visual_scale() if skill_presentation!=null else 1.0))
	root.combat_time += sim_delta
	if command!="" and command_remaining()<=0: reset_command()
	root._tick_update3_heart(sim_delta)
	for unit in root.monster_units: root._update3_refresh_monster_heart_position(unit)
	for unit in root.enemy_units: root._update3_refresh_enemy_heart_control(unit)
	monster_skills.tick(sim_delta)
	promotions.tick(sim_delta)
	spec_effects.tick(sim_delta)
	telegraphs.tick(sim_delta)
	demon_powers.tick(sim_delta)
	if demon_powers.rally_left > 0.0:
		for ally in root.monster_units:
			if is_instance_valid(ally) and ally.is_alive() and ally.attack_cooldown > 0.0:
				var extra: float = sim_delta * (demon_powers.attack_speed_multiplier(ally) - 1.0)
				if extra > 0.0:
					ally.attack_cooldown = maxf(0.0, ally.attack_cooldown - extra)
	_update_sfx_cooldowns(delta); damage_presentation.tick(delta)
	spawn_ready_enemies(sim_delta); refresh_unit_rooms()
	root._update_facility_disables(sim_delta,delta)
	_update_royal_rally(sim_delta); _update_brave_shout(sim_delta)
	_update_update2_counterforce(sim_delta); _update_seal_chainbearers(sim_delta)
	_update_bounty_trackers(sim_delta); _update_combat_alchemists(sim_delta)
	_update_reliquary_auras(sim_delta); _update_choir_exorcists(sim_delta)
	_update_ledger_binders(sim_delta); _update_leon_adaptation(sim_delta)
	_update_official_paladin_selen(sim_delta); _update_guild_commissioner_roman(sim_delta)
	for unit in root.monster_units+root.enemy_units:
		unit.set_simulation_speed(root.combat_speed)
	# Existing status/support and enemy ability runtimes are kept on simulation time.
	single_floor_support.tick_thread(); royal_support.tick(sim_delta)
	crown_mobility.tick(sim_delta); native_objectives.tick(sim_delta)
	crown_facilities.tick(); crown_flame.tick(); crown_command.tick(sim_delta)
	council_objectives.tick(sim_delta); echo_alarm.tick()
	_update_defined_crown_support(); _refresh_heart_target_limit()
	_update_hero_dashes(sim_delta); _update_active_flame_zones(sim_delta)
	ai_accumulator += sim_delta
	if ai_accumulator>=ai_interval:
		ai_accumulator = fmod(ai_accumulator,ai_interval)
		for unit in root.monster_units:
			if unit.is_alive(): update_monster_path(unit)
		for enemy in root.enemy_units:
			if enemy.is_alive(): update_enemy_path(enemy)
	update_room_effects(sim_delta)
	for unit in root.monster_units+root.enemy_units:
		if unit.is_alive(): try_attack(unit,root.enemy_units if unit.faction==Constants.FACTION_MONSTER else root.monster_units)
	duos.tick(sim_delta)
	check_combat_end()

func defense_home(assignment: Dictionary) -> Vector2:
	if Members.is_road_target(assignment):
		return map.world(Members.cell(view.placement,assignment))
	# Stable slot-specific offsets stay strictly inside the assigned diamond.
	var offsets := [Vector2(-24,0),Vector2(0,-12),Vector2(0,12),Vector2(24,0),
		Vector2(-12,-6),Vector2(12,-6),Vector2(-12,6),Vector2(12,6)]
	return map.world(Members.cell(view.placement,assignment))+offsets[int(assignment.slot)%offsets.size()]

func home(unit: Node) -> Vector2: return homes.get(unit.get_instance_id(),unit.position)
func leash_radius(unit: Node) -> float:
	const CELL_PX := 71.554175
	var radius := 4.5 * CELL_PX
	if unit != null and (str(unit.unit_id) in Members.RANGED or str(unit.unit_id) in Members.SUPPORT):
		radius = 4.0 * CELL_PX
	if unit != null and bool(unit.get_meta("road_deployed", false)):
		radius += 0.5 * CELL_PX
	if command_remaining() > 0 and command == "focus_attack":
		radius += 2.5 * CELL_PX
	return radius

func local_target(unit: Node) -> Node:
	var promoted_target: Node=promotions.preferred_target(unit)
	if promoted_target!=null: return promoted_target
	var candidates: Array = []
	for enemy in root.enemy_units:
		if enemy.is_alive() and enemy.position.distance_to(home(unit))<=leash_radius(unit): candidates.append(enemy)
	if command_remaining()>0 and command=="focus_attack" and is_instance_valid(command_target) and command_target in candidates: return command_target
	if unit.new_skill_clock<float(unit.get_meta("spec_team_until",0)):
		var marked = instance_from_id(int(unit.get_meta("spec_team_target",0)))
		if is_instance_valid(marked) and marked in candidates: return marked
	return TargetingService.monster_priority(unit,candidates,map,"throne","vault")


func update_monster_path(unit: Node) -> void:
	if unit.has_meta("promotion_in_transit") or unit.has_meta("promotion_railway_waiting"): return
	if unit==direct_unit: return
	# Orders retain the ordinary defense safety response while changing intent.
	if command_remaining()>0 and command in ["focus_attack","hold_ground"] and float(unit.hp)/maxf(1,float(unit.max_hp))<=.55:
		unit.activate_shield(.6,.70)
	if root.combat_time<command_until and command=="hold_ground":
		try_auto_monster_skill(unit); return_home(unit); return
	if root.combat_time<command_until and command in ["rally","emergency_retreat","lure_retreat"]:
		move_unit_to_point(unit,command_point,true); return
	if unit.position.distance_to(home(unit))>leash_radius(unit)+2:
		return_home(unit); return
	if promotions.movement(unit): return
	var target := local_target(unit)
	if target==null:
		# Retain support skill decisions even without an attack target.
		try_auto_monster_skill(unit); return_home(unit); return
	# Run the established monster AI and its specialization/skill decisions against
	# spatially filtered opponents. Navigation below enforces the home tether.
	var all_enemies: Array = root.enemy_units
	var local_enemies: Array = []
	for enemy in all_enemies:
		if enemy.is_alive() and enemy.position.distance_to(home(unit))<=leash_radius(unit): local_enemies.append(enemy)
	root.enemy_units = local_enemies
	var directive: String = root.global_directive
	if command_remaining()>0 and command=="focus_attack": root.global_directive = Constants.DIRECTIVE_DEFENSE
	super.update_monster_path(unit)
	root.global_directive = directive
	root.enemy_units = all_enemies
	if not unit.path_points.is_empty():
		for p in unit.path_points:
			if p.distance_to(home(unit))>leash_radius(unit)+2: return_home(unit); break

func return_home(unit: Node) -> void:
	if unit.position.distance_to(home(unit))>2:
		move_unit_to_point(unit,home(unit),true)
		unit.set_tactical_state(Constants.UNIT_STATE_MOVE_TO_ROOM,LanguageSettings.text("map.return_to_defense_post"))
	else:
		unit.stop_navigation()
		unit.face_direction(map.center("entrance")-unit.position)

func enemy_engagement_target(enemy: Node) -> Node:
	var duelist: Node=promotions.duel_target(enemy)
	if duelist!=null: return duelist
	# Physical interception wins over objectives, waypoints and distant taunts.
	var blocker := TargetingService.nearest(enemy,root.monster_units,INTERCEPT_RADIUS)
	if blocker!=null: return blocker
	var forced: Node=enemy.forced_attack_target(root.monster_units,promotions.contracts.lure_reach(enemy))
	if forced!=null and forced.is_targetable_by(enemy): return forced
	var priority: Node=promotions.boss_threat(enemy)
	if priority!=null: return priority
	if bool(enemy.get_meta("objective_priority",false)) and enemy.unit_id in OBJECTIVE_ROLES: return null
	# A road may bend away from a nearby guard before reaching it. Finish that
	# pursuit instead of oscillating between the guard and the objective at 80px.
	var remembered: WeakRef=enemy.get_meta("road_engagement_target") if enemy.has_meta("road_engagement_target") else null
	var pursued: Node=remembered.get_ref() if remembered!=null else null
	if is_instance_valid(pursued) and pursued in root.monster_units and pursued.is_alive() and pursued.is_targetable_by(enemy):
		if enemy.tactical_state==Constants.UNIT_STATE_MOVE_TO_TARGET and not enemy.path_points.is_empty() and enemy.get_meta("road_destination",Vector2i(-999,-999))==map.nearest_cell(pursued.position): return pursued
	var target: Node=TargetingService.nearest(enemy,root.monster_units,maxf(80,enemy.attack_range))
	if target!=null: enemy.set_meta("road_engagement_target",weakref(target))
	else: enemy.remove_meta("road_engagement_target")
	return target

func hold_enemy_contact(enemy: Node) -> void:
	if not running or root.combat_paused or not enemy.is_alive(): return
	var defender := enemy_engagement_target(enemy)
	if defender!=null: _hold_attack_position(enemy,defender)

func block_enemy_step(enemy: Node, previous: Vector2) -> void:
	promotions.contracts.block_step(enemy,previous)
	# Swept contact catches a fast frame/dash between AI updates, including while
	# the attack is cooling down. Dead or untargetable bodies never form a wall.
	var motion: Vector2=enemy.position-previous
	if not running or root.combat_paused or motion.length_squared()<.001: return
	var first := 1.0
	var blocker: Node
	for defender in root.monster_units:
		if not defender.is_alive() or not defender.is_targetable_by(enemy): continue
		if promotions.contracts.flying(enemy) and promotions.branch(defender)=="wall_colossus" and promotions.contracts.immobilized(defender): continue
		var offset: Vector2=previous-defender.position
		var c := offset.length_squared()-BODY_BLOCK_RADIUS*BODY_BLOCK_RADIUS
		var t := 0.0
		if c>0:
			var b := offset.dot(motion)
			var discriminant := b*b-motion.length_squared()*c
			if discriminant<0: continue
			t=(-b-sqrt(discriminant))/motion.length_squared()
			if t<0 or t>=first: continue
		if t<first: first=t; blocker=defender
	if blocker==null: return
	enemy.position=previous+motion*maxf(0,first-.001)
	enemy.stop_navigation()
	enemy.set_tactical_state(Constants.UNIT_STATE_ATTACK,LanguageSettings.text("map.engaging"),blocker.display_name)

func _update_hero_dashes(delta: float) -> void:
	# The inherited dash moves outside Unit._physics_process. Clip its endpoint
	# before interpolation/impact so it also meets the first blocking defender.
	for state in hero_dash_states.values():
		var enemy: Node=state.get("unit")
		if not is_instance_valid(enemy) or not enemy.is_alive(): continue
		var previous: Vector2=enemy.position
		enemy.position=state.end
		block_enemy_step(enemy,previous)
		state.end=enemy.position
		enemy.position=previous
	super._update_hero_dashes(delta)

func update_enemy_path(unit: Node) -> void:
	if promotions.contracts.swallowed(unit): return
	if unit.fear_timer > 0.0:
		move_unit_to_point(unit, map.center("entrance"), true)
		return
	# Resolve illusion expiry even during melee, but never consume a real
	# waypoint when the actor has only reached its temporary false destination.
	var following_false_goal: bool=promotions.false_path(unit) or monster_skills.update_false_goal(unit)
	if not following_false_goal and str(unit.get_meta("next_objective",""))!="" and unit.position.distance_to(goal_point(unit))<18:
		unit.goal_room = str(unit.get_meta("next_objective")); unit.remove_meta("next_objective")
	if unit.unit_id=="thief" and float(root.thief_steal_timers.get(unit,0))<-100:
		unit.goal_room = "entrance"
	# A soft duel threat never cancels a boss's own skill or forced phase action.
	if promotions.boss_threat(unit)!=null and _hero_skills_enabled() and _is_hero_unit(unit) and _run_hero_skill(unit): return
	var target: Node = enemy_engagement_target(unit)
	if target!=null:
		if _hold_attack_position(unit,target): return
		_move_to_attack_target(unit,target,true); return
	if following_false_goal: return
	if _run_enemy_behavior(unit): return
	if _hero_skills_enabled() and _is_hero_unit(unit) and _run_hero_skill(unit): return
	if unit.position.distance_to(goal_point(unit))<18:
		unit.stop_navigation(); return
	move_unit_to_room(unit,unit.goal_room)

func move_unit_to_room(unit: Node, room_id: String) -> void:
	var point: Vector2 = goal_point(unit) if room_id==unit.goal_room else map.target_point(room_id,unit.position)
	if unit.faction==Constants.FACTION_MONSTER:
		var target := local_target(unit)
		var guarded: Node = _most_wounded_ally(unit) if root._monster_ai_behavior(unit.unit_id)=="ally_guard" else null
		if guarded!=null and str(guarded.current_room)==room_id:
			point = guarded.position
		else: point = target.position if target!=null else home(unit)
	move_unit_to_point(unit,point,true)

func move_unit_to_point(unit: Node, point: Vector2, _preserve_goal: bool = false) -> void:
	var desired := map.clamp_to_walkable(point)
	var commanded: bool = root.combat_time<command_until and command in ["rally","emergency_retreat","lure_retreat"]
	if unit.faction==Constants.FACTION_MONSTER and unit!=direct_unit and not commanded and desired.distance_to(home(unit))>leash_radius(unit): desired = home(unit)
	# Keep a route until its destination cell changes; do not send actors backwards
	# to the cell centre on every AI tick.
	var destination: Vector2i = map.nearest_cell(desired)
	if unit.get_meta("road_destination",Vector2i(-999,-999))==destination and not unit.path_points.is_empty(): return
	unit.set_meta("road_destination",destination)
	unit.set_path(route_path(unit,desired))

func _move_to_attack_target(unit: Node, target: Node, _preserve_goal: bool = false) -> void:
	var duelist: Node=promotions.duel_target(unit)
	if duelist!=null: target=duelist
	elif unit.faction==Constants.FACTION_MONSTER and command_remaining()>0 and command=="focus_attack" and is_instance_valid(command_target) and command_target.is_alive() and command_target.position.distance_to(home(unit))<=leash_radius(unit): target = command_target
	move_unit_to_point(unit,target.position,true)
	unit.set_tactical_state(Constants.UNIT_STATE_MOVE_TO_TARGET,LanguageSettings.text("map.engaging"),target.display_name)

func _hold_attack_position(unit: Node, target: Node) -> bool:
	if not is_instance_valid(target) or not target.is_alive() or unit.position.distance_to(target.position)>unit.attack_range*.96: return false
	unit.stop_navigation(); unit.set_tactical_state(Constants.UNIT_STATE_ATTACK,LanguageSettings.text("map.engaging"),target.display_name)
	if contacts.size()<60: contacts.append({"time":root.combat_time,"line":map.tags_for(unit).defense_line,"unit":unit.unit_id})
	return true

func try_attack(attacker: Node, opponents: Array) -> void:
	if promotions.contracts.swallowed(attacker) or promotions.contracts.rolling(attacker): return
	if attacker.faction == Constants.FACTION_ENEMY and attacker.fear_timer > 0.0: return
	if attacker.faction == Constants.FACTION_ENEMY and telegraphs.is_casting(attacker): return
	if promotions.charging_stealth(attacker): return
	if attacker.combat_feel!=null and attacker.combat_feel.locked(): return
	if attacker.faction==Constants.FACTION_ENEMY and enemy_engagement_target(attacker)==null: return
	if attacker==direct_unit and not attacker.path_points.is_empty(): return
	if attacker.faction==Constants.FACTION_MONSTER and root.combat_time<command_until and command in ["rally","emergency_retreat","lure_retreat"] and not attacker.path_points.is_empty(): return
	if attacker.faction==Constants.FACTION_ENEMY and (bool(attacker.get_meta("difficulty_elite",false)) or attacker.unit_id in Presentation.BOSSES) and attacker.attack_cooldown<=0.0 and attacker.action_interrupt_timer<=0.0:
		var surge_target := _combat_action_target(attacker, opponents, attacker.attack_range)
		if surge_target != null:
			var cast_kind := "boss_special" if attacker.unit_id in Presentation.BOSSES else "elite_surge"
			var mult := float(telegraphs.catalog.get("casts", {}).get(cast_kind, {}).get("damage_mult", 1.6))
			if telegraphs.start_cast(attacker, cast_kind, _finish_telegraph_strike.bind(attacker, surge_target, mult)):
				return
	super.try_attack(attacker,opponents)

func _finish_telegraph_strike(attacker: Node, target: Node, mult: float) -> void:
	if not running or not is_instance_valid(attacker) or not attacker.is_alive() or not is_instance_valid(target) or not target.is_alive():
		return
	attacker.attack_cooldown = attacker.effective_attack_interval()
	var dmg := maxi(1, roundi(float(attacker.effective_atk()) * mult))
	target.receive_damage(dmg)
	if combat_feel_enabled and skill_presentation != null:
		skill_presentation.impact(target, true, false)

func prioritizes_throne(enemy: Node) -> bool:
	return enemy.faction==Constants.FACTION_ENEMY and enemy.goal_room=="throne" and bool(enemy.get_meta("attack_throne",false)) and bool(enemy.get_meta("objective_priority",false)) and enemy_engagement_target(enemy)==null

func _combat_action_target(attacker: Node, opponents: Array, max_distance: float) -> Node:
	var duelist: Node=promotions.duel_target(attacker)
	if duelist!=null:
		return duelist if duelist in opponents and duelist.is_targetable_by(attacker) and attacker.position.distance_to(duelist.position)<=max_distance else null
	if promotions.branch(attacker)=="shadow_assassin" and attacker.stealthed() and attacker.forced_attack_target(opponents,max_distance)==null:
		var ambush: Node=promotions.preferred_target(attacker)
		if ambush!=null: return ambush if ambush in opponents and attacker.position.distance_to(ambush.position)<=max_distance else null
	var priority: Node=promotions.boss_threat(attacker)
	if priority!=null and attacker.forced_attack_target(opponents,max_distance)==null and _committed_combat_target(attacker,opponents)==null and priority in opponents and priority.position.distance_to(attacker.position)<=max_distance: return priority
	if attacker.faction==Constants.FACTION_ENEMY:
		var defender := enemy_engagement_target(attacker)
		return defender if defender!=null and attacker.position.distance_to(defender.position)<=max_distance else null
	if attacker.faction==Constants.FACTION_MONSTER and command_remaining()>0 and command=="focus_attack" and is_instance_valid(command_target) and command_target in opponents and command_target.is_alive() and command_target.is_targetable_by(attacker):
		if attacker.position.distance_to(command_target.position)<=max_distance: return command_target
	var marked: Node=promotions.contracts.priority(attacker,max_distance)
	if marked!=null: return marked if marked in opponents and marked.position.distance_to(attacker.position)<=max_distance else null
	return super._combat_action_target(attacker,opponents,max_distance)

func _path_from_world_to_room(from: Vector2, id: String, _unit: Node = null) -> Array: return map.path_to_point(from,map.center(id))
func _v122_uses_zone_facility_effects() -> bool: return false
func _treasure_room() -> String: return "vault"
func _core_room() -> String: return "throne"
func _unit_in_facility_room(unit: Node, facility_id: String) -> bool:
	for id in map.tags_for(unit).aura:
		if map.rooms[id].facility_role==facility_id and root.combat_time>=float(map.rooms[id].get("disabled_until",0)): return true
	return false

func _facility_attack_multiplier(attacker: Node, target: Node) -> float:
	var base := 1.0+facility_value(attacker,"barracks","attack_bonus") if attacker.faction==Constants.FACTION_MONSTER else 1.0
	if attacker.faction==Constants.FACTION_MONSTER and is_instance_valid(target) and target.faction==Constants.FACTION_ENEMY:
		base*=1.0+facility_value(target,"watchtower","damage_bonus")
	if attacker.faction == Constants.FACTION_MONSTER:
		base *= 1.0 + float(decoration_bonuses.get("attack_bonus", 0.0)) + float(decoration_bonuses.get("crit_bonus", 0.0)) * 0.5
	base *= demon_powers.attack_bonus(attacker) * demon_powers.damage_taken_multiplier(target)
	return base

func facility_value(unit: Node, kind: String, key: String) -> float:
	var strongest:=0.0
	for id in map.tags_for(unit).aura:
		if root.combat_time<float(map.rooms[id].get("disabled_until",0)): continue
		var building: Dictionary=view.Placement.building(view.placement,id)
		if building.get("kind")==kind:
			var value:=float(FacilityGrowth.effects(view.placement,building).get(key,0))
			if key=="heal_fraction" and "hospital" in FacilityGrowth.synergy_ids(view.placement,building,Vector2i(-999,-999),"",disabled_facilities()): value*=float(FacilityGrowth.catalog.synergies.hospital_healing)
			strongest=maxf(strongest,value)
	return strongest

func disabled_facilities() -> Array:
	return map.rooms.keys().filter(func(id): return root.combat_time<float(map.rooms[id].get("disabled_until",0)))

func trap_synergies(c: Vector2i, kind: String) -> Array[String]:
	return FacilityGrowth.synergy_ids(view.placement,{},c,kind,disabled_facilities())

func _apply_facility_damage_taken_modifier(_attacker: Node, target: Node, damage: int) -> int:
	# ApprovedBattleUnit applies facility protection to every incoming hit,
	# including spells and periodic damage. Standard attacks must not apply twice.
	return maxi(1,roundi(damage*spec_effects.damage_multiplier(_attacker,target)))

func _facility_damage_stats_recorded() -> bool: return true

func ward_multiplier(unit: Node = null) -> float:
	var global_reduction:=0.0
	var local_multiplier:=1.0
	for b in view.placement.buildings:
		if b.kind!="ward_core" or root.combat_time<float(map.rooms[b.id].get("disabled_until",0)): continue
		var e:=FacilityGrowth.effects(view.placement,b)
		global_reduction=maxf(global_reduction,float(e.global_reduction))
		if is_instance_valid(unit) and b.id in map.tags_for(unit).aura: local_multiplier=minf(local_multiplier,float(e.local_multiplier))
	return (1.0-global_reduction)*local_multiplier

func facility_incoming_damage(unit: Node, damage: int) -> int:
	if unit.faction!=Constants.FACTION_MONSTER or not unit.is_alive() or damage<=0: return damage
	var after_barracks:=maxi(1,roundi(damage*(1.0-facility_value(unit,"barracks","damage_reduction"))))
	var after_ward:=maxi(1,roundi(after_barracks*ward_multiplier(unit)))
	var barracks_blocked:=damage-after_barracks
	var ward_blocked:=after_barracks-after_ward
	if barracks_blocked>0:
		root._record_facility_effect_stat("barracks_damage_reduced",barracks_blocked)
		root._record_facility_effect_stat("barracks_damage_reduction_applications",1)
	if ward_blocked>0: root._record_facility_effect_stat("ward_damage_reduced",ward_blocked)
	root._record_monster_contribution(str(unit.unit_id),"facility_value",barracks_blocked+ward_blocked)
	return after_ward

func _record_facility_attack_bonus(attacker: Node, target: Node, base_damage: int, _boosted_damage: int, directive_multiplier: float) -> void:
	if attacker.faction!=Constants.FACTION_MONSTER: return
	var barracks:=1.0+facility_value(attacker,"barracks","attack_bonus")
	var watch:=1.0+facility_value(target,"watchtower","damage_bonus") if target.faction==Constants.FACTION_ENEMY else 1.0
	var first:=DamageService.compute(attacker,target,directive_multiplier*barracks)
	var second:=DamageService.compute(attacker,target,directive_multiplier*barracks*watch)
	var barracks_bonus:=maxi(0,mini(first,int(target.hp))-mini(base_damage,int(target.hp)))
	var watch_bonus:=maxi(0,mini(second,int(target.hp))-mini(first,int(target.hp)))
	if barracks>1.0: root._record_facility_effect_stat("barracks_attack_applications",1)
	root._record_facility_effect_stat("barracks_bonus_damage",barracks_bonus)
	root._record_facility_effect_stat("watch_post_bonus_damage",watch_bonus)
	root._record_monster_contribution(str(attacker.unit_id),"facility_value",barracks_bonus+watch_bonus)

func update_room_effects(delta: float) -> void:
	tick_temporary_traps(delta)
	for unit in root.monster_units:
		if not unit.is_alive(): continue
		var buffs: Dictionary={}
		var buff_power: Dictionary={}
		for id in map.tags_for(unit).aura:
			if root.combat_time<float(map.rooms[id].get("disabled_until",0)): continue
			var b: Dictionary=view.Placement.building(view.placement,id)
			if b.kind in ["barracks","recovery_nest","watchtower","ward_core"]:
				var e:=FacilityGrowth.effects(view.placement,b)
				var key: String={"barracks":"attack_bonus","recovery_nest":"heal_fraction","watchtower":"range_bonus","ward_core":"global_reduction"}[b.kind]
				var power:=float(e[key])
				var hospital: bool=b.kind=="recovery_nest" and "hospital" in FacilityGrowth.synergy_ids(view.placement,b,Vector2i(-999,-999),"",disabled_facilities())
				if hospital: power*=float(FacilityGrowth.catalog.synergies.hospital_healing)
				if power>float(buff_power.get(b.kind,-1)):
					buff_power[b.kind]=power
					buffs[b.kind]=" · ".join(FacilityGrowth.description(view.placement,b))+(" · "+FacilityGrowth.text("hospital") if hospital else "")
		if not buffs.has("ward_core") and ward_multiplier()<1.0: buffs["ward_core"]=FacilityGrowth.text("card_ward_core") % [FacilityGrowth.percent(1.0-ward_multiplier()),FacilityGrowth.percent(1.0-ward_multiplier())]
		if bool(unit.get_meta("food_hungry",false)): buffs.erase("recovery_nest")
		unit.set_meta("facility_buffs",buffs)
		unit.attack_range = float(unit.get_meta("base_attack_range",unit.attack_range))*(1.0+facility_value(unit,"watchtower","range_bonus"))
		if _unit_in_facility_room(unit,"recovery") and not bool(unit.get_meta("food_hungry",false)):
			var key: int = unit.get_instance_id(); var carry := float(recovery_heal_accumulator.get(key,0))+float(unit.max_hp)*facility_value(unit,"recovery_nest","heal_fraction")*delta
			var amount := floori(carry); recovery_heal_accumulator[key] = carry-amount
			if amount>0:
				var before:=int(unit.hp)
				unit.heal(amount)
				root._record_facility_effect_stat("recovery_healing",maxi(0,int(unit.hp)-before))
	for enemy in root.enemy_units:
		if not enemy.is_alive() or promotions.contracts.swallowed(enemy): continue
		var watch_slow:=facility_value(enemy,"watchtower","slow_fraction")
		if watch_slow>0.0:
			if not bool(enemy.get_meta("facility_watch_slow",false)): root._record_facility_effect_stat("watch_post_slow_applications",1)
		# An aura has no timed status lifetime: refreshing apply_slow would
		# also keep stronger, unrelated skill/trap slows alive indefinitely.
		enemy.set_meta("facility_move_factor",(1.0-watch_slow)*(1.0-float(decoration_bonuses.get("enemy_slow_bonus",0.0))))
		enemy.set_meta("facility_watch_slow",watch_slow>0.0)
		apply_cell_traps(enemy)
		var reached: bool = enemy.position.distance_to(goal_point(enemy))<18
		if not reached: continue
		# Blocking defenders also interrupt throne, theft and facility actions.
		if enemy_engagement_target(enemy)!=null: continue
		var throne_open := true
		if enemy.goal_room=="throne" and enemy.attack_cooldown<=0 and throne_open:
			if enemy.combat_feel!=null and enemy.combat_feel.locked(): continue
			var damage: int = maxi(8,enemy.effective_atk())
			if not root.monster_units.any(func(u): return u.is_alive()): damage *= 3
			enemy.attack_cooldown = enemy.effective_attack_interval()
			if enemy.combat_feel!=null:
				enemy.play_attack(goal_point(enemy))
				enemy.combat_feel.begin_attack(_finish_throne_hit.bind(enemy,damage))
			else: _finish_throne_hit(enemy,damage)
		elif enemy.unit_id=="thief": tick_theft(enemy,delta)
		elif str(enemy.get_meta("goal_type",""))=="facility" and (map.layout.get("grade","") not in ["D","C"] or enemy.goal_room not in ["entrance","throne","vault"]) and enemy.attack_cooldown<=0 and enemy.action_interrupt_timer<=0:
			if telegraphs.is_casting(enemy): continue
			telegraphs.start_cast(enemy, "engineer_sabotage", _complete_engineer_sabotage.bind(enemy))

func _complete_engineer_sabotage(enemy: Node) -> void:
	if not is_instance_valid(enemy) or not enemy.is_alive(): return
	if not map.rooms.has(enemy.goal_room): return
	achievement_state.facility_disabled = int(achievement_state.facility_disabled)+1
	if enemy.unit_id=="engineer":
		# Count completed sabotage actions, including overlapping refreshes.
		# These are reporting fields only; keep the existing effect and route.
		root.engineers_reached_facility_this_battle += 1
		root.facility_disables_this_battle += 1
		root.engineer_disabled_facility_rooms[enemy.goal_room] = true
	map.rooms[enemy.goal_room]["disabled_until"] = root.combat_time+ENGINEER_DISABLE_SECONDS*GameState.Difficulty.combat_multiplier(GameState.difficulty,"engineer_disable","duration_multiplier")
	enemy.attack_cooldown = enemy.effective_attack_interval()
	enemy.goal_room = "throne"
	move_unit_to_room(enemy,"throne")

func _finish_throne_hit(enemy: Node, damage: int) -> void:
	if promotions.contracts.swallowed(enemy): return
	if not running or not is_instance_valid(enemy) or not enemy.is_alive(): return
	var reduced:=maxi(1,roundi(damage*ward_multiplier()*demon_powers.throne_damage_multiplier()*(1.0-float(decoration_bonuses.get("throne_reduction",0.0)))))
	root._record_facility_effect_stat("ward_damage_reduced",maxi(0,damage-reduced))
	var actual:=mini(GameState.demon_lord_hp,reduced)
	root._record_difficulty_breach("throne",str(enemy.unit_id),actual)
	_v122_record_event("throne_damage",{"amount":actual,"enemy_id":str(enemy.unit_id)})
	GameState.damage_throne(reduced)
	if damage>0 and skill_presentation!=null: skill_presentation.throne_hit()
	camera_kick(4.0)

func tick_theft(enemy: Node, delta: float) -> void:
	if enemy.goal_room=="entrance":
		root._record_difficulty_breach("escaped",str(enemy.unit_id))
		enemy.down = true; enemy.hp = 0; enemy.escaped = true; enemy.hide(); root.thieves_escaped_this_battle += 1; return
	if enemy.goal_room not in ["vault"]:
		# Decoy delays a thief for the existing five-second theft window, then sends
		# it to the actual vault. False gold never changes the real balance.
		var wait: float = float(enemy.get_meta("decoy_wait",0))+delta
		enemy.set_meta("decoy_wait",wait)
		if wait>=5: enemy.goal_room = "vault"
		return
	if TargetingService.nearest(enemy,root.monster_units,enemy.attack_range)!=null: return
	if not root.thief_steal_timers.has(enemy): root.thieves_reached_treasure_this_battle += 1
	var time: float = float(root.thief_steal_timers.get(enemy,0))+delta*monster_skills.slow_theft(enemy)
	root.thief_steal_timers[enemy] = time
	if time>=2.5 and time<5.0 and not telegraphs.is_casting(enemy):
		telegraphs.start_cast(enemy, "thief_steal", Callable(), func():
			if is_instance_valid(enemy): root.thief_steal_timers[enemy] = 0.0)
	if time>=5:
		var stolen: int = mini(roundi(100*GameState.Difficulty.combat_multiplier(GameState.difficulty,"thief_theft","multiplier")),GameState.gold); GameState.gold -= stolen
		enemy.set_meta("stolen_gold",int(enemy.get_meta("stolen_gold",0))+stolen)
		root.treasure_gold_stolen_this_battle += stolen; root.thieves_completed_theft_this_battle += 1
		root.thief_steal_timers[enemy] = -999.0; enemy.goal_room = "entrance"

func apply_road_knockback(enemy: Node, cells_back: int) -> bool:
	if not is_instance_valid(enemy) or not enemy.is_alive() or cells_back <= 0:
		return false
	var effective_cells := mini(1, cells_back) if enemy.unit_id in Presentation.BOSSES else cells_back
	var start_cell: Vector2i = map.nearest_cell(enemy.position)
	var ent_cell: Vector2i = map.layout.doors.entrance.front[0]
	var back_path: Array = map.path_cells(start_cell, ent_cell)
	if back_path.size() <= 1:
		return false
	var step_idx := mini(effective_cells, back_path.size() - 1)
	enemy.position = map.clamp_to_walkable(map.world(back_path[step_idx]))
	enemy.stop_navigation()
	enemy.remove_meta("road_destination")
	enemy.apply_interrupt(0.35)
	enemy.set_meta("pushed_until", root.combat_time + 2.5)
	return true

func apply_cell_traps(enemy: Node) -> void:
	var c: Vector2i = map.cell(enemy.position); var kind: String = map.trap_cells.get(c,"")
	if kind=="": return
	var key := str(enemy.get_instance_id())+":"+str(c)
	if kind in ["push_pad","blast_mine","fear_statue"]: key = "cell:"+kind+":"+str(c)
	if root.combat_time<float(trap_next_hits.get(key,0)): return
	var damage := 0
	var links:=trap_synergies(c,kind)
	var effect:=float(FacilityGrowth.catalog.synergies.watch_trap_effect) if "watch_trap" in links else 1.0
	if kind=="spikes":
		trap_next_hits[key] = root.combat_time+2.0*root._update2_cycle_effect_value("trap_cooldown_multiplier",1.0)
		if enemy.unit_id=="thief" and "decoy_spike" in links: effect*=float(FacilityGrowth.catalog.synergies.decoy_spike_thief_damage)
		if "push_spike" in links or float(enemy.get_meta("pushed_until",-1.0))>root.combat_time:
			effect*=float(FacilityGrowth.catalog.synergies.push_spike_bonus)
		var before:=int(enemy.hp)
		enemy.receive_damage(roundi(FacilityGrowth.spike_damage(int(view.placement.stage))*effect*(1.0+float(decoration_bonuses.get("trap_damage_bonus",0.0)))))
		damage=maxi(0,before-int(enemy.hp))
		if not enemy.is_alive(): AchievementService.count("STAT_TRAP_KILLS")
	elif kind=="sticky":
		trap_next_hits[key] = root.combat_time+2.0*root._update2_cycle_effect_value("trap_cooldown_multiplier",1.0)
		enemy.apply_slow((float(FacilityGrowth.catalog.traps.sticky.seconds)*trap_duration_multiplier(c)+monster_skills.sticky_extra(c))*effect,float(FacilityGrowth.catalog.traps.sticky.speed_factor))
		if temporary_traps.any(func(t): return t.cell == c and str(t.source_id) == "slime_trail"):
			AchievementService.count("STAT_SNAIL_SLOW")
	elif kind=="push_pad":
		var rule: Dictionary = FacilityGrowth.catalog.traps.push_pad
		trap_next_hits[key] = root.combat_time + float(rule.cooldown) * root._update2_cycle_effect_value("trap_cooldown_multiplier", 1.0)
		apply_road_knockback(enemy, int(rule.knockback_cells))
		enemy.apply_interrupt(float(rule.interrupt_seconds))
		if telegraphs != null: telegraphs.try_counter(enemy, "trap_push")
	elif kind=="blast_mine":
		var rule: Dictionary = FacilityGrowth.catalog.traps.blast_mine
		var charges := int(trap_charges.get(c, int(rule.max_charges)))
		if charges <= 0: return
		trap_charges[c] = charges - 1
		trap_next_hits[key] = root.combat_time + float(rule.cooldown) * root._update2_cycle_effect_value("trap_cooldown_multiplier", 1.0)
		var radius_px := float(rule.radius_cells) * 71.554175
		var center_world := map.world(c)
		var base_blast := float(FacilityGrowth.blast_damage(int(view.placement.stage))) * effect * (1.0 + float(decoration_bonuses.get("trap_damage_bonus", 0.0)))
		for target_enemy in root.enemy_units:
			if not is_instance_valid(target_enemy) or not target_enemy.is_alive(): continue
			if target_enemy.position.distance_to(center_world) <= radius_px:
				var mult := float(FacilityGrowth.catalog.synergies.sticky_blast_bonus) if ("sticky_blast" in links or target_enemy.slow_timer > 0.0) else 1.0
				var before := int(target_enemy.hp)
				target_enemy.receive_damage(roundi(base_blast * mult))
				damage += maxi(0, before - int(target_enemy.hp))
				target_enemy.apply_interrupt(float(rule.stun_seconds))
				if telegraphs != null: telegraphs.try_counter(target_enemy, "trap_blast")
				if not target_enemy.is_alive(): AchievementService.count("STAT_TRAP_KILLS")
	elif kind=="fear_statue":
		var rule: Dictionary = FacilityGrowth.catalog.traps.fear_statue
		trap_next_hits[key] = root.combat_time + float(rule.cooldown) * root._update2_cycle_effect_value("trap_cooldown_multiplier", 1.0)
		var radius_px := float(rule.radius_cells) * 71.554175
		var center_world := map.world(c)
		var fear_link_mult := float(FacilityGrowth.catalog.synergies.watch_fear_bonus) if "watch_fear" in links else 1.0
		for target_enemy in root.enemy_units:
			if not is_instance_valid(target_enemy) or not target_enemy.is_alive(): continue
			if target_enemy.position.distance_to(center_world) <= radius_px:
				var dur := float(rule.fear_seconds) * fear_link_mult
				if target_enemy.unit_id in Presentation.BOSSES: dur *= float(rule.boss_fear_scale)
				target_enemy.apply_fear(dur)
				if telegraphs != null: telegraphs.try_counter(target_enemy, "trap_fear")
	trap_events.append({"time":root.combat_time,"kind":kind,"cell":str(c),"damage":damage,"enemy":enemy.unit_id,"synergies":links})
	root._record_facility_effect_stat("trap_damage",damage)
	if not links.is_empty(): root._record_facility_effect_stat("synergy_applications",1)
	# Existing GPT tile artwork flashes; no procedural geometry or new drawing.
	var flash_color := Color(1,.5,.15,.8) if kind in ["spikes","blast_mine"] else (Color(.7,.45,1,.85) if kind=="fear_statue" else (Color(.35,.85,1,.85) if kind=="push_pad" else Color(.35,1,.6,.8)))
	var flash: Sprite2D = view.cell_highlight(visuals,c,flash_color)
	flash.z_index = 3500
	var tween := view.create_tween(); tween.tween_property(flash,"modulate:a",0,.55); tween.tween_callback(flash.queue_free)

func create_temporary_trap(c: Vector2i, kind: String, seconds: float, source_id: String = "") -> Dictionary:
	if not map.is_road(c) or kind not in ["spikes","sticky"] or seconds<=0: return {"ok":false}
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/maps/v130r_step1/traps/"+kind+".png")
	sprite.position = map.world(c); visuals.add_child(sprite); sprite.modulate = Color(.7,1,.8,.8)
	var trap := {"ok":true,"cell":c,"kind":kind,"remaining":seconds*trap_duration_multiplier(c)+monster_skills.sticky_extra(c),"source_id":source_id,"sprite":sprite}
	temporary_traps.append(trap); rebuild_trap_tags(); return trap.duplicate()

func add_trap_duration_modifier(cells: Array, multiplier: float, seconds: float, source_id: String) -> void:
	if multiplier>0 and seconds>0: duration_modifiers.append({"cells":cells.duplicate(),"multiplier":multiplier,"remaining":seconds,"source_id":source_id})

func trap_duration_multiplier(c: Vector2i) -> float:
	var multiplier := 1.0
	for modifier in duration_modifiers:
		if modifier.remaining>0 and c in modifier.cells: multiplier *= float(modifier.multiplier)
	return multiplier

func tick_temporary_traps(delta: float) -> void:
	var changed := false
	for i in range(temporary_traps.size()-1,-1,-1):
		temporary_traps[i].remaining -= delta
		if temporary_traps[i].remaining<=0:
			temporary_traps[i].sprite.queue_free(); temporary_traps.remove_at(i); changed = true
	for i in range(duration_modifiers.size()-1,-1,-1):
		duration_modifiers[i].remaining -= delta
		if duration_modifiers[i].remaining<=0: duration_modifiers.remove_at(i)
	if changed: rebuild_trap_tags()

func rebuild_trap_tags() -> void:
	map.trap_cells.clear()
	for t in map.layout.traps: map.trap_cells[Vector2i(t.cell[0],t.cell[1])] = t.kind
	for t in temporary_traps: map.trap_cells[t.cell] = t.kind

func request_unit_skill(unit: Node, slot: int, notify_ai: bool = false) -> bool:
	if not is_instance_valid(unit) or not running or root.combat_paused: return false
	if unit.combat_feel!=null and unit.combat_feel.locked(): return false
	var slots: Array = skill_slots_for(unit)
	if slot>=0 and slot<slots.size() and monster_skills.definitions.has(str(slots[slot])):
		return monster_skills.cast(unit,str(slots[slot]),notify_ai)
	var previous = root.selected_unit; root.selected_unit = unit
	var intent := _prepare_selected_skill(slot,notify_ai); root.selected_unit = previous
	if intent.is_empty(): return false
	intent["notify_ai"] = notify_ai
	var ok := _commit_and_notify_skill(intent)
	if ok:
		skill_events.append({"time":root.combat_time,"unit":unit.unit_id,"skill":intent.skill_id,"automatic":notify_ai})
	return ok

func _prepare_selected_skill(slot: int, automatic: bool=false) -> Dictionary:
	return promotions.contracts.prepare(super._prepare_selected_skill(slot,automatic))

func _combat_skill_float(monster_id: String,skill_id: String,key: String,fallback: float=0.0) -> float:
	var value: float=super._combat_skill_float(monster_id,skill_id,key,fallback)
	if skill_id=="stone_pulse" and key=="radius":
		for unit in root.monster_units:
			if unit.unit_id==monster_id: value=promotions.contracts.pulse_radius(unit,value)
	if skill_id=="false_treasure" and key in ["radius","taunt_seconds"]:
		for unit in root.monster_units:
			if unit.unit_id==monster_id and promotions.branch(unit)=="golden_vault": value=promotions.parameter(unit,"radius_override" if key=="radius" else "taunt_seconds",320 if key=="radius" else 6)
	return value

func _promotion_intent_valid(intent: Dictionary) -> bool:
	return promotions.contracts.valid(intent)

func _promotion_skill_effect(intent: Dictionary) -> bool:
	return promotions.contracts.effect(intent)

func _commit_and_notify_skill(intent: Dictionary) -> bool:
	var applied := super._commit_and_notify_skill(intent)
	if applied:
		promotions.after_native_cast(intent.caster,str(intent.skill_id),intent.get("target"))
		duos.skill(intent.caster,str(intent.skill_id))
		var recipients: Array = intent.get("zone_targets",[]).duplicate()
		if recipients.is_empty(): recipients.append(intent.get("target"))
		for recipient in recipients:
			if is_instance_valid(recipient) and recipient is Node and recipient.faction == Constants.FACTION_ENEMY:
				telegraphs.try_counter(recipient, "skill_" + str(intent.skill_id))
		present_skill(intent.caster,str(intent.skill_id),recipients)
	return applied

func _commit_specialist_action(unit, target, target_id: int, effect: Callable, requested_target, requested_target_id: int, skill_id: String = "") -> bool:
	var applied := super._commit_specialist_action(unit,target,target_id,effect,requested_target,requested_target_id,skill_id)
	if applied:
		duos.skill(unit,skill_id)
		present_skill(unit,skill_id,[target])
	return applied

func present_skill(caster: Node, id: String, recipients: Array = []) -> void:
	if skill_presentation!=null: skill_presentation.skill(caster,id,recipients)

func _flame_zone_targets() -> Array:
	return root.enemy_units.filter(func(u): return u.is_alive() and map.tags_for(u).defense_line=="1")

func set_speed(speed: float) -> void:
	root.combat_speed = clampf(speed,1,3)
	if not is_equal_approx(speed,3.0): achievement_state.speed_x3 = false
	for unit in root.monster_units+root.enemy_units: unit.set_simulation_speed(root.combat_speed)
	set_pause_state(false,false)

func set_pause_state(paused: bool, _emit_log: bool = true) -> void:
	requested_pause = paused
	root.combat_paused = paused
	for tween in active_combat_tweens:
		if tween!=null and tween.is_valid():
			if paused: tween.pause()
			else: tween.play()
	for unit in root.monster_units+root.enemy_units:
		if not is_instance_valid(unit): continue
		unit.set_physics_process(not paused and running)
		if is_instance_valid(unit.sprite): unit.sprite.speed_scale = 0 if paused else root.combat_speed

func spawn_projectile(from_position: Vector2, to_position: Vector2, on_arrival: Callable = Callable(), impact_on_arrival: bool = true) -> void:
	if combat_feel_enabled and combat_effects!=null:
		var projectile: AnimatedSprite2D = combat_effects.emit("fire",from_position,presentation_height(from_position),.48,0,4)
		var flight := _create_combat_tween()
		if projectile!=null:
			projectile.rotation = from_position.angle_to_point(to_position)
			combat_effects.trail(projectile,presentation_height(from_position))
			flight.tween_property(projectile,"position",to_position,_visual_seconds(PROJECTILE_TRAVEL_SECONDS))
		else:
			# A full visual pool must never cancel or accelerate a damage callback.
			flight.tween_interval(_visual_seconds(PROJECTILE_TRAVEL_SECONDS))
		if on_arrival.is_valid(): flight.tween_callback(on_arrival)
		if impact_on_arrival: flight.tween_callback(spawn_impact.bind(to_position))
		if projectile!=null: flight.tween_callback(combat_effects.release.bind(projectile))
		return
	var sprite = _make_effect_sprite("fireball",true,0)
	if sprite==null:
		if on_arrival.is_valid(): on_arrival.call()
		return
	root.effect_root.add_child(sprite); sprite.position = from_position
	_apply_vfx_profile(sprite,"fireball",Vector2.ONE,false)
	sprite.rotation = from_position.angle_to_point(to_position)
	var tween := _create_combat_tween()
	tween.tween_property(sprite,"position",to_position,_visual_seconds(PROJECTILE_TRAVEL_SECONDS))
	if on_arrival.is_valid(): tween.tween_callback(on_arrival)
	if impact_on_arrival: tween.tween_callback(spawn_impact.bind(to_position))
	tween.tween_callback(sprite.queue_free)

func nearest_visible_unit(point: Vector2) -> Node:
	var closest: Node
	var distance := INF
	for unit in root.monster_units+root.enemy_units:
		var d: float = unit.position.distance_squared_to(point)
		if unit.is_alive() and d<distance: distance = d; closest = unit
	return closest

func effect_body_ratio(point: Vector2) -> float:
	var closest := nearest_visible_unit(point)
	return closest.body_factor/closest.legacy_factor if closest!=null else 1.0

func _apply_vfx_profile(sprite: AnimatedSprite2D, effect_id: String, requested_scale: Vector2, _use_live_depth: bool = false) -> void:
	super._apply_vfx_profile(sprite,effect_id,requested_scale,false)
	if sprite==null: return
	var ratio: float = sprite.get_meta("map_body_ratio") if sprite.has_meta("map_body_ratio") else effect_body_ratio(sprite.position)
	sprite.scale *= ratio
	# Effects belong to this map's world, not the hidden legacy quarter renderer.
	sprite.z_index = 3600-root.effect_root.z_index

func spawn_slash(point: Vector2, delay: float = 0.0) -> void:
	if delay>0:
		_create_combat_tween().tween_interval(_visual_seconds(delay)).finished.connect(spawn_slash.bind(point))
		return
	if combat_feel_enabled and combat_effects!=null:
		if is_instance_valid(_feel_contact_target) and not _effect_contact.is_empty():
			combat_effects.contact(_feel_contact_target,_effect_contact.attacker,_effect_contact.outcome,_effect_contact.kind,_effect_contact.source)
		else: combat_effects.emit("slash",point+Vector2(0,-presentation_height(point)/2),presentation_height(point))
		return
	spawn_contact_effect("slash",point,4.0/18.0,1.25)

func spawn_impact(point: Vector2) -> void:
	if combat_feel_enabled and combat_effects!=null:
		if is_instance_valid(_feel_contact_target) and not _effect_contact.is_empty():
			combat_effects.contact(_feel_contact_target,_effect_contact.attacker,_effect_contact.outcome,_effect_contact.kind,_effect_contact.source)
		else: combat_effects.emit("spark",point+Vector2(0,-presentation_height(point)/2),presentation_height(point))
		return
	spawn_contact_effect("impact",point,4.0/16.0,1.333333)

func spawn_contact_effect(id: String, point: Vector2, seconds: float, growth: float) -> void:
	var sprite = _make_effect_sprite(id,false,0)
	if sprite==null: return
	sprite.set_meta("map_body_ratio",effect_body_ratio(point))
	sprite.position = point+Vector2(0,-presentation_height(point)/2)
	_apply_vfx_profile(sprite,id,Vector2(.72,.72),false)
	root.effect_root.add_child(sprite)
	# Include every frame duration; never retire a sheet on a shorter caller TTL.
	var duration := 0.0
	for i in sprite.sprite_frames.get_frame_count(sprite.animation): duration += sprite.sprite_frames.get_frame_duration(sprite.animation,i)/sprite.sprite_frames.get_animation_speed(sprite.animation)
	seconds = maxf(seconds,duration)
	sprite.set_meta("sheet_lifetime",seconds)
	var tween = _create_combat_tween().bind_node(sprite)
	tween.tween_property(sprite,"scale",sprite.scale*growth,_visual_seconds(seconds))
	tween.tween_callback(_finish_cosmetic_vfx.bind(sprite))

func presentation_height(point: Vector2) -> float:
	var closest := nearest_visible_unit(point)
	return closest.idle_bounds.size.y*closest.body_factor if closest!=null else Presentation.BODY_HEIGHT

func spawn_damage_number(point: Vector2, damage: int, faction: String, anchor_target = null) -> void:
	if not running: return
	var target: Node = anchor_target if is_instance_valid(anchor_target) else nearest_visible_unit(point)
	_spawn_feel_damage_number(target,damage,"blocked" if damage==0 else "heal" if damage<0 else "strong" if damage>=30 else "normal",point,faction)

func _spawn_contact_damage_number(target: Node, damage: int, _attacker, _attacker_id: String, _contact_kind: String) -> void:
	_spawn_feel_damage_number(target,damage,contact_number_kind,target.position,target.faction)

func _spawn_feel_damage_number(target: Node, damage: int, kind: String = "normal", point: Vector2 = Vector2.ZERO, faction: String = "enemy") -> void:
	if not running: return
	number_slots = number_slots.filter(func(slot): return is_instance_valid(slot.label) and not slot.label.is_queued_for_deletion())
	var key: int = target.get_instance_id() if is_instance_valid(target) else 0
	for slot in number_slots:
		if key==0 or slot.target!=key or slot.kind!=kind or root.combat_time-float(slot.born)>.18: continue
		slot.total+=damage; slot.count+=1; numbers_merged+=1
		slot.label.text=_feel_number_text(int(slot.total),kind)+" ×%d" % int(slot.count)
		return
	var priority := 2 if kind in ["strong","heal"] else 1
	var limit := 12 if UISettings.reduce_combat_effects else 24 if UISettings.combat_effect_intensity=="strong" else 16
	if number_slots.size()>=limit:
		var victim := -1
		for i in number_slots.size():
			if int(number_slots[i].priority)<priority: victim=i; break
		if victim<0: numbers_dropped+=1; return
		number_slots[victim].label.queue_free(); number_slots.remove_at(victim)
	var number := Label.new()
	number.name = "V131DamagePop"
	number.text = _feel_number_text(damage,kind)
	number.set_meta("damage_kind",kind)
	number.add_theme_font_override("font",UIFontScript.font_for_role(UIFontScript.ROLE_DAMAGE))
	number.add_theme_font_size_override("font_size",30 if kind=="strong" else 24)
	var color := Color("8bffc0") if kind=="heal" else Color("bdc8df") if kind=="blocked" else Color("ffcf65") if kind=="strong" else Color("ffb9ad") if faction=="monster" else Color("fff0b1")
	number.add_theme_color_override("font_color",color)
	number.add_theme_color_override("font_outline_color",Color("241823"))
	number.add_theme_constant_override("outline_size",5)
	var anchor: Vector2 = target.position+target.combat_anchor_local("head") if is_instance_valid(target) else point
	var scale := Vector2.ONE*Presentation.ui_scale(target.unit_id if is_instance_valid(target) else "")
	# Place against the actual current rectangles, including the peak pop scale.
	var lane := 0
	var side := -1.0
	var extent := number.get_minimum_size()*scale*1.42
	while lane<limit:
		side = -1.0 if lane%2==0 else 1.0
		var offset := Vector2(side*42.0,-28.0)/maxf(.1,view.camera_scale)-Vector2(extent.x/2,float(lane/2)*(extent.y+8.0))
		number.position = anchor+offset
		var bounds := Rect2(number.position,extent).grow(5.0/maxf(.1,view.camera_scale))
		var occupied := false
		for slot in number_slots:
			var other: Label = slot.label
			if bounds.intersects(Rect2(other.position,other.get_minimum_size()*other.scale*1.42)): occupied=true; break
		if not occupied: break
		lane += 1
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.effect_root.add_child(number)
	number_slots.append({"label":number,"lane":lane,"anchor":anchor,"target":key,"kind":kind,"total":damage,"count":1,"born":root.combat_time,"priority":priority})
	number_peak=maxi(number_peak,number_slots.size())
	number.pivot_offset = number.get_minimum_size()/2
	var strength := UISettings.combat_effect_strength()
	number.scale = scale*(.72 if strength>0 else 1.0)
	var tween := _create_combat_tween().bind_node(number)
	tween.tween_property(number,"scale",scale*((1.42 if kind=="strong" else 1.28) if strength>0 and not UISettings.reduce_combat_effects else 1.0),_visual_seconds(.065)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(number,"position",number.position+Vector2(side*8,-14),_visual_seconds(.10))
	tween.tween_property(number,"scale",scale,_visual_seconds(.085))
	tween.tween_property(number,"position",number.position+Vector2(side*12,-32),_visual_seconds(.34))
	tween.parallel().tween_property(number,"modulate:a",0.0,_visual_seconds(.34)).set_delay(_visual_seconds(.08))
	tween.tween_callback(number.queue_free)

func _feel_number_text(damage: int, kind: String) -> String:
	return root.continuity.localized("막힘","Block","格挡") if kind=="blocked" else "+%d" % absi(damage) if kind=="heal" else root.continuity.localized("강타 −%d","Heavy −%d","重击 −%d") % damage if kind=="strong" else "−%d" % damage

func _admit_local_stop(attacker: Node, target: Node, strong: bool) -> void:
	var stopped := 0
	for actor in root.monster_units+root.enemy_units:
		if is_instance_valid(actor) and actor.is_alive() and actor.combat_feel!=null and actor.combat_feel.stop_left>0: stopped += 1
	for actor in [target,attacker]:
		if not is_instance_valid(actor) or not actor.is_alive() or actor.get("combat_feel")==null or actor.combat_feel.stop_left>0: continue
		if stopped>=MAX_LOCAL_STOPS: break
		actor.combat_feel.stop(.11 if strong else .07); stopped += 1

func _show_combat_hit_feedback(source_position: Vector2, attacker_id: String, target, damage: int, force_camera_kick: bool, contact_kind: String = "melee", attacker = null, contact_token: String = "") -> void:
	if not is_instance_valid(target) or (contact_token!="" and contact_feedback_tokens.has(contact_token)): return
	contact_number_kind = "strong" if force_camera_kick or damage>=30 else "blocked" if damage<=0 else "normal"
	_feel_contact_target = target
	_effect_contact = {"attacker":attacker_id,"outcome":contact_number_kind,"kind":contact_kind,"source":source_position}
	if combat_feel_enabled and target.get("combat_feel")!=null:
		if damage>0:
			_admit_local_stop(attacker,target,contact_number_kind=="strong")
			target.combat_feel.hit()
			_feel_contact_target = target
		else:
			if contact_token!="": contact_feedback_tokens[contact_token]=true
			_admit_local_stop(attacker,target,false)
			target.combat_feel.hit()
			_spawn_contact_damage_number(target,0,attacker,attacker_id,contact_kind)
			_play_contact_attack_sfx(attacker,attacker_id,contact_kind)
			var material_id := CombatAudioProfileScript.impact_material(target.unit_id)
			_play_profile_event(CombatAudioProfileScript.impact_event(material_id),SFX_SHIELD_BASH,"impact_"+material_id,-10.5,.045,.94,1.07)
			spawn_impact(target.position)
	super._show_combat_hit_feedback(source_position,attacker_id,target,damage,force_camera_kick,contact_kind,attacker,contact_token)
	if damage>0 and skill_presentation!=null:
		skill_presentation.impact(target,contact_number_kind=="strong",contact_kind.begins_with("skill") or contact_kind in ["fireball","flame_zone"])
	if is_instance_valid(target): target._apply_visual_pose()
	_feel_contact_target = null
	_effect_contact = {}
	contact_number_kind = "normal"

func camera_kick(amount: float) -> void:
	if UISettings.reduce_combat_effects or UISettings.combat_effect_strength()==0 or view==null or camera_shake_left>0.0: return
	camera_shake_left = .11; camera_shake_amount = amount*UISettings.combat_effect_strength()

func _tick_map_shake(delta: float) -> void:
	if camera_shake_left<=0.0: return
	# Remove only our last offset, preserving user pan/zoom. No gameplay RNG.
	var center: Vector2 = view.camera_center-camera_shake_offset
	camera_shake_left = maxf(0,camera_shake_left-delta)
	var weight := camera_shake_left/.11 if not UISettings.reduce_combat_effects and UISettings.combat_effect_strength()>0 else 0.0
	var phase := (.11-camera_shake_left)*180.0
	camera_shake_offset = Vector2(sin(phase),cos(phase*1.3))*camera_shake_amount*weight/maxf(.1,view.camera_scale)
	view.set_camera(center+camera_shake_offset,view.camera_scale)
	camera_shake_offset = view.camera_center-center # Preserve clamped edge cameras too.

func _launch_damage_projectile(attacker: Node, target: Node, damage: int, kick: bool, kind: String) -> void:
	if kind=="basic" and _feel_pair(attacker,target):
		attacker.combat_feel.begin_attack(_finish_feel_projectile.bind(attacker,target,damage,kick,kind))
	else:
		if combat_feel_enabled: _play_contact_attack_sfx(attacker,attacker.unit_id,"launch")
		super._launch_damage_projectile(attacker,target,damage,kick,kind)

func _finish_feel_projectile(attacker: Node, target: Node, damage: int, kick: bool, kind: String) -> void:
	if promotions.contracts.swallowed(attacker): return
	if not running or not is_instance_valid(attacker) or not is_instance_valid(target) or not attacker.is_alive() or not target.is_alive(): return
	_play_contact_attack_sfx(attacker,attacker.unit_id,"launch")
	super._launch_damage_projectile(attacker,target,damage,kick,kind)

func _resolve_projectile_damage(attacker_id: int,target_id: int,source: Vector2,unit_id: String,display: String,damage: int,kick: bool,kind: String) -> void:
	if promotions.contracts.swallowed(instance_from_id(attacker_id)) or promotions.contracts.swallowed(instance_from_id(target_id)): return
	super._resolve_projectile_damage(attacker_id,target_id,source,unit_id,display,damage,kick,kind)

func _play_contact_attack_sfx(attacker, attacker_id: String, contact_kind: String) -> void:
	# Launch owns the weapon layer; arrival retains the material/outcome layer.
	if combat_feel_enabled and contact_kind=="projectile": return
	super._play_contact_attack_sfx(attacker,attacker_id,contact_kind)

func issue_command(id: String, point: Vector2 = Vector2.INF, target: Node = null) -> bool:
	if id not in ["rally","focus_attack","emergency_retreat","hold_ground","lure_retreat"] or not running: return false
	if id=="focus_attack" and (not is_instance_valid(target) or target not in root.enemy_units or not target.is_alive()): return false
	reset_command()
	command = id; command_target = target if id=="focus_attack" else null; command_until = root.combat_time+COMMAND_SECONDS
	command_point = map.clamp_to_walkable(point) if point!=Vector2.INF else map.center("recovery_nest" if map.layout.doors.has("recovery_nest") else "throne")
	if id=="emergency_retreat" and point==Vector2.INF:
		# Player-built nests have instance IDs (e.g. recovery_nest_3).
		# Resolve their actual door rather than silently falling back to the throne.
		var nearest := INF
		var origin := Vector2.ZERO
		var alive := 0
		for unit in root.monster_units:
			if unit.is_alive(): origin += unit.position; alive += 1
		origin = origin/maxi(1,alive) if alive>0 else command_point
		for building in map.layout.buildings:
			if building.kind!="recovery_nest" or not map.layout.doors.has(building.id): continue
			var destination: Vector2 = map.center(str(building.id))
			var distance := origin.distance_squared_to(destination)
			if distance<nearest: nearest = distance; command_point = destination
	root.global_directive = Constants.DIRECTIVE_DEFENSE
	if id=="emergency_retreat": root.global_directive = Constants.DIRECTIVE_SURVIVAL
	elif id=="focus_attack": root.global_directive = Constants.DIRECTIVE_ALL_OUT
	for unit in root.monster_units:
		if not unit.is_alive(): continue
		if id=="lure_retreat":
			for enemy in root.enemy_units:
				if enemy.is_alive() and enemy.position.distance_to(unit.position)<220: enemy.mark_threat(unit,4,true)
		if id=="hold_ground": return_home(unit)
	return true

func command_remaining() -> float:
	return maxf(0,command_until-root.combat_time) if running and command!="" else 0.0

func _apply_directive_damage_taken_modifier(target: Node, damage: int) -> int:
	# A short focus order adds offense without removing the defense baseline.
	# The legacy all-out policy's 2.3x incoming penalty is not a command cost.
	if target.faction==Constants.FACTION_MONSTER and command=="focus_attack" and command_remaining()>0:
		return maxi(1,roundi(damage*DEFENSE_DAMAGE_TAKEN_MULTIPLIER))
	return super._apply_directive_damage_taken_modifier(target,damage)

func _record_directive_damage_taken_effect(target: Node, before: int, after: int) -> void:
	if target.faction==Constants.FACTION_MONSTER and command=="focus_attack" and command_remaining()>0:
		root._record_directive_effect_stat("defense_damage_reduced",maxi(0,before-after))
	else: super._record_directive_damage_taken_effect(target,before,after)

func reset_command() -> void:
	command = ""; command_target = null; command_point = Vector2.ZERO; command_until = 0.0
	root.global_directive = Constants.DIRECTIVE_DEFENSE

func finish_combat(win: bool, reason: String) -> void:
	if not running: return
	if telegraphs != null: telegraphs.clear()
	promotions.contracts.dispose()
	if win:
		for unit in root.monster_units: root.v130r_story.bark(root,unit,"victory")
	Ach.finish(self,win)
	reset_command()
	trap_next_hits.clear(); trap_charges.clear()
	if camera_shake_left>0:
		view.set_camera(view.camera_center-camera_shake_offset,view.camera_scale)
		camera_shake_left = 0; camera_shake_offset = Vector2.ZERO
	running = false
	set_pause_state(true,false)
	spec_effects.refund_tolls()
	last_result = {"win":win,"reason":reason,"duration":root.combat_time,"spawned":root.spawned_count,"trap_hits":trap_events.size(),"skills":skill_events.size(),"gold_stolen":root.treasure_gold_stolen_this_battle,"combat_end_hp":GameState.demon_lord_hp,"combat_max_hp":GameState.demon_lord_max_hp,"demon_powers_cast":demon_powers.casts.size(),"demon_power_mana_spent":demon_powers.total_mana_spent}
	if demon_powers != null: demon_powers.clear()
	decoration_bonuses.clear()
	# Restore the campaign graph before existing result/settlement services run.
	# All campaign save flags remain disabled by the isolated preview entry.
	root.graph = original_graph; root.rooms = original_rooms
	view.finish_pending = true
	call_deferred_result(win,reason)

func call_deferred_result(win: bool, reason: String) -> void:
	# View owns the deferred boundary so it is not freed in the physics callback.
	if skill_presentation!=null and skill_presentation.slow_left>0:
		# Settlement time is already frozen. Only the visual tail lasts 400ms.
		skill_presentation.finishing = true
		await view.get_tree().create_timer(skill_presentation.slow_left).timeout
		if not is_instance_valid(view): return
	if skill_presentation!=null: skill_presentation.dispose(); skill_presentation = null
	if combat_effects!=null: combat_effects.dispose()
	if UISettings.is_mobile_input(): _dispose_mobile_cutins()
	root.effect_root.reparent(effects_home,false); root.effect_root.position = Vector2.ZERO
	view.show_battle_result.bind(win,reason).call_deferred()

func dispose_mobile_presentation() -> void:
	# Abandon/retry kills lifetimes as well as tweens. EffectRoot survives screens.
	if telegraphs != null: telegraphs.clear()
	if demon_powers != null: demon_powers.clear()
	decoration_bonuses.clear()
	_dispose_mobile_cutins()
	if is_instance_valid(skill_presentation): skill_presentation.dispose(); skill_presentation = null
	if combat_effects!=null: combat_effects.dispose(); combat_effects = null
	for child in root.effect_root.get_children():
		if not child.is_queued_for_deletion(): child.queue_free()
	number_slots.clear()
	if is_instance_valid(actors): actors.queue_free()
	if is_instance_valid(visuals): visuals.queue_free()

func _dispose_mobile_cutins() -> void:
	skill_cutins.reset()
	if is_instance_valid(skill_cutins.layer): skill_cutins.layer.queue_free()
	skill_cutins.layer = null

func settle_result(win: bool, reason: String) -> void:
	# The map view forwards keys only while in combat. Result dialogue and
	# menus must hand keyboard ownership back to the campaign root.
	root.set_process_input(true)
	super.finish_combat(win,reason)
	AchievementService.record("battle_finished",{"win":win,"slots_full":bool(achievement_state.get("full_house",false)),"food_shortage":int(GameState.food_state.get("last",{}).get("shortfall",0))})
	Ach.settlement(root)

func _auto_skill_condition(unit: Node,id: String) -> bool:
	var condition: Variant=promotions.contracts.auto_condition(unit,id)
	return bool(condition) if condition!=null else super._auto_skill_condition(unit,id)

func try_auto_monster_skill(unit: Node) -> bool:
	if DataRegistry.monster(unit.unit_id).get("instance_id","").begins_with("mon_v130r_"):
		if root.combat_time<float(unit.get_meta("new_auto_next",0)): return false
		unit.set_meta("new_auto_next",root.combat_time+.35)
		for id in skill_slots_for(unit):
			if id=="toll_shakedown": continue
			if monster_skills.cast(unit,str(id),true): return true
		return false
	return super.try_auto_monster_skill(unit)

func _perform_standard_attack(attacker: Node, target: Node, fighting_retreat: bool = false, contact_callback: Callable = Callable()) -> Dictionary:
	if promotions.contracts.swallowed(attacker) or promotions.contracts.rolling(attacker): return {"applied":false}
	var duelist: Node=promotions.duel_target(attacker)
	if duelist!=null and target!=duelist: return {"applied":false}
	var stealth_attack: bool = attacker.unit_id=="under_bed_shadow" and attacker.stealthed()
	attacker.set_meta("feel_basic_stealth",stealth_attack and combat_feel_enabled)
	if stealth_attack and monster_skills.cast(attacker,"peekaboo",true):
		attacker.remove_meta("feel_basic_stealth")
		attacker.attack_cooldown = attacker.effective_attack_interval()
		return {"applied":true}
	attacker.remove_meta("feel_basic_stealth")
	var result := super._perform_standard_attack(attacker,target,fighting_retreat,contact_callback)
	if result.get("queued",false): return result
	if result.get("applied",false):
		monster_skills.on_hit(attacker,target)
		if attacker.faction == Constants.FACTION_MONSTER and command_remaining() > 0 and command == "focus_attack" and target == command_target:
			telegraphs.try_counter(target, "focus_attack")
	duos.hit(attacker,target,result.get("applied",false))
	return result

func _promotion_basic_damage(attacker: Node,target: Node,damage: int) -> int:
	var updated: int = promotions.contracts.basic_damage(attacker,target,damage)
	if demon_powers != null:
		updated = demon_powers.absorb_ally_damage(target, updated)
	return updated

func _defer_standard_melee_contact(attacker: Node, target: Node, damage: int, impact: Dictionary, callback: Callable) -> bool:
	if not _feel_pair(attacker,target): return false
	attacker.combat_feel.begin_attack(_finish_feel_contact.bind(attacker,target,damage,impact,callback))
	return true

func _finish_feel_contact(attacker: Node, target: Node, damage: int, impact: Dictionary, callback: Callable) -> void:
	if promotions.contracts.swallowed(attacker) or promotions.contracts.rolling(attacker): return
	if not running or not is_instance_valid(attacker) or not is_instance_valid(target) or not attacker.is_alive() or not target.is_alive() or not target.is_targetable_by(attacker):
		impact["applied"] = false
		if callback.is_valid(): callback.call(impact)
		return
	# Keep the committed target and original damage computation/cooldown values.
	_resolve_standard_melee_contact(attacker,target,damage,impact,callback)
	monster_skills.on_hit(attacker,target)
	if attacker.faction == Constants.FACTION_MONSTER and command_remaining() > 0 and command == "focus_attack" and target == command_target:
		telegraphs.try_counter(target, "focus_attack")
	duos.hit(attacker,target,true)

func show_counter_banner(enemy: Node) -> void:
	if not is_instance_valid(enemy) or not is_instance_valid(visuals) or not visuals.is_inside_tree():
		return
	var banner := Label.new()
	banner.name = "V150CounterBanner"
	banner.text = telegraphs.localized(telegraphs.catalog.get("counter_banner", {}))
	banner.add_theme_font_override("font", view.TITLE_FONT)
	banner.add_theme_font_size_override("font_size", UISettings.scaled_font_size(22))
	banner.add_theme_color_override("font_color", Color("#ffe066"))
	banner.add_theme_color_override("font_outline_color", Color(0.15, 0.06, 0.0, 1.0))
	banner.add_theme_constant_override("outline_size", 4)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.z_as_relative = false; banner.z_index = 3950
	banner.position = enemy.position + Vector2(-56, -96)
	visuals.add_child(banner)
	var tw := _create_combat_tween()
	tw.tween_property(banner, "position:y", banner.position.y - 28.0, 0.9)
	tw.parallel().tween_property(banner, "modulate:a", 0.0, 0.9)
	tw.tween_callback(func():
		if is_instance_valid(banner): banner.queue_free())
	if is_instance_valid(enemy.sprite):
		enemy.sprite.modulate = Color(1.6, 1.4, 0.7, 1.0)
		var st := _create_combat_tween()
		st.tween_property(enemy.sprite, "modulate", Color.WHITE, 0.35)

func on_unit_downed(unit: Node) -> void:
	promotions.contracts.on_downed(unit)
	if combat_feel_enabled and combat_effects!=null: combat_effects.down(unit)
	if skill_presentation!=null: skill_presentation.last_enemy(unit)
	monster_skills.on_downed(unit)
	if unit.faction=="monster":
		for ally in root.monster_units: root.v130r_story.bark(root,ally,"ally_downed")
	super.on_unit_downed(unit)

func _specialization_after_skill(caster: Node, id: String, victim: Node) -> void:
	spec_effects.after_legacy_skill(caster,id,victim)

func _apply_v122_focus_damage(source: Node, target: Node, damage: int) -> int:
	return roundi(super._apply_v122_focus_damage(source,target,damage)*spec_effects.damage_multiplier(source,target))

func _most_wounded_ally(unit: Node) -> Node:
	if root._monster_ai_behavior(unit.unit_id)=="ally_guard": return spec_effects.guard_ally(unit)
	return super._most_wounded_ally(unit)
