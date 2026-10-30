extends "res://tools/tests/V132UX0176cTest.gd"
## Production viewport mouse events. This does not replace native Computer Use.
func command_checks() -> void:
	var ui = view().battle_ui
	if not game.start_flow.command_seen: game.start_flow.ack_commands()
	game.start_flow.set_process(false)
	await click(ui.command_buttons.rally)
	expect(ui.pending_command=="rally","mouse opens rally targeting before right-click")
	var point := Vector2(40,400)
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.position=point; event.global_position=point
		event.button_index=MOUSE_BUTTON_RIGHT; event.pressed=down
		get_viewport().push_input(event,true); await frames(3)
	expect(ui.pending_command=="","mouse right-click cancels targeting")
	await super.command_checks()
