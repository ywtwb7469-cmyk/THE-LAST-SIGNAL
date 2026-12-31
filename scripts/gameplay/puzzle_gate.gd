extends StaticBody3D
class_name PuzzleGate

@export var required_puzzle_id := ""
@export var lift_distance := 3.2
@export var open_duration := 1.0
@export var objective_id := ""

var is_open := false

func _ready() -> void:
	PuzzleManager.puzzle_solved.connect(_on_puzzle_solved)
	MissionManager.mission_started.connect(_on_mission_started)
	# Defer restoration until every puzzle node in the chapter has registered.
	call_deferred("_restore_gate_state")

func _restore_gate_state() -> void:
	if not required_puzzle_id.is_empty() and PuzzleManager.is_solved(required_puzzle_id):
		_open_gate()

func _on_puzzle_solved(puzzle_id: String) -> void:
	if puzzle_id == required_puzzle_id:
		_open_gate()

func _open_gate() -> void:
	if is_open:
		return
	is_open = true
	_try_complete_objective()
	var collision := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collision != null:
		collision.set_deferred("disabled", true)
	if is_inside_tree() and open_duration > 0.0:
		var tween := create_tween()
		tween.tween_property(self, "position:y", position.y + lift_distance, open_duration)
		AudioManager.play_sfx("door", global_position)

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_complete_objective()

func _try_complete_objective() -> void:
	if not is_open or objective_id.is_empty() or MissionManager.active_mission_id.is_empty():
		return
	var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
	for objective in mission.get("objectives", []):
		if str(objective.get("id", "")) == objective_id and not bool(objective.get("completed", false)):
			MissionManager.complete_objective(objective_id)
			return
