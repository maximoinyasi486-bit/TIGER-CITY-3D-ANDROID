extends SceneTree

const MilitaryServiceScript = preload("res://scripts/military/military_service.gd")

var treasury := 1000000
var placement_calls := 0
var registration_calls := 0
var failed := false

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var service: Node = MilitaryServiceScript.new()
	root.add_child(service)
	service.configure_integrations(
		Callable(self, "_get_treasury"),
		Callable(self, "_set_treasury"),
		Callable(self, "_validate_placement"),
		Callable(self, "_register_unit"),
		Callable(self, "_register_unit"),
		Callable(self, "_register_unit")
	)
	_check(service.integrations_ready(), "City adapters should be configured")
	_test_catalog(service)
	_test_asset_backed_purchases(service)
	_test_state_round_trip(service)
	if failed:
		push_error("MILITARY SERVICE TESTS FAILED")
		quit(1)
	else:
		print("MILITARY SERVICE TESTS PASSED")
		quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)

func _get_treasury() -> int:
	return treasury

func _set_treasury(value: int) -> void:
	treasury = value

func _validate_placement(_item: Dictionary, _position: Vector2i) -> bool:
	placement_calls += 1
	return true

func _register_unit(_item: Dictionary, _record: Dictionary) -> void:
	registration_calls += 1

func _test_catalog(service: Node) -> void:
	var catalog: Array = service.get_catalog()
	_check(catalog.size() == 34, "Expected 28 land, sea and air military entries")
	var domains := {}
	for entry in catalog:
		_check(int(entry.get("cost", 0)) > 0, "Every military entry needs a positive cost")
		_check(int(entry.get("unlock_level", 0)) >= 1, "Every military entry needs an unlock level")
		if str(entry.get("model", "")).is_empty():
			_check(not bool(entry.get("asset_approved", true)), "Pending asset entries must remain unapproved")
		domains[str(entry.get("domain", ""))] = true
	_check(domains.size() == 3 and domains.has("land") and domains.has("sea") and domains.has("air"), "All three military domains must be represented")

func _test_asset_backed_purchases(service: Node) -> void:
	service.set_city_level(1)
	_check(service.can_build("patrol_jeep").get("reason") == "locked", "Locked units must remain unavailable")
	service.set_city_level(50)
	for entry in service.get_catalog():
		var model_path := str(entry.get("model", ""))
		if model_path.is_empty():
			continue
		_check(FileAccess.file_exists(model_path), "Missing military GLB for " + str(entry.get("id", "")))
	var check: Dictionary = service.can_build("army_headquarters")
	_check(bool(check.get("ok", false)), "Army headquarters GLB should be purchasable: " + str(check))
	var before := treasury
	var built: bool = service.build_installation("army_headquarters", Vector2i(1, 1))
	_check(built, "Installation purchase should succeed")
	_check(treasury == before - 180000, "Installation must debit the shared city treasury")
	_check(placement_calls == 1, "Installation must use the city placement validator")
	before = treasury
	var purchased: bool = service.purchase_vehicle("fighter_jet")
	_check(purchased, "Fighter jet purchase should succeed")
	_check(treasury == before - 320000, "Vehicle must debit the shared city treasury")
	_check(registration_calls == 1, "Vehicle must be registered with its domain adapter")

func _test_state_round_trip(service: Node) -> void:
	service.restore_state({
		"city_level": 22,
		"installations": [{"id": "naval_base", "grid_position": Vector2i(3, 4), "upgrade_level": 9, "active": true}, {"id": "not_a_real_base"}],
		"vehicles": [{"id": "submarine", "domain": "sea", "active": true}, {"id": "unknown_vehicle"}],
		"trained_personnel": 120,
		"assigned_personnel": 80,
		"last_upkeep": 4200
	})
	var state: Dictionary = service.serialize_state()
	_check(int(state.get("city_level", 0)) == 22, "City level must survive save/load")
	var installations: Array = state.get("installations", [])
	var vehicles: Array = state.get("vehicles", [])
	_check(installations.size() == 1, "Unknown installations must be discarded")
	if not installations.is_empty():
		_check(int(installations[0].get("upgrade_level", 0)) == 3, "Upgrade levels must clamp to 1-3")
		var saved_position: Variant = installations[0].get("grid_position", [])
		_check(saved_position is Array and saved_position.size() == 2 and int(saved_position[0]) == 3 and int(saved_position[1]) == 4, "Grid positions must serialize safely as JSON arrays")
	_check(vehicles.size() == 1, "Unknown vehicles must be discarded")
	_check(int(state.get("trained_personnel", 0)) == 120, "Trained personnel must survive save/load")
	_check(int(state.get("assigned_personnel", 0)) == 80, "Personnel assignment must survive save/load")
