extends SceneTree

const MilitaryCatalog = preload("res://scripts/military_catalog.gd")
const MilitaryForce = preload("res://scripts/military_force.gd")

func _initialize() -> void:
	_test_catalog_integrity_and_unlocks()
	_test_recruitment_costs_and_locks()
	_test_deployment_bounds_and_occupancy()
	_test_orders_and_save_restore()
	print("MILITARY_FORCE_TESTS_PASSED")
	quit()

func _test_catalog_integrity_and_unlocks() -> void:
	assert(MilitaryCatalog.validate_catalog().is_empty(), str(MilitaryCatalog.validate_catalog()))
	assert(MilitaryCatalog.entries().size() == 8)
	assert(MilitaryCatalog.entries_for_branch("Artillery").size() == 4)
	assert(MilitaryCatalog.is_unlocked("m777_howitzer", 7))
	assert(not MilitaryCatalog.is_unlocked("m1a2_abrams", 7))
	assert(MilitaryCatalog.is_unlocked("ural_4320_support", 5))
	assert(MilitaryCatalog.get_unit("ural_4320_support").model_path == "res://assets/models/military/vehicles/ural_4320.glb")
	assert(not MilitaryCatalog.is_unlocked("unknown_unit", 50))

func _test_recruitment_costs_and_locks() -> void:
	var state := MilitaryForce.create_state()
	var locked := MilitaryForce.recruit(state, "m1a2_abrams", 1, 100000)
	assert(not locked.ok and locked.reason == "locked")
	var poor := MilitaryForce.recruit(state, "m777_howitzer", 7, 100)
	assert(not poor.ok and poor.reason == "insufficient_funds")
	var recruited := MilitaryForce.recruit(state, "m777_howitzer", 7, 20000)
	assert(recruited.ok and recruited.cost == 9800)
	assert(recruited.treasury_after == 10200)
	assert((state.roster as Array).size() == 1)

func _test_deployment_bounds_and_occupancy() -> void:
	var state := MilitaryForce.create_state()
	var recruited := MilitaryForce.recruit(state, "m777_howitzer", 7, 20000)
	var bounds := AABB(Vector3(-16, -2, -16), Vector3(32, 4, 32))
	var outside := MilitaryForce.deploy(state, recruited.instance_id, Vector3(40, 0, 0), bounds, {})
	assert(not outside.ok and outside.reason == "outside_base_area")
	var occupied := MilitaryForce.deploy(state, recruited.instance_id, Vector3(0, 0, 0), bounds, {"0:0": true})
	assert(not occupied.ok and occupied.reason == "occupied")
	var deployed := MilitaryForce.deploy(state, recruited.instance_id, Vector3(4, 0, 4), bounds, {})
	assert(deployed.ok)
	var second := MilitaryForce.deploy(state, recruited.instance_id, Vector3(8, 0, 8), bounds, {})
	assert(not second.ok and second.reason == "not_in_reserve")

func _test_orders_and_save_restore() -> void:
	var state := MilitaryForce.create_state()
	var recruited := MilitaryForce.recruit(state, "m1a2_abrams", 8, 30000)
	var bounds := AABB(Vector3(-32, -2, -32), Vector3(64, 4, 64))
	assert(MilitaryForce.deploy(state, recruited.instance_id, Vector3(0, 0, 0), bounds, {}).ok)
	assert(MilitaryForce.issue_order(state, recruited.instance_id, "move", Vector3(12, 0, 8), bounds).ok)
	var bad_order := MilitaryForce.issue_order(state, recruited.instance_id, "attack")
	assert(not bad_order.ok and bad_order.reason == "invalid_order")
	var bad_target := MilitaryForce.issue_order(state, recruited.instance_id, "move", Vector3(90, 0, 0), bounds)
	assert(not bad_target.ok and bad_target.reason == "target_out_of_bounds")
	assert(MilitaryForce.issue_order(state, recruited.instance_id, "return_to_base").ok)
	var restored := MilitaryForce.restore(MilitaryForce.save_payload(state))
	assert((restored.roster as Array).size() == 1)
	assert(restored.roster[0].instance_id == recruited.instance_id)
	assert(restored.roster[0].status == "deployed")
	assert(restored.roster[0].order == "return_to_base")
