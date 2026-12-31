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
var _look_sensitivity := 0.004
var _root: Control

func _ready() -> void:
    layer = 20
    _root = Control.new()
    _root.name = "TouchInterface"
    _root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_root)
    _create_button("USE", Vector2(1.0, 1.0), Vector2(-190, -190), Vector2(82, 62), interaction_requested)
    _create_button("ATTACK", Vector2(1.0, 1.0), Vector2(-100, -190), Vector2(88, 62), attack_requested)
    _create_button("RELOAD", Vector2(1.0, 1.0), Vector2(-190, -112), Vector2(82, 54), reload_requested)
    _create_button("LIGHT", Vector2(1.0, 1.0), Vector2(-100, -112), Vector2(88, 54), flashlight_toggled)
    _create_button("PAUSE", Vector2(1.0, 0.0), Vector2(-105, 18), Vector2(88, 48), pause_requested)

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
    button.modulate = Color(0.75, 0.82, 0.92, 0.88)
    _root.add_child(button)
    button.pressed.connect(func(): target.emit())

func _unhandled_input(event: InputEvent) -> void:
    var size := get_viewport().get_visible_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < size.x * 0.43 and event.position.y > size.y * 0.35 and _move_touch == -1:
                _move_touch = event.index
                _move_origin = event.position
                _move_current = event.position
            elif event.position.x >= size.x * 0.43 and _look_touch == -1 and event.position.y > size.y * 0.18:
                _look_touch = event.index
        else:
            if event.index == _move_touch:
                _move_touch = -1
                move_vector = Vector2.ZERO
                queue_redraw()
            if event.index == _look_touch:
                _look_touch = -1
    elif event is InputEventScreenDrag:
        if event.index == _move_touch:
            _move_current = event.position
            move_vector = ((_move_current - _move_origin) / 78.0).limit_length(1.0)
            queue_redraw()
        elif event.index == _look_touch:
            look_delta += event.relative

func get_move_vector() -> Vector2:
    return move_vector

func consume_look_delta() -> Vector2:
    var result := look_delta
    look_delta = Vector2.ZERO
    return result

func _draw() -> void:
    if _move_touch != -1:
        draw_circle(_move_origin, 78.0, Color(0.45, 0.55, 0.68, 0.18))
        draw_circle(_move_origin + move_vector * 65.0, 28.0, Color(0.72, 0.82, 0.95, 0.42))
