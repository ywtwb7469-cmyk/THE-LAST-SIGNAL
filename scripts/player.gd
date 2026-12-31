extends CharacterBody3D

@export var move_speed: float = 4.0
@export var gravity_strength: float = 18.0
@export var mouse_sensitivity: float = 0.0025
@export var touch_sensitivity: float = 0.004
@export var interaction_distance: float = 3.2
@export var weapon_range: float = 32.0
@export var footstep_interval: float = 0.48

@onready var camera_pivot: Node3D = $CameraPivot
@onready var mobile_hud: CanvasLayer = get_node_or_null("../MobileHUD")
@onready var combat: CombatComponent = get_node_or_null("CombatComponent")
@onready var flashlight: PlayerFlashlight = get_node_or_null("CameraPivot/Flashlight")

var reserve_ammo := 48
var is_stealthed := false
var _normal_move_speed := 4.0
var _animation_clock := 0.0
var _footstep_timer := 0.0
var _pause_layer: CanvasLayer
var _paused_by_button := false
var _death_layer: CanvasLayer

func _ready() -> void:
	_normal_move_speed = move_speed
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if combat != null:
		combat.defeated.connect(_on_player_defeated)
	if mobile_hud != null:
		mobile_hud.interaction_requested.connect(_try_interact)
		mobile_hud.attack_requested.connect(_try_attack)
		mobile_hud.reload_requested.connect(_reload_weapon)
		mobile_hud.flashlight_toggled.connect(_toggle_flashlight)
		mobile_hud.stealth_toggled.connect(_toggle_stealth)
		mobile_hud.pause_requested.connect(_toggle_pause)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative, mouse_sensitivity * float(SettingsManager.get_setting("camera_sensitivity", 1.0)))
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_toggle_pause()
	elif event is InputEventMouseButton and event.pressed and not get_tree().paused:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_camera(delta_pixels: Vector2, sensitivity: float) -> void:
	camera_pivot.rotate_y(-delta_pixels.x * sensitivity)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - delta_pixels.y * sensitivity, deg_to_rad(-55.0), deg_to_rad(35.0))

func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if mobile_hud != null and mobile_hud.has_method("get_move_vector"):
		var touch_vector: Vector2 = mobile_hud.get_move_vector()
		if touch_vector.length_squared() > 0.002:
			input_vector = touch_vector
	if mobile_hud != null and mobile_hud.has_method("consume_look_delta"):
		var look: Vector2 = mobile_hud.consume_look_delta()
		if look.length_squared() > 0.0:
			_rotate_camera(look, touch_sensitivity * float(SettingsManager.get_setting("camera_sensitivity", 1.0)))

	var forward := -camera_pivot.global_basis.z
	var right := camera_pivot.global_basis.x
	forward.y = 0.0
	right.y = 0.0
	var direction := (right.normalized() * input_vector.x + forward.normalized() * -input_vector.y).normalized()
	if direction.length_squared() > 0.001:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)

	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	_animate_player(delta, direction.length_squared() > 0.04)

	if is_on_floor() and direction.length_squared() > 0.04:
		_footstep_timer += delta
		if _footstep_timer >= footstep_interval:
			_footstep_timer = 0.0
			AudioManager.play_sfx(_footstep_sound(), global_position, 0.28 if is_stealthed else 1.0)
	else:
		_footstep_timer = 0.0


func _footstep_sound() -> String:
	match GameState.current_chapter:
		"awakening":
			return "footstep_wet"
		"silent_hospital":
			return "footstep_tile"
		"forgotten_city":
			return "footstep_gravel"
		"last_signal_project":
			return "footstep_metal"
		"truth":
			return "footstep_stone"
	return "footstep"

func _animate_player(delta: float, moving: bool) -> void:
	var swing := 0.0
	if moving:
		_animation_clock += delta * move_speed * 2.5
		var amplitude := 0.24 if is_stealthed else 0.5
		swing = sin(_animation_clock) * amplitude
	else:
		_animation_clock = lerpf(_animation_clock, 0.0, delta * 4.0)
	for node_name in ["LeftLeg", "RightLeg", "LeftArm", "RightArm"]:
		var limb := get_node_or_null(node_name) as Node3D
		if limb == null:
			continue
		var direction := 1.0 if node_name in ["LeftLeg", "RightArm"] else -1.0
		var amount := swing * direction
		if node_name.ends_with("Arm"):
			amount *= 0.7
		limb.rotation.x = amount

func _raycast_from_camera(distance: float) -> Dictionary:
	var origin := camera_pivot.get_node("Camera3D").global_position
	var direction := -camera_pivot.global_basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * distance)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)

func _try_interact() -> void:
	if get_tree().paused:
		return
	var hit := _raycast_from_camera(interaction_distance)
	if hit.is_empty():
		return
	var target: Object = hit.get("collider")
	if target != null and target.has_method("interact"):
		if bool(target.call("interact", self)):
			AudioManager.play_sfx("interact", global_position)
		return
	if target is Node and target.get_parent() != null and target.get_parent().has_method("interact"):
		target.get_parent().call("interact", self)

func _try_attack() -> void:
	if get_tree().paused or combat == null or not combat.fire():
		return
	AudioManager.play_sfx("shot", global_position)
	var hit := _raycast_from_camera(weapon_range)
	if hit.is_empty():
		return
	var target: Object = hit.get("collider")
	if target != null and target.has_method("receive_hit"):
		target.call("receive_hit", combat.ranged_damage)
	elif target is Node and target.get_parent() != null and target.get_parent().has_method("receive_hit"):
		target.get_parent().call("receive_hit", combat.ranged_damage)

func _reload_weapon() -> void:
	if get_tree().paused or combat == null or reserve_ammo <= 0 or combat.ammo >= combat.max_ammo:
		return
	var loaded := combat.reload(reserve_ammo)
	reserve_ammo -= loaded
	if loaded > 0:
		AudioManager.play_sfx("reload", global_position)
		_refresh_ammo_display()

func _refresh_ammo_display() -> void:
	var hud := get_node_or_null("../GameHUD")
	if hud != null and hud.has_method("set_ammo") and combat != null:
		hud.set_ammo(combat.ammo, reserve_ammo)

func _toggle_stealth() -> void:
	if get_tree().paused:
		return
	is_stealthed = not is_stealthed
	move_speed = _normal_move_speed * (0.52 if is_stealthed else 1.0)
	camera_pivot.position.y = 0.92 if is_stealthed else 1.25
	if mobile_hud != null and mobile_hud.has_method("show_notice"):
		mobile_hud.show_notice(LocalizationManager.tr_key("sneaking") if is_stealthed else LocalizationManager.tr_key("moving_normally"))

func _toggle_flashlight() -> void:
	if get_tree().paused or flashlight == null:
		return
	flashlight.toggle()
	AudioManager.play_sfx("flashlight", global_position)

func _on_player_defeated() -> void:
	if is_instance_valid(_death_layer):
		return
	get_tree().paused = true
	_death_layer = CanvasLayer.new()
	_death_layer.name = "PlayerDefeatedOverlay"
	_death_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_death_layer.layer = 80
	add_child(_death_layer)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.005, 0.008, 0.014, 0.94)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_death_layer.add_child(backdrop)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_death_layer.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(300, 210)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "پایان بازی" if LocalizationManager.language_code == "fa" else "GAME OVER"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 26)
	column.add_child(heading)
	var retry_button := Button.new()
	retry_button.text = "بارگذاری آخرین ذخیره" if LocalizationManager.language_code == "fa" else "LOAD LAST SAVE"
	retry_button.disabled = SaveManager.get_latest_slot() == 0
	retry_button.pressed.connect(_retry_last_save)
	column.add_child(retry_button)
	var menu_button := Button.new()
	menu_button.text = LocalizationManager.tr_key("main_menu")
	menu_button.pressed.connect(_return_to_menu)
	column.add_child(menu_button)

func _retry_last_save() -> void:
	var latest_slot := SaveManager.get_latest_slot()
	if latest_slot == 0:
		return
	get_tree().paused = false
	if GameDirector.continue_game(latest_slot):
		if is_instance_valid(_death_layer):
			_death_layer.queue_free()
		_death_layer = null

func _toggle_pause() -> void:
	if get_tree().paused:
		_resume_game()
		return
	get_tree().paused = true
	_paused_by_button = true
	_pause_layer = CanvasLayer.new()
	_pause_layer.name = "PauseOverlay"
	_pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_pause_layer)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.015, 0.025, 0.045, 0.88)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_layer.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_layer.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(300, 360)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = LocalizationManager.tr_key("pause")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	var resume_button := Button.new()
	resume_button.text = LocalizationManager.tr_key("resume")
	resume_button.pressed.connect(_resume_game)
	column.add_child(resume_button)
	for slot in [1, 2, 3]:
		var save_button := Button.new()
		save_button.text = LocalizationManager.tr_key("save_slot") + " " + str(slot)
		save_button.pressed.connect(_save_slot.bind(slot))
		column.add_child(save_button)
	var menu_button := Button.new()
	menu_button.text = LocalizationManager.tr_key("main_menu")
	menu_button.pressed.connect(_return_to_menu)
	column.add_child(menu_button)

func _save_slot(slot: int) -> void:
	var saved := GameDirector.checkpoint(slot)
	if mobile_hud != null and mobile_hud.has_method("show_notice"):
		mobile_hud.show_notice(LocalizationManager.tr_key("saved") if saved else LocalizationManager.tr_key("save_failed"))

func _resume_game() -> void:
	get_tree().paused = false
	if is_instance_valid(_pause_layer):
		_pause_layer.queue_free()
	_pause_layer = null
	_paused_by_button = false

func _return_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main.tscn")
