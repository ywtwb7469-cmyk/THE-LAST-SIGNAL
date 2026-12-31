extends Node

signal mission_started(mission_id: String, title: String)
signal objective_updated(mission_id: String, objective_id: String)
signal mission_finished(mission_id: String)

var missions: Dictionary = {}
var active_mission_id := ""

func register_mission(mission: Dictionary) -> void:
    var mission_id := str(mission.get("id", ""))
    if mission_id.is_empty():
        return
    missions[mission_id] = mission.duplicate(true)

func start_mission(mission_id: String) -> bool:
    if not missions.has(mission_id):
        return false
    active_mission_id = mission_id
    missions[mission_id]["status"] = "active"
    mission_started.emit(mission_id, str(missions[mission_id].get("title", mission_id)))
    return true

func complete_objective(objective_id: String) -> bool:
    if active_mission_id.is_empty() or not missions.has(active_mission_id):
        return false
    var objectives: Array = missions[active_mission_id].get("objectives", [])
    for objective in objectives:
        if str(objective.get("id", "")) == objective_id:
            objective["completed"] = true
            objective_updated.emit(active_mission_id, objective_id)
            if _all_objectives_complete(objectives):
                finish_mission()
            return true
    return false

func _all_objectives_complete(objectives: Array) -> bool:
    if objectives.is_empty():
        return false
    for objective in objectives:
        if not bool(objective.get("completed", false)):
            return false
    return true

func finish_mission() -> void:
    if active_mission_id.is_empty():
        return
    missions[active_mission_id]["status"] = "completed"
    GameState.complete_mission(active_mission_id)
    mission_finished.emit(active_mission_id)
    active_mission_id = ""
