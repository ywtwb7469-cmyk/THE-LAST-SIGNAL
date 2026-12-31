extends CanvasLayer

signal interaction_requested
signal attack_requested
signal reload_requested
signal flashlight_toggled
signal pause_requested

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

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.name = "TouchInterface"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_create_joystick()
	_create_button("USE", Vector2(1.0, 1.0), Vector2(-190, -190), Vector2(82, 62), interaction_requested)
	_create_button("ATTACK", Vector2(1.0, 1.0), Vector2(-100, -190), Vector2(88, 62), attack_requested)
	_create_button("RELOAD", Vector2(1.0, 1.0), Vector2(-190, -112), Vector2(82, 54), reload_requested)
	_create_button("LIGHT", Vector2(1.0, 1.0), Vector2(-100, -112), Vector2(88, 54), flashlight_toggled)
	_create_button("PAUSE", Vector2(1.0, 0.0), Vector2(-105, 18), Vector2(88, 48), pause_requested)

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
	button.text = label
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

func _unhandled_input(event: InputEvent) -> void:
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
