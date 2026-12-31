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
@export var dialogue_id := ""
@export_enum("Watcher", "SilentDoctor", "LostVersion", "MemoryKeeper") var boss_variant := "Watcher"

var health := 300.0
var max_health := 300.0
var phase := 0
var attack_timer := 0.0
var defeated := false
var _core_material: StandardMaterial3D

func _ready() -> void:
    if GameState.difficulty == "story":
        max_health = 220.0
        attack_damage = 8.0
    elif GameState.difficulty == "hard":
        max_health = 420.0
        attack_damage = 18.0
    health = max_health
    _apply_variant()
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
        if _core_material != null:
            _core_material.emission_energy_multiplier = 1.4 + float(phase) * 0.9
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

func _apply_variant() -> void:
    var body_material := StandardMaterial3D.new()
    var core_material := StandardMaterial3D.new()
    body_material.roughness = 0.9
    core_material.metallic = 0.28
    core_material.roughness = 0.24
    core_material.emission_enabled = true
    core_material.emission_energy_multiplier = 1.4
    match boss_variant:
        "Watcher":
            body_material.albedo_color = Color(0.055, 0.075, 0.11)
            core_material.albedo_color = Color(0.55, 0.025, 0.02)
            core_material.emission = Color(0.8, 0.015, 0.01)
        "SilentDoctor":
            body_material.albedo_color = Color(0.24, 0.29, 0.27)
            core_material.albedo_color = Color(0.12, 0.42, 0.46)
            core_material.emission = Color(0.08, 0.55, 0.62)
        "LostVersion":
            body_material.albedo_color = Color(0.20, 0.075, 0.055)
            core_material.albedo_color = Color(0.65, 0.22, 0.035)
            core_material.emission = Color(0.9, 0.2, 0.02)
        "MemoryKeeper":
            body_material.albedo_color = Color(0.085, 0.055, 0.13)
            core_material.albedo_color = Color(0.42, 0.025, 0.22)
            core_material.emission = Color(0.72, 0.015, 0.3)
    _core_material = core_material
    for node_name in ["Torso", "Head", "LeftArm", "RightArm", "LeftLeg", "RightLeg"]:
        var mesh_node := get_node_or_null(node_name) as MeshInstance3D
        if mesh_node != null:
            mesh_node.material_override = body_material
    for node_name in ["Core", "LeftEye", "RightEye"]:
        var mesh_node := get_node_or_null(node_name) as MeshInstance3D
        if mesh_node != null:
            mesh_node.material_override = core_material
