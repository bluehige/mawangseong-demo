extends "res://tools/tests/V130RStep13AchievementTest.gd"

func run() -> void:
	for id in ["easy","normal","hard"]:
		GameState.reset(); GameState.start_difficulty(id)
		unit_cases()
		for path in ["res://data/waves.json","res://data/v122/dual_front_day01_05_waves.json"]:
			var waves: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
			for entries in waves.values():
				for entry in entries:
					var scaled: Dictionary=preload("res://scripts/combat/WaveManager.gd").entry_for_difficulty(entry,GameState.Difficulty.scales(id))
					if int(entry.get("count",1))>0:
						expect(int(scaled.get("count",1))>=1,id+" retains every authored enemy type for achievement conditions")
					expect(scaled.get("enemy_id")==entry.get("enemy_id"),id+" preserves achievement enemy identity")
		print("DIFFICULTY_ACHIEVEMENTS ",id," checks=",checks," failures=",failures.size())
	var output:=OS.get_environment("MAWANG_QA_OUTPUT")
	var folder: String="res://"+output+"/v131_difficulty/" if output!="" else "res://tmp/v131_difficulty/"
	DirAccess.make_dir_recursive_absolute(folder)
	var file := FileAccess.open(folder+"achievement_checks.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"coverage":coverage},"\t")); file.close()
	get_tree().quit(0 if failures.is_empty() else 1)
