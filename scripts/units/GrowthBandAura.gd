extends Node2D
## One persistent shape per actor, configured once. No frame-time allocation.
const View = preload("res://scripts/systems/monsters/GrowthPresentation.gd")
var band := 0

func configure(level: int) -> void:
	band=View.band(level)
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO,0,Vector2(1,0.42))
	var color := View.band_color(band)
	color.a=0.65
	draw_arc(Vector2.ZERO,32+band*3,0,TAU,40,color,band+1,true)
	# One to four radial notches and thicker borders also distinguish without hue.
	for index in range(band+1):
		var direction := Vector2.from_angle(-PI/2+index*TAU/(band+1))
		draw_line(direction*25,direction*(38+band*3),color,band+1,true)
