extends SceneTree

const RailTimetable = preload("res://scripts/rail_timetable.gd")

func _initialize() -> void:
	_test_staggered_departures()
	_test_countdown()
	_test_block_reservations()
	print("RAIL_TIMETABLE_TESTS_PASSED")
	quit()

func _test_staggered_departures() -> void:
	assert(is_equal_approx(RailTimetable.scheduled_delay(0), 0.0))
	assert(is_equal_approx(RailTimetable.scheduled_delay(1, 2.0), 2.0))
	assert(is_equal_approx(RailTimetable.scheduled_delay(2, 2.0), 4.0))
	assert(is_equal_approx(RailTimetable.scheduled_delay(-1), 0.0))
	assert(is_equal_approx(RailTimetable.scheduled_delay(2, 10.0), 20.0))

func _test_countdown() -> void:
	assert(is_equal_approx(RailTimetable.tick_wait(18.0, 5.0), 13.0))
	assert(is_equal_approx(RailTimetable.tick_wait(2.0, 5.0), 0.0))
	assert(is_equal_approx(RailTimetable.tick_wait(-1.0, 1.0), 0.0))
	assert(is_equal_approx(RailTimetable.tick_wait(5.0, -2.0), 5.0))

func _test_block_reservations() -> void:
	var occupied := {"0:0|1:0": "train_a"}
	assert(not RailTimetable.can_depart(0.1, "0:0", "1:0", "train_b", occupied))
	assert(not RailTimetable.can_depart(0.0, "0:0", "1:0", "train_b", occupied))
	assert(RailTimetable.can_depart(0.0, "1:0", "0:0", "train_a", occupied))
	assert(RailTimetable.can_depart(0.0, "1:0", "2:0", "train_b", occupied))
	var array_owners := {"0:0|1:0": ["train_a"]}
	assert(RailTimetable.can_depart(0.0, "0:0", "1:0", "train_a", array_owners), "a train must be allowed into its own reserved block")
	assert(not RailTimetable.can_depart(0.0, "0:0", "1:0", "train_b", array_owners), "a different train must be held by the reservation")
	assert(not RailTimetable.can_depart(0.0, "1:0", "1:0", "train_b", occupied))
