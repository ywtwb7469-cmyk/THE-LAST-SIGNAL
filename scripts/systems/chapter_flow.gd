extends Node

signal chapter_loaded(chapter_id: String, title: String)
signal mission_data_ready(missions: Array)
signal chapter_narrative_ready(chapter_id: String, narrative: Dictionary)

var chapter_data: Dictionary = {}
var _transition_pending := false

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
    if not _validate_chapter_data(parsed):
        return false
    chapter_data = parsed
    for chapter in chapter_data.get("chapters", []):
        for mission in chapter.get("missions", []):
            MissionManager.register_mission(mission)
    return true

func _validate_chapter_data(data: Dictionary) -> bool:
    var chapters: Variant = data.get("chapters", [])
    if typeof(chapters) != TYPE_ARRAY or chapters.is_empty():
        push_error("Chapter data must contain a non-empty chapters array.")
        return false

    var chapter_ids: Dictionary = {}
    var mission_ids: Dictionary = {}
    for chapter in chapters:
        if typeof(chapter) != TYPE_DICTIONARY:
            push_error("Chapter entry must be an object.")
            return false
        var chapter_id := str(chapter.get("id", "")).strip_edges()
        if chapter_id.is_empty() or chapter_ids.has(chapter_id) or not GameState.VALID_CHAPTER_IDS.has(chapter_id):
            push_error("Chapter ID is empty or duplicated: " + chapter_id)
            return false
        chapter_ids[chapter_id] = true

        var narrative: Variant = chapter.get("narrative", {})
        if typeof(narrative) != TYPE_DICTIONARY:
            push_error("Chapter narrative must be an object: " + chapter_id)
            return false

        var scene_path := str(chapter.get("scene", "")).strip_edges()
        if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
            push_error("Chapter scene is missing or unavailable: " + chapter_id + " -> " + scene_path)
            return false

        var missions: Variant = chapter.get("missions", [])
        if typeof(missions) != TYPE_ARRAY or missions.is_empty():
            push_error("Chapter has no valid mission list: " + chapter_id)
            return false
        for mission in missions:
            if typeof(mission) != TYPE_DICTIONARY:
                push_error("Mission entry must be an object in chapter: " + chapter_id)
                return false
            var mission_id := str(mission.get("id", "")).strip_edges()
            if mission_id.is_empty() or mission_ids.has(mission_id):
                push_error("Mission ID is empty or duplicated: " + mission_id)
                return false
            mission_ids[mission_id] = true

            var objectives: Variant = mission.get("objectives", [])
            if typeof(objectives) != TYPE_ARRAY or objectives.is_empty():
                push_error("Mission has no objectives: " + mission_id)
                return false
            var objective_ids: Dictionary = {}
            for objective in objectives:
                var objective_id := ""
                if typeof(objective) == TYPE_DICTIONARY:
                    objective_id = str(objective.get("id", "")).strip_edges()
                elif typeof(objective) == TYPE_STRING:
                    objective_id = str(objective).strip_edges()
                else:
                    push_error("Objective must be a string or object: " + mission_id)
                    return false
                if objective_id.is_empty() or objective_ids.has(objective_id):
                    push_error("Objective ID is empty or duplicated in mission: " + mission_id)
                    return false
                objective_ids[objective_id] = true
    return true

func open_chapter(chapter_id: String) -> bool:
    _transition_pending = false
    for chapter in chapter_data.get("chapters", []):
        if str(chapter.get("id", "")) == chapter_id:
            var scene_path := str(chapter.get("scene", ""))
            if not scene_path.is_empty() and not ResourceLoader.exists(scene_path):
                push_error("Chapter scene not found: " + scene_path)
                return false
            GameState.set_chapter(chapter_id)
            AudioManager.play_chapter_music(chapter_id)
            chapter_loaded.emit(chapter_id, str(chapter.get("title", chapter_id)))
            var narrative: Dictionary = chapter.get("narrative", {})
            chapter_narrative_ready.emit(chapter_id, narrative)
            var chapter_missions: Array = chapter.get("missions", [])
            mission_data_ready.emit(chapter_missions)
            if not scene_path.is_empty():
                var scene_changed_callback := _on_chapter_scene_changed.bind(chapter_missions, chapter_id)
                get_tree().scene_changed.connect(scene_changed_callback, CONNECT_ONE_SHOT)
                var change_error := get_tree().change_scene_to_file(scene_path)
                if change_error != OK:
                    if get_tree().scene_changed.is_connected(scene_changed_callback):
                        get_tree().scene_changed.disconnect(scene_changed_callback)
                    push_error("Could not open chapter scene: " + scene_path)
                    return false
            else:
                _start_first_pending_mission(chapter_missions)
            return true
    return false

func start_next_mission() -> bool:
    var chapters: Array = chapter_data.get("chapters", [])
    var current_index := -1
    for i in range(chapters.size()):
        if str(chapters[i].get("id", "")) == GameState.current_chapter:
            current_index = i
            break
    if current_index < 0:
        return false
    var current_chapter: Dictionary = chapters[current_index]
    for mission in current_chapter.get("missions", []):
        var mission_id := str(mission.get("id", ""))
        if not GameState.completed_missions.has(mission_id):
            var started := MissionManager.start_mission(mission_id)
            return started
    if current_index >= chapters.size() - 1:
        if GameState.current_chapter == "truth":
            if _transition_pending:
                return true
            _transition_pending = true
            CutsceneManager.outro_finished.connect(_on_final_chapter_outro_finished, CONNECT_ONE_SHOT)
            CutsceneManager.play_chapter_outro("truth")
            return true
        return false
    if _transition_pending:
        return true
    var next_chapter_id := str(chapters[current_index + 1].get("id", ""))
    if next_chapter_id.is_empty():
        return false
    _transition_pending = true
    CutsceneManager.outro_finished.connect(_on_chapter_outro_finished.bind(next_chapter_id), CONNECT_ONE_SHOT)
    CutsceneManager.play_chapter_outro(GameState.current_chapter)
    return true

func _on_chapter_outro_finished(_finished_chapter_id: String, next_chapter_id: String) -> void:
    _transition_pending = false
    open_chapter(next_chapter_id)

func get_current_narrative() -> Dictionary:
    return get_current_chapter().get("narrative", {})

func get_current_chapter() -> Dictionary:
    for chapter in chapter_data.get("chapters", []):
        if str(chapter.get("id", "")) == GameState.current_chapter:
            return chapter
    return {}

func _on_chapter_intro_finished(chapter_id: String) -> void:
    if chapter_id == "awakening":
        DialogueManager.load_dialogue("awakening_radio")
    elif chapter_id == "silent_hospital":
        DialogueManager.load_dialogue("sara_first_meeting")

func _on_chapter_scene_changed(_new_scene: Node, chapter_missions: Array, chapter_id: String) -> void:
    _start_first_pending_mission(chapter_missions)
    CutsceneManager.intro_finished.connect(_on_chapter_intro_finished.bind(chapter_id), CONNECT_ONE_SHOT)
    CutsceneManager.play_chapter_intro(chapter_id)

func _start_first_pending_mission(chapter_missions: Array) -> void:
    for mission in chapter_missions:
        var mission_id := str(mission.get("id", ""))
        if not GameState.completed_missions.has(mission_id):
            MissionManager.start_mission(mission_id)
            return


func _on_final_chapter_outro_finished(_chapter_id: String) -> void:
    _transition_pending = false
    GameDirector.finish_final_chapter()
