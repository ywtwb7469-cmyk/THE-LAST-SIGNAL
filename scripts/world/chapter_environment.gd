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
		profile = "city_rain"
	elif scene_name.contains("lastsignalproject") or scene_name.contains("last_signal_project"):
		profile = "research_steam"
	elif scene_name.contains("truth"):
		profile = "archive_dust"

	if profile == "research_steam":
		_add_steam_vent(Vector3(-5.5, 0.7, -16.0))
		_add_steam_vent(Vector3(5.5, 0.7, -39.0))
		return

	var particles := CPUParticles3D.new()
	particles.name = "ChapterAmbientParticles"
	particles.preprocess = 2.0
	particles.emitting = true
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.spread = 18.0
	particles.gravity = Vector3.ZERO
	var particle_color := Color(0.72, 0.75, 0.78, 0.22)

	match profile:
		"metro_mist":
			particles.amount = 22
			particles.lifetime = 9.0
			particles.position = Vector3(0.0, 2.2, -34.0)
			particles.emission_box_extents = Vector3(7.5, 2.5, 34.0)
			particles.direction = Vector3(0.12, 0.04, 0.0)
			particles.initial_velocity_min = 0.025
			particles.initial_velocity_max = 0.09
			particles.scale_amount_min = 0.025
			particles.scale_amount_max = 0.055
			particle_color = Color(0.58, 0.68, 0.78, 0.16)
		"hospital_dust":
			# Sparse, slow dust keeps the hospital readable rather than foggy.
			particles.amount = 10
			particles.lifetime = 10.0
			particles.position = Vector3(0.0, 1.8, -34.0)
			particles.emission_box_extents = Vector3(7.0, 2.0, 32.0)
			particles.direction = Vector3(0.08, 0.025, 0.0)
			particles.initial_velocity_min = 0.018
			particles.initial_velocity_max = 0.065
			particles.scale_amount_min = 0.016
			particles.scale_amount_max = 0.032
			particle_color = Color(0.72, 0.70, 0.62, 0.13)
		"city_rain":
			# Sparse rain streaks add weather depth without filling the road view.
			particles.amount = 28
			particles.lifetime = 2.8
			particles.position = Vector3(0.0, 5.2, -42.0)
			particles.emission_box_extents = Vector3(9.0, 2.8, 44.0)
			particles.direction = Vector3(-0.08, -1.0, 0.02)
			particles.spread = 5.0
			particles.gravity = Vector3(0.0, -0.08, 0.0)
			particles.initial_velocity_min = 0.75
			particles.initial_velocity_max = 1.25
			particles.scale_amount_min = 0.012
			particles.scale_amount_max = 0.022
			particle_color = Color(0.52, 0.64, 0.76, 0.18)
		"archive_dust":
			# Cooler, very subtle motes support the quiet memory-core atmosphere.
			particles.amount = 9
			particles.lifetime = 12.0
			particles.position = Vector3(0.0, 2.4, -42.0)
			particles.emission_box_extents = Vector3(7.0, 2.8, 36.0)
			particles.direction = Vector3(0.035, 0.055, 0.0)
			particles.initial_velocity_min = 0.012
			particles.initial_velocity_max = 0.052
			particles.scale_amount_min = 0.014
			particles.scale_amount_max = 0.028
			particle_color = Color(0.46, 0.58, 0.82, 0.12)
		_:
			particles.amount = 14
			particles.lifetime = 9.0
			particles.position = Vector3(0.0, 2.2, -34.0)
			particles.emission_box_extents = Vector3(7.5, 2.5, 34.0)
			particles.direction = Vector3(0.2, 0.08, 0.0)
			particles.initial_velocity_min = 0.045
			particles.initial_velocity_max = 0.14
			particles.scale_amount_min = 0.018
			particles.scale_amount_max = 0.035

	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.04
	particle_mesh.height = 0.08
	var particle_material := StandardMaterial3D.new()
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particle_material.albedo_color = particle_color
	particle_mesh.material = particle_material
	particles.mesh = particle_mesh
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
	particles.direction = Vector3(0.0, 1.0, 0.0)
	particles.spread = 12.0
	particles.gravity = Vector3(0.0, 0.025, 0.0)
	particles.initial_velocity_min = 0.12
	particles.initial_velocity_max = 0.24
	particles.scale_amount_min = 0.06
	particles.scale_amount_max = 0.12
	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.09
	particle_mesh.height = 0.18
	var particle_material := StandardMaterial3D.new()
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particle_material.albedo_color = Color(0.62, 0.72, 0.82, 0.12)
	particle_mesh.material = particle_material
	particles.mesh = particle_mesh
	add_child(particles)
