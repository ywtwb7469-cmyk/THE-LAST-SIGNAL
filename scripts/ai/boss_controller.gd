extends CharacterBrain
class_name BossController

signal phase_changed(phase: int, phase_name: String)
signal boss_defeated

@export var phase_names: Array[String] = ["Search", "Pressure", "Desperation"]
@export var phase_health_thresholds: Array[float] = [0.7, 0.35]
@export var attack_interval := 2.5
@export var attack_range := 2.2
@export var attack_damage := 12.0
@export var objective_id := ""

var health := 300.0
var max_health := 300.0
var phase := 0
var attack_timer := 0.0
var defeated := false

func _ready() -> void:
    if GameState.difficulty == "story":
        max_health = 220.0
        attack_damage = 8.0
    elif GameState.difficulty == "hard":
        max_health = 420.0
        attack_damage = 18.0
    health = max_health
    boss_defeated.connect(_on_boss_defeated)

func _on_boss_defeated() -> void:
    if not objective_id.is_empty():
        MissionManager.complete_objective(objective_id)
    AudioManager.play_sfx("enemy_down", global_position)

func receive_hit(damage: float) -> void:
    if defeated:
        return
    health = maxf(0.0, health - maxf(0.0, damage))
    _update_phase()
    if health <= 0.0:
        defeated = true
        state = BrainState.DISABLED
        boss_defeated.emit()

func _update_phase() -> void:
    var ratio := health / max_health
    var new_phase := 0
    for i in range(phase_health_thresholds.size()):
        if ratio <= phase_health_thresholds[i]:
            new_phase = i + 1
    if new_phase != phase:
        phase = new_phase
        var label := phase_names[mini(phase, phase_names.size() - 1)] if not phase_names.is_empty() else "Phase"
        phase_changed.emit(phase, label)

func _physics_process(delta: float) -> void:
    if defeated:
        return
    var player := get_tree().get_first_node_in_group("player") as Node3D
    if is_instance_valid(player) and global_position.distance_to(player.global_position) <= detection_range:
        see_target(player)
    attack_timer += delta
    if is_instance_valid(target) and attack_timer >= attack_interval:
        attack_timer = 0.0
        if global_position.distance_to(target.global_position) < attack_range:
            var combat := target.get_node_or_null("CombatComponent")
            if combat and combat.has_method("apply_damage"):
                combat.apply_damage(attack_damage * (1.0 + phase * 0.25))
                AudioManager.play_sfx("damage", target.global_position)
    super._physics_process(delta)
