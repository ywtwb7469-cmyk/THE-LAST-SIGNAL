extends Area3D
class_name StoryInteractable

@export var item_id := ""
@export var clue_id := ""
@export var objective_id := ""
@export var objective_ids: Array[String] = []
@export var dialogue_id := ""
@export var trust_dialogue_threshold := -1
@export var high_trust_dialogue_id := ""
@export var low_trust_dialogue_id := ""
@export var required_item_ids: Array[String] = []
@export var required_clue_ids: Array[String] = []
@export var show_final_choices_after_dialogue := false
@export var battery_charge := 0.0
@export var one_shot := true
@export_multiline var message := "You found something."

var used := false
var _dialogue_started := false
var _pending_dialogue_id := ""
var _pending_objective_ids: Array[String] = []

func _ready() -> void:
	_setup_imported_pickup_visual()
	MissionManager.mission_started.connect(_on_mission_started)
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	GameState.item_added.connect(_on_item_added)
	_try_complete_objective()

func interact(_actor: Node3D) -> bool:
	for required_id in required_item_ids:
		if not GameState.has_item(required_id):
			return false
	for required_id in required_clue_ids:
		if not GameState.clues.has(required_id):
			return false
	if used and one_shot:
		return false
	used = true
	if not item_id.is_empty():
		GameState.add_item(item_id)
	if battery_charge > 0.0:
		var player := get_tree().get_first_node_in_group("player")
		if player != null:
			var flashlight := player.get_node_or_null("CameraPivot/Flashlight")
			if flashlight != null and flashlight.has_method("recharge"):
				flashlight.recharge(battery_charge)
	if not clue_id.is_empty():
		GameState.add_clue(clue_id)
	_try_complete_objective()
	if item_id in ["street_call_device", "second_parham_recording", "subject_p2041_recording", "project_terminal_log", "family_recording", "family_recording_02", "family_recording_03", "kian_recording", "final_protocol_recording"]:
		AudioManager.play_sfx("radio_static", global_position, 0.55, false)
	AudioManager.play_sfx("pickup", global_position)
	return true

func _on_mission_started(_mission_id: String, _title: String) -> void:
	_try_complete_objective()

func _on_item_added(_item_id: String) -> void:
	_try_complete_objective()

func _try_complete_objective() -> void:
	if MissionManager.active_mission_id.is_empty() or not used:
		return
	var targets := objective_ids.duplicate()
	if not objective_id.is_empty() and not targets.has(objective_id):
		targets.append(objective_id)
	for required_id in required_item_ids:
		if not GameState.has_item(required_id):
			return
	for required_id in required_clue_ids:
		if not GameState.clues.has(required_id):
			return
	var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
	var objective_is_active := targets.is_empty()
	var matched_objectives: Array[String] = []
	for target_id in targets:
		for objective in mission.get("objectives", []):
			if str(objective.get("id", "")) == target_id:
				objective_is_active = true
				if not bool(objective.get("completed", false)) and not matched_objectives.has(target_id):
					matched_objectives.append(target_id)
				break
	var selected_dialogue_id := _get_selected_dialogue_id()
	if used and objective_is_active and not selected_dialogue_id.is_empty() and not _dialogue_started and DialogueManager.active_node_id.is_empty():
		_dialogue_started = DialogueManager.load_dialogue(selected_dialogue_id)
		if _dialogue_started:
			_pending_dialogue_id = selected_dialogue_id
			_pending_objective_ids = matched_objectives
			return
	if _dialogue_started and not _pending_dialogue_id.is_empty():
		return
	for target_id in matched_objectives:
		MissionManager.complete_objective(target_id)

func _get_selected_dialogue_id() -> String:
	if trust_dialogue_threshold >= 0 and (not high_trust_dialogue_id.is_empty() or not low_trust_dialogue_id.is_empty()):
		if GameState.sara_trust >= trust_dialogue_threshold and not high_trust_dialogue_id.is_empty():
			return high_trust_dialogue_id
		if GameState.sara_trust < trust_dialogue_threshold and not low_trust_dialogue_id.is_empty():
			return low_trust_dialogue_id
	return dialogue_id

func _on_dialogue_finished(dialogue_id: String) -> void:
	if not _pending_dialogue_id.is_empty() and dialogue_id == _pending_dialogue_id:
		var pending := _pending_objective_ids.duplicate()
		_pending_objective_ids.clear()
		_pending_dialogue_id = ""
		for target_id in pending:
			MissionManager.complete_objective(target_id)
		if show_final_choices_after_dialogue:
			EndingManager.present_final_choices()
	_try_complete_objective()

func _setup_imported_pickup_visual() -> void:
	if item_id == "broken_phone":
		_create_broken_phone_visual()
		return
	if item_id in ["street_call_device", "sara_project_access_terminal", "central_protocol_terminal", "final_signal_device", "final_protocol_terminal_accessed"]:
		_create_story_terminal_visual()
		return
	var model_path := ""
	var visual_scale := 0.62
	match item_id:
		"flashlight_kit", "flashlight_battery", "metro_fuse", "hospital_backup_cell", "radio_parts", "generator_control_relay":
			model_path = "res://assets/models/pickups/battery.glb"
			visual_scale = 0.58
		"metro_access_card", "project_access_card", "archive_key", "parham_identity_card", "project_exit_card", "research_access_card", "memory_key":
			model_path = "res://assets/models/pickups/keycard.glb"
			visual_scale = 0.58
		"metro_warning_note", "watcher_pattern_note", "hospital_coordinates", "parham_hospital_file", "sara_personal_archive", "lab_route_map", "hospital_wall_message", "patient_record_link", "sara_meeting_evidence", "family_transfer_file", "memory_transfer_records", "parham_sara_photo", "three_hidden_documents", "telecom_hidden_route", "three_subject_report_file", "three_subject_archive", "under_tower_hidden_route", "tower_code", "subject_archive", "parham_past_recordings", "subject_01_file", "subject_02_file", "subject_01_identity", "subject_02_identity", "subject_03_identity", "hidden_archive", "sara_old_meeting_evidence", "sara_file_destruction_request":
			model_path = "res://assets/models/pickups/note.glb"
			visual_scale = 0.64
		"subject_p2041_recording", "second_parham_recording", "project_terminal_log", "family_recording", "family_recording_02", "family_recording_03", "kian_recording", "final_protocol_recording":
			model_path = "res://assets/models/props/vhs_tape.glb"
			visual_scale = 0.62
		"masked_man_response":
			model_path = "res://assets/models/pickups/note.glb"
			visual_scale = 0.64
		"empty_street_marker":
			model_path = "res://assets/models/props/traffic_cone.glb"
			visual_scale = 0.72
	if model_path.is_empty():
		return
	var packed_scene := load(model_path) as PackedScene
	if packed_scene == null:
		push_warning("Pickup visual could not be loaded: " + model_path)
		return
	var placeholder := get_node_or_null("MeshInstance3D") as MeshInstance3D
	if placeholder != null:
		placeholder.visible = false
	var visual := packed_scene.instantiate() as Node3D
	if visual == null:
		push_warning("Imported pickup root is not Node3D: " + model_path)
		return
	visual.name = "ImportedPickupVisual"
	visual.scale = Vector3.ONE * visual_scale
	add_child(visual)


func _create_broken_phone_visual() -> void:
	var placeholder := get_node_or_null("MeshInstance3D") as MeshInstance3D
	if placeholder != null:
		placeholder.visible = false
	var phone := Node3D.new()
	phone.name = "BrokenPhoneVisual"
	phone.rotation_degrees = Vector3(-8.0, 0.0, -12.0)
	add_child(phone)
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.055, 0.065, 0.08)
	body_material.metallic = 0.42
	body_material.roughness = 0.58
	var screen_material := StandardMaterial3D.new()
	screen_material.albedo_color = Color(0.012, 0.025, 0.035)
	screen_material.metallic = 0.18
	screen_material.roughness = 0.32
	var glass_material := StandardMaterial3D.new()
	glass_material.albedo_color = Color(0.20, 0.055, 0.045)
	glass_material.emission_enabled = true
	glass_material.emission = Color(0.12, 0.018, 0.012)
	glass_material.emission_energy_multiplier = 0.35
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.15, 0.022, 0.28)
	body.mesh = body_mesh
	body.material_override = body_material
	phone.add_child(body)
	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.125, 0.003, 0.235)
	screen.mesh = screen_mesh
	screen.position.y = 0.0125
	screen.material_override = screen_material
	phone.add_child(screen)
	var crack := MeshInstance3D.new()
	var crack_mesh := BoxMesh.new()
	crack_mesh.size = Vector3(0.003, 0.002, 0.085)
	crack.mesh = crack_mesh
	crack.position = Vector3(0.025, 0.0145, -0.035)
	crack.rotation.y = 0.52
	crack.material_override = glass_material
	phone.add_child(crack)
	var crack_branch := MeshInstance3D.new()
	var branch_mesh := BoxMesh.new()
	branch_mesh.size = Vector3(0.003, 0.002, 0.052)
	crack_branch.mesh = branch_mesh
	crack_branch.position = Vector3(0.002, 0.0145, -0.002)
	crack_branch.rotation.y = -0.72
	crack_branch.material_override = glass_material
	phone.add_child(crack_branch)



func _create_story_terminal_visual() -> void:
	var placeholder := get_node_or_null("MeshInstance3D") as MeshInstance3D
	if placeholder != null:
		placeholder.visible = false
	var terminal := Node3D.new()
	terminal.name = "StoryTerminalVisual"
	terminal.rotation_degrees.y = -8.0
	add_child(terminal)
	var housing := StandardMaterial3D.new()
	housing.albedo_color = Color(0.055, 0.075, 0.095)
	housing.metallic = 0.62
	housing.roughness = 0.52
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color(0.19, 0.23, 0.27)
	trim.metallic = 0.72
	trim.roughness = 0.38
	var screen_material := StandardMaterial3D.new()
	screen_material.albedo_color = Color(0.025, 0.12, 0.16)
	screen_material.emission_enabled = true
	screen_material.emission = Color(0.04, 0.28, 0.38)
	screen_material.emission_energy_multiplier = 1.15
	var warning := StandardMaterial3D.new()
	warning.albedo_color = Color(0.38, 0.045, 0.025)
	warning.emission_enabled = true
	warning.emission = Color(0.48, 0.025, 0.01)
	warning.emission_energy_multiplier = 0.75
	var base := MeshInstance3D.new()
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(0.72, 1.05, 0.48)
	base.mesh = base_mesh
	base.material_override = housing
	base.position.y = 0.52
	terminal.add_child(base)
	var face := MeshInstance3D.new()
	var face_mesh := BoxMesh.new()
	face_mesh.size = Vector3(0.61, 0.57, 0.035)
	face.mesh = face_mesh
	face.material_override = trim
	face.position = Vector3(0.0, 0.73, -0.25)
	terminal.add_child(face)
	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.49, 0.34, 0.012)
	screen.mesh = screen_mesh
	screen.material_override = screen_material
	screen.position = Vector3(0.0, 0.82, -0.274)
	terminal.add_child(screen)
	for index in range(3):
		var button := MeshInstance3D.new()
		var button_mesh := BoxMesh.new()
		button_mesh.size = Vector3(0.07, 0.045, 0.018)
		button.mesh = button_mesh
		button.material_override = warning if index == 2 else trim
		button.position = Vector3(-0.15 + float(index) * 0.15, 0.47, -0.275)
		terminal.add_child(button)
	for index in range(4):
		var vent := MeshInstance3D.new()
		var vent_mesh := BoxMesh.new()
		vent_mesh.size = Vector3(0.32, 0.018, 0.012)
		vent.mesh = vent_mesh
		vent.material_override = trim
		vent.position = Vector3(0.0, 0.22 + float(index) * 0.045, -0.247)
		terminal.add_child(vent)

