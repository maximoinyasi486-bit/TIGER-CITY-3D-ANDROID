extends SceneTree

const RailPassengers = preload("res://scripts/rail_passengers.gd")

func _initialize() -> void:
	_test_boarding_and_fares()
	_test_capacity_and_waiting_queue()
	_test_alighting_and_invalid_inputs()
	print("RAIL_PASSENGER_TESTS_PASSED")
	quit()

func _test_boarding_and_fares() -> void:
	var result := RailPassengers.process_station_visit(4, 10, 20, 6, 3, 2)
	assert(result.waiting == 0)
	assert(result.onboard == 13)
	assert(result.boarded == 6)
	assert(result.alighted == 3)
	assert(result.fare_revenue == 12)

func _test_capacity_and_waiting_queue() -> void:
	var result := RailPassengers.process_station_visit(7, 18, 20, 5, 0, 3)
	assert(result.boarded == 2)
	assert(result.onboard == 20)
	assert(result.waiting == 10)
	assert(result.fare_revenue == 6)

func _test_alighting_and_invalid_inputs() -> void:
	var result := RailPassengers.process_station_visit(-4, 5, 0, -8, 99, -2)
	assert(result.waiting == 0)
	assert(result.onboard == 0)
	assert(result.boarded == 0)
	assert(result.alighted == 0)
	assert(result.fare_revenue == 0)
