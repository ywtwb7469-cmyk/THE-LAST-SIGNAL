extends Node

signal puzzle_solved(puzzle_id: String)
signal puzzle_failed(puzzle_id: String)

var puzzle_states: Dictionary = {}

func register_puzzle(puzzle_id: String, expected_code: String, required_items: Array = []) -> void:
    puzzle_id = puzzle_id.strip_edges()
    expected_code = expected_code.strip_edges()
    if puzzle_id.is_empty() or expected_code.is_empty():
        push_warning("Ignored puzzle with an empty ID or code.")
        return
    var was_solved := GameState.completed_puzzles.has(puzzle_id)
    if puzzle_states.has(puzzle_id):
        was_solved = was_solved or bool(puzzle_states[puzzle_id].get("solved", false))
    puzzle_states[puzzle_id] = {
        "code": expected_code,
        "required_items": required_items.duplicate(),
        "solved": was_solved,
        "attempts": int(puzzle_states.get(puzzle_id, {}).get("attempts", 0))
    }

func submit_code(puzzle_id: String, entered_code: String) -> bool:
    puzzle_id = puzzle_id.strip_edges()
    entered_code = entered_code.strip_edges()
    if puzzle_id.is_empty() or entered_code.is_empty() or not puzzle_states.has(puzzle_id):
        return false
    var puzzle: Dictionary = puzzle_states[puzzle_id]
    if puzzle.solved:
        return true
    puzzle.attempts += 1
    for item_id in puzzle.required_items:
        if not GameState.has_item(str(item_id).strip_edges()):
            puzzle_failed.emit(puzzle_id)
            return false
    if entered_code == str(puzzle.code):
        puzzle.solved = true
        GameState.complete_puzzle(puzzle_id)
        puzzle_solved.emit(puzzle_id)
        return true
    puzzle_failed.emit(puzzle_id)
    return false

func mark_solved(puzzle_id: String) -> void:
    if not puzzle_states.has(puzzle_id):
        return
    puzzle_states[puzzle_id]["solved"] = true
    GameState.complete_puzzle(puzzle_id)

func is_solved(puzzle_id: String) -> bool:
    return puzzle_states.has(puzzle_id) and bool(puzzle_states[puzzle_id].solved)

func reset_runtime_state() -> void:
    puzzle_states.clear()
