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
    var normalized := mission.duplicate(true)
    var normalized_objectives: Array = []
    var mission_already_completed := GameState.completed_missions.has(mission_id)
    for item in mission.get("objectives", []):
        if typeof(item) == TYPE_DICTIONARY:
            normalized_objectives.append(item.duplicate(true))
        else:
            normalized_objectives.append({"id": str(item), "title": str(item), "completed": false})
    for objective in normalized_objectives:
        var objective_id := str(objective.get("id", ""))
        if mission_already_completed or GameState.completed_objectives.has(mission_id + "::" + objective_id) or GameState.completed_objectives.has(objective_id):
            objective["completed"] = true
    normalized["objectives"] = normalized_objectives
    normalized["status"] = str(normalized.get("status", "locked"))
    missions[mission_id] = normalized

func start_mission(mission_id: String) -> bool:
    if not missions.has(mission_id):
        return false
    active_mission_id = mission_id
    missions[mission_id]["status"] = "active"
    if _all_objectives_complete(missions[mission_id].get("objectives", [])):
        finish_mission()
        return true
    mission_started.emit(mission_id, str(missions[mission_id].get("title", mission_id)))
    return true

func complete_objective(objective_id: String) -> bool:
    if active_mission_id.is_empty() or not missions.has(active_mission_id):
        return false
    var objectives: Array = missions[active_mission_id].get("objectives", [])
    for objective in objectives:
        if str(objective.get("id", "")) == objective_id:
            if bool(objective.get("completed", false)):
                return false
            objective["completed"] = true
            GameState.complete_objective(active_mission_id, objective_id)
            objective_updated.emit(active_mission_id, objective_id)
            if _all_objectives_complete(objectives):
                finish_mission()
            return true
    return false

func complete_next_objective() -> bool:
    if active_mission_id.is_empty() or not missions.has(active_mission_id):
        return false
    var objectives: Array = missions[active_mission_id].get("objectives", [])
    for objective in objectives:
        if not bool(objective.get("completed", false)):
            return complete_objective(str(objective.get("id", "")))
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
    var finished_id := active_mission_id
    missions[finished_id]["status"] = "completed"
    GameState.complete_mission(finished_id)
    mission_finished.emit(finished_id)
    active_mission_id = ""
    ChapterFlow.start_next_mission()

func reset_progress() -> void:
    active_mission_id = ""
    for mission_id in missions:
        var mission: Dictionary = missions[mission_id]
        mission["status"] = "locked"
        for objective in mission.get("objectives", []):
            objective["completed"] = false

func restore_progress() -> void:
    active_mission_id = ""
    for mission_id in missions:
        var mission: Dictionary = missions[mission_id]
        var mission_done := GameState.completed_missions.has(str(mission_id))
        mission["status"] = "completed" if mission_done else "locked"
        for objective in mission.get("objectives", []):
            var objective_id := str(objective.get("id", ""))
            objective["completed"] = mission_done or GameState.completed_objectives.has(str(mission_id) + "::" + objective_id) or GameState.completed_objectives.has(objective_id)
