extends Control
## Simulation-time countdown; pausing or changing speed follows the command.
var remaining := 0.0

func _draw() -> void:
	if remaining<=0: return
	var center := size/2
	var radius := minf(size.x,size.y)/2-4
	draw_arc(center,radius,0,TAU,64,Color("524936"),4,true)
	draw_arc(center,radius,-PI/2,-PI/2+TAU*clampf(remaining/6.0,0,1),64,Color("e3c58c"),4,true)
