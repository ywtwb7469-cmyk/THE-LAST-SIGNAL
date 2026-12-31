extends Node

var _active_layer: CanvasLayer
var _generation := 0
var _was_paused := false

func play_chapter_intro(chapter_id: String) -> void:
    _generation += 1
    var token := _generation
    _was_paused = get_tree().paused
    get_tree().paused = true
    if is_instance_valid(_active_layer):
        _active_layer.queue_free()
    _active_layer = CanvasLayer.new()
    _active_layer.layer = 90
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.process_mode = Node.PROCESS_MODE_ALWAYS
    root.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
    root.modulate.a = 0.0
    _active_layer.add_child(root)
    var backdrop := ColorRect.new()
    backdrop.color = Color(0.008, 0.015, 0.028, 0.96)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_child(backdrop)
    var title := Label.new()
    title.text = LocalizationManager.tr_key(chapter_id)
    title.anchor_left = 0.1
    title.anchor_right = 0.9
    title.anchor_top = 0.38
    title.anchor_bottom = 0.5
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 34)
    title.add_theme_color_override("font_color", Color(0.88, 0.82, 0.68))
    root.add_child(title)
    var subtitle := Label.new()
    var chapter_data: Dictionary = ChapterFlow.get_current_chapter()
    var narrative: Dictionary = chapter_data.get("narrative", {})
    var location_text := str(chapter_data.get("location", ""))
    var opening_text := str(narrative.get("opening", ""))
    subtitle.text = location_text + "\n\n" + opening_text if not opening_text.is_empty() else LocalizationManager.tr_key(chapter_id + "_subtitle")
    subtitle.anchor_left = 0.12
    subtitle.anchor_right = 0.88
    subtitle.anchor_top = 0.51
    subtitle.anchor_bottom = 0.64
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    subtitle.add_theme_font_size_override("font_size", 18)
    subtitle.add_theme_color_override("font_color", Color(0.72, 0.78, 0.86))
    root.add_child(subtitle)
    var skip := Button.new()
    skip.text = LocalizationManager.tr_key("skip")
    skip.anchor_left = 0.5
    skip.anchor_right = 0.5
    skip.anchor_top = 0.78
    skip.anchor_bottom = 0.78
    skip.offset_left = -70
    skip.offset_right = 70
    skip.offset_top = 0
    skip.offset_bottom = 44
    skip.pressed.connect(_finish.bind(token))
    root.add_child(skip)
    get_tree().root.add_child(_active_layer)
    var fade_in := create_tween()
    fade_in.tween_property(root, "modulate:a", 1.0, 0.35)
    await get_tree().create_timer(2.8, true).timeout
    _finish(token)

func _finish(token: int) -> void:
    if token != _generation or not is_instance_valid(_active_layer):
        return
    var layer := _active_layer
    _active_layer = null
    var root := layer.get_child(0) as Control
    var fade_out := create_tween()
    fade_out.tween_property(root, "modulate:a", 0.0, 0.35)
    fade_out.finished.connect(layer.queue_free)
    get_tree().paused = _was_paused
