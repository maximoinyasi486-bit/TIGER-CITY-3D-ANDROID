extends SceneTree

const CityDatabase = preload("res://scripts/city_database.gd")
const TEST_DB := "user://tiger_city_database_regression.db"

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("CITY DATABASE TEST FAILED: " + message)

func _run() -> void:
	for suffix in ["", "-wal", "-shm"]:
		var path := TEST_DB + suffix
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var store := CityDatabase.new()
	store.configure_database_path(TEST_DB)
	var init_result: Dictionary = store.initialize()
	_check(bool(init_result.get("ok", false)), "SQLite extension must initialize: " + str(init_result.get("error", "")))
	if not bool(init_result.get("ok", false)):
		store.free()
		quit(1)
		return
	var city := {"version": 6, "money": 4567, "items": [{"kind": "road", "x": 0.0, "z": 4.0}]}
	var saved: Dictionary = store.save_city(city, 6)
	_check(bool(saved.get("ok", false)), "city payload must save transactionally")
	var loaded: Dictionary = store.load_city()
	_check(bool(loaded.get("ok", false)), "saved city must load")
	_check(int(loaded.get("data", {}).get("money", 0)) == 4567, "loaded city must preserve money")
	_check(loaded.get("data", {}).get("items", []).size() == 1, "loaded city must preserve placed items")
	var pending: Array = store.pending_operations()
	_check(pending.size() == 1, "each local save must create one sync outbox operation")
	var operation_id := str(saved.get("operation_id", ""))
	_check(not operation_id.is_empty() and str(pending[0].get("operation_id", "")) == operation_id, "outbox operation id must match save result")
	var conflict: Dictionary = store.record_conflict("primary", city, {"version": 6, "money": 9999, "items": []}, 2, 3)
	_check(bool(conflict.get("ok", false)), "conflicting snapshots must be preserved")
	_check(store.pending_operations().size() == 1, "recording conflict must not discard pending local operation")
	store.shutdown()
	store.free()
	for suffix in ["", "-wal", "-shm"]:
		var path := TEST_DB + suffix
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if failures > 0:
		quit(1)
	else:
		print("CITY_DATABASE_TESTS_PASSED")
		quit(0)
