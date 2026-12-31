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
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)

func interact(_actor: Node3D) -> bool:
	if dialogue_id.is_empty() or DialogueManager.active_node_id != "":
		return false
	state = BrainState.TALK
	var started := DialogueManager.load_dialogue(dialogue_id)
	if started and not _has_spoken:
		_has_spoken = true
		if not evidence_on_first_talk.is_empty():
			GameState.add_clue(evidence_on_first_talk)
		if not objective_id.is_empty():
			MissionManager.complete_objective(objective_id)
		for target_id in objective_ids:
			MissionManager.complete_objective(target_id)
	return started

func _on_dialogue_finished(finished_id: String) -> void:
	if finished_id == dialogue_id:
		state = BrainState.IDLE
