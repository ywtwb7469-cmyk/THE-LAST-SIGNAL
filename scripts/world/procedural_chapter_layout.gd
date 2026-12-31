extends Node3D
## Runtime-built, low-poly chapter architecture. All geometry is local and offline.
@export_enum("Metro", "Hospital", "City", "Research", "MemoryCore") var chapter_style: int = 0

var _solid_material: StandardMaterial3D
var _trim_material: StandardMaterial3D
var _floor_material: StandardMaterial3D
var _warning_material: StandardMaterial3D

func _ready() -> void:
	_setup_materials()
	if chapter_style == 2:
		_build_city_blocks()
	else:
		_build_interior()
	_build_style_details()
	_build_lighting()

func _setup_materials() -> void:
	_solid_material = StandardMaterial3D.new()
	_solid_material.albedo_color = _wall_color()
	_solid_material.roughness = 0.94
	_trim_material = StandardMaterial3D.new()
	_trim_material.albedo_color = Color(0.055, 0.075, 0.105)
	_trim_material.metallic = 0.55
	_trim_material.roughness = 0.48
	_floor_material = StandardMaterial3D.new()
	_floor_material.albedo_color = _floor_color()
	_floor_material.roughness = 0.88
	if chapter_style == 0:
		_floor_material.roughness = 0.28
		_floor_material.metallic = 0.08
	elif chapter_style == 1:
		_floor_material.roughness = 0.48
	elif chapter_style >= 3:
		_floor_material.roughness = 0.62
	_warning_material = StandardMaterial3D.new()
	_warning_material.albedo_color = Color(0.42, 0.055, 0.035)
	_warning_material.emission_enabled = true
	_warning_material.emission = Color(0.5, 0.025, 0.012)
	_warning_material.emission_energy_multiplier = 1.3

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
	_add_box("LeftStructuralWall", Vector3(-width * 0.5, 3.5, -length * 0.5 + 2.0), Vector3(0.8, 7.0, length), _solid_material, true)
	_add_box("RightStructuralWall", Vector3(width * 0.5, 3.5, -length * 0.5 + 2.0), Vector3(0.8, 7.0, length), _solid_material, true)
	for i in range(9):
		var z := -float(i) * 8.0 - 2.0
		_add_box("FloorPanel_%02d" % i, Vector3(0, 0.035, z), Vector3(16.8, 0.07, 7.7), _floor_material, false)
		if i % 2 == 0:
			_add_box("CeilingBeam_%02d" % i, Vector3(0, 6.7, z), Vector3(18.0, 0.35, 0.5), _trim_material, false)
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

func _build_style_details() -> void:
	match chapter_style:
		0:
			_add_box("MetroRailLeft", Vector3(-2.2, 0.12, -38.0), Vector3(0.18, 0.24, 70.0), _trim_material, false)
			_add_box("MetroRailRight", Vector3(2.2, 0.12, -38.0), Vector3(0.18, 0.24, 70.0), _trim_material, false)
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
				_add_box("ResearchStatusLight_%02d" % i, Vector3(side * 5.6, 3.25, z - 0.57), Vector3(0.65, 0.08, 0.04), _warning_material, false)
			_add_box("ResearchLabTable", Vector3(0.0, 0.75, -28.0), Vector3(4.5, 1.5, 2.0), _trim_material, true)
		4:
			for i in range(8):
				var angle := TAU * float(i) / 8.0
				var point := Vector3(cos(angle) * 6.0, 3.0, -38.0 + sin(angle) * 6.0)
				_add_cylinder("MemoryPillar_%02d" % i, point, 0.48, 6.0, _trim_material)
			_add_box("MemoryCorePlatform", Vector3(0.0, 0.25, -38.0), Vector3(10.0, 0.5, 10.0), _floor_material, false)
			_add_box("MemoryArchiveConsole", Vector3(0.0, 1.2, -30.0), Vector3(3.0, 2.4, 1.2), _trim_material, true)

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
	add_child(mesh_instance)

func _build_lighting() -> void:
	for i in range(7):
		var z := -4.0 - float(i) * 10.0
		var light := OmniLight3D.new()
		light.name = "ChapterLight_%02d" % i
		light.position = Vector3(0, 5.8, z)
		light.omni_range = 12.0
		light.light_energy = 0.65 if chapter_style == 1 else 0.42
		light.light_color = Color(0.72, 0.82, 1.0) if chapter_style != 2 else Color(1.0, 0.68, 0.43)
		add_child(light)

func _add_box(node_name: String, position: Vector3, dimensions: Vector3, material: Material, collision: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.material_override = material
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
