extends SceneTree

const CoastalFactory = preload("res://scripts/coastal_asset_factory.gd")
const CoastalAssets = preload("res://scripts/coastal_asset_library.gd")
var failed := false

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("COASTAL ASSET PLACEMENT TEST FAILED: " + message)

func _measure_bounds(model: Node3D) -> AABB:
	var result := {"has_bounds": false, "bounds": AABB()}
	CoastalAssets._accumulate_bounds(model, Transform3D.IDENTITY, result)
	return result.get("bounds", AABB())

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count

func _run() -> void:
	var coastline_at_x := func(_world_x: float) -> float:
		return 100.0
	var coastal_set := CoastalFactory.create_coastal_set(coastline_at_x)
	_expect(coastal_set != null, "the coastal gameplay set should be created")
	if coastal_set == null:
		quit(1)
		return

	var pier := coastal_set.get_node_or_null("Coastal_wooden_pier") as Node3D
	var buoy := coastal_set.get_node_or_null("Coastal_ocean_buoy") as Node3D
	_expect(pier != null, "the source wooden pier must be attached to the gameplay coastal set")
	_expect(buoy != null, "the source ocean buoy must be attached to the gameplay coastal set")
	if pier != null:
		_expect(_count_meshes(pier) >= 6, "the placed pier should contain its imported source mesh sections")
		_expect(is_equal_approx(pier.rotation.y, PI), "the pier must face from the shoreline toward the open ocean")
		var pier_bounds := _measure_bounds(pier)
		_expect(absf(pier_bounds.size.z - CoastalFactory.PIER_EXTENT) < 0.15, "the pier should retain its fitted 20 m shoreline-normal extent")
		_expect(absf(pier_bounds.get_center().x - CoastalFactory.PIER_X) < 0.15, "the pier mesh bounds should be centered on the chosen coast X")
		_expect(absf(pier_bounds.position.z - 100.0) < 0.15, "the landward pier end should meet the terrain shoreline")
		_expect(absf(pier_bounds.end.z - 120.0) < 0.15, "the seaward pier end should extend past the open-water boundary")
		_expect(absf(pier_bounds.position.y - CoastalFactory.OCEAN_SURFACE_Y) < 0.15, "the pier's lowest source geometry should preserve its sea-level fit offset")
	if buoy != null:
		_expect(_count_meshes(buoy) > 0, "the placed buoy should contain its imported source mesh")
		var buoy_bounds := _measure_bounds(buoy)
		_expect(absf(buoy_bounds.get_center().x - CoastalFactory.BUOY_X) < 0.15, "the buoy bounds should be centered at the configured offshore X")
		_expect(absf(buoy_bounds.get_center().z - 120.0) < 0.15, "the buoy should be positioned offshore beyond the beach boundary")
		_expect(buoy.has_meta("water_base_y"), "the buoy should expose a stable base height for wave animation")
		_expect(is_finite(float(buoy.get_meta("water_base_y"))), "the buoy animation base height should be finite")
		_expect(buoy.has_meta("water_hull_length") and buoy.has_meta("water_hull_beam"), "the buoy should provide dimensions to the shared waterborne-motion system")

	coastal_set.free()
	if failed:
		quit(1)
		return
	print("COASTAL_ASSET_PLACEMENT_TESTS_PASSED")
	quit(0)
