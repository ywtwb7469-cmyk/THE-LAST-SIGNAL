extends Node

signal game_started
signal checkpoint_saved
signal chapter_transitioned(chapter_id: String)

func _reset_new_game_state() -> void:
    GameState.current_chapter = "awakening"
    GameState.sara_trust = 50
    GameState.inventory.clear()
    GameState.clues.clear()
    GameState.completed_missions.clear()
    GameState.completed_objectives.clear()
    GameState.completed_puzzles.clear()
    GameState.achievements.clear()
    GameState.choices.clear()
    GameState.discovered_secret_evidence.clear()
    GameState.ending_id = ""
    GameState.flashlight_battery = 100.0
    GameState.flashlight_enabled = true
    MissionManager.reset_progress()
    PuzzleManager.reset_runtime_state()

func start_new_game() -> void:
    _reset_new_game_state()
    AchievementManager.refresh_from_state()
    ChapterFlow.open_chapter("awakening")
    begin_first_scene()
    game_started.emit()

func is_chapter_unlocked(chapter_id: String) -> bool:
    var chapters: Array = ChapterFlow.chapter_data.get("chapters", [])
    for index in range(chapters.size()):
        var chapter: Dictionary = chapters[index]
        if str(chapter.get("id", "")) != chapter_id:
            continue
        if index == 0:
            return true
        var previous: Dictionary = chapters[index - 1]
        var previous_missions: Array = previous.get("missions", [])
        if previous_missions.is_empty():
            return false
        var final_mission_id := str(previous_missions[previous_missions.size() - 1].get("id", ""))
        return not final_mission_id.is_empty() and GameState.completed_missions.has(final_mission_id)
    return false

func start_chapter(chapter_id: String) -> bool:
    if not is_chapter_unlocked(chapter_id):
        return false
    # Chapter Select must never erase the player's story, evidence, choices or saves.
    MissionManager.restore_progress()
    if not ChapterFlow.open_chapter(chapter_id):
        return false
    chapter_transitioned.emit(chapter_id)
    game_started.emit()
    return true

func continue_game(slot: int = 1) -> bool:
    if not SaveManager.load_slot(slot):
        return false
    MissionManager.restore_progress()
    PuzzleManager.reset_runtime_state()
    AchievementManager.refresh_from_state()
    ChapterFlow.open_chapter(GameState.current_chapter)
    return true

func begin_first_scene() -> void:
    pass

func transition_to_chapter(chapter_id: String) -> bool:
    if not ChapterFlow.open_chapter(chapter_id):
        return false
    chapter_transitioned.emit(chapter_id)
    return true

func checkpoint(slot: int = 1) -> bool:
    var result: bool = SaveManager.save_slot(slot)
    if result:
        checkpoint_saved.emit()
    return result

func mark_chapter_evidence(chapter_id: String) -> void:
    GameState.mark_secret_evidence(chapter_id)

func finish_final_chapter() -> String:
    if GameState.current_chapter != "truth" or not GameState.ending_id.is_empty():
        return ""
    EndingManager.present_final_choices()
    return ""
