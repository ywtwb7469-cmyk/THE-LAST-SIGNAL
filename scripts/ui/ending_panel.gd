extends Control

@onready var title_label: Label = get_node_or_null("Panel/Title")
@onready var description_label: Label = get_node_or_null("Panel/Description")

const DESCRIPTIONS := {
    "freedom": "Parham stops the core and chooses an independent life. Sara takes her own path.",
    "reset": "The reconstruction protocol is activated. The cycle begins again.",
    "last_copy": "Parham accepts his reconstructed identity and chooses to build a new self.",
    "two_survivors": "Parham and Sara escape together. Sara later chooses an independent life.",
    "subject_three": "Parham chooses an alliance with the masked man: Subject 03.",
    "silence": "The center communications are cut. The original subject remains unknown.",
    "last_signal": "The hidden archive is unlocked. After the credits, a radio signal reveals that the project is not over."
}

func _ready() -> void:
    hide()
    EndingManager.ending_selected.connect(_on_ending_selected)

func _on_ending_selected(ending_id: String, ending_title: String) -> void:
    show()
    if title_label:
        title_label.text = ending_title.to_upper()
    if description_label:
        description_label.text = str(DESCRIPTIONS.get(ending_id, "The story has ended."))
