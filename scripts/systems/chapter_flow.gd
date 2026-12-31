extends Node

signal chapter_loaded(chapter_id: String, title: String)
signal mission_data_ready(missions: Array)

var chapter_data: Dictionary = {}

func _ready() -> void:
    load_chapters()

func load_chapters() -> bool:
    var path := "res://data/chapters_full.json"
    if not FileAccess.file_exists(path):
        push_error("Chapter data file missing.")
        return false
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
    if typeof(parsed) != TYPE_DICTIONARY:
        push_error("Chapter data is invalid JSON.")
        return false
    chapter_data = parsed
    for chapter in chapter_data.get("chapters", []):
        var chapter_id := str(chapter.get("id", ""))
        for mission in chapter.get("missions", []):
            MissionManager.register_mission(mission)
    return true

func open_chapter(chapter_id: String) -> bool:
    for chapter in chapter_data.get("chapters", []):
        if str(chapter.get("id", "")) == chapter_id:
            GameState.set_chapter(chapter_id)
            chapter_loaded.emit(chapter_id, str(chapter.get("title", chapter_id)))
            var chapter_missions: Array = chapter.get("missions", [])
            mission_data_ready.emit(chapter_missions)
            if not chapter_missions.is_empty():
                var first_mission_id := str(chapter_missions[0].get("id", ""))
                if not first_mission_id.is_empty():
                    MissionManager.start_mission(first_mission_id)
            var scene_path := str(chapter.get("scene", ""))
            if not scene_path.is_empty():
                if not ResourceLoader.exists(scene_path):
                    push_error("Chapter scene not found: " + scene_path)
                    return false
                var change_error := get_tree().change_scene_to_file(scene_path)
                if change_error != OK:
                    push_error("Could not open chapter scene: " + scene_path)
                    return false
            return true
    return false

func start_next_mission() -> bool:
    var current := get_current_chapter()
    for mission in current.get("missions", []):
        var mission_id := str(mission.get("id", ""))
        if not GameState.completed_missions.has(mission_id):
            return MissionManager.start_mission(mission_id)
    return false

func get_current_chapter() -> Dictionary:
    for chapter in chapter_data.get("chapters", []):
        if str(chapter.get("id", "")) == GameState.current_chapter:
            return chapter
    return {}
