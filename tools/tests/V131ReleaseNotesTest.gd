extends "res://tools/tests/V130SavePlotTest.gd"
## Current start flow has no legacy InstalledVersionLabel or automatic popup.
func run() -> void:
	expect(str(ProjectSettings.get_setting("application/config/version")) == "1.3.1", "installed patch version")
	await spawn()
	var config := ConfigFile.new()
	config.set_value("updates", "acknowledged", "1.3.0")
	expect(config.save("user://settings.cfg") == OK, "isolated old acknowledgement fixture")
	expect(game.continuity.UPDATE_ID == "1.3.1", "new acknowledgement key")
	expect(not game.continuity.update_acknowledged(), "old patch acknowledgement stays distinct")
	for locale in ["ko", "en", "zh_CN"]:
		LanguageSettings.set_locale(locale, false)
		for scale in [1.0, 1.5]:
			UISettings.text_scale = scale
			game._set_screen("title", false)
			game.continuity.show_update()
			await settle()
			var label: Label = null
			for candidate in game.ui_layer.find_children("*", "Label", true, false):
				if candidate.text.contains("1.4") and candidate.text.contains("54"):
					label = candidate
			expect(label != null, locale+" update notes exist")
			if label != null:
				expect(label.text.contains("1.4") and label.text.contains("54"), locale+" current combat and sprite changes")
				expect(label.get_visible_line_count() == label.get_line_count(), locale+" no hidden note lines")
				expect(label.get_minimum_size().y <= label.size.y+1, locale+" no vertical note overflow")
			game.continuity.acknowledge_update()
			await settle()
			expect(game.continuity.update_acknowledged(), locale+" acknowledgement persists")
	UISettings.text_scale = 1.0
	LanguageSettings.set_locale("ko", false)
	await release()
	print("RELEASE_NOTES checks=",checks," failures=",failures)
	get_tree().quit(0 if failures.is_empty() else 1)
