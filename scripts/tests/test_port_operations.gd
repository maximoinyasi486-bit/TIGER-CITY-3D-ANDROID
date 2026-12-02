extends SceneTree

const Port = preload("res://scripts/port_operations.gd")

func _initialize() -> void:
	call_deferred("_run")

func _expect(value: bool, message: String) -> void:
	if not value:
		push_error("PORT OPERATIONS TEST FAILED: " + message)
		quit(1)

func _run() -> void:
	var state := Port.create_state()
	state = Port.add_berth(state, "cargo-01", "cargo")
	state = Port.add_berth(state, "ferry-01", "passenger")
	state = Port.dock_vessel(state, "ship-01", "cargo", "cargo-01", 60)
	_expect(state.vessels.size() == 1, "cargo vessel should occupy a compatible berth")
	_expect(str(state.berths[0].occupied_by) == "ship-01", "berth occupancy must be exclusive")
	var blocked := Port.dock_vessel(state, "ship-02", "cargo", "cargo-01", 40)
	_expect(blocked.vessels.size() == 1, "occupied berth must reject another vessel")
	var wrong_type := Port.dock_vessel(state, "ferry-02", "ferry", "cargo-01", 30)
	_expect(wrong_type.vessels.size() == 1, "cargo berth must reject passenger ferry")
	state = Port.advance(state, 7.0)
	_expect(int(state.cargo_stock) == 0, "cargo must not unload before service finishes")
	state = Port.advance(state, 1.0)
	_expect(int(state.cargo_stock) == 60 and int(state.cargo_revenue) == 300, "cargo unloading must add stock and revenue")
	_expect(str(state.vessels[0].status) == "ready_to_depart", "vessel must become ready after service")
	state = Port.depart(state, "ship-01")
	_expect(str(state.berths[0].occupied_by) == "", "departing ship must release its berth")
	_expect(str(state.vessels[0].status) == "underway", "departing ship must enter underway state")
	state = Port.advance(state, 10.0)
	_expect(str(state.vessels[0].status) == "docked", "vessel must return to its berth after the deterministic voyage interval")
	_expect(str(state.berths[0].occupied_by) == "ship-01", "returning vessel must reclaim its berth")
	state = Port.add_berth(state, "ferry-01", "passenger")
	state = Port.queue_passengers(state, 75)
	state = Port.dock_vessel(state, "ferry-01-vessel", "ferry", "ferry-01", 40)
	state = Port.advance(state, 8.0)
	_expect(int(state.passengers_waiting) == 35, "ferry must board no more than its capacity")
	_expect(int(state.passenger_revenue) == 120 and int(state.passenger_trips) == 1, "ferry fare revenue and trip count must be deterministic")
	var restored := Port.sanitize_state(state)
	_expect(restored.vessels.size() == state.vessels.size(), "port state must survive save/load sanitization")
	print("PORT OPERATIONS TESTS: PASS (berth compatibility, exclusive docking, cargo, passenger capacity, revenue, departure and save state)")
	quit(0)
