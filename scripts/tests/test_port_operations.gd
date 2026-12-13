extends SceneTree

const Port = preload("res://scripts/port_operations.gd")
const CitySaveStore = preload("res://scripts/city_save_store.gd")
const SAVE_ROOT := "user://port_round_trip_regression"
const SAVE_PRIMARY := SAVE_ROOT + "/city.json"
const SAVE_TEMP := SAVE_ROOT + "/city.tmp"
const SAVE_BACKUP := SAVE_ROOT + "/city.bak"
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _expect(value: bool, message: String) -> void:
	if not value:
		_failed = true
		push_error("PORT OPERATIONS TEST FAILED: " + message)

func _run() -> void:
	var state := Port.create_state()
	state = Port.add_facility(state, "terminal-01", "container_terminal")
	state = Port.add_facility(state, "warehouse-01", "port_warehouse")
	state = Port.add_facility(state, "cold-01", "port_cold_storage")
	_expect(int(state.cargo_capacity) == 420, "container terminal, warehouse and cold storage must add finite cargo capacity")
	state = Port.add_facility(state, "warehouse-01", "port_warehouse")
	_expect(int(state.cargo_capacity) == 420 and state.facilities.size() == 3, "re-registering a facility must not duplicate storage capacity")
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
	_expect(restored.facilities.size() == 3 and int(restored.cargo_capacity) == 420, "port facilities and warehouse capacity must survive save/load")
	# Exercise a real disk round-trip while the cargo vessel is underway.
	state = Port.depart(state, "ship-01")
	var expected_saved_cargo_stock := int(state.cargo_stock)
	var expected_saved_cargo_revenue := int(state.cargo_revenue)
	var save_payload := {"version": 4, "items": [], "port_state": state}
	var save_dir := ProjectSettings.globalize_path(SAVE_ROOT)
	DirAccess.make_dir_recursive_absolute(save_dir)
	var write_result := CitySaveStore.write_atomic(save_payload, SAVE_PRIMARY, SAVE_TEMP, SAVE_BACKUP)
	_expect(bool(write_result.get("ok", false)), "port state must be written through the atomic city save store")
	var disk_result := CitySaveStore.read_best(SAVE_PRIMARY, SAVE_BACKUP)
	_expect(bool(disk_result.get("ok", false)), "saved port state must be readable after a fresh load")
	var disk_state := Port.sanitize_state(disk_result.data.get("port_state", {}))
	_expect(disk_state.facilities.size() == 3 and int(disk_state.cargo_capacity) == 420, "save/load must preserve registered port facilities and storage capacity")
	_expect(int(disk_state.cargo_stock) == expected_saved_cargo_stock and int(disk_state.cargo_revenue) == expected_saved_cargo_revenue, "save/load must preserve cargo stock and earned revenue (expected %d/%d, got %d/%d)" % [expected_saved_cargo_stock, expected_saved_cargo_revenue, int(disk_state.cargo_stock), int(disk_state.cargo_revenue)])
	_expect(str(disk_state.vessels[0].status) == "underway" and is_equal_approx(float(disk_state.vessels[0].voyage_remaining), 10.0), "save/load must preserve an underway vessel and its remaining voyage time")
	_expect(str(disk_state.berths[0].occupied_by) == "", "save/load must preserve the berth released by a departing vessel")
	disk_state = Port.advance(disk_state, 10.0)
	_expect(str(disk_state.vessels[0].status) == "docked" and str(disk_state.berths[0].occupied_by) == "ship-01", "restored vessel must finish its voyage and reclaim its berth")
	for save_path in [SAVE_PRIMARY, SAVE_TEMP, SAVE_BACKUP]:
		if FileAccess.file_exists(save_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DirAccess.remove_absolute(save_dir)

	var capped := Port.create_state()
	capped = Port.add_facility(capped, "small-terminal", "container_terminal")
	capped = Port.add_berth(capped, "small-berth", "cargo")
	capped = Port.dock_vessel(capped, "bulk-ship", "cargo", "small-berth", 160)
	capped = Port.advance(capped, 8.0)
	_expect(int(capped.cargo_stock) == 100 and int(capped.cargo_overflow) == 60, "cargo unloading must respect installed terminal storage capacity")
	_expect(int(capped.cargo_revenue) == 500, "port must only earn revenue for cargo actually stored")
	print("PORT OPERATIONS TESTS: PASS (facility registration, finite warehouse capacity, exclusive docking, cargo overflow, passenger capacity, revenue, departure and save/load round-trip, berth return and cargo state)")
	quit(1 if _failed else 0)
