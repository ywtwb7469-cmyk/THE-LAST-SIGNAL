extends Node3D
## Runtime-built, low-poly chapter architecture. All geometry is local and offline.
@export_enum("Metro", "Hospital", "City", "Research", "MemoryCore") var chapter_style: int = 0

var _solid_material: Material
var _trim_material: Material
var _floor_material: Material
var _warning_material: StandardMaterial3D
var _accent_material: StandardMaterial3D
var _wet_material: StandardMaterial3D

func _ready() -> void:
	_setup_materials()
	if chapter_style == 2:
		_build_city_blocks()
	else:
		_build_interior()
		_build_side_rooms()
	_build_style_details()
	_build_surface_details()
	_build_architecture_accents()
	_build_chapter_storytelling_details()
	_build_final_chapter_environment_pass()
	_build_micro_detail_pass()
	_build_chapter_props()
	_build_ground_wear()
	_build_structural_damage()
	_build_atmospheric_detail()
	_build_landmarks()
	_build_environmental_accents()
	_build_lighting()
	_animate_chapter_lighting()

func _setup_materials() -> void:
	var wall := _wall_color()
	var floor := _floor_color()
	var trim := Color(0.055, 0.075, 0.105)
	_solid_material = _make_surface_material(wall, wall.darkened(0.32), 0.94, 0.04, 0)
	var floor_kind := 0
	if chapter_style == 1:
		floor_kind = 1
	elif chapter_style == 2:
		floor_kind = 2
	elif chapter_style == 3:
		floor_kind = 3
	var floor_roughness := 0.86
	if chapter_style == 0:
		floor_roughness = 0.34
	elif chapter_style == 1:
		floor_roughness = 0.52
	elif chapter_style == 2:
		floor_roughness = 0.68
	elif chapter_style == 3:
		floor_roughness = 0.62
	else:
		floor_roughness = 0.55
	_floor_material = _make_surface_material(floor, floor.darkened(0.28), floor_roughness, 0.08, floor_kind)
	_trim_material = _make_surface_material(trim, trim.lightened(0.28), 0.48, 0.55, 3)

	_warning_material = StandardMaterial3D.new()
	_warning_material.albedo_color = Color(0.42, 0.055, 0.035)
	_warning_material.emission_enabled = true
	_warning_material.emission = Color(0.5, 0.025, 0.012)
	_warning_material.emission_energy_multiplier = 1.3
	_accent_material = StandardMaterial3D.new()
	_accent_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_accent_material.emission_enabled = true
	_accent_material.albedo_color = _accent_color()
	_accent_material.emission = _accent_color()
	_accent_material.emission_energy_multiplier = 0.8
	_wet_material = StandardMaterial3D.new()
	_wet_material.albedo_color = Color(0.035, 0.065, 0.075)
	_wet_material.metallic = 0.24
	_wet_material.roughness = 0.2
	_wet_material.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX

func _make_surface_material(base: Color, detail: Color, roughness: float, metallic: float, kind: int) -> ShaderMaterial:
	var shader_material := ShaderMaterial.new()
	shader_material.shader = load("res://shaders/chapter_surface.gdshader") as Shader
	shader_material.set_shader_parameter("base_color", base)
	shader_material.set_shader_parameter("detail_color", detail)
	shader_material.set_shader_parameter("pattern_scale", 0.32 if kind != 2 else 0.72)
	shader_material.set_shader_parameter("noise_strength", 0.18 if kind == 0 else 0.12)
	shader_material.set_shader_parameter("surface_roughness", roughness)
	shader_material.set_shader_parameter("surface_metallic", metallic)
	shader_material.set_shader_parameter("surface_kind", kind)
	var texture_folder := "concrete"
	if kind == 2:
		texture_folder = "asphalt"
	elif kind == 3:
		texture_folder = "painted_metal"
	var texture_prefix := "concrete"
	if kind == 2:
		texture_prefix = "asphalt"
	elif kind == 3:
		texture_prefix = "metal"
	var color_map := load("res://assets/textures/%s/%s_color_1k.jpg" % [texture_folder, texture_prefix]) as Texture2D
	var normal_map := load("res://assets/textures/%s/%s_normal_1k.jpg" % [texture_folder, texture_prefix]) as Texture2D
	var roughness_map := load("res://assets/textures/%s/%s_roughness_1k.jpg" % [texture_folder, texture_prefix]) as Texture2D
	if color_map != null and normal_map != null and roughness_map != null:
		shader_material.set_shader_parameter("surface_color_map", color_map)
		shader_material.set_shader_parameter("surface_normal_map", normal_map)
		shader_material.set_shader_parameter("surface_roughness_map", roughness_map)
		shader_material.set_shader_parameter("use_texture_maps", true)
		shader_material.set_shader_parameter("texture_tiling", 3.2 if kind == 2 else 2.4)
	return shader_material

func _wall_color() -> Color:
	match chapter_style:
		0: return Color(0.105, 0.125, 0.15)
		1: return Color(0.28, 0.30, 0.29)
		3: return Color(0.10, 0.13, 0.17)
		_: return Color(0.075, 0.09, 0.125)

func _floor_color() -> Color:
	match chapter_style:
		0: return Color(0.17, 0.18, 0.19)
		1: return Color(0.32, 0.33, 0.31)
		2: return Color(0.20, 0.21, 0.22)
		3: return Color(0.16, 0.18, 0.20)
		_: return Color(0.085, 0.105, 0.14)

func _build_interior() -> void:
	var width := 18.0
	var length := 76.0
	_build_corridor_wall_segments(-1.0, width, length)
	_build_corridor_wall_segments(1.0, width, length)
	for i in range(9):
		var z := -float(i) * 8.0 - 2.0
		_add_box("FloorPanel_%02d" % i, Vector3(0, 0.035, z), Vector3(16.8, 0.07, 7.7), _floor_material, false)
		if i % 2 == 0:
			_add_box("CeilingBeam_%02d" % i, Vector3(0, 6.7, z), Vector3(18.0, 0.35, 0.5), _trim_material, false)
		_add_box("CeilingPanel_%02d" % i, Vector3(0, 7.02, z - 3.8), Vector3(17.2, 0.18, 7.2), _solid_material, false)
		_add_box("FloorJoint_%02d" % i, Vector3(0, 0.078, z - 3.8), Vector3(16.7, 0.012, 0.035), _trim_material, false)
		if i > 0 and i % 2 == 1:
			_add_box("SupportLeft_%02d" % i, Vector3(-7.5, 3.2, z), Vector3(0.65, 6.4, 0.65), _trim_material, true)
			_add_box("SupportRight_%02d" % i, Vector3(7.5, 3.2, z), Vector3(0.65, 6.4, 0.65), _trim_material, true)
		if chapter_style == 0 and i % 3 == 1:
			_add_box("MetroCableTray_%02d" % i, Vector3(0, 6.1, z), Vector3(5.0, 0.22, 0.32), _trim_material, false)
		if chapter_style == 1 and i % 3 == 0:
			_add_box("HospitalPartition_%02d" % i, Vector3(4.0, 1.6, z - 2.0), Vector3(3.0, 3.2, 0.18), _solid_material, true)
		if chapter_style >= 3 and i % 2 == 0:
			_add_box("ResearchBulkhead_%02d" % i, Vector3(0, 5.9, z), Vector3(8.0, 0.25, 0.35), _trim_material, false)
		if i % 3 == 0:
			_add_box("EmergencyPanel_%02d" % i, Vector3(-8.0, 2.2, z), Vector3(0.12, 0.55, 1.1), _warning_material, false)
	_add_box("FarBulkhead", Vector3(0, 3.5, -length + 2.0), Vector3(18.0, 7.0, 0.8), _solid_material, true)

func _build_city_blocks() -> void:
	var blocks := [
		Vector3(-15, 5, -18), Vector3(15, 4, -26),
		Vector3(-17, 3.5, -43), Vector3(17, 5.5, -54),
		Vector3(-12, 4.5, -72), Vector3(13, 3.5, -83)
	]
	for i in range(blocks.size()):
		var p: Vector3 = blocks[i]
		var sx := 8.0 + float(i % 3) * 2.0
		var sy := p.y * 2.0
		_add_box("RuinedCityBlock_%02d" % i, p, Vector3(sx, sy, 9.0), _solid_material, true)
		_add_box("BrokenFacade_%02d" % i, p + Vector3(0, sy * 0.5 + 0.15, 0), Vector3(sx + 0.4, 0.3, 9.4), _trim_material, false)
	for i in range(12):
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := -5.0 - float(i) * 6.5
		_add_box("RoadDebris_%02d" % i, Vector3(side * (5.0 + float(i % 3)), 0.28, z), Vector3(1.0 + float(i % 2), 0.55, 1.4), _trim_material, true)
	_add_box("SignalTowerBase", Vector3(0, 5, -77), Vector3(5, 10, 5), _trim_material, true)
	_add_box("SignalTowerMast", Vector3(0, 13.5, -77), Vector3(0.42, 7.0, 0.42), _trim_material, false)
	for level in range(3):
		var y := 8.0 + float(level) * 3.0
		_add_box("TowerCrossbar_%02d" % level, Vector3(0, y, -77), Vector3(5.8, 0.18, 0.18), _trim_material, false)
		_add_box("TowerBraceL_%02d" % level, Vector3(-1.35, y + 1.0, -77), Vector3(0.14, 2.1, 0.14), _warning_material, false)
		_add_box("TowerBraceR_%02d" % level, Vector3(1.35, y + 1.0, -77), Vector3(0.14, 2.1, 0.14), _warning_material, false)
	var broken_glass := StandardMaterial3D.new()
	broken_glass.albedo_color = Color(0.035, 0.065, 0.09)
	broken_glass.metallic = 0.28
	broken_glass.roughness = 0.24
	for i in range(blocks.size()):
		var p: Vector3 = blocks[i]
		var sx := 8.0 + float(i % 3) * 2.0
		var sy := p.y * 2.0
		var face_x := p.x + (1.0 if p.x < 0.0 else -1.0) * (sx * 0.5 + 0.06)
		_add_box("CityFacadeEdgeA_%02d" % i, Vector3(face_x, sy * 0.5, p.z - 4.35), Vector3(0.18, sy, 0.24), _trim_material, false)
		_add_box("CityFacadeEdgeB_%02d" % i, Vector3(face_x, sy * 0.5, p.z + 4.35), Vector3(0.18, sy, 0.24), _trim_material, false)
		if sy > 5.0:
			_add_box("CityFacadeFloorBand_%02d" % i, Vector3(face_x, 3.45, p.z), Vector3(0.2, 0.16, 8.9), _trim_material, false)
		for floor_index in range(2):
			var window_y := 1.9 + float(floor_index) * 2.25
			if window_y + 0.55 > sy:
				continue
			for bay in range(2):
				var window_z := p.z + (-2.0 if bay == 0 else 2.0)
				var suffix := "%02d_%d_%d" % [i, floor_index, bay]
				_add_box("BrokenWindowGlass_" + suffix, Vector3(face_x, window_y, window_z), Vector3(0.075, 0.82, 1.22), broken_glass, false)
				for edge in range(2):
					var edge_z := window_z + (-0.68 if edge == 0 else 0.68)
					_add_box("BrokenWindowFrame_" + suffix + "_" + str(edge), Vector3(face_x, window_y, edge_z), Vector3(0.12, 0.96, 0.09), _trim_material, false)
				_add_box("BrokenWindowSill_" + suffix, Vector3(face_x, window_y - 0.48, window_z), Vector3(0.14, 0.09, 1.45), _trim_material, false)
				_add_box("BrokenWindowLintel_" + suffix, Vector3(face_x, window_y + 0.48, window_z), Vector3(0.14, 0.09, 1.45), _trim_material, false)
				if (bay + floor_index + i) % 2 == 0:
					_add_box("BrokenWindowMullion_" + suffix, Vector3(face_x, window_y, window_z), Vector3(0.14, 0.82, 0.075), _trim_material, false)
				else:
					_add_rotated_box("BrokenWindowShard_" + suffix, Vector3(face_x - 0.025, window_y + 0.08, window_z + 0.18), Vector3(0.11, 0.52, 0.07), Vector3(0.0, 0.0, 24.0 if bay == 0 else -21.0), broken_glass)
				if floor_index == 1 and i % 2 == 0:
					_add_box("FacadeCrackBand_" + suffix, Vector3(face_x - 0.012, window_y + 0.78, window_z - 1.15), Vector3(0.08, 0.035, 0.42), _trim_material, false)
	for i in range(10):
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := -8.0 - float(i) * 7.4
		var x := side * (4.2 + float(i % 3) * 1.1)
		_add_rotated_box("TiltedConcreteRubble_%02d" % i, Vector3(x, 0.22, z), Vector3(2.2, 0.34, 0.72), Vector3(0.0, float(i % 3) * 11.0, -9.0 + float(i % 4) * 5.0), _trim_material)
		if i % 3 == 0:
			_add_rotated_box("BrokenFacadeBeam_%02d" % i, Vector3(side * 7.0, 0.42, z - 1.2), Vector3(3.2, 0.22, 0.28), Vector3(0.0, 0.0, side * 18.0), _solid_material)
	_add_box("FallenStreetSignPole", Vector3(-7.2, 0.32, -45.0), Vector3(0.16, 0.16, 4.2), _trim_material, false)
	_add_rotated_box("FallenStreetSignPanel", Vector3(-8.1, 0.82, -45.8), Vector3(1.25, 0.12, 0.72), Vector3(16.0, 0.0, -28.0), _warning_material)
	# Exterior fire escapes add a readable human-scale layer to selected ruined blocks.
	for escape_index in range(3):
		var escape_side := -1.0 if escape_index % 2 == 0 else 1.0
		var escape_z := -24.0 - float(escape_index) * 25.0
		var escape_x := escape_side * (10.2 + float(escape_index % 2) * 1.8)
		_add_box("CityFireEscapeLanding_%02d" % escape_index, Vector3(escape_x, 3.25, escape_z), Vector3(1.55, 0.12, 2.2), _trim_material, false)
		_add_box("CityFireEscapeOuterRail_%02d" % escape_index, Vector3(escape_x + escape_side * 0.68, 3.78, escape_z), Vector3(0.08, 0.95, 2.2), _trim_material, false)
		_add_box("CityFireEscapeFrontRail_%02d" % escape_index, Vector3(escape_x, 3.78, escape_z - 1.02), Vector3(1.45, 0.95, 0.08), _trim_material, false)
		_add_rotated_box("CityFireEscapeLadderLeft_%02d" % escape_index, Vector3(escape_x - 0.42, 1.72, escape_z + 0.92), Vector3(0.07, 3.1, 0.07), Vector3(-12.0, 0.0, 0.0), _trim_material)
		_add_rotated_box("CityFireEscapeLadderRight_%02d" % escape_index, Vector3(escape_x + 0.42, 1.72, escape_z + 0.92), Vector3(0.07, 3.1, 0.07), Vector3(-12.0, 0.0, 0.0), _trim_material)
		for rung in range(7):
			_add_box("CityFireEscapeLadderRung_%02d_%02d" % [escape_index, rung], Vector3(escape_x, 0.48 + float(rung) * 0.39, escape_z + 0.92), Vector3(0.9, 0.055, 0.07), _warning_material if rung == 0 else _trim_material, false)
	# Worn lane paint and shallow pooled patches establish a readable wet roadway.
	for i in range(10):
		var z := -5.0 - float(i) * 8.0
		if i % 2 == 0:
			_add_box("CityLaneDash_%02d" % i, Vector3(0.0, 0.075, z), Vector3(0.12, 0.025, 2.8), _warning_material, false)
		_add_box("CityLaneEdgeL_%02d" % i, Vector3(-4.75, 0.068, z), Vector3(0.07, 0.018, 6.6), _trim_material, false)
		_add_box("CityLaneEdgeR_%02d" % i, Vector3(4.75, 0.068, z), Vector3(0.07, 0.018, 6.6), _trim_material, false)
		if i % 3 == 1:
			_add_box("CityRoadPuddle_%02d" % i, Vector3(-2.2 if i % 2 == 0 else 2.0, 0.055, z - 1.8), Vector3(1.2, 0.012, 0.48), _wet_material, false)


func _build_corridor_wall_segments(side: float, width: float, length: float) -> void:
	var door_positions := [-18.0, -34.0, -64.0]
	var opening_positions: Array[float] = []
	for i in range(door_positions.size()):
		var room_side := -1.0 if (i + chapter_style) % 2 == 0 else 1.0
		if is_equal_approx(side, room_side):
			opening_positions.append(door_positions[i])
	var cursor := 2.0
	var segment_index := 0
	for door_z in opening_positions:
		var opening_high := door_z + 2.2
		_add_corridor_wall_span(side, width, segment_index, cursor, opening_high)
		segment_index += 1
		cursor = door_z - 2.2
	_add_corridor_wall_span(side, width, segment_index, cursor, -length)
	for i in range(opening_positions.size()):
		var door_z: float = opening_positions[i]
		_add_box("SideRoomDoorPost_%s_%02d_A" % [str(side), i], Vector3(side * width * 0.5, 3.0, door_z - 2.2), Vector3(0.8, 6.0, 0.35), _trim_material, true)
		_add_box("SideRoomDoorPost_%s_%02d_B" % [str(side), i], Vector3(side * width * 0.5, 3.0, door_z + 2.2), Vector3(0.8, 6.0, 0.35), _trim_material, true)
		_add_box("SideRoomDoorHeader_%s_%02d" % [str(side), i], Vector3(side * width * 0.5, 6.25, door_z), Vector3(0.8, 0.5, 4.4), _trim_material, true)

func _add_corridor_wall_span(side: float, width: float, index: int, start_z: float, end_z: float) -> void:
	var segment_length := absf(start_z - end_z)
	if segment_length <= 0.1:
		return
	var center_z := (start_z + end_z) * 0.5
	_add_box("CorridorWall_%s_%02d" % [str(side), index], Vector3(side * width * 0.5, 3.5, center_z), Vector3(0.8, 7.0, segment_length), _solid_material, true)

func _build_side_rooms() -> void:
	# Three accessible side spaces branch off each indoor chapter corridor.
	var room_positions := [-18.0, -34.0, -64.0]
	for i in range(room_positions.size()):
		var door_z: float = room_positions[i]
		var side := -1.0 if (i + chapter_style) % 2 == 0 else 1.0
		var room_center := Vector3(side * 14.5, 0.0, door_z)
		_add_box("SideRoomFloor_%02d" % i, room_center + Vector3(0.0, 0.04, 0.0), Vector3(11.0, 0.08, 10.2), _floor_material, true)
		_add_box("SideRoomOuterWall_%02d" % i, room_center + Vector3(side * 5.5, 3.2, 0.0), Vector3(0.5, 6.4, 10.2), _solid_material, true)
		_add_box("SideRoomBackWallA_%02d" % i, room_center + Vector3(0.0, 3.2, -5.0), Vector3(11.0, 6.4, 0.5), _solid_material, true)
		_add_box("SideRoomBackWallB_%02d" % i, room_center + Vector3(0.0, 3.2, 5.0), Vector3(11.0, 6.4, 0.5), _solid_material, true)
		_add_box("SideRoomCeiling_%02d" % i, room_center + Vector3(0.0, 6.45, 0.0), Vector3(11.0, 0.2, 10.2), _solid_material, false)
		_add_box("SideRoomLight_%02d" % i, room_center + Vector3(0.0, 6.2, 0.0), Vector3(2.0, 0.06, 0.28), _accent_material, false)
		match chapter_style:
			0:
				_add_box("MetroSideBench_%02d" % i, room_center + Vector3(side * -1.2, 0.62, -1.2), Vector3(2.8, 0.16, 0.72), _trim_material, false)
				_add_box("MetroSideBenchLeg_%02d" % i, room_center + Vector3(side * -1.2, 0.3, -1.2), Vector3(2.45, 0.48, 0.12), _trim_material, false)
				_add_box("MetroSideMap_%02d" % i, room_center + Vector3(side * -4.8, 2.5, 0.0), Vector3(0.06, 1.2, 2.0), _accent_material, false)
			1:
				_add_box("HospitalSideBed_%02d" % i, room_center + Vector3(side * -1.0, 0.58, 0.0), Vector3(3.0, 0.28, 1.25), _trim_material, false)
				_add_box("HospitalSideMattress_%02d" % i, room_center + Vector3(side * -1.0, 0.78, 0.0), Vector3(2.85, 0.2, 1.12), _floor_material, false)
				_add_box("HospitalSidePillow_%02d" % i, room_center + Vector3(side * -1.0, 0.91, -0.40), Vector3(0.75, 0.10, 0.38), _accent_material, false)
				for rail_side in [-1.0, 1.0]:
					_add_box("HospitalSideBedRail_%02d_%s" % [i, str(rail_side)], room_center + Vector3(side * -1.0 + rail_side * 1.35, 1.02, 0.0), Vector3(0.09, 0.34, 0.82), _accent_material, false)
				_add_box("HospitalSideMonitor_%02d" % i, room_center + Vector3(side * -4.5, 1.65, -1.2), Vector3(0.12, 0.85, 0.65), _accent_material, false)
				_add_box("HospitalSideMonitorScreen_%02d" % i, room_center + Vector3(side * -4.38, 1.78, -1.2), Vector3(0.035, 0.42, 0.48), _trim_material, false)
				_add_box("HospitalSideMonitorTrace_%02d" % i, room_center + Vector3(side * -4.35, 1.82, -1.2), Vector3(0.02, 0.035, 0.32), _warning_material, false)
				_add_cylinder("HospitalSideOxygenBottle_%02d" % i, room_center + Vector3(side * -3.2, 0.72, 1.25), 0.16, 1.25, _trim_material)
				_add_box("HospitalSideOxygenGauge_%02d" % i, room_center + Vector3(side * -3.2, 1.38, 1.25), Vector3(0.24, 0.16, 0.18), _warning_material, false)
				_add_cylinder("HospitalSideIVPole_%02d" % i, room_center + Vector3(side * -0.2, 1.35, -1.0), 0.035, 2.4, _trim_material)
				_add_box("HospitalSideIVCrossbar_%02d" % i, room_center + Vector3(side * -0.2, 2.48, -1.0), Vector3(0.62, 0.045, 0.045), _trim_material, false)
				_add_box("HospitalSideIVBag_%02d" % i, room_center + Vector3(side * -0.2, 2.18, -1.0), Vector3(0.22, 0.36, 0.12), _accent_material, false)
			3:
				_add_box("ResearchSideConsole_%02d" % i, room_center + Vector3(side * -1.0, 1.0, 0.0), Vector3(3.0, 2.0, 1.2), _trim_material, true)
				for rack in range(2):
					_add_box("ResearchSideRack_%02d_%02d" % [i, rack], room_center + Vector3(side * 3.6, 1.65, -2.0 + float(rack) * 4.0), Vector3(1.1, 3.3, 1.25), _trim_material, true)
			4:
				_add_cylinder("MemorySidePillar_%02d" % i, room_center + Vector3(side * -1.2, 2.4, 0.0), 0.34, 4.8, _accent_material)
				_add_box("MemorySideConsole_%02d" % i, room_center + Vector3(side * 3.4, 1.0, 0.0), Vector3(1.2, 2.0, 2.4), _trim_material, true)

func _build_style_details() -> void:
	match chapter_style:
		0:
			_add_box("MetroRailLeft", Vector3(-2.2, 0.12, -38.0), Vector3(0.18, 0.24, 70.0), _trim_material, false)
			_add_box("MetroRailRight", Vector3(2.2, 0.12, -38.0), Vector3(0.18, 0.24, 70.0), _trim_material, false)
			for sleeper in range(28):
				var sleeper_z := -4.0 - float(sleeper) * 2.45
				_add_box("MetroTrackSleeper_%02d" % sleeper, Vector3(0.0, 0.075, sleeper_z), Vector3(5.1, 0.12, 0.34), _trim_material, false)
				if sleeper % 4 == 0:
					_add_box("MetroRailFastenerL_%02d" % sleeper, Vector3(-2.2, 0.205, sleeper_z), Vector3(0.28, 0.045, 0.24), _warning_material, false)
					_add_box("MetroRailFastenerR_%02d" % sleeper, Vector3(2.2, 0.205, sleeper_z), Vector3(0.28, 0.045, 0.24), _warning_material, false)
			for i in range(7):
				var z := -6.0 - float(i) * 9.0
				_add_box("MetroWallPipe_%02d" % i, Vector3(-8.35, 5.2, z), Vector3(0.22, 0.22, 7.0), _trim_material, false)
				_add_box("MetroPlatformStripe_%02d" % i, Vector3(-6.8, 0.11, z), Vector3(0.28, 0.08, 7.0), _warning_material, false)
			_add_box("MetroSignalCabinet", Vector3(6.7, 1.4, -18.0), Vector3(1.0, 2.8, 0.8), _trim_material, true)
		1:
			for i in range(4):
				var divider_z := -15.0 - float(i) * 15.0
				_add_box("HospitalPartitionLeft_%02d" % i, Vector3(-3.7, 1.8, divider_z), Vector3(5.0, 3.6, 0.42), _solid_material, true)
				_add_box("HospitalPartitionRight_%02d" % i, Vector3(3.7, 1.8, divider_z), Vector3(5.0, 3.6, 0.42), _solid_material, true)
				_add_box("HospitalDoorHeader_%02d" % i, Vector3(0.0, 3.3, divider_z), Vector3(2.4, 0.5, 0.42), _trim_material, true)
			for i in range(5):
				var z := -8.0 - float(i) * 12.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("HospitalBedFrame_%02d" % i, Vector3(side * 5.0, 0.55, z), Vector3(2.6, 0.35, 1.2), _trim_material, false)
				_add_box("HospitalMattress_%02d" % i, Vector3(side * 5.0, 0.82, z), Vector3(2.45, 0.22, 1.1), _floor_material, false)
				_add_box("HospitalBedPillow_%02d" % i, Vector3(side * 5.0, 0.96, z - 0.40), Vector3(0.82, 0.12, 0.42), _accent_material, false)
				_add_box("HospitalBedHeadboard_%02d" % i, Vector3(side * 5.0, 1.12, z - 0.68), Vector3(2.55, 0.72, 0.12), _trim_material, false)
				_add_box("HospitalBedFootboard_%02d" % i, Vector3(side * 5.0, 0.98, z + 0.68), Vector3(2.55, 0.44, 0.12), _trim_material, false)
				for rail_side in [-1.0, 1.0]:
					_add_box("HospitalBedSafetyRail_%02d_%s" % [i, str(rail_side)], Vector3(side * 5.0 + rail_side * 1.18, 1.12, z), Vector3(0.10, 0.42, 0.92), _accent_material, false)
				for leg_side in [-1.0, 1.0]:
					for leg_end in [-1.0, 1.0]:
						_add_box("HospitalBedLeg_%02d_%s_%s" % [i, str(leg_side), str(leg_end)], Vector3(side * 5.0 + leg_side * 1.08, 0.28, z + leg_end * 0.48), Vector3(0.12, 0.48, 0.12), _trim_material, false)
				_add_box("HospitalCabinet_%02d" % i, Vector3(-side * 6.7, 1.0, z - 2.0), Vector3(1.0, 2.0, 0.8), _trim_material, true)
			_add_box("HospitalNurseDesk", Vector3(0.0, 0.7, -18.0), Vector3(3.8, 1.4, 1.1), _trim_material, true)
		3:
			for i in range(4):
				var divider_z := -13.0 - float(i) * 15.0
				_add_box("ResearchPartitionLeft_%02d" % i, Vector3(-3.7, 1.8, divider_z), Vector3(5.0, 3.6, 0.42), _solid_material, true)
				_add_box("ResearchPartitionRight_%02d" % i, Vector3(3.7, 1.8, divider_z), Vector3(5.0, 3.6, 0.42), _solid_material, true)
				_add_box("ResearchDoorHeader_%02d" % i, Vector3(0.0, 3.3, divider_z), Vector3(2.4, 0.5, 0.42), _trim_material, true)
			for i in range(6):
				var z := -7.0 - float(i) * 10.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("ResearchServerRack_%02d" % i, Vector3(side * 5.6, 1.6, z), Vector3(1.3, 3.2, 1.1), _trim_material, true)
				_add_box("ResearchRackFrontPanel_%02d" % i, Vector3(side * 5.6, 1.6, z - 0.565), Vector3(1.12, 2.9, 0.045), _solid_material, false)
				for rail_side in [-1.0, 1.0]:
					_add_box("ResearchRackVerticalRail_%02d_%s" % [i, str(rail_side)], Vector3(side * 5.6 + rail_side * 0.48, 1.6, z - 0.61), Vector3(0.07, 3.0, 0.055), _trim_material, false)
				for unit in range(8):
					var unit_y := 0.42 + float(unit) * 0.34
					_add_box("ResearchRackUnit_%02d_%02d" % [i, unit], Vector3(side * 5.6, unit_y, z - 0.615), Vector3(0.72, 0.22, 0.035), _trim_material, false)
					_add_box("ResearchRackUnitStatus_%02d_%02d" % [i, unit], Vector3(side * 5.6 + 0.34, unit_y, z - 0.64), Vector3(0.045, 0.07, 0.025), _accent_material, false)
				_add_box("ResearchStatusLight_%02d" % i, Vector3(side * 5.6, 3.25, z - 0.57), Vector3(0.65, 0.08, 0.04), _warning_material, false)
			_add_box("ResearchLabTable", Vector3(0.0, 0.75, -28.0), Vector3(4.5, 1.5, 2.0), _trim_material, true)
			_add_box("ResearchLabTableWorktop", Vector3(0.0, 1.53, -28.0), Vector3(4.62, 0.08, 2.12), _floor_material, false)
			for drawer_side in [-1.0, 1.0]:
				for drawer_index in range(3):
					var drawer_z := -28.72 + float(drawer_index) * 0.68
					_add_box("ResearchLabDrawer_%s_%02d" % [str(drawer_side), drawer_index], Vector3(drawer_side * 2.29, 1.08, drawer_z), Vector3(0.055, 0.28, 0.54), _solid_material, false)
					_add_box("ResearchLabDrawerPull_%s_%02d" % [str(drawer_side), drawer_index], Vector3(drawer_side * 2.33, 1.08, drawer_z), Vector3(0.035, 0.045, 0.22), _accent_material, false)
			# Paired instrument stations and a recessed sample tray make the island read as an active lab.
			for station_index in range(2):
				var station_x := -1.35 if station_index == 0 else 1.35
				_add_box("ResearchInstrumentBase_%02d" % station_index, Vector3(station_x, 1.68, -28.0), Vector3(0.92, 0.22, 0.72), _solid_material, false)
				_add_box("ResearchInstrumentDisplay_%02d" % station_index, Vector3(station_x, 1.94, -27.82), Vector3(0.72, 0.42, 0.09), _accent_material, false)
				_add_box("ResearchInstrumentStatus_%02d" % station_index, Vector3(station_x, 1.72, -27.60), Vector3(0.42, 0.045, 0.025), _warning_material, false)
			_add_box("ResearchSampleTray", Vector3(0.0, 1.60, -28.0), Vector3(0.72, 0.035, 0.92), _trim_material, false)
		4:
			for i in range(8):
				var angle := TAU * float(i) / 8.0
				var point := Vector3(cos(angle) * 6.0, 3.0, -38.0 + sin(angle) * 6.0)
				_add_cylinder("MemoryPillar_%02d" % i, point, 0.48, 6.0, _trim_material)
			_add_box("MemoryCorePlatform", Vector3(0.0, 0.25, -38.0), Vector3(10.0, 0.5, 10.0), _floor_material, false)
			_add_box("MemoryArchiveConsole", Vector3(0.0, 1.2, -30.0), Vector3(3.0, 2.4, 1.2), _trim_material, true)
			# Archive record cabinets create a clear storage-vault language along the approach.
			for cabinet_index in range(6):
				var cabinet_side := -1.0 if cabinet_index % 2 == 0 else 1.0
				var cabinet_z := -12.0 - float(cabinet_index) * 10.0
				var cabinet_x := cabinet_side * 7.55
				_add_box("ArchiveRecordCabinet_%02d" % cabinet_index, Vector3(cabinet_x, 1.45, cabinet_z), Vector3(0.72, 2.9, 2.25), _trim_material, true)
				_add_box("ArchiveRecordCabinetInset_%02d" % cabinet_index, Vector3(cabinet_x - cabinet_side * 0.38, 1.48, cabinet_z), Vector3(0.045, 2.55, 1.92), _solid_material, false)
				for shelf_index in range(5):
					var shelf_y := 0.48 + float(shelf_index) * 0.48
					_add_box("ArchiveRecordShelf_%02d_%02d" % [cabinet_index, shelf_index], Vector3(cabinet_x - cabinet_side * 0.43, shelf_y, cabinet_z), Vector3(0.08, 0.055, 1.82), _trim_material, false)
					_add_box("ArchiveRecordSlot_%02d_%02d" % [cabinet_index, shelf_index], Vector3(cabinet_x - cabinet_side * 0.47, shelf_y + 0.12, cabinet_z), Vector3(0.035, 0.18, 1.52), _accent_material, false)
				_add_box("ArchiveRecordCabinetHeader_%02d" % cabinet_index, Vector3(cabinet_x - cabinet_side * 0.43, 2.88, cabinet_z), Vector3(0.06, 0.12, 1.82), _warning_material, false)



func _build_surface_details() -> void:
	# Small repeated details create readable scale while keeping geometry inexpensive.
	if chapter_style == 2:
		for i in range(10):
			var z := -6.0 - float(i) * 8.0
			_add_box("RoadCenterMark_%02d" % i, Vector3(0.0, 0.018, z), Vector3(0.16, 0.025, 2.4), _warning_material, false)
			_add_box("RoadCurbLeft_%02d" % i, Vector3(-8.8, 0.22, z), Vector3(0.22, 0.42, 5.2), _trim_material, false)
			_add_box("RoadCurbRight_%02d" % i, Vector3(8.8, 0.22, z), Vector3(0.22, 0.42, 5.2), _trim_material, false)
			if i % 2 == 0:
				_add_box("CollapsedConcrete_%02d" % i, Vector3(-5.4, 0.18, z - 2.1), Vector3(1.8, 0.32, 0.85), _solid_material, false)
			else:
				_add_box("BentRoadBarrier_%02d" % i, Vector3(5.7, 0.48, z - 2.0), Vector3(2.2, 0.16, 0.24), _warning_material, false)
		return

	for i in range(8):
		var z := -5.0 - float(i) * 8.0
		_add_box("WallServicePanel_%02d" % i, Vector3(-8.48, 2.5, z), Vector3(0.055, 1.15, 1.45), _trim_material, false)
		if i % 2 == 0:
			_add_box("FloorDrain_%02d" % i, Vector3(6.6, 0.09, z - 2.0), Vector3(0.72, 0.035, 0.42), _trim_material, false)
		if chapter_style == 1 and i % 2 == 1:
			_add_box("HospitalWallHandrail_%02d" % i, Vector3(8.25, 1.05, z), Vector3(0.08, 0.08, 3.2), _trim_material, false)
		elif chapter_style == 3 and i % 2 == 0:
			_add_box("ResearchCableDuct_%02d" % i, Vector3(8.25, 5.65, z), Vector3(0.22, 0.22, 3.4), _trim_material, false)
		elif chapter_style == 4:
			_add_box("ArchiveDataStrip_%02d" % i, Vector3(8.28, 3.0, z), Vector3(0.035, 0.72, 1.7), _accent_material, false)

func _build_landmarks() -> void:
	match chapter_style:
		0:
			for i in range(4):
				var z := -12.0 - float(i) * 16.0
				_add_box("MetroSignalSign_%02d" % i, Vector3(0.0, 5.7, z), Vector3(2.2, 0.42, 0.12), _warning_material, false)
		1:
			var curtain_material := StandardMaterial3D.new()
			curtain_material.albedo_color = Color(0.34, 0.43, 0.44, 0.58)
			curtain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			curtain_material.roughness = 0.92
			for i in range(3):
				var z := -18.0 - float(i) * 22.0
				_add_box("HospitalCurtainRail_%02d" % i, Vector3(0.0, 3.15, z), Vector3(5.8, 0.12, 0.12), _trim_material, false)
				_add_box("HospitalCurtainPanelLeft_%02d" % i, Vector3(-1.72, 1.92, z), Vector3(2.15, 2.35, 0.035), curtain_material, false)
				_add_box("HospitalCurtainPanelRight_%02d" % i, Vector3(1.72, 1.92, z), Vector3(2.15, 2.35, 0.035), curtain_material, false)
				_add_box("HospitalMonitor_%02d" % i, Vector3(0.0, 1.75, z - 1.0), Vector3(0.72, 0.92, 0.18), _accent_material, false)
		2:
			for i in range(5):
				var z := -14.0 - float(i) * 14.0
				_add_box("CityStreetLampPole_%02d" % i, Vector3(10.2, 2.5, z), Vector3(0.12, 5.0, 0.12), _trim_material, false)
				_add_box("CityStreetLampHead_%02d" % i, Vector3(9.7, 5.0, z), Vector3(1.1, 0.12, 0.28), _accent_material, false)
		3:
			for i in range(4):
				var z := -17.0 - float(i) * 16.0
				_add_box("ResearchHazardStripe_%02d" % i, Vector3(0.0, 0.22, z), Vector3(2.8, 0.045, 0.22), _warning_material, false)
				_add_box("ResearchOverheadCable_%02d" % i, Vector3(0.0, 6.1, z), Vector3(6.5, 0.12, 0.16), _trim_material, false)
		4:
			for i in range(3):
				var ring := MeshInstance3D.new()
				ring.name = "MemoryArchiveRing_%02d" % i
				ring.position = Vector3(0.0, 1.0 + float(i) * 0.7, -38.0)
				var torus := TorusMesh.new()
				torus.inner_radius = 4.2 + float(i) * 0.45
				torus.outer_radius = 4.32 + float(i) * 0.45
				ring.mesh = torus
				ring.material_override = _accent_material
				add_child(ring)

func _accent_color() -> Color:
	match chapter_style:
		0: return Color(0.16, 0.48, 0.72)
		1: return Color(0.34, 0.62, 0.68)
		2: return Color(0.92, 0.48, 0.24)
		3: return Color(0.18, 0.48, 0.82)
		_: return Color(0.32, 0.42, 0.95)

func _build_environmental_accents() -> void:
	# Small emissive details provide readable landmarks without expensive textures.
	match chapter_style:
		0:
			for i in range(5):
				var z := -9.0 - float(i) * 13.0
				_add_box("MetroCeilingLight_%02d" % i, Vector3(0.0, 6.42, z), Vector3(2.4, 0.06, 0.34), _accent_material, false)
			_add_box("MetroPlatformWarning", Vector3(-6.65, 0.16, -35.0), Vector3(0.08, 0.035, 28.0), _warning_material, false)
		1:
			for i in range(5):
				var z := -8.0 - float(i) * 13.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("HospitalCeilingPanel_%02d" % i, Vector3(0.0, 6.48, z), Vector3(2.0, 0.07, 1.1), _accent_material, false)
				_add_box("HospitalRoomIndicator_%02d" % i, Vector3(side * 8.25, 2.8, z), Vector3(0.04, 0.22, 0.7), _accent_material, false)
		2:
			for i in range(6):
				var z := -12.0 - float(i) * 12.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("CityFacadeWindow_%02d" % i, Vector3(side * 10.1, 4.1, z), Vector3(0.05, 0.65, 1.6), _accent_material, false)
			_add_box("TelecomTowerBeacon", Vector3(0.0, 10.25, -77.0), Vector3(0.55, 0.22, 0.55), _warning_material, false)
		3:
			for i in range(5):
				var z := -9.0 - float(i) * 13.0
				_add_box("ResearchCeilingLight_%02d" % i, Vector3(0.0, 6.43, z), Vector3(3.0, 0.06, 0.42), _accent_material, false)
				_add_box("ResearchFloorGuide_%02d" % i, Vector3(0.0, 0.105, z - 2.0), Vector3(0.08, 0.025, 3.2), _accent_material, false)
		4:
			for i in range(8):
				var angle := TAU * float(i) / 8.0
				var point := Vector3(cos(angle) * 6.15, 5.95, -38.0 + sin(angle) * 6.15)
				var marker := _accent_material
				_add_box("ArchiveRingMarker_%02d" % i, point, Vector3(0.55, 0.08, 0.18), marker, false)
			_add_box("ArchiveConsoleGlow", Vector3(0.0, 2.43, -30.0), Vector3(2.1, 0.05, 0.08), _accent_material, false)

func _add_cylinder(node_name: String, position: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = material
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh_instance)

func _build_lighting() -> void:
	# The open city uses its directional sunset light; interior chapters use five local lights.
	var light_count := 0 if chapter_style == 2 else 5
	for i in range(light_count):
		var z := -7.0 - float(i) * 15.0
		var light := OmniLight3D.new()
		light.name = "ChapterLight_%02d" % i
		light.position = Vector3(0.0, 5.7, z)
		light.omni_range = 10.0
		light.light_energy = 0.48 if chapter_style == 1 else 0.34
		if chapter_style == 2:
			light.light_color = Color(1.0, 0.62, 0.38)
		elif chapter_style == 4:
			light.light_color = Color(0.42, 0.52, 1.0)
		else:
			light.light_color = Color(0.68, 0.8, 1.0)
		add_child(light)


func _animate_chapter_lighting() -> void:
	for i in range(5):
		var light := get_node_or_null("ChapterLight_%02d" % i) as OmniLight3D
		if light == null:
			continue
		var base_energy := light.light_energy
		var low_energy := base_energy * 0.84
		var high_energy := base_energy * 1.08
		var duration := 2.8
		if chapter_style == 0:
			low_energy = base_energy * 0.58
			high_energy = base_energy * 1.08
			duration = 0.72 + float(i % 3) * 0.16
		elif chapter_style == 1:
			low_energy = base_energy * 0.78
			high_energy = base_energy * 1.04
			duration = 1.9 + float(i % 2) * 0.35
		elif chapter_style == 3:
			low_energy = base_energy * 0.9
			high_energy = base_energy * 1.12
			duration = 2.4
		elif chapter_style == 4:
			low_energy = base_energy * 0.72
			high_energy = base_energy * 1.16
			duration = 3.2
		var tween := create_tween().set_loops()
		tween.tween_interval(float(i) * 0.13)
		tween.tween_property(light, "light_energy", low_energy, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(light, "light_energy", high_energy, duration * 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _add_rotated_box(node_name: String, position: Vector3, dimensions: Vector3, rotation_degrees: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	mesh_instance.rotation_degrees = rotation_degrees
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh_instance)

func _add_box(node_name: String, position: Vector3, dimensions: Vector3, material: Material, collision: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	# Keep shadows on tall structural pieces; broad floor slabs and small props do not need mobile shadow maps.
	var casts_shadow := collision and dimensions.y >= 0.35 and dimensions.length_squared() >= 36.0
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if collision:
		var body := StaticBody3D.new()
		body.name = node_name + "_Body"
		body.position = position
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		shape_node.shape = shape
		body.add_child(shape_node)
		add_child(body)
	else:
		add_child(mesh_instance)
	if collision:
		add_child(mesh_instance)


func _build_architecture_accents() -> void:
	# Chapter-specific silhouettes and equipment; deliberately low-poly for mobile.
	match chapter_style:
		0:
			for i in range(6):
				var z := -7.0 - float(i) * 11.0
				_add_cylinder("MetroCeilingConduit_%02d" % i, Vector3(6.9, 6.05, z), 0.075, 8.5, _trim_material)
				_add_box("MetroCableClamp_%02d" % i, Vector3(6.9, 6.05, z), Vector3(0.42, 0.12, 0.16), _warning_material, false)
			_add_box("MetroServiceDoor", Vector3(-8.05, 2.0, -55.0), Vector3(0.12, 4.0, 2.2), _trim_material, false)
		1:
			for i in range(4):
				var z := -12.0 - float(i) * 17.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("HospitalIVStandBase_%02d" % i, Vector3(side * 5.0, 0.12, z), Vector3(0.62, 0.12, 0.62), _trim_material, false)
				_add_cylinder("HospitalIVStandPole_%02d" % i, Vector3(side * 5.0, 1.35, z), 0.035, 2.5, _trim_material)
				_add_box("HospitalBedRail_%02d" % i, Vector3(side * 5.0, 1.08, z - 0.45), Vector3(2.15, 0.12, 0.08), _accent_material, false)
			_add_box("HospitalNurseStationSign", Vector3(0.0, 4.2, -17.5), Vector3(2.8, 0.32, 0.08), _accent_material, false)
		2:
			for i in range(7):
				var z := -10.0 - float(i) * 10.5
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("CityFacadeLintel_%02d" % i, Vector3(side * 15.0, 5.8, z), Vector3(0.18, 0.22, 3.2), _trim_material, false)
				_add_box("CityCableSpan_%02d" % i, Vector3(0.0, 7.0 + float(i % 2) * 0.45, z), Vector3(30.0, 0.045, 0.045), _trim_material, false)
			_add_box("CityBusStopCanopy", Vector3(-9.0, 2.8, -31.0), Vector3(3.8, 0.16, 1.8), _trim_material, false)
			for support in [-1.0, 1.0]:
				_add_box("CityBusStopPost_%s" % str(support), Vector3(-9.0 + support * 1.72, 1.45, -31.0), Vector3(0.10, 2.7, 0.10), _trim_material, false)
			_add_box("CityBusStopBenchSeat", Vector3(-9.0, 0.58, -30.0), Vector3(2.5, 0.12, 0.48), _trim_material, false)
			_add_box("CityBusStopBenchBack", Vector3(-9.0, 0.98, -29.78), Vector3(2.5, 0.68, 0.10), _trim_material, false)
			for bench_leg in [-1.0, 1.0]:
				_add_box("CityBusStopBenchLeg_%s" % str(bench_leg), Vector3(-9.0 + bench_leg * 0.92, 0.30, -30.0), Vector3(0.10, 0.52, 0.34), _warning_material, false)
			_add_box("CityBusStopTimetableFrame", Vector3(-10.65, 1.95, -31.5), Vector3(0.10, 1.1, 0.82), _trim_material, false)
			_add_box("CityBusStopTimetableScreen", Vector3(-10.58, 1.95, -31.5), Vector3(0.025, 0.84, 0.62), _accent_material, false)
		3:
			for i in range(5):
				var z := -11.0 - float(i) * 12.0
				_add_box("ResearchCeilingCableTray_%02d" % i, Vector3(0.0, 6.25, z), Vector3(7.5, 0.16, 0.38), _trim_material, false)
				_add_box("ResearchFloorDrain_%02d" % i, Vector3(0.0, 0.035, z - 3.0), Vector3(1.1, 0.025, 0.34), _trim_material, false)
			_add_box("ResearchContainmentWindow", Vector3(0.0, 2.4, -43.0), Vector3(5.2, 2.8, 0.12), _accent_material, false)
		4:
			for i in range(6):
				var angle := TAU * float(i) / 6.0
				var p := Vector3(cos(angle) * 9.0, 2.4, -42.0 + sin(angle) * 9.0)
				var monolith_yaw := -rad_to_deg(angle) - 90.0
				var monolith_outward := Vector3(cos(angle), 0.0, sin(angle))
				_add_rotated_box("ArchiveMemoryMonolith_%02d" % i, p, Vector3(0.42, 4.8, 1.15), Vector3(0.0, monolith_yaw, 0.0), _trim_material)
				_add_rotated_box("ArchiveMonolithSignal_%02d" % i, p + monolith_outward * 0.59, Vector3(0.16, 3.4, 0.035), Vector3(0.0, monolith_yaw, 0.0), _accent_material)
			_add_cylinder("ArchiveCoreColumn", Vector3(0.0, 4.0, -42.0), 0.42, 8.0, _accent_material)


func _build_chapter_props() -> void:
	match chapter_style:
		0:
			_add_environment_prop(0, "MetroSignalCabinet_A", Vector3(6.6, 0.0, -18.0), 0.0)
			_add_environment_prop(0, "MetroSignalCabinet_B", Vector3(-6.6, 0.0, -49.0), 180.0)
			_add_imported_prop("res://assets/models/industrial/steel_barrel.glb", "MetroServiceBarrel", Vector3(-14.2, 0.0, -18.0), 12.0, 0.9)
			_add_imported_prop("res://assets/models/props/wood_crate.glb", "MetroStorageCrate", Vector3(14.2, 0.0, -34.0), -8.0, 0.88)
			_add_imported_prop("res://assets/models/props/candle.glb", "MetroServiceCandle", Vector3(-14.4, 0.0, -64.0), 0.0, 0.72)
		1:
			_add_environment_prop(1, "HospitalMedicalCart_A", Vector3(-5.0, 0.0, -23.0), 0.0)
			_add_environment_prop(1, "HospitalMedicalCart_B", Vector3(5.0, 0.0, -54.0), 180.0)
			_add_environment_prop(1, "HospitalMedicalCart_C", Vector3(-5.0, 0.0, -70.0), 0.0)
			_add_imported_prop("res://assets/models/interior/armchair.glb", "HospitalWaitingArmchair", Vector3(13.0, 0.0, -18.8), 180.0, 0.82)
			_add_imported_prop("res://assets/models/interior/coffee_table.glb", "HospitalWaitingTable", Vector3(16.1, 0.0, -18.5), 0.0, 0.78)
			_add_imported_prop("res://assets/models/interior/table_lamp.glb", "HospitalDeskLamp", Vector3(16.1, 0.72, -18.5), 0.0, 0.72)
			_add_imported_prop("res://assets/models/props/wood_chair.glb", "HospitalArchiveChair", Vector3(-14.2, 0.0, -34.0), 180.0, 0.86)
			_add_imported_prop("res://assets/models/props/wood_crate.glb", "HospitalSupplyCrate", Vector3(14.0, 0.0, -64.0), 22.0, 0.84)
			_add_imported_prop("res://assets/models/props/archive_shelf.glb", "HospitalArchiveShelf", Vector3(-18.7, 0.0, -34.0), 90.0, 0.82)
			_add_imported_prop("res://assets/models/props/abandoned_plant.glb", "HospitalDeadPlant", Vector3(18.2, 0.0, -18.0), 0.0, 0.78)
		2:
			_add_environment_prop(2, "CityGenerator_A", Vector3(-7.0, 0.0, -37.0), 90.0)
			_add_environment_prop(2, "CityGenerator_B", Vector3(7.0, 0.0, -66.0), -90.0)
			_add_environment_prop(5, "CityWreckedVehicle_A", Vector3(-5.0, 0.0, -22.0), 8.0)
			_add_environment_prop(5, "CityWreckedVehicle_B", Vector3(5.5, 0.0, -57.0), -14.0)
			_add_imported_prop("res://assets/models/industrial/steel_barrel.glb", "CityRoadsideBarrel", Vector3(7.5, 0.0, -47.5), 28.0, 0.92)
			_add_imported_prop("res://assets/models/props/wood_pallet.glb", "CityRoadsidePallet", Vector3(-7.8, 0.0, -62.0), -12.0, 0.9)
			_add_imported_prop("res://assets/models/props/jerry_can.glb", "CityFuelCan", Vector3(6.6, 0.0, -49.0), 15.0, 0.82)
			_add_imported_prop("res://assets/models/props/wood_crate.glb", "CitySupplyCrate", Vector3(-7.0, 0.0, -74.0), 4.0, 0.9)
			_add_imported_prop("res://assets/models/props/traffic_barrier.glb", "CityRoadBarrier", Vector3(7.6, 0.0, -63.0), 90.0, 0.92)
			_add_imported_prop("res://assets/models/props/traffic_cone.glb", "CityRoadCone", Vector3(8.3, 0.0, -29.0), 0.0, 0.86)
			_add_imported_prop("res://assets/models/props/tire.glb", "CityDiscardedTire", Vector3(-7.5, 0.0, -53.0), 22.0, 0.88)
			_add_imported_prop("res://assets/models/props/industrial_box.glb", "CityIndustrialBox", Vector3(-7.0, 0.0, -80.0), -12.0, 0.9)
			_add_imported_prop("res://assets/models/props/steel_bollard.glb", "CityStreetBollard", Vector3(8.5, 0.0, -17.0), 0.0, 0.92)
			_add_imported_prop("res://assets/models/props/industrial_warning_sign.glb", "CityIndustrialWarningSign", Vector3(-8.1, 0.0, -62.0), 90.0, 0.9)
		3:
			_add_environment_prop(3, "ResearchServerRack_A", Vector3(-5.6, 0.0, -20.0), 0.0)
			_add_environment_prop(3, "ResearchServerRack_B", Vector3(5.6, 0.0, -35.0), 180.0)
			_add_environment_prop(3, "ResearchServerRack_C", Vector3(-5.6, 0.0, -54.0), 0.0)
			_add_imported_prop("res://assets/models/props/vhs_tape.glb", "ResearchArchiveTape", Vector3(4.2, 0.16, -30.0), 24.0, 0.72)
			_add_imported_prop("res://assets/models/props/wood_crate.glb", "ResearchStorageCrate", Vector3(-14.0, 0.0, -34.0), 10.0, 0.82)
			_add_imported_prop("res://assets/models/props/candle.glb", "ResearchEmergencyCandle", Vector3(14.2, 0.0, -64.0), 0.0, 0.68)
			_add_imported_prop("res://assets/models/props/archive_shelf.glb", "ResearchArchiveShelf", Vector3(18.5, 0.0, -18.0), -90.0, 0.86)
			_add_imported_prop("res://assets/models/props/ceramic_mug.glb", "ResearchDeskMug", Vector3(4.0, 1.52, -30.0), 18.0, 0.72)
		4:
			for i in range(4):
				var angle := TAU * float(i) / 4.0
				var p := Vector3(cos(angle) * 7.5, 0.0, -42.0 + sin(angle) * 7.5)
				_add_environment_prop(4, "MemoryPylon_%02d" % i, p, -rad_to_deg(angle))
			_add_imported_prop("res://assets/models/props/vhs_tape.glb", "MemoryArchiveEvidenceTape", Vector3(3.5, 0.16, -30.0), -12.0, 0.72)
			_add_imported_prop("res://assets/models/props/candle.glb", "MemoryArchiveCandle_A", Vector3(-14.2, 0.0, -18.0), 0.0, 0.68)
			_add_imported_prop("res://assets/models/props/candle.glb", "MemoryArchiveCandle_B", Vector3(-14.2, 0.0, -64.0), 0.0, 0.68)

func _add_imported_prop(resource_path: String, node_name: String, prop_position: Vector3, yaw_degrees: float, uniform_scale: float) -> void:
	var packed_scene := load(resource_path) as PackedScene
	if packed_scene == null:
		push_warning("Imported prop could not be loaded: " + resource_path)
		return
	var instance := packed_scene.instantiate() as Node3D
	if instance == null:
		push_warning("Imported prop root is not Node3D: " + resource_path)
		return
	instance.name = node_name
	instance.position = prop_position
	instance.rotation_degrees.y = yaw_degrees
	instance.scale = Vector3.ONE * uniform_scale
	_configure_mobile_prop(instance)
	add_child(instance)

func _configure_mobile_prop(node: Node) -> void:
	# Decorative imported clutter does not cast dynamic shadows on mobile.
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_configure_mobile_prop(child)

func _add_environment_prop(kind: int, prop_name: String, prop_position: Vector3, yaw_degrees: float) -> void:
	var prop := Node3D.new()
	prop.name = prop_name
	prop.set_script(load("res://scripts/world/procedural_environment_prop.gd"))
	prop.set("prop_type", kind)
	prop.position = prop_position
	prop.rotation_degrees.y = yaw_degrees
	add_child(prop)

func _build_ground_wear() -> void:
	# Surface markings and damage are non-colliding decals made from simple meshes.
	if chapter_style == 2:
		for i in range(9):
			var z := -9.0 - float(i) * 8.2
			var side := -1.0 if i % 2 == 0 else 1.0
			_add_box("AsphaltRepairPatch_%02d" % i, Vector3(side * (2.8 + float(i % 3)), 0.026, z), Vector3(1.8, 0.018, 0.72), _solid_material, false)
			var puddle_position := Vector3(-side * (4.2 + float(i % 2) * 0.45), 0.029, z - 1.4)
			var puddle_rotation := Vector3(0.0, float(i * 19), 0.0)
			var puddle_angle := deg_to_rad(float(i * 19))
			var puddle_depth_offset := Vector3(0.0, 0.0, 0.41).rotated(Vector3.UP, puddle_angle)
			var puddle_width_offset := Vector3(0.74, 0.0, 0.0).rotated(Vector3.UP, puddle_angle)
			_add_rotated_box("RoadPuddleSurface_%02d" % i, puddle_position, Vector3(1.35, 0.014, 0.72), puddle_rotation, _wet_material)
			_add_rotated_box("RoadPuddleRimFront_%02d" % i, puddle_position + puddle_depth_offset, Vector3(1.48, 0.012, 0.045), puddle_rotation, _trim_material)
			_add_rotated_box("RoadPuddleRimBack_%02d" % i, puddle_position - puddle_depth_offset + Vector3(0.0, 0.009, 0.0), Vector3(1.48, 0.012, 0.045), puddle_rotation, _trim_material)
			_add_rotated_box("RoadPuddleRimLeft_%02d" % i, puddle_position + puddle_width_offset, Vector3(0.045, 0.012, 0.82), puddle_rotation, _trim_material)
			_add_rotated_box("RoadPuddleRimRight_%02d" % i, puddle_position - puddle_width_offset + Vector3(0.0, 0.009, 0.0), Vector3(0.045, 0.012, 0.82), puddle_rotation, _trim_material)
			var highlight_offset := Vector3(side * 0.22, 0.012, -0.08).rotated(Vector3.UP, puddle_angle)
			_add_rotated_box("RoadPuddleHighlight_%02d" % i, puddle_position + highlight_offset, Vector3(0.42, 0.008, 0.035), puddle_rotation, _accent_material)
		return
	for i in range(7):
		var z := -8.0 - float(i) * 9.0
		if chapter_style == 0:
			_add_box("MetroFloorGrate_%02d" % i, Vector3(5.6, 0.085, z), Vector3(1.25, 0.025, 0.48), _trim_material, false)
		elif chapter_style == 1:
			_add_box("HospitalTileSeam_%02d" % i, Vector3(0.0, 0.078, z), Vector3(15.8, 0.012, 0.035), _trim_material, false)
		elif chapter_style == 3:
			_add_box("ResearchFloorPanelSeam_%02d" % i, Vector3(0.0, 0.078, z), Vector3(15.8, 0.012, 0.045), _trim_material, false)
		else:
			_add_box("ArchiveFloorSignalLine_%02d" % i, Vector3(0.0, 0.085, z), Vector3(12.0, 0.018, 0.055), _accent_material, false)


func _build_structural_damage() -> void:
	# Deterministic, low-cost damage dressing. Geometry is deliberately non-colliding
	# except for the existing structural walls, keeping mobile physics inexpensive.
	if chapter_style == 2:
		for i in range(8):
			var side := -1.0 if i % 2 == 0 else 1.0
			var z := -11.0 - float(i) * 9.0
			var x := side * (5.0 + float(i % 3) * 0.8)
			_add_rotated_box("CityRubbleSlab_%02d" % i, Vector3(x, 0.16, z), Vector3(2.4, 0.24, 1.1), Vector3(float(i % 3) * 3.0, float(i * 17 % 31), side * (8.0 + float(i % 4) * 4.0)), _solid_material)
			_add_rotated_box("CityExposedRebar_%02d" % i, Vector3(x + side * 0.55, 0.42, z - 0.18), Vector3(0.055, 0.055, 1.35), Vector3(0.0, float(i * 13 % 40), side * 18.0), _trim_material)
			if i % 2 == 0:
				_add_box("CityDustyPavementPatch_%02d" % i, Vector3(-side * 3.6, 0.035, z - 1.4), Vector3(2.8, 0.018, 1.6), _trim_material, false)
		return

	for i in range(6):
		var z := -9.0 - float(i) * 11.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var wall_x := side * 8.43
		_add_rotated_box("WallCrackA_%02d" % i, Vector3(wall_x, 2.2 + float(i % 3) * 0.55, z), Vector3(0.035, 1.25, 0.045), Vector3(0.0, 0.0, -18.0 + float(i % 4) * 9.0), _trim_material)
		_add_rotated_box("WallCrackB_%02d" % i, Vector3(wall_x, 2.75 + float(i % 2) * 0.4, z - 0.32), Vector3(0.035, 0.82, 0.04), Vector3(0.0, 0.0, 24.0 - float(i % 3) * 8.0), _trim_material)
		if chapter_style == 0 or chapter_style == 3:
			var cable_x := side * (6.8 + float(i % 2) * 0.55)
			_add_cylinder("ExposedCableRun_%02d" % i, Vector3(cable_x, 5.85, z - 2.4), 0.045, 4.6, _trim_material)
			_add_box("CableWarningSleeve_%02d" % i, Vector3(cable_x, 5.85, z - 2.4), Vector3(0.13, 0.12, 0.38), _warning_material, false)
		if chapter_style == 1 and i % 2 == 0:
			_add_rotated_box("HospitalFallenCeilingPanel_%02d" % i, Vector3(side * 5.8, 0.18, z - 1.8), Vector3(2.1, 0.12, 0.9), Vector3(0.0, float(i * 11), -7.0), _solid_material)
		elif chapter_style == 3 and i % 2 == 1:
			_add_box("ResearchContainmentLeak_%02d" % i, Vector3(side * 7.9, 0.12, z), Vector3(0.55, 0.025, 1.8), _warning_material, false)
		elif chapter_style == 4:
			_add_rotated_box("ArchiveBrokenPanel_%02d" % i, Vector3(side * 7.4, 0.2, z), Vector3(1.2, 0.12, 0.55), Vector3(0.0, float(i * 19), 4.0), _trim_material)



func _build_atmospheric_detail() -> void:
	# Thin, non-colliding material accents add local surface storytelling.
	# They use one shared material and avoid extra lights or particle systems.
	for i in range(5):
		var z := -13.0 - float(i) * 13.0
		var side := -1.0 if i % 2 == 0 else 1.0
		match chapter_style:
			0:
				_add_rotated_box("MetroTrackMoisture_%02d" % i, Vector3(side * 2.85, 0.075, z), Vector3(0.72, 0.012, 2.8), Vector3(0.0, float(i * 17), 0.0), _wet_material)
				_add_box("MetroCableShadowMark_%02d" % i, Vector3(side * 7.9, 0.09, z - 2.0), Vector3(0.16, 0.018, 3.2), _trim_material, false)
			1:
				_add_rotated_box("HospitalDriedSpill_%02d" % i, Vector3(side * (3.0 + float(i % 2)), 0.078, z), Vector3(1.15, 0.012, 1.7), Vector3(0.0, float(i * 23), 0.0), _wet_material)
				_add_box("HospitalFloorScuff_%02d" % i, Vector3(-side * 5.2, 0.083, z - 2.1), Vector3(1.8, 0.012, 0.12), _trim_material, false)
			2:
				_add_rotated_box("CityRainSheen_%02d" % i, Vector3(side * (3.4 + float(i % 2)), 0.045, z), Vector3(1.4, 0.012, 2.4), Vector3(0.0, float(i * 19), 0.0), _wet_material)
				_add_box("CityRoadCrack_%02d" % i, Vector3(-side * 2.2, 0.035, z - 2.0), Vector3(0.045, 0.012, 2.1), _trim_material, false)
			3:
				_add_rotated_box("ResearchCoolantStain_%02d" % i, Vector3(side * 4.8, 0.082, z), Vector3(0.9, 0.012, 1.9), Vector3(0.0, float(i * 29), 0.0), _wet_material)
				_add_box("ResearchFloorCautionTick_%02d" % i, Vector3(0.0, 0.095, z - 2.0), Vector3(0.72, 0.018, 0.09), _warning_material, false)
			4:
				_add_rotated_box("ArchivePolishedFloorReflection_%02d" % i, Vector3(side * 3.8, 0.09, z), Vector3(1.1, 0.012, 2.2), Vector3(0.0, float(i * 31), 0.0), _wet_material)
				_add_box("ArchiveMemoryTrace_%02d" % i, Vector3(-side * 4.0, 0.105, z - 2.0), Vector3(0.06, 0.025, 1.35), _accent_material, false)


func _build_chapter_storytelling_details() -> void:
	# Chapter-specific non-colliding set dressing. Keep the central traversal lane
	# clear and reuse shared materials so the additions remain mobile-friendly.
	var hospital_curtain_material := StandardMaterial3D.new()
	hospital_curtain_material.albedo_color = Color(0.18, 0.30, 0.32, 0.34)
	hospital_curtain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hospital_curtain_material.roughness = 0.92
	var specimen_pod_glass_material := StandardMaterial3D.new()
	specimen_pod_glass_material.albedo_color = Color(0.08, 0.22, 0.30, 0.28)
	specimen_pod_glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	specimen_pod_glass_material.metallic = 0.12
	specimen_pod_glass_material.roughness = 0.16
	var city_amber_material := StandardMaterial3D.new()
	city_amber_material.albedo_color = Color(0.95, 0.38, 0.035)
	city_amber_material.emission_enabled = true
	city_amber_material.emission = Color(0.95, 0.20, 0.015)
	city_amber_material.emission_energy_multiplier = 0.7
	var city_green_material := StandardMaterial3D.new()
	city_green_material.albedo_color = Color(0.06, 0.42, 0.20)
	city_green_material.emission_enabled = true
	city_green_material.emission = Color(0.025, 0.65, 0.18)
	city_green_material.emission_energy_multiplier = 0.55
	match chapter_style:
		0:
			# Metro: platform edge, route signage, cable junctions and service lighting.
			for i in range(6):
				var z := -8.0 - float(i) * 11.0
				_add_box("MetroPlatformWarningStripe_%02d" % i, Vector3(-5.9, 0.091, z), Vector3(0.16, 0.018, 6.4), _warning_material, false)
				_add_box("MetroPlatformWarningStripe_R_%02d" % i, Vector3(5.9, 0.091, z), Vector3(0.16, 0.018, 6.4), _warning_material, false)
				_add_box("MetroRouteMapFrame_%02d" % i, Vector3(-8.34, 3.2, z), Vector3(0.12, 1.15, 1.65), _trim_material, false)
				_add_box("MetroRouteMapScreen_%02d" % i, Vector3(-8.265, 3.2, z), Vector3(0.025, 0.92, 1.38), _accent_material, false)
				_add_box("MetroCeilingLightHousing_%02d" % i, Vector3(0.0, 6.78, z), Vector3(2.6, 0.12, 0.42), _trim_material, false)
				_add_box("MetroCeilingLightLens_%02d" % i, Vector3(0.0, 6.70, z), Vector3(2.25, 0.025, 0.24), _accent_material, false)
			for i in range(4):
				var z := -14.0 - float(i) * 16.0
				_add_rotated_box("MetroOverheadPowerConduit_%02d" % i, Vector3(7.7, 5.85, z), Vector3(0.11, 0.11, 9.0), Vector3.ZERO, _trim_material)
				_add_box("MetroPowerJunction_%02d" % i, Vector3(7.7, 5.85, z), Vector3(0.28, 0.3, 0.42), _warning_material, false)
			for i in range(5):
				var z := -11.0 - float(i) * 13.0
				_add_box("MetroEmergencyPhoneHousing_%02d" % i, Vector3(8.18, 1.65, z), Vector3(0.12, 0.62, 0.42), _trim_material, false)
				_add_box("MetroEmergencyPhoneScreen_%02d" % i, Vector3(8.105, 1.78, z), Vector3(0.025, 0.18, 0.25), _warning_material, false)
				_add_box("MetroEmergencyPhoneHandset_%02d" % i, Vector3(8.06, 1.52, z + 0.27), Vector3(0.07, 0.28, 0.09), _trim_material, false)
				_add_box("MetroEmergencyPhoneCradle_%02d" % i, Vector3(8.08, 1.40, z + 0.20), Vector3(0.07, 0.06, 0.22), _warning_material, false)
				for button in range(6):
					var button_y := 1.55 - float(button / 3) * 0.10
					var button_z := z - 0.13 + float(button % 3) * 0.11
					_add_box("MetroEmergencyPhoneButton_%02d_%02d" % [i, button], Vector3(8.075, button_y, button_z), Vector3(0.025, 0.035, 0.035), _accent_material, false)
				_add_cylinder("MetroEmergencyPhoneCord_%02d" % i, Vector3(8.08, 1.43, z + 0.10), 0.018, 0.28, _trim_material)
			for i in range(4):
				var z := -20.0 - float(i) * 15.0
				_add_box("MetroCableJunctionDoor_%02d" % i, Vector3(8.13, 3.25, z), Vector3(0.10, 0.82, 0.72), _trim_material, false)
				_add_box("MetroCableJunctionLabel_%02d" % i, Vector3(8.065, 3.38, z), Vector3(0.025, 0.20, 0.38), _accent_material, false)
				_add_box("MetroCableJunctionLatch_%02d" % i, Vector3(8.055, 3.08, z + 0.24), Vector3(0.025, 0.10, 0.07), _warning_material, false)
		1:
			# Hospital: bedhead service rails, equipment labels and privacy-track details.
			for i in range(5):
				var z := -10.0 - float(i) * 13.0
				var side := -1.0 if i % 2 == 0 else 1.0
				var x := side * 6.65
				_add_box("HospitalBedheadServiceRail_%02d" % i, Vector3(x, 1.65, z), Vector3(0.12, 0.22, 3.8), _trim_material, false)
				_add_box("HospitalBedheadStatusPanel_%02d" % i, Vector3(x - side * 0.09, 1.95, z - 0.9), Vector3(0.045, 0.32, 0.62), _accent_material, false)
				_add_box("HospitalBedsideSocketPanel_%02d" % i, Vector3(x - side * 0.09, 1.3, z + 1.1), Vector3(0.045, 0.28, 0.48), _warning_material, false)
				_add_rotated_box("HospitalCurtainTrack_%02d" % i, Vector3(side * 5.15, 2.85, z), Vector3(0.07, 0.07, 4.8), Vector3.ZERO, _trim_material)
				_add_box("HospitalCurtainHeader_%02d" % i, Vector3(side * 5.15, 2.78, z), Vector3(0.08, 0.12, 4.7), _accent_material, false)
				_add_box("HospitalPrivacyCurtain_%02d" % i, Vector3(side * 5.15, 1.62, z), Vector3(0.045, 2.25, 2.25), hospital_curtain_material, false)
				for fold in range(5):
					var fold_z := z - 0.86 + float(fold) * 0.43
					_add_box("HospitalCurtainFold_%02d_%02d" % [i, fold], Vector3(side * 5.12, 1.62, fold_z), Vector3(0.025, 2.08, 0.025), _trim_material, false)
			for i in range(4):
				var z := -16.0 - float(i) * 17.0
				_add_box("HospitalCeilingPanelLight_%02d" % i, Vector3(0.0, 6.72, z), Vector3(2.4, 0.1, 0.82), _trim_material, false)
				_add_box("HospitalCeilingPanelLens_%02d" % i, Vector3(0.0, 6.65, z), Vector3(2.1, 0.025, 0.58), _accent_material, false)
			for i in range(5):
				var z := -12.0 - float(i) * 13.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("HospitalOxygenOutletPanel_%02d" % i, Vector3(side * 8.18, 1.72, z), Vector3(0.06, 0.42, 0.72), _trim_material, false)
				_add_box("HospitalOxygenOutletGreen_%02d" % i, Vector3(side * 8.14, 1.82, z - 0.18), Vector3(0.025, 0.09, 0.10), _accent_material, false)
				_add_box("HospitalOxygenOutletRed_%02d" % i, Vector3(side * 8.14, 1.82, z + 0.18), Vector3(0.025, 0.09, 0.10), _warning_material, false)
			for i in range(5):
				var z := -13.0 - float(i) * 13.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_cylinder("HospitalWallSuctionCanister_%02d" % i, Vector3(side * 8.0, 1.95, z), 0.13, 0.42, _accent_material)
				_add_box("HospitalWallSuctionBracket_%02d" % i, Vector3(side * 8.12, 1.95, z), Vector3(0.08, 0.52, 0.38), _trim_material, false)
				_add_box("HospitalWallSuctionGauge_%02d" % i, Vector3(side * 7.91, 2.20, z), Vector3(0.035, 0.12, 0.16), _warning_material, false)
			# Bedside vital monitors are mounted to the outer wall, keeping the patient lane clear.
			for monitor_index in range(4):
				var monitor_z := -19.0 - float(monitor_index) * 16.0
				var monitor_side := -1.0 if monitor_index % 2 == 0 else 1.0
				var monitor_x := monitor_side * 8.12
				_add_box("HospitalVitalMonitorHousing_%02d" % monitor_index, Vector3(monitor_x, 2.48, monitor_z), Vector3(0.18, 0.92, 1.22), _trim_material, false)
				_add_box("HospitalVitalMonitorScreen_%02d" % monitor_index, Vector3(monitor_x - monitor_side * 0.105, 2.52, monitor_z), Vector3(0.035, 0.68, 0.94), _solid_material, false)
				_add_box("HospitalVitalMonitorTraceA_%02d" % monitor_index, Vector3(monitor_x - monitor_side * 0.13, 2.58, monitor_z - 0.18), Vector3(0.025, 0.035, 0.30), _accent_material, false)
				_add_box("HospitalVitalMonitorTraceB_%02d" % monitor_index, Vector3(monitor_x - monitor_side * 0.13, 2.58, monitor_z + 0.18), Vector3(0.025, 0.035, 0.38), _accent_material, false)
				_add_box("HospitalVitalMonitorStatus_%02d" % monitor_index, Vector3(monitor_x - monitor_side * 0.13, 2.22, monitor_z + 0.34), Vector3(0.025, 0.07, 0.12), _warning_material, false)
				for knob_index in range(3):
					_add_cylinder("HospitalVitalMonitorKnob_%02d_%02d" % [monitor_index, knob_index], Vector3(monitor_x - monitor_side * 0.13, 2.18, monitor_z - 0.30 + float(knob_index) * 0.18), 0.035, 0.035, _trim_material)
		2:
			# Forgotten City: streetlight poles, shopfront remnants and overhead utility.
			for i in range(6):
				var z := -12.0 - float(i) * 12.0
				var side := -1.0 if i % 2 == 0 else 1.0
				var x := side * 8.8
				_add_cylinder("CityUtilityPole_%02d" % i, Vector3(x, 3.4, z), 0.11, 6.8, _trim_material)
				_add_rotated_box("CityLampArm_%02d" % i, Vector3(x - side * 0.55, 6.55, z), Vector3(1.25, 0.09, 0.12), Vector3(0.0, 0.0, side * 7.0), _trim_material)
				_add_box("CityLampHousing_%02d" % i, Vector3(x - side * 1.12, 6.42, z), Vector3(0.62, 0.16, 0.42), _warning_material, false)
				_add_box("CityLampLens_%02d" % i, Vector3(x - side * 1.12, 6.32, z), Vector3(0.44, 0.025, 0.28), _accent_material, false)
				_add_box("CityShopfrontSign_%02d" % i, Vector3(x - side * 0.25, 3.1, z - 3.1), Vector3(0.12, 0.75, 2.8), _trim_material, false)
				_add_box("CityShopfrontSignGlow_%02d" % i, Vector3(x - side * 0.17, 3.1, z - 3.1), Vector3(0.025, 0.5, 2.45), _warning_material, false)
			for i in range(5):
				var z := -9.0 - float(i) * 15.0
				_add_rotated_box("CityOverheadCable_%02d" % i, Vector3(0.0, 7.6, z), Vector3(0.05, 0.05, 17.0), Vector3.ZERO, _trim_material)
			# A damaged pedestrian crossing signal anchors the street-level route.
			_add_cylinder("CityCrossingSignalPole", Vector3(7.7, 3.1, -45.0), 0.075, 6.2, _trim_material)
			_add_rotated_box("CityCrossingSignalArm", Vector3(7.1, 5.85, -45.0), Vector3(1.25, 0.08, 0.08), Vector3(0.0, 0.0, -8.0), _trim_material)
			_add_box("CityCrossingSignalHousing", Vector3(6.48, 5.25, -45.0), Vector3(0.42, 1.05, 0.28), _trim_material, false)
			_add_box("CityCrossingSignalRed", Vector3(6.48, 5.58, -45.15), Vector3(0.22, 0.20, 0.035), _warning_material, false)
			_add_box("CityCrossingSignalAmber", Vector3(6.48, 5.25, -45.15), Vector3(0.22, 0.20, 0.035), city_amber_material, false)
			_add_box("CityCrossingSignalGreen", Vector3(6.48, 4.92, -45.15), Vector3(0.22, 0.20, 0.035), city_green_material, false)
			# High-contrast pedestrian crossing paint links the signal to the roadway route.
			var crossing_paint_material := StandardMaterial3D.new()
			crossing_paint_material.albedo_color = Color(0.72, 0.72, 0.66)
			crossing_paint_material.roughness = 0.88
			for crossing_index in range(7):
				var crossing_z := -47.7 + float(crossing_index) * 0.78
				_add_box("CityPedestrianCrossingStripe_%02d" % crossing_index, Vector3(0.0, 0.052, crossing_z), Vector3(5.8, 0.018, 0.42), crossing_paint_material, false)
			_add_box("CityCrossingStopLine", Vector3(0.0, 0.054, -48.55), Vector3(6.6, 0.018, 0.09), _warning_material, false)
			for i in range(7):
				var z := -8.0 - float(i) * 10.5
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("CityStormDrainFrame_%02d" % i, Vector3(side * 3.8, 0.075, z), Vector3(1.1, 0.035, 0.52), _trim_material, false)
				for grate in range(5):
					_add_box("CityStormDrainBar_%02d_%02d" % [i, grate], Vector3(side * 3.8, 0.098, z - 0.20 + float(grate) * 0.10), Vector3(0.88, 0.018, 0.025), _warning_material if grate == 0 else _trim_material, false)
			for i in range(6):
				var z := -10.0 - float(i) * 11.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_cylinder("CityRoadsideBollard_%02d" % i, Vector3(side * 5.2, 0.48, z), 0.10, 0.92, _trim_material)
				_add_box("CityRoadsideBollardBand_%02d" % i, Vector3(side * 5.2, 0.62, z - 0.01), Vector3(0.22, 0.12, 0.22), _warning_material, false)
				_add_box("CityRoadsideBollardCap_%02d" % i, Vector3(side * 5.2, 0.96, z), Vector3(0.22, 0.08, 0.22), _trim_material, false)
		3:
			# Research facility: observation windows, numbered rack markers and containment beacons.
			for i in range(6):
				var z := -9.0 - float(i) * 10.5
				var side := -1.0 if i % 2 == 0 else 1.0
				var x := side * 7.9
				_add_box("ResearchObservationFrame_%02d" % i, Vector3(x, 2.9, z), Vector3(0.16, 2.25, 3.2), _trim_material, false)
				_add_box("ResearchObservationGlass_%02d" % i, Vector3(x - side * 0.09, 2.9, z), Vector3(0.035, 1.9, 2.8), _accent_material, false)
				_add_box("ResearchRackNumberPlate_%02d" % i, Vector3(-side * 5.55, 2.95, z), Vector3(0.08, 0.36, 0.72), _warning_material, false)
				_add_box("ResearchContainmentBeacon_%02d" % i, Vector3(side * 6.7, 5.8, z), Vector3(0.3, 0.22, 0.3), _warning_material, false)
			for i in range(4):
				var z := -14.0 - float(i) * 16.0
				_add_box("ResearchCeilingLightHousing_%02d" % i, Vector3(0.0, 6.75, z), Vector3(3.2, 0.12, 0.5), _trim_material, false)
				_add_box("ResearchCeilingLightLens_%02d" % i, Vector3(0.0, 6.67, z), Vector3(2.8, 0.025, 0.28), _accent_material, false)
			for i in range(4):
				# Keep containment pods against the outer wall, clear of the server-rack row.
				var z := -24.0 - float(i) * 15.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("ResearchSpecimenPodBase_%02d" % i, Vector3(side * 7.45, 0.32, z), Vector3(1.25, 0.18, 1.05), _trim_material, false)
				_add_box("ResearchSpecimenPodShell_%02d" % i, Vector3(side * 7.45, 1.25, z), Vector3(0.82, 1.72, 0.72), specimen_pod_glass_material, false)
				_add_cylinder("ResearchSpecimenPodSupportL_%02d" % i, Vector3(side * 7.87, 1.25, z), 0.035, 1.65, _trim_material)
				_add_cylinder("ResearchSpecimenPodSupportR_%02d" % i, Vector3(side * 7.03, 1.25, z), 0.035, 1.65, _trim_material)
				_add_cylinder("ResearchSpecimenSilhouette_%02d" % i, Vector3(side * 7.45, 1.24, z), 0.17, 0.92, _trim_material)
				_add_box("ResearchSpecimenPodStatus_%02d" % i, Vector3(side * 7.45, 2.18, z - 0.38), Vector3(0.34, 0.08, 0.035), _warning_material, false)
				_add_box("ResearchSpecimenPodReadout_%02d" % i, Vector3(side * 7.45, 0.48, z - 0.55), Vector3(0.52, 0.12, 0.025), _accent_material, false)
			for i in range(4):
				var z := -28.0 - float(i) * 14.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("ResearchLabBenchTop_%02d" % i, Vector3(side * 6.15, 1.08, z), Vector3(1.45, 0.12, 2.2), _trim_material, false)
				_add_box("ResearchLabBenchFront_%02d" % i, Vector3(side * 6.15, 0.72, z - 0.82), Vector3(1.42, 0.58, 0.08), _solid_material, false)
				_add_box("ResearchLabInstrumentScreen_%02d" % i, Vector3(side * 6.15, 1.48, z - 0.62), Vector3(0.72, 0.42, 0.07), _accent_material, false)
				_add_box("ResearchLabInstrumentStatus_%02d" % i, Vector3(side * 6.15, 1.20, z - 0.65), Vector3(0.34, 0.045, 0.035), _warning_material, false)
		4:
			# Core archive: concentric floor traces and framed identity-record monoliths.
			for ring in range(3):
				var radius := 5.2 + float(ring) * 2.15
				for segment in range(12):
					var angle := TAU * float(segment) / 12.0
					var p := Vector3(cos(angle) * radius, 0.12, -42.0 + sin(angle) * radius)
					var trace := _accent_material if ring == 1 else _trim_material
					_add_rotated_box("ArchiveFloorRing_%d_Segment_%02d" % [ring, segment], p, Vector3(1.05, 0.035, 0.09), Vector3(0.0, -rad_to_deg(angle), 0.0), trace)
			for i in range(8):
				var angle := TAU * float(i) / 8.0
				var p := Vector3(cos(angle) * 10.5, 2.0, -42.0 + sin(angle) * 10.5)
				var record_yaw := -rad_to_deg(angle) - 90.0
				var record_outward := Vector3(cos(angle), 0.0, sin(angle))
				_add_rotated_box("ArchiveIdentityRecordFrame_%02d" % i, p, Vector3(0.72, 3.8, 1.35), Vector3(0.0, record_yaw, 0.0), _trim_material)
				_add_rotated_box("ArchiveIdentityRecordFace_%02d" % i, p + record_outward * 0.69, Vector3(0.48, 2.9, 0.035), Vector3(0.0, record_yaw, 0.0), _accent_material)
				_add_rotated_box("ArchiveIdentityRecordHeader_%02d" % i, p + record_outward * 0.72 + Vector3(0.0, 1.35, 0.0), Vector3(0.54, 0.12, 0.04), Vector3(0.0, record_yaw, 0.0), _warning_material)
				_add_rotated_box("ArchiveIdentityRecordPlinth_%02d" % i, p + Vector3(0.0, -2.02, 0.0), Vector3(1.05, 0.24, 1.55), Vector3(0.0, record_yaw, 0.0), _trim_material)
				_add_rotated_box("ArchiveIdentityRecordStatus_%02d" % i, p + record_outward * 0.74 + Vector3(0.0, -1.78, 0.0), Vector3(0.42, 0.045, 0.035), Vector3(0.0, record_yaw, 0.0), _accent_material)
				for data_line in range(3):
					var line_width := 0.30 + float(data_line % 2) * 0.10
					_add_rotated_box("ArchiveIdentityDataLine_%02d_%d" % [i, data_line], p + record_outward * 0.72 + Vector3(0.0, -0.55 - float(data_line) * 0.32, 0.0), Vector3(line_width, 0.035, 0.025), Vector3(0.0, record_yaw, 0.0), _trim_material)
			for i in range(4):
				var z := -18.0 - float(i) * 15.0
				_add_box("ArchiveCeilingLightHousing_%02d" % i, Vector3(0.0, 6.7, z), Vector3(2.2, 0.12, 0.42), _trim_material, false)
				_add_box("ArchiveCeilingLightLens_%02d" % i, Vector3(0.0, 6.62, z), Vector3(1.9, 0.025, 0.22), _accent_material, false)

			for i in range(10):
				var angle := TAU * float(i) / 10.0
				var x := cos(angle) * 7.2
				var z := -42.0 + sin(angle) * 7.2
				var shard_tilt := -12.0 if i % 2 == 0 else 12.0
				_add_rotated_box("ArchiveSuspendedDataShard_%02d" % i, Vector3(x, 5.35, z), Vector3(0.16, 1.1, 0.48), Vector3(0.0, -rad_to_deg(angle) + 90.0, shard_tilt), _accent_material)
				_add_rotated_box("ArchiveShardSignal_%02d" % i, Vector3(x, 4.82, z - 0.25), Vector3(0.09, 0.06, 0.025), Vector3(0.0, -rad_to_deg(angle) + 90.0, 0.0), _warning_material)
				_add_rotated_box("ArchiveShardEdge_%02d" % i, Vector3(x + cos(angle) * 0.12, 5.35, z + sin(angle) * 0.12), Vector3(0.035, 0.78, 0.035), Vector3(0.0, -rad_to_deg(angle) + 90.0, -shard_tilt), _trim_material)
			for i in range(8):
				var angle := TAU * float(i) / 8.0
				var x := cos(angle) * 8.0
				var z := -42.0 + sin(angle) * 8.0
				_add_rotated_box("ArchiveRingSupport_%02d" % i, Vector3(x, 3.45, z), Vector3(0.12, 1.45, 0.12), Vector3(0.0, -rad_to_deg(angle), 0.0), _trim_material)
				_add_rotated_box("ArchiveRingSignal_%02d" % i, Vector3(x, 4.12, z), Vector3(0.28, 0.09, 0.08), Vector3(0.0, -rad_to_deg(angle), 0.0), _warning_material)
				_add_rotated_box("ArchiveRingFoot_%02d" % i, Vector3(x, 2.72, z), Vector3(0.42, 0.12, 0.42), Vector3(0.0, -rad_to_deg(angle), 0.0), _trim_material)


func _build_micro_detail_pass() -> void:
	# 100 lightweight, non-colliding set-dressing pieces: five stations per chapter,
	# with four distinct details at each station. Kept deterministic for mobile use.
	for i in range(5):
		var z := -10.0 - float(i) * 13.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * (5.8 + float(i % 3) * 0.35)
		match chapter_style:
			0:
				# Metro: cable junctions, platform edge studs and wall service labels.
				_add_box("MetroMicroJunction_%02d" % i, Vector3(x, 2.45, z), Vector3(0.28, 0.34, 0.18), _trim_material, false)
				_add_box("MetroMicroJunctionStatus_%02d" % i, Vector3(x - side * 0.10, 2.48, z - 0.10), Vector3(0.045, 0.06, 0.025), _accent_material, false)
				_add_box("MetroMicroPlatformStud_%02d" % i, Vector3(-side * 5.85, 0.075, z - 1.1), Vector3(0.12, 0.035, 0.12), _warning_material, false)
				_add_box("MetroMicroWallLabel_%02d" % i, Vector3(x, 3.25, z + 0.28), Vector3(0.42, 0.18, 0.035), _solid_material, false)
			1:
				# Hospital: bed identification plates, wall sockets and bedside fittings.
				_add_box("HospitalMicroBedLabel_%02d" % i, Vector3(x, 1.18, z), Vector3(0.34, 0.14, 0.035), _accent_material, false)
				_add_box("HospitalMicroWallSocket_%02d" % i, Vector3(x, 1.65, z - 0.42), Vector3(0.30, 0.22, 0.055), _trim_material, false)
				_add_box("HospitalMicroSocketPortA_%02d" % i, Vector3(x - 0.07, 1.65, z - 0.455), Vector3(0.045, 0.08, 0.02), _warning_material, false)
				_add_box("HospitalMicroBedRailPad_%02d" % i, Vector3(x, 0.98, z + 0.52), Vector3(0.42, 0.06, 0.08), _solid_material, false)
			2:
				# City: drain-side debris markers, utility plates and damaged curb reflectors.
				_add_box("CityMicroUtilityPlate_%02d" % i, Vector3(x, 0.82, z), Vector3(0.42, 0.52, 0.08), _trim_material, false)
				_add_box("CityMicroUtilityWarning_%02d" % i, Vector3(x, 0.96, z - 0.05), Vector3(0.22, 0.055, 0.025), _warning_material, false)
				_add_rotated_box("CityMicroDebrisSlab_%02d" % i, Vector3(-side * 3.8, 0.12, z - 1.0), Vector3(0.62, 0.10, 0.28), Vector3(0.0, float(i * 17), side * 4.0), _solid_material)
				_add_box("CityMicroCurbReflector_%02d" % i, Vector3(side * 4.72, 0.34, z + 0.7), Vector3(0.06, 0.12, 0.24), _accent_material, false)
			3:
				# Research: containment service plates, cable clips and sample-bay markers.
				_add_box("ResearchMicroServicePlate_%02d" % i, Vector3(x, 1.45, z), Vector3(0.54, 0.38, 0.06), _trim_material, false)
				_add_box("ResearchMicroServiceReadout_%02d" % i, Vector3(x, 1.52, z - 0.045), Vector3(0.24, 0.10, 0.025), _accent_material, false)
				_add_box("ResearchMicroCableClip_%02d" % i, Vector3(x, 5.72, z + 0.5), Vector3(0.18, 0.12, 0.22), _solid_material, false)
				_add_box("ResearchMicroSampleMarker_%02d" % i, Vector3(-x, 0.16, z - 0.8), Vector3(0.32, 0.035, 0.12), _warning_material, false)
			4:
				# Archive: record index tabs, floor trace nodes and monolith service markers.
				_add_box("ArchiveMicroIndexTab_%02d" % i, Vector3(x, 2.65, z), Vector3(0.38, 0.16, 0.045), _accent_material, false)
				_add_box("ArchiveMicroRecordLock_%02d" % i, Vector3(x, 1.10, z - 0.18), Vector3(0.12, 0.18, 0.055), _warning_material, false)
				_add_box("ArchiveMicroFloorTrace_%02d" % i, Vector3(-side * 4.6, 0.14, z - 0.9), Vector3(0.72, 0.035, 0.08), _trim_material, false)
				_add_box("ArchiveMicroMonolithMarker_%02d" % i, Vector3(x, 3.35, z + 0.32), Vector3(0.24, 0.07, 0.035), _warning_material, false)

func _build_final_chapter_environment_pass() -> void:
	# Cohesive final dressing pass: recognizable silhouettes, layered construction,
	# and restrained visual landmarks without blocking the traversal route.
	match chapter_style:
		0:
			# Metro platform: benches, route boards, ventilation and cable service bays.
			for i in range(4):
				var z := -12.0 - float(i) * 17.0
				var side := -1.0 if i % 2 == 0 else 1.0
				var x := side * 6.85
				_add_box("MetroPlatformBenchSeat_%02d" % i, Vector3(x, 0.62, z), Vector3(2.15, 0.16, 0.62), _trim_material, false)
				_add_box("MetroPlatformBenchBack_%02d" % i, Vector3(x, 1.08, z - side * 0.25), Vector3(2.15, 0.78, 0.12), _solid_material, false)
				for leg in range(3):
					_add_box("MetroPlatformBenchLeg_%02d_%02d" % [i, leg], Vector3(x - 0.78 + float(leg) * 0.78, 0.30, z), Vector3(0.10, 0.58, 0.12), _trim_material, false)
				_add_box("MetroPlatformRouteBoardFrame_%02d" % i, Vector3(side * 8.18, 3.75, z - 2.2), Vector3(0.14, 1.15, 2.0), _trim_material, false)
				_add_box("MetroPlatformRouteBoardFace_%02d" % i, Vector3(side * 8.09, 3.75, z - 2.2), Vector3(0.035, 0.94, 1.72), _accent_material, false)
				_add_box("MetroPlatformVentHousing_%02d" % i, Vector3(side * 8.12, 5.35, z + 2.0), Vector3(0.12, 0.72, 1.45), _trim_material, false)
				for vent in range(5):
					_add_box("MetroPlatformVentSlat_%02d_%02d" % [i, vent], Vector3(side * 8.04, 5.08 + float(vent) * 0.13, z + 2.0), Vector3(0.035, 0.035, 1.18), _solid_material, false)
			for i in range(6):
				var z := -7.0 - float(i) * 11.0
				_add_box("MetroCeilingCableTraySide_%02d" % i, Vector3(6.7, 6.12, z), Vector3(0.42, 0.16, 7.6), _trim_material, false)
				_add_box("MetroCableTrayCover_%02d" % i, Vector3(6.7, 6.23, z), Vector3(0.48, 0.055, 7.55), _solid_material, false)
			# Wall-mounted emergency help points add a clear, repeated metro landmark.
			for i in range(4):
				var z := -20.0 - float(i) * 18.0
				var side := -1.0 if i % 2 == 0 else 1.0
				var x := side * 7.92
				_add_box("MetroEmergencyHelpHousing_%02d" % i, Vector3(x, 1.58, z), Vector3(0.18, 1.12, 0.72), _trim_material, false)
				_add_box("MetroEmergencyHelpInset_%02d" % i, Vector3(x - side * 0.105, 1.62, z), Vector3(0.035, 0.86, 0.52), _solid_material, false)
				_add_box("MetroEmergencyHelpSpeaker_%02d" % i, Vector3(x - side * 0.13, 1.84, z - 0.10), Vector3(0.025, 0.20, 0.30), _accent_material, false)
				_add_box("MetroEmergencyHelpButton_%02d" % i, Vector3(x - side * 0.14, 1.42, z + 0.10), Vector3(0.045, 0.14, 0.14), _warning_material, false)
				_add_box("MetroEmergencyHelpStatus_%02d" % i, Vector3(x - side * 0.14, 1.98, z + 0.22), Vector3(0.035, 0.055, 0.09), _accent_material, false)
				_add_box("MetroEmergencyHelpCableCover_%02d" % i, Vector3(x + side * 0.015, 1.10, z + 0.31), Vector3(0.07, 0.72, 0.08), _trim_material, false)
		1:
			# Hospital: identifiable ward beds, bedside storage and a staffed station shell.
			for i in range(4):
				var z := -14.0 - float(i) * 15.0
				var side := -1.0 if i % 2 == 0 else 1.0
				var x := side * 4.25
				_add_box("HospitalWardBedFrame_%02d" % i, Vector3(x, 0.48, z), Vector3(2.35, 0.20, 3.35), _trim_material, false)
				_add_box("HospitalWardMattress_%02d" % i, Vector3(x, 0.72, z), Vector3(2.22, 0.26, 3.12), _floor_material, false)
				_add_box("HospitalWardHeadboard_%02d" % i, Vector3(x, 1.02, z - 1.62), Vector3(2.28, 0.72, 0.12), _solid_material, false)
				_add_box("HospitalWardFootboard_%02d" % i, Vector3(x, 0.94, z + 1.62), Vector3(2.28, 0.52, 0.12), _solid_material, false)
				for rail_side in [-1.0, 1.0]:
					_add_box("HospitalWardSafetyRail_%02d_%s" % [i, str(rail_side)], Vector3(x + rail_side * 1.12, 1.02, z), Vector3(0.10, 0.38, 2.65), _accent_material, false)
				_add_box("HospitalWardBedsideCabinet_%02d" % i, Vector3(x + side * 1.75, 0.62, z - 0.85), Vector3(0.62, 1.18, 0.62), _trim_material, false)
				_add_box("HospitalWardCabinetDrawer_%02d" % i, Vector3(x + side * 1.75, 0.78, z - 0.535), Vector3(0.48, 0.25, 0.035), _solid_material, false)
				_add_box("HospitalWardCabinetHandle_%02d" % i, Vector3(x + side * 1.75, 0.78, z - 0.505), Vector3(0.18, 0.035, 0.035), _accent_material, false)
				_add_box("HospitalWardBedWheel_%02d_%s" % [i, str(side)], Vector3(x + side * 0.92, 0.20, z + 1.42), Vector3(0.18, 0.18, 0.18), _trim_material, false)
				_add_box("HospitalWardOxygenOutlet_%02d" % i, Vector3(x + side * 1.75, 1.62, z - 1.55), Vector3(0.32, 0.26, 0.08), _solid_material, false)
				_add_box("HospitalWardOxygenStatus_%02d" % i, Vector3(x + side * 1.75, 1.68, z - 1.60), Vector3(0.10, 0.055, 0.025), _warning_material, false)
			_add_box("HospitalNurseStationCounter", Vector3(0.0, 1.02, -59.0), Vector3(5.8, 1.9, 1.15), _trim_material, true)
			_add_box("HospitalNurseStationWorktop", Vector3(0.0, 2.02, -59.0), Vector3(6.05, 0.16, 1.32), _solid_material, false)
			for screen in range(3):
				var x := -1.65 + float(screen) * 1.65
				_add_box("HospitalNurseStationMonitor_%02d" % screen, Vector3(x, 2.78, -58.72), Vector3(0.92, 0.62, 0.10), _accent_material, false)
				_add_box("HospitalNurseStationMonitorStand_%02d" % screen, Vector3(x, 2.38, -58.78), Vector3(0.12, 0.34, 0.12), _trim_material, false)
		2:
			# City: layered shopfronts, damaged awnings, curbside infrastructure and rubble.
			for i in range(5):
				var z := -14.0 - float(i) * 14.0
				var side := -1.0 if i % 2 == 0 else 1.0
				var x := side * 8.35
				_add_box("CityStorefrontFrame_%02d" % i, Vector3(x, 1.72, z), Vector3(0.16, 2.55, 3.8), _trim_material, false)
				_add_box("CityStorefrontGlass_%02d" % i, Vector3(x - side * 0.10, 1.72, z), Vector3(0.035, 2.18, 3.35), _wet_material, false)
				_add_box("CityStorefrontAwning_%02d" % i, Vector3(x - side * 0.45, 3.15, z), Vector3(0.92, 0.13, 4.2), _warning_material, false)
				_add_box("CityStorefrontSignPanel_%02d" % i, Vector3(x - side * 0.18, 3.75, z), Vector3(0.10, 0.48, 3.25), _trim_material, false)
				for mullion in range(4):
					_add_box("CityStorefrontMullion_%02d_%02d" % [i, mullion], Vector3(x - side * 0.13, 1.72, z - 1.5 + float(mullion) * 1.0), Vector3(0.06, 2.2, 0.07), _trim_material, false)
				_add_box("CityCurbSegment_%02d" % i, Vector3(side * 4.95, 0.18, z), Vector3(0.32, 0.28, 7.6), _solid_material, false)
				_add_box("CityStormDrainFrame_%02d" % i, Vector3(side * 4.70, 0.31, z + 2.4), Vector3(0.46, 0.06, 0.88), _trim_material, false)
				for drain_bar in range(5):
					_add_box("CityStormDrainBar_%02d_%02d" % [i, drain_bar], Vector3(side * 4.70, 0.35, z + 2.05 + float(drain_bar) * 0.17), Vector3(0.38, 0.025, 0.035), _solid_material, false)
			for i in range(8):
				var z := -10.0 - float(i) * 8.7
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_rotated_box("CityBrokenRoadBarrier_%02d" % i, Vector3(side * (5.5 + float(i % 3) * 0.55), 0.42, z), Vector3(1.7, 0.16, 0.22), Vector3(0.0, float(i * 13), side * 8.0), _warning_material)
				_add_box("CityBarrierReflector_%02d" % i, Vector3(side * (5.5 + float(i % 3) * 0.55), 0.52, z), Vector3(0.22, 0.035, 0.25), _accent_material, false)
		3:
			# Research wing: heavy containment doors, observation controls and specimen bays.
			for i in range(4):
				var z := -16.0 - float(i) * 16.0
				var side := -1.0 if i % 2 == 0 else 1.0
				var x := side * 7.55
				_add_box("ResearchContainmentDoorFrame_%02d" % i, Vector3(x, 2.35, z), Vector3(0.28, 4.7, 3.25), _trim_material, false)
				_add_box("ResearchContainmentDoorLeaf_%02d" % i, Vector3(x - side * 0.17, 2.35, z), Vector3(0.12, 4.35, 2.92), _solid_material, false)
				_add_box("ResearchContainmentDoorWindow_%02d" % i, Vector3(x - side * 0.25, 2.72, z - 0.45), Vector3(0.035, 1.1, 1.25), _wet_material, false)
				_add_box("ResearchContainmentDoorStatus_%02d" % i, Vector3(x - side * 0.26, 3.9, z + 1.0), Vector3(0.04, 0.24, 0.52), _warning_material, false)
				for bolt in range(4):
					_add_cylinder("ResearchContainmentDoorBolt_%02d_%02d" % [i, bolt], Vector3(x - side * 0.26, 1.0 + float(bolt) * 0.9, z - 1.28), 0.045, 0.06, _trim_material)
			for i in range(5):
				var z := -11.0 - float(i) * 12.0
				_add_box("ResearchOverheadUtilityRail_%02d" % i, Vector3(0.0, 6.0, z), Vector3(8.8, 0.16, 0.22), _trim_material, false)
				_add_box("ResearchOverheadRailLight_%02d" % i, Vector3(0.0, 5.88, z), Vector3(3.2, 0.035, 0.12), _accent_material, false)
				_add_box("ResearchOverheadRailHanger_%02d_A" % i, Vector3(-3.7, 5.70, z), Vector3(0.12, 0.42, 0.16), _trim_material, false)
				_add_box("ResearchOverheadRailHanger_%02d_B" % i, Vector3(3.7, 5.70, z), Vector3(0.12, 0.42, 0.16), _trim_material, false)
		4:
			# Memory vault: monumental radial buttresses, suspended frames and data plinths.
			for i in range(8):
				var angle := TAU * float(i) / 8.0
				var radius := 8.2
				var x := cos(angle) * radius
				var z := -42.0 + sin(angle) * radius
				_add_rotated_box("ArchiveVaultButtress_%02d" % i, Vector3(x, 3.0, z), Vector3(0.72, 6.0, 1.25), Vector3(0.0, -rad_to_deg(angle), 0.0), _trim_material)
				_add_rotated_box("ArchiveVaultButtressCap_%02d" % i, Vector3(x, 6.12, z), Vector3(1.18, 0.22, 1.72), Vector3(0.0, -rad_to_deg(angle), 0.0), _accent_material)
				_add_rotated_box("ArchiveVaultBaseRing_%02d" % i, Vector3(x, 0.32, z), Vector3(1.6, 0.18, 1.85), Vector3(0.0, -rad_to_deg(angle), 0.0), _solid_material)
			for i in range(6):
				var z := -15.0 - float(i) * 12.0
				var side := -1.0 if i % 2 == 0 else 1.0
				_add_box("ArchiveOuterRecordCabinet_%02d" % i, Vector3(side * 7.15, 1.65, z), Vector3(1.1, 3.3, 1.65), _trim_material, false)
				_add_box("ArchiveOuterCabinetHeader_%02d" % i, Vector3(side * 7.15, 3.38, z), Vector3(1.15, 0.12, 1.72), _warning_material, false)
				_add_box("ArchiveOuterCabinetIndex_%02d" % i, Vector3(side * 7.15, 2.82, z - side * 0.84), Vector3(0.62, 0.22, 0.035), _accent_material, false)
				_add_box("ArchiveOuterCabinetLock_%02d" % i, Vector3(side * 7.15, 0.72, z - side * 0.84), Vector3(0.16, 0.20, 0.045), _warning_material, false)
				for shelf in range(4):
					_add_box("ArchiveOuterCabinetSlot_%02d_%02d" % [i, shelf], Vector3(side * 7.15, 1.05 + float(shelf) * 0.42, z - side * 0.58), Vector3(0.72, 0.055, 0.035), _accent_material, false)
