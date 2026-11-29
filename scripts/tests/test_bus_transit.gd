extends SceneTree

const BusTransit = preload("res://scripts/bus_transit.gd")

func _initialize() -> void:
	_test_route_creation_and_stop_order()
	_test_route_editing_and_reverse()
	_test_boarding_alighting_capacity_and_fares()
	_test_reachable_stops()
	_test_cost_accounting()
	print("BUS_TRANSIT_TESTS: PASS")
	quit()

func _test_route_creation_and_stop_order() -> void:
	var route := BusTransit.create_route(2, ["stop-a", "stop-b", "stop-c"], ["0:0", "1:0", "2:0"])
	assert(not route.is_empty(), "A route with at least two valid stops must be created")
	assert(route["stop_keys"] == ["stop-a", "stop-b", "stop-c"], "Stop order must be preserved")
	assert(route["road_keys"] == ["0:0", "1:0", "2:0"], "Road destinations must match stop order")
	assert(BusTransit.create_route(1, ["only"], ["0:0"]).is_empty(), "A one-stop route is invalid")
	assert(BusTransit.create_route(1, ["a", "b"], ["0:0"]).is_empty(), "Mismatched stop/road arrays are invalid")

func _test_route_editing_and_reverse() -> void:
	var route := BusTransit.create_route(1, ["a", "b", "c"], ["0:0", "1:0", "2:0"])
	var advanced := BusTransit.advance_stop(route)
	assert(int(advanced["current_stop"]) == 1, "Route must advance to the next stop")
	var wrapped := BusTransit.advance_stop(advanced)
	wrapped = BusTransit.advance_stop(wrapped)
	assert(int(wrapped["current_stop"]) == 0, "Route must loop to its first stop")
	var reversed := BusTransit.reverse_route(route)
	assert(reversed["stop_keys"] == ["c", "b", "a"], "Reverse must reverse ordered stops")
	assert(reversed["road_keys"] == ["2:0", "1:0", "0:0"], "Reverse must preserve stop/road pairing")
	assert(int(reversed["current_stop"]) == 0, "Reverse must restart at first stop")

func _test_boarding_alighting_capacity_and_fares() -> void:
	var route := BusTransit.create_route(1, ["a", "b"], ["0:0", "1:0"], 5, 4)
	var first := BusTransit.serve_stop(route, 8, 0)
	assert(first["boarded"] == 5 and first["alighted"] == 0, "Boarding must respect vehicle capacity")
	assert(first["passengers"] == 5 and first["revenue"] == 20, "Fare revenue must be calculated per boarded passenger")
	var second := BusTransit.serve_stop(first["route"], 3, 2)
	assert(second["alighted"] == 2 and second["boarded"] == 2, "Alighting must free capacity for waiting passengers")
	assert(second["passengers"] == 5 and second["revenue"] == 8, "Second stop accounting must be correct")
	var third := BusTransit.serve_stop(second["route"], 0, 99)
	assert(third["alighted"] == 5 and third["passengers"] == 0, "Alighting cannot exceed onboard passengers")

func _test_cost_accounting() -> void:
	var route := BusTransit.create_route(1, ["a", "b"], ["0:0", "1:0"])
	assert(BusTransit.operating_cost(route, 3) == 54, "Active bus must incur per-minute operating cost")
	route["active"] = false
	assert(BusTransit.operating_cost(route, 3) == 0, "Inactive bus must not incur operating costs")

func _test_reachable_stops() -> void:
	var route := BusTransit.create_route(1, ["a", "b", "c"], ["0:0", "1:0", "2:0"])
	var graph := {"0:0": Vector3.ZERO, "1:0": Vector3(4, 0, 0), "2:0": Vector3(8, 0, 0)}
	assert(BusTransit.is_route_reachable(route, graph), "All route stops must be connected by the road graph")
	graph.erase("1:0")
	assert(not BusTransit.is_route_reachable(route, graph), "A route with a removed/disconnected stop road must be rejected")
