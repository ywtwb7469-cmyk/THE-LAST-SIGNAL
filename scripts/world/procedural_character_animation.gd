extends Node
## Lightweight procedural joint animation shared by humanoid actors.
## Visual meshes are wrapped in pivots at runtime so limbs rotate from their joints.
@export var walk_cycle_speed: float = 7.2
@export var run_cycle_speed: float = 10.5
@export var idle_breath_amount: float = 0.012
@export var walk_swing_amount: float = 0.42
@export var bob_amount: float = 0.035

var _clock: float = 0.0
var _torso_base_y: float = 0.0
var _torso_base_rotation := Vector3.ZERO
var _initialized: bool = false
var _has_stealth_property: bool = false
var _stealth_blend: float = 0.0
var _base_rotations: Dictionary = {}

func _ready() -> void:
	var actor := get_parent() as CharacterBody3D
	if actor == null:
		return
	for property_info in actor.get_property_list():
		if property_info.name == "is_stealthed":
			_has_stealth_property = true
			break
	call_deferred("_initialize_actor", actor)

func _initialize_actor(actor: CharacterBody3D) -> void:
	if not is_instance_valid(actor) or not is_inside_tree():
		return
	for part_name in ["LeftArm", "RightArm", "LeftLeg", "RightLeg", "Head"]:
		var joint := _ensure_joint_pivot(actor, part_name)
		if joint != null:
			_base_rotations[part_name] = joint.rotation
	var torso := actor.get_node_or_null("Torso") as Node3D
	if torso != null:
		_torso_base_y = torso.position.y
		_torso_base_rotation = torso.rotation
		_initialized = true
	_attach_head_details(actor)
	_attach_equipment_details(actor)

func _attach_equipment_details(actor: CharacterBody3D) -> void:
	# Keep clothing and carried equipment attached to the animated body part.
	# Reparenting with keep_global_transform preserves the authored scene placement.
	var attachment_groups := {
		"Torso": ["Backpack", "ChestStrap", "UtilityPouch", "BackpackTopFlap", "BackpackStrapLeft", "BackpackStrapRight", "ChestStrapBuckle", "JacketCollar", "ChestRadio", "RadioAntenna", "UtilityBelt", "JacketHem", "ShoulderBag", "ShoulderBagFlap", "ShoulderBagStrap", "ShoulderBagBuckle", "JacketZipper", "WaistUtilityPouch", "TornChestLayer", "TornShoulderLeft", "TornShoulderRight", "NeckCollar", "ShoulderGrowthLeft", "ShoulderGrowthRight", "RibbedClothPanel"],
		"LeftArm": ["TornSleeveLeft"],
		"RightArm": ["TornSleeveRight"],
		"LeftLeg": ["LeftBoot", "LeftKneePad", "LeftShinTear"],
		"RightLeg": ["RightBoot", "RightKneePad", "RightShinTear"]
	}
	for parent_name in attachment_groups:
		var attachment_parent := actor.get_node_or_null(parent_name) as Node3D
		if attachment_parent == null:
			continue
		for detail_name in attachment_groups[parent_name]:
			var detail := actor.get_node_or_null(detail_name) as Node3D
			if detail == null or detail == attachment_parent or detail.get_parent() != actor:
				continue
			detail.reparent(attachment_parent, true)

func _attach_head_details(actor: CharacterBody3D) -> void:
	var head_pivot := actor.get_node_or_null("Head") as Node3D
	if head_pivot == null:
		return
	# Keep facial details attached to the animated head instead of the actor root.
	for detail_name in ["Hair", "LeftEye", "RightEye", "Mouth", "DoctorFacePlate", "FacePlate", "SentinelVisor"]:
		var detail := actor.get_node_or_null(detail_name) as Node3D
		if detail == null or detail == head_pivot or detail.get_parent() != actor:
			continue
		detail.reparent(head_pivot, true)

func _ensure_joint_pivot(actor: CharacterBody3D, part_name: String) -> Node3D:
	var existing := actor.get_node_or_null(part_name)
	if existing == null:
		return null
	if existing is Node3D and not (existing is MeshInstance3D):
		return existing as Node3D
	if not (existing is MeshInstance3D):
		return null
	var visual := existing as MeshInstance3D
	var original_transform := visual.transform
	var pivot := Node3D.new()
	pivot.name = part_name + "Pivot"
	actor.add_child(pivot)
	actor.remove_child(visual)
	visual.name = "Visual"
	pivot.transform = original_transform
	visual.transform = Transform3D.IDENTITY
	if part_name == "LeftArm" or part_name == "RightArm":
		pivot.position.y += 0.28
		visual.position.y -= 0.28
	elif part_name == "LeftLeg" or part_name == "RightLeg":
		pivot.position.y += 0.30
		visual.position.y -= 0.30
	pivot.add_child(visual)
	pivot.name = part_name
	return pivot

func _process(delta: float) -> void:
	if not _initialized:
		return
	var actor := get_parent() as CharacterBody3D
	if actor == null:
		return
	var torso := actor.get_node_or_null("Torso") as Node3D
	var left_arm := actor.get_node_or_null("LeftArm") as Node3D
	var right_arm := actor.get_node_or_null("RightArm") as Node3D
	var left_leg := actor.get_node_or_null("LeftLeg") as Node3D
	var right_leg := actor.get_node_or_null("RightLeg") as Node3D
	var head := actor.get_node_or_null("Head") as Node3D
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
		# Counter-sway and a restrained forward lean give the gait more weight.
		torso.rotation.z = lerpf(torso.rotation.z, _torso_base_rotation.z + sin(_clock) * 0.025 * movement, delta * 8.0)
		torso.rotation.x = lerpf(torso.rotation.x, _torso_base_rotation.x + 0.045 * movement + 0.075 * _stealth_blend, delta * 6.0)
		torso.rotation.y = lerpf(torso.rotation.y, _torso_base_rotation.y + sin(_clock * 0.5) * 0.018 * movement, delta * 5.0)
	if left_arm != null:
		var base: Vector3 = _base_rotations.get("LeftArm", Vector3.ZERO)
		left_arm.rotation.x = lerpf(left_arm.rotation.x, base.x + stride * walk_swing_amount - 0.12 * _stealth_blend, delta * 10.0)
	var idle_arm_sway := sin(_clock * 0.65) * 0.025 * (1.0 - movement)
	if left_arm != null:
		var base: Vector3 = _base_rotations.get("LeftArm", Vector3.ZERO)
		left_arm.rotation.z = lerpf(left_arm.rotation.z, base.z + idle_arm_sway, delta * 4.0)
	if right_arm != null:
		var base: Vector3 = _base_rotations.get("RightArm", Vector3.ZERO)
		right_arm.rotation.z = lerpf(right_arm.rotation.z, base.z - idle_arm_sway, delta * 4.0)
	if left_leg != null:
		var base: Vector3 = _base_rotations.get("LeftLeg", Vector3.ZERO)
		left_leg.rotation.x = lerpf(left_leg.rotation.x, base.x - stride * walk_swing_amount * 0.72, delta * 10.0)
	if right_leg != null:
		var base: Vector3 = _base_rotations.get("RightLeg", Vector3.ZERO)
		right_leg.rotation.x = lerpf(right_leg.rotation.x, base.x + stride * walk_swing_amount * 0.72, delta * 10.0)
	if head != null:
		var base: Vector3 = _base_rotations.get("Head", Vector3.ZERO)
		head.rotation.z = lerpf(head.rotation.z, base.z - sin(_clock * 0.5) * 0.012, delta * 3.0)
		head.rotation.x = lerpf(head.rotation.x, base.x + sin(_clock * 0.5 + 0.7) * 0.018 * movement, delta * 4.0)
