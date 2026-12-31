extends Control

signal choice_selected(index: int)

var _was_paused := false

@onready var speaker_label: Label = get_node_or_null("Panel/Speaker")
@onready var line_label: Label = get_node_or_null("Panel/Line")
@onready var first_button: Button = get_node_or_null("Panel/ChoiceOne")
@onready var second_button: Button = get_node_or_null("Panel/ChoiceTwo")

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    hide()
    _refresh_direction(LocalizationManager.language_code)
    LocalizationManager.language_changed.connect(_refresh_direction)
    DialogueManager.dialogue_started.connect(_on_dialogue_started)
    DialogueManager.choices_presented.connect(_on_choices_presented)
    DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
    choice_selected.connect(DialogueManager.select_choice)
    if DialogueManager.active_node_id != "":
        DialogueManager._show_current_node()
    if first_button:
        first_button.pressed.connect(func(): choice_selected.emit(0))
    if second_button:
        second_button.pressed.connect(func(): choice_selected.emit(1))

func _on_dialogue_started(speaker: String, line: String) -> void:
    _was_paused = get_tree().paused
    get_tree().paused = true
    show()
    if speaker_label:
        speaker_label.text = speaker
    if line_label:
        line_label.text = line

func _on_choices_presented(first_text: String, second_text: String) -> void:
    if first_button:
        first_button.text = first_text
    if second_button:
        second_button.text = second_text

func _on_dialogue_finished(_dialogue_id: String) -> void:
    hide()
    get_tree().paused = _was_paused

func _refresh_direction(code: String) -> void:
    layout_direction = Control.LAYOUT_DIRECTION_RTL if code == "fa" else Control.LAYOUT_DIRECTION_LTR
