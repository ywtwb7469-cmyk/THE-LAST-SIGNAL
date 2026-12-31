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
    GameState.choices.clear()
    GameState.discovered_secret_evidence.clear()
    GameState.ending_id = ""
    GameState.flashlight_battery = 100.0
    GameState.flashlight_enabled = true
    MissionManager.reset_progress()
    PuzzleManager.reset_runtime_state()

func start_new_game() -> void:
    _reset_new_game_state()
    ChapterFlow.open_chapter("awakening")
    begin_first_scene()
    game_started.emit()

func start_chapter(chapter_id: String) -> bool:
    var chapter_exists := false
    for chapter in ChapterFlow.chapter_data.get("chapters", []):
        if str(chapter.get("id", "")) == chapter_id:
            chapter_exists = true
            break
    if not chapter_exists:
        return false
    _reset_new_game_state()
    if not ChapterFlow.open_chapter(chapter_id):
        return false
    if chapter_id == "awakening":
        begin_first_scene()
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
    await get_tree().create_timer(3.2, true).timeout
    DialogueManager.load_dialogue("awakening_radio")

func transition_to_chapter(chapter_id: String) -> bool:
    if not ChapterFlow.open_chapter(chapter_id):
        return false
    chapter_transitioned.emit(chapter_id)
    return true

func checkpoint(slot: int = 1) -> bool:
    var result := SaveManager.save_slot(slot)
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
