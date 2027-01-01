shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 deep_water_color : source_color = vec4(0.018, 0.075, 0.115, 1.0);
uniform vec4 edge_water_color : source_color = vec4(0.10, 0.24, 0.30, 1.0);
uniform float wave_height = 0.035;
uniform float wave_speed = 0.65;
uniform float wave_scale = 0.7;
uniform float metallic_amount = 0.32;
uniform float surface_roughness = 0.18;
uniform float reflection_strength = 0.42;
uniform float highlight_sharpness = 72.0;
uniform float ripple_detail = 0.035;
uniform vec4 foam_color : source_color = vec4(0.38, 0.58, 0.64, 1.0);
uniform float foam_strength = 0.16;
uniform float micro_wave_strength = 0.012;

varying vec3 world_position;

void vertex() {
	float t = TIME * wave_speed;
	float wave_a = sin((VERTEX.x * wave_scale) + t);
	float wave_b = cos((VERTEX.z * wave_scale * 1.37) - t * 0.83);
	float wave_c = sin((VERTEX.x * wave_scale * 2.4 + VERTEX.z * wave_scale * 1.7) + t * 0.58) * 0.22;
	VERTEX.y += (wave_a + wave_b + wave_c) * wave_height * 0.42;
	float slope_x = (cos((VERTEX.x * wave_scale) + t) * wave_scale * 0.5
		+ cos((VERTEX.x * wave_scale * 2.4 + VERTEX.z * wave_scale * 1.7) + t * 0.58) * wave_scale * 2.4 * 0.22) * wave_height * 0.42;
	float slope_z = (-sin((VERTEX.z * wave_scale * 1.37) - t * 0.83) * wave_scale * 1.37 * 0.5
		+ cos((VERTEX.x * wave_scale * 2.4 + VERTEX.z * wave_scale * 1.7) + t * 0.58) * wave_scale * 1.7 * 0.22) * wave_height * 0.42;
	NORMAL = normalize(vec3(-slope_x, 1.0, -slope_z));
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float ripple_a = sin(world_position.x * 1.8 + TIME * wave_speed);
	float ripple_b = cos(world_position.z * 1.45 - TIME * wave_speed * 0.8);
	float fine_ripple = sin((world_position.x + world_position.z) * 3.1 + TIME * wave_speed * 1.4) * 0.35;
	// Small animated normal variation gives the existing specular response moving detail
	// without a costly reflection capture or extra texture fetches on mobile.
	float normal_wave_x = cos(world_position.x * 2.2 + TIME * wave_speed) * (0.018 + micro_wave_strength);
	float normal_wave_z = sin(world_position.z * 1.9 - TIME * wave_speed * 0.82) * (0.016 + micro_wave_strength * 0.8);
	NORMAL = normalize(NORMAL + vec3(normal_wave_x, 0.0, normal_wave_z));
	float fresnel_edge = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.2);
	float ripple = (ripple_a + ripple_b + fine_ripple) * ripple_detail;
	float crest_mask = smoothstep(0.035, 0.075, ripple + fresnel_edge * 0.025);
	float foam_amount = crest_mask * foam_strength;
	ALBEDO = mix(deep_water_color.rgb, edge_water_color.rgb, clamp(fresnel_edge + ripple + 0.08, 0.0, 0.7));
	ALBEDO = mix(ALBEDO, foam_color.rgb, foam_amount);
	METALLIC = metallic_amount * (1.0 - foam_amount * 0.55);
	ROUGHNESS = mix(surface_roughness, 0.48, foam_amount);
	SPECULAR = 0.95;
	EMISSION = edge_water_color.rgb * fresnel_edge * reflection_strength * 0.22
		+ foam_color.rgb * foam_amount * 0.08;
}

void light() {
	float n_dot_l = max(dot(NORMAL, LIGHT), 0.0);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * n_dot_l * ATTENUATION;
	vec3 half_vector = normalize(LIGHT + VIEW);
	float specular_term = pow(max(dot(NORMAL, half_vector), 0.0), highlight_sharpness);
	SPECULAR_LIGHT += LIGHT_COLOR * specular_term * reflection_strength * ATTENUATION;
}
