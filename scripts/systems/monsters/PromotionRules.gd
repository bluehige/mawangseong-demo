extends RefCounted
## Rules are derived from the roster form ID, never cached into save stats.
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/promotion_progression.json"))

static func team_limit(day: int) -> int:
	var result := 0
	for row in catalog.team_limits:
		if day>=int(row.day): result=int(row.limit)
	return result
