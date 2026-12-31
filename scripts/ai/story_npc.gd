extends CharacterBrain
class_name StoryNPC

@export var display_name := "SURVIVOR"
@export var masked_appearance := false
@export var dialogue_id := ""
@export var evidence_on_first_talk := ""
@export var objective_id := ""
@export var objective_ids: Array[String] = []
@export var followup_dialogue_id := ""
@export var followup_required_item_ids: Array[String] = []
@export var followup_required_clue_ids: Array[String] = []

var _has_spoken := false
var _followup_spoken := false
var _pending_dialogue_id := ""

func _ready() -> void:
	is_hostile = false
	state = BrainState.IDLE
	_apply_appearance()
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	MissionManager.mission_started.connect(_on_mission_started)
	_try_complete_objectives()

func interact(_actor: Node3D) -> bool:
	if DialogueManager.active_node_id != "":
		return false
	var selected_dialogue := dialogue_id
	var is_followup := _has_spoken
	if is_followup:
		if _followup_spoken or followup_dialogue_id.is_empty() or not _followup_requirements_met():
			return false
		selected_dialogue = followup_dialogue_id
	state = BrainState.TALK
	var started := DialogueManager.load_dialogue(selected_dialogue)
	if started and not is_followup:
		_has_spoken = true
		if not evidence_on_first_talk.is_empty():
			GameState.add_clue(evidence_on_first_talk)
		_pending_dialogue_id = selected_dialogue
	elif started and is_followup:
		_followup_spoken = true
	return started

func _followup_requirements_met() -> bool:
	for item_id in followup_required_item_ids:
		if not GameState.has_item(item_id):
			return false
	for clue_id in followup_required_clue_ids:
		if not GameState.clues.has(clue_id):
			return false
	return true

func _on_dialogue_finished(finished_id: String) -> void:
	if finished_id == dialogue_id or finished_id == followup_dialogue_id:
		state = BrainState.IDLE
	if not _pending_dialogue_id.is_empty() and finished_id == _pending_dialogue_id:
		_pending_dialogue_id = ""
		_try_complete_objectives()

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_complete_objectives()

func _try_complete_objectives() -> void:
	if not _has_spoken or not _pending_dialogue_id.is_empty():
		return
	if not objective_id.is_empty():
		MissionManager.complete_objective(objective_id)
	for target_id in objective_ids:
		MissionManager.complete_objective(target_id)

func _apply_appearance() -> void:
	var jacket := StandardMaterial3D.new()
	var pants := StandardMaterial3D.new()
	var skin := StandardMaterial3D.new()
	jacket.roughness = 0.88
	pants.albedo_color = Color(0.055, 0.065, 0.08)
	pants.roughness = 0.92
	skin.albedo_color = Color(0.48, 0.34, 0.27)
	skin.roughness = 0.9
	var identity := display_name.to_upper()
	if identity == "YOUNES":
		jacket.albedo_color = Color(0.20, 0.24, 0.19)
	elif identity == "ARMAN":
		jacket.albedo_color = Color(0.18, 0.12, 0.11)
	else:
		jacket.albedo_color = Color(0.12, 0.15, 0.18)
	for node_name in ["Torso", "LeftArm", "RightArm"]:
		var mesh_node := _get_actor_mesh(node_name)
		if mesh_node != null:
			mesh_node.material_override = jacket
	for node_name in ["LeftLeg", "RightLeg"]:
		var mesh_node := _get_actor_mesh(node_name)
		if mesh_node != null:
			mesh_node.material_override = pants
	var head := _get_actor_mesh("Head")
	if head != null:
		if masked_appearance:
			var mask := StandardMaterial3D.new()
			mask.albedo_color = Color(0.012, 0.016, 0.024)
			mask.roughness = 0.38
			mask.metallic = 0.22
			head.material_override = mask
		else:
			head.material_override = skin

	if identity == "YOUNES":
		_add_identity_box("TelecomRadioPack", Vector3(0.0, 0.05, 0.3), Vector3(0.48, 0.58, 0.22), Color(0.055, 0.075, 0.065))
		_add_identity_box("RadioAntennaBase", Vector3(0.16, 0.43, 0.3), Vector3(0.045, 0.18, 0.045), Color(0.32, 0.35, 0.28))
		_add_identity_box("UtilityBelt", Vector3(0.0, -0.3, -0.03), Vector3(0.62, 0.12, 0.34), Color(0.09, 0.075, 0.055))
	elif identity == "ARMAN":
		_add_identity_box("SurvivorScarf", Vector3(0.0, 0.39, -0.02), Vector3(0.56, 0.14, 0.34), Color(0.36, 0.20, 0.12))
		_add_identity_box("FamilySatchel", Vector3(0.34, 0.02, 0.24), Vector3(0.32, 0.42, 0.18), Color(0.12, 0.085, 0.055))

func _add_identity_box(node_name: String, local_position: Vector3, dimensions: Vector3, color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	var mesh := MeshInstance3D.new()
	mesh.name = node_name
	mesh.position = local_position
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	mesh.material_override = material
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)


func _get_actor_mesh(node_name: String) -> MeshInstance3D:
	var node := get_node_or_null(node_name)
	if node is MeshInstance3D:
		return node as MeshInstance3D
	if node is Node3D:
		return (node as Node3D).get_node_or_null("Visual") as MeshInstance3D
	return null
