extends "res://tools/tests/V140Stage5ATest.gd"
## Resource pressure: historical differential, actual payment, UI and retry guards.
const Rations=preload("res://scripts/systems/MonsterFoodService.gd")

func run() -> void:
	for flag in ["1","2","5","6","7","10"]: ProjectSettings.set_setting("debug/approved_map_step"+flag,true)
	ProjectSettings.set_setting("debug/start_flow14",true)
	await spawn();game.set_process(false);game.set_physics_process(false)
	check_resource_identity()
	await check_resource_payment()
	await check_resource_save()
	await release()
	write_json("res://tmp/v140_stage5g/resource_checks.json",{"checks":checks,"failures":failures})
	print("V140Stage5GTest ",checks," checks / ",failures.size()," failures")
	get_tree().quit(0 if failures.is_empty() else 1)

func check_resource_identity() -> void:
	# The runner materializes the unchanged pre-G ration service as an oracle.
	var out:=OS.get_environment("MAWANG_QA_OUTPUT")
	var legacy=load("res://"+out+"/LegacyFoodBeforeG.gd")
	var original:=Difficulty.catalog.duplicate(true)
	for id in Difficulty.IDS:
		Difficulty.catalog.levels[id].resources.erase("food_income")
		Difficulty.catalog.levels[id].resources.erase("facility_cost")
		expect(Difficulty.food_income_scale(id,1)==float(Difficulty.scales(id).income),"missing food axis keeps legacy common income "+id)
		expect(Difficulty.facility_cost({"gold":101,"mana":31},id,1)=={"gold":101,"mana":31},"missing cost axis is neutral "+id)
		Difficulty.catalog.levels[id].resources["food_income"]=1.0
		Difficulty.catalog.levels[id].resources["facility_cost"]=1.0
		GameState.difficulty=id
		var layout:=Facilities.initial(game,"F")
		for day in range(1,31):
			GameState.day=day;layout.day=day
			var scale:=float(Difficulty.scales(id,day).income)
			for bonus in [0,3,7]:
				GameState.food_income=Rations.income(day)+bonus
				expect(GameState.effective_food_income(day)==roundi((Rations.income(day)+bonus)*scale),"neutral HUD food rounding "+id+str(day)+str(bonus))
				for food in [0,1,Rations.capacity(day),Rations.capacity(day)+7]:
					for deployed in [[],["slime","goblin","imp"],Rations.COSTS.keys()]:
						var expected: Dictionary=legacy.settle(food,day,deployed,{},bonus,scale)
						var actual:=Rations.settle(food,day,deployed,{},bonus,Difficulty.food_income_scale(id,day))
						expect(actual==expected,"neutral full food ledger identical "+id+str(day))
			for kind in layout.catalog:
				expect(Facilities.construction_cost(layout,kind)==layout.catalog[kind].cost,"neutral construction price identical "+id+str(day)+kind)
			for level in range(1,4):
				expect(Facilities.upgrade_cost(layout,{"level":level})=={"gold":90*level,"mana":30*level},"neutral upgrade integer rounding identical "+id+str(day)+str(level))
			GameState.gold=100;GameState.mana=100;GameState.infamy=100
			GameState.gold_income=31;GameState.mana_income=17;GameState.infamy_income=5
			GameState.advance_day()
			expect(GameState.gold==100+Difficulty.amount(31,id,"income") and GameState.mana==100+Difficulty.amount(17,id,"income") and GameState.infamy==100+Difficulty.amount(5,id,"income"),"neutral all daily income identical "+id+str(day))
	Difficulty.catalog=original;GameState.reset()

func check_resource_payment() -> void:
	quiet_new_game();GameState.difficulty="hard";GameState.day=7
	var initial:=Facilities.initial(game,"F");initial.day=7
	var original:=Difficulty.catalog.duplicate(true)
	Difficulty.catalog.levels.hard.resources.food_income=.67
	Difficulty.catalog.levels.hard.resources.facility_cost=1.37
	for day in range(1,31):
		GameState.day=day;GameState.food_income=Rations.income(day)+3;GameState.food=30;GameState.food_state={}
		var shown:=GameState.effective_food_income(day)
		var ledger:=GameState.settle_food(["slime","goblin","imp"])
		expect(ledger.income==shown,"food HUD equals actual one-round settlement "+str(day))
		var after:=GameState.food
		GameState.begin_retry();GameState.settle_food(["slime","goblin","imp"])
		expect(GameState.food==after,"retry never settles food twice "+str(day))
	GameState.day=7
	var price:=Facilities.construction_cost(initial,"watchtower")
	var bought:=Facilities.preview(initial,"watchtower",Vector2i(8,0))
	expect(bought.ok,"pressure construction succeeds legally")
	for key in price:
		expect(initial.resources[key]-bought.resources[key]==price[key],"shown build price equals deduction "+key)
		expect(bought.buildings[-1].paid[key]==price[key],"actual paid build price recorded "+key)
	var upgrade_price:=Facilities.upgrade_cost(bought,Facilities.building(bought,"barracks"))
	var upgraded:=Facilities.upgrade(bought,"barracks")
	expect(upgraded.ok,"pressure upgrade succeeds legally")
	for key in upgrade_price:
		expect(bought.resources[key]-upgraded.resources[key]==upgrade_price[key],"upgrade display equals actual deduction "+key)
		expect(Facilities.refund(Facilities.building(upgraded,"barracks"),upgraded)[key]==int(upgrade_price[key])/2,"free building refunds only actual upgrade payment "+key)
	var refund:=Facilities.refund(bought.buildings[-1],bought)
	Difficulty.catalog.levels.hard.resources.facility_cost=2.0
	expect(Facilities.refund(bought.buildings[-1],bought)==refund,"later price change cannot inflate historical refund")
	var legacy:=Facilities.snapshot(initial)
	for row in legacy.buildings:
		row.erase("payment_recorded");row.erase("free_initial")
		row.paid=initial.catalog.get(row.kind,{}).get("cost",{}).duplicate()
		if row.id=="barracks":row.level=2;row.paid["gold"]=int(row.paid.get("gold",0))+90;row.paid["mana"]=int(row.paid.get("mana",0))+30
	var restored:=Facilities.restore(legacy,initial)
	expect(restored.ok and Facilities.refund(Facilities.building(restored,"barracks"),restored)=={"gold":45,"mana":15},"legacy free original cost removed before difficulty price")
	GameState.gold=5000;GameState.mana=5000;game._set_screen("management",false);await settle()
	var view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	expect(view!=null,"real management costs visible")
	if view!=null:
		for kind in view.costs:
			var expected:=Facilities.construction_cost(view.placement,kind)
			expect(view.costs[kind].get_meta("values")==expected,"construction card shares actual price "+kind)
			for key in expected:expect(view.costs[kind].get_node(key+"Number").text==str(expected[key]),"card number equals payment "+kind+key)
		view.selected_id="barracks";view.show_info("menu_upgrade");await settle()
		var expected:=Facilities.upgrade_cost(view.placement,Facilities.building(view.placement,"barracks"))
		var found:=false
		for row in view.resource_rows:
			if is_instance_valid(row) and row.get_meta("values",{})==expected:found=true
		expect(found,"fixed upgrade footer shares exact actual price")
	Difficulty.catalog=original;GameState.reset()

func check_resource_save() -> void:
	var original:=Difficulty.catalog.duplicate(true)
	Difficulty.catalog.levels.hard.resources.food_income=.72
	Difficulty.catalog.levels.hard.resources.facility_cost=1.6
	quiet_new_game();GameState.difficulty="hard";GameState.food=30;GameState.food_state={}
	GameState.player_name="ResourceQA"
	GameState.gold=5000;GameState.mana=5000
	game._set_screen("management",false);await settle()
	var view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	var initial: Dictionary=view.placement.duplicate(true)
	# An already settled pre-G day keeps its ledger across update and reload.
	var settled:=Rations.settle(int(initial.resources.food),GameState.day,[],initial.get("food_state",{}),0,float(Difficulty.scales("hard").income))
	initial.food_state=settled.state;initial.resources.food=settled.food
	var old_ledger: Dictionary=settled.ledger.duplicate(true)
	# JSON stores numbers without Godot's int/float Variant distinction.
	var stored_ledger: Dictionary=JSON.parse_string(JSON.stringify(old_ledger))
	expect(int(old_ledger.get("income",-1))==roundi(Rations.income(GameState.day)*float(Difficulty.scales("hard").income)),"fixture contains the pre-pressure daily food income")
	var bought:=Facilities.preview(initial,"watchtower",Vector2i(8,0))
	view.placement=bought
	GameState.food_state=bought.food_state.duplicate(true)
	view.sync_campaign_wallet()
	var saved_food: int=GameState.food
	preload("res://scripts/map_builder/ApprovedGradeProgression.gd").stash(game,view.placement,view.monster_ui.assignments)
	var expected:=Facilities.refund(bought.buildings[-1],bought)
	use_paths("user://resource_pressure_save/");game.campaign_save_enabled=true
	game._schedule_campaign_autosave("management")
	expect(game._flush_campaign_autosave(),"hard campaign real save writes unchanged v6 format")
	game.campaign_save_enabled=false
	Difficulty.catalog.levels.hard.resources.facility_cost=2.0
	await release();await spawn();use_paths("user://resource_pressure_save/")
	game._continue_campaign_save();await settle()
	view=game.ui_layer.find_child("ApprovedMapManagement",true,false)
	expect(GameState.difficulty=="hard" and GameState.food==saved_food,"ongoing hard save keeps its actual stored reserves on load")
	expect(view!=null,"hard save reload reaches management")
	var ledger_types: Dictionary={}
	for key in old_ledger:ledger_types[key]=[typeof(old_ledger[key]),typeof(GameState.food_state.last.get(key))]
	write_json("res://tmp/v140_stage5g/save_transition.json",{"before":old_ledger,"loaded":GameState.food_state,"types":ledger_types})
	expect(GameState.food_state.last==stored_ledger,"already settled legacy ledger survives real save reload without repricing income")
	var before_repeat:=GameState.food
	expect(GameState.settle_food([])==stored_ledger and GameState.food==before_repeat,"same legacy day never receives a second settlement after reload")
	if view!=null:
		var restored: Dictionary=Facilities.building(view.placement,bought.buildings[-1].id)
		expect(Facilities.refund(restored,view.placement)==expected,"actual paid refund survives real save reload")
	GameState.advance_day()
	var shown:=GameState.effective_food_income(GameState.day)
	expect(shown==10,"reloaded test campaign uses food pressure after the legacy settled day")
	expect(GameState.settle_food([]).income==shown,"next day uses current resource axis after reload")
	expect(shown==10,"legacy14 food income changes to new10 only on the next unsettled day")
	Difficulty.catalog=original
