extends Node

signal locale_changed(locale: String)

const SETTINGS_PATH = "user://settings.cfg"
const SETTINGS_SECTION = "interface"
const CATALOG_PATH = "res://data/localization/v122_stage10_ui.json"
const STORY_CATALOG_PATH = "res://data/localization/story_en.json"
const UI_CATALOG_PATH = "res://data/localization/ui_en.json"
const CHINESE_STORY_CATALOG_PATH = "res://data/localization/story_zh_cn.json"
const CHINESE_UI_CATALOG_PATH = "res://data/localization/ui_zh_cn.json"
const EnglishTranslationScript = preload("res://scripts/core/EnglishTranslation.gd")
const ChineseFont = preload("res://assets/fonts/NotoSansCJKkr-Regular.otf")
const LOCALE_KOREAN = "ko"
const LOCALE_ENGLISH = "en"
const LOCALE_CHINESE = "zh_CN"
const SUPPORTED_LOCALES = [LOCALE_KOREAN, LOCALE_ENGLISH, LOCALE_CHINESE]
const SCOPE_PREFIXES = {
	"settings": "settings.",
	"name_entry": "name.",
	"tutorial_day1_3": "tutorial."
}

var locale := LOCALE_KOREAN
var catalog: Dictionary = {}
var catalog_error := ""
var story_catalog: Dictionary = {}
var story_catalog_error := ""
var ui_catalog_error := ""
var english_translation = EnglishTranslationScript.new()
var chinese_translation = EnglishTranslationScript.new()
var localized_story_catalogs: Dictionary = {}
var original_fallback_font: Font
var original_tooltip_font: Font

func _ready() -> void:
	original_fallback_font = ThemeDB.fallback_font
	original_tooltip_font = ThemeDB.get_default_theme().get_font("font", "TooltipLabel")
	_load_catalog()
	_load_story_catalog()
	_load_ui_catalog()
	_load_settings()
	TranslationServer.set_locale(locale)
	_update_window_title()

func _exit_tree() -> void:
	TranslationServer.remove_translation(english_translation)
	TranslationServer.remove_translation(chinese_translation)

func set_locale(value: String, persist: bool = true) -> void:
	var next_locale := normalize_locale(value)
	if locale == next_locale:
		return
	locale = next_locale
	TranslationServer.set_locale(locale)
	_update_window_title()
	if persist:
		_save_settings()
	locale_changed.emit(locale)

func ui_text(source: String) -> String:
	if catalog.get(LOCALE_KOREAN, {}).has(source): return text(source)
	if locale == LOCALE_ENGLISH:
		return english_translation.translate_text(source)
	if locale == LOCALE_CHINESE:
		return chinese_translation.translate_text(source)
	return source

func presentation_text(source: String) -> String:
	var translation = chinese_translation if locale == LOCALE_CHINESE else english_translation
	var protected_name := str(translation.protected_name)
	if protected_name == "": protected_name = GameState.player_name
	return preload("res://scripts/ui/CastlePresentationText.gd").clean(ui_text(source),locale,protected_name)

# Preserve raw label/translation contracts unless a technical token is present.
func presentation_source(source: String) -> String:
	var translated := ui_text(source)
	var displayed := presentation_text(source)
	return displayed if displayed!=translated else source

func _update_window_title() -> void:
	ThemeDB.fallback_font = ChineseFont if locale == LOCALE_CHINESE else original_fallback_font
	ThemeDB.get_default_theme().set_font("font", "TooltipLabel", ChineseFont if locale == LOCALE_CHINESE else original_tooltip_font)
	var title := str(ProjectSettings.get_setting("application/config/name"))
	if locale == LOCALE_ENGLISH:
		title = "Who Guards the Demon Castle?"
	elif locale == LOCALE_CHINESE:
		title = "谁来守护魔王城？"
	DisplayServer.window_set_title(title)

func _load_ui_catalog() -> void:
	ui_catalog_error = ""
	_configure_ui_catalog(LOCALE_ENGLISH, UI_CATALOG_PATH, english_translation)
	_configure_ui_catalog(LOCALE_CHINESE, CHINESE_UI_CATALOG_PATH, chinese_translation)

func _configure_ui_catalog(language: String, path: String, translation) -> void:
	var values: Dictionary = {}
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary and parsed.get("messages") is Dictionary:
			values = parsed.messages.duplicate()
			values.merge(parsed.get("supplemental_messages", {}), true)
		else:
			ui_catalog_error = "Invalid UI catalog: %s" % path
	else:
		ui_catalog_error = "Missing UI catalog: %s" % path
	for key in catalog.get(LOCALE_KOREAN, {}):
		values[str(catalog[LOCALE_KOREAN][key])] = str(catalog.get(language, {}).get(key, catalog[LOCALE_KOREAN][key]))
	var localized_story: Dictionary = localized_story_catalogs.get(language, {})
	for key in localized_story.get("speaker_labels", {}):
		values[str(key)] = str(localized_story.speaker_labels[key])
	# Language-neutral composition templates still contain localized names/counts.
	for template in ["%s %d", "%s %d/%d", "%s Lv.%d", "%s x%d", "%s × %d", "%s %d→%d", "%s (%s)", "[%s]", "• %s", "—  %s"]:
		values[template] = "%s %d级" if language == LOCALE_CHINESE and template == "%s Lv.%d" else template
	var supplement_path := "res://data/v130r/localization_"+("zh_cn" if language==LOCALE_CHINESE else "en")+".json"
	var supplement = JSON.parse_string(FileAccess.get_file_as_string(supplement_path))
	if supplement is Dictionary:
		values.merge(supplement.get("messages",{}),true)
		for source in supplement.get("messages",{}):
			var translated: String = supplement.messages[source]
			if str(source).begins_with("[") and "]:" in str(source) and "]:" in translated:
				values[str(source).split("]:",true,1)[1].strip_edges()] = translated.split("]:",true,1)[1].strip_edges()

	var duo_ui_path := "res://data/v130r/story/localization_duo_ui_"+("zh_cn" if language==LOCALE_CHINESE else "en")+".json"
	var duo_ui: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(duo_ui_path))
	values.merge(duo_ui.get("messages",{}),true)
	# Promotion names are also used by dialogue, result and combat nameplates.
	var promotions = JSON.parse_string(FileAccess.get_file_as_string("res://data/evolution_rules.json"))
	for form in promotions.values():
		for key in ["display_name","role_summary"]:
			if form.has(key+"_"+language): values[str(form[key])] = str(form[key+"_"+language])
		var upgrade: Dictionary = form.get("skill_upgrade",{})
		if upgrade.has("summary_"+language): values[str(upgrade.summary)] = str(upgrade["summary_"+language])
	translation.configure(values, language)
	TranslationServer.add_translation(translation)

func normalize_locale(value: String) -> String:
	var normalized := value.to_lower().replace("-", "_")
	var language := normalized.split("_")[0]
	if language == "zh":
		if normalized == "zh" or normalized == "zh_cn" or normalized == "zh_sg" or normalized.begins_with("zh_hans"):
			return LOCALE_CHINESE
		return LOCALE_KOREAN
	return language if language in [LOCALE_KOREAN, LOCALE_ENGLISH] else LOCALE_KOREAN

func display_name(value: String) -> String:
	match normalize_locale(value):
		LOCALE_ENGLISH: return "English"
		LOCALE_CHINESE: return "简体中文"
		_: return {"en":"Korean","zh_CN":"韩语"}.get(locale,"한국어")

func text(key: String, replacements: Dictionary = {}) -> String:
	if catalog.is_empty():
		_load_catalog()
	var active_catalog: Dictionary = catalog.get(locale, {})
	var korean_catalog: Dictionary = catalog.get(LOCALE_KOREAN, {})
	var result := str(active_catalog.get(key, korean_catalog.get(key, key)))
	for replacement_key in replacements:
		result = result.replace(
			"{{%s}}" % str(replacement_key),
			str(replacements[replacement_key])
		)
	return result

func catalog_keys(scope_id: String = "") -> Array[String]:
	if catalog.is_empty():
		_load_catalog()
	var prefix := str(SCOPE_PREFIXES.get(scope_id, ""))
	var seen: Dictionary = {}
	for locale_id in SUPPORTED_LOCALES:
		var locale_catalog: Dictionary = catalog.get(locale_id, {})
		for key in locale_catalog:
			var text_key := str(key)
			if prefix == "" or text_key.begins_with(prefix):
				seen[text_key] = true
	var result: Array[String] = []
	for key in seen:
		result.append(str(key))
	result.sort()
	return result

func story_text(cue: Dictionary, player_name: String) -> String:
	return _story_translation("cues", str(cue.get("id", "")), str(cue.get("text_ko", ""))).replace("{{player_name}}", player_display_name(player_name))

func player_display_name(player_name: String) -> String:
	return ui_text("신입 마왕") if player_name.strip_edges() == "" or player_name == "신입 마왕" else player_name

func story_title(scene: Dictionary, fallback: String = "") -> String:
	var original := str(scene.get("title", fallback))
	if original == "":
		original = story_ui("main_story")
	return _story_translation("scene_titles", str(scene.get("id", "")), original)

func story_speaker(resolved: Dictionary, player_name: String) -> String:
	if str(resolved.get("speaker_id", "")) == "CHR_DARKLORD_PLAYER":
		return player_display_name(player_name)
	var label := str(resolved.get("speaker_label", ""))
	return _story_translation("speaker_labels", label, label)

func story_ui(key: String) -> String:
	var active: Dictionary = localized_story_catalogs.get(locale, story_catalog)
	var entry: Dictionary = active.get("ui", {}).get(key, {})
	return str(entry.get(locale, entry.get(LOCALE_KOREAN, key)))

func _story_translation(section: String, key: String, fallback: String) -> String:
	if locale == LOCALE_KOREAN:
		return fallback
	var translated := str(localized_story_catalogs.get(locale, {}).get(section, {}).get(key, ""))
	return translated if translated.strip_edges() != "" else fallback

func _load_story_catalog() -> void:
	story_catalog.clear()
	localized_story_catalogs.clear()
	story_catalog_error = ""
	_load_story_locale(LOCALE_ENGLISH, STORY_CATALOG_PATH)
	_load_story_locale(LOCALE_CHINESE, CHINESE_STORY_CATALOG_PATH)
	story_catalog = localized_story_catalogs.get(LOCALE_ENGLISH, {})

func _load_story_locale(language: String, path: String) -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		story_catalog_error = "Invalid story language catalog: %s" % path
		push_warning(story_catalog_error)
		return
	for section in ["cues", "scene_titles", "speaker_labels", "ui"]:
		if not (parsed.get(section) is Dictionary):
			story_catalog_error = "Missing story language section: %s" % section
			push_warning(story_catalog_error)
			return
	localized_story_catalogs[language] = parsed

func missing_keys(value: String, scope_id: String = "") -> Array[String]:
	var normalized_locale := normalize_locale(value)
	var locale_catalog: Dictionary = catalog.get(normalized_locale, {})
	var result: Array[String] = []
	for key in catalog_keys(scope_id):
		if not locale_catalog.has(key) or str(locale_catalog.get(key, "")).strip_edges() == "":
			result.append(key)
	return result

func reset_default(persist: bool = true) -> void:
	set_locale(_system_default_locale(), persist)

func snapshot() -> Dictionary:
	return {"locale": locale}

func apply_snapshot(value: Dictionary, persist: bool = false) -> void:
	set_locale(str(value.get("locale", LOCALE_KOREAN)), persist)

func save() -> bool:
	return _save_settings()

func _system_default_locale() -> String:
	return normalize_locale(OS.get_locale())

func _load_catalog() -> void:
	catalog.clear()
	catalog_error = ""
	var source := FileAccess.get_file_as_string(CATALOG_PATH)
	if source == "":
		catalog_error = "언어 카탈로그를 읽지 못했습니다: %s" % CATALOG_PATH
		push_warning(catalog_error)
		return
	var parsed = JSON.parse_string(source)
	if not (parsed is Dictionary):
		catalog_error = "언어 카탈로그 형식이 올바르지 않습니다: %s" % CATALOG_PATH
		push_warning(catalog_error)
		return
	var parsed_locales = parsed.get("locales", {})
	if not (parsed_locales is Dictionary):
		catalog_error = "언어 카탈로그에 locales가 없습니다: %s" % CATALOG_PATH
		push_warning(catalog_error)
		return
	for locale_id in SUPPORTED_LOCALES:
		var locale_catalog = parsed_locales.get(locale_id, {})
		if locale_catalog is Dictionary:
			catalog[locale_id] = locale_catalog.duplicate(true)
	var map_catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/localization/v130r_map_ui.json"))
	for locale_id in SUPPORTED_LOCALES:
		catalog[locale_id].merge(map_catalog.locales[locale_id],true)

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		locale = _system_default_locale()
		return
	locale = normalize_locale(str(config.get_value(
		SETTINGS_SECTION,
		"locale",
		_system_default_locale()
	)))

func _save_settings() -> bool:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value(SETTINGS_SECTION, "locale", locale)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_warning("언어 설정을 저장하지 못했습니다: %s" % error_string(error))
	return error == OK
