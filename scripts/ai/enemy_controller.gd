extends CharacterBrain
class_name EnemyController

@export var attack_range := 1.7
@export var attack_interval := 1.4
@export var attack_damage := 8.0
@export var max_health := 60.0
@export var objective_id := ""

var health := 60.0
var attack_timer := 0.0
var defeated := false

func _ready() -> void:
    match GameState.difficulty:
        "story":
            max_health = 45.0
            attack_damage = 5.0
        "hard":
            max_health = 85.0
            attack_damage = 13.0
        _:
            max_health = 60.0
            attack_damage = 8.0
    health = max_health
    is_hostile = true
    AudioManager.noise_emitted.connect(_on_noise_emitted)

func receive_hit(amount: float) -> void:
    if defeated:
        return
    health = maxf(0.0, health - maxf(0.0, amount))
    if health <= 0.0:
        defeated = true
        disable_brain()
        AudioManager.play_sfx("enemy_down", global_position)
        if not objective_id.is_empty():
            MissionManager.complete_objective(objective_id)
        queue_free()

func _physics_process(delta: float) -> void:
    if defeated:
        return
    var player := get_tree().get_first_node_in_group("player") as Node3D
    if is_instance_valid(player):
        var effective_detection := detection_range * (0.55 if bool(player.get("is_stealthed")) else 1.0)
        if global_position.distance_to(player.global_position) <= effective_detection:
            see_target(player)
        if global_position.distance_to(player.global_position) <= attack_range:
            attack_timer += delta
            if attack_timer >= attack_interval:
                attack_timer = 0.0
                var combat := player.get_node_or_null("CombatComponent")
                if combat != null and combat.has_method("apply_damage"):
                    combat.apply_damage(attack_damage)
                    AudioManager.play_sfx("damage", player.global_position)
        else:
            attack_timer = 0.0
    super._physics_process(delta)

func _on_noise_emitted(world_position: Vector3, strength: float, noise_kind: String) -> void:
    if defeated or noise_kind not in ["footstep", "shot", "reload", "interact", "door"]:
        return
    hear_noise(world_position, strength)
