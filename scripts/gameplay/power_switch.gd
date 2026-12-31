extends Area3D
class_name PowerSwitch

@export var switch_id := "power_switch"
@export var required_item_id := ""
@export var required_item_ids: Array[String] = []
@export var objective_id := ""
@export var clue_id := ""
@export var switch_title := "EMERGENCY POWER"

var powered := false

func _ready() -> void:
	input_ray_pickable = true
	MissionManager.mission_started.connect(_on_mission_started)
	if not clue_id.is_empty() and GameState.clues.has(clue_id):
		powered = true
	_try_complete_objective()

func interact(_actor: Node3D) -> bool:
	if powered:
		_show_notice("برق از قبل وصل شده است" if LocalizationManager.language_code == "fa" else "POWER ALREADY RESTORED")
		return true
	if not _has_required_items():
		_show_notice("قطعه موردنیاز را پیدا نکرده‌ای" if LocalizationManager.language_code == "fa" else "REQUIRED COMPONENT MISSING")
		return true
	powered = true
	if not clue_id.is_empty():
		GameState.add_clue(clue_id)
	_try_complete_objective()
	AudioManager.play_sfx("terminal", global_position)
	_show_notice("برق وصل شد" if LocalizationManager.language_code == "fa" else "POWER RESTORED")
	return true

func _has_required_items() -> bool:
	var required := required_item_ids.duplicate()
	if required.is_empty() and not required_item_id.is_empty():
		required.append(required_item_id)
	for item_id in required:
		if not GameState.has_item(item_id):
			return false
	return true

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_complete_objective()

func _try_complete_objective() -> void:
	if not powered or objective_id.is_empty() or MissionManager.active_mission_id.is_empty():
		return
	var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
	for objective in mission.get("objectives", []):
		if str(objective.get("id", "")) == objective_id and not bool(objective.get("completed", false)):
			MissionManager.complete_objective(objective_id)
			return

func _show_notice(message: String) -> void:
	var hud := get_tree().get_first_node_in_group("mobile_hud")
	if hud != null and hud.has_method("show_notice"):
		hud.show_notice(message)
