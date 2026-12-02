extends SceneTree

const MilitaryServiceScript = preload("res://scripts/military/military_service.gd")
const MilitaryCatalog = preload("res://scripts/military/military_catalog.gd")

var treasury := 1000000
var placement_calls := 0
var registration_calls := 0

func _initialize() -> void:
	var service = MilitaryServiceScript.new()
	root.add_child(service)
	service.configure_integrations(
		Callable(self, "_get_treasury"),
		Callable(self, "_set_treasury"),
		Callable(self, "_validate_placement"),
		Callable(self, "_register_unit"),
		Callable(self, "_register_unit"),
		Callable(self, "_register_unit")
	)
	assert(service.integrations_ready(), "All required city adapters must be configured")
	_test_catalog(service)
	_test_asset_backed_purchases(service)
	_test_state_round_trip(service)
	print("MILITARY SERVICE TESTS PASSED")
	quit()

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
	assert(catalog.size() == 28, "Expected 28 land, sea and air military entries")
	var domains := {}
	for entry in catalog:
		assert(int(entry.get("cost", 0)) > 0)
		assert(int(entry.get("unlock_level", 0)) >= 1)
		assert(not str(entry.get("model", "")).is_empty())
		domains[str(entry.get("domain", ""))] = true
	assert(domains.size() == 3 and domains.has("land") and domains.has("sea") and domains.has("air"))

func _test_asset_backed_purchases(service: Node) -> void:
	service.set_city_level(1)
	assert(service.can_build("patrol_jeep").get("reason") == "locked")
	service.set_city_level(50)
	for entry in service.get_catalog():
		assert(FileAccess.file_exists(str(entry.get("model", ""))), "Missing military GLB for " + str(entry.get("id", "")))
	var check: Dictionary = service.can_build("army_headquarters")
	assert(check.get("ok", false), "Licensed GLB-backed installation should be purchasable")
	var before := treasury
	assert(service.build_installation("army_headquarters", Vector2i(1, 1)))
	assert(treasury == before - 180000, "Installation must debit the shared city treasury")
	assert(placement_calls == 1, "Installation must use the city placement validator")
	before = treasury
	assert(service.purchase_vehicle("fighter_jet"))
	assert(treasury == before - 320000, "Vehicle must debit the shared city treasury")
	assert(registration_calls == 1, "Vehicle must be registered with its domain movement adapter")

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
	assert(state.city_level == 22)
	assert(state.installations.size() == 1)
	assert(state.installations[0].upgrade_level == 3, "Upgrade levels must be clamped to 1-3")
	assert(state.vehicles.size() == 1)
	assert(state.trained_personnel == 120)
	assert(state.assigned_personnel == 80)
