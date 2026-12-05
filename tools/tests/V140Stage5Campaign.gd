extends "res://tools/tests/V140Baseline.gd"
const Traits=preload("res://scripts/systems/monsters/MonsterTraits.gd")
var trait_choices: Array=[]

func auto_build() -> void:
	super.auto_build()
	choose_pending_traits()

func choose_pending_traits() -> void:
	var ids: Array=game.monster_roster.keys(); ids.sort()
	for id in ids:
		for tier in Traits.pending(id,game.monster_roster[id]):
			var choice: Dictionary=Traits.choices(id,int(tier))[0]
			expect(game._choose_monster_trait(id,choice.id),"fixed first free trait chosen legally "+id+":"+choice.id)
			trait_choices.append({"day":GameState.day,"species":id,"trait":choice.id})
	write_json("trait_choices",trait_choices)

func write_json(id: String,data) -> void:
	var output: String=OS.get_environment("MAWANG_QA_OUTPUT")
	var folder: String="res://"+(output if output!="" else "tmp/v140_stage5")+"/"+label+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	var file:=FileAccess.open(folder+id+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"\t",false)); file.close()
	if id=="days":
		var events:=FileAccess.open(folder+"resource_events.json",FileAccess.WRITE)
		events.store_string(JSON.stringify(resource_events,"\t",false)); events.close()
