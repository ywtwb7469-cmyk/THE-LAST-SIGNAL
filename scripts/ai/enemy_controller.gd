extends CharacterBrain
class_name EnemyController

@export var attack_range := 1.7
@export var attack_damage := 8.0
@export var max_health := 60.0
@export var objective_id := ""
@export_enum("Infected", "ShadeStalker", "SecuritySentinel", "Hunter") var enemy_variant := "Infected"

var health := 60.0
var attack_timer := 0.0
var defeated := false

func _ready() -> void:
    _apply_variant()
    var difficulty := GameState.difficulty
    if difficulty == "story":
        max_health *= 0.8
        attack_damage *= 0.8
        run_speed *= 0.9
    elif difficulty == "hard":
        max_health *= 1.3
        attack_damage *= 1.2
        run_speed *= 1.1
    health = max_health
    is_hostile = true
    AudioManager.noise_emitted.connect(_on_noise_emitted)

func _physics_process(delta: float) -> void:
    if defeated:
        return
    var player := get_tree().get_first_node_in_group("player") as Node3D
    if is_instance_valid(player):
        var effective_detection := detection_range * (0.55 if bool(player.get("is_stealthed")) else 1.0)
        var can_see_player := global_position.distance_to(player.global_position) <= effective_detection and _has_line_of_sight(player)
        if can_see_player:
            see_target(player)
        elif target == player and state == BrainState.CHASE:
            target = null
            state = BrainState.INVESTIGATE
        if global_position.distance_to(player.global_position) <= attack_range and _has_line_of_sight(player):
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

func _has_line_of_sight(candidate: Node3D) -> bool:
    if not is_instance_valid(candidate):
        return false
    var origin := global_position + Vector3.UP * 1.25
    var destination := candidate.global_position + Vector3.UP * 1.0
    var query := PhysicsRayQueryParameters3D.create(origin, destination)
    query.exclude = [get_rid()]
    query.collide_with_areas = false
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty():
        return true
    var collider = hit.get("collider")
    return collider == candidate or (collider is Node and candidate.is_ancestor_of(collider))

func _on_noise_emitted(world_position: Vector3, strength: float, noise_kind: String) -> void:
    if defeated or noise_kind not in ["footstep", "footstep_wet", "footstep_tile", "footstep_gravel", "footstep_metal", "footstep_stone", "shot", "reload", "interact", "door"]:
        return
    hear_noise(world_position, strength)

func _apply_variant() -> void:
    var body_material := StandardMaterial3D.new()
    var eye_material := StandardMaterial3D.new()
    body_material.roughness = 0.94
    eye_material.emission_enabled = true
    eye_material.emission_energy_multiplier = 1.8
    match enemy_variant:
        "Infected":
            body_material.albedo_color = Color(0.10, 0.12, 0.12)
            eye_material.albedo_color = Color(0.55, 0.015, 0.008)
            eye_material.emission = Color(0.8, 0.015, 0.005)
        "ShadeStalker":
            body_material.albedo_color = Color(0.025, 0.045, 0.075)
            eye_material.albedo_color = Color(0.02, 0.32, 0.55)
            eye_material.emission = Color(0.015, 0.45, 0.85)
        "SecuritySentinel":
            body_material.albedo_color = Color(0.20, 0.24, 0.28)
            body_material.metallic = 0.72
            body_material.roughness = 0.42
            eye_material.albedo_color = Color(0.02, 0.25, 0.65)
            eye_material.emission = Color(0.02, 0.35, 0.9)
        "Hunter":
            body_material.albedo_color = Color(0.18, 0.055, 0.035)
            eye_material.albedo_color = Color(0.7, 0.18, 0.015)
            eye_material.emission = Color(0.9, 0.16, 0.01)
    match enemy_variant:
        "Infected":
            detection_range = 9.0
            hearing_range = 10.0
            run_speed = 2.1
            attack_damage = 9.0
        "ShadeStalker":
            detection_range = 10.0
            hearing_range = 22.0
            run_speed = 3.0
            attack_damage = 11.0
        "SecuritySentinel":
            detection_range = 18.0
            hearing_range = 14.0
            run_speed = 2.35
            attack_damage = 13.0
        "Hunter":
            detection_range = 15.0
            hearing_range = 18.0
            run_speed = 3.6
            attack_damage = 16.0
    for node_name in ["Torso", "Head", "LeftArm", "RightArm", "LeftLeg", "RightLeg"]:
        var mesh_node := _get_actor_mesh(node_name)
        if mesh_node != null:
            mesh_node.material_override = body_material
    for node_name in ["LeftEye", "RightEye"]:
        var mesh_node := _get_actor_mesh(node_name)
        if mesh_node != null:
            mesh_node.material_override = eye_material
    var torso := get_node_or_null("Torso") as Node3D
    var head := get_node_or_null("Head") as Node3D
    var left_arm := get_node_or_null("LeftArm") as Node3D
    var right_arm := get_node_or_null("RightArm") as Node3D
    match enemy_variant:
        "ShadeStalker":
            if torso != null:
                torso.scale = Vector3(0.82, 1.18, 0.82)
            if head != null:
                head.scale = Vector3(0.9, 1.0, 0.9)
            if left_arm != null:
                left_arm.scale.y = 1.12
            if right_arm != null:
                right_arm.scale.y = 1.12
        "SecuritySentinel":
            if torso != null:
                torso.scale = Vector3(1.18, 1.08, 1.12)
            if left_arm != null:
                left_arm.scale = Vector3(1.12, 1.12, 1.12)
            if right_arm != null:
                right_arm.scale = Vector3(1.12, 1.12, 1.12)
        "Hunter":
            if torso != null:
                torso.scale = Vector3(0.92, 1.12, 0.92)
            if head != null:
                head.scale = Vector3(0.95, 1.05, 0.95)
    _build_variant_details(body_material, eye_material)

func _build_variant_details(body_material: StandardMaterial3D, eye_material: StandardMaterial3D) -> void:
    match enemy_variant:
        "ShadeStalker":
            _add_enemy_spike("ShadeClawLeft", Vector3(-0.43, -0.08, -0.16), -0.34, eye_material)
            _add_enemy_spike("ShadeClawRight", Vector3(0.43, -0.08, -0.16), 0.34, eye_material)
            _add_enemy_box("ShadeBackRidge", Vector3(0.0, 0.24, 0.31), Vector3(0.52, 0.7, 0.12), body_material)
        "SecuritySentinel":
            _add_enemy_box("SentinelChestPlate", Vector3(0.0, 0.18, -0.36), Vector3(0.62, 0.62, 0.12), body_material)
            _add_enemy_box("SentinelVisor", Vector3(0.0, 0.72, -0.24), Vector3(0.42, 0.14, 0.055), eye_material)
            _add_enemy_box("SentinelShoulderLeft", Vector3(-0.48, 0.34, 0.0), Vector3(0.28, 0.28, 0.34), body_material)
            _add_enemy_box("SentinelShoulderRight", Vector3(0.48, 0.34, 0.0), Vector3(0.28, 0.28, 0.34), body_material)
        "Hunter":
            _add_enemy_spike("HunterShoulderLeft", Vector3(-0.48, 0.48, 0.0), -0.52, eye_material)
            _add_enemy_spike("HunterShoulderRight", Vector3(0.48, 0.48, 0.0), 0.52, eye_material)
            _add_enemy_box("HunterChestScar", Vector3(0.0, 0.22, -0.38), Vector3(0.08, 0.68, 0.045), eye_material)

func _add_enemy_box(node_name: String, local_position: Vector3, dimensions: Vector3, material: Material) -> void:
    var mesh := MeshInstance3D.new()
    mesh.name = node_name
    mesh.position = local_position
    var box := BoxMesh.new()
    box.size = dimensions
    mesh.mesh = box
    mesh.material_override = material
    mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(mesh)

func _add_enemy_spike(node_name: String, local_position: Vector3, lean: float, material: Material) -> void:
    var mesh := MeshInstance3D.new()
    mesh.name = node_name
    mesh.position = local_position
    mesh.rotation.z = lean
    var spike := CylinderMesh.new()
    spike.top_radius = 0.012
    spike.bottom_radius = 0.11
    spike.height = 0.42
    spike.radial_segments = 6
    mesh.mesh = spike
    mesh.material_override = material
    mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(mesh)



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
