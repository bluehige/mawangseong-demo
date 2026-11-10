extends "res://scripts/ui/kit/KitPanel.gd"
## Dialogue-only corner jewels; the shared kit keeps its existing decoration.

var raster_only := false

func apply_dialogue_frame() -> void:
	# Battle settlement can restyle the whole screen AFTER the presenter runs.
	# Own the artwork and its content inset here so that pass is idempotent.
	var frame := preload("res://scripts/ui/ObsidianStyleBox.gd").new()
	frame.texture = preload("res://assets/ui/uiux/obsidian_panel.png")
	for side in [SIDE_LEFT,SIDE_RIGHT]: frame.set_content_margin(side,80 if UISettings.is_mobile_input() else 64)
	for side in [SIDE_TOP,SIDE_BOTTOM]: frame.set_content_margin(side,32)
	add_theme_stylebox_override("panel",frame)
	content.clip_contents = true

func _draw() -> void:
	if raster_only: return
	super()
	for x in [12.0, size.x - 12.0]:
		var center := Vector2(x, 0)
		var diamond := PackedVector2Array([center + Vector2(0, -12), center + Vector2(8, 0), center + Vector2(0, 12), center + Vector2(-8, 0)])
		draw_colored_polygon(diamond, Kit.Tokens.ACCENT)
		diamond.append(diamond[0])
		draw_polyline(diamond, Kit.Tokens.HIGHLIGHT, 2, true)
		for direction in [-1, 1]:
			draw_polyline(PackedVector2Array([center + Vector2(direction * 12, 0), center + Vector2(direction * 22, 8), center + Vector2(direction * 22, 22)]), Kit.Tokens.BORDER, 2, true)
