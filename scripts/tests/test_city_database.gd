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
		var path: String = TEST_DB + str(suffix)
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
	var operation_id := str(saved.get("operation_id", ""))
	var next_city := {"version": 6, "money": 5000, "items": [{"kind": "park", "x": 4.0, "z": 0.0}]}
	var second_save: Dictionary = store.save_city(next_city, 6)
	_check(bool(second_save.get("ok", false)), "second offline city save must be queued")
	var pending: Array = store.pending_operations()
	_check(pending.size() == 2, "consecutive offline saves must both remain queued")
	_check(not operation_id.is_empty() and str(pending[0].get("operation_id", "")) == operation_id, "first outbox operation id must match save result")
	_check(int(pending[0].get("base_cloud_version", -1)) == 0, "first offline operation must target cloud version zero")
	_check(int(pending[1].get("base_cloud_version", -1)) == 1, "second offline operation must target the next queued cloud version")
	var remote_city := {"version": 6, "money": 9999, "items": []}
	var conflict: Dictionary = store.record_conflict("primary", next_city, remote_city, 2, 3)
	_check(bool(conflict.get("ok", false)), "conflicting snapshots must be preserved")
	var duplicate_conflict: Dictionary = store.record_conflict("primary", next_city, remote_city, 2, 3)
	_check(str(duplicate_conflict.get("conflict_id", "")) == str(conflict.get("conflict_id", "")), "repeated conflict detection must reuse the unresolved snapshot")
	var conflicts: Array = store.list_unresolved_conflicts()
	_check(conflicts.size() == 1, "unresolved conflict must be queryable")
	if not conflicts.is_empty():
		var local_snapshot = JSON.parse_string(str(conflicts[0].get("local_payload", "")))
		var remote_snapshot = JSON.parse_string(str(conflicts[0].get("remote_payload", "")))
		_check(int(local_snapshot.get("money", 0)) == 5000, "local conflict snapshot must remain intact")
		_check(int(remote_snapshot.get("money", 0)) == 9999, "remote conflict snapshot must remain intact")
		var resolution: Dictionary = store.resolve_conflict(str(conflicts[0].get("conflict_id", "")), remote_city, 6)
		_check(bool(resolution.get("ok", false)), "explicit conflict resolution must be transactional")
		_check(store.list_unresolved_conflicts().is_empty(), "resolved conflict must no longer appear unresolved")
		_check(store.pending_operations().size() == 1, "conflict resolution must replace stale queued snapshots with one fresh operation")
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
