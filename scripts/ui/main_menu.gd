extends CanvasLayer

var _buttons: Dictionary = {}
var _title_label: Label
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
    add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(320, 390)
    center.add_child(panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 12)
    panel.add_child(layout)

    _title_label = Label.new()
    _title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _title_label.add_theme_font_size_override("font_size", 30)
    layout.add_child(_title_label)

    _buttons["new_game"] = _add_button(layout, "NEW GAME", func(): GameDirector.start_new_game())
    _buttons["continue"] = _add_button(layout, "CONTINUE", _continue_game)
    _buttons["slot1"] = _add_button(layout, "LOAD SLOT 1", func(): _load_slot(1))
    _buttons["slot2"] = _add_button(layout, "LOAD SLOT 2", func(): _load_slot(2))
    _buttons["slot3"] = _add_button(layout, "LOAD SLOT 3", func(): _load_slot(3))
    _language_button = _add_button(layout, "LANGUAGE", _toggle_language)
    _difficulty_button = _add_button(layout, "DIFFICULTY", _cycle_difficulty)

func _add_button(parent: VBoxContainer, label: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = label
    button.custom_minimum_size = Vector2(260, 46)
    button.pressed.connect(action)
    parent.add_child(button)
    return button

func _refresh_language(_code: String) -> void:
    if _title_label:
        _title_label.text = LocalizationManager.tr_key("game_title")
    if _buttons.has("new_game"):
        _buttons["new_game"].text = LocalizationManager.tr_key("new_game")
        _buttons["continue"].text = LocalizationManager.tr_key("continue")
        _buttons["slot1"].text = "ذخیره ۱" if LocalizationManager.language_code == "fa" else "LOAD SLOT 1"
        _buttons["slot2"].text = "ذخیره ۲" if LocalizationManager.language_code == "fa" else "LOAD SLOT 2"
        _buttons["slot3"].text = "ذخیره ۳" if LocalizationManager.language_code == "fa" else "LOAD SLOT 3"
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

func _show_message(message: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.dialog_text = message
    add_child(dialog)
    dialog.popup_centered()
