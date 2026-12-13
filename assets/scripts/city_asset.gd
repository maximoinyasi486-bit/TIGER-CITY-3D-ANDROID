@tool
extends Node3D
## Reusable original TIGER CITY 3D prop/building asset generator.
## Each .tscn wrapper selects one model through the exported asset_kind.
@export_enum("hospital", "school", "police", "fire_station", "water_tower", "sewage_plant", "wind_turbine", "container_crane", "excavator", "bus_stop", "park_fountain", "power_transformer") var asset_kind := "hospital":
	set(value):
		asset_kind = value
		if is_inside_tree():
			_rebuild()

var animated_rotor: Node3D
var animated_fountain: Node3D
var animated_crane_trolley: Node3D
var animated_crane_hook: Node3D
var animated_excavator_boom: Node3D
var animation_clock := 0.0

func _ready() -> void:
	_rebuild()

func _process(delta: float) -> void:
	animation_clock += delta
	if is_instance_valid(animated_rotor):
		animated_rotor.rotation.z += delta * 1.45
	if is_instance_valid(animated_fountain):
		animated_fountain.position.y = 2.0 + sin(animation_clock * 3.2) * 0.16
		animated_fountain.scale = Vector3.ONE * (0.82 + 0.18 * sin(animation_clock * 3.2))
	if is_instance_valid(animated_crane_trolley):
		animated_crane_trolley.position.x = sin(animation_clock * 0.32) * 2.6
	if is_instance_valid(animated_crane_hook):
		animated_crane_hook.position.y = -3.5 + sin(animation_clock * 0.7) * 0.65
	if is_instance_valid(animated_excavator_boom):
		animated_excavator_boom.rotation.z = -0.42 + sin(animation_clock * 0.55) * 0.12

func _rebuild() -> void:
	animated_rotor = null
	animated_fountain = null
	animated_crane_trolley = null
	animated_crane_hook = null
	animated_excavator_boom = null
	for child in get_children():
		remove_child(child)
		child.queue_free()
	match asset_kind:
		"hospital": _build_hospital()
		"school": _build_school()
		"police": _build_police()
		"fire_station": _build_fire_station()
		"water_tower": _build_water_tower()
		"sewage_plant": _build_sewage()
		"wind_turbine": _build_wind_turbine()
		"container_crane": _build_crane()
		"excavator": _build_excavator()
		"bus_stop": _build_bus_stop()
		"park_fountain": _build_fountain()
		"power_transformer": _build_transformer()

var texture_cache: Dictionary = {}

func _mat(color: Color, metallic := 0.0, roughness := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(1.25, 1.25, 1.25)
	if roughness > 0.62 and metallic < 0.2:
		var key := color.to_html(false)
		if not texture_cache.has(key):
			var noise := FastNoiseLite.new()
			noise.seed = absi(hash(key)) % 100000
			noise.frequency = 0.12
			noise.fractal_octaves = 3
			var pixels := Image.create(96, 96, false, Image.FORMAT_RGBA8)
			for y in 96:
				for x in 96:
					var n := noise.get_noise_2d(float(x), float(y))
					var grain := clampf(0.88 + n * 0.16 + float((x * 13 + y * 7) % 11) * 0.003, 0.68, 1.08)
					pixels.set_pixel(x, y, Color(grain, grain, grain, 1.0))
			texture_cache[key] = ImageTexture.create_from_image(pixels)
		m.albedo_texture = texture_cache[key]
	return m

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	var m := BoxMesh.new()
	m.size = size
	n.mesh = m
	n.position = pos
	n.material_override = _mat(color)
	add_child(n)
	return n

func _cyl(label: String, pos: Vector3, radius: float, height: float, color: Color, sides := 16) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = height
	m.radial_segments = sides
	n.mesh = m
	n.position = pos
	n.material_override = _mat(color, 0.15, 0.55)
	add_child(n)
	return n

func _sphere(label: String, pos: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	n.mesh = m
	n.position = pos
	n.material_override = _mat(color)
	add_child(n)
	return n

func _build_hospital() -> void:
	_box("MainHospital", Vector3(0, 2.0, 0), Vector3(10, 4, 7), Color(0.83,0.86,0.85))
	_box("Roof", Vector3(0,4.15,0), Vector3(10.3,0.3,7.3), Color(0.24,0.34,0.42))
	_box("EmergencyWing", Vector3(0,1.5,4.0), Vector3(5,3,1.2), Color(0.9,0.9,0.86))
	_box("RedCrossVertical", Vector3(0,3.0,4.64), Vector3(0.55,1.6,0.12), Color(0.85,0.08,0.08))
	_box("RedCrossHorizontal", Vector3(0,3.0,4.65), Vector3(1.6,0.55,0.13), Color(0.85,0.08,0.08))
	for x in [-3.5,-1.8,1.8,3.5]:
		_box("Window", Vector3(x,2.3,3.57), Vector3(0.9,1.25,0.08), Color(0.18,0.55,0.72))
	_box("Entrance", Vector3(0,1.0,3.62), Vector3(1.4,2,0.12), Color(0.28,0.32,0.34))

func _build_school() -> void:
	_box("SchoolBlock", Vector3(0,1.8,0), Vector3(10,3.6,6), Color(0.86,0.72,0.46))
	_box("Roof", Vector3(0,3.75,0), Vector3(10.4,0.35,6.4), Color(0.55,0.19,0.13))
	for x in [-3.5,-1.2,1.2,3.5]:
		_box("ClassroomWindow", Vector3(x,2.1,3.06), Vector3(1.1,1.2,0.08), Color(0.18,0.52,0.72))
	_box("SchoolSign", Vector3(0,3.0,3.14), Vector3(2.4,0.55,0.12), Color(0.95,0.88,0.25))
	_box("FlagPole", Vector3(-4.4,5.0,-2.2), Vector3(0.12,3,0.12), Color(0.65,0.68,0.7))
	_box("Flag", Vector3(-3.9,6.0,-2.2), Vector3(0.9,0.5,0.06), Color(0.1,0.55,0.25))

func _build_police() -> void:
	_box("Station", Vector3(0,1.7,0), Vector3(8,3.4,6), Color(0.75,0.79,0.83))
	_box("BlueRoof", Vector3(0,3.55,0), Vector3(8.3,0.3,6.3), Color(0.08,0.2,0.42))
	_box("BadgePanel", Vector3(0,2.7,3.08), Vector3(2.0,0.8,0.1), Color(0.95,0.72,0.08))
	_box("Door", Vector3(0,1.0,3.1), Vector3(1.2,2,0.1), Color(0.12,0.23,0.35))
	for x in [-2.6,2.6]:
		_box("Window", Vector3(x,2.0,3.08), Vector3(1.0,1.1,0.1), Color(0.2,0.52,0.7))

func _build_fire_station() -> void:
	_box("FireStation", Vector3(0,1.8,0), Vector3(9,3.6,6), Color(0.82,0.78,0.68))
	_box("RedRoof", Vector3(0,3.7,0), Vector3(9.3,0.3,6.3), Color(0.72,0.08,0.06))
	_box("GarageDoor", Vector3(-2.0,1.3,3.08), Vector3(3.4,2.5,0.12), Color(0.68,0.7,0.72))
	_box("EntranceDoor", Vector3(3.0,1.0,3.08), Vector3(1.3,2,0.12), Color(0.7,0.08,0.05))
	_box("AlarmBeacon", Vector3(0,4.4,-1.8), Vector3(0.7,0.35,0.7), Color(1.0,0.12,0.04))

func _build_water_tower() -> void:
	for x in [-1.6,1.6]:
		for z in [-1.6,1.6]:
			_cyl("SupportLeg", Vector3(x,3.0,z), 0.16, 6.0, Color(0.48,0.5,0.52), 10)
	_cyl("Tank", Vector3(0,6.5,0), 2.0, 2.5, Color(0.12,0.42,0.72), 24)
	_cyl("TankRoof", Vector3(0,7.8,0), 1.7, 0.25, Color(0.08,0.28,0.5), 24)
	_cyl("WaterPipe", Vector3(0,1.2,1.8), 0.12, 2.4, Color(0.2,0.55,0.75), 12)

func _build_sewage() -> void:
	_box("TreatmentBase", Vector3(0,0.3,0), Vector3(12,0.6,9), Color(0.48,0.5,0.48))
	for x in [-3.5,0,3.5]:
		_cyl("ClarifierTank", Vector3(x,1.0,0), 1.45, 1.0, Color(0.48,0.63,0.65), 24)
		_cyl("WaterSurface", Vector3(x,1.55,0), 1.3, 0.08, Color(0.18,0.48,0.58), 24)
		_cyl("CenterBridge", Vector3(x,1.75,0), 0.08, 0.5, Color(0.75,0.76,0.72), 8)
	_box("ControlBuilding", Vector3(0,1.3,-3.2), Vector3(3,2.0,1.8), Color(0.75,0.76,0.7))
	_box("Pipe", Vector3(0,0.75,4.4), Vector3(8,0.35,0.35), Color(0.32,0.36,0.38))

func _build_wind_turbine() -> void:
	_cyl("Tower", Vector3(0,5,0), 0.28, 10, Color(0.82,0.84,0.85), 16)
	_cyl("TowerBase", Vector3(0,0.35,0), 0.48, 0.7, Color(0.42,0.45,0.47), 16)
	var rotor := Node3D.new()
	rotor.name = "AnimatedRotor"
	rotor.position = Vector3(0,9.8,0)
	add_child(rotor)
	_sphere("Hub", Vector3.ZERO, 0.42, Color(0.78,0.8,0.82))
	for angle in [0.0,2.094,4.188]:
		var blade := _box("RotorBlade", Vector3(sin(angle)*2.1,cos(angle)*2.1,0), Vector3(0.22,4.2,0.22), Color(0.92,0.93,0.91))
		blade.rotation.y = angle
		_sphere("BladeTip", Vector3(sin(angle)*4.05,cos(angle)*4.05,0), 0.12, Color(0.95,0.96,0.93))
	animated_rotor = rotor

func _build_crane() -> void:
	for x in [-4.0,4.0]:
		_box("CraneLeg", Vector3(x,4,0), Vector3(0.45,8,0.5), Color(0.92,0.58,0.08))
	_box("TopBeam", Vector3(0,8,0), Vector3(9,0.55,0.6), Color(0.95,0.62,0.08))
	_box("CrossBrace", Vector3(0,4.0,0), Vector3(7.5,0.22,0.25), Color(0.18,0.2,0.22))
	var trolley := Node3D.new()
	trolley.name = "AnimatedTrolley"
	trolley.position = Vector3(1.8,7.5,0)
	add_child(trolley)
	_box_under(trolley, "TrolleyBody", Vector3(1.0,0.7,0.8), Vector3.ZERO, Color(0.22,0.24,0.25))
	_cyl_under(trolley, "Cable", Vector3(0,-1.8,0), 0.045, 3.0, Color(0.15,0.15,0.15), 8)
	var hook := Node3D.new()
	hook.name = "AnimatedHook"
	hook.position = Vector3(0,-3.5,0)
	trolley.add_child(hook)
	_box_under(hook, "Hook", Vector3(0.35,0.45,0.35), Vector3.ZERO, Color(0.35,0.36,0.38))
	animated_crane_trolley = trolley
	animated_crane_hook = hook

func _build_excavator() -> void:
	_box("Tracks", Vector3(0,0.55,0), Vector3(4.2,0.7,2.0), Color(0.18,0.2,0.21))
	_box("TrackLeft", Vector3(0,0.55,-1.12), Vector3(4.3,0.55,0.25), Color(0.28,0.3,0.31))
	_box("TrackRight", Vector3(0,0.55,1.12), Vector3(4.3,0.55,0.25), Color(0.28,0.3,0.31))
	_box("Cab", Vector3(-0.5,1.8,0), Vector3(1.5,1.8,1.5), Color(0.18,0.42,0.68))
	_box("Engine", Vector3(1.1,1.35,0), Vector3(1.5,1.0,1.7), Color(0.92,0.62,0.06))
	var boom_pivot := Node3D.new()
	boom_pivot.name = "AnimatedBoom"
	boom_pivot.position = Vector3(1.1,1.8,0)
	add_child(boom_pivot)
	_box_under(boom_pivot, "MainBoom", Vector3(2.5,0.28,0.35), Vector3(1.0,0.45,0), Color(0.94,0.64,0.08))
	_box_under(boom_pivot, "DipperArm", Vector3(0.8,0.55,0.75), Vector3(2.2,-0.75,0), Color(0.34,0.35,0.36))
	animated_excavator_boom = boom_pivot

func _build_bus_stop() -> void:
	_box("Platform", Vector3(0,0.12,0), Vector3(5,0.24,2), Color(0.56,0.57,0.54))
	for x in [-2.0,2.0]:
		_box("ShelterPost", Vector3(x,1.4,0), Vector3(0.12,2.8,0.12), Color(0.2,0.25,0.28))
	_box("ShelterRoof", Vector3(0,2.85,0), Vector3(4.5,0.2,1.8), Color(0.12,0.35,0.52))
	_box("Bench", Vector3(0,0.65,-0.45), Vector3(2.2,0.15,0.45), Color(0.42,0.25,0.12))
	_box("StopSign", Vector3(-1.7,2.0,0.2), Vector3(0.65,0.8,0.12), Color(0.95,0.78,0.08))

func _build_fountain() -> void:
	_cyl("Basin", Vector3(0,0.35,0), 3.0, 0.7, Color(0.55,0.59,0.6), 32)
	_cyl("Water", Vector3(0,0.72,0), 2.65, 0.08, Color(0.12,0.48,0.72), 32)
	_cyl("CenterColumn", Vector3(0,1.3,0), 0.28, 1.2, Color(0.75,0.77,0.78), 16)
	var jet := _sphere("WaterJet", Vector3(0,2.0,0), 0.25, Color(0.35,0.72,0.9))
	jet.material_override = _mat(Color(0.35,0.72,0.9), 0.25, 0.16)
	animated_fountain = jet

func _build_transformer() -> void:
	_box("ConcretePad", Vector3(0,0.15,0), Vector3(4.5,0.3,3.5), Color(0.48,0.49,0.48))
	_box("TransformerBody", Vector3(0,1.5,0), Vector3(2.3,2.5,1.8), Color(0.48,0.55,0.48))
	for x in [-0.8,-0.25,0.25,0.8]:
		_cyl("CoolingFin", Vector3(x,1.5,1.0), 0.09, 2.0, Color(0.3,0.34,0.32), 8)
	for x in [-1.5,1.5]:
		_cyl("Insulator", Vector3(x,3.0,0), 0.12, 0.8, Color(0.82,0.78,0.55), 10)

func _box_under(parent: Node3D, label: String, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color)
	parent.add_child(node)
	return node

func _cyl_under(parent: Node3D, label: String, at: Vector3, radius: float, height: float, color: Color, sides := 16) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color, 0.15, 0.55)
	parent.add_child(node)
	return node
