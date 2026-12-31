extends Node

signal game_started
signal checkpoint_saved
signal chapter_transitioned(chapter_id: String)

func start_new_game() -> void:
    GameState.current_chapter = "awakening"
    GameState.sara_trust = 50
    GameState.inventory.clear()
    GameState.clues.clear()
    GameState.completed_missions.clear()
    GameState.choices.clear()
    GameState.discovered_secret_evidence.clear()
    GameState.ending_id = ""
    ChapterFlow.open_chapter("awakening")
    game_started.emit()

func continue_game(slot: int = 1) -> bool:
    if not SaveManager.load_slot(slot):
        return false
    ChapterFlow.open_chapter(GameState.current_chapter)
    return true

func begin_first_scene() -> void:
    DialogueManager.start_dialogue({
        "id":"opening_radio",
        "start":"radio",
        "nodes":{
            "radio":{
                "speaker":"RADIO",
                "text":"Parham... if you can hear me, do not return to the city center. They still know who you are.",
                "choices":[
                    {"id":"opening_question","text":"Who is speaking?","value":"question","trust":0,"clue":"parham_radio_recording","next":""},
                    {"id":"opening_leave","text":"Turn off the radio and move on.","value":"leave","trust":0,"next":""}
                ]
            }
        }
    })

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
    if GameState.current_chapter != "truth":
        return ""
    return EndingManager.resolve_final_ending()
