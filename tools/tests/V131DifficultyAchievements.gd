extends "res://tools/tests/V130RStep13AchievementTest.gd"

func run() -> void:
	for id in ["easy","normal","hard"]:
		GameState.reset(); GameState.start_difficulty(id)
		unit_cases()
		print("DIFFICULTY_ACHIEVEMENTS ",id," checks=",checks," failures=",failures.size())
	var file := FileAccess.open("res://tmp/v131_difficulty/achievement_checks.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"coverage":coverage},"\t")); file.close()
	get_tree().quit(0 if failures.is_empty() else 1)
