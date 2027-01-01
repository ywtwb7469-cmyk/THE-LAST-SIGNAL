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
var _face_eye_nodes: Array[MeshInstance3D] = []
var _blink_timer: float = 1.8
var _blink_phase: float = 0.0
var _blink_amount: float = 0.0
var _skin_material: StandardMaterial3D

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
	_build_human_surface_features(actor)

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
	_animate_face(delta)


# Organic, vertex-authored character surfaces. No primitive mesh resources are used.
func _build_human_surface_features(actor: CharacterBody3D) -> void:
	var head := actor.get_node_or_null("Head") as Node3D
	if head == null or head.has_meta("human_surface_built"):
		return
	head.set_meta("human_surface_built", true)
	var actor_name := actor.name.to_lower()
	var skin_tone := Color(0.57, 0.39, 0.30, 1.0)
	if "sara" in actor_name:
		skin_tone = Color(0.66, 0.47, 0.37, 1.0)
	elif "enemy" in actor_name or "infect" in actor_name:
		skin_tone = Color(0.43, 0.48, 0.39, 1.0)
	elif "boss" in actor_name:
		skin_tone = Color(0.48, 0.34, 0.29, 1.0)
	_skin_material = StandardMaterial3D.new()
	_skin_material.albedo_color = skin_tone
	_skin_material.roughness = 0.82
	_skin_material.metallic = 0.0
	_skin_material.subsurf_scattering_enabled = true
	_skin_material.subsurf_scattering_strength = 0.18

	var head_mesh := head.get_node_or_null("Visual") as MeshInstance3D
	if head_mesh == null:
		head_mesh = head as MeshInstance3D
	var body_scale := 1.0 if not "boss" in actor_name else 1.72
	if head_mesh != null:
		head_mesh.mesh = _make_organic_surface(Vector3(0.205, 0.245, 0.19) * body_scale, 32, 20)
		head_mesh.material_override = _skin_material
	_replace_part_with_profile(actor, "Torso", _torso_profile(body_scale))
	_replace_part_with_profile(actor, "LeftArm", _arm_profile(body_scale))
	_replace_part_with_profile(actor, "RightArm", _arm_profile(body_scale))
	_replace_part_with_profile(actor, "LeftLeg", _leg_profile(body_scale))
	_replace_part_with_profile(actor, "RightLeg", _leg_profile(body_scale)
	var old_mouth := head.get_node_or_null("Mouth") as MeshInstance3D
	if old_mouth != null:
		old_mouth.visible = false
	var hair := head.get_node_or_null("Hair") as MeshInstance3D
	if hair != null:
		hair.mesh = _make_organic_surface(Vector3(0.216, 0.125, 0.202) * body_scale, 28, 16)
		hair.position = Vector3(0.0, 0.145, 0.005)

	var eye_white := StandardMaterial3D.new()
	eye_white.albedo_color = Color(0.88, 0.84, 0.76, 1.0)
	eye_white.roughness = 0.28
	var iris_material := StandardMaterial3D.new()
	iris_material.albedo_color = Color(0.16, 0.095, 0.055, 1.0)
	iris_material.roughness = 0.32
	var pupil_material := StandardMaterial3D.new()
	pupil_material.albedo_color = Color(0.012, 0.009, 0.008, 1.0)
	pupil_material.roughness = 0.18
	var brow_material := StandardMaterial3D.new()
	brow_material.albedo_color = Color(0.055, 0.035, 0.027, 1.0)
	brow_material.roughness = 0.94
	var mouth_material := StandardMaterial3D.new()
	mouth_material.albedo_color = Color(0.12, 0.035, 0.032, 1.0)
	mouth_material.roughness = 0.78

	for side in [-1.0, 1.0]:
		var eye_name := "LeftEye" if side < 0.0 else "RightEye"
		var eye := head.get_node_or_null(eye_name) as MeshInstance3D
		if eye != null:
			eye.position = Vector3(side * 0.073, 0.035, -0.171) * body_scale
			eye.scale = Vector3.ONE
			eye.mesh = _make_organic_surface(Vector3(0.039, 0.026, 0.018) * body_scale, 20, 12)
			eye.material_override = eye_white
			_face_eye_nodes.append(eye)
			_add_face_surface(eye, "Iris", Vector3(0.019, 0.019, 0.009), Vector3(0.0, 0.0, -0.016), iris_material, Vector3.ZERO, body_scale)
			_add_face_surface(eye, "Pupil", Vector3(0.008, 0.012, 0.005), Vector3(0.0, 0.0, -0.023), pupil_material, Vector3.ZERO, body_scale)
			_add_face_surface(eye, "Catchlight", Vector3(0.0035, 0.0045, 0.0025), Vector3(-0.005, 0.006, -0.027), eye_white, Vector3.ZERO, body_scale)
		_add_face_surface(head, "Eyebrow_%s" % eye_name, Vector3(0.052, 0.012, 0.014), Vector3(side * 0.074, 0.091, -0.164), brow_material, Vector3(0.0, 0.0, side * -0.12), body_scale)
		_add_face_surface(head, "Ear_%s" % eye_name, Vector3(0.027, 0.062, 0.035), Vector3(side * 0.198, -0.006, 0.0), _skin_material, Vector3.ZERO, body_scale)
		_add_face_surface(head, "CrowFoot_%s" % eye_name, Vector3(0.014, 0.0035, 0.004), Vector3(side * 0.112, 0.018, -0.181), brow_material, Vector3(0.0, 0.0, side * 0.22), body_scale)

	_add_face_surface(head, "NoseBridge", Vector3(0.026, 0.061, 0.028), Vector3(0.0, -0.002, -0.183), _skin_material, Vector3.ZERO, body_scale)
	_add_face_surface(head, "NoseTip", Vector3(0.032, 0.022, 0.027), Vector3(0.0, -0.045, -0.204), _skin_material, Vector3.ZERO, body_scale)
	_add_face_surface(head, "Mouth", Vector3(0.044, 0.009, 0.009), Vector3(0.0, -0.105, -0.181), mouth_material, Vector3.ZERO, body_scale)
	_add_face_surface(head, "LowerLip", Vector3(0.034, 0.006, 0.008), Vector3(0.0, -0.119, -0.18), _skin_material, Vector3.ZERO, body_scale)
	_add_face_surface(head, "ForeheadCreaseA", Vector3(0.055, 0.0025, 0.002), Vector3(0.0, 0.151, -0.164), brow_material, Vector3.ZERO, body_scale)
	_add_face_surface(head, "ForeheadCreaseB", Vector3(0.039, 0.002, 0.0018), Vector3(0.0, 0.163, -0.16), brow_material, Vector3.ZERO, body_scale)

	var torso := actor.get_node_or_null("Torso") as Node3D
	if torso != null:
		_add_face_surface(torso, "VisibleNeck", Vector3(0.095, 0.15, 0.09), Vector3(0.0, 0.43, 0.0) * body_scale, _skin_material, Vector3.ZERO, body_scale)
	for side in [-1.0, 1.0]:
		var arm_name := "LeftArm" if side < 0.0 else "RightArm"
		var arm := actor.get_node_or_null(arm_name) as Node3D
		if arm != null:
			_add_face_surface(arm, "BareHand", Vector3(0.078, 0.105, 0.066), Vector3(0.0, -0.66, -0.005) * body_scale, _skin_material, Vector3.ZERO, body_scale)
			for finger in range(4):
				var finger_x := (float(finger) - 1.5) * 0.027
				_add_face_surface(arm, "Finger_%d" % finger, Vector3(0.012, 0.048, 0.014), Vector3(finger_x, -0.735, -0.012) * body_scale, _skin_material, Vector3(0.0, 0.0, (float(finger) - 1.5) * 0.035), body_scale)
			_add_face_surface(arm, "Thumb", Vector3(0.018, 0.042, 0.018), Vector3(-side * 0.065, -0.68, -0.012) * body_scale, _skin_material, Vector3(0.0, 0.0, side * 0.55), body_scale)

func _add_face_surface(parent: Node3D, node_name: String, radii: Vector3, local_position: Vector3, material: Material, local_rotation: Vector3 = Vector3.ZERO, scale_factor: float = 1.0) -> MeshInstance3D:
	var feature := MeshInstance3D.new()
	feature.name = node_name
	feature.position = local_position * scale_factor
	feature.rotation = local_rotation
	feature.mesh = _make_organic_surface(radii * scale_factor, 16, 10)
	feature.material_override = material
	feature.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(feature)
	return feature

func _make_organic_surface(radii: Vector3, segments: int, rings: int) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for ring in range(rings + 1):
		var latitude := PI * float(ring) / float(rings)
		var unit_y := cos(latitude)
		var ring_radius := sin(latitude)
		for segment in range(segments + 1):
			var longitude := TAU * float(segment) / float(segments)
			var unit_x := ring_radius * cos(longitude)
			var unit_z := ring_radius * sin(longitude)
			vertices.append(Vector3(unit_x * radii.x, unit_y * radii.y, unit_z * radii.z))
			normals.append(Vector3(unit_x / maxf(radii.x, 0.001), unit_y / maxf(radii.y, 0.001), unit_z / maxf(radii.z, 0.001)).normalized())
			uvs.append(Vector2(float(segment) / float(segments), float(ring) / float(rings)))
	for ring in range(rings):
		for segment in range(segments):
			var a := ring * (segments + 1) + segment
			var b := a + segments + 1
			var c := b + 1
			var d := a + 1
			indices.append_array(PackedInt32Array([a, d, b, d, c, b]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var organic_mesh := ArrayMesh.new()
	organic_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return organic_mesh

func _animate_face(delta: float) -> void:
	if _face_eye_nodes.is_empty():
		return
	_blink_timer -= delta
	if _blink_timer <= 0.0 and _blink_phase <= 0.0:
		_blink_phase = 0.12
		_blink_timer = 2.4 + fmod(_clock * 1.37, 2.8)
	if _blink_phase > 0.0:
		_blink_phase -= delta
		_blink_amount = 1.0 if _blink_phase > 0.055 else clampf(_blink_phase / 0.055, 0.0, 1.0)
	else:
		_blink_amount = move_toward(_blink_amount, 0.0, delta * 18.0)
	for eye in _face_eye_nodes:
		if is_instance_valid(eye):
			eye.scale.y = lerpf(1.0, 0.06, _blink_amount)


func _replace_part_with_profile(actor: CharacterBody3D, part_name: String, profile: Array[Vector3]) -> void:
	var part := actor.get_node_or_null(part_name) as Node3D
	if part == null:
		return
	var visual := part.get_node_or_null("Visual") as MeshInstance3D
	if visual == null:
		visual = part as MeshInstance3D
	if visual == null:
		return
	visual.mesh = _make_profile_surface(profile, 24, 4)

func _torso_profile(scale_factor: float) -> Array[Vector3]:
	return [
		Vector3(0.17, -0.48, 0.115) * scale_factor,
		Vector3(0.22, -0.30, 0.135) * scale_factor,
		Vector3(0.285, -0.08, 0.15) * scale_factor,
		Vector3(0.295, 0.18, 0.145) * scale_factor,
		Vector3(0.245, 0.38, 0.125) * scale_factor,
		Vector3(0.13, 0.49, 0.105) * scale_factor
	]

func _arm_profile(scale_factor: float) -> Array[Vector3]:
	return [
		Vector3(0.065, -0.66, 0.064) * scale_factor,
		Vector3(0.078, -0.48, 0.075) * scale_factor,
		Vector3(0.092, -0.22, 0.085) * scale_factor,
		Vector3(0.115, 0.04, 0.105) * scale_factor,
		Vector3(0.108, 0.25, 0.10) * scale_factor,
		Vector3(0.082, 0.38, 0.08) * scale_factor
	]

func _leg_profile(scale_factor: float) -> Array[Vector3]:
	return [
		Vector3(0.085, -0.44, 0.09) * scale_factor,
		Vector3(0.105, -0.22, 0.105) * scale_factor,
		Vector3(0.13, 0.02, 0.12) * scale_factor,
		Vector3(0.145, 0.25, 0.13) * scale_factor,
		Vector3(0.12, 0.43, 0.11) * scale_factor
	]

func _make_profile_surface(profile: Array[Vector3], segments: int, subdivisions: int) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var rings: Array[Vector3] = []
	for section in range(profile.size() - 1):
		for step in range(subdivisions):
			rings.append(profile[section].lerp(profile[section + 1], float(step) / float(subdivisions)))
	rings.append(profile[profile.size() - 1])
	for ring_index in range(rings.size()):
		var section := rings[ring_index]
		var previous := rings[maxi(0, ring_index - 1)]
		var following := rings[mini(rings.size() - 1, ring_index + 1)]
		var slope_x := (following.x - previous.x) / maxf(following.y - previous.y, 0.001)
		var slope_z := (following.z - previous.z) / maxf(following.y - previous.y, 0.001)
		for segment in range(segments + 1):
			var angle := TAU * float(segment) / float(segments)
			var radial_x := cos(angle)
			var radial_z := sin(angle)
			vertices.append(Vector3(radial_x * section.x, section.y, radial_z * section.z))
			normals.append(Vector3(radial_x / maxf(section.x, 0.001), -slope_x * absf(radial_x) - slope_z * absf(radial_z), radial_z / maxf(section.z, 0.001)).normalized())
			uvs.append(Vector2(float(segment) / float(segments), float(ring_index) / float(rings.size() - 1)))
	for ring_index in range(rings.size() - 1):
		for segment in range(segments):
			var a := ring_index * (segments + 1) + segment
			var b := a + segments + 1
			var c := b + 1
			var d := a + 1
			indices.append_array(PackedInt32Array([a, d, b, d, c, b]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var profile_mesh := ArrayMesh.new()
	profile_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return profile_mesh
