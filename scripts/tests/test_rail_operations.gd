extends SceneTree

const RailOperations = preload("res://scripts/rail_operations.gd")

func _initialize() -> void:
	_test_block_occupancy_and_signals()
	_test_switch_selection_and_fallback()
	_test_forward_track_continuation()
	_test_player_switch_cycle()
	_test_station_dwell()
	print("RAIL_OPERATIONS_TESTS_PASSED")
	quit()

func _test_block_occupancy_and_signals() -> void:
	var states := [
		{"id": "train_a", "rail_key": "0:0", "next_rail_key": "1:0"}
	]
	var occupancy := RailOperations.build_block_occupancy(states)
	assert(occupancy.has(RailOperations.block_id("0:0", "1:0")))
	assert(RailOperations.signal_state("1:0", "0:0", "train_a", occupancy) == "green")
	assert(RailOperations.signal_state("0:0", "1:0", "train_b", occupancy) == "red")
	assert(not RailOperations.can_enter_block("1:0", "0:0", "train_b", occupancy))
	var duplicate_block := RailOperations.build_block_occupancy([
		{"id": "train_a", "rail_key": "0:0", "next_rail_key": "1:0"},
		{"id": "train_b", "rail_key": "1:0", "next_rail_key": "0:0"}
	])
	var shared_block := RailOperations.block_id("0:0", "1:0")
	assert(duplicate_block[shared_block].size() == 2, "both opposing trains must be retained in block occupancy")
	assert(not RailOperations.can_enter_block("0:0", "1:0", "train_a", duplicate_block), "both trains must see a multiply occupied block as unsafe")
	assert(not RailOperations.can_enter_block("1:0", "0:0", "train_b", duplicate_block), "opposite-direction train must not overwrite the first block owner")
	assert(RailOperations.signal_state("0:0", "1:0", "train_a", duplicate_block) == "red", "first opposing train must see red")
	assert(RailOperations.signal_state("1:0", "0:0", "train_b", duplicate_block) == "red", "second opposing train must see red")
	assert(not RailOperations.can_enter_block("0:0", "1:0", "", {}), "empty train ID must never enter an unoccupied block")
	assert(RailOperations.signal_state("0:0", "1:0", "", {}) == "red", "invalid train input must produce red")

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

func _test_forward_track_continuation() -> void:
	var straight_then_branch := {
		"-1:0": Vector3(-4, 0, 0),
		"0:0": Vector3(0, 0, 0),
		"1:0": Vector3(4, 0, 0),
		"0:1": Vector3(0, 0, 4),
		"0:-1": Vector3(0, 0, -4)
	}
	assert(RailOperations.choose_next_key(straight_then_branch, "0:0", "-1:0", 0) == "1:0", "train must continue straight instead of choosing a side branch")
	var bend_only := {
		"-1:0": Vector3(-4, 0, 0),
		"0:0": Vector3(0, 0, 0),
		"0:1": Vector3(0, 0, 4)
	}
	assert(RailOperations.choose_next_key(bend_only, "0:0", "-1:0", 0) == "0:1", "train must follow the only forward bend rather than reverse")

func _test_player_switch_cycle() -> void:
	var graph := {
		"0:0": Vector3(0, 0, 0),
		"1:0": Vector3(4, 0, 0),
		"-1:0": Vector3(-4, 0, 0),
		"0:1": Vector3(0, 0, 4)
	}
	var first := RailOperations.cycle_switch_route(graph, "0:0")
	assert(first == "-1:0")
	var second := RailOperations.cycle_switch_route(graph, "0:0", first)
	assert(second == "0:1")
	var third := RailOperations.cycle_switch_route(graph, "0:0", second)
	assert(third == "1:0")
	assert(RailOperations.cycle_switch_route({"0:0": Vector3.ZERO, "1:0": Vector3(4, 0, 0)}, "0:0").is_empty())


func _test_station_dwell() -> void:
	assert(is_equal_approx(RailOperations.start_station_dwell(5.0), 5.0))
	assert(is_equal_approx(RailOperations.station_dwell_remaining(5.0, 2.0), 3.0))
	assert(is_equal_approx(RailOperations.station_dwell_remaining(1.0, 3.0), 0.0))
	assert(is_equal_approx(RailOperations.station_dwell_remaining(0.0, 1.0), 0.0))
