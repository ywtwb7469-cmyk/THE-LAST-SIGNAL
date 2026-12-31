extends Area3D
class_name CircuitPuzzle

@export var puzzle_id := "telecom_circuit_sequence"
@export var terminal_title := "CIRCUIT SEQUENCE"
@export var correct_sequence := "3142"
@export var required_item_id := ""
@export var required_clue_id := ""
@export var clue_id := ""
@export var objective_id := ""

var solved := false
var entered_sequence := ""
var _overlay: CanvasLayer
var _status_label: Label
var _was_paused := false

func _ready() -> void:
	var required_items: Array = [required_item_id] if not required_item_id.is_empty() else []
	PuzzleManager.register_puzzle(puzzle_id, correct_sequence, required_items)
	solved = PuzzleManager.is_solved(puzzle_id) or (not clue_id.is_empty() and GameState.clues.has(clue_id))
	if solved:
		PuzzleManager.mark_solved(puzzle_id)
	MissionManager.mission_started.connect(_on_mission_started)
	_try_complete_objective()

func interact(_actor: Node3D) -> bool:
	if solved or PuzzleManager.is_solved(puzzle_id):
		_show_notice("مدار از قبل تنظیم شده است" if LocalizationManager.language_code == "fa" else "CIRCUIT ALREADY CONFIGURED")
		return true
	if not required_item_id.is_empty() and not GameState.has_item(required_item_id):
		_show_notice("قطعه موردنیاز را پیدا کن" if LocalizationManager.language_code == "fa" else "Required component missing.")
		return false
	if not required_clue_id.is_empty() and not GameState.clues.has(required_clue_id):
		_show_notice("ابتدا برق مدار را وصل کن" if LocalizationManager.language_code == "fa" else "Restore circuit power first.")
		return false
	_open_panel()
	return true

func _open_panel() -> void:
	if is_instance_valid(_overlay):
		return
	entered_sequence = ""
	_was_paused = get_tree().paused
	get_tree().paused = true
	_overlay = CanvasLayer.new()
	_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_overlay.layer = 45
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.01, 0.02, 0.035, 0.92)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(backdrop)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(320, 340)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	var title := Label.new()
	title.text = LocalizationManager.tr_key(terminal_title)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	column.add_child(title)
	var instruction := Label.new()
	instruction.text = LocalizationManager.tr_key("circuit_instruction")
	instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(instruction)
	_status_label = Label.new()
	_status_label.text = LocalizationManager.tr_key("circuit_sequence_empty")
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_status_label)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	column.add_child(grid)
	for switch_number in [1, 2, 3, 4]:
		var button := Button.new()
		button.text = LocalizationManager.tr_key("switch") + " " + str(switch_number)
		button.custom_minimum_size = Vector2(130, 48)
		button.pressed.connect(_press_switch.bind(switch_number))
		grid.add_child(button)
	var reset_button := Button.new()
	reset_button.text = LocalizationManager.tr_key("reset")
	reset_button.pressed.connect(_reset_sequence)
	column.add_child(reset_button)
	var close_button := Button.new()
	close_button.text = LocalizationManager.tr_key("close")
	close_button.pressed.connect(_close_panel)
	column.add_child(close_button)
	get_tree().root.add_child(_overlay)

func _press_switch(number: int) -> void:
	entered_sequence += str(number)
	if not correct_sequence.begins_with(entered_sequence):
		entered_sequence = ""
		_status_label.text = LocalizationManager.tr_key("circuit_wrong")
		AudioManager.play_sfx("terminal", global_position, 0.25)
		return
	_status_label.text = LocalizationManager.tr_key("circuit_progress") + " " + entered_sequence
	AudioManager.play_sfx("terminal", global_position, 0.35)
	if entered_sequence.length() >= correct_sequence.length():
		_solve()

func _reset_sequence() -> void:
	entered_sequence = ""
	if _status_label != null:
		_status_label.text = LocalizationManager.tr_key("circuit_sequence_empty")

func _solve() -> void:
	if not PuzzleManager.submit_code(puzzle_id, entered_sequence):
		_status_label.text = LocalizationManager.tr_key("circuit_wrong")
		entered_sequence = ""
		return
	solved = true
	if not clue_id.is_empty():
		GameState.add_clue(clue_id)
	_try_complete_objective()
	_status_label.text = LocalizationManager.tr_key("circuit_solved")
	AudioManager.play_sfx("terminal", global_position, 0.75)
	var timer := get_tree().create_timer(0.8, true)
	timer.timeout.connect(_close_panel)

func _try_complete_objective() -> void:
	if not solved or objective_id.is_empty() or MissionManager.active_mission_id.is_empty():
		return
	var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
	for objective in mission.get("objectives", []):
		if str(objective.get("id", "")) == objective_id and not bool(objective.get("completed", false)):
			MissionManager.complete_objective(objective_id)
			return

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_complete_objective()

func _show_notice(message: String) -> void:
	var hud := get_tree().get_first_node_in_group("mobile_hud")
	if hud != null and hud.has_method("show_notice"):
		hud.show_notice(message)

func _close_panel() -> void:
	if is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null
	get_tree().paused = _was_paused
