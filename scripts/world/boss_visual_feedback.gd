extends Node
## Low-cost emissive feedback for the Watcher boss. Uses per-instance material copies.
@export var pulse_speed: float = 1.65
@export var pulse_depth: float = 0.22
@export var core_base_energy: float = 1.7
@export var eye_base_energy: float = 2.4
@export var signal_base_energy: float = 0.85

var _clock := 0.0
var _materials: Array[Dictionary] = []

func _ready() -> void:
	_register_emissive_part("Core", core_base_energy)
	_register_emissive_part("LeftEye", eye_base_energy)
	_register_emissive_part("RightEye", eye_base_energy)
	_register_emissive_part("ChestSignalUpper", signal_base_energy)
	_register_emissive_part("ChestSignalLower", signal_base_energy)

func _register_emissive_part(node_name: String, base_energy: float) -> void:
	var actor := get_parent() as Node3D
	if actor == null:
		return
	var mesh := actor.get_node_or_null(node_name) as MeshInstance3D
	if mesh == null or mesh.material_override == null:
		return
	var material := mesh.material_override.duplicate() as StandardMaterial3D
	if material == null or not material.emission_enabled:
		return
	mesh.material_override = material
	_materials.append({"material": material, "base": base_energy, "phase": float(_materials.size()) * 0.42})

func _process(delta: float) -> void:
	if _materials.is_empty():
		return
	_clock += delta
	for entry in _materials:
		var material: StandardMaterial3D = entry.material
		var phase: float = entry.phase
		var base: float = entry.base
		var pulse := 1.0 + sin(_clock * pulse_speed + phase) * pulse_depth
		material.emission_energy_multiplier = base * pulse
