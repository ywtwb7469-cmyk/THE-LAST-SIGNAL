extends Node3D
## Shared lightweight environment setup for the chapter scenes.
@export var fog_enabled_for_chapter: bool = false
@export var fog_density: float = 0.008
@export var ambient_energy: float = 0.45
@export var sun_color: Color = Color(0.55, 0.63, 0.78)
@export var sun_energy: float = 0.35

func _ready() -> void:
	var world := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world == null or world.environment == null:
		return
	world.environment.fog_enabled = fog_enabled_for_chapter
	world.environment.fog_light_color = sun_color
	world.environment.fog_density = fog_density if fog_enabled_for_chapter else 0.0
	world.environment.volumetric_fog_enabled = false
	world.environment.ambient_light_energy = ambient_energy
	var key_light := get_node_or_null("KeyLight") as DirectionalLight3D
	if key_light != null:
		key_light.light_color = sun_color
		key_light.light_energy = sun_energy
