extends "res://scripts/ui/kit/KitIconButton.gd"
## Match the readable button tooltip; reuse the shipped GPT panel unchanged.
const Standard = preload("res://scripts/ui/UIStandard.gd")

func _make_custom_tooltip(for_text: String) -> Object:
	var label := Standard.tooltip_label(for_text)
	label.name = "DialogueToolbarTooltip"
	var max_w: float = minf(392.0, get_viewport_rect().size.x - 128.0) if is_inside_tree() else 392.0
	label.configure(LanguageSettings.ui_text(for_text),Standard.UIFont.font_for_role("body"),Standard.text_size(Standard.TOOLTIP_SIZE),max_w)
	return label
