extends Area3D
class_name StoryInteractable

@export var item_id := ""
@export var clue_id := ""
@export var objective_id := ""
@export var one_shot := true
@export_multiline var message := "You found something."

var used := false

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
	if objective_id.is_empty():
		MissionManager.complete_next_objective()
	else:
		_try_complete_objective()
	AudioManager.play_sfx("pickup", global_position)
	return true

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_complete_objective()

func _try_complete_objective() -> void:
	if objective_id.is_empty() or MissionManager.active_mission_id.is_empty():
		return
	var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
	for objective in mission.get("objectives", []):
		if str(objective.get("id", "")) == objective_id and not bool(objective.get("completed", false)):
			MissionManager.complete_objective(objective_id)
			return
