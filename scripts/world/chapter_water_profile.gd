extends MeshInstance3D
## Duplicates the shared water material and tunes it to the active chapter.
func _ready() -> void:
	var source := material_override as ShaderMaterial
	if source == null:
		return
	var profile := source.duplicate() as ShaderMaterial
	material_override = profile
	var scene_root: Node = self
	while scene_root.get_parent() != null and scene_root.get_parent() != get_tree().root:
		scene_root = scene_root.get_parent()
	var scene_name := scene_root.name.to_lower()
	if scene_name.contains("awakening"):
		_set_profile(profile, Color(0.014, 0.065, 0.11), Color(0.08, 0.24, 0.34), 0.045, 0.16, 0.52, 0.34)
	elif scene_name.contains("silent") or scene_name.contains("hospital"):
		_set_profile(profile, Color(0.025, 0.09, 0.12), Color(0.16, 0.31, 0.32), 0.026, 0.23, 0.38, 0.24)
	elif scene_name.contains("forgotten") or scene_name.contains("city"):
		_set_profile(profile, Color(0.035, 0.075, 0.095), Color(0.32, 0.22, 0.15), 0.055, 0.13, 0.62, 0.3)
	elif scene_name.contains("lastsignal") or scene_name.contains("project"):
		_set_profile(profile, Color(0.012, 0.055, 0.10), Color(0.08, 0.25, 0.42), 0.018, 0.19, 0.5, 0.28)
	elif scene_name.contains("truth"):
		_set_profile(profile, Color(0.012, 0.025, 0.09), Color(0.16, 0.22, 0.48), 0.024, 0.11, 0.72, 0.36)

func _set_profile(material: ShaderMaterial, deep: Color, edge: Color, wave: float, roughness: float, reflection: float, metallic: float) -> void:
	material.set_shader_parameter("deep_water_color", deep)
	material.set_shader_parameter("edge_water_color", edge)
	material.set_shader_parameter("wave_height", wave)
	material.set_shader_parameter("surface_roughness", roughness)
	material.set_shader_parameter("reflection_strength", reflection)
	material.set_shader_parameter("metallic_amount", metallic)
