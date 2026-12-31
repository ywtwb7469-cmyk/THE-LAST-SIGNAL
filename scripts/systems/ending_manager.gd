extends Node

signal ending_selected(ending_id: String, ending_title: String)
signal final_choices_requested(hidden_ending_unlocked: bool)

const TITLES := {
	"freedom": "FREEDOM",
	"reset": "THE RESET",
	"last_copy": "THE LAST COPY",
	"two_survivors": "TWO SURVIVORS",
	"subject_three": "SUBJECT THREE",
	"silence": "THE SILENCE",
	"last_signal": "THE LAST SIGNAL"
}
const TITLES_FA := {
	"freedom": "آزادی",
	"reset": "بازنشانی",
	"last_copy": "آخرین نسخه",
	"two_survivors": "دو بازمانده",
	"subject_three": "سوژه سوم",
	"silence": "سکوت",
	"last_signal": "آخرین سیگنال"
}

func present_final_choices() -> void:
	final_choices_requested.emit(is_hidden_ending_unlocked())

func is_hidden_ending_unlocked() -> bool:
	return GameState.has_all_chapter_evidence() and GameState.clues.has("hidden_archive")

func select_ending(ending_id: String) -> bool:
	if not TITLES.has(ending_id):
		return false
	if ending_id == "last_signal" and not is_hidden_ending_unlocked():
		return false
	if ending_id == "two_survivors" and GameState.sara_trust < 75:
		return false
	GameState.ending_id = ending_id
	if MissionManager.active_mission_id == "final_choice":
		MissionManager.complete_objective("Resolve the project's fate")
		MissionManager.complete_objective("Unlock one of seven endings")
	GameState.record_choice("final_ending", ending_id)
	var title := TITLES_FA[ending_id] if LocalizationManager.language_code == "fa" else TITLES[ending_id]
	ending_selected.emit(ending_id, str(title))
	return true

func resolve_final_ending() -> String:
	var ending_id := GameState.choose_ending()
	if ending_id == "last_signal" and not is_hidden_ending_unlocked():
		ending_id = "freedom"
	if not select_ending(ending_id):
		select_ending("freedom")
		return "freedom"
	return ending_id

func get_ending_title(ending_id: String) -> String:
	var titles := TITLES_FA if LocalizationManager.language_code == "fa" else TITLES
	return str(titles.get(ending_id, "UNKNOWN ENDING"))
