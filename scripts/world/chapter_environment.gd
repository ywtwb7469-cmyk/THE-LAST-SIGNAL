extends Node3D
## Shared lightweight environment setup for the chapter scenes.

@export var fog_enabled_for_chapter: bool = false
@export var fog_density: float = 0.008
@export var ambient_energy: float = 0.45
@export var sun_color: Color = Color(0.55, 0.63, 0.78)
@export var sun_energy: float = 0.35

func _ready() -> void:
	_apply_environment()
	_setup_chapter_particles()

func _apply_environment() -> void:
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

func _setup_chapter_particles() -> void:
	# Use the actual scene root name: current_chapter may be a numeric save ID.
	var scene_name := name.to_lower()
	var profile := "dust"
	if scene_name.contains("awakening"):
		profile = "metro_mist"
	elif scene_name.contains("silenthospital") or scene_name.contains("silent_hospital"):
		profile = "hospital_dust"
	elif scene_name.contains("forgotten") or scene_name.contains("city"):
		profile = "city_dust"
	elif scene_name.contains("lastsignalproject") or scene_name.contains("last_signal_project"):
		profile = "research_steam"
	elif scene_name.contains("truth"):
		profile = "archive_dust"

	if profile == "research_steam":
		_add_steam_vent(Vector3(-5.5, 0.7, -16.0))
		_add_steam_vent(Vector3(5.5, 0.7, -39.0))
		return

	var is_metro := profile == "metro_mist"
	var is_city := profile == "city_dust"
	var particles := CPUParticles3D.new()
	particles.name = "ChapterAmbientParticles"
	particles.amount = 18 if is_city else (22 if is_metro else 14)
	particles.lifetime = 11.0 if is_city else 9.0
	particles.preprocess = 2.0
	particles.emitting = true
	particles.position = Vector3(0.0, 2.2, -40.0 if is_city else -34.0)
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.emission_box_extents = Vector3(9.0, 3.0, 42.0) if is_city else Vector3(7.5, 2.5, 34.0)
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.42, 0.035, 0.0) if is_city else (Vector3(0.12, 0.04, 0.0) if is_metro else Vector3(0.2, 0.08, 0.0))
	process.spread = 18.0
	process.gravity = Vector3.ZERO
	process.initial_velocity_min = 0.055 if is_city else (0.025 if is_metro else 0.045)
	process.initial_velocity_max = 0.18 if is_city else (0.09 if is_metro else 0.14)
	process.scale_min = 0.022 if is_city else (0.025 if is_metro else 0.018)
	process.scale_max = 0.048 if is_city else (0.055 if is_metro else 0.035)
	particles.process_material = process
	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.04
	particle_mesh.height = 0.08
	var particle_material := StandardMaterial3D.new()
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if is_city:
		particle_material.albedo_color = Color(0.82, 0.58, 0.38, 0.18)
	elif is_metro:
		particle_material.albedo_color = Color(0.58, 0.68, 0.78, 0.16)
	else:
		particle_material.albedo_color = Color(0.72, 0.75, 0.78, 0.22)
	particle_mesh.material = particle_material
	particles.draw_pass_1 = particle_mesh
	add_child(particles)

func _add_steam_vent(vent_position: Vector3) -> void:
	var particles := CPUParticles3D.new()
	particles.name = "LocalizedSteamVent"
	particles.position = vent_position
	particles.amount = 7
	particles.lifetime = 2.8
	particles.preprocess = 0.8
	particles.emitting = true
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.emission_box_extents = Vector3(0.35, 0.12, 0.35)
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.0, 1.0, 0.0)
	process.spread = 12.0
	process.gravity = Vector3(0.0, 0.025, 0.0)
	process.initial_velocity_min = 0.12
	process.initial_velocity_max = 0.24
	process.scale_min = 0.06
	process.scale_max = 0.12
	particles.process_material = process
	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.09
	particle_mesh.height = 0.18
	var particle_material := StandardMaterial3D.new()
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particle_material.albedo_color = Color(0.62, 0.72, 0.82, 0.12)
	particle_mesh.material = particle_material
	particles.draw_pass_1 = particle_mesh
	add_child(particles)
