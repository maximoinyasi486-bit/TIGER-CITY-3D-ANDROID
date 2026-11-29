extends SceneTree
const BuildingCatalog = preload("res://scripts/building_catalog.gd")

func _initialize() -> void:
	_test_catalog_integrity()
	_test_progression_unlocks()
	_test_building_profiles()
	_test_category_coverage()
	_test_mountain_buildings()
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
	assert(BuildingCatalog.required_level("airport") == 30)
	assert(BuildingCatalog.required_level("unknown") == 1)

func _test_building_profiles() -> void:
	assert(BuildingCatalog.is_building("mall"))
	assert(BuildingCatalog.is_building("university"))
	assert(not BuildingCatalog.is_building("road"))
	assert(BuildingCatalog.profile("hotel").get("floors", 0) == 12)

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

func _test_mountain_buildings() -> void:
	assert(BuildingCatalog.is_mountain_building("residential_cottage"))
	assert(BuildingCatalog.is_mountain_building("residential_villa"))
	assert(BuildingCatalog.is_mountain_building("hotel"))
	assert(BuildingCatalog.is_mountain_building("leisure_mountain_resort"))
	assert(not BuildingCatalog.is_mountain_building("residential_highrise"))
