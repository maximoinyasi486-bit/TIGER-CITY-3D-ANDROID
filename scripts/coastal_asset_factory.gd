extends RefCounted
## Deterministic coastal layout for TIGER CITY 3D. Landmark and vegetation
## pieces remain procedural; the pier and buoy use the source Coastal_Area models.

const CoastalAssetLibrary = preload("res://scripts/coastal_asset_library.gd")
const PIER_X := 168.0
const PIER_EXTENT := 20.0
const BUOY_X := 174.0
const BUOY_EXTENT := 1.2
const OCEAN_SURFACE_Y := -0.105

static func create_coastal_set(coastline_at_x: Callable) -> Node3D:
	var root := Node3D.new()
	root.name = "CoastalAssetSet_Phase1"
	var sand := _mat(Color(0.82, 0.70, 0.49), 0.92)
	var white := _mat(Color(0.88, 0.89, 0.84), 0.72)
	var red := _mat(Color(0.72, 0.16, 0.12), 0.68)
	var dark := _mat(Color(0.12, 0.16, 0.18), 0.8)
	var green := _mat(Color(0.12, 0.34, 0.16), 0.9)
	var foam := _mat(Color(0.82, 0.91, 0.91, 0.78), 0.18)
	# Lighthouse: tapered tower, wide base, lantern room, roof and balcony.
	var lighthouse := Node3D.new()
	lighthouse.name = "ProceduralLighthouse"
	_add_cylinder(lighthouse, "TowerBase", 2.7, 2.2, 2.2, white, Vector3(0, 1.1, 0))
	_add_cylinder(lighthouse, "TaperedTower", 2.2, 1.45, 12.0, white, Vector3(0, 8.0, 0))
	_add_cylinder(lighthouse, "RedBandLower", 1.48, 1.48, 0.85, red, Vector3(0, 4.8, 0))
	_add_cylinder(lighthouse, "RedBandUpper", 1.56, 1.56, 0.8, red, Vector3(0, 10.3, 0))
	_add_cylinder(lighthouse, "LanternRoom", 1.75, 1.75, 2.1, dark, Vector3(0, 14.0, 0))
	_add_cylinder(lighthouse, "LanternGlass", 1.5, 1.5, 1.25, _mat(Color(0.35, 0.72, 0.82, 0.48), 0.12), Vector3(0, 14.0, 0))
	_add_cone(lighthouse, "LanternRoof", 2.05, 1.0, 1.7, red, Vector3(0, 15.9, 0))
	_add_cylinder(lighthouse, "Balcony", 2.3, 2.3, 0.22, dark, Vector3(0, 12.65, 0))
	lighthouse.position = Vector3(142, -0.12, 214)
	root.add_child(lighthouse)
	# Three individually modelled palm trees with curved trunks and layered fronds.
	for i in 3:
		var palm := _make_palm(i)
		palm.position = Vector3(105.0 + float(i) * 9.0, -0.12, 204.0 + float(i % 2) * 5.0)
		root.add_child(palm)
	# Shoreline boulders in irregular clusters, with varied scale and rotation.
	for i in 14:
		var rock := MeshInstance3D.new()
		rock.name = "ShorelineRock_%02d" % i
		var mesh := SphereMesh.new()
		mesh.radius = 1.0
		mesh.height = 1.45
		rock.mesh = mesh
		rock.material_override = _mat(Color(0.31 + float(i % 3) * 0.035, 0.34, 0.32), 0.96)
		rock.position = Vector3(88.0 + float(i) * 3.7, -0.03, 238.0 + sin(float(i) * 1.7) * 3.4)
		rock.scale = Vector3(1.1 + float(i % 4) * 0.32, 0.55 + float(i % 3) * 0.18, 0.8 + float(i % 5) * 0.16)
		rock.rotation.y = float(i) * 0.43
		root.add_child(rock)
	# Continuous shoreline foam ribbons; one mesh, not disconnected blue/white tiles.
	var foam_mesh := _make_foam_ribbon()
	var foam_node := MeshInstance3D.new()
	foam_node.name = "ContinuousBeachFoam"
	foam_node.mesh = foam_mesh
	foam_node.material_override = foam
	root.add_child(foam_node)
	# The source pier's long local axis is Z. Turn its shore-facing end toward
	# land, fit before placement so normalization offsets are retained, and run
	# its 20 m length from the terrain cut to the open-ocean edge.
	var pier_shore_z := float(coastline_at_x.call(PIER_X))
	var pier := CoastalAssetLibrary.add_asset(root, "wooden_pier", PIER_EXTENT, OCEAN_SURFACE_Y, PI)
	if pier != null:
		pier.position.x += PIER_X
		pier.position.z += pier_shore_z + PIER_EXTENT * 0.5
	# The buoy sits beyond the surf edge and is animated by the same wave field
	# as ships in main.gd. Keep the fitted model's vertical normalization offset.
	var buoy_shore_z := float(coastline_at_x.call(BUOY_X))
	var buoy := CoastalAssetLibrary.add_asset(root, "ocean_buoy", BUOY_EXTENT, OCEAN_SURFACE_Y - 0.72)
	if buoy != null:
		buoy.position.x += BUOY_X
		buoy.position.z += buoy_shore_z + 20.0
		buoy.set_meta("water_base_y", buoy.position.y)
		buoy.set_meta("water_hull_length", 1.2)
		buoy.set_meta("water_hull_beam", 1.0)
	return root


static func _make_palm(index: int) -> Node3D:
	var palm := Node3D.new()
	palm.name = "CoconutPalm_%02d" % index
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.22
	trunk_mesh.bottom_radius = 0.42
	trunk_mesh.height = 7.0
	trunk.mesh = trunk_mesh
	trunk.material_override = _mat(Color(0.38, 0.23, 0.12), 0.95)
	trunk.position = Vector3(0, 3.5, 0)
	trunk.rotation.z = -0.10 + float(index) * 0.08
	palm.add_child(trunk)
	for frond in 7:
		var leaf := MeshInstance3D.new()
		var leaf_mesh := SphereMesh.new()
		leaf_mesh.radius = 1.0
		leaf_mesh.height = 0.35
		leaf.mesh = leaf_mesh
		leaf.material_override = _mat(Color(0.12, 0.31 + float(frond % 2) * 0.05, 0.12), 0.88)
		var angle := TAU * float(frond) / 7.0
		leaf.position = Vector3(cos(angle) * 1.65, 6.9 - float(frond % 3) * 0.18, sin(angle) * 1.65)
		leaf.scale = Vector3(1.9, 0.22, 0.55)
		leaf.rotation.y = -angle
		leaf.rotation.z = -0.25
		palm.add_child(leaf)
	return palm


static func _make_foam_ribbon() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const STEPS := 180
	for i in STEPS:
		var x0 := 70.0 + float(i) * 1.15
		var x1 := x0 + 1.15
		var z0 := 240.0 + sin(x0 * 0.035) * 3.0
		var z1 := 240.0 + sin(x1 * 0.035) * 3.0
		var a := Vector3(x0, -0.045, z0 - 0.65)
		var b := Vector3(x0, -0.045, z0 + 0.65)
		var c := Vector3(x1, -0.045, z1 - 0.65)
		var d := Vector3(x1, -0.045, z1 + 0.65)
		for p in [a, b, c, c, b, d]:
			surface.set_uv(Vector2(p.x / 12.0, p.z / 5.0))
			surface.add_vertex(p)
	surface.generate_normals()
	return surface.commit()


static func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material


static func _add_cylinder(parent: Node3D, node_name: String, top: float, bottom: float, height: float, material: Material, at: Vector3) -> void:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 24
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)


static func _add_cone(parent: Node3D, node_name: String, bottom: float, top: float, height: float, material: Material, at: Vector3) -> void:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 24
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
