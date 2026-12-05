extends "res://tools/tests/V140Stage2BTest.gd"
const Bond = preload("res://scripts/systems/monsters/MonsterBond.gd")
var bond_proof: Dictionary = {}

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn(); game.set_process(false); game.set_physics_process(false)
	check_bond_catalog()
	await check_names()
	await check_current_map_battle()
	await check_result_memories()
	check_care()
	await check_combat_effects()
	await check_defeat_records()
	await check_records()
	await check_bond_save()
	await check_bond_typography()
	await check_save_compatibility()
	expect(game.bond_care_state.is_empty(),"old saves have no fabricated care usage")
	await check_v141_features()
	await release()
	bond_proof["checks"]=checks; bond_proof["failures"]=failures
	write_json("res://tmp/v140_stage1/stage3_checks.json",bond_proof)
	print("V140_STAGE3 checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)

func check_bond_catalog() -> void:
	var existing=preload("res://tools/tests/Update4ContractMonsterPresentationPhase30Test.gd").new()
	existing._test_bond_events_and_codex() # Pure existing logic only; never invokes its capture methods.
	expect(not existing.failed and existing.assertion_count==16,"existing Phase30 sixteen bond/codex assertions")
	existing.free()
	expect(Bond.catalog.personalities.size()==24,"personality fallbacks cover every species")
	expect(Bond.memories.size()==20,"twenty missing fourth-rank recollections")
	for id in DataRegistry.monsters:
		for locale in ["ko","en","ja"]: expect(not Bond.personality(id,locale).is_empty(),"personality "+id+locale)
		var fourth := DataRegistry.memory_entry("bond_%s_rank_4"%id)
		expect(not fourth.is_empty() and fourth.monster_id==id,"all species have rank-four memory "+id)
	for memory_id in Bond.memories:
		var entry: Dictionary=Bond.memories[memory_id]
		for locale in ["ko","en","ja"]:
			for key in ["title","summary","quote"]:
				expect(entry[key].has(locale) and not str(entry[key][locale]).is_empty(),"memory locale "+memory_id+key+locale)
				expect(str(entry[key][locale]).length()<={"title":48,"summary":180,"quote":84}[key],"bounded recollection "+memory_id+key+locale)
		for key in ["title","summary","quote"]: expect(str(entry[key].ko).length()<={"title":12,"summary":62,"quote":39}[key],"original memory length "+memory_id+key)
	for key in Bond.catalog.text:
		for locale in ["ko","en","ja"]: expect(Bond.catalog.text[key].has(locale),"bond copy locale "+key+locale)
	for species in DataRegistry.monsters:
		for action in Bond.catalog.care.actions:
			for locale in ["ko","en","zh_CN"]:
				LanguageSettings.set_locale(locale,false)
				var cue:=Bond.care_cue(game,species,action)
				expect(not cue.is_empty() and not str(cue.text).is_empty(),"v141 reaction bark "+species+action+locale)
	expect(Bond.reactions.size()==24,"v141 care reactions cover all 24 species")
	for species in Bond.reactions:
		for trg in ["care_pet","care_talk","care_snack","endure"]:
			expect(Bond.reactions[species].has(trg),"v141 reaction trigger "+species+":"+trg)
			for locale in ["ko","en","ja","zh_CN"]:
				var txt := str(Bond.reactions[species][trg].get(locale,""))
				var cap := 72 if locale=="en" else 34
				expect(txt!="" and txt.length()<=cap,"v141 reaction length "+species+":"+trg+":"+locale)
	LanguageSettings.set_locale("ko",false)

func open_monster(id: String, tab: String = "care") -> void:
	game.management_scene.monster_ui.inspected_id=id
	game.management_scene.monster_ui.active_tab=tab
	game.selected_monster_id=id
	game._set_screen("monster",false)

func check_names() -> void:
	quiet_new_game(); GameState.day=4
	var fallback: String=game._monster_companion_name("slime")
	expect(fallback==str(DataRegistry.monster("slime").display_name),"empty nickname defaults to species name")
	for pair in [["  말랑 벽  ","말랑 벽"],["abcdefghijk","abcdef"],["スライムさんです","スライムさん"],[" \n\t ",""],["<>@#/\\\"😀",""]]:
		expect(Bond.nickname(pair[0])==pair[1],"nickname sanitizer "+str(pair))
	open_monster("slime","records"); await settle()
	var input: LineEdit=game.ui_layer.find_child("MonsterNicknameInput",true,false)
	input.text="말랑이"; game.ui_layer.find_child("MonsterNicknameSave",true,false).pressed.emit(); await settle()
	expect(game.monster_roster.slime.nickname=="말랑이" and game.ui_layer.find_child("MonsterName",true,false).text=="말랑이","input persists and management name uses nickname")
	var roster_names: Array=game.ui_layer.find_child("MonsterRosterScroll",true,false).find_children("*","Label",true,false)
	expect(roster_names.any(func(label): return label.text=="말랑이"),"list uses nickname")
	expect(game._companion_speaker_name("CHR_PUDDING","푸딩")=="말랑이","dialogue speaker nickname resolver")
	game.v130r_story.memory(game,"slime","bond_slime_rank_1") # Locked memory does not open.
	game.monster_roster.slime.unlocked_memory_ids=["bond_slime_rank_1"]
	game.v130r_story.memory(game,"slime","bond_slime_rank_1"); await settle()
	var saw_speaker:=false
	for index in range(80):
		if game.current_screen!="dialogue": break
		var speaker: Label=game.ui_layer.find_child("DialogueSpeakerLabel",true,false)
		if speaker!=null and speaker.text=="말랑이": saw_speaker=true
		game._onboarding_advance_dialogue(); await settle()
	expect(saw_speaker,"authored dialogue presenter renders nickname")
	game._clear_units(); game.current_screen="combat"
	var unit=game._create_unit("slime",game._monster_combat_stats("slime"),"monster","barracks")
	game.monster_units.append(unit); unit.set_physics_process(false)
	expect(unit.display_name=="말랑이" and unit.name_label.text=="말랑이","battle label uses nickname")
	game.last_growth_summary=[{"monster_id":"slime","bond_before":24,"bond_after":26,"bond_gain":2}]
	game.result_summary={"win":true}; game._set_screen("result",false); await settle()
	expect(game.ui_layer.find_child("ResultName_slime",true,false).text=="말랑이","result uses nickname")
	open_monster("slime","records"); expect(game._set_monster_nickname("slime","  "),"clear nickname accepted")
	expect(game._monster_companion_name("slime")==fallback,"blank restores existing species identity")
	game._clear_units()

func check_result_memories() -> void:
	quiet_new_game(); GameState.day=6
	var ids: Array=["slime","goblin","imp","spore_healer","stone_sentinel"]
	game.last_growth_summary=[]
	for id in ids:
		game.monster_roster[id]={"level":2,"exp":0,"bond":24,"room":"barracks","unlocked_memory_ids":[]}
		var gain: Dictionary=game._grant_monster_bond(id,1)
		game.last_growth_summary.append({"monster_id":id,"bond_before":24,"bond_after":25,"bond_gain":1,"unlocked_memory_id":gain.unlocked_memory_id})
	game.result_summary={"win":true}; game._set_screen("result",false); await settle()
	expect(game.ui_layer.find_children("ResultBondCard_*","PanelContainer",true,false).size()==3,"bond bundles to three cards")
	expect(game.ui_layer.find_child("ResultBondRank_slime",true,false)!=null,"rank/title increase shown")
	game.ui_layer.find_child("ResultMoreBonds",true,false).pressed.emit(); await settle()
	expect(game.ui_layer.find_children("ResultBondCard_*","PanelContainer",true,false).size()==5,"all bond cards expandable")
	var day_before: int=GameState.day
	game.ui_layer.find_child("ResultMemory_slime_*",true,false).pressed.emit(); await settle()
	expect(game.current_screen=="dialogue" and game.onboarding_dialogue_return_screen=="result","view-now opens authored memory with result return")
	await finish_memory()
	expect(game.current_screen=="result" and GameState.day==day_before and game.last_growth_summary.size()==5,"memory finishes on unchanged result")
	for id in DataRegistry.monsters:
		game.monster_roster[id]={"level":3,"exp":0,"bond":99,"room":"barracks","unlocked_memory_ids":[]}
		var gain: Dictionary=game._grant_monster_bond(id,1)
		var fourth: String="bond_%s_rank_4"%id
		expect(game.monster_roster[id].unlocked_memory_ids.has(fourth),"rank-four unlock including old rank-three custom map "+id)
		expect(gain.unlocked_memory_id==fourth,"highest memory selected "+id)
		game.current_screen="result"
		expect(game._open_result_memory(id,fourth),"rank-four text opens "+id)
		await finish_memory()
		expect(game.current_screen=="result","rank-four returns "+id)
	# Revived six update4 events preserve all previous numeric conditions.
	for id in ["spider_tailor","bat_courier"]:
		game.update4_profile={}; game.monster_roster[id].bond=29; game.monster_roster[id].unlocked_memory_ids=[]
		for threshold in [30,55,80]:
			game._grant_monster_bond(id,threshold-int(game.monster_roster[id].bond))
			expect(game.update4_profile.update4_bond_events_seen.size()==[30,55,80].find(threshold)+1,"event service unlock threshold "+id+str(threshold))
		var before: int=game.monster_roster[id].unlocked_memory_ids.size()
		game._grant_monster_bond(id,0)
		expect(game.monster_roster[id].unlocked_memory_ids.size()==before,"events never award duplicate memories")
		open_monster(id,"memory"); await settle()
		expect(game.ui_layer.find_child("MemoryLocked1",true,false)==null and game.ui_layer.find_child("MemoryLocked2",true,false)==null and game.ui_layer.find_child("MemoryLocked3",true,false)==null,"authored event memories no longer shown as locked "+id)
		expect(game.ui_layer.find_child("MemoryLocked4",true,false)!=null,"rank-four memory remains locked until bond one hundred "+id)

func check_current_map_battle() -> void:
	quiet_new_game(); GameState.day=4
	var original_controller=game.combat_scene
	LanguageSettings.set_locale("en",false)
	game.monster_roster.slime.nickname="슬라임" # A dictionary word must remain literal user input.
	game.monster_roster.slime.bond=100
	game._grant_monster_bond("slime",0)
	game._set_screen("management",false); await settle()
	var view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	view.set_physics_process(false)
	var member: Dictionary=view.monster_ui.members.mon_core_pudding
	expect(member.display_name=="슬라임","current placement roster uses literal nickname")
	view.monster_ui.set_mode("place"); view.monster_ui.auto_place()
	var roster_labels: Array=view.monster_ui.cards.mon_core_pudding.find_children("*","Label",true,false)
	expect(roster_labels.any(func(label): return label.text=="슬라임" and label.auto_translate_mode==Node.AUTO_TRANSLATE_MODE_DISABLED),"current map roster does not translate a user nickname")
	view.battle=load("res://scripts/game/ApprovedBattleController.gd").new()
	view.battle.begin(view); view.show_battle_controls()
	game.combat_paused=true
	for unit in game.monster_units: unit.set_physics_process(false)
	var units: Array=game.monster_units.filter(func(unit): return unit.unit_id=="slime")
	expect(units.size()==1,"actual map adapter spawns named companion")
	if units.is_empty(): return
	var unit=units[0]
	expect(unit.display_name=="슬라임" and unit.name_label.text.begins_with("슬라임") and unit.name_label.auto_translate_mode==Node.AUTO_TRANSLATE_MODE_DISABLED,"actual map battle name preserves nickname")
	unit.health.sync(0)
	expect(unit.health.shield_clip.visible and unit.bond_combat.barrier>0,"actual map health bar shows bond shield")
	unit.receive_damage(100)
	unit.hp=10; unit.receive_damage(10000)
	expect(unit.hp==1 and game.battle_contribution_stats.slime.bond_endure==1,"actual map combat triggers family effect once")
	view.battle.finish_combat(true,"Stage3 current map settlement")
	await settle(); await settle()
	expect(game.current_screen=="result","actual map effect settles to current results")
	var rows: Array=game.last_growth_summary.filter(func(row): return str(row.monster_id)=="slime")
	expect(not rows.is_empty() and rows[0].bond_effects.bond_endure==1,"actual map effect included in result statistics")
	expect(game.ui_layer.find_child("ResultBondEffect_slime_bond_endure",true,false)!=null,"bond cap still shows actual effect on result card")
	expect(game.ui_layer.find_child("ResultName_slime",true,false).text=="슬라임","result preserves literal nickname under English locale")
	game.combat_scene=original_controller # Following kernel cases deliberately use legacy Unit fixtures.
	LanguageSettings.set_locale("ko",false)

func finish_memory() -> void:
	for index in range(100):
		if game.current_screen!="dialogue": return
		game._onboarding_advance_dialogue(); await settle()
	expect(false,"memory dialogue terminated")

func check_care() -> void:
	quiet_new_game(); GameState.day=4; GameState.food=0
	expect(not game._care_for_monster("slime","snack").ok and game.bond_care_state.is_empty(),"insufficient food spends no usage")
	expect(not game._care_for_monster("slime","bad_action").ok,"unknown care rejected")
	GameState.food=2
	var base_stats: Dictionary=game._monster_combat_stats("slime")
	var response: Dictionary=game._care_for_monster("slime","snack")
	expect(response.ok and response.gain==4 and response.buff_applied and GameState.food==1 and response.source_id==Bond.care_cue(game,"slime","snack").id,"snack grants +4 bond, +8% buff, and consumes 1 food")
	var buffed_stats: Dictionary=game._monster_combat_stats("slime")
	expect(buffed_stats.max_hp==roundi(float(base_stats.max_hp)*1.08) and buffed_stats.atk==roundi(float(base_stats.atk)*1.08),"snack buff increases combat max_hp and atk by 8%")
	Bond.settle_records(game,false)
	expect(game.monster_roster.slime.has("care_battle_buff"),"defeat retains snack battle buff for retry")
	Bond.settle_records(game,true)
	expect(not game.monster_roster.slime.has("care_battle_buff"),"victory clears snack battle buff")
	expect(game._care_for_monster("goblin","pet").ok and game.monster_roster.goblin.bond==2 and not game._care_for_monster("imp","talk").ok,"two-per-day cap shared by whole roster with +2 pet")
	game.current_screen="result"; GameState.day=5
	expect(not game._care_for_monster("slime","talk").ok,"care unavailable on result")
	game.current_screen="monster"; game.result_trait_return=true
	expect(not game._care_for_monster("slime","talk").ok,"result detour cannot spend next care")
	game.result_trait_return=false
	game.records_companion_return=true; game.records_return_screen="result"
	expect(not game._care_for_monster("slime","talk").ok,"records detour from result is not a management care phase")
	game.records_companion_return=false; game.records_return_screen="management"
	expect(game._care_for_monster("slime","talk").ok and game.bond_care_state.used==1,"new day resets global cap")
	for difficulty in ["normal","easy"]:
		game.monster_roster.slime.bond=0; game.monster_roster.slime.personal_record={}; game.bond_care_state={}
		GameState.difficulty=difficulty; game.current_screen="management"
		for day in range(1,6):
			GameState.day=day
			for repeat in range(2): expect(game._care_for_monster("slime","talk").ok,"optional care daily "+difficulty+str(day))
		var expected_total := 20 if difficulty=="normal" else 30
		expect(game.monster_roster.slime.bond==expected_total,"v141 integer care bond accumulates "+difficulty)
		bond_proof["care_5_"+difficulty]=game.monster_roster.slime.bond
	GameState.difficulty="normal"

func bonded_actor(rank: int) -> Node:
	game.monster_roster.slime.bond=rank*25
	var unit=game._create_unit("slime",game._monster_combat_stats("slime"),"monster","barracks")
	unit.set_physics_process(false); game.monster_units.append(unit)
	return unit

func check_combat_effects() -> void:
	quiet_new_game(); game._clear_units(); game.current_screen="combat"; GameState.day=5
	for rank in range(5):
		game._reset_battle_contribution_stats()
		var unit=bonded_actor(rank)
		var hp: int=unit.hp
		unit.receive_damage(100)
		var expected_barrier: int=roundi(unit.max_hp*0.08) if rank>=1 else 0
		var expected_first: int=25 if rank>=2 else 0
		expect(unit.hp==hp-100+expected_barrier+expected_first,"actual bond barrier/first-hit math rank "+str(rank))
		expect(int(game.battle_contribution_stats.slime.get("bond_barrier_absorbed",0))==expected_barrier,"measured shield absorption rank "+str(rank))
		unit.receive_damage(10)
		expect(int(game.battle_contribution_stats.slime.get("bond_first_guard",0))==expected_first,"first-hit guard only once")
		if rank>=3:
			unit.hp=10
			unit.receive_damage(1000)
			expect(unit.hp==1 and not unit.down and unit.bond_combat.endure_used,"family endures fatal hit at low HP")
			expect(game.battle_contribution_stats.slime.bond_endure==1,"endurance recorded once")
			if rank==4: expect(game.battle_contribution_stats.slime.bond_rally_healing==roundi(unit.max_hp*0.12),"rank-four actual crisis heal measured")
			unit.receive_damage(1000)
			expect(unit.down and game.battle_contribution_stats.slime.bond_endure==1,"second fatal hit downs normally without permanent loss")
		game._clear_units()
	game.current_screen="combat"; var high=bonded_actor(3)
	high.receive_damage(100000)
	expect(high.down and not high.bond_combat.endure_used,"endurance requires pre-hit HP at or below thirty percent")
	game._clear_units()
	var fresh=bonded_actor(3)
	expect(not fresh.bond_combat.endure_used,"fresh combat body resets per-battle guards")
	game._clear_units(); await settle()

func check_defeat_records() -> void:
	quiet_new_game(); GameState.day=4; game.current_screen="combat"
	game.monster_roster.slime.bond=75
	game._capture_battle_growth_start()
	var unit=bonded_actor(3)
	unit.receive_damage(100); unit.hp=10; unit.receive_damage(1000)
	game._record_monster_contribution("slime","finishing_blows",2)
	game.combat_scene.finish_combat(false,"Stage3 defeat statistics")
	await settle()
	expect(game.current_screen=="result" and game.result_summary.bond_effects.slime.bond_endure==1,"defeat result retains measured bond effects")
	expect(game.ui_layer.find_child("ResultBondEffect_slime_bond_endure",true,false)!=null,"defeat effect visible despite growth rollback")
	expect(game.monster_roster.slime.personal_record.kills==2 and game.monster_roster.slime.bond==75,"defeat keeps personal record while rolling back bond growth")
	game._clear_units()

func check_records() -> void:
	quiet_new_game(); GameState.day=4; game.current_screen="combat"
	expect(game.monster_roster.slime.personal_record.joined_day==1,"new-game join day records actual recruitment")
	game.monster_roster.slime.personal_record={}
	game._capture_battle_growth_start(); game.battle_mvp_id="slime"
	for pair in [["damage_dealt",120],["finishing_blows",3],["blocked_damage",40],["effective_healing",22]]: game._record_monster_contribution("slime",pair[0],pair[1])
	Bond.settle_records(game,true)
	var record: Dictionary=game.monster_roster.slime.personal_record
	expect(record.days_together==1 and record.kills==3 and record.blocked_damage==40 and record.healing==22 and record.mvp_count==1,"personal metrics accumulate real measurements")
	expect(not record.has("joined_day") and record.best.damage.value==120 and record.best.damage.day==4,"old records do not invent join day; best stores measured day")
	Bond.settle_records(game,true); expect(record.kills==3,"duplicate result does not double-count")
	GameState.day=5; game._capture_battle_growth_start(); game.battle_mvp_id=""
	game._record_monster_contribution("slime","finishing_blows",1)
	Bond.settle_records(game,true)
	expect(record.days_together==2 and record.kills==4 and record.mvp_count==1 and record.best.damage.value==120,"later record preserves best while adding totals")
	GameState.day=6; game._capture_battle_growth_start()
	game._record_monster_contribution("slime","finishing_blows",2)
	Bond.settle_records(game,false)
	expect(record.days_together==3 and record.kills==6,"defeat retains actual personal records without granting growth")
	game._capture_battle_growth_start(); game._record_monster_contribution("slime","finishing_blows",1)
	Bond.settle_records(game,true)
	expect(record.days_together==3 and record.kills==7,"retry adds its measurements without adding another day")
	open_monster("slime","records"); await settle()
	var count: Label=game.ui_layer.find_child("PersonalRecordValue_kills",true,false)
	expect(count!=null and count.text=="7" and count.horizontal_alignment==HORIZONTAL_ALIGNMENT_RIGHT,"records value column renders cumulative metrics right-aligned")
	expect(game.ui_layer.find_child("PersonalRecord_kills",true,false).text==Bond.text("kills"),"records label column retains metric name")
	game.monster_roster.goblin.personal_record={}; open_monster("goblin","records"); await settle()
	expect(game.ui_layer.find_child("PersonalRecordEmpty",true,false)!=null,"legacy companion starts with no records")
	bond_proof["record_sample"]=record.duplicate(true)
	GameState.day=12; game.campaign_chapter_two_started=true
	GameState.gold=10000; GameState.mana=10000; GameState.infamy=10000
	game.monster_roster.slime.level=5; game.monster_roster.slime.bond=100
	open_monster("slime","promotion")
	expect(game._promote_monster("slime","slime_gate_bulwark") and game.monster_roster.slime.personal_record.promotion_day==12,"actual promotion records current day")
	var skip: Button=game.ui_layer.find_child("PromotionSkipButton",true,false)
	if skip!=null: skip.pressed.emit()

func check_bond_save() -> void:
	quiet_new_game(); GameState.day=4; GameState.player_name="Stage3"
	open_monster("slime","care"); game._set_monster_nickname("slime","말랑이")
	game.monster_roster.slime.personal_record={"days_together":2,"kills":4,"blocked_damage":40,"healing":22,"mvp_count":1,"joined_day":1,"promotion_day":3,"best":{"damage":{"value":120,"day":4}}}
	game._care_for_monster("slime","talk")
	var records: Dictionary=game.monster_roster.slime.personal_record.duplicate(true)
	var care: Dictionary=game.bond_care_state.duplicate(true)
	game.monster_roster.slime.bond=24; game._grant_monster_bond("slime",1)
	game.monster_roster["spider_tailor"]={"level":1,"exp":0,"bond":29,"room":"barracks","unlocked_memory_ids":[]}
	game._grant_monster_bond("spider_tailor",1)
	game.campaign_profile["unlocked_memory_ids"]=["unrelated_legacy_memory"]
	game.last_growth_summary=[{"monster_id":"slime","bond_before":24,"bond_after":25,"bond_gain":1,"unlocked_memory_id":"bond_slime_rank_1"}]
	game.result_summary={"win":true}; game._set_screen("result",false)
	expect(game._open_result_memory("slime","bond_slime_rank_1"),"save enters live memory from result")
	use_paths("user://stage3_save/"); game.campaign_save_enabled=true
	game._schedule_campaign_autosave("dialogue")
	expect(game._flush_campaign_autosave(),"bond fields and dialogue return save "+game.campaign_save_error)
	game.campaign_save_enabled=false
	for version in range(1,7):
		var text:=FileAccess.get_file_as_string("user://stage3_save/campaign_save_v%d.json"%version)
		expect(text.contains('"bond_care_state"') and text.contains('"nickname"') and text.contains('"care_bond_fraction"'),"optional bond fields written format "+str(version))
	await release(); await spawn(); use_paths("user://stage3_save/")
	game._continue_campaign_save(); await settle()
	expect(game.monster_roster.slime.nickname=="말랑이","nickname reload")
	expect(game.update4_profile.update4_bond_events_seen.has("silky_cloak_hem") and game.monster_roster.spider_tailor.unlocked_memory_ids.has("memory_silky_cloak_hem"),"revived event profile and companion memory survive reload")
	expect(game.update4_profile.unlocked_memory_ids.has("unrelated_legacy_memory") and game.update4_profile.unlocked_memory_ids.has("memory_silky_cloak_hem"),"shared profile keeps old and new memories together")
	expect(JSON.parse_string(JSON.stringify(game.monster_roster.slime.personal_record))==JSON.parse_string(JSON.stringify(records)),"personal counters, dates, best and fraction reload")
	expect(JSON.parse_string(JSON.stringify(game.bond_care_state))==JSON.parse_string(JSON.stringify(care)),"global daily usage reload")
	expect(game.current_screen=="dialogue" and game.onboarding_dialogue_return_screen=="result","memory replay restores return target")
	await finish_memory(); expect(game.current_screen=="result","saved memory returns to result")

func check_bond_typography() -> void:
	quiet_new_game(); GameState.day=4
	for locale in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(locale,false)
		for scale in UISettings.TEXT_SCALES:
			UISettings.set_text_scale(scale,false)
			open_monster("slime","care"); await settle()
			for pattern in ["MonsterPersonality","Care*","NicknameLabel"]:
				for label in game.ui_layer.find_children(pattern,"Label",true,false): expect(label.get_minimum_size().y<=label.size.y+1,"care copy fits "+locale+str(scale)+str(label.name))
			var scroll: ScrollContainer=game.ui_layer.find_child("MonsterGrowthScroll",true,false)
			expect(scroll.get_h_scroll_bar().max_value<=scroll.size.x+1,"care has no horizontal overflow "+locale+str(scale))
			game.last_growth_summary=[{"monster_id":"slime","bond_before":0,"bond_after":1,"bond_gain":1}]
			game.result_summary={"win":true}
			for sample in ["말랑한방패곰","WWWWWW","スライムさん"]:
				game.monster_roster.slime.nickname=sample
				game._set_screen("result",false); await settle()
				var name_copy: Label=game.ui_layer.find_child("ResultName_slime",true,false)
				expect(name_copy.get_minimum_size().y<=name_copy.size.y+1 and name_copy.get_visible_line_count()==name_copy.get_line_count(),"six letters fit two-line result name "+locale+str(scale)+sample)
	LanguageSettings.set_locale("ko",false); UISettings.set_text_scale(1,false)
	# Japanese content goes through the same wrapping controls without extending app locales.
	var box:=VBoxContainer.new(); box.size=Vector2(1000,600); add_child(box)
	for scale in UISettings.TEXT_SCALES:
		UISettings.text_scale=scale
		for entry in Bond.memories.values():
			var label: Label=game.management_scene.monster_ui.kit_line(box,entry.summary.ja)
			await settle(); expect(label.get_minimum_size().y<=label.size.y+1,"Japanese recollection wraps "+entry.monster_id+str(scale))
	box.queue_free(); UISettings.text_scale=1

func strip_new_fields(value) -> void:
	if value is Dictionary:
		for key in ["nickname","personal_record","selected_traits","difficulty_lowered_history","battle_experience","growth_activity_ids","growth_report_state","trait_return_to_result","growth_report","bond_care_state","bond_effects","care_battle_buff"]: value.erase(key)
		for child in value.values(): strip_new_fields(child)
	elif value is Array:
		for child in value: strip_new_fields(child)

func check_v141_features() -> void:
	game.campaign_save_enabled = false
	quiet_new_game(); GameState.day = 8; GameState.food = 3; GameState.player_name = "Stage3"
	GameState.onboarding_complete = true; game.tutorial_gate_enabled = false; game.tutorial_manager.active = false
	game.campaign_cycle_index = 1
	expect(Bond.endure_line("slime") != "" and Bond.endure_line("slime") != Bond.text("endure_line"),"species-specific endure line")
	# 1) Cycle 1 duo loadout availability at DAY 8+ and auto-equip on first unlock.
	expect(game._update3_duo_loadout_edit_available(),"cycle 1 duo loadout opens at day 8+")
	var duo_unlock = game.DuoLinkServiceScript.complete_memory_event(game.update3_profile,"event_link_spore_jelly_shelter",DataRegistry.update3_duo_links)
	expect(bool(duo_unlock.get("ok",false)),"cycle 1 duo link unlocked")
	game.update3_profile = duo_unlock.profile
	game._auto_equip_duo_link_if_room(str(duo_unlock.get("link_id","")))
	expect(game.update3_active_run.get("equipped_duo_links",[]).has("link_spore_jelly_shelter"),"first duo auto-equipped cleanly")
	game._set_screen("management",false); await settle()
	use_paths("user://v141_duo_save/"); game.campaign_save_enabled = true
	game._schedule_campaign_autosave("management")
	expect(game._flush_campaign_autosave(),"cycle 1 equipped duo saves cleanly across v1..v6: "+game.campaign_save_error)
	game.campaign_save_enabled = false
	# 2) Unified 4-tab MonsterWorkspaceUI & legacy compatibility.
	open_monster("slime","growth"); await settle()
	var tabs := ["MonsterTab_growth","MonsterTab_combat","MonsterTab_family","MonsterTab_bonds"]
	for tname in tabs:
		expect(game.ui_layer.find_child(tname,true,false) != null,"4-tab button exists "+tname)
	expect(game.ui_layer.find_children("MonsterTab_*","Button",true,false).size()==4,"only 4 tabs in 1 row")
	open_monster("slime","traits"); await settle()
	expect(game.ui_layer.find_child("TraitConfirmButton",true,false) != null,"legacy traits tab maps to growth")
	# 3) Management map animated idle sprites + quick care buttons.
	game._set_screen("management",false); await settle()
	var view = game.ui_layer.find_child("ApprovedMapManagement",true,false)
	expect(view != null,"management view active")
	if view != null:
		view.set_physics_process(false)
		view.monster_ui.set_mode("place"); view.monster_ui.auto_place(); await settle()
		var pudding_node = view.monster_ui.units.get("mon_core_pudding")
		var anim_sprite = pudding_node.get_node_or_null("Sprite") if pudding_node != null else null
		expect(anim_sprite is AnimatedSprite2D and anim_sprite.animation=="idle_down" and anim_sprite.is_playing(),"management sprite plays idle_down")
		view.monster_ui.show_info("mon_core_pudding"); await settle()
		var pet_btn: Button = view.monster_ui.detail.find_child("V141QuickCarePet",true,false)
		var snack_btn: Button = view.monster_ui.detail.find_child("V141QuickCareSnack",true,false)
		expect(pet_btn != null and snack_btn != null,"quick care buttons rendered on map card")
		if pet_btn != null:
			pet_btn.pressed.emit(); await settle()
			expect(game.monster_roster.slime.bond==2 and GameState.food==3,"quick pet adds +2 bond cleanly")
		if snack_btn != null:
			snack_btn = view.monster_ui.detail.find_child("V141QuickCareSnack",true,false)
			snack_btn.pressed.emit(); await settle()
			expect(game.monster_roster.slime.bond==6 and GameState.food==2 and game.monster_roster.slime.has("care_battle_buff"),"quick snack adds +4 bond, +8% buff, and spends 1 food")
