extends Node
class_name CombatComponent

signal health_changed(current: float, maximum: float)
signal ammo_changed(current: int, maximum: int)
signal defeated

@export var max_health := 100.0
@export var melee_damage := 20.0
@export var ranged_damage := 15.0
@export var max_ammo := 30

var health := 100.0
var ammo := 12
var is_defeated := false

func _ready() -> void:
    max_health = maxf(1.0, max_health)
    max_ammo = maxi(1, max_ammo)
    melee_damage = maxf(0.0, melee_damage)
    ranged_damage = maxf(0.0, ranged_damage)
    health = max_health
    ammo = clampi(ammo, 0, max_ammo)
    ammo_changed.emit(ammo, max_ammo)

func apply_damage(amount: float) -> void:
    if is_defeated or not is_finite(amount) or amount <= 0.0:
        return
    health = maxf(0.0, health - amount)
    health_changed.emit(health, max_health)
    if health <= 0.0:
        is_defeated = true
        defeated.emit()

func heal(amount: float) -> void:
    if is_defeated or not is_finite(amount) or amount <= 0.0:
        return
    health = minf(max_health, health + amount)
    health_changed.emit(health, max_health)

func fire() -> bool:
    if is_defeated or ammo <= 0:
        return false
    ammo -= 1
    ammo_changed.emit(ammo, max_ammo)
    return true

func reload(reserve_ammo: int) -> int:
    if is_defeated:
        return 0
    var needed := maxi(0, max_ammo - ammo)
    var loaded := mini(needed, maxi(0, reserve_ammo))
    ammo += loaded
    ammo_changed.emit(ammo, max_ammo)
    return loaded
