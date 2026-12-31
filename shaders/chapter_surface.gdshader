shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 base_color : source_color = vec4(0.18, 0.20, 0.23, 1.0);
uniform vec4 detail_color : source_color = vec4(0.10, 0.12, 0.15, 1.0);
uniform float pattern_scale = 0.32;
uniform float noise_strength = 0.16;
uniform float surface_roughness = 0.88;
uniform float surface_metallic = 0.0;
uniform int surface_kind = 0; // 0 concrete, 1 tile, 2 asphalt, 3 metal
uniform sampler2D surface_color_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D surface_normal_map : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D surface_roughness_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool use_texture_maps = false;
uniform float texture_tiling = 3.0;

varying vec3 world_position;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float value_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash31(i);
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);
	return mix(mix(nx00, nx10, f.y), mix(nx01, nx11, f.y), f.z);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float grain = value_noise(world_position * pattern_scale);
	float surface_mask = 0.0;

	if (surface_kind == 1) {
		vec2 tile_uv = world_position.xz * 0.52;
		vec2 tile_edge = abs(fract(tile_uv) - vec2(0.5));
		float grout = smoothstep(0.465, 0.49, max(tile_edge.x, tile_edge.y));
		surface_mask = grout * 0.26;
	} else if (surface_kind == 2) {
		float aggregate = value_noise(world_position * 2.6);
		float crack_line = smoothstep(0.965, 0.995, value_noise(world_position.xzy * vec3(0.22, 3.4, 0.22)));
		surface_mask = aggregate * 0.18 + crack_line * 0.22;
	} else if (surface_kind == 3) {
		float panel = smoothstep(0.485, 0.495, abs(fract(world_position.y * 0.24) - 0.5));
		surface_mask = panel * 0.12;
	}

	float variation = (grain - 0.5) * noise_strength;
	vec3 color = mix(base_color.rgb, detail_color.rgb, clamp(0.18 + variation + surface_mask, 0.0, 0.72));
	float roughness_value = clamp(surface_roughness + (grain - 0.5) * 0.12, 0.18, 1.0);
	if (use_texture_maps) {
		vec2 material_uv = UV * texture_tiling;
		vec3 scanned_color = texture(surface_color_map, material_uv).rgb;
		color *= mix(vec3(1.0), scanned_color * 1.35, 0.82);
		roughness_value = mix(texture(surface_roughness_map, material_uv).r, surface_roughness, 0.42);
		NORMAL_MAP = texture(surface_normal_map, material_uv).rgb;
		NORMAL_MAP_DEPTH = 0.62;
	}
	ALBEDO = color;
	ROUGHNESS = clamp(roughness_value, 0.18, 1.0);
	METALLIC = surface_metallic;
	SPECULAR = 0.42;
}