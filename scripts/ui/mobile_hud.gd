extends CanvasLayer

signal interaction_requested
signal attack_requested
signal flashlight_toggled
signal pause_requested

var move_vector := Vector2.ZERO
var look_vector := Vector2.ZERO
var active_move_touch := -1
var active_look_touch := -1

func _unhandled_input(event: InputEvent) -> void:
    var screen_width := get_viewport().get_visible_rect().size.x
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < screen_width * 0.42 and active_move_touch == -1:
                active_move_touch = event.index
            elif event.position.x >= screen_width * 0.42 and active_look_touch == -1:
                active_look_touch = event.index
        else:
            if event.index == active_move_touch:
                active_move_touch = -1
                move_vector = Vector2.ZERO
            if event.index == active_look_touch:
                active_look_touch = -1
                look_vector = Vector2.ZERO
    elif event is InputEventScreenDrag:
        if event.index == active_move_touch:
            move_vector = (event.position - Vector2(130, get_viewport().get_visible_rect().size.y - 140)).limit_length(90.0) / 90.0
        elif event.index == active_look_touch:
            look_vector = event.relative

func _process(_delta: float) -> void:
    if active_move_touch != -1:
        Input.action_press("move_forward", maxf(0.0, -move_vector.y))
        Input.action_press("move_back", maxf(0.0, move_vector.y))
        Input.action_press("move_left", maxf(0.0, -move_vector.x))
        Input.action_press("move_right", maxf(0.0, move_vector.x))
    else:
        for action in ["move_forward", "move_back", "move_left", "move_right"]:
            Input.action_release(action)

func request_interaction() -> void:
    interaction_requested.emit()

func request_attack() -> void:
    attack_requested.emit()

func request_flashlight() -> void:
    flashlight_toggled.emit()

func request_pause() -> void:
    pause_requested.emit()
