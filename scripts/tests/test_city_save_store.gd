extends SceneTree

const CitySaveStore = preload("res://scripts/city_save_store.gd")
const ROOT := "user://tiger_city_save_regression"
const PRIMARY := ROOT + "/city.json"
const TEMP := ROOT + "/city.tmp"
const BACKUP := ROOT + "/city.bak"

func _initialize() -> void:
	call_deferred("_run_tests")

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("CITY SAVE REGRESSION FAILED: " + message)
		quit(1)

func _write_text(path: String, value: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	_check(file != null, "could not open test fixture " + path)
	if file == null:
		return
	file.store_string(value)
	file.close()

func _run_tests() -> void:
	var absolute_root := ProjectSettings.globalize_path(ROOT)
	DirAccess.make_dir_recursive_absolute(absolute_root)
	for path in [PRIMARY, TEMP, BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var first := {"version": 4, "money": 1000, "items": [{"kind": "road", "x": 0.0, "z": 0.0}]}
	var second := {"version": 4, "money": 2000, "items": [{"kind": "park", "x": 4.0, "z": 0.0}]}
	var third := {"version": 4, "money": 3000, "items": [{"kind": "school", "x": 8.0, "z": 0.0}]}

	var result := CitySaveStore.write_atomic(first, PRIMARY, TEMP, BACKUP)
	_check(bool(result.get("ok", false)), "first save should create a valid primary")
	var loaded := CitySaveStore.read_best(PRIMARY, BACKUP)
	_check(bool(loaded.get("ok", false)) and int(loaded.data.money) == 1000, "primary save should load")

	result = CitySaveStore.write_atomic(second, PRIMARY, TEMP, BACKUP)
	_check(bool(result.get("ok", false)), "second save should replace primary")
	_check(int(CitySaveStore.read_best(PRIMARY, BACKUP).data.money) == 2000, "new primary should contain second save")
	_check(int(CitySaveStore.read_best(BACKUP, PRIMARY).data.money) == 1000, "previous valid save should remain as backup")

	_write_text(PRIMARY, "{ this is not valid JSON")
	loaded = CitySaveStore.read_best(PRIMARY, BACKUP)
	_check(bool(loaded.get("ok", false)) and bool(loaded.get("recovered", false)), "corrupt primary should recover from backup")
	_check(int(loaded.data.money) == 1000, "corrupt primary recovery must return the previous known-good save")

	result = CitySaveStore.write_atomic(third, PRIMARY, TEMP, BACKUP)
	_check(bool(result.get("ok", false)), "new save should replace corrupt primary")
	_check(int(CitySaveStore.read_best(PRIMARY, BACKUP).data.money) == 3000, "new primary should be valid after replacing corrupt file")
	_check(int(CitySaveStore.read_best(BACKUP, PRIMARY).data.money) == 1000, "writing over corrupt primary must not destroy known-good backup")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(PRIMARY))
	loaded = CitySaveStore.read_best(PRIMARY, BACKUP)
	_check(bool(loaded.get("ok", false)) and bool(loaded.get("recovered", false)), "missing primary should recover from backup")
	_check(int(loaded.data.money) == 1000, "missing primary recovery should preserve backup contents")

	_write_text(BACKUP, "[]")
	loaded = CitySaveStore.read_best(PRIMARY, BACKUP)
	_check(bool(loaded.get("ok", false)) and str(loaded.get("source", "")) == "sqlite", "invalid JSON generations should recover from the validated SQLite copy")
	_check(int(loaded.get("data", {}).get("money", 0)) == 1000, "SQLite fallback should preserve the last known-good city snapshot")

	for path in [PRIMARY, TEMP, BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(absolute_root)
	print("CITY SAVE REGRESSION: PASS (atomic write, backup rotation, corrupt/missing recovery)")
	quit(0)
