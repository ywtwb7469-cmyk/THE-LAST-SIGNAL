extends SpotLight3D
class_name PlayerFlashlight

@export var max_battery := 100.0
@export var drain_per_second := 0.8
@export var recharge_per_second := 0.0

var battery := 100.0
var enabled_by_player := true

func _ready() -> void:
    battery = max_battery
    visible = enabled_by_player

func toggle() -> void:
    if battery <= 0.0:
        enabled_by_player = false
    else:
        enabled_by_player = not enabled_by_player
    visible = enabled_by_player

func _process(delta: float) -> void:
    if enabled_by_player and battery > 0.0:
        battery = maxf(0.0, battery - drain_per_second * delta)
        if battery <= 0.0:
            enabled_by_player = false
            visible = false
    elif recharge_per_second > 0.0:
        battery = minf(max_battery, battery + recharge_per_second * delta)
