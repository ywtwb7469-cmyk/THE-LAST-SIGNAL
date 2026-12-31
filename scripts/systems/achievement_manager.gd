extends Node

signal achievement_unlocked(achievement_id: String)

var definitions: Dictionary = {}

func _ready() -> void:
	_load_definitions()
	_load_unlocked()
	GameState.mission_completed.connect(_on_mission_completed)
	GameState.clue_added.connect(_on_clue_added)
	GameState.trust_changed.connect(_on_trust_changed)
	EndingManager.ending_selected.connect(_on_ending_selected)

func _load_definitions() -> void:
	var path := "res://data/achievements.json"
	if not FileAccess.file_exists(path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	for item in parsed.get("achievements", []):
		var achievement_id := str(item.get("id", ""))
		if not achievement_id.is_empty():
			definitions[achievement_id] = item

func unlock(achievement_id: String) -> void:
	if GameState.achievements.has(achievement_id) or not definitions.has(achievement_id):
		return
	GameState.achievements.append(achievement_id)
	_save_unlocked()
	achievement_unlocked.emit(achievement_id)
	var item: Dictionary = definitions[achievement_id]
	var title := str(item.get("title_fa", achievement_id)) if LocalizationManager.language_code == "fa" else str(item.get("title_en", achievement_id))
	var hud := get_tree().get_first_node_in_group("mobile_hud")
	if hud != null and hud.has_method("show_notice"):
		hud.show_notice(LocalizationManager.tr_key("achievement_unlocked") + ": " + title)

func _on_mission_completed(_mission_id: String) -> void:
	if GameState.completed_missions.size() >= 1:
		unlock("first_step")
	if GameState.completed_missions.size() >= 29:
		unlock("all_chapters")

func _on_clue_added(_clue_id: String) -> void:
	if GameState.clues.size() >= 10:
		unlock("evidence_hunter")
	if GameState.clues.has("hidden_archive"):
		unlock("hidden_archive")

func _on_trust_changed(value: int) -> void:
	if value >= 75:
		unlock("sara_trust")

func _on_ending_selected(_ending_id: String, _ending_title: String) -> void:
	unlock("ending_reached")

func get_unlocked_titles() -> Array[String]:
	var result: Array[String] = []
	for achievement_id in GameState.achievements:
		var item: Dictionary = definitions.get(achievement_id, {})
		if item.is_empty():
			continue
		result.append(str(item.get("title_fa", achievement_id)) if LocalizationManager.language_code == "fa" else str(item.get("title_en", achievement_id)))
	return result

func refresh_from_state() -> void:
	# Restore lifetime achievements after a new game or save-slot load replaces run state.
	_load_unlocked()
	if GameState.completed_missions.size() >= 1:
		unlock("first_step")
	if GameState.completed_missions.size() >= 29:
		unlock("all_chapters")
	if GameState.clues.size() >= 10:
		unlock("evidence_hunter")
	if GameState.clues.has("hidden_archive"):
		unlock("hidden_archive")
	if GameState.sara_trust >= 75:
		unlock("sara_trust")
	if not GameState.ending_id.is_empty():
		unlock("ending_reached")

func _load_unlocked() -> void:
	var path := "user://achievements.json"
	if not FileAccess.file_exists(path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_ARRAY:
		return
	for achievement_id in parsed:
		var key := str(achievement_id)
		if not GameState.achievements.has(key):
			GameState.achievements.append(key)

func _save_unlocked() -> void:
	var file := FileAccess.open("user://achievements.json", FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(GameState.achievements))
