extends SceneTree

const RailOperations = preload("res://scripts/rail_operations.gd")

func _initialize() -> void:
	_test_block_occupancy_and_signals()
	_test_switch_selection_and_fallback()
	_test_station_dwell()
	print("RAIL_OPERATIONS_TESTS_PASSED")
	quit()

func _test_block_occupancy_and_signals() -> void:
	var opposing_states := [
		{"id": "train_b", "rail_key": "1:0", "next_rail_key": "0:0"},
		{"id": "train_a", "rail_key": "0:0", "next_rail_key": "1:0"}
	]
	var occupancy := RailOperations.build_block_occupancy(opposing_states)
	var shared_block := RailOperations.block_id("0:0", "1:0")
	assert(occupancy.has(shared_block))
	assert(occupancy[shared_block].size() == 2)
	# Opposing trains must both see danger; the last iterated train must not win.
	assert(RailOperations.signal_state("1:0", "0:0", "train_a", occupancy) == "red")
	assert(RailOperations.signal_state("0:0", "1:0", "train_b", occupancy) == "red")
	assert(not RailOperations.can_enter_block("1:0", "0:0", "train_b", occupancy))
	assert(not RailOperations.can_enter_block("0:0", "1:0", "train_a", occupancy))

	var single_train := RailOperations.build_block_occupancy([
		{"id": "train_a", "rail_key": "0:0", "next_rail_key": "1:0"}
	])
	assert(RailOperations.signal_state("0:0", "1:0", "train_a", single_train) == "green")
	assert(RailOperations.signal_state("1:0", "0:0", "train_b", single_train) == "red")
	assert(RailOperations.signal_state("", "1:0", "train_a", single_train) == "red")

func _test_switch_selection_and_fallback() -> void:
	var graph := {
		"0:0": Vector3(0, 0, 0),
		"1:0": Vector3(4, 0, 0),
		"0:1": Vector3(0, 0, 4),
		"0:-1": Vector3(0, 0, -4)
	}
	assert(RailOperations.choose_next_key(graph, "0:0", "", 0, {"0:0": "0:1"}) == "0:1")
	assert(RailOperations.choose_next_key(graph, "0:0", "0:1", 0, {"0:0": "0:1"}) != "0:1")
	assert(RailOperations.choose_next_key(graph, "0:0", "", 0) == "0:-1")

func _test_station_dwell() -> void:
	assert(is_equal_approx(RailOperations.start_station_dwell(5.0), 5.0))
	assert(is_equal_approx(RailOperations.station_dwell_remaining(5.0, 2.0), 3.0))
	assert(is_equal_approx(RailOperations.station_dwell_remaining(1.0, 3.0), 0.0))
	assert(is_equal_approx(RailOperations.station_dwell_remaining(0.0, 1.0), 0.0))
