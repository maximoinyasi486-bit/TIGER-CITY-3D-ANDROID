extends Node
## Adds a detailed working waterfront to the maritime catalogue using mobile-friendly batched materials.

var _enhanced_nodes: Dictionary = {}

func _enter_tree() -> void:
	# Connect before _ready(): nodes can be added during the same tree-entry
	# pass that creates this enhancer (notably in SceneTree/headless startup).
	var scene_tree := get_tree()
	if scene_tree != null and not scene_tree.node_added.is_connected(_on_node_added):
		scene_tree.node_added.connect(_on_node_added)

func _on_node_added(node: Node) -> void:
	if not node is Node3D:
		return
	# Most nodes are not port roots. Filter synchronously to avoid queuing a
	# deferred lookup for every terrain, road, vehicle and imported mesh node.
	var candidate_name := str(node.name).to_lower()
	var may_be_port := candidate_name == "harbor" or candidate_name.begins_with("port_") or candidate_name.begins_with("port ") or node.has_meta("port_kind") or node.has_meta("building_kind")
	if not may_be_port:
		return
	# Pass a stable ID through deferred dispatch; Godot 4.4 can fail to marshal
	# a typed Node3D signal argument back through Variant as an Object.
	call_deferred("_try_enhance_port", node.get_instance_id())

func _try_enhance_port(instance_id: int) -> void:
	var candidate: Object = instance_from_id(instance_id)
	if not is_instance_valid(candidate) or not candidate is Node3D:
		return
	if not (candidate as Node3D).is_inside_tree():
		return
	var node := candidate as Node3D
	if _enhanced_nodes.has(instance_id):
		return
	var kind := str(node.get_meta("port_kind", ""))
	if kind.is_empty() and node.name == "Harbor":
		kind = "harbor"
	if kind.is_empty() and node.has_meta("building_kind"):
		var building_kind := str(node.get_meta("building_kind", ""))
		if building_kind.begins_with("port_"):
			kind = building_kind
	if kind.is_empty():
		return
	build_port_facility(node, kind)

func build_port_facility(root: Node3D, kind: String) -> void:
	if _enhanced_nodes.has(root.get_instance_id()):
		return
	_enhanced_nodes[root.get_instance_id()] = true
	root.set_meta("port_visual_upgrade", "waterfront_detail_v2")
	var concrete := _mat(Color(0.43, 0.47, 0.47), 0.04, 0.88)
	var asphalt := _mat(Color(0.20, 0.23, 0.24), 0.0, 0.94)
	var steel := _mat(Color(0.16, 0.21, 0.24), 0.82, 0.3)
	var safety := _mat(Color(0.96, 0.57, 0.10), 0.18, 0.48)
	var rubber := _mat(Color(0.045, 0.055, 0.06), 0.0, 0.96)
	var glass := _mat(Color(0.045, 0.22, 0.31), 0.62, 0.16)
	if kind == "harbor":
		# Extended reinforced quay, apron and ship berth; the water remains open around the vessel.
		_box(root, Vector3(24.0, 0.48, 9.0), Vector3(0, 0.18, 3.8), concrete)
		_box(root, Vector3(22.8, 0.045, 7.9), Vector3(0, 0.45, 3.8), asphalt)
		_box(root, Vector3(15.0, 0.16, 11.0), Vector3(0, -0.12, 13.0), _mat(Color(0.018, 0.18, 0.27), 0.22, 0.14))
		# Edge coping, rubber fenders and mooring bollards.
		for x in range(-10, 11, 2):
			_box(root, Vector3(0.14, 0.22, 0.24), Vector3(float(x), 0.52, 8.1), steel)
		for x in [-10.0, -5.0, 0.0, 5.0, 10.0]:
			_cylinder(root, 0.18, 0.30, Vector3(x, 0.66, 7.65), steel)
			_box(root, Vector3(0.36, 0.95, 0.30), Vector3(x, 0.88, 8.0), rubber)
		_add_gantry_crane(root, Vector3(0.0, 0.0, 3.0), 18.0, 9.0, steel, safety, rubber)
		_add_container_stack(root, Vector3(-7.0, 0.0, -1.0), 3, 2)
		_add_container_stack(root, Vector3(7.0, 0.0, -1.0), 3, 2)
		# Mast lights and high-visibility quay edge.
		for x in [-10.5, 10.5]:
			_box(root, Vector3(0.12, 5.8, 0.12), Vector3(x, 3.1, 5.2), steel)
			_box(root, Vector3(0.85, 0.12, 0.12), Vector3(x, 5.95, 5.2), safety)
		root.set_meta("port_berth_width_m", 15.0)
		root.set_meta("port_crane_count", 1)
	elif kind == "port_container_terminal":
		_box(root, Vector3(18.0, 0.18, 14.0), Vector3(0, 0.40, -1.0), asphalt)
		_add_gantry_crane(root, Vector3(0.0, 0.0, 1.0), 16.0, 8.2, steel, safety, rubber)
		_add_container_stack(root, Vector3(-5.5, 0.0, -4.5), 3, 2)
		_add_container_stack(root, Vector3(5.5, 0.0, -4.5), 3, 2)
		for lane in [-4.0, 0.0, 4.0]:
			_box(root, Vector3(0.10, 0.025, 11.0), Vector3(lane, 0.51, 0.0), safety)
	elif kind == "port_passenger_terminal":
		_box(root, Vector3(17.0, 0.16, 12.0), Vector3(0, 0.38, -1.0), asphalt)
		_box(root, Vector3(12.0, 0.16, 4.0), Vector3(0, 3.2, -1.5), steel)
		for x in range(-5, 6, 2):
			_box(root, Vector3(0.12, 3.0, 0.12), Vector3(float(x), 1.8, -1.5), steel)
		for gate in range(5):
			_box(root, Vector3(1.2, 1.45, 0.12), Vector3(-4.8 + float(gate) * 2.4, 1.1, 3.2), glass)
		for mullion in range(10):
			_box(root, Vector3(0.045, 1.55, 0.10), Vector3(-5.4 + float(mullion) * 1.2, 1.1, 3.28), steel)
		for bollard_x in [-5.0, -3.0, 3.0, 5.0]:
			_cylinder(root, 0.13, 0.82, Vector3(bollard_x, 0.82, 5.4), safety)
		_box(root, Vector3(12.0, 0.12, 0.24), Vector3(0, 0.56, 4.8), safety)
	elif kind == "port_shipyard":
		_box(root, Vector3(19.0, 0.18, 15.0), Vector3(0, 0.40, -1.0), asphalt)
		_add_gantry_crane(root, Vector3(0.0, 0.0, 1.5), 17.0, 10.0, steel, safety, rubber)
		# Dry-dock service rails and keel support blocks.
		for x in [-3.0, 3.0]:
			_box(root, Vector3(0.18, 0.20, 12.0), Vector3(x, 0.62, -1.0), steel)
		for z in range(-5, 5, 2):
			_box(root, Vector3(6.2, 0.34, 0.38), Vector3(0, 0.72, float(z)), concrete)
	elif kind in ["port_customs", "port_fish_market", "port_coast_guard", "port_lighthouse"]:
		_box(root, Vector3(13.0, 0.14, 10.0), Vector3(0, 0.38, -1.0), asphalt)
		for x in [-5.5, 5.5]:
			_cylinder(root, 0.12, 1.1, Vector3(x, 0.98, 3.2), steel)
		_box(root, Vector3(0.18, 0.045, 9.0), Vector3(-5.8, 0.49, -1.0), safety)
		_box(root, Vector3(0.18, 0.045, 9.0), Vector3(5.8, 0.49, -1.0), safety)
	# Add drainage grates and realistic loading-bay bumpers to all facilities.
	for index in range(7):
		_box(root, Vector3(0.75, 0.035, 0.09), Vector3(-2.7 + float(index) * 0.9, 0.49, 3.15), steel)
	for x in [-2.1, 2.1]:
		_box(root, Vector3(0.22, 0.62, 0.18), Vector3(x, 0.78, 2.72), rubber)
	root.set_meta("port_visual_meshes", _count_meshes(root))

func _add_gantry_crane(root: Node3D, center: Vector3, span: float, height: float, steel: Material, safety: Material, rubber: Material) -> void:
	var leg_x := span * 0.46
	for x in [-leg_x, leg_x]:
		_box(root, Vector3(0.42, height, 0.48), center + Vector3(x, height * 0.5 + 0.55, 0), steel)
		_box(root, Vector3(1.15, 0.28, 1.25), center + Vector3(x, 0.70, 0), safety)
		_box(root, Vector3(0.95, 0.18, 1.0), center + Vector3(x, 0.92, 0), steel)
	_box(root, Vector3(span, 0.62, 0.58), center + Vector3(0, height + 0.55, 0), safety)
	_box(root, Vector3(span * 0.82, 0.16, 0.22), center + Vector3(0, height + 0.92, 0), steel)
	_box(root, Vector3(1.5, 0.78, 1.15), center + Vector3(0, height + 0.02, 0), steel)
	_box(root, Vector3(0.16, 2.6, 0.16), center + Vector3(0, height - 1.1, 0), steel)
	_box(root, Vector3(0.10, 2.2, 0.10), center + Vector3(0, height - 2.4, 0), safety)
	for wheel_x in [-leg_x, leg_x]:
		for wheel_z in [-0.42, 0.42]:
			_cylinder(root, 0.24, 0.16, center + Vector3(wheel_x, 0.46, wheel_z), rubber)

func _add_container_stack(root: Node3D, center: Vector3, columns: int, rows: int) -> void:
	var paints := [
		Color(0.70, 0.19, 0.12), Color(0.10, 0.31, 0.46),
		Color(0.78, 0.48, 0.12), Color(0.17, 0.39, 0.27)
	]
	for row in rows:
		for column in columns:
			var paint: Color = paints[(row * columns + column) % paints.size()]
			var x := center.x + (float(column) - float(columns - 1) * 0.5) * 2.1
			var y := 0.66 + float(row) * 1.38
			var z := center.z + float(row % 2) * 0.32
			_box(root, Vector3(1.95, 1.30, 1.72), Vector3(x, y, z), _mat(paint, 0.42, 0.64))
			# Corrugation ribs and corner castings make each freight box legible at distance.
			for rib in range(7):
				_box(root, Vector3(0.035, 1.18, 1.76), Vector3(x - 0.84 + float(rib) * 0.28, y, z), _mat(paint.lightened(0.12), 0.48, 0.56))
			for corner_x in [-0.88, 0.88]:
				for corner_z in [-0.78, 0.78]:
					_box(root, Vector3(0.10, 1.34, 0.10), Vector3(x + corner_x, y, z + corner_z), _mat(Color(0.78, 0.79, 0.75), 0.76, 0.42))

func _box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _cylinder(parent: Node3D, radius: float, height: float, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	material.uv1_triplanar = true
	material.uv1_scale = Vector3(1.2, 1.2, 1.2)
	return material

func _count_meshes(node: Node) -> int:
	var total := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		total += _count_meshes(child)
	return total
