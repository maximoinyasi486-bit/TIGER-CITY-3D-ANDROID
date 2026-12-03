extends SceneTree
const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const MountainBuildingPlots = preload("res://scripts/mountain_building_plots.gd")
const MainScene = preload("res://scripts/main.gd")

func _initialize() -> void:
	_test_catalog_integrity()
	_test_progression_unlocks()
	_test_building_profiles()
	_test_all_catalogue_thumbnail_models()
	_test_category_coverage()
	_test_mountain_buildings()
	_test_mountain_plot_layout()
	print("BUILDING CATALOG TESTS PASSED")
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
	# Every entry must be able to render a distinct catalogue preview model.
	# This catches entries that silently fall back to text-only catalogue cards.
	var world := MainScene.new()
	var seen := {}
	for entry in BuildingCatalog.CATALOG:
		var kind := str(entry.get("kind", ""))
		assert(not seen.has(kind), "Duplicate catalogue preview key: " + kind)
		seen[kind] = true
		var preview := Node3D.new()
		world._build_progression_building(preview, kind)
		assert(preview.get_meta("building_kind", "") == kind,
			"Catalogue preview did not preserve building identity: " + kind)
		assert(_count_mesh_instances(preview) > 0,
			"Catalogue entry has no renderable 3D thumbnail model: " + kind)
		preview.free()
	assert(seen.size() == BuildingCatalog.CATALOG.size(),
		"Every catalogue entry must have a unique thumbnail key")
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
		"Utilities": 10,
		"Maritime": 7
	}
	for category in minimums:
		assert(BuildingCatalog.entries_for_category(category).size() >= int(minimums[category]), "Not enough entries in " + category)
	assert(BuildingCatalog.CATALOG.size() >= 68, "Catalogue must contain broad SimCity-style variety")

func _test_mountain_plot_layout() -> void:
	var points := MountainBuildingPlots.candidate_points(4.0)
	assert(points.size() == 24, "Mountain district should expose 24 deterministic candidate pads")
	var keys := {}
	for point in points:
		var radius := Vector2(point.x, point.z).length()
		assert(radius >= 64.0 and radius <= 96.0, "Mountain pad must remain inside the prepared hillside district")
		var key := MountainBuildingPlots.cell_key(point, 4.0)
		assert(not keys.has(key), "Mountain pad cells must be unique")
		keys[key] = true
	assert(MountainBuildingPlots.candidate_points(4.0) == points, "Mountain pad layout must be deterministic")

func _test_mountain_buildings() -> void:
	assert(BuildingCatalog.is_mountain_building("residential_cottage"))
	assert(BuildingCatalog.is_mountain_building("residential_villa"))
	assert(BuildingCatalog.is_mountain_building("hotel"))
	assert(BuildingCatalog.is_mountain_building("leisure_mountain_resort"))
	assert(not BuildingCatalog.is_mountain_building("residential_highrise"))


func _count_mesh_instances(node: Node) -> int:
	var total := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		total += _count_mesh_instances(child)
	return total
