extends Node
## Central runtime state for story progression, trust, clues and endings.

signal trust_changed(value: int)
signal chapter_changed(chapter_id: String)
signal clue_added(clue_id: String)
signal item_added(item_id: String)
signal mission_completed(mission_id: String)

const MAX_TRUST := 100
const ENDING_IDS := ["freedom", "reset", "last_copy", "two_survivors", "subject_three", "silence", "last_signal"]
const EVIDENCE_CLUE_MAP := {
	"subject_p2041": "awakening",
	"parham_hospital_file": "silent_hospital",
	"three_subject_report": "forgotten_city",
	"subject_01_02_03_archive": "last_signal_project",
	"hidden_archive": "truth"
}

var current_chapter := "awakening"
var sara_trust := 50
var inventory: Array[String] = []
var clues: Array[String] = []
var completed_missions: Array[String] = []
var completed_objectives: Array[String] = []
var completed_puzzles: Array[String] = []
var achievements: Array[String] = []
var choices: Dictionary = {}
var ending_id := ""
var difficulty := "normal"
var flashlight_battery := 100.0
var flashlight_enabled := true
var discovered_secret_evidence: Dictionary = {}

func set_chapter(chapter_id: String) -> void:
    current_chapter = chapter_id
    chapter_changed.emit(chapter_id)

func change_trust(amount: int) -> void:
    sara_trust = clampi(sara_trust + amount, 0, MAX_TRUST)
    trust_changed.emit(sara_trust)

func trust_level() -> String:
    if sara_trust <= 33:
        return "low"
    if sara_trust <= 66:
        return "medium"
    return "high"

func add_item(item_id: String) -> void:
    if not inventory.has(item_id):
        inventory.append(item_id)
        item_added.emit(item_id)

func has_item(item_id: String) -> bool:
    return inventory.has(item_id)

func add_clue(clue_id: String) -> void:
    if not clues.has(clue_id):
        clues.append(clue_id)
        clue_added.emit(clue_id)
        if EVIDENCE_CLUE_MAP.has(clue_id):
            mark_secret_evidence(str(EVIDENCE_CLUE_MAP[clue_id]))

func complete_objective(mission_id: String, objective_id: String) -> void:
    var objective_key := mission_id + "::" + objective_id
    if not completed_objectives.has(objective_key):
        completed_objectives.append(objective_key)

func complete_puzzle(puzzle_id: String) -> void:
    if not completed_puzzles.has(puzzle_id):
        completed_puzzles.append(puzzle_id)

func complete_mission(mission_id: String) -> void:
    if not completed_missions.has(mission_id):
        completed_missions.append(mission_id)
        mission_completed.emit(mission_id)

func record_choice(choice_id: String, selected_value: String) -> void:
    choices[choice_id] = selected_value

func mark_secret_evidence(evidence_id: String) -> void:
    discovered_secret_evidence[evidence_id] = true

func has_all_chapter_evidence() -> bool:
    for chapter in ["awakening", "silent_hospital", "forgotten_city", "last_signal_project", "truth"]:
        if not discovered_secret_evidence.get(chapter, false):
            return false
    return true

func choose_ending() -> String:
    if has_all_chapter_evidence() and clues.has("hidden_archive"):
        return "last_signal"
    if _choice_enabled("masked_alliance") and clues.has("subject_03_identity"):
        return "subject_three"
    if sara_trust >= 75 and _choice_enabled("sara_cooperation"):
        return "two_survivors"
    if _choice_enabled("activate_reset"):
        return "reset"
    if _choice_enabled("accept_identity"):
        return "last_copy"
    if _choice_enabled("cut_signal"):
        return "silence"
    return "freedom"

func _choice_enabled(choice_id: String) -> bool:
    var value = choices.get(choice_id, false)
    if typeof(value) == TYPE_BOOL:
        return value
    return str(value).to_lower() in ["true", "yes", "1", "join", "cooperate", "accept", "accept_identity"]

func to_dictionary() -> Dictionary:
    return {
        "current_chapter": current_chapter,
        "sara_trust": sara_trust,
        "inventory": inventory,
        "clues": clues,
        "completed_missions": completed_missions,
        "completed_objectives": completed_objectives,
        "completed_puzzles": completed_puzzles,
        "achievements": achievements,
        "choices": choices,
        "ending_id": ending_id,
        "difficulty": difficulty,
        "flashlight_battery": flashlight_battery,
        "flashlight_enabled": flashlight_enabled,
        "discovered_secret_evidence": discovered_secret_evidence
    }

func from_dictionary(data: Dictionary) -> void:
    current_chapter = str(data.get("current_chapter", "awakening"))
    sara_trust = clampi(int(data.get("sara_trust", 50)), 0, MAX_TRUST)
    inventory.assign(data.get("inventory", []))
    clues.assign(data.get("clues", []))
    completed_missions.assign(data.get("completed_missions", []))
    completed_objectives.assign(data.get("completed_objectives", []))
    completed_puzzles.assign(data.get("completed_puzzles", []))
    for achievement_id in data.get("achievements", []):
        var key := str(achievement_id)
        if not achievements.has(key):
            achievements.append(key)
    choices = data.get("choices", {})
    ending_id = str(data.get("ending_id", ""))
    difficulty = str(data.get("difficulty", "normal"))
    flashlight_battery = clampf(float(data.get("flashlight_battery", 100.0)), 0.0, 100.0)
    flashlight_enabled = bool(data.get("flashlight_enabled", true))
    discovered_secret_evidence = data.get("discovered_secret_evidence", {})
    for clue_id in clues:
        if EVIDENCE_CLUE_MAP.has(str(clue_id)):
            discovered_secret_evidence[str(EVIDENCE_CLUE_MAP[str(clue_id)])] = true
