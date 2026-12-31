extends MeshInstance3D
## Duplicates the shared water material and tunes it to the active chapter.
func _ready() -> void:
	var source := material_override as ShaderMaterial
	if source == null:
		return
	var profile := source.duplicate() as ShaderMaterial
	material_override = profile
	var chapter_root := _find_chapter_root()
	if chapter_root == null:
		push_warning("Water profile: chapter root was not found; using shared defaults.")
		return
	var scene_name := chapter_root.name.to_lower()
	if scene_name.contains("awakening"):
		_set_profile(profile, Color(0.014, 0.065, 0.11), Color(0.08, 0.24, 0.34), 0.045, 0.16, 0.52, 0.34, 0.82, 0.80)
	elif scene_name.contains("silent") or scene_name.contains("hospital"):
		_set_profile(profile, Color(0.025, 0.09, 0.12), Color(0.16, 0.31, 0.32), 0.026, 0.23, 0.38, 0.24, 0.38, 0.58)
	elif scene_name.contains("forgotten") or scene_name.contains("city"):
		_set_profile(profile, Color(0.035, 0.075, 0.095), Color(0.32, 0.22, 0.15), 0.055, 0.13, 0.62, 0.3, 1.0, 0.95)
	elif scene_name.contains("lastsignal") or scene_name.contains("project"):
		_set_profile(profile, Color(0.012, 0.055, 0.10), Color(0.08, 0.25, 0.42), 0.018, 0.19, 0.5, 0.28, 0.48, 0.62)
	elif scene_name.contains("truth"):
		_set_profile(profile, Color(0.012, 0.025, 0.09), Color(0.16, 0.22, 0.48), 0.024, 0.11, 0.72, 0.36, 0.32, 0.50)
	else:
		push_warning("Water profile: no chapter-specific preset for " + chapter_root.name)

func _find_chapter_root() -> Node:
	# Chapter scenes are instantiated below the main scene, so walking all the
	# way to SceneTree.root would incorrectly resolve "Main" instead.
	var ancestor := get_parent()
	while ancestor != null:
		if ancestor.name.to_lower().begins_with("chapter"):
			return ancestor
		ancestor = ancestor.get_parent()
	return null

func _set_profile(material: ShaderMaterial, deep: Color, edge: Color, wave: float, roughness: float, reflection: float, metallic: float, speed: float, scale: float) -> void:
	material.set_shader_parameter("deep_water_color", deep)
	material.set_shader_parameter("edge_water_color", edge)
	material.set_shader_parameter("wave_height", wave)
	material.set_shader_parameter("surface_roughness", roughness)
	material.set_shader_parameter("reflection_strength", reflection)
	material.set_shader_parameter("metallic_amount", metallic)
	material.set_shader_parameter("wave_speed", speed)
	material.set_shader_parameter("wave_scale", scale)
