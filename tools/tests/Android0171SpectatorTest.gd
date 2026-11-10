extends "res://tools/tests/V130SpectatorTest.gd"

func _ready() -> void:
	# Camera input is tested independently of combat cutscene/tween timing.
	UISettings.set_skill_cutscene_policy("off",false)
	UISettings.set_combat_cutin_mode("off",false)
	super._ready()

func check_map(touch: bool) -> void:
	await super.check_map(touch)
	if not touch: return
	var start := Vector2(800,450)
	var zoom: float = game.combat_view_zoom
	for id in [0,1]:
		var e := InputEventScreenTouch.new(); e.index = id; e.position = start+Vector2(id*300,0); e.pressed = true; await send(e)
	var move := InputEventScreenDrag.new(); move.index = 1; move.position = start+Vector2(450,50); await send(move)
	expect(game.combat_view_zoom>zoom,"spectator native two-finger zooms in")
	move.position = start+Vector2(150,0); await send(move)
	expect(game.combat_view_zoom<zoom,"spectator native inward pinch zooms out")
	for id in [1,0]:
		var e := InputEventScreenTouch.new(); e.index = id; e.position = start+Vector2(id*150,0); await send(e)
	expect(game.spectator_camera.pointer==-1 and game.get_node("MobileTouchUI").fingers.is_empty(),"spectator releases both fingers without a stuck drag")
	# The inherited resize cases begin from their documented default zoom.
	game.combat_view_zoom = game.spectator_camera.default_zoom()
	game.combat_camera.zoom = Vector2.ONE*game.combat_view_zoom
