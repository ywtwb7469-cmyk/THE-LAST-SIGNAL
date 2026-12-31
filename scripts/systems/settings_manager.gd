extends Node

const SETTINGS_PATH := "user://settings.cfg"
var settings := {
    "language": "en",
    "difficulty": "normal",
    "graphics": "medium",
    "fps_limit": 30,
    "subtitles": true,
    "camera_sensitivity": 1.0,
    "master_volume": 1.0,
    "music_volume": 0.75,
    "sfx_volume": 0.9,
    "dialogue_volume": 1.0,
    "ambience_volume": 0.8
}

func _ready() -> void:
    load_settings()

func set_setting(key: String, value: Variant) -> void:
    settings[key] = value
    save_settings()

func get_setting(key: String, fallback: Variant = null) -> Variant:
    return settings.get(key, fallback)

func save_settings() -> void:
    var config := ConfigFile.new()
    for key in settings:
        config.set_value("game", key, settings[key])
    var err := config.save(SETTINGS_PATH)
    if err != OK:
        push_warning("Could not save settings.")

func load_settings() -> void:
    var config := ConfigFile.new()
    if config.load(SETTINGS_PATH) != OK:
        return
    for key in settings:
        settings[key] = config.get_value("game", key, settings[key])
