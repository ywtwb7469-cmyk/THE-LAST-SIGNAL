extends Node3D
## Chapter 03 weather profile: cloudy western sunset with absolutely no fog.

@export var ambient_energy: float = 0.62
@export var sun_energy: float = 0.72

func _ready() -> void:
	_apply_overcast_sunset()
	_add_western_wind_dust()

func _apply_overcast_sunset() -> void:
	var world_environment := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_environment == null:
		push_warning("Chapter 03: WorldEnvironment node is missing.")
		return

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ShaderMaterial.new()
	var sky_shader := Shader.new()
	sky_shader.code = """
shader_type sky;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float cloud_field(vec2 p) {
	// Two inexpensive noise layers retain broad cloud shapes while reducing sky cost on mobile.
	float broad_clouds = noise2(p) * 0.72;
	float fine_clouds = noise2(p * 2.1 + vec2(7.4, 3.2)) * 0.28;
	return broad_clouds + fine_clouds;
}

void sky() {
	vec3 direction = normalize(EYEDIR);
	float height = clamp(direction.y * 0.5 + 0.5, 0.0, 1.0);
	vec3 zenith = vec3(0.19, 0.25, 0.34);
	vec3 horizon = vec3(0.48, 0.49, 0.48);
	vec3 sky_color = mix(horizon, zenith, smoothstep(0.02, 0.92, height));

	vec2 cloud_uv = direction.xz / max(direction.y + 0.38, 0.18);
	float clouds = cloud_field(cloud_uv * 1.7 + vec2(0.0, TIME * 0.002));
	float cloud_mask = smoothstep(0.37, 0.68, clouds);
	vec3 cloud_color = mix(vec3(0.34, 0.37, 0.40), vec3(0.63, 0.64, 0.62), height);
	sky_color = mix(sky_color, cloud_color, cloud_mask * 0.82);

	// The world convention places west along negative X.
	vec3 west_direction = normalize(vec3(-1.0, 0.10, 0.0));
	float sunset = pow(max(dot(direction, west_direction), 0.0), 7.0);
	sky_color += vec3(0.30, 0.16, 0.07) * sunset * 0.72;
	COLOR = sky_color;
}
"""
	sky_material.shader = sky_shader
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = ambient_energy
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = false
	environment.volumetric_fog_enabled = false
	world_environment.environment = environment

	var sun := get_node_or_null("WestSun") as DirectionalLight3D
	if sun != null:
		sun.light_energy = sun_energy
		sun.light_color = Color(1.0, 0.78, 0.58)
		sun.rotation_degrees = Vector3(-24.0, -90.0, 0.0)
		sun.shadow_enabled = true


func _add_western_wind_dust() -> void:
	# A few slow, low-contrast particles add movement without introducing fog.
	var particles := CPUParticles3D.new()
	particles.name = "WesternWindDust"
	particles.amount = 12
	particles.lifetime = 7.0
	particles.preprocess = 1.5
	particles.emitting = true
	particles.position = Vector3(0.0, 0.65, -38.0)
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.emission_box_extents = Vector3(18.0, 0.45, 42.0)
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(-1.0, 0.04, 0.0)
	process.spread = 8.0
	process.gravity = Vector3(0.0, -0.015, 0.0)
	process.initial_velocity_min = 0.06
	process.initial_velocity_max = 0.13
	process.scale_min = 0.018
	process.scale_max = 0.04
	particles.process_material = process
	var dust_mesh := SphereMesh.new()
	dust_mesh.radius = 0.035
	dust_mesh.height = 0.07
	var dust_material := StandardMaterial3D.new()
	dust_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dust_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dust_material.albedo_color = Color(0.82, 0.68, 0.5, 0.16)
	dust_mesh.material = dust_material
	particles.draw_pass_1 = dust_mesh
	add_child(particles)
