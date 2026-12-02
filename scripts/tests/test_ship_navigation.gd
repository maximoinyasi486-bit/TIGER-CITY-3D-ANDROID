extends SceneTree

const ShipNavigationService = preload("res://scripts/ship_navigation_service.gd")

func _initialize() -> void:
	_test_inland_waterway_reaches_ocean_and_berth()
	_test_disconnected_water_is_rejected()
	_test_cargo_and_return_trip()
	_test_save_load_round_trip()
	print("SHIP_NAVIGATION_TESTS_PASSED")
	quit()

func _make_connected_service() -> ShipNavigationService:
	var service := ShipNavigationService.new()
	# A continuous inland river from z=-2 through the coastal channel to z=2.
	service.connect_water_run(Vector2i(-2, -2), Vector2i(-2, 2))
	service.register_ocean_cell(Vector2i(-2, 2))
	assert(service.register_berth("main_port", Vector2i(-2, -1)))
	return service

func _test_inland_waterway_reaches_ocean_and_berth() -> void:
	var service := _make_connected_service()
	var route := service.find_ocean_route_to_berth("main_port")
	assert(route.size() == 4, "ocean entrance must connect to berth by every intermediate water cell")
	assert(route[0] == Vector2i(-2, 2))
	assert(route[route.size() - 1] == Vector2i(-2, -1))
	for index in range(1, route.size()):
		assert(absi(route[index].x - route[index - 1].x) + absi(route[index].y - route[index - 1].y) == 1, "route may not cut diagonally across land")

func _test_disconnected_water_is_rejected() -> void:
	var service := ShipNavigationService.new()
	service.register_ocean_cell(Vector2i(0, 0))
	service.register_water_cell(Vector2i(5, 5))
	assert(service.register_berth("isolated", Vector2i(5, 5)))
	assert(service.find_ocean_route_to_berth("isolated").is_empty())
	assert(not service.dispatch_to_berth("unknown", "isolated"))

func _test_cargo_and_return_trip() -> void:
	var service := _make_connected_service()
	assert(service.register_vessel("cargo_01", 80))
	assert(service.dispatch_to_berth("cargo_01", "main_port"))
	for _frame in 20:
		service.advance_vessel("cargo_01", 1.0, 8.0)
	assert(int(service.vessels.cargo_01.state) == ShipNavigationService.VesselState.BERTHED)
	assert(service.load_berth_cargo("cargo_01", 60))
	assert(int(service.vessels.cargo_01.cargo) == 60)
	assert(service.dispatch_return("cargo_01"))
	for _frame in 20:
		service.advance_vessel("cargo_01", 1.0, 8.0)
	assert(int(service.vessels.cargo_01.state) == ShipNavigationService.VesselState.IDLE)
	assert(int(service.vessels.cargo_01.collected) == 60)
	assert(int(service.vessels.cargo_01.delivered) == 60)
	assert(int(service.vessels.cargo_01.cargo) == 0)

func _test_save_load_round_trip() -> void:
	var original := _make_connected_service()
	assert(original.register_vessel("save_ship", 40))
	assert(original.dispatch_to_berth("save_ship", "main_port"))
	var movement := original.advance_vessel("save_ship", 0.5, 1.0)
	assert(movement.position.z > 8.0 and movement.position.z < 12.0, "ship position must interpolate between water cells")
	assert(movement.direction.length() > 0.9, "moving ship must expose a forward direction")
	var restored := ShipNavigationService.new()
	assert(restored.load_state(original.save_state()))
	assert(restored.vessels.has("save_ship"))
	assert(restored.vessels.save_ship.route_index == original.vessels.save_ship.route_index)
	assert(is_equal_approx(float(restored.vessels.save_ship.progress), float(original.vessels.save_ship.progress)))
