extends Node

signal language_changed(language_code: String)

var language_code := "en"
var translations: Dictionary = {}

func _ready() -> void:
    set_language(str(SettingsManager.get_setting("language", "en")))

func set_language(code: String) -> void:
    language_code = "fa" if code == "fa" else "en"
    var path := "res://data/localization_fa.json" if language_code == "fa" else "res://data/localization_en.json"
    if not FileAccess.file_exists(path):
        translations = {}
        return
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
    translations = parsed if typeof(parsed) == TYPE_DICTIONARY else {}
    SettingsManager.set_setting("language", language_code)
    language_changed.emit(language_code)

func tr_key(key: String) -> String:
    return str(translations.get(key, key))
