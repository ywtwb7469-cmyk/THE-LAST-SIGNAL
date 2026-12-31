extends Node
## Lightweight procedural body animation shared by humanoid actors.
@export var walk_cycle_speed: float = 7.2
@export var run_cycle_speed: float = 10.5
@export var idle_breath_amount: float = 0.012
@export var walk_swing_amount: float = 0.42
@export var bob_amount: float = 0.035

var _clock: float = 0.0
var _torso_base_y: float = 0.0
var _initialized: bool = false
var _has_stealth_property: bool = false
var _stealth_blend: float = 0.0

func _ready() -> void:
	var actor := get_parent() as CharacterBody3D
	if actor == null:
		return
	for property_info in actor.get_property_list():
		if property_info.name == "is_stealthed":
			_has_stealth_property = true
			break

func _process(delta: float) -> void:
	var actor := get_parent() as CharacterBody3D
	if actor == null:
		return
	var torso := actor.get_node_or_null("Torso") as Node3D
	var left_arm := actor.get_node_or_null("LeftArm") as Node3D
	var right_arm := actor.get_node_or_null("RightArm") as Node3D
	var left_leg := actor.get_node_or_null("LeftLeg") as Node3D
	var right_leg := actor.get_node_or_null("RightLeg") as Node3D
	var head := actor.get_node_or_null("Head") as Node3D
	if not _initialized and torso != null:
		_torso_base_y = torso.position.y
		_initialized = true
	var horizontal_speed := Vector2(actor.velocity.x, actor.velocity.z).length()
	var target_stealth := 1.0 if _has_stealth_property and bool(actor.get("is_stealthed")) else 0.0
	_stealth_blend = move_toward(_stealth_blend, target_stealth, delta * 4.0)
	var movement := clampf(horizontal_speed / 3.8, 0.0, 1.0)
	movement *= lerpf(1.0, 0.72, _stealth_blend)
	var cycle_speed := lerpf(walk_cycle_speed, run_cycle_speed, clampf((horizontal_speed - 2.4) / 2.2, 0.0, 1.0))
	_clock += delta * lerpf(1.7, cycle_speed, movement)
	var stride := sin(_clock) * movement
	var breath := sin(_clock * 0.48) * idle_breath_amount
	if torso != null:
		torso.position.y = _torso_base_y + breath + absf(stride) * bob_amount - 0.16 * _stealth_blend
		torso.rotation.z = lerpf(torso.rotation.z, sin(_clock) * 0.025 * movement, delta * 8.0)
	if left_arm != null:
		left_arm.rotation.x = lerpf(left_arm.rotation.x, stride * walk_swing_amount - 0.12 * _stealth_blend, delta * 10.0)
	if right_arm != null:
		right_arm.rotation.x = lerpf(right_arm.rotation.x, -stride * walk_swing_amount - 0.12 * _stealth_blend, delta * 10.0)
	if left_leg != null:
		left_leg.rotation.x = lerpf(left_leg.rotation.x, -stride * walk_swing_amount * 0.72, delta * 10.0)
	if right_leg != null:
		right_leg.rotation.x = lerpf(right_leg.rotation.x, stride * walk_swing_amount * 0.72, delta * 10.0)
	if head != null:
		head.rotation.z = lerpf(head.rotation.z, -sin(_clock * 0.5) * 0.012, delta * 3.0)
