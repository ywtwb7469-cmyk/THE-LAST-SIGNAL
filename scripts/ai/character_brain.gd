extends CharacterBody3D
class_name CharacterBrain

enum BrainState { IDLE, PATROL, INVESTIGATE, ALERT, CHASE, ATTACK, FLEE, TALK, DISABLED }

@export var walk_speed := 2.0
@export var run_speed := 4.0
@export var detection_range := 12.0
@export var hearing_range := 9.0
@export var is_hostile := true
@export var melee_damage := 8.0
@export var melee_range := 1.65
@export var attack_interval := 1.8
@export var can_melee_attack := true

var state: BrainState = BrainState.IDLE
var target: Node3D
var last_known_position := Vector3.ZERO
var gravity := 18.0
var _animation_clock := 0.0
var _footstep_timer := 0.0
var _sight_timer := 0.0
var _attack_cooldown := 0.0
@export var sight_check_interval := 0.25

func _ready() -> void:
    if is_hostile:
        add_to_group("enemies")

func hear_noise(world_position: Vector3, strength: float = 1.0) -> void:
    if global_position.distance_to(world_position) <= hearing_range * strength:
        last_known_position = world_position
        if state != BrainState.DISABLED:
            state = BrainState.INVESTIGATE

func see_target(candidate: Node3D) -> void:
    if candidate == null or state == BrainState.DISABLED:
        return
    if global_position.distance_to(candidate.global_position) <= detection_range:
        target = candidate
        last_known_position = candidate.global_position
        state = BrainState.CHASE if is_hostile else BrainState.ALERT

func _physics_process(delta: float) -> void:
    if state == BrainState.DISABLED:
        velocity = Vector3.ZERO
        return
    _sight_timer = maxf(0.0, _sight_timer - delta)
    if is_hostile and _sight_timer <= 0.0:
        _sight_timer = maxf(0.05, sight_check_interval)
        var player := get_tree().get_first_node_in_group("player") as Node3D
        if is_instance_valid(player) and _can_see_candidate(player):
            see_target(player)
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    match state:
        BrainState.IDLE, BrainState.TALK, BrainState.ALERT:
            velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0 * delta)
            velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0 * delta)
        BrainState.INVESTIGATE:
            _move_toward_point(last_known_position, walk_speed, delta)
            if global_position.distance_to(last_known_position) < 1.0:
                velocity.x = 0.0
                velocity.z = 0.0
                target = null
                state = BrainState.IDLE
        BrainState.CHASE:
            if is_instance_valid(target):
                last_known_position = target.global_position
                if can_melee_attack and global_position.distance_to(target.global_position) <= melee_range and _can_see_candidate(target):
                    velocity.x = move_toward(velocity.x, 0.0, run_speed * 6.0 * delta)
                    velocity.z = move_toward(velocity.z, 0.0, run_speed * 6.0 * delta)
                    state = BrainState.ATTACK
                else:
                    _move_toward_point(last_known_position, run_speed, delta)
            else:
                state = BrainState.INVESTIGATE
        BrainState.ATTACK:
            if not is_instance_valid(target):
                state = BrainState.INVESTIGATE
            elif global_position.distance_to(target.global_position) > melee_range * 1.25 or not _can_see_candidate(target):
                state = BrainState.CHASE
                _move_toward_point(target.global_position, run_speed, delta)
            else:
                velocity.x = move_toward(velocity.x, 0.0, run_speed * 6.0 * delta)
                velocity.z = move_toward(velocity.z, 0.0, run_speed * 6.0 * delta)
                if _attack_cooldown <= 0.0:
                    var target_combat := target.get_node_or_null("CombatComponent")
                    if target_combat != null and target_combat.has_method("apply_damage"):
                        target_combat.apply_damage(maxf(0.0, melee_damage))
                        AudioManager.play_sfx("damage", target.global_position)
                    _attack_cooldown = maxf(0.35, attack_interval)
        BrainState.FLEE:
            if is_instance_valid(target):
                var away := (global_position - target.global_position).normalized()
                velocity.x = away.x * run_speed
                velocity.z = away.z * run_speed
    var face_point := last_known_position
    if is_instance_valid(target) and state == BrainState.CHASE:
        face_point = target.global_position
    if state in [BrainState.CHASE, BrainState.INVESTIGATE, BrainState.ATTACK]:
        var face_direction := face_point - global_position
        face_direction.y = 0.0
        if face_direction.length_squared() > 0.04:
            var target_yaw := atan2(-face_direction.x, -face_direction.z)
            rotation.y = lerp_angle(rotation.y, target_yaw, delta * 6.0)
    move_and_slide()
    _animate_character(delta)
    var moving_speed := Vector2(velocity.x, velocity.z).length()
    if is_on_floor() and moving_speed > 0.5:
        _footstep_timer += delta
        if _footstep_timer >= 0.58:
            _footstep_timer = 0.0
            AudioManager.play_sfx("footstep", global_position, 0.62, false)
    else:
        _footstep_timer = 0.0

func _can_see_candidate(candidate: Node3D) -> bool:
    if not is_instance_valid(candidate):
        return false
    var effective_range := detection_range
    if bool(candidate.get("is_stealthed")):
        effective_range *= 0.65
    if global_position.distance_to(candidate.global_position) > effective_range:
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

func _animate_character(delta: float) -> void:
    var speed := Vector2(velocity.x, velocity.z).length()
    var swing := 0.0
    if speed > 0.15:
        _animation_clock += delta * speed * 2.4
        swing = sin(_animation_clock) * 0.42
    else:
        _animation_clock = lerpf(_animation_clock, 0.0, delta * 3.5)
    var left_leg := get_node_or_null("LeftLeg") as Node3D
    var right_leg := get_node_or_null("RightLeg") as Node3D
    var left_arm := get_node_or_null("LeftArm") as Node3D
    var right_arm := get_node_or_null("RightArm") as Node3D
    if left_leg != null:
        left_leg.rotation.x = swing
    if right_leg != null:
        right_leg.rotation.x = -swing
    if left_arm != null:
        left_arm.rotation.x = -swing * 0.72
    if right_arm != null:
        right_arm.rotation.x = swing * 0.72

func _move_toward_point(point: Vector3, speed: float, delta: float) -> void:
    var direction := point - global_position
    direction.y = 0.0
    direction = direction.normalized()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed

func disable_brain() -> void:
    state = BrainState.DISABLED
    velocity = Vector3.ZERO
