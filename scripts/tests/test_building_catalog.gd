extends SceneTree
const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const ShipCatalog = preload("res://scripts/ship_catalog.gd")
const MainScene = preload("res://scripts/main.gd")

func _initialize() -> void:
	_test_catalog_integrity()
	_test_acquired_catalogue_models()
	_test_progression_unlocks()
	_test_building_profiles()
	_test_all_catalogue_thumbnail_models()
	_test_category_coverage()
	_test_maritime_catalogues()
	_test_maritime_building_geometry()
	_test_flat_terrain_across_world()
	print("BUILDING CATALOG AND FLAT TERRAIN TESTS PASSED")
	quit()

func _test_catalog_integrity() -> void:
	var seen := {}
	for entry in BuildingCatalog.CATALOG:
		var kind := str(entry.get("kind", ""))
		assert(not kind.is_empty())
		assert(not seen.has(kind), "Duplicate building kind: " + kind)
		seen[kind] = true
		assert(int(entry.get("level", 0)) >= 1 and int(entry.get("level", 0)) <= 50)
		assert(int(entry.get("cost", -1)) >= 0)
		assert(int(entry.get("floors", 0)) >= 1)
		assert(not str(entry.get("category", "")).is_empty())

func _test_acquired_catalogue_models() -> void:
	var world := MainScene.new()
	var seen_paths := {}
	for kind_variant in MainScene.ACQUIRED_CATALOGUE_MODELS:
		var kind := str(kind_variant)
		var path := str(MainScene.ACQUIRED_CATALOGUE_MODELS[kind])
		assert(BuildingCatalog.is_building(kind), "Acquired model maps to unknown catalogue kind: " + kind)
		assert(not seen_paths.has(path), "Acquired catalogue kinds must not share GLB paths: " + path)
		seen_paths[path] = kind
		assert(ResourceLoader.exists(path), "Acquired catalogue GLB is missing: " + path)
		var packed := load(path) as PackedScene
		assert(packed != null, "Acquired catalogue GLB did not import as PackedScene: " + path)
		var preview := Node3D.new()
		world._build_progression_building(preview, kind)
		assert(_count_mesh_instances(preview) > 0, "Acquired catalogue model has no visible mesh: " + kind)
		_assert_no_null_surface_materials(preview, kind)
		assert(preview.find_child("CatalogueIdentity_" + kind, true, false) == null,
			"Acquired model must not use a synthetic thumbnail identity marker: " + kind)
		preview.free()
	# Keep this count aligned with the audited one-model-per-building catalogue.
	# CI runs this scene/material check with Xvfb and explicit GL Compatibility/OpenGL3, never Dummy.
# ACQUIRED_CATALOGUE_MODELS currently contains 48 independently mapped production assets.
	assert(seen_paths.size() == 48, "Expected 48 unique acquired catalogue assignments, found %d." % seen_paths.size())
	print("ACQUIRED_CATALOGUE_ASSIGNMENTS_VALIDATED=%d" % seen_paths.size())
	world.free()


func _test_progression_unlocks() -> void:
	assert(BuildingCatalog.required_level("residential") == 1)
	assert(BuildingCatalog.required_level("residential_midrise") == 5)
	assert(BuildingCatalog.required_level("skyscraper") == 20)
	assert(BuildingCatalog.required_level("airport") == 36)
	assert(BuildingCatalog.required_level("unknown") == 1)

func _test_building_profiles() -> void:
	assert(BuildingCatalog.is_building("mall"))
	assert(BuildingCatalog.is_building("university"))
	assert(not BuildingCatalog.is_building("road"))
	assert(BuildingCatalog.profile("hotel").get("floors", 0) == 12)


func _test_all_catalogue_thumbnail_models() -> void:
	# Every catalogue entry must produce its own renderable preview model.
	var world := MainScene.new()
	var seen := {}
	for entry in BuildingCatalog.CATALOG:
		var kind := str(entry.get("kind", ""))
		assert(not seen.has(kind), "Duplicate catalogue preview key: " + kind)
		seen[kind] = true
		var preview := Node3D.new()
		world._build_progression_building(preview, kind)
		if str(entry.get("category", "")) == "Maritime":
			assert(preview.get_meta("port_facility", false),
				"Maritime catalogue preview did not use its dedicated facility geometry: " + kind)
			assert(preview.get_meta("port_kind", "") == kind,
				"Maritime catalogue preview lost facility identity: " + kind)
		else:
			assert(preview.get_meta("building_kind", "") == kind,
				"Catalogue preview lost building identity: " + kind)
		assert(_count_mesh_instances(preview) > 0,
			"Catalogue entry has no renderable 3D preview: " + kind)
		_assert_no_null_surface_materials(preview, kind)
		preview.free()
	assert(seen.size() == BuildingCatalog.CATALOG.size(),
		"Every building must have a unique catalogue preview")
	world.free()


func _test_category_coverage() -> void:
	var minimums := {
		"Residential": 10,
		"Commercial": 10,
		"Industrial": 8,
		"Leisure": 8,
		"Education": 6,
		"Transport": 8,
		"Public Services": 8,
		"Utilities": 10
	}
	for category in minimums:
		assert(BuildingCatalog.entries_for_category(category).size() >= int(minimums[category]), "Not enough entries in " + category)
	assert(BuildingCatalog.CATALOG.size() >= 68, "Catalogue must contain broad SimCity-style variety")

func _test_maritime_catalogues() -> void:
	assert(BuildingCatalog.entries_for_category("Maritime").size() >= 7,
		"Maritime building catalogue must include port facilities")
	var vessels := ShipCatalog.entries()
	assert(vessels.size() >= 8, "Ship catalogue must expose a range of vessel classes")
	var seen := {}
	for vessel in vessels:
		var kind := str(vessel.get("kind", ""))
		assert(not kind.is_empty() and not seen.has(kind), "Ship kinds must be unique")
		seen[kind] = true
		assert(not str(vessel.get("model", "")).is_empty(), "Every vessel needs an explicit model path")
	assert(ShipCatalog.get_entry("ship_container").get("model", "") == "assets/models/maritime/cargo_ship.glb")
	assert(ResourceLoader.exists("res://assets/models/maritime/cargo_ship.glb"),
		"Container ship model must exist before it can be selected")
	var sailing := ShipCatalog.get_entry("ship_sailing")
	assert(not sailing.is_empty(), "Imported CC0 sailing vessel must be registered")
	assert(sailing.get("model", "") == "assets/models/maritime/dutch_ship_medium/dutch_ship_medium.gltf")
	assert(ResourceLoader.exists("res://assets/models/maritime/dutch_ship_medium/dutch_ship_medium.gltf"),
		"Imported Dutch Ship Medium glTF must be available after Godot import")
	assert(FileAccess.file_exists("res://assets/models/maritime/dutch_ship_medium/dutch_ship_medium.bin"),
		"Dutch Ship Medium geometry buffer must be present")
	for texture_name in [
		"dutch_ship_medium_hull_diff_1k.jpg", "dutch_ship_medium_hull_nor_gl_1k.jpg",
		"dutch_ship_medium_rigging_diff_1k.jpg", "dutch_ship_medium_sails_diff_1k.jpg"
	]:
		assert(ResourceLoader.exists("res://assets/models/maritime/dutch_ship_medium/textures/" + texture_name),
			"Dutch Ship Medium PBR texture missing: " + texture_name)


func _test_maritime_building_geometry() -> void:
	var world := MainScene.new()
	for entry in BuildingCatalog.entries_for_category("Maritime"):
		var kind := str(entry.get("kind", ""))
		var facility := Node3D.new()
		world._build_progression_building(facility, kind)
		assert(facility.get_meta("port_facility", false), "Maritime entry did not use its dedicated port builder: " + kind)
		assert(facility.get_meta("port_kind", "") == kind, "Port identity metadata mismatch: " + kind)
		assert(_count_mesh_instances(facility) >= 24, "Port facility needs detailed geometry: " + kind)
		facility.free()
	world.free()


func _assert_no_null_surface_materials(node: Node, context: String) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index in range(mesh_instance.mesh.get_surface_count()):
				assert(mesh_instance.get_active_material(surface_index) != null,
					"Null surface material remains in catalogue preview %s (surface %d)" % [context, surface_index])
	for child in node.get_children():
		_assert_no_null_surface_materials(child, context)


func _count_mesh_instances(node: Node) -> int:
	var total := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		total += _count_mesh_instances(child)
	return total


func _test_flat_terrain_across_world() -> void:
	var world := MainScene.new()
	# Sample the full generated terrain extent, including distant map edges.
	for x in [-540.0, -400.0, -200.0, -96.0, 0.0, 96.0, 200.0, 400.0, 540.0]:
		for z in [-540.0, -400.0, -200.0, -96.0, 0.0, 96.0, 200.0, 400.0, 540.0]:
			assert(is_equal_approx(world._terrain_height(x, z), -0.16),
				"Terrain must remain level at (%s, %s)" % [x, z])
			assert(is_zero_approx(world._terrain_slope(Vector3(x, 0.0, z))),
				"Flat terrain must have zero grade at (%s, %s)" % [x, z])
	assert(world.LAND_LIMIT == 200.0, "Buildable land boundary must remain inside the expanded flat world")
	world.free()
