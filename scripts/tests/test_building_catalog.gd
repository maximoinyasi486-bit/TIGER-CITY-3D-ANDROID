extends SceneTree
const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const AssetAssignmentRegistry = preload("res://scripts/asset_assignment_registry.gd")
const ShipCatalog = preload("res://scripts/ship_catalog.gd")
const MainScene = preload("res://scripts/main.gd")

func _initialize() -> void:
	_test_catalog_integrity()
	_test_progression_unlocks()
	_test_building_profiles()
	_test_all_catalogue_thumbnail_models()
	_test_assignment_registry_and_placement_consistency()
	_test_actual_catalogue_world_dispatch()
	_test_failed_catalogue_assignment_does_not_mutate_city_state()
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
	var rejected := Node3D.new()
	assert(not world._build_catalogue_placement_building(rejected, "not_a_catalogue_kind", 1),
		"Placement dispatcher must reject unknown catalogue kinds")
	assert(not world._build_progression_building(rejected, "not_a_catalogue_kind"),
		"Catalogue preview builder must reject unknown registry keys")
	assert(not world._build_catalogue_building(rejected, "not_a_catalogue_kind", 2, Color.WHITE, "civic"),
		"Low-level catalogue builder must reject missing registry assignments instead of falling back")
	assert(rejected.get_child_count() == 0,
		"Rejected unknown assignment must not leave misleading preview geometry")
	rejected.free()
	var seen := {}
	for entry in BuildingCatalog.CATALOG:
		var kind := str(entry.get("kind", ""))
		assert(not seen.has(kind), "Duplicate catalogue preview key: " + kind)
		seen[kind] = true
		var preview := Node3D.new()
		assert(world._build_progression_building(preview, kind),
			"Catalogue preview must fail closed if its assigned visual cannot be instantiated: " + kind)
		if str(entry.get("category", "")) == "Maritime" and kind != "harbor":
			assert(preview.get_meta("port_facility", false),
				"Maritime catalogue preview did not use its dedicated facility geometry: " + kind)
			assert(preview.get_meta("port_kind", "") == kind,
				"Maritime catalogue preview lost facility identity: " + kind)
		else:
			assert(preview.get_meta("building_kind", "") == kind,
				"Catalogue preview lost building identity: " + kind)
		var assignment := AssetAssignmentRegistry.get_assignment(kind)
		if str(assignment.get("source_type", "")) == "scene":
			assert(preview.get_child_count() > 0,
				"Scene-backed catalogue preview did not instantiate its assigned scene: " + kind)
		else:
			assert(_count_mesh_instances(preview) > 0,
				"Catalogue entry has no renderable 3D preview: " + kind)
		preview.free()
	assert(seen.size() == BuildingCatalog.CATALOG.size(),
		"Every building must have a unique catalogue preview")
	world.free()



func _test_assignment_registry_and_placement_consistency() -> void:
	var world := MainScene.new()
	var seen := {}
	for entry in BuildingCatalog.CATALOG:
		var kind := str(entry.get("kind", ""))
		var assignment := AssetAssignmentRegistry.get_assignment(kind)
		assert(not assignment.is_empty(), "Catalogue kind missing from canonical assignment registry: " + kind)
		assert(not seen.has(kind), "Duplicate registry key: " + kind)
		seen[kind] = true
		assert(str(assignment.get("verification_status", "")) == "NOT_VERIFIED",
			"Registry must not claim semantic/runtime verification without evidence: " + kind)
		var source_type := str(assignment.get("source_type", ""))
		var source_path := str(assignment.get("source_path", ""))
		var builder := str(assignment.get("builder", ""))
		assert(builder in ["glb", "scene", "park", "station", "harbor", "service", "maritime", "procedural_fallback"],
			"Registry contains an unsupported preview/placement builder: " + kind + " -> " + builder)
		if source_type == "glb":
			assert(builder == "glb", "GLB source must use the GLB instantiation builder: " + kind)
		elif source_type == "scene":
			assert(builder == "scene", "Scene source must use the scene instantiation builder: " + kind)
		elif source_type == "legacy_builder":
			assert(builder == "procedural_fallback", "Legacy fallback source has an inconsistent builder: " + kind)
		else:
			assert(builder in ["park", "station", "harbor", "service", "maritime"],
				"Procedural assignment must use a documented gameplay builder: " + kind)
		if kind == "police":
			assert(source_type == "glb", "Police station must use its approved authored GLB source")
			assert(builder == "glb", "Police station preview and placement must instantiate the GLB builder")
			assert(source_path == "res://assets/models/real_city/civic/police_station.glb",
				"Police station must resolve to its unique, provenance-documented civic GLB")
			assert(not assignment.has("candidate_model_path"),
				"Police station GLB must be the active canonical source, not an unused candidate")
		var candidate_path := str(assignment.get("candidate_model_path", ""))
		if not candidate_path.is_empty():
			assert(ResourceLoader.exists(candidate_path), "Candidate model path is missing: " + kind + " -> " + candidate_path)
		assert(source_type in ["glb", "scene", "procedural", "legacy_builder"],
			"Unsupported assignment source type for " + kind + ": " + source_type)
		if source_type in ["glb", "scene"]:
			assert(not source_path.is_empty(), "Assigned model/scene path is empty: " + kind)
			assert(ResourceLoader.exists(source_path), "Assigned model/scene resource is missing: " + source_path)
		else:
			assert(not str(assignment.get("reason", "")).is_empty(),
				"Procedural assignment must state why it remains a fallback: " + kind)
		var preview := Node3D.new()
		assert(world._build_progression_building(preview, kind, 1),
			"Canonical catalogue preview builder failed: " + kind)
		var selected_preview := world._create_asset_preview_model(kind)
		assert(selected_preview != null, "Selected 3D preview failed to instantiate catalogue kind: " + kind)
		assert(selected_preview.get_meta("asset_assignment_kind", "") == preview.get_meta("asset_assignment_kind", ""),
			"Selected 3D preview resolved a different assignment key: " + kind)
		assert(selected_preview.get_meta("asset_assignment_type", "") == preview.get_meta("asset_assignment_type", ""),
			"Selected 3D preview resolved a different source type: " + kind)
		assert(selected_preview.get_meta("asset_assignment_source", "") == preview.get_meta("asset_assignment_source", ""),
			"Selected 3D preview resolved a different source path: " + kind)
		assert(selected_preview.get_meta("asset_assignment_builder", "") == preview.get_meta("asset_assignment_builder", ""),
			"Selected 3D preview resolved a different builder strategy: " + kind)
		var placed := Node3D.new()
		assert(world._build_catalogue_placement_building(placed, kind, 1),
			"Placement dispatcher rejected catalogue kind or falsely accepted a missing visual: " + kind)
		assert(preview.get_meta("asset_assignment_kind", "") == placed.get_meta("asset_assignment_kind", ""),
			"Preview and placement resolved different assignment keys: " + kind)
		assert(preview.get_meta("asset_assignment_type", "") == placed.get_meta("asset_assignment_type", ""),
			"Preview and placement resolved different source types: " + kind)
		assert(preview.get_meta("asset_assignment_source", "") == placed.get_meta("asset_assignment_source", ""),
			"Preview and placement resolved different source paths: " + kind)
		assert(preview.get_meta("asset_assignment_builder", "") == placed.get_meta("asset_assignment_builder", ""),
			"Preview and placement resolved different builder strategies: " + kind)
		assert(placed.find_child("CatalogueIdentity_" + kind, true, false) == null,
			"Preview-only identity marker must not be added to the live city object: " + kind)
		if source_type in ["glb", "scene"]:
			assert(_find_asset_source(preview) == source_path,
				"Catalogue preview did not instantiate the exact registered model/scene resource: " + kind)
			assert(_find_asset_source(selected_preview) == source_path,
				"Selected 3D preview did not instantiate the exact registered model/scene resource: " + kind)
			assert(_find_asset_source(placed) == source_path,
				"Placement did not instantiate the exact registered model/scene resource: " + kind)
		else:
			assert(_count_mesh_instances(preview) > 0, "Catalogue preview did not create renderable geometry: " + kind)
			assert(_count_mesh_instances(selected_preview) > 0, "Selected 3D preview did not create renderable geometry: " + kind)
			assert(_count_mesh_instances(placed) > 0, "Placement builder did not create renderable geometry: " + kind)
		if kind in ["residential", "commercial", "industrial"]:
			var upgraded := Node3D.new()
			assert(world._build_catalogue_placement_building(upgraded, kind, 2),
				"RCI upgrade placement dispatcher rejected " + kind)
			assert(upgraded.get_meta("building_level", 0) == 2,
				"RCI placement lost its upgrade tier metadata: " + kind)
			assert(upgraded.get_meta("asset_assignment_source", "") == source_path,
				"RCI upgrade changed the registered source model: " + kind)
			upgraded.free()
		preview.free()
		selected_preview.free()
		placed.free()
	assert(seen.size() == BuildingCatalog.CATALOG.size(),
		"Every catalogue entry must have exactly one canonical registry assignment")
	assert(AssetAssignmentRegistry.catalogue_kinds().size() == BuildingCatalog.CATALOG.size(),
		"Registry must not contain missing or orphan catalogue keys")
	var glb_owners_by_path := {}
	for kind_variant in AssetAssignmentRegistry.catalogue_kinds():
		var variant_assignment := AssetAssignmentRegistry.get_assignment(str(kind_variant))
		if str(variant_assignment.get("source_type", "")) == "glb":
			var variant_path := str(variant_assignment.get("source_path", ""))
			if not glb_owners_by_path.has(variant_path):
				glb_owners_by_path[variant_path] = []
			glb_owners_by_path[variant_path].append(str(kind_variant))
	var duplicate_glb_groups := {}
	for variant_path in glb_owners_by_path:
		if glb_owners_by_path[variant_path].size() > 1:
			duplicate_glb_groups[variant_path] = glb_owners_by_path[variant_path]
	assert(duplicate_glb_groups.size() == 1,
		"Unexpected shared GLB assignment group; review semantic identity before allowing reuse: " + str(duplicate_glb_groups))
	var known_university_path := "res://assets/models/real_city/civic/university.glb"
	assert(duplicate_glb_groups.has(known_university_path),
		"The only unresolved shared GLB assignment must remain the documented university family")
	assert(duplicate_glb_groups[known_university_path].size() == 3,
		"University GLB reuse group changed; update semantic review and acceptance criteria")
	var main_source := FileAccess.get_file_as_string("res://scripts/main.gd")
	var card_preview_start := main_source.find("func _add_catalog_tool(")
	var card_preview_end := main_source.find("\nfunc ", card_preview_start + 10)
	assert(card_preview_start >= 0 and card_preview_end > card_preview_start,
		"Could not inspect catalogue card preview builder")
	var card_preview_source := main_source.substr(card_preview_start, card_preview_end - card_preview_start)
	assert(card_preview_source.contains("var preview_ok := _build_progression_building(preview_model, kind)"),
		"Catalogue card must capture canonical visual construction success")
	assert(card_preview_source.contains("button.disabled = locked or not preview_ok"),
		"Catalogue card must disable building when its assigned preview visual fails")
	assert(card_preview_source.contains('if not preview_ok:') and card_preview_source.contains('button.tooltip_text += " • Assigned 3D model failed to load; building is disabled."'),
		"Catalogue card must expose a failure reason when its assigned 3D preview is unavailable")
	var placement_start := main_source.find("func _add_city_item(")
	var placement_end := main_source.find("\nfunc ", placement_start + 10)
	assert(placement_start >= 0 and placement_end > placement_start,
		"Could not inspect the world-placement dispatch function")
	var placement_source := main_source.substr(placement_start, placement_end - placement_start)
	assert(placement_source.contains("_build_catalogue_placement_building(root, kind, item_level)"),
		"World placement must route catalogue entries through the canonical assignment dispatcher")
	assert(not placement_source.contains("_build_progression_building(root, kind)"),
		"World placement must not bypass the canonical assignment dispatcher")
	assert(placement_source.contains("if not _build_catalogue_placement_building"),
		"Catalogue placement must abort when canonical visual construction fails")
	var purchase_start := main_source.find("func _place_item(")
	var purchase_end := main_source.find("\nfunc ", purchase_start + 10)
	assert(purchase_start >= 0 and purchase_end > purchase_start,
		"Could not inspect the paid construction transaction")
	var purchase_source := main_source.substr(purchase_start, purchase_end - purchase_start)
	var failed_add_pos := purchase_source.find("if not _add_city_item(kind, point, true):")
	var refund_pos := purchase_source.find("money += cost", failed_add_pos)
	assert(failed_add_pos >= 0 and refund_pos > failed_add_pos and purchase_source.contains("no coins charged"),
		"A failed canonical placement must refund the purchase and report that no coins were charged")
	assert(placement_source.contains("elif BuildingCatalog.is_building(kind)"),
		"Unlisted catalogue kinds must reach the canonical placement dispatcher")
	var placement_guard_pos := placement_source.find("if BuildingCatalog.is_building(kind) and str(root.get_meta(\"asset_assignment_kind\", \"\")) != kind:")
	var occupancy_write_pos := placement_source.find("occupied[_cell_key(point)] = true")
	var save_write_pos := placement_source.find("placed_items.append({\"kind\": kind")
	assert(placement_guard_pos >= 0 and occupancy_write_pos > placement_guard_pos and save_write_pos > placement_guard_pos,
		"Failed catalogue assignment must abort before occupancy or save-state mutation")
	var placement_lines := placement_source.split("\n")
	for placement_index in range(placement_lines.size()):
		if placement_lines[placement_index].contains("_build_catalogue_placement_building(root, kind, item_level)"):
			assert(placement_lines[placement_index].strip_edges().begins_with("if not _build_catalogue_placement_building"),
				"Every catalogue placement call must check failure and abort before occupancy/save recording")
	var dispatch_branch_label := ""
	var dispatch_branch_body := ""
	for dispatch_line in placement_source.split("\n"):
		if dispatch_line.begins_with("\t\t\"") and dispatch_line.strip_edges().ends_with(":"):
			if not dispatch_branch_label.is_empty():
				for catalogue_entry in BuildingCatalog.CATALOG:
					var catalogue_kind := str(catalogue_entry.get("kind", ""))
					if dispatch_branch_label.contains("\"" + catalogue_kind + "\""):
						assert(dispatch_branch_body.contains("_build_catalogue_placement_building(root, kind, item_level)"),
							"Explicit placement branch bypasses canonical registry for catalogue kind: " + catalogue_kind)
			dispatch_branch_label = dispatch_line
			dispatch_branch_body = ""
		elif not dispatch_branch_label.is_empty():
			dispatch_branch_body += dispatch_line + "\n"
	if not dispatch_branch_label.is_empty():
		for catalogue_entry in BuildingCatalog.CATALOG:
			var catalogue_kind := str(catalogue_entry.get("kind", ""))
			if dispatch_branch_label.contains("\"" + catalogue_kind + "\""):
				assert(dispatch_branch_body.contains("_build_catalogue_placement_building(root, kind, item_level)"),
					"Final explicit placement branch bypasses canonical registry for catalogue kind: " + catalogue_kind)
	var selected_preview_start := main_source.find("func _show_asset_preview(")
	var selected_preview_end := main_source.find("\nfunc ", selected_preview_start + 10)
	assert(selected_preview_start >= 0 and selected_preview_end > selected_preview_start,
		"Could not inspect the selected 3D preview dispatch function")
	var selected_preview_source := main_source.substr(selected_preview_start, selected_preview_end - selected_preview_start)
	assert(selected_preview_source.contains("_create_asset_preview_model(kind)"),
		"Selected 3D preview must use the canonical catalogue preview factory")
	assert(not selected_preview_source.contains("_asset_scene_path(kind)"),
		"Selected 3D preview must not bypass the registry with a legacy scene path")
	var preview_factory_start := main_source.find("func _create_asset_preview_model(")
	var preview_factory_end := main_source.find("\nfunc ", preview_factory_start + 10)
	assert(preview_factory_start >= 0 and preview_factory_end > preview_factory_start,
		"Could not inspect the selected 3D preview model factory")
	var preview_factory_source := main_source.substr(preview_factory_start, preview_factory_end - preview_factory_start)
	var registry_dispatch_pos := preview_factory_source.find("if BuildingCatalog.is_building(kind)")
	var legacy_scene_path_pos := preview_factory_source.find("var asset_path := _asset_scene_path(kind)")
	assert(registry_dispatch_pos >= 0 and legacy_scene_path_pos > registry_dispatch_pos,
		"Catalogue kinds must resolve through the registry before any legacy scene path lookup")
	world.free()

func _test_actual_catalogue_world_dispatch() -> void:
	# Exercise the real _add_city_item() match dispatch, not only its helper.
	# This catches explicit legacy branches that might bypass the registry.
	var world := MainScene.new()
	world.city_items = Node3D.new()
	world.add_child(world.city_items)
	var index := 0
	for entry in BuildingCatalog.CATALOG:
		var kind := str(entry.get("kind", ""))
		var assignment := AssetAssignmentRegistry.get_assignment(kind)
		var before_count := world.city_items.get_child_count()
		var point := Vector3(float(index % 8) * MainScene.GRID, 0.0, float(index / 8) * MainScene.GRID)
		assert(world._add_city_item(kind, point, false),
			"Real world dispatch returned failure for catalogue kind: " + kind)
		assert(world.city_items.get_child_count() == before_count + 1,
			"Real world dispatch failed to create a placed node for catalogue kind: " + kind)
		var placed := world.city_items.get_child(world.city_items.get_child_count() - 1) as Node3D
		assert(placed != null, "Real world dispatch created a non-Node3D for " + kind)
		assert(placed.get_meta("asset_assignment_kind", "") == kind,
			"Real _add_city_item() dispatch bypassed registry assignment for " + kind)
		assert(placed.get_meta("asset_assignment_type", "") == assignment.get("source_type", ""),
			"Real world dispatch source type differs from registry for " + kind)
		assert(placed.get_meta("asset_assignment_source", "") == assignment.get("source_path", ""),
			"Real world dispatch source path differs from registry for " + kind)
		assert(placed.get_meta("asset_assignment_builder", "") == assignment.get("builder", ""),
			"Real world dispatch builder differs from registry for " + kind)
		var source_type := str(assignment.get("source_type", ""))
		var source_path := str(assignment.get("source_path", ""))
		if source_type in ["glb", "scene"]:
			assert(_find_asset_source(placed) == source_path,
				"Actual placed city object did not instantiate the registry source: " + kind)
		else:
			assert(_count_mesh_instances(placed) > 0,
				"Actual placed city object has no renderable geometry: " + kind)
		assert(placed.find_child("CatalogueIdentity_" + kind, true, false) == null,
			"Actual placed city object contains a thumbnail-only identity marker: " + kind)
		index += 1
	assert(index == BuildingCatalog.CATALOG.size(),
		"Actual world-dispatch test did not cover all catalogue entries")
	world.free()


func _test_failed_catalogue_assignment_does_not_mutate_city_state() -> void:
	# Simulate a stale/missing GLB path and ensure _add_city_item() fails closed.
	# Restore the registry entry immediately after the one controlled failure.
	var kind := "residential_midrise"
	var original_path := str(AssetAssignmentRegistry.ASSIGNMENTS[kind].get("source_path", ""))
	assert(not original_path.is_empty(), "Failure-injection fixture must start with a registered GLB path")
	var world := MainScene.new()
	world.city_items = Node3D.new()
	world.add_child(world.city_items)
	var point := Vector3(240.0, 0.0, 240.0)
	var cell := world._cell_key(point)
	var saved_count := world.placed_items.size()
	AssetAssignmentRegistry.ASSIGNMENTS[kind]["source_path"] = "res://__missing_registry_failure_fixture__.glb"
	var added := world._add_city_item(kind, point, true)
	assert(not added, "Missing canonical model path must return placement failure")
	assert(not world.occupied.has(cell),
		"Failed canonical placement must not mark its grid cell occupied")
	assert(world.placed_items.size() == saved_count,
		"Failed canonical placement must not append a saved city item")
	AssetAssignmentRegistry.ASSIGNMENTS[kind]["source_path"] = original_path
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
		if kind == "harbor":
			assert(facility.get_meta("asset_assignment_builder", "") == "harbor",
				"Harbor preview must use the same berth builder as placement")
			assert(_count_mesh_instances(facility) >= 5, "Harbor berth preview geometry is incomplete")
			facility.free()
			continue
		assert(facility.get_meta("port_facility", false), "Maritime entry did not use its dedicated port builder: " + kind)
		assert(facility.get_meta("port_kind", "") == kind, "Port identity metadata mismatch: " + kind)
		assert(_count_mesh_instances(facility) >= 24, "Port facility needs detailed geometry: " + kind)
		facility.free()
	world.free()


func _find_asset_source(node: Node) -> String:
	if node.has_meta("asset_source_path"):
		return str(node.get_meta("asset_source_path"))
	for child in node.get_children():
		var found := _find_asset_source(child)
		if not found.is_empty():
			return found
	return ""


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
