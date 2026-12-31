extends CharacterBrain
class_name StoryNPC

@export var display_name := "SURVIVOR"
@export var dialogue_id := ""
@export var evidence_on_first_talk := ""
@export var objective_id := ""
@export var objective_ids: Array[String] = []

var _has_spoken := false

func _ready() -> void:
	is_hostile = false
	state = BrainState.IDLE
	_apply_appearance()
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	MissionManager.mission_started.connect(_on_mission_started)
	_try_complete_objectives()

func interact(_actor: Node3D) -> bool:
	if dialogue_id.is_empty() or DialogueManager.active_node_id != "":
		return false
	state = BrainState.TALK
	var started := DialogueManager.load_dialogue(dialogue_id)
	if started and not _has_spoken:
		_has_spoken = true
		if not evidence_on_first_talk.is_empty():
			GameState.add_clue(evidence_on_first_talk)
		_try_complete_objectives()
	return started

func _on_dialogue_finished(finished_id: String) -> void:
	if finished_id == dialogue_id:
		state = BrainState.IDLE

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_complete_objectives()

func _try_complete_objectives() -> void:
	if not _has_spoken:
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
	if display_name.to_upper() == "YOUNES":
		jacket.albedo_color = Color(0.20, 0.24, 0.19)
	else:
		jacket.albedo_color = Color(0.18, 0.12, 0.11)
	for node_name in ["Torso", "LeftArm", "RightArm"]:
		var mesh_node := get_node_or_null(node_name) as MeshInstance3D
		if mesh_node != null:
			mesh_node.material_override = jacket
	for node_name in ["LeftLeg", "RightLeg"]:
		var mesh_node := get_node_or_null(node_name) as MeshInstance3D
		if mesh_node != null:
			mesh_node.material_override = pants
	var head := get_node_or_null("Head") as MeshInstance3D
	if head != null:
		head.material_override = skin
