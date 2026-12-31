extends CharacterBrain
class_name SaraCompanion

signal warning_given(message: String)
signal secret_revealed(secret_id: String)

@export var follow_distance := 2.4
@export var catchup_distance := 7.0
@export var warning_radius := 9.0
@export var warning_cooldown := 8.0

var player: Node3D
var follow_enabled := true
var has_revealed_previous_meeting := false
var _warning_timer := 0.0
var _footstep_timer := 0.0
var _mobile_hud: Node

func _ready() -> void:
	is_hostile = false
	follow_distance = maxf(1.0, follow_distance)
	catchup_distance = maxf(follow_distance + 1.0, catchup_distance)
	warning_radius = maxf(1.0, warning_radius)
	warning_cooldown = maxf(1.0, warning_cooldown)
	state = BrainState.IDLE
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	MissionManager.mission_started.connect(_on_mission_started)
	call_deferred("_find_player")

func _find_player() -> void:
	var found := get_tree().get_first_node_in_group("player")
	if found is Node3D:
		set_player(found)
	else:
		push_warning("SaraCompanion: player node was not found in the 'player' group.")
	var hud := get_tree().get_first_node_in_group("mobile_hud")
	if hud != null and hud.has_method("show_notice"):
		_mobile_hud = hud
		warning_given.connect(Callable(_mobile_hud, "show_notice"))

func set_player(target_player: Node3D) -> void:
	player = target_player

func interact(_actor: Node3D) -> bool:
	if DialogueManager.active_node_id != "":
		return false

	# Sara's first conversation belongs to the hospital chapter. Her later
	# confession about the hidden file must not appear before the city chapter.
	if GameState.current_chapter == "silent_hospital" and not bool(GameState.choices.get("sara_first_meeting_done", false)):
		if DialogueManager.load_dialogue("sara_first_meeting"):
			GameState.record_choice("sara_first_meeting_done", "yes")
			state = BrainState.TALK
			return true
		return false

	if GameState.current_chapter == "forgotten_city" and not bool(GameState.choices.get("sara_city_talk_done", false)):
		if DialogueManager.load_dialogue("sara_city_talk"):
			GameState.record_choice("sara_city_talk_done", "yes")
			state = BrainState.TALK
			return true
		return false

	if reveal_previous_meeting():
		warn_player(LocalizationManager.tr_key("Sara finally tells you about the meeting before the hospital."))
	else:
		warn_player(LocalizationManager.tr_key("Sara is not ready to reveal the rest yet."))
	if GameState.current_chapter == "last_signal_project":
		GameState.record_choice("sara_access_checked", "yes")
		MissionManager.complete_objective("Check Sara trust-dependent access")
	return true

func warn_player(message: String) -> void:
	warning_given.emit(message)

func reveal_previous_meeting() -> bool:
	if has_revealed_previous_meeting or GameState.trust_level() != "high":
		return false
	has_revealed_previous_meeting = true
	secret_revealed.emit("previous_hospital_meeting")
	GameState.add_clue("sara_previous_meeting")
	MissionManager.complete_objective("Check Sara trust-dependent access")
	return true

func _physics_process(delta: float) -> void:
	_warning_timer = maxf(0.0, _warning_timer - delta)
	if not follow_enabled or not is_instance_valid(player):
		super._physics_process(delta)
		return

	var nearest_enemy: Node3D
	var nearest_distance := warning_radius
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if candidate is Node3D:
			var distance := global_position.distance_to(candidate.global_position)
			if distance < nearest_distance and candidate != self:
				nearest_distance = distance
				nearest_enemy = candidate
	if nearest_enemy != null and _warning_timer <= 0.0:
		_warning_timer = warning_cooldown
		warn_player(LocalizationManager.tr_key("Hostile movement nearby."))

	var offset := player.global_position - global_position
	offset.y = 0.0
	var distance_to_player := offset.length()
	if distance_to_player > follow_distance:
		var direction := offset.normalized()
		var speed := run_speed if distance_to_player > catchup_distance else walk_speed
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		if direction.length_squared() > 0.001:
			look_at(global_position + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0 * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	var face_direction := player.global_position - global_position
	face_direction.y = 0.0
	if face_direction.length_squared() > 0.04:
		var target_yaw := atan2(-face_direction.x, -face_direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, delta * 4.0)
	move_and_slide()
	_animate_character(delta)
	if is_on_floor() and Vector2(velocity.x, velocity.z).length() > 0.5:
		_footstep_timer += delta
		if _footstep_timer >= 0.62:
			_footstep_timer = 0.0
			AudioManager.play_sfx("footstep", global_position, 0.58, false)
	else:
		_footstep_timer = 0.0

func _on_dialogue_finished(finished_id: String) -> void:
	if finished_id == "sara_city_talk":
		state = BrainState.IDLE

func _on_mission_started(_mission_id: String, _title: String) -> void:
	if GameState.choices.get("sara_access_checked", "") == "yes":
		MissionManager.complete_objective("Check Sara trust-dependent access")
	elif GameState.clues.has("sara_previous_meeting"):
		MissionManager.complete_objective("Check Sara trust-dependent access")
