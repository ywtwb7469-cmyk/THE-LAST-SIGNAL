extends Node

signal dialogue_started(speaker: String, line: String)
signal choices_presented(first_text: String, second_text: String)
signal dialogue_finished(dialogue_id: String)

var active_dialogue: Dictionary = {}
var active_node_id := ""

func load_dialogue(dialogue_id: String) -> bool:
    var path := "res://data/story_dialogues_fa.json" if LocalizationManager.language_code == "fa" else "res://data/story_dialogues.json"
    if not FileAccess.file_exists(path):
        push_error("Dialogue data file missing.")
        return false
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
    if typeof(parsed) != TYPE_DICTIONARY or not parsed.has(dialogue_id):
        push_error("Dialogue not found: " + dialogue_id)
        return false
    start_dialogue(parsed[dialogue_id])
    return true

func start_dialogue(dialogue_data: Dictionary) -> void:
    active_dialogue = dialogue_data
    active_node_id = str(dialogue_data.get("start", ""))
    _show_current_node()

func _show_current_node() -> void:
    var nodes: Dictionary = active_dialogue.get("nodes", {})
    if not nodes.has(active_node_id):
        finish_dialogue()
        return
    var node: Dictionary = nodes[active_node_id]
    dialogue_started.emit(str(node.get("speaker", "Unknown")), str(node.get("text", "")))
    var options: Array = node.get("choices", [])
    if options.size() != 2:
        push_error("Every player dialogue node must contain exactly two choices.")
        finish_dialogue()
        return
    choices_presented.emit(str(options[0].get("text", "")), str(options[1].get("text", "")))

func select_choice(index: int) -> void:
    if index < 0 or index > 1:
        return
    var nodes: Dictionary = active_dialogue.get("nodes", {})
    if not nodes.has(active_node_id):
        return
    var options: Array = nodes[active_node_id].get("choices", [])
    if options.size() != 2:
        return
    var choice: Dictionary = options[index]
    var choice_id := str(choice.get("id", active_node_id + "_" + str(index)))
    var value = choice.get("value", str(index))
    GameState.record_choice(choice_id, str(value))
    GameState.change_trust(int(choice.get("trust", 0)))
    var clue := str(choice.get("clue", ""))
    if not clue.is_empty():
        GameState.add_clue(clue)
    active_node_id = str(choice.get("next", ""))
    if active_node_id.is_empty():
        finish_dialogue()
    else:
        _show_current_node()

func finish_dialogue() -> void:
    var dialogue_id := str(active_dialogue.get("id", ""))
    var objective_id := str(active_dialogue.get("objective_id", ""))
    if not objective_id.is_empty():
        MissionManager.complete_objective(objective_id)
    active_dialogue.clear()
    active_node_id = ""
    dialogue_finished.emit(dialogue_id)
    if dialogue_id == "final_protocol_choice":
        EndingManager.resolve_final_ending()
