extends CanvasLayer

var _buttons: Dictionary = {}
var _title_label: Label
var _menu_container: Control
var _language_button: Button
var _difficulty_button: Button

func _ready() -> void:
    layer = 30
    LocalizationManager.language_changed.connect(_refresh_language)
    GameState.difficulty = str(SettingsManager.get_setting("difficulty", GameState.difficulty))
    _build_menu()
    _refresh_language(LocalizationManager.language_code)

func _build_menu() -> void:
    var backdrop := ColorRect.new()
    backdrop.color = Color(0.015, 0.025, 0.045, 0.92)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(backdrop)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    center.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
    _menu_container = center
    add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(320, 560)
    center.add_child(panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 9)
    panel.add_child(layout)

    _title_label = Label.new()
    _title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _title_label.add_theme_font_size_override("font_size", 30)
    layout.add_child(_title_label)

    _buttons["new_game"] = _add_button(layout, "NEW GAME", func(): GameDirector.start_new_game())
    _buttons["continue"] = _add_button(layout, "CONTINUE", _continue_game)
    _buttons["chapter_select"] = _add_button(layout, "CHAPTER SELECT", _open_chapter_select)
    _buttons["slot1"] = _add_button(layout, "LOAD SLOT 1", func(): _load_slot(1))
    _buttons["slot2"] = _add_button(layout, "LOAD SLOT 2", func(): _load_slot(2))
    _buttons["slot3"] = _add_button(layout, "LOAD SLOT 3", func(): _load_slot(3))
    _language_button = _add_button(layout, "LANGUAGE", _toggle_language)
    _difficulty_button = _add_button(layout, "DIFFICULTY", _cycle_difficulty)
    _buttons["settings"] = _add_button(layout, "SETTINGS", _open_settings)
    _buttons["extras"] = _add_button(layout, "EXTRAS", _open_extras)
    _buttons["exit"] = _add_button(layout, "EXIT", _exit_game)

func _add_button(parent: VBoxContainer, label: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = label
    button.custom_minimum_size = Vector2(260, 39)
    button.pressed.connect(action)
    parent.add_child(button)
    return button

func _refresh_language(_code: String) -> void:
    if _menu_container:
        _menu_container.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
    if _title_label:
        _title_label.text = LocalizationManager.tr_key("game_title")
    if _buttons.has("new_game"):
        _buttons["new_game"].text = LocalizationManager.tr_key("new_game")
        _buttons["continue"].text = LocalizationManager.tr_key("continue")
        _buttons["chapter_select"].text = LocalizationManager.tr_key("chapter_select")
        _buttons["slot1"].text = "ذخیره ۱" if LocalizationManager.language_code == "fa" else "LOAD SLOT 1"
        _buttons["slot2"].text = "ذخیره ۲" if LocalizationManager.language_code == "fa" else "LOAD SLOT 2"
        _buttons["slot3"].text = "ذخیره ۳" if LocalizationManager.language_code == "fa" else "LOAD SLOT 3"
        _buttons["settings"].text = LocalizationManager.tr_key("settings")
        _buttons["extras"].text = LocalizationManager.tr_key("extras")
        _buttons["exit"].text = LocalizationManager.tr_key("exit")
    if _language_button:
        _language_button.text = "English" if LocalizationManager.language_code == "fa" else "فارسی"
    if _difficulty_button:
        _difficulty_button.text = LocalizationManager.tr_key("difficulty") + ": " + LocalizationManager.tr_key(GameState.difficulty)

func _toggle_language() -> void:
    var next_code := "en" if LocalizationManager.language_code == "fa" else "fa"
    LocalizationManager.set_language(next_code)

func _cycle_difficulty() -> void:
    var levels := ["story", "normal", "hard"]
    var index := levels.find(GameState.difficulty)
    GameState.difficulty = levels[(index + 1) % levels.size()]
    SettingsManager.set_setting("difficulty", GameState.difficulty)
    _refresh_language(LocalizationManager.language_code)

func _continue_game() -> void:
    if not GameDirector.continue_game(1):
        _show_message(LocalizationManager.tr_key("no_saved_game"))

func _load_slot(slot: int) -> void:
    if not GameDirector.continue_game(slot):
        _show_message(LocalizationManager.tr_key("empty_save_slot"))

func _open_chapter_select() -> void:
    var window := Window.new()
    window.title = LocalizationManager.tr_key("chapter_select")
    window.size = Vector2i(340, 430)
    window.transient = true
    var column := VBoxContainer.new()
    column.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
    column.add_theme_constant_override("separation", 10)
    column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    window.add_child(column)
    var chapters: Array = ChapterFlow.chapter_data.get("chapters", [])
    for chapter in chapters:
        var chapter_id := str(chapter.get("id", ""))
        var button := Button.new()
        var unlocked := GameDirector.is_chapter_unlocked(chapter_id)
        var chapter_title := LocalizationManager.tr_key(str(chapter.get("title", chapter_id)))
        button.text = chapter_title if unlocked else "🔒 " + chapter_title
        button.custom_minimum_size = Vector2(290, 48)
        button.disabled = not unlocked
        if unlocked:
            button.pressed.connect(_select_chapter.bind(chapter_id, window))
        column.add_child(button)
    window.close_requested.connect(window.queue_free)
    add_child(window)
    window.popup_centered()

func _select_chapter(chapter_id: String, window: Window) -> void:
    window.queue_free()
    if not GameDirector.start_chapter(chapter_id):
        _show_message(LocalizationManager.tr_key("chapter_unavailable"))

func _open_settings() -> void:
    var window := Window.new()
    window.title = LocalizationManager.tr_key("settings")
    window.size = Vector2i(380, 560)
    window.transient = true
    var column := VBoxContainer.new()
    column.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.language_code == "fa" else Control.LAYOUT_DIRECTION_LTR
    column.add_theme_constant_override("separation", 8)
    column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    window.add_child(column)
    _add_option_row(column, "graphics_quality", [["low", "low"], ["medium", "medium"], ["high", "high"]], str(SettingsManager.get_setting("graphics", "medium")), "graphics")
    _add_option_row(column, "frame_rate", [["30", "30_fps"], ["60", "60_fps"]], str(SettingsManager.get_setting("fps_limit", 30)), "fps_limit")
    var sensitivity_label := Label.new()
    sensitivity_label.text = LocalizationManager.tr_key("camera_sensitivity")
    column.add_child(sensitivity_label)
    var sensitivity_slider := HSlider.new()
    sensitivity_slider.min_value = 0.5
    sensitivity_slider.max_value = 2.0
    sensitivity_slider.step = 0.05
    sensitivity_slider.value = float(SettingsManager.get_setting("camera_sensitivity", 1.0))
    sensitivity_slider.value_changed.connect(_set_camera_sensitivity)
    column.add_child(sensitivity_slider)
    var channels := [
        [AudioManager.AudioChannel.MASTER, "MASTER"],
        [AudioManager.AudioChannel.MUSIC, "MUSIC"],
        [AudioManager.AudioChannel.SFX, "SFX"],
        [AudioManager.AudioChannel.DIALOGUE, "DIALOGUE"],
        [AudioManager.AudioChannel.AMBIENCE, "AMBIENCE"]
    ]
    for entry in channels:
        var channel: int = entry[0]
        var label := Label.new()
        label.text = LocalizationManager.tr_key(str(entry[1]))
        column.add_child(label)
        var slider := HSlider.new()
        slider.min_value = 0.0
        slider.max_value = 1.0
        slider.step = 0.05
        slider.value = AudioManager.get_channel_volume(channel)
        slider.value_changed.connect(_set_audio_volume.bind(channel))
        column.add_child(slider)
    var close_button := Button.new()
    close_button.text = LocalizationManager.tr_key("close")
    close_button.pressed.connect(window.queue_free)
    column.add_child(close_button)
    window.close_requested.connect(window.queue_free)
    add_child(window)
    window.popup_centered()

func _add_option_row(parent: VBoxContainer, title_key: String, choices: Array, selected_value: String, setting_key: String) -> void:
    var row := HBoxContainer.new()
    var label := Label.new()
    label.text = LocalizationManager.tr_key(title_key)
    row.add_child(label)
    var option := OptionButton.new()
    var selected_index := 0
    for index in range(choices.size()):
        var choice: Array = choices[index]
        option.add_item(LocalizationManager.tr_key(str(choice[1])))
        option.set_item_metadata(index, str(choice[0]))
        if str(choice[0]) == selected_value:
            selected_index = index
    option.select(selected_index)
    option.item_selected.connect(_on_setting_option_selected.bind(option, setting_key))
    row.add_child(option)
    parent.add_child(row)

func _on_setting_option_selected(index: int, option: OptionButton, setting_key: String) -> void:
    SettingsManager.set_setting(setting_key, str(option.get_item_metadata(index)))

func _set_camera_sensitivity(value: float) -> void:
    SettingsManager.set_setting("camera_sensitivity", value)

func _set_audio_volume(value: float, channel: int) -> void:
    # AudioManager writes the canonical per-channel setting and applies the bus level.
    AudioManager.set_channel_volume(channel, value)

func _open_extras() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = LocalizationManager.tr_key("extras")
    var lines: Array[String] = [LocalizationManager.tr_key("collected_evidence")]
    for clue_id in GameState.clues:
        lines.append("- " + LocalizationManager.tr_key(clue_id))
    if GameState.clues.is_empty():
        lines.append(LocalizationManager.tr_key("no_evidence"))
    lines.append("")
    lines.append(LocalizationManager.tr_key("unlocked_achievements"))
    var achievement_titles := AchievementManager.get_unlocked_titles()
    for achievement_title in achievement_titles:
        lines.append("- " + achievement_title)
    if achievement_titles.is_empty():
        lines.append(LocalizationManager.tr_key("no_achievements"))
    lines.append("")
    var ending_title := EndingManager.get_ending_title(GameState.ending_id) if not GameState.ending_id.is_empty() else LocalizationManager.tr_key("none")
    lines.append(LocalizationManager.tr_key("completed_endings") + ": " + ending_title)
    dialog.dialog_text = "\n".join(PackedStringArray(lines))
    add_child(dialog)
    dialog.popup_centered()

func _exit_game() -> void:
    get_tree().quit()

func _show_message(message: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.dialog_text = message
    add_child(dialog)
    dialog.popup_centered()
