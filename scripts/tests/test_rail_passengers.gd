extends SceneTree

const RailPassengers = preload("res://scripts/rail_passengers.gd")
var failures := 0

func _initialize() -> void:
	_test_boarding_and_fares()
	_test_capacity_and_waiting_queue()
	_test_alighting_and_invalid_inputs()
	if failures == 0:
		print("RAIL_PASSENGER_TESTS_PASSED")
		quit(0)
	else:
		push_error("RAIL_PASSENGER_TESTS_FAILED count=%d" % failures)
		quit(1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("ASSERTION FAILED: " + message)

func _test_boarding_and_fares() -> void:
	var result := RailPassengers.process_station_visit(4, 10, 20, 6, 3, 2)
	_check(result.waiting == 0, "all waiting passengers should board")
	_check(result.onboard == 17, "7 remaining plus 10 boarded should be onboard")
	_check(result.boarded == 10, "boarding should use all demand and available seats")
	_check(result.alighted == 3, "three passengers should alight")
	_check(result.fare_revenue == 20, "ten passengers at fare 2 should earn 20")

func _test_capacity_and_waiting_queue() -> void:
	var result := RailPassengers.process_station_visit(7, 18, 20, 5, 0, 3)
	_check(result.boarded == 2, "only two seats should be available")
	_check(result.onboard == 20, "train must not exceed capacity")
	_check(result.waiting == 10, "ten passengers should remain waiting")
	_check(result.fare_revenue == 6, "two fares at 3 should earn 6")

func _test_alighting_and_invalid_inputs() -> void:
	var result := RailPassengers.process_station_visit(-4, 5, 0, -8, 99, -2)
	_check(result.waiting == 0, "negative waiting and demand must clamp to zero")
	_check(result.onboard == 0, "zero capacity must leave no passengers onboard")
	_check(result.boarded == 0, "no passengers can board a zero-capacity train")
	_check(result.alighted == 0, "alighting is capped by valid onboard count")
	_check(result.fare_revenue == 0, "negative fare must clamp to zero")
