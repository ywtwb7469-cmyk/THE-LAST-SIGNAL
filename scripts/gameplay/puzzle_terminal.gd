extends Area3D
class_name PuzzleTerminal

@export var puzzle_id := "terminal_01"
@export var terminal_title := "SECURITY KEYPAD"
@export var terminal_title_fa := "صفحه‌کلید امنیتی"
@export var correct_code := "2041"
@export var required_item_id := ""
@export var required_clue_id := ""
@export var clue_id := ""
@export var objective_id := ""

var _entered_code := ""
var _overlay: CanvasLayer
var _status_label: Label
var _code_label: Label
var _was_paused := false

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	input_ray_pickable = true
	PuzzleManager.register_puzzle(puzzle_id, correct_code, [required_item_id] if not required_item_id.is_empty() else [])
	if not clue_id.is_empty() and GameState.clues.has(clue_id):
		PuzzleManager.puzzle_states[puzzle_id]["solved"] = true
		GameState.complete_puzzle(puzzle_id)
	MissionManager.mission_started.connect(_on_mission_started)
	_try_complete_objective()

func interact(_actor: Node3D) -> bool:
	if PuzzleManager.is_solved(puzzle_id):
		_show_notice(_localized("دسترسی قبلاً تأیید شده است", "ACCESS ALREADY GRANTED"))
		return true
	_open_keypad()
	return true

func _open_keypad() -> void:
	if is_instance_valid(_overlay):
		return
	_entered_code = ""
	_was_paused = get_tree().paused
	get_tree().paused = true
	_overlay = CanvasLayer.new()
	_overlay.layer = 30
	_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_overlay)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.01, 0.02, 0.035, 0.94)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(310, 420)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)

	var heading := Label.new()
	heading.text = terminal_title_fa if LocalizationManager.language_code == "fa" else terminal_title
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 21)
	column.add_child(heading)

	_code_label = Label.new()
	_code_label.text = "----"
	_code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_code_label.add_theme_font_size_override("font_size", 30)
	column.add_child(_code_label)

	_status_label = Label.new()
	_status_label.text = _localized("رمز دسترسی را وارد کنید", "ENTER ACCESS CODE")
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_status_label)

	for row_values in [["1","2","3"],["4","5","6"],["7","8","9"],["CLEAR","0","ENTER"]]:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_child(row)
		for value in row_values:
			var button := Button.new()
			button.text = _localized("پاک کردن", "CLEAR") if value == "CLEAR" else (_localized("تأیید", "ENTER") if value == "ENTER" else value)
			button.custom_minimum_size = Vector2(82, 48)
			button.pressed.connect(_on_key_pressed.bind(value))
			row.add_child(button)

	var close_button := Button.new()
	close_button.text = _localized("بستن", "CLOSE")
	close_button.pressed.connect(_close_keypad)
	column.add_child(close_button)

func _on_key_pressed(value: String) -> void:
	if value == "CLEAR":
		_entered_code = ""
	elif value == "ENTER":
		_submit_code()
		return
	elif _entered_code.length() < 8:
		_entered_code += value
	_update_code_display()

func _update_code_display() -> void:
	if is_instance_valid(_code_label):
		_code_label.text = _entered_code if not _entered_code.is_empty() else "----"

func _submit_code() -> void:
	if not required_item_id.is_empty() and not GameState.has_item(required_item_id):
		_status_label.text = _localized("آیتم موردنیاز را پیدا نکرده‌ای", "REQUIRED ITEM MISSING")
		_entered_code = ""
		_update_code_display()
		return
	if not required_clue_id.is_empty() and not GameState.clues.has(required_clue_id):
		_status_label.text = _localized("ابتدا مدار قبلی را فعال کن", "PREVIOUS SYSTEM MUST BE RESTORED FIRST")
		_entered_code = ""
		_update_code_display()
		return
	if PuzzleManager.submit_code(puzzle_id, _entered_code):
		if not clue_id.is_empty():
			GameState.add_clue(clue_id)
		if not objective_id.is_empty():
			_try_complete_objective()
		_status_label.text = _localized("دسترسی تأیید شد", "ACCESS GRANTED")
		AudioManager.play_sfx("terminal", global_position)
		var timer := get_tree().create_timer(0.8, true)
		timer.timeout.connect(_close_keypad)
	else:
		_status_label.text = _localized("رمز اشتباه است", "ACCESS DENIED")
		_entered_code = ""
		_update_code_display()

func _localized(persian: String, english: String) -> String:
	return persian if LocalizationManager.language_code == "fa" else english

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_complete_objective()

func _try_complete_objective() -> void:
	if not PuzzleManager.is_solved(puzzle_id):
		return
	if objective_id.is_empty() or MissionManager.active_mission_id.is_empty():
		return
	var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
	for objective in mission.get("objectives", []):
		if str(objective.get("id", "")) == objective_id and not bool(objective.get("completed", false)):
			MissionManager.complete_objective(objective_id)
			return

func _show_notice(message: String) -> void:
	var hud := get_tree().get_first_node_in_group("mobile_hud")
	if hud != null and hud.has_method("show_notice"):
		hud.show_notice(message)

func _close_keypad() -> void:
	if is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null
	get_tree().paused = _was_paused
