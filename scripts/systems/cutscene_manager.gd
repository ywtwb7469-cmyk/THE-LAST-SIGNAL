extends Node

signal intro_finished(chapter_id: String)
signal outro_finished(chapter_id: String)

var _active_layer: CanvasLayer
var _root: Control
var _location_label: Label
var _chapter_label: Label
var _beat_label: Label
var _body_label: Label
var _reveal_label: Label
var _progress_label: Label
var _next_button: Button
var _signal_accent: ColorRect
var _cinematic_top_bar: ColorRect
var _cinematic_bottom_bar: ColorRect
var _scene_art: Control
var _cinematic_viewport: SubViewport
var _cinematic_camera: Camera3D
var _generation := 0
var _was_paused := false
var _pages: Array = []
var _page_index := 0
var _active_chapter_id := ""
var _is_outro := false
var _camera_tween: Tween
var _signal_tween: Tween
var _scene_drift_tween: Tween
var _accent_tween: Tween
var _subject_tween: Tween
var _signal_motion_tween: Tween
var _subject_breath_tween: Tween
var _key_light_tween: Tween
var _cinematic_subject: Node3D
var _cinematic_torso: MeshInstance3D
var _cinematic_key_light: DirectionalLight3D
var _cinematic_signal_core: MeshInstance3D
var _cinematic_subject_three: Node3D
var _subject_three_tween: Tween
var _cinematic_subject_markers: Array[MeshInstance3D] = []
var _subject_markers_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func play_chapter_intro(chapter_id: String) -> void:
	_start_sequence(chapter_id, false)

func play_chapter_outro(chapter_id: String) -> void:
	_start_sequence(chapter_id, true)

func _start_sequence(chapter_id: String, is_outro: bool) -> void:
	_generation += 1
	_stop_cinematic_tweens()
	var token := _generation
	_active_chapter_id = chapter_id
	_is_outro = is_outro
	_page_index = 0
	_was_paused = get_tree().paused
	get_tree().paused = true
	if is_instance_valid(_active_layer):
		_active_layer.queue_free()
	_active_layer = CanvasLayer.new()
	_active_layer.layer = 90
	_active_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.process_mode = Node.PROCESS_MODE_ALWAYS
	_root.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
	_root.modulate.a = 0.0
	_active_layer.add_child(_root)
	_build_intro_ui()
	_apply_chapter_palette(chapter_id)
	get_tree().root.add_child(_active_layer)
	_load_pages(chapter_id, is_outro)
	_render_page()
	_animate_signal_accent(token)
	var fade_in := create_tween()
	fade_in.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_in.tween_property(_root, "modulate:a", 1.0, 0.45)

func _build_intro_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.008, 0.015, 0.028, 0.97)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(backdrop)

	_scene_art = Control.new()
	_scene_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scene_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_scene_art)
	_build_chapter_silhouette(_active_chapter_id)
	_build_3d_cinematic_stage(_active_chapter_id)

	_cinematic_top_bar = ColorRect.new()
	_cinematic_top_bar.color = Color(0.002, 0.004, 0.008, 1.0)
	_cinematic_top_bar.anchor_right = 1.0
	_cinematic_top_bar.anchor_bottom = 0.085
	_cinematic_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_cinematic_top_bar)

	_cinematic_bottom_bar = ColorRect.new()
	_cinematic_bottom_bar.color = Color(0.002, 0.004, 0.008, 1.0)
	_cinematic_bottom_bar.anchor_top = 0.915
	_cinematic_bottom_bar.anchor_right = 1.0
	_cinematic_bottom_bar.anchor_bottom = 1.0
	_cinematic_bottom_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_cinematic_bottom_bar)

	_signal_accent = ColorRect.new()
	_signal_accent.color = Color(0.82, 0.25, 0.13, 0.9)
	_signal_accent.anchor_left = 0.12
	_signal_accent.anchor_right = 0.34
	_signal_accent.anchor_top = 0.19
	_signal_accent.anchor_bottom = 0.19
	_signal_accent.offset_bottom = 2.0
	_signal_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_signal_accent)

	var top_line := ColorRect.new()
	top_line.color = Color(0.72, 0.31, 0.16, 0.95)
	top_line.anchor_left = 0.12
	top_line.anchor_right = 0.88
	top_line.anchor_top = 0.19
	top_line.anchor_bottom = 0.19
	top_line.offset_bottom = 3.0
	_root.add_child(top_line)

	_location_label = Label.new()
	_location_label.anchor_left = 0.12
	_location_label.anchor_right = 0.88
	_location_label.anchor_top = 0.22
	_location_label.anchor_bottom = 0.27
	_location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_location_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_location_label.add_theme_font_size_override("font_size", 15)
	_location_label.add_theme_color_override("font_color", Color(0.82, 0.55, 0.34))
	_root.add_child(_location_label)

	_chapter_label = Label.new()
	_chapter_label.anchor_left = 0.1
	_chapter_label.anchor_right = 0.9
	_chapter_label.anchor_top = 0.31
	_chapter_label.anchor_bottom = 0.41
	_chapter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_chapter_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chapter_label.add_theme_font_size_override("font_size", 30)
	_chapter_label.add_theme_color_override("font_color", Color(0.91, 0.87, 0.78))
	_root.add_child(_chapter_label)

	_beat_label = Label.new()
	_beat_label.anchor_left = 0.13
	_beat_label.anchor_right = 0.87
	_beat_label.anchor_top = 0.44
	_beat_label.anchor_bottom = 0.51
	_beat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_beat_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_beat_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_beat_label.add_theme_font_size_override("font_size", 21)
	_beat_label.add_theme_color_override("font_color", Color(0.83, 0.68, 0.48))
	_root.add_child(_beat_label)

	_body_label = Label.new()
	_body_label.anchor_left = 0.15
	_body_label.anchor_right = 0.85
	_body_label.anchor_top = 0.53
	_body_label.anchor_bottom = 0.68
	_body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.add_theme_font_size_override("font_size", 18)
	_body_label.add_theme_color_override("font_color", Color(0.76, 0.81, 0.88))
	_root.add_child(_body_label)

	_reveal_label = Label.new()
	_reveal_label.anchor_left = 0.15
	_reveal_label.anchor_right = 0.85
	_reveal_label.anchor_top = 0.69
	_reveal_label.anchor_bottom = 0.78
	_reveal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reveal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_reveal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reveal_label.add_theme_font_size_override("font_size", 16)
	_reveal_label.add_theme_color_override("font_color", Color(0.91, 0.61, 0.43))
	_root.add_child(_reveal_label)

	_progress_label = Label.new()
	_progress_label.anchor_left = 0.12
	_progress_label.anchor_right = 0.88
	_progress_label.anchor_top = 0.82
	_progress_label.anchor_bottom = 0.87
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_progress_label.add_theme_font_size_override("font_size", 13)
	_progress_label.add_theme_color_override("font_color", Color(0.55, 0.62, 0.72))
	_root.add_child(_progress_label)

	_next_button = Button.new()
	_next_button.anchor_left = 0.5
	_next_button.anchor_right = 0.5
	_next_button.anchor_top = 0.89
	_next_button.anchor_bottom = 0.89
	_next_button.offset_left = -92
	_next_button.offset_right = 92
	_next_button.offset_top = 0
	_next_button.offset_bottom = 48
	_next_button.custom_minimum_size = Vector2(184, 48)
	_next_button.pressed.connect(_advance.bind(_generation))
	_root.add_child(_next_button)

	var skip_button := Button.new()
	skip_button.anchor_left = 0.82
	skip_button.anchor_right = 0.9
	skip_button.anchor_top = 0.055
	skip_button.anchor_bottom = 0.055
	skip_button.offset_top = 0
	skip_button.offset_bottom = 40
	skip_button.text = "رد شدن" if LocalizationManager.language_code == "fa" else "SKIP"
	skip_button.pressed.connect(_finish.bind(_generation))
	_root.add_child(skip_button)

func _cinematic_material(color: Color, emission_color: Color = Color.BLACK) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	if emission_color != Color.BLACK:
		material.emission_enabled = true
		material.emission = emission_color
		material.emission_energy_multiplier = 1.4
	return material

func _add_cinematic_box(parent: Node3D, box_size: Vector3, at: Vector3, color: Color, emission_color: Color = Color.BLACK) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	mesh_instance.material_override = _cinematic_material(color, emission_color)
	parent.add_child(mesh_instance)
	return mesh_instance

func _build_3d_cinematic_stage(chapter_id: String) -> void:
	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene_art.add_child(viewport_container)

	_cinematic_viewport = SubViewport.new()
	_cinematic_viewport.size = Vector2i(960, 540)
	_cinematic_viewport.transparent_bg = true
	_cinematic_viewport.own_world_3d = true
	_cinematic_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(_cinematic_viewport)

	var stage := Node3D.new()
	_cinematic_viewport.add_child(stage)
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 2.8, 10.5)
	camera.fov = 48.0
	stage.add_child(camera)
	camera.look_at(Vector3(0.0, 0.0, -1.5), Vector3.UP)
	camera.current = true
	_cinematic_camera = camera

	var floor_color := Color(0.035, 0.045, 0.06)
	_add_cinematic_box(stage, Vector3(18.0, 0.22, 18.0), Vector3(0.0, -1.15, -3.0), floor_color)
	_add_cinematic_box(stage, Vector3(18.0, 0.18, 18.0), Vector3(0.0, 4.2, -3.0), Color(0.025, 0.035, 0.05, 0.55))
	_cinematic_key_light = DirectionalLight3D.new()
	_cinematic_key_light.rotation_degrees = Vector3(-38.0, -24.0, 0.0)
	_cinematic_key_light.light_color = Color(0.46, 0.58, 0.78)
	_cinematic_key_light.light_energy = 0.85
	stage.add_child(_cinematic_key_light)
	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(0.0, 2.8, -3.0)
	rim_light.light_color = _chapter_light_color(chapter_id)
	rim_light.light_energy = 1.6
	rim_light.omni_range = 11.0
	stage.add_child(rim_light)

	var architecture := Node3D.new()
	stage.add_child(architecture)
	match chapter_id:
		"awakening":
			for x in [-4.5, 4.5]:
				_add_cinematic_box(architecture, Vector3(0.55, 5.0, 0.7), Vector3(x, 1.2, -3.0), Color(0.055, 0.075, 0.1))
			_add_cinematic_box(architecture, Vector3(9.0, 0.18, 0.6), Vector3(0.0, 3.2, -3.0), Color(0.09, 0.12, 0.16))
		"silent_hospital":
			_add_cinematic_box(architecture, Vector3(5.5, 0.35, 2.2), Vector3(0.0, -0.55, -3.0), Color(0.12, 0.15, 0.17))
			for x in [-3.6, 3.6]:
				_add_cinematic_box(architecture, Vector3(0.22, 4.8, 0.3), Vector3(x, 1.2, -3.0), Color(0.07, 0.1, 0.12))
		"forgotten_city":
			for x in [-5.0, -2.6, 2.8, 5.2]:
				_add_cinematic_box(architecture, Vector3(1.0, 2.2, 1.0), Vector3(x, -0.05, -5.0), Color(0.12, 0.13, 0.14))
			_add_cinematic_box(architecture, Vector3(0.16, 5.8, 0.16), Vector3(0.0, 1.7, -5.5), Color(0.16, 0.17, 0.18), Color(0.48, 0.32, 0.18))
		"last_signal_project":
			for x in [-3.8, -1.3, 1.3, 3.8]:
				_add_cinematic_box(architecture, Vector3(0.35, 5.0, 0.5), Vector3(x, 1.25, -3.0), Color(0.07, 0.09, 0.12))
			_add_cinematic_box(architecture, Vector3(8.0, 0.18, 0.5), Vector3(0.0, 3.0, -3.0), Color(0.16, 0.035, 0.035), Color(0.45, 0.04, 0.03))
		"truth":
			var ring := MeshInstance3D.new()
			var ring_mesh := TorusMesh.new()
			ring_mesh.inner_radius = 1.7
			ring_mesh.outer_radius = 1.95
			ring.mesh = ring_mesh
			ring.position = Vector3(0.0, 0.4, -4.5)
			ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			ring.material_override = _cinematic_material(Color(0.12, 0.2, 0.34), Color(0.12, 0.3, 0.75))
			architecture.add_child(ring)
	_cinematic_subject = Node3D.new()
	_cinematic_subject.position = Vector3(0.0, -0.15, 0.2)
	stage.add_child(_cinematic_subject)
	var subject_material := _cinematic_material(Color(0.012, 0.018, 0.028))
	_cinematic_torso = MeshInstance3D.new()
	var body := CapsuleMesh.new()
	body.radius = 0.34
	body.height = 1.48
	_cinematic_torso.mesh = body
	_cinematic_torso.position = Vector3(0.0, 0.05, 0.0)
	_cinematic_torso.material_override = subject_material
	_cinematic_subject.add_child(_cinematic_torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position = Vector3(0.0, 0.98, 0.0)
	head.material_override = subject_material
	_cinematic_subject.add_child(head)
	for side in [-1.0, 1.0]:
		var shoulder := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.12
		arm_mesh.height = 0.92
		shoulder.mesh = arm_mesh
		shoulder.position = Vector3(side * 0.39, 0.1, 0.0)
		shoulder.rotation_degrees.z = side * -9.0
		shoulder.material_override = subject_material
		_cinematic_subject.add_child(shoulder)
	_cinematic_signal_core = MeshInstance3D.new()
	var orb := SphereMesh.new()
	orb.radius = 0.22
	orb.height = 0.44
	_cinematic_signal_core.mesh = orb
	_cinematic_signal_core.position = Vector3(0.0, 1.45, -3.8)
	_cinematic_signal_core.material_override = _cinematic_material(_chapter_light_color(chapter_id), _chapter_light_color(chapter_id))
	stage.add_child(_cinematic_signal_core)
	_cinematic_subject_markers.clear()
	if chapter_id == "last_signal_project" or chapter_id == "truth":
		var marker_colors := [Color(0.55, 0.34, 0.16), Color(0.18, 0.48, 0.88), Color(0.72, 0.12, 0.12)]
		for marker_index in range(3):
			var marker := MeshInstance3D.new()
			marker.name = "SubjectArchiveMarker_%02d" % (marker_index + 1)
			var marker_mesh := SphereMesh.new()
			marker_mesh.radius = 0.24
			marker_mesh.height = 0.48
			marker.mesh = marker_mesh
			marker.position = Vector3(float(marker_index - 1) * 1.25, 0.82, -4.5)
			marker.scale = Vector3.ZERO
			marker.material_override = _cinematic_material(marker_colors[marker_index], marker_colors[marker_index])
			stage.add_child(marker)
			_cinematic_subject_markers.append(marker)
	if chapter_id == "truth":
		_cinematic_subject_three = Node3D.new()
		_cinematic_subject_three.name = "SealedSubjectThreeSilhouette"
		_cinematic_subject_three.position = Vector3(2.25, -0.15, -4.8)
		_cinematic_subject_three.scale = Vector3.ZERO
		stage.add_child(_cinematic_subject_three)
		var masked_material := _cinematic_material(Color(0.018, 0.012, 0.018), Color(0.16, 0.025, 0.035))
		var masked_body := MeshInstance3D.new()
		var masked_body_mesh := CapsuleMesh.new()
		masked_body_mesh.radius = 0.38
		masked_body_mesh.height = 1.65
		masked_body.mesh = masked_body_mesh
		masked_body.position = Vector3(0.0, 0.0, 0.0)
		masked_body.material_override = masked_material
		_cinematic_subject_three.add_child(masked_body)
		var masked_head := MeshInstance3D.new()
		var masked_head_mesh := SphereMesh.new()
		masked_head_mesh.radius = 0.25
		masked_head_mesh.height = 0.5
		masked_head.mesh = masked_head_mesh
		masked_head.position = Vector3(0.0, 1.0, 0.0)
		masked_head.material_override = masked_material
		_cinematic_subject_three.add_child(masked_head)
		var mask_line := _add_cinematic_box(_cinematic_subject_three, Vector3(0.32, 0.045, 0.035), Vector3(0.0, 1.02, -0.235), Color(0.22, 0.025, 0.035), Color(0.55, 0.025, 0.035))
		mask_line.name = "SealedMaskMark"
	_signal_tween = create_tween()
	_signal_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_signal_tween.set_loops()
	_signal_tween.tween_property(_cinematic_signal_core, "scale", Vector3.ONE * 1.28, 1.2)
	_signal_tween.tween_property(_cinematic_signal_core, "scale", Vector3.ONE * 0.82, 1.2)
	_subject_breath_tween = create_tween()
	_subject_breath_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_subject_breath_tween.set_loops()
	_subject_breath_tween.tween_property(_cinematic_torso, "scale:y", 1.018, 1.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_subject_breath_tween.tween_property(_cinematic_torso, "scale:y", 0.992, 1.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_key_light_tween = create_tween()
	_key_light_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_key_light_tween.set_loops()
	_key_light_tween.tween_property(_cinematic_key_light, "light_energy", 0.72, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_key_light_tween.tween_property(_cinematic_key_light, "light_energy", 0.88, 2.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera_tween = create_tween()
	_camera_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_camera_tween.tween_property(camera, "position", Vector3(0.8, 2.5, 8.6), 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _chapter_light_color(chapter_id: String) -> Color:
	match chapter_id:
		"awakening":
			return Color(0.24, 0.48, 0.9)
		"silent_hospital":
			return Color(0.28, 0.72, 0.62)
		"forgotten_city":
			return Color(0.95, 0.48, 0.2)
		"last_signal_project":
			return Color(0.85, 0.12, 0.08)
		"truth":
			return Color(0.3, 0.46, 0.95)
	return Color(0.7, 0.3, 0.16)

func _add_scene_shape(anchor_left: float, anchor_top: float, anchor_right: float, anchor_bottom: float, color: Color) -> ColorRect:
	var shape := ColorRect.new()
	shape.anchor_left = anchor_left
	shape.anchor_top = anchor_top
	shape.anchor_right = anchor_right
	shape.anchor_bottom = anchor_bottom
	shape.color = color
	shape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene_art.add_child(shape)
	return shape

func _build_chapter_silhouette(chapter_id: String) -> void:
	if not is_instance_valid(_scene_art):
		return
	var shadow := Color(0.015, 0.025, 0.04, 0.62)
	var mid := Color(0.045, 0.07, 0.095, 0.48)
	var glow := Color(0.28, 0.38, 0.5, 0.12)
	match chapter_id:
		"awakening":
			_add_scene_shape(0.0, 0.34, 0.16, 0.9, shadow)
			_add_scene_shape(0.84, 0.28, 1.0, 0.9, shadow)
			_add_scene_shape(0.16, 0.78, 0.84, 0.81, mid)
			_add_scene_shape(0.2, 0.29, 0.8, 0.295, glow)
		"silent_hospital":
			_add_scene_shape(0.08, 0.28, 0.92, 0.32, mid)
			_add_scene_shape(0.18, 0.32, 0.22, 0.78, shadow)
			_add_scene_shape(0.78, 0.32, 0.82, 0.78, shadow)
			_add_scene_shape(0.47, 0.28, 0.53, 0.48, glow)
		"forgotten_city":
			_add_scene_shape(0.08, 0.53, 0.2, 0.82, shadow)
			_add_scene_shape(0.24, 0.42, 0.36, 0.82, mid)
			_add_scene_shape(0.66, 0.48, 0.78, 0.82, shadow)
			_add_scene_shape(0.44, 0.24, 0.56, 0.82, glow)
		"last_signal_project":
			for x in [0.12, 0.28, 0.72, 0.88]:
				_add_scene_shape(x, 0.24, x + 0.025, 0.86, shadow)
			_add_scene_shape(0.2, 0.38, 0.8, 0.4, glow)
		"truth":
			_add_scene_shape(0.1, 0.28, 0.14, 0.86, shadow)
			_add_scene_shape(0.86, 0.28, 0.9, 0.86, shadow)
			_add_scene_shape(0.3, 0.26, 0.7, 0.28, glow)
			_add_scene_shape(0.39, 0.72, 0.61, 0.74, mid)
	_scene_drift_tween = create_tween()
	_scene_drift_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_scene_drift_tween.set_loops()
	_scene_drift_tween.tween_property(_scene_art, "position:x", 7.0, 4.0)
	_scene_drift_tween.tween_property(_scene_art, "position:x", -7.0, 4.0)

func _apply_chapter_palette(chapter_id: String) -> void:
	if not is_instance_valid(_signal_accent):
		return
	match chapter_id:
		"awakening":
			_signal_accent.color = Color(0.35, 0.58, 0.82, 0.95)
		"silent_hospital":
			_signal_accent.color = Color(0.48, 0.72, 0.68, 0.95)
		"forgotten_city":
			_signal_accent.color = Color(0.92, 0.58, 0.28, 0.95)
		"last_signal_project":
			_signal_accent.color = Color(0.82, 0.25, 0.13, 0.95)
		"truth":
			_signal_accent.color = Color(0.48, 0.62, 0.92, 0.95)
		_:
			_signal_accent.color = Color(0.82, 0.25, 0.13, 0.95)

func _animate_signal_accent(token: int) -> void:
	if token != _generation or not is_instance_valid(_signal_accent):
		return
	_accent_tween = create_tween()
	_accent_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_accent_tween.set_loops()
	_accent_tween.tween_property(_signal_accent, "modulate:a", 0.28, 1.1)
	_accent_tween.tween_property(_signal_accent, "modulate:a", 0.95, 1.1)

func _load_pages(chapter_id: String, is_outro: bool = false) -> void:
	_pages.clear()
	var language_file := "res://data/chapter_narratives_fa.json" if LocalizationManager.language_code == "fa" else "res://data/chapter_narratives_en.json"
	var chapter: Dictionary = _read_chapter_narrative(language_file, chapter_id)
	if chapter.is_empty() and LocalizationManager.language_code == "fa":
		chapter = _read_chapter_narrative("res://data/chapter_narratives_en.json", chapter_id)
	if chapter.is_empty():
		var fallback: Dictionary = ChapterFlow.get_current_chapter()
		var narrative: Dictionary = fallback.get("narrative", {})
		chapter = {
			"title": str(fallback.get("title", chapter_id)),
			"location": str(fallback.get("location", "")),
			"opening": str(narrative.get("opening", "")),
			"beats": []
		}
	_location_label.text = str(chapter.get("location", ""))
	if is_outro:
		var outro: Dictionary = chapter.get("outro", {})
		_pages.append({
			"title": str(outro.get("title", "END OF CHAPTER")),
			"body": str(outro.get("body", "")),
			"reveal": str(outro.get("reveal", ""))
		})
		return
	_pages.append({
		"title": str(chapter.get("title", chapter_id)),
		"body": str(chapter.get("opening", "")),
		"reveal": ""
	})
	for beat in chapter.get("beats", []):
		if beat is Array and beat.size() >= 3:
			_pages.append({"title": str(beat[0]), "body": str(beat[1]), "reveal": str(beat[2])})
		elif beat is Dictionary:
			_pages.append({
				"title": str(beat.get("title", "")),
				"body": str(beat.get("purpose", "")),
				"reveal": str(beat.get("reveal", ""))
			})

func _read_chapter_narrative(path: String, chapter_id: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Chapter narrative file is invalid: " + path)
		return {}
	var chapter_value: Variant = parsed.get(chapter_id, {})
	if typeof(chapter_value) != TYPE_DICTIONARY:
		return {}
	var chapter: Dictionary = chapter_value
	if str(chapter.get("title", "")).strip_edges().is_empty():
		return {}
	if str(chapter.get("opening", "")).strip_edges().is_empty():
		return {}
	var beats: Variant = chapter.get("beats", [])
	if typeof(beats) != TYPE_ARRAY or beats.is_empty():
		return {}
	for beat in beats:
		if typeof(beat) == TYPE_ARRAY:
			if beat.size() < 3:
				return {}
			for field in beat.slice(0, 3):
				if str(field).strip_edges().is_empty():
					return {}
		elif typeof(beat) == TYPE_DICTIONARY:
				if str(beat.get("title", "")).strip_edges().is_empty():
					return {}
				if str(beat.get("purpose", "")).strip_edges().is_empty():
					return {}
				if str(beat.get("reveal", "")).strip_edges().is_empty():
					return {}
		else:
			return {}
	var outro: Variant = chapter.get("outro", {})
	if typeof(outro) != TYPE_DICTIONARY or outro.is_empty():
		return {}
	for field_name in ["title", "body", "reveal"]:
		if str(outro.get(field_name, "")).strip_edges().is_empty():
			return {}
	return chapter

func _render_page() -> void:
	if _pages.is_empty():
		_finish(_generation)
		return
	var page: Dictionary = _pages[_page_index]
	_chapter_label.text = str(page.get("title", ""))
	_beat_label.text = " " if _page_index == 0 else ("بخش %02d" % _page_index if LocalizationManager.language_code == "fa" else "SEQUENCE %02d" % _page_index)
	_body_label.text = str(page.get("body", ""))
	_reveal_label.text = str(page.get("reveal", ""))
	_progress_label.text = "%d / %d" % [_page_index + 1, _pages.size()]
	_animate_page_camera()
	for label in [_chapter_label, _beat_label, _body_label, _reveal_label, _progress_label]:
		label.modulate.a = 0.0
		var page_fade := create_tween()
		page_fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		page_fade.tween_property(label, "modulate:a", 1.0, 0.32)
	if _is_outro:
		_next_button.text = "رفتن به فصل بعد" if LocalizationManager.language_code == "fa" else "CONTINUE TO NEXT CHAPTER"
	else:
		_next_button.text = ("شروع بازی" if _page_index == _pages.size() - 1 else "ادامه") if LocalizationManager.language_code == "fa" else ("BEGIN" if _page_index == _pages.size() - 1 else "CONTINUE")

func _animate_page_camera() -> void:
	if not is_instance_valid(_cinematic_camera):
		return
	if _camera_tween != null and _camera_tween.is_running():
		_camera_tween.kill()
	var start_position := Vector3(0.0, 2.8, 10.5)
	var end_position := Vector3(0.8, 2.5, 8.6)
	var progress := float(_page_index) / maxf(1.0, float(_pages.size() - 1))
	match _active_chapter_id:
		"awakening":
			start_position = Vector3(-0.9, 2.6, 10.8)
			end_position = Vector3(0.5, 1.9, 7.8)
		"silent_hospital":
			start_position = Vector3(0.0, 2.1, 10.2)
			end_position = Vector3(-0.5, 2.4, 7.9)
		"forgotten_city":
			start_position = Vector3(-1.1, 3.0, 11.0)
			end_position = Vector3(1.0, 2.3, 8.0)
		"last_signal_project":
			start_position = Vector3(0.8, 2.7, 10.6)
			end_position = Vector3(-0.4, 2.0, 7.6)
		"truth":
			start_position = Vector3(0.0, 3.3, 11.5)
			end_position = Vector3(0.0, 1.7, 7.1)
	var target := start_position.lerp(end_position, progress)
	_camera_tween = create_tween()
	_camera_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_camera_tween.tween_method(_set_cinematic_camera_position, _cinematic_camera.position, target, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_camera_tween.parallel().tween_property(_cinematic_camera, "fov", 48.0 - progress * 3.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if is_instance_valid(_cinematic_subject):
		if _subject_tween != null and _subject_tween.is_running():
			_subject_tween.kill()
		_subject_tween = create_tween()
		_subject_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		var turn_angle := deg_to_rad(-12.0 + progress * 24.0)
		_subject_tween.tween_property(_cinematic_subject, "rotation:y", turn_angle, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if is_instance_valid(_cinematic_signal_core):
		if _signal_motion_tween != null and _signal_motion_tween.is_running():
			_signal_motion_tween.kill()
		_signal_motion_tween = create_tween()
		_signal_motion_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		var signal_target := Vector3(-1.45 + progress * 2.9, 1.35 + sin(progress * PI) * 0.55, -3.8)
		_signal_motion_tween.tween_property(_cinematic_signal_core, "position", signal_target, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not _cinematic_subject_markers.is_empty():
		if _subject_markers_tween != null and _subject_markers_tween.is_running():
			_subject_markers_tween.kill()
		_subject_markers_tween = create_tween()
		_subject_markers_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		var show_subject_markers := (_active_chapter_id == "last_signal_project" and _page_index >= 3) or (_active_chapter_id == "truth" and _page_index >= 2)
		var marker_scale := Vector3.ONE if show_subject_markers else Vector3.ZERO
		for marker in _cinematic_subject_markers:
			_subject_markers_tween.tween_property(marker, "scale", marker_scale, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_cinematic_subject_three):
		if _subject_three_tween != null and _subject_three_tween.is_running():
			_subject_three_tween.kill()
		_subject_three_tween = create_tween()
		_subject_three_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		var reveal_subject_three := _active_chapter_id == "truth" and _page_index >= 2
		var target_scale := Vector3.ONE if reveal_subject_three else Vector3.ZERO
		_subject_three_tween.tween_property(_cinematic_subject_three, "scale", target_scale, 0.48).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if reveal_subject_three:
			_subject_three_tween.parallel().tween_property(_cinematic_subject_three, "rotation:y", deg_to_rad(-18.0), 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _set_cinematic_camera_position(position: Vector3) -> void:
	if not is_instance_valid(_cinematic_camera):
		return
	_cinematic_camera.position = position
	_cinematic_camera.look_at(Vector3(0.0, 0.0, -1.5), Vector3.UP)

func _stop_cinematic_tweens() -> void:
	for tween in [_camera_tween, _signal_tween, _scene_drift_tween, _accent_tween, _subject_tween, _signal_motion_tween, _subject_breath_tween, _key_light_tween, _subject_three_tween, _subject_markers_tween]:
		if tween != null and tween.is_running():
			tween.kill()
	_camera_tween = null
	_signal_tween = null
	_scene_drift_tween = null
	_accent_tween = null
	_subject_tween = null
	_signal_motion_tween = null
	_subject_breath_tween = null
	_key_light_tween = null
	_subject_three_tween = null
	_subject_markers_tween = null
	_cinematic_subject_markers.clear()
	_cinematic_subject_three = null

func _advance(token: int) -> void:
	if token != _generation:
		return
	if _page_index >= _pages.size() - 1:
		_finish(token)
		return
	_page_index += 1
	var fade := create_tween()
	fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(_root, "modulate:a", 0.25, 0.12)
	fade.tween_callback(_render_page)
	fade.tween_property(_root, "modulate:a", 1.0, 0.18)

func _finish(token: int) -> void:
	if token != _generation or not is_instance_valid(_active_layer):
		return
	_stop_cinematic_tweens()
	var layer := _active_layer
	_active_layer = null
	var fade_out := create_tween()
	fade_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_out.tween_property(_root, "modulate:a", 0.0, 0.3)
	fade_out.finished.connect(_cleanup_intro.bind(layer, token))

func _cleanup_intro(layer: CanvasLayer, token: int) -> void:
	if token == _generation:
		_stop_cinematic_tweens()
	if is_instance_valid(layer):
		layer.queue_free()
	if token == _generation:
		get_tree().paused = _was_paused
		if _is_outro:
			outro_finished.emit(_active_chapter_id)
		else:
			intro_finished.emit(_active_chapter_id)
