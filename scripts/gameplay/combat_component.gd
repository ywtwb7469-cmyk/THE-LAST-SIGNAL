extends Node
class_name CombatComponent

signal health_changed(current: float, maximum: float)
signal defeated

@export var max_health := 100.0
@export var melee_damage := 20.0
@export var ranged_damage := 15.0
@export var max_ammo := 30

var health := 100.0
var ammo := 12
var is_defeated := false

func _ready() -> void:
    health = max_health

func apply_damage(amount: float) -> void:
    if is_defeated or amount <= 0.0:
        return
    health = maxf(0.0, health - amount)
    health_changed.emit(health, max_health)
    if health <= 0.0:
        is_defeated = true
        defeated.emit()

func heal(amount: float) -> void:
    if is_defeated:
        return
    health = minf(max_health, health + maxf(0.0, amount))
    health_changed.emit(health, max_health)

func fire() -> bool:
    if is_defeated or ammo <= 0:
        return false
    ammo -= 1
    return true

func reload(reserve_ammo: int) -> int:
    var needed := maxi(0, max_ammo - ammo)
    var loaded := mini(needed, maxi(0, reserve_ammo))
    ammo += loaded
    return loaded
