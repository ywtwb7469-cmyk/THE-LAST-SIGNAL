extends SpotLight3D
class_name PlayerFlashlight

signal battery_changed(current: float, maximum: float)

@export var max_battery := 100.0
@export var drain_per_second := 0.8
@export var recharge_per_second := 0.0

var battery := 100.0
var enabled_by_player := true
var _last_reported_battery := -1

func _ready() -> void:
    battery = clampf(GameState.flashlight_battery, 0.0, max_battery)
    enabled_by_player = GameState.flashlight_enabled and battery > 0.0
    visible = enabled_by_player
    _emit_battery_if_changed(true)

func toggle() -> void:
    if battery <= 0.0:
        enabled_by_player = false
    else:
        enabled_by_player = not enabled_by_player
    visible = enabled_by_player
    GameState.flashlight_enabled = enabled_by_player

func _process(delta: float) -> void:
    if enabled_by_player and battery > 0.0:
        battery = maxf(0.0, battery - drain_per_second * delta)
        if battery <= 0.0:
            enabled_by_player = false
            visible = false
            GameState.flashlight_enabled = false
    elif recharge_per_second > 0.0:
        battery = minf(max_battery, battery + recharge_per_second * delta)
    _emit_battery_if_changed()

func recharge(amount: float) -> void:
    battery = minf(max_battery, battery + maxf(0.0, amount))
    if battery > 0.0 and enabled_by_player:
        visible = true
    _emit_battery_if_changed(true)

func _emit_battery_if_changed(force: bool = false) -> void:
    var rounded := roundi(battery)
    if force or rounded != _last_reported_battery:
        _last_reported_battery = rounded
        GameState.flashlight_battery = battery
        battery_changed.emit(battery, max_battery)
