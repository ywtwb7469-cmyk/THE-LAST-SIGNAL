extends Control

@onready var health_label: Label = get_node_or_null("TopLeft/HealthLabel")
@onready var ammo_label: Label = get_node_or_null("TopLeft/AmmoLabel")
@onready var objective_label: Label = get_node_or_null("TopCenter/ObjectiveLabel")
@onready var trust_label: Label = get_node_or_null("TopRight/TrustLabel")

func _ready() -> void:
    GameState.trust_changed.connect(_refresh_trust)
    _refresh_trust(GameState.sara_trust)

func set_health(current: float, maximum: float) -> void:
    if health_label:
        health_label.text = "HP  %d / %d" % [roundi(current), roundi(maximum)]

func set_ammo(current: int, reserve: int) -> void:
    if ammo_label:
        ammo_label.text = "AMMO  %d / %d" % [current, reserve]

func set_objective(value: String) -> void:
    if objective_label:
        objective_label.text = value

func _refresh_trust(value: int) -> void:
    if trust_label:
        trust_label.text = "SARA TRUST  %d" % value
