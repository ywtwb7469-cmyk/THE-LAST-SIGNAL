extends CanvasLayer

signal interaction_requested
signal attack_requested
signal reload_requested
signal flashlight_toggled
signal stealth_toggled
signal pause_requested
signal journal_requested
signal map_requested

var move_vector := Vector2.ZERO
var look_delta := Vector2.ZERO
var _move_touch := -1
var _look_touch := -1
var _move_origin := Vector2.ZERO
var _move_current := Vector2.ZERO
var _root: Control
var _stick_base: Panel
var _stick_knob: Panel
var _stick_radius := 76.0
var _journal_overlay: Control
var _map_overlay: Control
var _touch_buttons: Dictionary = {}
var _notice_label: Label
var _notice_timer: Timer

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("mobile_hud")
	_root = Control.new()
	_root.name = "TouchInterface"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
	add_child(_root)
	LocalizationManager.language_changed.connect(_refresh_touch_labels)
	_create_joystick()
	_create_button("USE", Vector2(1.0, 1.0), Vector2(-190, -190), Vector2(82, 62), interaction_requested)
	_create_button("ATTACK", Vector2(1.0, 1.0), Vector2(-100, -190), Vector2(88, 62), attack_requested)
	_create_button("RELOAD", Vector2(1.0, 1.0), Vector2(-190, -112), Vector2(82, 54), reload_requested)
	_create_button("LIGHT", Vector2(1.0, 1.0), Vector2(-100, -112), Vector2(88, 54), flashlight_toggled)
	_create_button("SNEAK", Vector2(1.0, 1.0), Vector2(-285, -112), Vector2(88, 54), stealth_toggled)
	_create_button("PAUSE", Vector2(1.0, 0.0), Vector2(-105, 18), Vector2(88, 48), pause_requested)
	_create_button("FILES", Vector2(0.0, 0.0), Vector2(18, 18), Vector2(88, 48), journal_requested)
	_create_button("MAP", Vector2(0.0, 0.0), Vector2(18, 74), Vector2(88, 48), map_requested)
	journal_requested.connect(_toggle_journal)
	map_requested.connect(_toggle_map)
	_create_notice()

func _create_joystick() -> void:
	_stick_base = Panel.new()
	_stick_base.name = "JoystickBase"
	_stick_base.anchor_left = 0.0
	_stick_base.anchor_top = 1.0
	_stick_base.anchor_right = 0.0
	_stick_base.anchor_bottom = 1.0
	_stick_base.offset_left = 42
	_stick_base.offset_top = -190
	_stick_base.offset_right = 194
	_stick_base.offset_bottom = -38
	_stick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_style := StyleBoxFlat.new()
	base_style.bg_color = Color(0.10, 0.15, 0.22, 0.34)
	base_style.border_color = Color(0.65, 0.76, 0.9, 0.55)
	base_style.set_border_width_all(2)
	base_style.set_corner_radius_all(76)
	_stick_base.add_theme_stylebox_override("panel", base_style)
	_root.add_child(_stick_base)

	_stick_knob = Panel.new()
	_stick_knob.name = "JoystickKnob"
	_stick_knob.position = Vector2(92, -138)
	_stick_knob.size = Vector2(52, 52)
	_stick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color(0.72, 0.82, 0.94, 0.65)
	knob_style.set_corner_radius_all(26)
	_stick_knob.add_theme_stylebox_override("panel", knob_style)
	_root.add_child(_stick_knob)

func _create_button(label: String, anchor: Vector2, offset: Vector2, button_size: Vector2, target: Signal) -> void:
	var button := Button.new()
	button.text = LocalizationManager.tr_key(label.to_lower())
	_touch_buttons[label.to_lower()] = button
	button.anchor_left = anchor.x
	button.anchor_right = anchor.x
	button.anchor_top = anchor.y
	button.anchor_bottom = anchor.y
	button.offset_left = offset.x
	button.offset_right = offset.x + button_size.x
	button.offset_top = offset.y
	button.offset_bottom = offset.y + button_size.y
	button.focus_mode = Control.FOCUS_NONE
	button.modulate = Color(0.78, 0.85, 0.96, 0.9)
	_root.add_child(button)
	button.pressed.connect(func(): target.emit())

func _create_notice() -> void:
	_notice_label = Label.new()
	_notice_label.anchor_left = 0.5
	_notice_label.anchor_right = 0.5
	_notice_label.anchor_top = 0.0
	_notice_label.anchor_bottom = 0.0
	_notice_label.offset_left = -220
	_notice_label.offset_right = 220
	_notice_label.offset_top = 76
	_notice_label.offset_bottom = 122
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_notice_label.add_theme_font_size_override("font_size", 18)
	_notice_label.add_theme_color_override("font_color", Color(0.92, 0.94, 1.0))
	_notice_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.05, 0.9))
	_notice_label.add_theme_constant_override("shadow_offset_x", 2)
	_notice_label.add_theme_constant_override("shadow_offset_y", 2)
	_notice_label.hide()
	_root.add_child(_notice_label)
	_notice_timer = Timer.new()
	_notice_timer.one_shot = true
	_notice_timer.wait_time = 3.0
	_notice_timer.timeout.connect(_notice_label.hide)
	add_child(_notice_timer)

func show_notice(message: String) -> void:
	if _notice_label == null:
		return
	_notice_label.text = message
	_notice_label.show()
	_notice_timer.start()

func _toggle_journal() -> void:
	if is_instance_valid(_journal_overlay):
		_journal_overlay.queue_free()
		_journal_overlay = null
		get_tree().paused = false
		return
	get_tree().paused = true
	_journal_overlay = Control.new()
	_journal_overlay.name = "JournalOverlay"
	_journal_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_journal_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_journal_overlay.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
	_root.add_child(_journal_overlay)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.015, 0.025, 0.045, 0.88)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_journal_overlay.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_STOP
	_journal_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(300, 360)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 9)
	panel.add_child(column)

	var heading := Label.new()
	heading.text = _localized("دفترچه مأموریت", "FIELD JOURNAL")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 22)
	column.add_child(heading)

	var mission_title := Label.new()
	mission_title.text = _localized("مأموریت فعلی", "CURRENT OBJECTIVE")
	mission_title.add_theme_color_override("font_color", Color(0.85, 0.68, 0.35))
	column.add_child(mission_title)
	var mission_text := Label.new()
	mission_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var mission_id := MissionManager.active_mission_id
	if mission_id.is_empty():
		mission_text.text = _localized("مأموریت فعالی وجود ندارد", "No active mission")
	else:
		var mission: Dictionary = MissionManager.missions.get(mission_id, {})
		var lines := [LocalizationManager.tr_key(str(mission.get("title", mission_id)))]
		for objective in mission.get("objectives", []):
			var mark := "[x]" if bool(objective.get("completed", false)) else "[ ]"
			lines.append(mark + " " + LocalizationManager.tr_key(str(objective.get("title", objective.get("id", "Objective")))))
		mission_text.text = "\n".join(lines)
	column.add_child(mission_text)

	var inventory_title := Label.new()
	inventory_title.text = _localized("وسایل همراه", "INVENTORY")
	inventory_title.add_theme_color_override("font_color", Color(0.85, 0.68, 0.35))
	column.add_child(inventory_title)
	var inventory_text := Label.new()
	inventory_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var inventory_labels: Array[String] = []
	for item_id in GameState.inventory:
		inventory_labels.append(LocalizationManager.tr_key(item_id))
	inventory_text.text = "، ".join(PackedStringArray(inventory_labels)) if not inventory_labels.is_empty() else _localized("هنوز وسیله‌ای پیدا نشده", "No items collected")
	column.add_child(inventory_text)

	var evidence_title := Label.new()
	evidence_title.text = _localized("مدارک و سرنخ‌ها", "EVIDENCE")
	evidence_title.add_theme_color_override("font_color", Color(0.85, 0.68, 0.35))
	column.add_child(evidence_title)
	var evidence_text := Label.new()
	evidence_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var evidence_labels: Array[String] = []
	for clue_id in GameState.clues:
		evidence_labels.append(LocalizationManager.tr_key(clue_id))
	evidence_text.text = "\n".join(PackedStringArray(evidence_labels)) if not evidence_labels.is_empty() else _localized("هنوز مدرکی پیدا نشده", "No evidence collected")
	column.add_child(evidence_text)

	var close_button := Button.new()
	close_button.text = _localized("بستن", "CLOSE")
	close_button.pressed.connect(_toggle_journal)
	column.add_child(close_button)


func _toggle_map() -> void:
	if is_instance_valid(_map_overlay):
		_map_overlay.queue_free()
		_map_overlay = null
		get_tree().paused = false
		return
	get_tree().paused = true
	_map_overlay = Control.new()
	_map_overlay.name = "ChapterMapOverlay"
	_map_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_map_overlay.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
	_root.add_child(_map_overlay)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.015, 0.025, 0.045, 0.9)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_overlay.add_child(backdrop)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(340, 340)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	var map_view := ChapterMap.new()
	map_view.custom_minimum_size = Vector2(320, 280)
	column.add_child(map_view)
	var close_button := Button.new()
	close_button.text = _localized("بستن", "CLOSE")
	close_button.pressed.connect(_toggle_map)
	column.add_child(close_button)

func _unhandled_input(event: InputEvent) -> void:
	if is_instance_valid(_journal_overlay) or is_instance_valid(_map_overlay):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < viewport_size.x * 0.43 and event.position.y > viewport_size.y * 0.35 and _move_touch == -1:
				_move_touch = event.index
				_move_origin = Vector2(118, viewport_size.y - 114)
				_move_current = event.position
				_update_stick_visual()
			elif event.position.x >= viewport_size.x * 0.43 and _look_touch == -1 and event.position.y > viewport_size.y * 0.18:
				_look_touch = event.index
		else:
			if event.index == _move_touch:
				_move_touch = -1
				move_vector = Vector2.ZERO
				_update_stick_visual()
			if event.index == _look_touch:
				_look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == _move_touch:
			_move_current = event.position
			move_vector = ((_move_current - _move_origin) / _stick_radius).limit_length(1.0)
			_update_stick_visual()
		elif event.index == _look_touch:
			look_delta += event.relative

func _update_stick_visual() -> void:
	if _stick_knob == null:
		return
	var center := Vector2(118, get_viewport().get_visible_rect().size.y - 114)
	var displacement := Vector2.ZERO
	if _move_touch != -1:
		displacement = (move_vector * _stick_radius).limit_length(_stick_radius)
	_stick_knob.position = center + displacement - Vector2(26, 26)

func get_move_vector() -> Vector2:
	return move_vector

func consume_look_delta() -> Vector2:
	var result := look_delta
	look_delta = Vector2.ZERO
	return result

func _localized(persian: String, english: String) -> String:
	return persian if LocalizationManager.language_code == "fa" else english

func _refresh_touch_labels(_code: String) -> void:
	for label_key in _touch_buttons:
		var button := _touch_buttons[label_key] as Button
		if button != null:
			button.text = LocalizationManager.tr_key(str(label_key))
