extends Node

signal ending_selected(ending_id: String, ending_title: String)

const TITLES := {
    "freedom":"FREEDOM",
    "reset":"THE RESET",
    "last_copy":"THE LAST COPY",
    "two_survivors":"TWO SURVIVORS",
    "subject_three":"SUBJECT THREE",
    "silence":"THE SILENCE",
    "last_signal":"THE LAST SIGNAL"
}

func resolve_final_ending() -> String:
    var ending_id := GameState.choose_ending()
    if not TITLES.has(ending_id):
        ending_id = "freedom"
    GameState.ending_id = ending_id
    ending_selected.emit(ending_id, str(TITLES[ending_id]))
    return ending_id

func get_ending_title(ending_id: String) -> String:
    return str(TITLES.get(ending_id, "UNKNOWN ENDING"))
