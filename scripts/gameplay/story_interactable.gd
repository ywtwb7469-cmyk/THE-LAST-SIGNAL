extends Area3D
class_name StoryInteractable

@export var item_id := ""
@export var clue_id := ""
@export var objective_id := ""
@export var objective_ids: Array[String] = []
@export var dialogue_id := ""
@export var one_shot := true
@export_multiline var message := "You found something."

var used := false
var _dialogue_started := false

func _ready() -> void:
	MissionManager.mission_started.connect(_on_mission_started)
	_try_complete_objective()

func interact(_actor: Node3D) -> bool:
	if used and one_shot:
		return false
	used = true
	if not item_id.is_empty():
		GameState.add_item(item_id)
	if not clue_id.is_empty():
		GameState.add_clue(clue_id)
	if objective_id.is_empty() and objective_ids.is_empty() and dialogue_id.is_empty():
		MissionManager.complete_next_objective()
	_try_complete_objective()
	if not dialogue_id.is_empty() and objective_id.is_empty() and objective_ids.is_empty():
		_dialogue_started = DialogueManager.load_dialogue(dialogue_id)
	AudioManager.play_sfx("pickup", global_position)
	return true

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_complete_objective()

func _try_complete_objective() -> void:
	if MissionManager.active_mission_id.is_empty():
		return
	var targets := objective_ids.duplicate()
	if not objective_id.is_empty() and not targets.has(objective_id):
		targets.append(objective_id)
	var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
	var objective_is_active := targets.is_empty()
	for target_id in targets:
		for objective in mission.get("objectives", []):
			if str(objective.get("id", "")) == target_id:
				objective_is_active = true
				if not bool(objective.get("completed", false)):
					MissionManager.complete_objective(target_id)
				break
	if used and objective_is_active and not dialogue_id.is_empty() and not _dialogue_started and DialogueManager.active_node_id.is_empty():
		_dialogue_started = DialogueManager.load_dialogue(dialogue_id)
