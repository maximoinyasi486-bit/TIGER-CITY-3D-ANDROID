extends RefCounted
## Validated, recoverable city-save storage shared by gameplay and headless regression tests.
## SQLite is a secondary durable store during rollout; legacy JSON and its backup remain intact.

static func _database_node() -> Node:
	var loop := Engine.get_main_loop()
	if loop is SceneTree:
		return loop.root.get_node_or_null("CityDatabase")
	return null

static func _ensure_sqlite() -> Node:
	var database := _database_node()
	if database == null:
		return null
	if not bool(database.get("available")):
		var result: Dictionary = database.call("initialize")
		if not bool(result.get("ok", false)):
			return null
	return database

static func _migrate_json_to_sqlite(payload: Dictionary) -> void:
	var database := _ensure_sqlite()
	if database == null:
		return
	var existing: Dictionary = database.call("load_city")
	# JSON is written first by the established atomic-save path. If a crash happened
	# between JSON finalization and SQLite commit, repair SQLite from that newer JSON.
	var needs_migration := bool(existing.get("not_found", false))
	if bool(existing.get("ok", false)):
		needs_migration = existing.get("data", {}) != payload
	if needs_migration:
		var result: Dictionary = database.call("save_city", payload, int(payload.get("version", 0)))
		if not bool(result.get("ok", false)):
			push_warning("Could not migrate/reconcile legacy city save to SQLite: " + str(result.get("error", "")))
		else:
			var loop := Engine.get_main_loop()
			var cloud_sync: Node = null
			if loop is SceneTree:
				cloud_sync = loop.root.get_node_or_null("CityCloudSync")
			if cloud_sync != null and bool(cloud_sync.call("is_configured")):
				cloud_sync.call("sync_pending")

static func _read_valid(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	if not parsed.has("items") or typeof(parsed.get("items")) != TYPE_ARRAY:
		return {}
	return parsed

static func read_best(primary_path: String, backup_path: String) -> Dictionary:
	var primary_data := _read_valid(primary_path)
	if not primary_data.is_empty():
		if primary_path == "user://tiger_city_save.json" or backup_path == "user://tiger_city_save.json":
			_migrate_json_to_sqlite(primary_data)
		return {"ok": true, "data": primary_data, "source": primary_path, "recovered": false}
	var backup_data := _read_valid(backup_path)
	if not backup_data.is_empty():
		if primary_path == "user://tiger_city_save.json" or backup_path == "user://tiger_city_save.json":
			_migrate_json_to_sqlite(backup_data)
		return {"ok": true, "data": backup_data, "source": backup_path, "recovered": true}
	var database: Node = null
	if primary_path == "user://tiger_city_save.json" or backup_path == "user://tiger_city_save.json":
		database = _ensure_sqlite()
	if database != null:
		var sqlite_result: Dictionary = database.call("load_city")
		if bool(sqlite_result.get("ok", false)):
			var recovered_payload: Dictionary = sqlite_result.get("data", {})
			var temp_path := primary_path.get_basename() + ".tmp"
			var restore_result := write_atomic(recovered_payload, primary_path, temp_path, backup_path, false)
			if not bool(restore_result.get("ok", false)):
				push_warning("SQLite recovered the city, but JSON recovery files could not be rebuilt: " + str(restore_result.get("error", "")))
			return {"ok": true, "data": recovered_payload, "source": "sqlite", "recovered": true}
	return {"ok": false, "data": {}, "source": "", "recovered": false}

static func write_atomic(payload: Dictionary, primary_path: String, temp_path: String, backup_path: String, mirror_sqlite := true) -> Dictionary:
	if not payload.has("items") or typeof(payload.get("items")) != TYPE_ARRAY:
		return {"ok": false, "error": "refusing to write invalid city payload"}
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "cannot open temporary save (%s)" % error_string(FileAccess.get_open_error())}
	file.store_string(JSON.stringify(payload))
	file.close()
	# Never rotate the current save until the newly written temporary file can be parsed.
	if _read_valid(temp_path).is_empty():
		return {"ok": false, "error": "temporary save failed validation"}
	var directory := DirAccess.open(primary_path.get_base_dir())
	if directory == null:
		return {"ok": false, "error": "cannot access save directory"}
	var primary_name := primary_path.get_file()
	var temp_name := temp_path.get_file()
	var backup_name := backup_path.get_file()
	var primary_exists := directory.file_exists(primary_name)
	var primary_valid := not _read_valid(primary_path).is_empty()
	var backup_exists := directory.file_exists(backup_name)
	var backup_valid := not _read_valid(backup_path).is_empty()
	var rotated_primary := false
	if primary_exists:
		if primary_valid:
			# The current primary is known-good, so it becomes the new one-generation backup.
			if backup_exists:
				var remove_backup_error := directory.remove(backup_name)
				if remove_backup_error != OK:
					return {"ok": false, "error": "cannot rotate old backup (%s)" % error_string(remove_backup_error)}
			var rotate_error := directory.rename(primary_name, backup_name)
			if rotate_error != OK:
				return {"ok": false, "error": "cannot protect previous save (%s)" % error_string(rotate_error)}
			rotated_primary = true
		elif backup_valid:
			# Preserve a valid backup; discard only the unreadable/corrupt primary.
			var remove_corrupt_error := directory.remove(primary_name)
			if remove_corrupt_error != OK:
				return {"ok": false, "error": "cannot replace corrupt primary (%s)" % error_string(remove_corrupt_error)}
		else:
			# No known-good backup exists. Keep the corrupt primary as a recovery
			# candidate, but do not treat it as valid when loading.
			if backup_exists:
				var remove_invalid_backup_error := directory.remove(backup_name)
				if remove_invalid_backup_error != OK:
					return {"ok": false, "error": "cannot clear invalid backup (%s)" % error_string(remove_invalid_backup_error)}
			var preserve_error := directory.rename(primary_name, backup_name)
			if preserve_error != OK:
				return {"ok": false, "error": "cannot preserve old save (%s)" % error_string(preserve_error)}
			rotated_primary = true
	var finalize_error := directory.rename(temp_name, primary_name)
	if finalize_error != OK:
		if rotated_primary and directory.file_exists(backup_name) and not directory.file_exists(primary_name):
			var restore_error := directory.rename(backup_name, primary_name)
			if restore_error != OK:
				return {"ok": false, "error": "new save failed (%s); previous save remains in backup (%s)" % [error_string(finalize_error), error_string(restore_error)]}
		return {"ok": false, "error": "cannot finalize new save (%s)" % error_string(finalize_error)}
	# Keep the previous known-good generation as a recovery point until the next successful save.
	# SQLite is written only after the JSON save is safely finalized, so its failure
	# can never destroy or invalidate the established JSON recovery path.
	var sqlite_result := {"ok": false, "error": "SQLite autoload unavailable"}
	var database: Node = null
	if mirror_sqlite and primary_path == "user://tiger_city_save.json":
		database = _ensure_sqlite()
	if database != null:
		sqlite_result = database.call("save_city", payload, int(payload.get("version", 0)))
		var loop := Engine.get_main_loop()
		var cloud_sync: Node = null
		if loop is SceneTree:
			cloud_sync = loop.root.get_node_or_null("CityCloudSync")
		if cloud_sync != null and bool(cloud_sync.call("is_configured")):
			cloud_sync.call("sync_pending")
	return {
		"ok": true,
		"error": "",
		"backup_retained": directory.file_exists(backup_name),
		"sqlite": sqlite_result
	}
