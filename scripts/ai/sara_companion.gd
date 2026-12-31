extends CharacterBrain
class_name SaraCompanion

signal warning_given(message: String)
signal secret_revealed(secret_id: String)

@export var follow_distance := 2.2
@export var help_radius := 8.0
var player: Node3D
var follow_enabled := true
var has_revealed_previous_meeting := false

func _ready() -> void:
    is_hostile = false
    state = BrainState.FOLLOW if BrainState.has("FOLLOW") else BrainState.IDLE

func set_player(target_player: Node3D) -> void:
    player = target_player

func warn_player(message: String) -> void:
    warning_given.emit(message)

func reveal_previous_meeting() -> bool:
    if GameState.trust_level() != "high":
        return false
    has_revealed_previous_meeting = true
    secret_revealed.emit("previous_hospital_meeting")
    GameState.add_clue("sara_previous_meeting")
    return true

func _physics_process(delta: float) -> void:
    if not follow_enabled or not is_instance_valid(player):
        super._physics_process(delta)
        return
    var distance := global_position.distance_to(player.global_position)
    if distance > follow_distance:
        var direction := player.global_position - global_position
        direction.y = 0.0
        direction = direction.normalized()
        velocity.x = direction.x * walk_speed
        velocity.z = direction.z * walk_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0 * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
