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
var _generation := 0
var _was_paused := false
var _pages: Array = []
var _page_index := 0
var _active_chapter_id := ""
var _is_outro := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func play_chapter_intro(chapter_id: String) -> void:
	_start_sequence(chapter_id, false)

func play_chapter_outro(chapter_id: String) -> void:
	_start_sequence(chapter_id, true)

func _start_sequence(chapter_id: String, is_outro: bool) -> void:
	_generation += 1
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
	var drift := create_tween()
	drift.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	drift.set_loops()
	drift.tween_property(_scene_art, "position:x", 7.0, 4.0)
	drift.tween_property(_scene_art, "position:x", -7.0, 4.0)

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
	var pulse := create_tween()
	pulse.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	pulse.set_loops()
	pulse.tween_property(_signal_accent, "modulate:a", 0.28, 1.1)
	pulse.tween_property(_signal_accent, "modulate:a", 0.95, 1.1)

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
	if typeof(beats) != TYPE_ARRAY:
		return {}
	for beat in beats:
		if typeof(beat) == TYPE_ARRAY and beat.size() < 3:
			return {}
		if typeof(beat) != TYPE_ARRAY and typeof(beat) != TYPE_DICTIONARY:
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
	for label in [_chapter_label, _beat_label, _body_label, _reveal_label, _progress_label]:
		label.modulate.a = 0.0
		var page_fade := create_tween()
		page_fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		page_fade.tween_property(label, "modulate:a", 1.0, 0.32)
	if _is_outro:
		_next_button.text = "رفتن به فصل بعد" if LocalizationManager.language_code == "fa" else "CONTINUE TO NEXT CHAPTER"
	else:
		_next_button.text = ("شروع بازی" if _page_index == _pages.size() - 1 else "ادامه") if LocalizationManager.language_code == "fa" else ("BEGIN" if _page_index == _pages.size() - 1 else "CONTINUE")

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
	var layer := _active_layer
	_active_layer = null
	var fade_out := create_tween()
	fade_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_out.tween_property(_root, "modulate:a", 0.0, 0.3)
	fade_out.finished.connect(_cleanup_intro.bind(layer, token))

func _cleanup_intro(layer: CanvasLayer, token: int) -> void:
	if is_instance_valid(layer):
		layer.queue_free()
	if token == _generation:
		get_tree().paused = _was_paused
		if _is_outro:
			outro_finished.emit(_active_chapter_id)
		else:
			intro_finished.emit(_active_chapter_id)
