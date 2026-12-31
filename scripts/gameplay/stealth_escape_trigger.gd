extends Area3D
class_name StealthEscapeTrigger

@export var objective_id := ""
@export var requires_stealth := false
@export var notice_text := "Stay quiet to pass unnoticed."

var _completed := false
var _waiting_for_stealth := false
var _retry_timer := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	MissionManager.mission_started.connect(_on_mission_started)
	_try_restore_completed_state()

func _physics_process(delta: float) -> void:
	if _completed or not _waiting_for_stealth:
		return
	_retry_timer -= delta
	if _retry_timer > 0.0:
		return
	_retry_timer = 0.15
	for body in get_overlapping_bodies():
		_try_complete(body)

func _on_body_entered(body: Node3D) -> void:
	_try_complete(body)

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_restore_completed_state()
	for body in get_overlapping_bodies():
		_try_complete(body)

func _try_restore_completed_state() -> void:
	if objective_id.is_empty() or MissionManager.active_mission_id.is_empty():
		return
	var key := MissionManager.active_mission_id + "::" + objective_id
	_completed = GameState.completed_objectives.has(key) or GameState.completed_objectives.has(objective_id)

func _try_complete(body: Node3D) -> void:
	if _completed or not body.is_in_group("player"):
		return
	if requires_stealth and not bool(body.get("is_stealthed")):
		_waiting_for_stealth = true
		var hud := get_tree().get_first_node_in_group("mobile_hud")
		if hud != null and hud.has_method("show_notice"):
			hud.show_notice("برای عبور بی‌صدا، مخفی‌کاری را فعال کن" if LocalizationManager.language_code == "fa" else notice_text)
		return
	_waiting_for_stealth = false
	_completed = MissionManager.complete_objective(objective_id)
