extends "res://tools/tests/V140Stage1Test.gd"

const Traits = preload("res://scripts/systems/monsters/MonsterTraits.gd")
const Damage = preload("res://scripts/combat/DamageService.gd")
var stage2_proof: Dictionary = {}

func run() -> void:
	for flag in ["1", "2", "5", "6", "7", "10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag, true)
	ProjectSettings.set_setting("debug/start_flow14", true)
	await spawn()
	game.set_process(false); game.set_physics_process(false)
	check_trait_catalog()
	await check_choice_flow()
	check_combat_traits()
	await check_rolo_growth()
	await check_trait_roundtrip()
	await check_save_compatibility()
	await release()
	stage2_proof["checks"] = checks; stage2_proof["failures"] = failures
	write_json("res://tmp/v140_stage1/stage2a_checks.json",stage2_proof)
	print("V140_STAGE2A checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_trait_catalog() -> void:
	var ids: Array = []
	expect(Traits.catalog.traits.size()==18,"18 role choices")
	for entry in Traits.catalog.traits:
		expect(not entry.id in ids,"unique ID "+entry.id); ids.append(entry.id)
		for locale in ["ko","en","ja"]:
			expect(not Traits.text(entry,"name",locale).is_empty() and not Traits.text(entry,"description",locale).is_empty(),"localized name and effect "+entry.id+" "+locale)
	for species in ["slime","goblin","spore_healer"]:
		for tier in [3,5,8]:
			var entries := Traits.choices(species,tier)
			expect(entries.size()==2,"two alternatives per role/tier "+species+str(tier))
			expect(entries[0].effects.keys()!=entries[1].effects.keys(),"different uses "+species+str(tier))
		for entry in Traits.catalog.traits:
			var applied := Traits.effects(species,10,[entry.id])
			expect(applied==entry.effects if entry.role==Growth.catalog.species_types[species] else applied=={},"role validity "+species+entry.id)
	expect(Traits.effects("slime",2,["shield_endure","attack_focus","future_trait"])=={},"unknown, wrong role and locked IDs inert")
	expect(Traits.selected("slime",10,["shield_endure","shield_march"]).size()==1,"only one choice per tier applies")
	expect(Growth.validate_optional({"growth_activity_ids":[4]})!="","malformed activity ledger rejected")

func quiet_new_game() -> void:
	game._onboarding_start_new_game("normal")
	game.story_director.cancel_active_scene(); game.onboarding_dialogue_queue.clear()
	game.onboarding_enabled=false; game.tutorial_gate_enabled=false; game.tutorial_manager.active=false
	game.story_feature_enabled=false
	game._set_screen("management",false)

func check_choice_flow() -> void:
	quiet_new_game(); await settle()
	game.set_process(false); game.set_physics_process(false)
	expect(game._pending_trait_choices().is_empty(),"new game has no premature choices")
	for row in [[3,5,"shield_endure"],[5,10,"shield_last_stand"],[8,17,"shield_resist"]]:
		GameState.day=int(row[1])
		var roster: Dictionary=game.monster_roster.slime
		var needed:=0
		for level in range(int(roster.level),int(row[0])): needed+=game._monster_exp_to_next(level)
		roster.exp=needed; game._apply_monster_levelups("slime")
		game._set_screen("management",false); await settle()
		var open: Button=game.ui_layer.find_child("ApprovedCampaign_traits",true,false)
		expect(open!=null and open.find_child("PendingTraitBadge",true,false)!=null,"management milestone indication Lv"+str(row[0]))
		if open==null: continue
		open.pressed.emit(); await settle()
		expect(game.current_screen=="monster" and game.management_scene.monster_ui.active_tab=="traits","milestone opens actual choice screen")
		var choice: Button=game.ui_layer.find_child("TraitChoice_"+str(row[2]),true,false)
		expect(choice!=null and not choice.disabled,"eligible actual choice Lv"+str(row[0]))
		game.ui_layer.find_child("MonsterBackButton",true,false).pressed.emit(); await settle()
		expect(game.current_screen=="management" and not game._pending_trait_choices().is_empty(),"defer retains pending without blocking management")
		open=game.ui_layer.find_child("ApprovedCampaign_traits",true,false); open.pressed.emit(); await settle()
		var gold_before: int=GameState.gold
		game.ui_layer.find_child("TraitChoice_"+str(row[2]),true,false).pressed.emit(); await settle()
		expect(not str(row[2]) in game.monster_roster.slime.get("selected_traits",[]),"preview alone does not apply a trait")
		game.ui_layer.find_child("TraitConfirmButton",true,false).pressed.emit(); await settle()
		expect(str(row[2]) in game.monster_roster.slime.selected_traits and GameState.gold==gold_before,"first actual selection free Lv"+str(row[0]))
		expect(game._pending_trait_choices().is_empty(),"selected milestone clears pending")
	GameState.gold=59
	expect(not game._choose_monster_trait("slime","shield_march") and GameState.gold==59,"respec insufficient funds atomic")
	GameState.gold=200
	expect(game._choose_monster_trait("slime","shield_march") and GameState.gold==140,"respec charges data cost once")
	expect(not game._choose_monster_trait("slime","shield_march") and GameState.gold==140,"same selection no charge")
	expect(game.monster_roster.slime.selected_traits.size()==3 and not "shield_endure" in game.monster_roster.slime.selected_traits,"respec replaces only its tier")
	expect(not game._choose_monster_trait("slime","attack_focus"),"cannot choose another role")
	game.current_screen="combat"
	expect(not game._choose_monster_trait("slime","shield_endure"),"selection disabled during combat")
	game.current_screen="monster"
	game.monster_roster.slime.selected_traits=["shield_endure"]
	var grown: Dictionary=game._scaled_monster_stats("slime")
	game.monster_roster.slime.selected_traits=[]
	var plain: Dictionary=game._scaled_monster_stats("slime")
	expect(grown.max_hp==roundi(plain.max_hp*1.15),"selection flows through real recomputed combat stats")
	# Existing typography sizes are inherited for every new control; no captures.
	for scale in UISettings.TEXT_SCALES:
		UISettings.text_scale=scale
		game._open_trait_choices(); await settle()
		var label: Label=game.ui_layer.find_child("TraitDescription_shield_endure",true,false)
		expect(label!=null and label.autowrap_mode!=TextServer.AUTOWRAP_OFF and label.get_theme_font_size("font_size")>0,"wrapped trait copy at text scale "+str(scale))
	UISettings.text_scale=1.0
	game._set_screen("management",false); await settle()

func actor(species: String, level: int, ids: Array, enemy: bool=false) -> Node:
	var base: Dictionary=DataRegistry.enemy(species).duplicate(true) if enemy else DataRegistry.monster(species).duplicate(true)
	var stats: Dictionary=base if enemy else Growth.stats_at_level(species,base,level,ids)
	var unit=game._create_unit(species,stats,"enemy" if enemy else "monster","barracks")
	unit.set_physics_process(false)
	unit.global_position=Vector2(400,400)
	if enemy: game.enemy_units.append(unit)
	else: game.monster_units.append(unit)
	return unit

func hit(source: Node, target: Node, amount: int) -> int:
	var before: int=target.hp
	var dealt: int=target.receive_damage(amount)
	game.combat_scene._record_damage_contribution(source,target,amount,dealt,before)
	return before-int(target.hp)

func check_combat_traits() -> void:
	game._clear_units()
	var shield=actor("slime",8,["shield_last_stand","shield_counter","shield_resist"])
	# Contradictory IDs are sanitized; test each alternative independently below.
	shield.trait_effects=Traits.effects("slime",8,["shield_last_stand","shield_resist"])
	shield.hp=floori(shield.max_hp*.4)
	expect(shield.receive_damage(100)==85,"low HP incoming reduction actual HP path")
	expect(is_equal_approx(shield._hostile_status_duration(4),3),"hostile control duration reduction")
	shield.trait_effects=Traits.effects("slime",8,["shield_counter"])
	shield.hp=shield.max_hp
	var foe=actor("explorer",1,[],true); foe.max_hp=2000; foe.hp=2000
	var before: int=foe.hp
	var loss:=hit(foe,shield,100)
	expect(before-foe.hp==roundi(loss*.15),"reflection based on actual HP lost")
	shield.duo_barrier=100; before=foe.hp; hit(foe,shield,100)
	expect(foe.hp==before,"fully absorbed damage does not reflect")
	var ally=actor("goblin",8,[])
	shield.trait_effects=Traits.effects("slime",8,["shield_shelter"])
	expect(ally.receive_damage(100)==90,"nearby allied shelter actual damage")
	shield.set_meta("runtime_floor_id","2F")
	expect(ally.receive_damage(100)==100,"shelter cannot cross floors")
	shield.set_meta("runtime_floor_id","1F"); shield.global_position+=Vector2(500,0)
	expect(ally.receive_damage(100)==100,"shelter cannot exceed radius")
	shield.trait_effects={}
	var support=actor("spore_healer",8,["support_heal","support_emergency","support_recovery"])
	ally.down=false
	ally.hp=roundi(ally.max_hp*.3)
	before=ally.hp
	var expected: int=ally.resolved_heal_amount(roundi(support.outgoing_heal_amount(20)*1.25))
	expect(game.combat_scene.royal_support.heal_from(support,ally,20)==expected and ally.hp-before==expected,"healing and emergency trait actual recipient path")
	var no_trait_heal:=roundi(20*Growth.skill_multiplier("spore_healer",8))
	expect(support.outgoing_heal_amount(20)>no_trait_heal,"ordinary healing trait stacks with role growth")
	support.set_skill_cooldown("test",10)
	support._physics_process(1)
	expect(is_equal_approx(support.skill_cooldowns.test,8.85),"actual cooldown recovers 15 percent faster")
	support.trait_effects=Traits.effects("spore_healer",8,["support_guard"])
	ally.hp=ally.max_hp
	var defense: int=ally.effective_def()
	support.global_position+=Vector2(500,0)
	expect(defense-ally.effective_def()==2,"defense aura actual effective_def and radius")
	var durations:=Growth.skill_data({"duration":5.0,"def_bonus":2},Growth.skill_multiplier("spore_healer",8),Traits.effects("spore_healer",8,["support_duration"]))
	expect(is_equal_approx(durations.duration,5*1.21*1.2) and is_equal_approx(durations.def_bonus,2*1.21),"duration trait affects duration without enlarging other effects")
	var focus=actor("goblin",8,["attack_focus"])
	var initial:=Damage.compute(focus,foe)
	hit(focus,foe,20); expect(Damage.compute(focus,foe)==initial,"focus needs two actual contacts")
	hit(focus,foe,20); expect(Damage.compute(focus,foe)==roundi(initial*1.15),"focus third hit multiplier, preview compute does not count hits")
	var other=actor("explorer",1,[],true); other.max_hp=2000; other.hp=2000
	hit(focus,other,20); expect(Damage.compute(focus,foe)==initial,"switching enemy resets focus")
	focus.trait_effects=Traits.effects("goblin",8,["attack_sweep"])
	var far=actor("explorer",1,[],true); far.hp=2000; far.max_hp=2000; far.global_position+=Vector2(500,0)
	var cross_floor=actor("explorer",1,[],true); cross_floor.hp=2000; cross_floor.max_hp=2000; cross_floor.set_meta("runtime_floor_id","2F")
	before=other.hp; hit(focus,foe,100)
	expect(other.hp==before-20 and far.hp==2000 and cross_floor.hp==2000,"splash actual neighboring HP, no recursion, range/floor limited")
	focus.trait_effects=Traits.effects("goblin",8,["attack_boss"])
	var boss_id: String=DataRegistry.enemies.keys().filter(func(id): return bool(DataRegistry.enemies[id].get("boss",false)))[0]
	var boss=actor(boss_id,1,[],true)
	expect(is_equal_approx(Traits.damage_multiplier(focus,boss),1.15) and is_equal_approx(Traits.damage_multiplier(focus,foe),1),"boss hunter distinguishes bosses")
	foe.unit_id="official_hero_leon"
	expect(is_equal_approx(Traits.damage_multiplier(focus,foe),1.15),"legacy named boss without explicit flag also receives boss multiplier")
	foe.unit_id="explorer"
	focus.trait_effects=Traits.effects("goblin",8,["attack_finish"])
	foe.hp=roundi(foe.max_hp*.35)
	expect(is_equal_approx(Traits.damage_multiplier(focus,foe),1.2),"finisher low target threshold inclusive")
	expect(game.combat_scene._growth_trait_damage(focus,foe,52)==62,"fixed-damage fireball uses conditional traits too")
	# The branch-map skills have a separate contact path and no shared-stat event.
	var native=preload("res://scripts/combat/V130RMonsterSkills.gd").new()
	native.battle_ref=weakref(game.combat_scene)
	var native_victim=preload("res://scripts/units/ApprovedBattleUnit.gd").new()
	game.unit_root.add_child(native_victim)
	native_victim.setup("explorer",DataRegistry.enemy("explorer"),"enemy","barracks")
	native_victim.set_physics_process(false)
	native_victim.max_hp=2000; native_victim.hp=2000
	native_victim.global_position=foe.global_position
	game.enemy_units.append(native_victim)
	focus.trait_effects=Traits.effects("goblin",8,["attack_sweep"])
	other.global_position=foe.global_position
	before=other.hp
	var direct: int=native.deal(focus,native_victim,1.0)
	expect(other.hp==before-roundi(direct*.2),"native branch skill contacts also trigger splash once")
	for row in [["slime","shield_endure","max_hp",1.15],["slime","shield_march","move_speed",1.15],["goblin","attack_reach","attack_range",1.2],["goblin","attack_chase","move_speed",1.2],["spore_healer","support_mobile","move_speed",1.2]]:
		var base:=Growth.stats_at_level(row[0],DataRegistry.monster(row[0]),8)
		var selected:=Growth.stats_at_level(row[0],DataRegistry.monster(row[0]),8,[row[1]])
		expect(is_equal_approx(float(selected[row[2]]),roundi(float(base[row[2]])*row[3]) if row[2]=="max_hp" else float(base[row[2]])*row[3]),"derived stat "+row[1])
	game._clear_units()

func check_rolo_growth() -> void:
	game._init_roster(); game._unlock_kobold_scout_commander()
	game.battle_deployed_ids.assign(["slime","goblin","imp"]); game.battle_deployment_captured=true
	GameState.difficulty="normal"; GameState.day=4
	var expedition: Dictionary=game._grant_rolo_activity_exp("expedition","test_raid")
	expect(expedition.ordinary_exp==60 and game.monster_roster.kobold_scout.level==2,"expedition grants real EXP and levels")
	expect(game._grant_rolo_activity_exp("expedition","test_raid").is_empty(),"same completed expedition cannot pay twice")
	var daily: Array=[]
	for row in [[5,3,3,2],[10,4,4,3],[17,6,6,5],[30,10,10,9]]:
		GameState.day=row[0]
		for i in range(3): game.monster_roster[game.battle_deployed_ids[i]].level=row[i+1]
		game.battle_earned_shared_exp=54
		var result: Dictionary=game._grant_rolo_activity_exp("support",str(GameState.day))
		expect(result.ordinary_exp==54 and result.deployed_mean-float(result.level_after)<2,"normal Rolo gap below2 day"+str(row[0]))
		expect(game._grant_rolo_activity_exp("support",str(GameState.day)).is_empty(),"same support day cannot pay twice")
		daily.append(result.merged({"day":row[0]}))
	stage2_proof["rolo_dates"]=daily
	game.monster_roster.kobold_scout.level=1; game.monster_roster.kobold_scout.exp=0
	GameState.difficulty="easy"
	var easy: Dictionary=game._grant_rolo_activity_exp("expedition","easy_test")
	expect(easy.ordinary_exp==75,"Rolo easy experience uses growth multiplier")
	GameState.difficulty="normal"; GameState.day=20
	game._capture_battle_growth_start(); game.battle_earned_shared_exp=40
	var before: Dictionary=game.monster_roster.kobold_scout.duplicate(true)
	game._commit_or_rollback_battle_progress(false)
	expect(game.monster_roster.kobold_scout==before,"failed battle awards no support growth")
	game._capture_battle_growth_start(); game.battle_earned_shared_exp=40
	game.battle_deployed_ids.assign(["slime","goblin","imp"]); game.battle_deployment_captured=true
	game._commit_or_rollback_battle_progress(true)
	expect("support:20" in game.monster_roster.kobold_scout.growth_activity_ids,"actual victory settlement grants support once")
	# Real expedition transaction hook, with existing mission eligibility.
	GameState.day=4; GameState.gold=1000; GameState.food=1000; GameState.mana=1000
	game.completed_raids.clear(); game.raid_selected_mission_id="d04_signpost_flip"
	game.raid_selected_monster_ids.assign(["slime","goblin"])
	var mission: Dictionary=DataRegistry.raid_mission(game.raid_selected_mission_id)
	stage2_proof["raid_mission"]=game.raid_selected_mission_id
	stage2_proof["raid_block_reason"]=game._raid_launch_block_reason()
	expect(game._raid_launch_block_reason()=="","real expedition fixture eligible")
	game._commit_selected_raid(); await settle()
	if game._raid_fixed_captain_id(mission)=="kobold_scout":
		expect("expedition:"+str(game.raid_selected_mission_id) in game.monster_roster.kobold_scout.growth_activity_ids,"actual expedition transaction grants captain growth")
	else: expect(false,"fixture uses Rolo captain")

func check_trait_roundtrip() -> void:
	var ledger: Array=game.monster_roster.kobold_scout.growth_activity_ids.duplicate()
	quiet_new_game(); GameState.day=2; GameState.player_name="Stage2A"
	game._unlock_kobold_scout_commander(); game.monster_roster.kobold_scout.growth_activity_ids=ledger.duplicate()
	game._set_screen("management",false); await settle()
	game.monster_roster.slime.level=8
	game._open_trait_choices(); await settle()
	for trait_id in ["shield_march","shield_counter","shield_resist"]: expect(game._choose_monster_trait("slime",trait_id),"select before save "+trait_id)
	var before_gold: int=GameState.gold
	expect(game._choose_monster_trait("slime","shield_endure") and GameState.gold==before_gold-60,"respec before save")
	var saved_gold: int=GameState.gold
	game._set_screen("management",false); await settle()
	expect(GameState.gold==saved_gold,"returning to map retains paid respec cost")
	var expected: Dictionary=game._scaled_monster_stats("slime")
	use_paths("user://stage2a_roundtrip/"); game.campaign_save_enabled=true
	game._schedule_campaign_autosave("management")
	var saved: bool=game._flush_campaign_autosave()
	expect(saved,"traits save writes six compatible formats: "+game.campaign_save_error)
	game.campaign_save_enabled=false
	if not saved: return
	var files: Array=[]
	for version in range(1,7):
		var source: String="user://stage2a_roundtrip/campaign_save_v%d.json"%version
		var value: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(source))
		expect(not JSON.stringify(value).contains('"trait_effects"'),"derived trait effects not saved anywhere v"+str(version))
		files.append(source)
	await release()
	for version in range(1,7):
		await spawn()
		var folder: String="user://stage2a_reload/v%d/"%version
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		DirAccess.copy_absolute(ProjectSettings.globalize_path(files[version-1]),ProjectSettings.globalize_path(folder+"campaign_save_v%d.json"%version))
		use_paths(folder)
		expect(game.campaign_save_status=="valid","selected traits inspect v"+str(version)+game.campaign_save_error)
		game._continue_campaign_save(); await settle()
		expect(game.current_screen=="management" and game.monster_roster.slime.selected_traits==["shield_counter","shield_resist","shield_endure"],"respecced IDs survive continue v"+str(version))
		expect(GameState.gold==saved_gold,"paid respec cost survives continue v"+str(version))
		expect(game._scaled_monster_stats("slime").max_hp==expected.max_hp,"derived traits recomputed after reload v"+str(version))
		expect(game.monster_roster.kobold_scout.growth_activity_ids==ledger and game._grant_rolo_activity_exp("support","20").is_empty(),"activity ledger survives reload and prevents duplicate rewards")
		await release()
	await spawn()

func strip_new_fields(value) -> void:
	if value is Dictionary:
		for key in ["nickname","personal_record","selected_traits","difficulty_lowered_history","battle_experience","growth_activity_ids"]: value.erase(key)
		for child in value.values(): strip_new_fields(child)
	elif value is Array:
		for child in value: strip_new_fields(child)
