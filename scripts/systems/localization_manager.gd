extends Node

signal language_changed(language_code: String)

const DEFAULT_LANGUAGE := "en"
var language_code := DEFAULT_LANGUAGE
var translations: Dictionary = {}

func _ready() -> void:
    set_language(str(SettingsManager.get_setting("language", DEFAULT_LANGUAGE)), false)

func set_language(code: String, persist: bool = true) -> void:
    var requested := "fa" if code == "fa" else DEFAULT_LANGUAGE
    var path := "res://data/localization_fa.json" if requested == "fa" else "res://data/localization_en.json"
    var loaded := _load_dictionary(path)

    # If the selected language file is unavailable or malformed, fall back
    # to English rather than leaving the interface with an empty dictionary.
    if loaded.is_empty() and requested != DEFAULT_LANGUAGE:
        requested = DEFAULT_LANGUAGE
        loaded = _load_dictionary("res://data/localization_en.json")

    language_code = requested
    translations = loaded
    if persist and str(SettingsManager.get_setting("language", DEFAULT_LANGUAGE)) != language_code:
        SettingsManager.set_setting("language", language_code)
    language_changed.emit(language_code)

func _load_dictionary(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        push_warning("Localization file missing: " + path)
        return {}
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
    if typeof(parsed) != TYPE_DICTIONARY:
        push_warning("Localization file is not a valid dictionary: " + path)
        return {}
    return parsed

func tr_key(key: String) -> String:
    return str(translations.get(key, key))
