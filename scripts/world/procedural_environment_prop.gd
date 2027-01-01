extends Node3D
## Reusable low-poly set dressing props, built from lightweight primitive meshes.
@export_enum("MetroSignalCabinet", "HospitalMedicalCart", "CityGenerator", "ResearchServerRack", "MemoryPylon", "CityWreckedVehicle") var prop_type: int = 0

var _body: StandardMaterial3D
var _edge: StandardMaterial3D
var _screen: StandardMaterial3D
var _warning: StandardMaterial3D

func _ready() -> void:
	_setup_materials()
	match prop_type:
		0: _build_metro_cabinet()
		1: _build_medical_cart()
		2: _build_city_generator()
		3: _build_server_rack()
		4: _build_memory_pylon()
		5: _build_wrecked_vehicle()
	_animate_prop()


func _animate_prop() -> void:
	# The wrecked vehicle has no emissive status material, so it needs no idle tween.
	if prop_type == 5:
		return
	var pulse_target: StandardMaterial3D = _screen
	var low := 0.35
	var high := 0.95
	var duration := 1.4
	if prop_type == 0:
		duration = 0.9
	elif prop_type == 2:
		duration = 1.8
	elif prop_type == 3:
		duration = 1.15
	elif prop_type == 4:
		pulse_target = _screen
		duration = 2.8
	var tween := create_tween().set_loops()
	tween.tween_property(pulse_target, "emission_energy_multiplier", low, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(pulse_target, "emission_energy_multiplier", high, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if prop_type == 4:
		var core := get_node_or_null("PylonCore") as Node3D
		if core != null:
			var rotation_tween := create_tween().set_loops()
			rotation_tween.tween_property(core, "rotation:y", TAU, 18.0).as_relative()

func _setup_materials() -> void:
	_body = StandardMaterial3D.new()
	_body.albedo_color = Color(0.075, 0.095, 0.12)
	_body.metallic = 0.48
	_body.roughness = 0.62
	_edge = StandardMaterial3D.new()
	_edge.albedo_color = Color(0.24, 0.28, 0.31)
	_edge.metallic = 0.62
	_edge.roughness = 0.42
	_screen = StandardMaterial3D.new()
	_screen.albedo_color = Color(0.08, 0.28, 0.38)
	_screen.emission_enabled = true
	_screen.emission = Color(0.08, 0.38, 0.56)
	_screen.emission_energy_multiplier = 0.7
	_warning = StandardMaterial3D.new()
	_warning.albedo_color = Color(0.42, 0.055, 0.025)
	_warning.emission_enabled = true
	_warning.emission = Color(0.7, 0.035, 0.012)
	_warning.emission_energy_multiplier = 1.1

func _box(label: String, p: Vector3, size: Vector3, material: Material) -> void:
	var item := MeshInstance3D.new()
	item.name = label
	item.position = p
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.material_override = material
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)

func _cylinder(label: String, p: Vector3, radius: float, height: float, material: Material, horizontal: bool = false) -> void:
	var item := MeshInstance3D.new()
	item.name = label
	item.position = p
	if horizontal:
		item.rotation_degrees.z = 90.0
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 8
	item.mesh = mesh
	item.material_override = material
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)

func _build_metro_cabinet() -> void:
	_box("CabinetBody", Vector3(0, 0.9, 0), Vector3(1.0, 1.8, 0.62), _body)
	_box("CabinetDoor", Vector3(0, 0.92, -0.326), Vector3(0.88, 1.62, 0.035), _edge)
	_box("CabinetScreen", Vector3(-0.2, 1.28, -0.35), Vector3(0.32, 0.24, 0.025), _screen)
	_box("CabinetWarning", Vector3(0.27, 1.28, -0.35), Vector3(0.12, 0.12, 0.025), _warning)
	for i in range(4):
		_box("CabinetVent_%02d" % i, Vector3(0.0, 0.65 - float(i) * 0.09, -0.35), Vector3(0.54, 0.025, 0.025), _body)
	_box("CabinetBase", Vector3(0, 0.08, 0), Vector3(1.08, 0.16, 0.68), _edge)
	# Hinges, service latch and a small call-key cluster finish the public-facing panel.
	for hinge_y in [0.34, 1.48]:
		_box("CabinetHinge_%s" % str(hinge_y), Vector3(-0.455, hinge_y, -0.35), Vector3(0.055, 0.16, 0.045), _body)
	_box("CabinetDoorLatch", Vector3(0.34, 0.94, -0.36), Vector3(0.055, 0.22, 0.045), _body)
	for key_index in range(3):
		_box("CabinetCallKey_%02d" % key_index, Vector3(-0.20 + float(key_index) * 0.13, 0.48, -0.36), Vector3(0.075, 0.055, 0.025), _warning if key_index == 0 else _edge)

func _build_medical_cart() -> void:
	_box("CartLowerShelf", Vector3(0, 0.42, 0), Vector3(1.05, 0.09, 0.62), _edge)
	_box("CartUpperTray", Vector3(0, 1.05, 0), Vector3(1.05, 0.08, 0.62), _edge)
	for x in [-0.46, 0.46]:
		for z in [-0.25, 0.25]:
			_cylinder("CartWheel_%s_%s" % [str(x), str(z)], Vector3(x, 0.18, z), 0.09, 0.08, _body, true)
			_box("CartCasterFork_%s_%s" % [str(x), str(z)], Vector3(x, 0.25, z), Vector3(0.045, 0.18, 0.12), _edge)
			_box("CartSupport_%s_%s" % [str(x), str(z)], Vector3(x, 0.68, z), Vector3(0.055, 0.95, 0.055), _body)
			if z > 0.0:
				_box("CartWheelBrake_%s" % str(x), Vector3(x, 0.29, z + 0.07), Vector3(0.13, 0.035, 0.07), _warning)
	_box("CartHandle", Vector3(0, 1.22, 0.28), Vector3(0.9, 0.06, 0.06), _body)
	_box("CartTrayAccent", Vector3(0, 1.1, -0.08), Vector3(0.4, 0.025, 0.22), _screen)
	# Small sealed supply containers and a shallow instrument dish dress the top tray.
	_cylinder("CartSupplyBottle_A", Vector3(-0.34, 1.23, -0.12), 0.075, 0.22, _screen)
	_cylinder("CartSupplyBottle_B", Vector3(-0.12, 1.20, -0.12), 0.055, 0.16, _edge)
	_box("CartInstrumentDish", Vector3(0.27, 1.16, -0.10), Vector3(0.28, 0.035, 0.20), _edge)
	# Compact bedside monitor: frame, glass, status trace and control keys.
	_box("CartMonitorMount", Vector3(0.0, 1.42, -0.22), Vector3(0.62, 0.48, 0.09), _body)
	_box("CartMonitorGlass", Vector3(0.0, 1.44, -0.274), Vector3(0.52, 0.34, 0.025), _screen)
	_box("CartMonitorTrace", Vector3(0.0, 1.43, -0.292), Vector3(0.38, 0.018, 0.012), _edge)
	for key_index in range(3):
		_box("CartMonitorKey_%02d" % key_index, Vector3(-0.18 + float(key_index) * 0.18, 1.19, -0.29), Vector3(0.09, 0.035, 0.025), _warning if key_index == 2 else _edge)
	# IV pole and suspended fluid bag make the cart read as hospital equipment.
	_cylinder("CartIVPole", Vector3(0.43, 1.72, 0.18), 0.025, 1.45, _edge)
	_box("CartIVCrossbar", Vector3(0.43, 2.45, 0.18), Vector3(0.42, 0.035, 0.035), _edge)
	_box("CartFluidBag", Vector3(0.43, 2.23, 0.18), Vector3(0.22, 0.30, 0.10), _screen)
	_cylinder("CartFluidTube", Vector3(0.43, 1.88, 0.18), 0.012, 0.42, _warning)
	# Small drawer fronts and pulls add a clearer medical storage silhouette.
	for drawer_index in range(2):
		var drawer_y := 0.72 + float(drawer_index) * 0.13
		_box("CartDrawer_%02d" % drawer_index, Vector3(0.0, drawer_y, -0.326), Vector3(0.72, 0.09, 0.025), _body)
		_box("CartDrawerPull_%02d" % drawer_index, Vector3(0.0, drawer_y, -0.347), Vector3(0.20, 0.018, 0.018), _edge)
	# Tray retaining lips, bottle collars and a compact waste container add clinical utility.
	for tray_side in [-1.0, 1.0]:
		_box("CartTrayRetainingLip_%s" % str(tray_side), Vector3(tray_side * 0.49, 1.13, 0.0), Vector3(0.035, 0.10, 0.58), _body)
	for bottle_x in [-0.34, -0.12]:
		_cylinder("CartBottleCollar_%s" % str(bottle_x), Vector3(bottle_x, 1.35, -0.12), 0.045, 0.045, _edge)
	_box("CartWasteBin", Vector3(-0.39, 0.58, 0.18), Vector3(0.28, 0.34, 0.30), _body)
	_box("CartWasteBinLid", Vector3(-0.39, 0.77, 0.18), Vector3(0.31, 0.045, 0.33), _warning)

func _build_city_generator() -> void:
	_box("GeneratorHousing", Vector3(0, 0.78, 0), Vector3(1.8, 1.45, 1.0), _body)
	_box("GeneratorTop", Vector3(0, 1.53, 0), Vector3(1.9, 0.12, 1.08), _edge)
	for i in range(6):
		_box("CoolingVent_%02d" % i, Vector3(-0.55 + float(i) * 0.22, 0.9, -0.515), Vector3(0.08, 0.55, 0.025), _edge)
	_box("GeneratorControl", Vector3(0.58, 1.13, -0.53), Vector3(0.32, 0.26, 0.035), _screen)
	_box("GeneratorWarning", Vector3(0.58, 0.77, -0.53), Vector3(0.16, 0.08, 0.035), _warning)
	_cylinder("Exhaust", Vector3(0.62, 1.83, 0.22), 0.1, 0.48, _edge)
	_box("GeneratorServicePanel", Vector3(-0.54, 1.16, -0.53), Vector3(0.42, 0.34, 0.035), _edge)
	for indicator_index in range(3):
		_box("GeneratorIndicator_%02d" % indicator_index, Vector3(-0.66 + float(indicator_index) * 0.12, 1.19, -0.555), Vector3(0.055, 0.055, 0.02), _screen if indicator_index != 1 else _warning)
	for pipe_index in range(2):
		_cylinder("GeneratorSidePipe_%02d" % pipe_index, Vector3(-0.82, 0.58 + float(pipe_index) * 0.30, 0.12), 0.055, 0.72, _edge, true)
	_box("GeneratorFooting", Vector3(0, 0.08, 0), Vector3(1.95, 0.16, 1.12), _edge)
	# Fuel service hardware and a protected side battery make the unit less box-like.
	_box("GeneratorFuelTank", Vector3(-0.55, 1.62, 0.30), Vector3(0.52, 0.28, 0.42), _body)
	_cylinder("GeneratorFuelCap", Vector3(-0.55, 1.78, 0.30), 0.085, 0.045, _edge)
	_box("GeneratorBatteryCase", Vector3(0.72, 0.54, 0.20), Vector3(0.30, 0.52, 0.48), _body)
	_box("GeneratorBatteryTerminalA", Vector3(0.64, 0.83, -0.02), Vector3(0.08, 0.06, 0.08), _warning)
	_box("GeneratorBatteryTerminalB", Vector3(0.80, 0.83, -0.02), Vector3(0.08, 0.06, 0.08), _screen)
	_box("GeneratorExhaustGuard", Vector3(0.62, 1.80, 0.22), Vector3(0.32, 0.06, 0.32), _body)
	# Service-side fasteners, isolation switch and vibration mounts improve scale cues.
	for fastener_index in range(4):
		var fastener_x := -0.72 + float(fastener_index % 2) * 0.34
		var fastener_y := 0.98 + float(fastener_index / 2) * 0.34
		_cylinder("GeneratorPanelFastener_%02d" % fastener_index, Vector3(fastener_x, fastener_y, -0.558), 0.025, 0.025, _edge)
	_box("GeneratorIsolationSwitch", Vector3(0.58, 0.48, -0.55), Vector3(0.16, 0.20, 0.045), _warning)
	for mount_x in [-0.72, 0.72]:
		for mount_z in [-0.36, 0.36]:
			_box("GeneratorVibrationMount_%s_%s" % [str(mount_x), str(mount_z)], Vector3(mount_x, 0.16, mount_z), Vector3(0.22, 0.12, 0.22), _body)

func _build_server_rack() -> void:
	_box("RackFrame", Vector3(0, 1.35, 0), Vector3(1.15, 2.7, 0.82), _body)
	for i in range(5):
		var y := 0.34 + float(i) * 0.48
		_box("ServerTray_%02d" % i, Vector3(0, y, -0.43), Vector3(1.02, 0.34, 0.08), _edge)
		for j in range(3):
			_box("ServerStatus_%02d_%02d" % [i, j], Vector3(-0.36 + float(j) * 0.14, y, -0.49), Vector3(0.055, 0.055, 0.025), _screen if (i + j) % 2 == 0 else _warning)
		for j in range(4):
			_box("ServerVent_%02d_%02d" % [i, j], Vector3(0.12 + float(j) * 0.12, y, -0.49), Vector3(0.035, 0.16, 0.02), _body)
	_box("RackTop", Vector3(0, 2.76, 0), Vector3(1.22, 0.12, 0.9), _edge)
	# Side rails, numbered unit markers and rear cable looms break up the flat rack silhouette.
	for side in [-1.0, 1.0]:
		_box("RackSideRail_%s" % str(side), Vector3(side * 0.59, 1.38, -0.02), Vector3(0.055, 2.55, 0.88), _edge)
		for unit_index in range(8):
			var marker_y := 0.38 + float(unit_index) * 0.29
			_box("RackUnitMarker_%s_%02d" % [str(side), unit_index], Vector3(side * 0.625, marker_y, -0.47), Vector3(0.025, 0.10, 0.025), _warning if unit_index % 3 == 0 else _screen)
	for cable_index in range(4):
		var cable_x := -0.30 + float(cable_index) * 0.20
		_cylinder("RackRearCable_%02d" % cable_index, Vector3(cable_x, 1.35, 0.46), 0.035, 2.35, _body)
	_box("RackRearPowerRail", Vector3(0.0, 1.36, 0.51), Vector3(0.92, 2.48, 0.08), _body)
	# Front service identity, latch handles and a dedicated power readout.
	_box("RackFrontReadoutFrame", Vector3(0.0, 2.46, -0.49), Vector3(0.48, 0.22, 0.035), _edge)
	_box("RackFrontReadoutGlass", Vector3(0.0, 2.46, -0.513), Vector3(0.36, 0.13, 0.018), _screen)
	_box("RackFrontPowerStatus", Vector3(0.0, 2.22, -0.49), Vector3(0.26, 0.045, 0.025), _warning)
	for side in [-1.0, 1.0]:
		_box("RackDoorLatch_%s" % str(side), Vector3(side * 0.49, 1.45, -0.49), Vector3(0.035, 0.62, 0.045), _edge)
	for vent_index in range(5):
		_box("RackLowerVent_%02d" % vent_index, Vector3(-0.30 + float(vent_index) * 0.15, 0.18, -0.49), Vector3(0.07, 0.025, 0.025), _edge)
	# Fine perforation rows, service feet and a cable-entry plate finish the rack casing.
	for row_index in range(4):
		for hole_index in range(8):
			_box("RackDoorPerforation_%02d_%02d" % [row_index, hole_index], Vector3(-0.28 + float(hole_index) * 0.08, 0.62 + float(row_index) * 0.075, -0.505), Vector3(0.025, 0.025, 0.012), _body)
	for foot_side in [-1.0, 1.0]:
		for foot_depth in [-0.30, 0.30]:
			_cylinder("RackLevelingFoot_%s_%s" % [str(foot_side), str(foot_depth)], Vector3(foot_side * 0.48, 0.08, foot_depth), 0.055, 0.16, _edge)
	_box("RackCableEntryPlate", Vector3(0.0, 0.22, 0.47), Vector3(0.72, 0.18, 0.06), _edge)
	# Numbered service tags and paired status strips make individual rack units readable.
	for tag_index in range(5):
		var tag_y := 0.48 + float(tag_index) * 0.48
		_box("RackUnitServiceTag_%02d" % tag_index, Vector3(0.43, tag_y, -0.505), Vector3(0.10, 0.075, 0.022), _warning if tag_index == 4 else _edge)
		_box("RackUnitActivityStrip_%02d" % tag_index, Vector3(-0.43, tag_y, -0.505), Vector3(0.045, 0.20, 0.022), _screen)
	for port_index in range(4):
		_box("RackCablePort_%02d" % port_index, Vector3(-0.27 + float(port_index) * 0.18, 0.22, 0.505), Vector3(0.09, 0.07, 0.018), _screen)


func _build_wrecked_vehicle() -> void:
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.055, 0.13, 0.17, 0.62)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.22
	_box("VehicleChassis", Vector3(0, 0.58, 0), Vector3(2.0, 0.58, 3.65), _body)
	_box("VehicleHood", Vector3(0, 0.96, -1.12), Vector3(1.95, 0.18, 1.28), _edge)
	_box("VehicleRoof", Vector3(0, 1.55, 0.42), Vector3(1.58, 0.16, 1.72), _body)
	_box("VehicleWindshield", Vector3(0, 1.28, -0.48), Vector3(1.52, 0.55, 0.055), glass)
	_box("VehicleRearWindow", Vector3(0, 1.28, 1.3), Vector3(1.48, 0.48, 0.055), glass)
	# Interior silhouettes remain visible through the damaged glazing and give the wreck a lived-in cabin.
	_box("VehicleDashboard", Vector3(0, 1.04, -0.38), Vector3(1.62, 0.22, 0.48), _body)
	_box("VehicleInstrumentCluster", Vector3(-0.48, 1.20, -0.52), Vector3(0.48, 0.12, 0.08), _screen)
	_box("VehicleCenterDisplay", Vector3(0.18, 1.20, -0.52), Vector3(0.32, 0.16, 0.07), _warning)
	_box("VehicleGlovebox", Vector3(0.55, 0.91, -0.35), Vector3(0.42, 0.13, 0.30), _edge)
	_box("VehicleFrontSeatBaseLeft", Vector3(-0.48, 0.83, 0.48), Vector3(0.62, 0.18, 0.72), _edge)
	_box("VehicleFrontSeatBackLeft", Vector3(-0.48, 1.20, 0.78), Vector3(0.62, 0.72, 0.18), _body)
	_box("VehicleFrontSeatBaseRight", Vector3(0.48, 0.83, 0.48), Vector3(0.62, 0.18, 0.72), _edge)
	_box("VehicleFrontSeatBackRight", Vector3(0.48, 1.20, 0.78), Vector3(0.62, 0.72, 0.18), _body)
	_box("VehicleRearBenchBase", Vector3(0, 0.82, 1.18), Vector3(1.28, 0.18, 0.42), _edge)
	_box("VehicleRearBenchBack", Vector3(0, 1.12, 1.42), Vector3(1.28, 0.48, 0.14), _body)
	_cylinder("VehicleSteeringColumn", Vector3(-0.50, 1.12, -0.48), 0.045, 0.34, _edge, true)
	_box("VehicleSteeringWheel", Vector3(-0.50, 1.28, -0.60), Vector3(0.42, 0.045, 0.045), _edge)
	_box("VehicleSteeringSpoke", Vector3(-0.50, 1.25, -0.60), Vector3(0.045, 0.22, 0.045), _edge)
	_box("VehicleGearConsole", Vector3(0.05, 0.91, 0.18), Vector3(0.22, 0.28, 0.42), _body)
	_cylinder("VehicleGearShift", Vector3(0.05, 1.12, 0.12), 0.035, 0.22, _edge)
	_box("VehicleBrokenDoor", Vector3(-1.01, 0.86, 0.35), Vector3(0.07, 0.82, 1.15), _edge)
	_box("VehicleTailLight", Vector3(0.72, 0.7, 1.84), Vector3(0.28, 0.16, 0.06), _warning)
	for x in [-0.98, 0.98]:
		for z in [-1.18, 1.18]:
			_cylinder("VehicleWheel_%s_%s" % [str(x), str(z)], Vector3(x, 0.42, z), 0.39, 0.2, _body, true)
	# Front fascia, damaged side glazing and small collision details make the wreck read clearly from multiple angles.
	_box("VehicleFrontGrille", Vector3(0, 0.68, -1.84), Vector3(0.78, 0.20, 0.045), _body)
	for headlight_x in [-0.72, 0.72]:
		_box("VehicleHeadlight_%s" % str(headlight_x), Vector3(headlight_x, 0.78, -1.86), Vector3(0.32, 0.18, 0.055), _warning)
		_box("VehicleMirrorStem_%s" % str(headlight_x), Vector3(headlight_x * 1.04, 1.10, -0.36), Vector3(0.055, 0.055, 0.30), _edge)
		_box("VehicleMirror_%s" % str(headlight_x), Vector3(headlight_x * 1.10, 1.13, -0.50), Vector3(0.18, 0.12, 0.10), _body)
	# Side windows and a missing pane on the damaged door.
	for side in [-1.0, 1.0]:
		_box("VehicleSideGlass_%s" % str(side), Vector3(side * 0.82, 1.28, 0.38), Vector3(0.045, 0.42, 0.78), glass)
		_box("VehicleDoorHandle_%s" % str(side), Vector3(side * 1.045, 0.96, 0.72), Vector3(0.035, 0.045, 0.22), _edge)
		_cylinder("VehicleHub_%s" % str(side), Vector3(side * 1.095, 0.42, -1.18), 0.15, 0.035, _edge, true)
		_cylinder("VehicleHubRear_%s" % str(side), Vector3(side * 1.095, 0.42, 1.18), 0.15, 0.035, _edge, true)
	_box("VehicleBumper", Vector3(0, 0.4, 1.92), Vector3(2.0, 0.18, 0.16), _edge)
	# Torn upholstery seams and cabin floor ribs remain subtle through the broken windows.
	for seat_side in [-1.0, 1.0]:
		_box("VehicleSeatSeam_%s" % str(seat_side), Vector3(seat_side * 0.48, 1.20, 0.685), Vector3(0.035, 0.56, 0.025), _edge)
		_box("VehicleFloorRib_%s" % str(seat_side), Vector3(seat_side * 0.62, 0.72, 0.05), Vector3(0.045, 0.035, 1.12), _body)
	_box("VehicleBrokenDashboardPanel", Vector3(0.40, 1.17, -0.58), Vector3(0.24, 0.055, 0.035), _warning)
	_box("VehicleLooseInteriorTrim", Vector3(-0.76, 0.92, 0.22), Vector3(0.035, 0.48, 0.58), _body)

func _build_memory_pylon() -> void:
	_box("PylonBase", Vector3(0, 0.12, 0), Vector3(1.35, 0.24, 1.35), _edge)
	_box("PylonCore", Vector3(0, 1.7, 0), Vector3(0.72, 3.0, 0.72), _body)
	_box("PylonFrontSignal", Vector3(0, 1.7, -0.38), Vector3(0.13, 2.4, 0.035), _screen)
	_box("PylonSideSignal", Vector3(0.38, 1.7, 0), Vector3(0.035, 2.4, 0.13), _warning)
	_box("PylonCap", Vector3(0, 3.28, 0), Vector3(1.0, 0.18, 1.0), _edge)
	for band_index in range(3):
		var band_y := 0.72 + float(band_index) * 0.78
		_box("PylonBandFront_%02d" % band_index, Vector3(0, band_y, -0.39), Vector3(0.86, 0.045, 0.035), _screen)
		_box("PylonBandSide_%02d" % band_index, Vector3(0.39, band_y, 0), Vector3(0.035, 0.045, 0.86), _warning)
	_box("PylonFootSignal", Vector3(0, 0.27, -0.70), Vector3(0.58, 0.08, 0.025), _screen)
	_box("PylonTopSignal", Vector3(0, 3.05, -0.70), Vector3(0.58, 0.08, 0.025), _warning)
	# Four inset corner lights and narrow fins give the archive pylons a stronger silhouette.
	for corner in range(4):
		var angle := TAU * float(corner) / 4.0
		var corner_position := Vector3(cos(angle) * 0.48, 0.34, sin(angle) * 0.48)
		_box("PylonCornerLight_%02d" % corner, corner_position, Vector3(0.12, 0.10, 0.12), _screen if corner % 2 == 0 else _warning)
		var fin_position := Vector3(cos(angle) * 0.50, 1.75, sin(angle) * 0.50)
		_box("PylonVerticalFin_%02d" % corner, fin_position, Vector3(0.07, 2.45, 0.07), _edge)
	_box("PylonBaseSignalFront", Vector3(0.0, 0.31, -0.53), Vector3(1.05, 0.035, 0.035), _screen)
	_box("PylonBaseSignalRear", Vector3(0.0, 0.31, 0.53), Vector3(1.05, 0.035, 0.035), _screen)
	_box("PylonBaseSignalLeft", Vector3(-0.53, 0.31, 0.0), Vector3(0.035, 0.035, 1.05), _screen)
	_box("PylonBaseSignalRight", Vector3(0.53, 0.31, 0.0), Vector3(0.035, 0.035, 1.05), _screen)
	# Exposed corner conduits and anchor plates reinforce the engineered archive structure.
	for corner in range(4):
		var angle := TAU * float(corner) / 4.0
		var conduit_position := Vector3(cos(angle) * 0.57, 1.72, sin(angle) * 0.57)
		_cylinder("PylonCornerConduit_%02d" % corner, conduit_position, 0.025, 2.55, _edge)
		var anchor_position := Vector3(cos(angle) * 0.58, 0.20, sin(angle) * 0.58)
		_box("PylonAnchorPlate_%02d" % corner, anchor_position, Vector3(0.20, 0.08, 0.20), _trim_material if _trim_material != null else _edge)
