extends Node
## Traverse every authored DAY1..30 scene via the production director, no combat
## balance shortcuts or changes to authored sentences. Separate B01 owns live UI.
const Catalog=preload("res://scripts/story/StoryCatalog.gd")
const Director=preload("res://scripts/story/StoryDirector.gd")
var checks := 0
var failures: Array=[]

func expect(ok: bool, label: String) -> void:
	checks+=1
	if not ok:failures.append(label)

func satisfy(conditions: Dictionary, facts: Dictionary) -> void:
	for clause in conditions.get("all",[]):satisfy(clause,facts)
	var alternatives: Array=conditions.get("any",[])
	if not alternatives.is_empty():satisfy(alternatives[0],facts)
	if not conditions.has("fact"):return
	var key: String=str(conditions.fact)
	var value: Variant=conditions.get("value")
	match str(conditions.get("op","eq")):
		"eq":facts[key]=value
		"ne":facts[key]="slime" if value!="slime" else "goblin"
		"gt":facts[key]=float(value)+1
		"contains":
			var present: Array=facts.get(key,[]).duplicate()
			if not present.has(value):present.append(value)
			facts[key]=present

func _ready() -> void:
	var catalog=Catalog.new()
	expect(catalog.load_default(),"catalog loads")
	var rows: Array=[]
	for locale in ["ko","en","zh_CN"]:
		LanguageSettings.set_locale(locale,false)
		var by_day: Dictionary={}
		for day in range(1,31):by_day[day]=0
		for scene_id in catalog.all_scene_ids():
			var scene: Dictionary=catalog.scene(scene_id)
			var cases: Dictionary={}
			for cue in scene.cues:
				var facts: Dictionary={"cycle_index":1}
				satisfy(cue.get("conditions",{}),facts)
				cases[JSON.stringify(facts)]=facts
			var covered: Dictionary={}
			for facts in cases.values():
				var director=Director.new();director.setup(catalog,1)
				expect(director.start_scene(scene_id,facts,"management","",true),locale+" starts "+scene_id)
				var consumed := 0
				var seen: Dictionary={}
				while director.is_active() and consumed<1000:
					var cue: Dictionary=director.current_cue()
					var id: String=str(cue.get("id",""))
					expect(not seen.has(id),locale+" advances once "+id);seen[id]=true;covered[id]=true
					var text: String=LanguageSettings.story_text(cue,"W".repeat(12))
					expect(not text.is_empty(),locale+" resolves "+id)
					if consumed==0:
						var saved: Dictionary=director.export_state();var restored=Director.new();restored.setup(catalog,1)
						expect(restored.import_state(saved,int(scene.day),true) and restored.current_cue_id==director.current_cue_id,locale+" exact resume "+id)
					director.advance();consumed+=1
				expect(not director.is_active() and director.seen_scene_ids.has(scene_id),locale+" completes "+scene_id)
				rows.append({"locale":locale,"day":scene.day,"scene":scene_id,"consumed":consumed,"facts":facts})
			for cue in scene.cues:expect(covered.has(str(cue.id)),locale+" branch visited "+str(cue.id))
			by_day[int(scene.day)]=int(by_day.get(int(scene.day),0))+1
		for day in range(1,31):expect(int(by_day[day])>0,locale+" DAY"+str(day)+" visited")
	expect(DataRegistry.waves.get("day_29",[]).is_empty(),"DAY29 remains battle-free")
	var file:=FileAccess.open("res://tmp/v131_text/full/flow.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"rows":rows},"\t"));file.close()
	print("FULL_STORY_FLOW checks=",checks," failures=",failures.size()," scenes=",rows.size())
	get_tree().quit(0 if failures.is_empty() else 1)
