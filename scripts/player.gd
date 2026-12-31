extends CharacterBody3D

@export var move_speed: float = 4.0
@export var gravity_strength: float = 18.0
@export var mouse_sensitivity: float = 0.0025
@export var touch_sensitivity: float = 0.004

@onready var camera_pivot: Node3D = $CameraPivot
@onready var mobile_hud: CanvasLayer = get_node_or_null("../MobileHUD")
@onready var combat: CombatComponent = get_node_or_null("CombatComponent")
@onready var flashlight: PlayerFlashlight = get_node_or_null("CameraPivot/Flashlight")

var reserve_ammo := 48
var _paused_by_button := false

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if mobile_hud != null:
        mobile_hud.interaction_requested.connect(_try_interact)
        mobile_hud.attack_requested.connect(_try_attack)
        mobile_hud.reload_requested.connect(_reload_weapon)
        mobile_hud.flashlight_toggled.connect(_toggle_flashlight)
        mobile_hud.pause_requested.connect(_toggle_pause)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_camera(event.relative, mouse_sensitivity)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_camera(delta_pixels: Vector2, sensitivity: float) -> void:
    camera_pivot.rotate_y(-delta_pixels.x * sensitivity)
    camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - delta_pixels.y * sensitivity, deg_to_rad(-55.0), deg_to_rad(35.0))

func _physics_process(delta: float) -> void:
    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if mobile_hud != null and mobile_hud.has_method("get_move_vector"):
        var touch_vector: Vector2 = mobile_hud.get_move_vector()
        if touch_vector.length_squared() > 0.002:
            input_vector = touch_vector

    if mobile_hud != null and mobile_hud.has_method("consume_look_delta"):
        var look: Vector2 = mobile_hud.consume_look_delta()
        if look.length_squared() > 0.0:
            _rotate_camera(look, touch_sensitivity)

    var forward := -camera_pivot.global_basis.z
    var right := camera_pivot.global_basis.x
    forward.y = 0.0
    right.y = 0.0
    var direction := (right.normalized() * input_vector.x + forward.normalized() * -input_vector.y).normalized()

    if direction.length_squared() > 0.001:
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)

    if not is_on_floor():
        velocity.y -= gravity_strength * delta
    else:
        velocity.y = 0.0
    move_and_slide()
