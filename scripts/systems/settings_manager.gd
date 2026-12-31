extends Node

const SETTINGS_PATH := "user://settings.cfg"
const VALID_LANGUAGES := ["en", "fa"]
const VALID_DIFFICULTIES := ["story", "normal", "hard"]
const VALID_GRAPHICS := ["low", "medium", "high"]
const VALID_FPS_LIMITS := [30, 60]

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
    apply_runtime_settings()

func set_setting(key: String, value: Variant) -> void:
    if not settings.has(key):
        push_warning("Ignored unknown setting: " + key)
        return
    settings[key] = _normalize_setting(key, value)
    save_settings()
    apply_runtime_settings()

func apply_runtime_settings() -> void:
    Engine.max_fps = int(settings.get("fps_limit", 30))
    var viewport := get_viewport()
    if viewport == null:
        return
    match str(settings.get("graphics", "medium")):
        "low": viewport.scaling_3d_scale = 0.75
        "medium": viewport.scaling_3d_scale = 0.85
        "high": viewport.scaling_3d_scale = 1.0

func get_setting(key: String, fallback: Variant = null) -> Variant:
    return settings.get(key, fallback)

func _normalize_setting(key: String, value: Variant) -> Variant:
    match key:
        "language":
            var language := str(value).to_lower()
            return language if VALID_LANGUAGES.has(language) else "en"
        "difficulty":
            var difficulty := str(value).to_lower()
            return difficulty if VALID_DIFFICULTIES.has(difficulty) else "normal"
        "graphics":
            var graphics := str(value).to_lower()
            return graphics if VALID_GRAPHICS.has(graphics) else "medium"
        "fps_limit":
            var fps := int(value)
            return fps if VALID_FPS_LIMITS.has(fps) else 30
        "subtitles":
            return bool(value)
        "camera_sensitivity":
            return clampf(float(value), 0.25, 2.5)
        "master_volume", "music_volume", "sfx_volume", "dialogue_volume", "ambience_volume":
            return clampf(float(value), 0.0, 1.0)
        _:
            return settings[key]

func save_settings() -> void:
    var config := ConfigFile.new()
    for key in settings:
        config.set_value("game", key, settings[key])
    var err := config.save(SETTINGS_PATH)
    if err != OK:
        push_warning("Could not save settings. Error: %s" % err)

func load_settings() -> void:
    var config := ConfigFile.new()
    if config.load(SETTINGS_PATH) != OK:
        return
    for key in settings:
        var loaded_value: Variant = config.get_value("game", key, settings[key])
        settings[key] = _normalize_setting(key, loaded_value)
