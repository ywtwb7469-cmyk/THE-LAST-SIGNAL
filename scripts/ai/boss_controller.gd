extends CharacterBrain
class_name BossController

signal phase_changed(phase: int, phase_name: String)
signal health_changed(current: float, maximum: float)
signal boss_defeated

@export var phase_names: Array[String] = ["Search", "Pressure", "Desperation"]
@export var phase_health_thresholds: Array[float] = [0.7, 0.35]
@export var attack_interval := 2.5
@export var attack_range := 2.2
@export var attack_damage := 12.0
@export var objective_id := ""
@export var clue_id := ""
@export var dialogue_id := ""
@export_enum("Watcher", "SilentDoctor", "LostVersion", "MemoryKeeper") var boss_variant := "Watcher"

var health := 300.0
var max_health := 300.0
var phase := 0
var attack_timer := 0.0
var defeated := false
var _core_material: StandardMaterial3D
var _base_run_speed := 2.5
var _base_attack_interval := 2.0

func _ready() -> void:
    add_to_group("bosses")
    add_to_group("enemies")
    can_melee_attack = false
    _apply_variant()
    phase_health_thresholds.sort()
    phase_health_thresholds.reverse()
    var difficulty := GameState.difficulty
    if difficulty == "story":
        max_health *= 0.8
        attack_damage *= 0.8
        run_speed *= 0.9
    elif difficulty == "hard":
        max_health *= 1.35
        attack_damage *= 1.25
        run_speed *= 1.08
    health = max_health
    health_changed.emit(health, max_health)
    _base_run_speed = run_speed
    _base_attack_interval = attack_interval
    boss_defeated.connect(_on_boss_defeated)

func _physics_process(delta: float) -> void:
    if defeated:
        return
    var player := get_tree().get_first_node_in_group("player") as Node3D
    var can_see_player := is_instance_valid(player) and global_position.distance_to(player.global_position) <= detection_range and _has_line_of_sight(player)
    if can_see_player:
        see_target(player)
    elif is_instance_valid(target) and target == player and state == BrainState.CHASE:
        target = null
        state = BrainState.INVESTIGATE
    attack_timer += delta
    if is_instance_valid(target) and attack_timer >= attack_interval:
        attack_timer = 0.0
        if global_position.distance_to(target.global_position) < attack_range and _has_line_of_sight(target):
            var combat := target.get_node_or_null("CombatComponent")
            if combat and combat.has_method("apply_damage"):
                combat.apply_damage(attack_damage * (1.0 + phase * 0.25))
                AudioManager.play_sfx("damage", target.global_position)
    super._physics_process(delta)

func _has_line_of_sight(candidate: Node3D) -> bool:
    if not is_instance_valid(candidate):
        return false
    var origin := global_position + Vector3.UP * 1.3
    var destination := candidate.global_position + Vector3.UP * 1.0
    var query := PhysicsRayQueryParameters3D.create(origin, destination)
    query.exclude = [get_rid()]
    query.collide_with_areas = false
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty():
        return true
    var collider = hit.get("collider")
    return collider == candidate or (collider is Node and candidate.is_ancestor_of(collider))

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
            max_health = 300.0
            detection_range = 17.0
            attack_range = 2.2
            run_speed = 2.9
            attack_interval = 1.8
            attack_damage = 12.0
            body_material.albedo_color = Color(0.055, 0.075, 0.11)
            core_material.albedo_color = Color(0.55, 0.025, 0.02)
            core_material.emission = Color(0.8, 0.015, 0.01)
        "SilentDoctor":
            max_health = 360.0
            detection_range = 13.0
            attack_range = 2.0
            run_speed = 1.9
            attack_interval = 2.5
            attack_damage = 18.0
            body_material.albedo_color = Color(0.24, 0.29, 0.27)
            core_material.albedo_color = Color(0.12, 0.42, 0.46)
            core_material.emission = Color(0.08, 0.55, 0.62)
        "LostVersion":
            max_health = 280.0
            detection_range = 17.0
            attack_range = 2.4
            run_speed = 3.4
            attack_interval = 1.55
            attack_damage = 14.0
            body_material.albedo_color = Color(0.20, 0.075, 0.055)
            core_material.albedo_color = Color(0.65, 0.22, 0.035)
            core_material.emission = Color(0.9, 0.2, 0.02)
        "MemoryKeeper":
            max_health = 460.0
            detection_range = 20.0
            attack_range = 2.6
            run_speed = 2.5
            attack_interval = 2.0
            attack_damage = 20.0
            body_material.albedo_color = Color(0.085, 0.055, 0.13)
            core_material.albedo_color = Color(0.42, 0.025, 0.22)
            core_material.emission = Color(0.72, 0.015, 0.3)
    _core_material = core_material
    for node_name in ["Torso", "Head", "LeftArm", "RightArm", "LeftLeg", "RightLeg"]:
        var mesh_node := _get_actor_mesh(node_name)
        if mesh_node != null:
            mesh_node.material_override = body_material
    for node_name in ["Core", "LeftEye", "RightEye"]:
        var mesh_node := _get_actor_mesh(node_name)
        if mesh_node != null:
            mesh_node.material_override = core_material
    var torso := get_node_or_null("Torso") as Node3D
    var head := get_node_or_null("Head") as Node3D
    var left_arm := get_node_or_null("LeftArm") as Node3D
    var right_arm := get_node_or_null("RightArm") as Node3D
    match boss_variant:
        "Watcher":
            if torso != null:
                torso.scale = Vector3(0.9, 1.12, 0.9)
            if left_arm != null:
                left_arm.scale.y = 1.18
            if right_arm != null:
                right_arm.scale.y = 1.18
        "SilentDoctor":
            if torso != null:
                torso.scale = Vector3(0.92, 1.0, 0.92)
            if head != null:
                head.scale = Vector3(0.9, 0.9, 0.9)
        "LostVersion":
            if torso != null:
                torso.scale = Vector3(1.05, 1.08, 0.95)
            if head != null:
                head.scale = Vector3(0.92, 1.05, 0.92)
        "MemoryKeeper":
            if torso != null:
                torso.scale = Vector3(1.22, 1.2, 1.18)
            if head != null:
                head.scale = Vector3(1.08, 1.08, 1.08)
            if left_arm != null:
                left_arm.scale = Vector3(1.15, 1.2, 1.15)
            if right_arm != null:
                right_arm.scale = Vector3(1.15, 1.2, 1.15)


    _build_variant_details()

func _build_variant_details() -> void:
    if _core_material == null:
        return
    match boss_variant:
        "Watcher":
            _add_boss_spike("WatcherSpineLeft", Vector3(-0.68, 0.62, 0.02), -0.42)
            _add_boss_spike("WatcherSpineRight", Vector3(0.68, 0.62, 0.02), 0.42)
            _add_boss_box("WatcherChestMark", Vector3(0.0, 0.32, -0.58), Vector3(0.42, 0.08, 0.045), _core_material)
        "SilentDoctor":
            _add_boss_box("DoctorFacePlate", Vector3(0.0, 1.18, -0.38), Vector3(0.48, 0.22, 0.08), _core_material)
            _add_boss_box("DoctorChestEmblemVertical", Vector3(0.0, 0.35, -0.66), Vector3(0.12, 0.48, 0.035), _core_material)
            _add_boss_box("DoctorChestEmblemHorizontal", Vector3(0.0, 0.35, -0.665), Vector3(0.38, 0.12, 0.035), _core_material)
        "LostVersion":
            _add_boss_box("LostVersionBrokenPlate", Vector3(-0.62, 0.56, -0.18), Vector3(0.42, 0.58, 0.24), _core_material)
            _add_boss_spike("LostVersionShard", Vector3(0.58, 0.72, 0.02), 0.58)
            _add_boss_box("LostVersionChestScar", Vector3(0.12, 0.2, -0.63), Vector3(0.05, 0.72, 0.035), _core_material)
        "MemoryKeeper":
            for i in range(3):
                var ring := MeshInstance3D.new()
                ring.name = "MemoryKeeperOrbit_%02d" % i
                var torus := TorusMesh.new()
                torus.inner_radius = 0.78 + float(i) * 0.22
                torus.outer_radius = torus.inner_radius + 0.045
                torus.rings = 12
                torus.ring_segments = 8
                ring.mesh = torus
                ring.position = Vector3(0.0, 0.2 + float(i) * 0.32, 0.0)
                ring.rotation_degrees = Vector3(24.0 + float(i) * 28.0, float(i) * 55.0, 12.0)
                ring.material_override = _core_material
                ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                add_child(ring)
                var spin := create_tween().set_loops()
                spin.tween_property(ring, "rotation:y", TAU, 14.0 + float(i) * 4.0).as_relative()

func _add_boss_box(node_name: String, local_position: Vector3, dimensions: Vector3, material: Material) -> void:
    var mesh := MeshInstance3D.new()
    mesh.name = node_name
    mesh.position = local_position
    var box := BoxMesh.new()
    box.size = dimensions
    mesh.mesh = box
    mesh.material_override = material
    mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(mesh)

func _add_boss_spike(node_name: String, local_position: Vector3, lean: float) -> void:
    var mesh := MeshInstance3D.new()
    mesh.name = node_name
    mesh.position = local_position
    mesh.rotation.z = lean
    var spike := CylinderMesh.new()
    spike.top_radius = 0.015
    spike.bottom_radius = 0.16
    spike.height = 0.62
    spike.radial_segments = 6
    mesh.mesh = spike
    mesh.material_override = _core_material
    mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(mesh)

func receive_hit(amount: float) -> void:
    if defeated or not is_finite(amount) or amount <= 0.0:
        return
    health = maxf(0.0, health - amount)
    health_changed.emit(health, max_health)
    var next_phase := phase
    for i in range(phase_health_thresholds.size()):
        if health <= max_health * phase_health_thresholds[i]:
            next_phase = i + 1
    if next_phase != phase:
        phase = next_phase
        var phase_name := phase_names[mini(phase, phase_names.size() - 1)] if not phase_names.is_empty() else "Phase " + str(phase + 1)
        # Each phase increases pressure without changing the boss's authored base stats.
        run_speed = _base_run_speed * (1.0 + float(phase) * 0.12)
        attack_interval = maxf(0.9, _base_attack_interval * (1.0 - float(phase) * 0.15))
        phase_changed.emit(phase, phase_name)
        AudioManager.play_sfx("terminal", global_position, 0.65)
        if _core_material != null:
            _core_material.emission_energy_multiplier = 1.4 + float(phase) * 0.45
    if health <= 0.0:
        defeated = true
        boss_defeated.emit()

func _on_boss_defeated() -> void:
    disable_brain()
    if not clue_id.is_empty():
        GameState.add_clue(clue_id)
    set_deferred("collision_layer", 0)
    set_deferred("collision_mask", 0)
    var collision := get_node_or_null("CollisionShape3D") as CollisionShape3D
    if collision != null:
        collision.set_deferred("disabled", true)
    if not dialogue_id.is_empty():
        DialogueManager.dialogue_finished.connect(_on_boss_dialogue_finished.bind(dialogue_id, objective_id), CONNECT_ONE_SHOT)
        if DialogueManager.load_dialogue(dialogue_id):
            return
    _complete_boss_objective(objective_id)

func _on_boss_dialogue_finished(finished_dialogue_id: String, expected_dialogue_id: String, completed_objective_id: String) -> void:
    if finished_dialogue_id != expected_dialogue_id:
        return
    _complete_boss_objective(completed_objective_id)

func _complete_boss_objective(completed_objective_id: String) -> void:
    if completed_objective_id.is_empty() or MissionManager.active_mission_id.is_empty():
        return
    var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
    for objective in mission.get("objectives", []):
        if str(objective.get("id", "")) == completed_objective_id and not bool(objective.get("completed", false)):
            MissionManager.complete_objective(completed_objective_id)
            return


func _get_actor_mesh(node_name: String) -> MeshInstance3D:
    var node := get_node_or_null(node_name)
    if node == null:
        var head := get_node_or_null("Head") as Node3D
        if head != null:
            node = head.get_node_or_null(node_name)
    if node is MeshInstance3D:
        return node as MeshInstance3D
    if node is Node3D:
        return (node as Node3D).get_node_or_null("Visual") as MeshInstance3D
    return null
