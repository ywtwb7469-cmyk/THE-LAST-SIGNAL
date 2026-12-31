extends CanvasLayer

var _panel: PanelContainer

func _ready() -> void:
    layer = 30
    _build_menu()

func _build_menu() -> void:
    var backdrop := ColorRect.new()
    backdrop.color = Color(0.015, 0.025, 0.045, 0.92)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(backdrop)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    _panel = PanelContainer.new()
    _panel.custom_minimum_size = Vector2(320, 340)
    center.add_child(_panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 14)
    _panel.add_child(layout)

    var title := Label.new()
    title.text = "THE LAST SIGNAL"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30)
    layout.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "A survival story"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(subtitle)

    _add_button(layout, "NEW GAME", _start_new_game)
    _add_button(layout, "CONTINUE", _continue_game)
    _add_button(layout, "LOAD SLOT 1", func(): _load_slot(1))
    _add_button(layout, "LOAD SLOT 2", func(): _load_slot(2))
    _add_button(layout, "LOAD SLOT 3", func(): _load_slot(3))

func _add_button(parent: VBoxContainer, label: String, action: Callable) -> void:
    var button := Button.new()
    button.text = label
    button.custom_minimum_size = Vector2(260, 46)
    button.pressed.connect(action)
    parent.add_child(button)

func _start_new_game() -> void:
    GameDirector.start_new_game()

func _continue_game() -> void:
    if not GameDirector.continue_game(1):
        _show_message("No saved game in slot 1.")

func _load_slot(slot: int) -> void:
    if not GameDirector.continue_game(slot):
        _show_message("This save slot is empty or unavailable.")

func _show_message(message: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.dialog_text = message
    add_child(dialog)
    dialog.popup_centered()
