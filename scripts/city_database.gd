extends Node
## Offline-first SQLite persistence. The legacy JSON store remains the recovery source
## until migration and Android validation have both succeeded.

const DB_PATH := "user://tiger_city_local.db"
const LEGACY_SAVE := "user://tiger_city_save.json"
const LEGACY_BACKUP := "user://tiger_city_save.bak"
const DB_SCHEMA_VERSION := 1

var _db: Object
var database_path := DB_PATH
var available := false
var last_error := ""

func _exit_tree() -> void:
	shutdown()

func configure_database_path(path: String) -> void:
	if not available and not path.is_empty():
		database_path = path

func initialize() -> Dictionary:
	if available:
		return {"ok": true}
	if not ClassDB.class_exists("SQLite"):
		last_error = "SQLite GDExtension is not installed (expected Godot-SQLite v4.5 for Godot 4.4.1)."
		return {"ok": false, "error": last_error}
	_db = ClassDB.instantiate("SQLite")
	if _db == null:
		last_error = "Could not instantiate SQLite."
		return {"ok": false, "error": last_error}
	_db.set("path", database_path)
	_db.set("foreign_keys", true)
	_db.set("verbosity_level", 0)
	if not bool(_db.call("open_db")):
		last_error = str(_db.get("error_message"))
		_db = null
		return {"ok": false, "error": last_error}
	for statement in [
		"PRAGMA journal_mode=WAL;",
		"PRAGMA synchronous=FULL;",
		"CREATE TABLE IF NOT EXISTS schema_migrations (version INTEGER PRIMARY KEY, applied_at TEXT NOT NULL);",
		"CREATE TABLE IF NOT EXISTS city_saves (slot TEXT PRIMARY KEY, payload TEXT NOT NULL, save_version INTEGER NOT NULL, updated_at TEXT NOT NULL, cloud_version INTEGER NOT NULL DEFAULT 0);",
		"CREATE TABLE IF NOT EXISTS sync_outbox (operation_id TEXT PRIMARY KEY, slot TEXT NOT NULL, payload TEXT NOT NULL, base_cloud_version INTEGER NOT NULL, created_at TEXT NOT NULL, attempts INTEGER NOT NULL DEFAULT 0);",
		"CREATE INDEX IF NOT EXISTS idx_sync_outbox_created ON sync_outbox(created_at);",
		"CREATE TABLE IF NOT EXISTS conflict_snapshots (conflict_id TEXT PRIMARY KEY, slot TEXT NOT NULL, local_payload TEXT NOT NULL, remote_payload TEXT NOT NULL, local_version INTEGER NOT NULL, remote_version INTEGER NOT NULL, created_at TEXT NOT NULL, resolved INTEGER NOT NULL DEFAULT 0);"
	]:
		if not _query(statement):
			last_error = _db_error()
			_db.call("close_db")
			_db = null
			return {"ok": false, "error": last_error}
	if not _query_with_bindings(
		"INSERT OR IGNORE INTO schema_migrations(version, applied_at) VALUES(?, ?);",
		[DB_SCHEMA_VERSION, Time.get_datetime_string_from_system(true)]
	):
		last_error = _db_error()
		return {"ok": false, "error": last_error}
	available = true
	return {"ok": true, "path": database_path}

func save_city(payload: Dictionary, save_version: int, slot := "primary") -> Dictionary:
	if not available:
		return {"ok": false, "error": "SQLite is not initialized"}
	if not payload.has("items") or typeof(payload.get("items")) != TYPE_ARRAY:
		return {"ok": false, "error": "Invalid city payload"}
	var encoded := JSON.stringify(payload)
	var timestamp := Time.get_datetime_string_from_system(true) + "." + str(Time.get_ticks_usec())
	var base_cloud_version := _cloud_version(slot) + _pending_operation_count(slot)
	var operation_id := "%s-%s-%s" % [slot, str(Time.get_ticks_usec()), str(randi())]
	if not _query("BEGIN IMMEDIATE;"):
		return {"ok": false, "error": _db_error()}
	var saved := _query_with_bindings(
		"INSERT INTO city_saves(slot,payload,save_version,updated_at) VALUES(?,?,?,?) ON CONFLICT(slot) DO UPDATE SET payload=excluded.payload,save_version=excluded.save_version,updated_at=excluded.updated_at;",
		[slot, encoded, save_version, timestamp]
	)
	var queued := saved and _query_with_bindings(
		"INSERT INTO sync_outbox(operation_id,slot,payload,base_cloud_version,created_at) VALUES(?,?,?,?,?);",
		[operation_id, slot, encoded, base_cloud_version, timestamp]
	)
	if not saved or not queued:
		_query("ROLLBACK;")
		return {"ok": false, "error": _db_error()}
	if not _query("COMMIT;"):
		_query("ROLLBACK;")
		return {"ok": false, "error": _db_error()}
	return {"ok": true, "operation_id": operation_id, "queued_for_sync": true}

func load_city(slot := "primary") -> Dictionary:
	if not available:
		return {"ok": false, "error": "SQLite is not initialized"}
	if not _query_with_bindings("SELECT payload, save_version, updated_at, cloud_version FROM city_saves WHERE slot=? LIMIT 1;", [slot]):
		return {"ok": false, "error": _db_error()}
	var rows: Array = _db.get("query_result")
	if rows.is_empty():
		return {"ok": false, "not_found": true}
	var parsed = JSON.parse_string(str(rows[0].get("payload", "")))
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("items") or typeof(parsed.items) != TYPE_ARRAY:
		return {"ok": false, "error": "SQLite city payload failed validation"}
	return {"ok": true, "data": parsed, "save_version": int(rows[0].get("save_version", 0)), "cloud_version": int(rows[0].get("cloud_version", 0))}

func pending_operations(limit := 50) -> Array:
	if not available:
		return []
	if not _query_with_bindings("SELECT operation_id,slot,payload,base_cloud_version,created_at,attempts FROM sync_outbox ORDER BY rowid ASC LIMIT ?;", [clampi(limit, 1, 500)]):
		last_error = _db_error()
		return []
	return _db.get("query_result")

func mark_operation_synced(operation_id: String, cloud_version: int) -> Dictionary:
	if not available:
		return {"ok": false, "error": "SQLite is not initialized"}
	if not _query("BEGIN IMMEDIATE;"):
		return {"ok": false, "error": _db_error()}
	var updated := _query_with_bindings("UPDATE city_saves SET cloud_version=? WHERE slot=(SELECT slot FROM sync_outbox WHERE operation_id=?);", [cloud_version, operation_id])
	var removed := updated and _query_with_bindings("DELETE FROM sync_outbox WHERE operation_id=?;", [operation_id])
	if not updated or not removed or not _query("COMMIT;"):
		_query("ROLLBACK;")
		return {"ok": false, "error": _db_error()}
	return {"ok": true}

func record_conflict(slot: String, local_payload: Dictionary, remote_payload: Dictionary, local_version: int, remote_version: int) -> Dictionary:
	if not available:
		return {"ok": false, "error": "SQLite is not initialized"}
	var local_encoded := JSON.stringify(local_payload)
	var remote_encoded := JSON.stringify(remote_payload)
	if _query_with_bindings(
		"SELECT conflict_id FROM conflict_snapshots WHERE slot=? AND local_payload=? AND remote_payload=? AND resolved=0 LIMIT 1;",
		[slot, local_encoded, remote_encoded]
	):
		var existing: Array = _db.get("query_result")
		if not existing.is_empty():
			return {"ok": true, "conflict_id": str(existing[0].get("conflict_id", "")), "duplicate": true}
	var conflict_id := "%s-%s-%s" % [slot, str(Time.get_ticks_usec()), str(randi())]
	var ok := _query_with_bindings(
		"INSERT INTO conflict_snapshots(conflict_id,slot,local_payload,remote_payload,local_version,remote_version,created_at) VALUES(?,?,?,?,?,?,?);",
		[conflict_id, slot, local_encoded, remote_encoded, local_version, remote_version, Time.get_datetime_string_from_system(true)]
	)
	return {"ok": ok, "conflict_id": conflict_id, "error": "" if ok else _db_error()}

func list_unresolved_conflicts(limit := 20) -> Array:
	if not available:
		return []
	if not _query_with_bindings("SELECT conflict_id,slot,local_payload,remote_payload,local_version,remote_version,created_at FROM conflict_snapshots WHERE resolved=0 ORDER BY created_at ASC LIMIT ?;", [clampi(limit, 1, 100)]):
		last_error = _db_error()
		return []
	return _db.get("query_result")

func resolve_conflict(conflict_id: String, chosen_payload: Dictionary, save_version: int) -> Dictionary:
	if not available:
		return {"ok": false, "error": "SQLite is not initialized"}
	if not chosen_payload.has("items") or typeof(chosen_payload.get("items")) != TYPE_ARRAY:
		return {"ok": false, "error": "Invalid conflict resolution payload"}
	if not _query_with_bindings("SELECT slot,remote_version FROM conflict_snapshots WHERE conflict_id=? AND resolved=0 LIMIT 1;", [conflict_id]):
		return {"ok": false, "error": _db_error()}
	var rows: Array = _db.get("query_result")
	if rows.is_empty():
		return {"ok": false, "error": "Conflict does not exist or is already resolved"}
	var slot := str(rows[0].get("slot", "primary"))
	var remote_version := int(rows[0].get("remote_version", 0))
	var timestamp := Time.get_datetime_string_from_system(true)
	var operation_id := "%s-resolution-%s-%s" % [slot, str(Time.get_ticks_usec()), str(randi())]
	if not _query("BEGIN IMMEDIATE;"):
		return {"ok": false, "error": _db_error()}
	var encoded := JSON.stringify(chosen_payload)
	# The chosen resolution is a complete city snapshot. Older queued snapshots for
	# this slot are superseded and must not be replayed against the new cloud version.
	var cleared_queue := _query_with_bindings("DELETE FROM sync_outbox WHERE slot=?;", [slot])
	var save_ok := cleared_queue and _query_with_bindings(
		"INSERT INTO city_saves(slot,payload,save_version,updated_at,cloud_version) VALUES(?,?,?,?,?) ON CONFLICT(slot) DO UPDATE SET payload=excluded.payload,save_version=excluded.save_version,updated_at=excluded.updated_at,cloud_version=excluded.cloud_version;",
		[slot, encoded, save_version, timestamp, remote_version]
	)
	var queue_ok := save_ok and _query_with_bindings(
		"INSERT INTO sync_outbox(operation_id,slot,payload,base_cloud_version,created_at) VALUES(?,?,?,?,?);",
		[operation_id, slot, encoded, remote_version, timestamp]
	)
	var resolved_ok := queue_ok and _query_with_bindings("UPDATE conflict_snapshots SET resolved=1 WHERE conflict_id=?;", [conflict_id])
	if not resolved_ok or not _query("COMMIT;"):
		_query("ROLLBACK;")
		return {"ok": false, "error": _db_error()}
	var loop := Engine.get_main_loop()
	if loop is SceneTree:
		var cloud_sync: Node = loop.root.get_node_or_null("CityCloudSync")
		if cloud_sync != null and bool(cloud_sync.call("is_configured")):
			cloud_sync.call("sync_pending")
	return {"ok": true, "operation_id": operation_id, "base_cloud_version": remote_version}

func increment_attempt(operation_id: String) -> void:
	if available:
		_query_with_bindings("UPDATE sync_outbox SET attempts=attempts+1 WHERE operation_id=?;", [operation_id])

func _pending_operation_count(slot: String) -> int:
	if not _query_with_bindings("SELECT COUNT(*) AS total FROM sync_outbox WHERE slot=?;", [slot]):
		return 0
	var rows: Array = _db.get("query_result")
	return int(rows[0].get("total", 0)) if not rows.is_empty() else 0

func _cloud_version(slot: String) -> int:
	if not _query_with_bindings("SELECT cloud_version FROM city_saves WHERE slot=? LIMIT 1;", [slot]):
		return 0
	var rows: Array = _db.get("query_result")
	return int(rows[0].get("cloud_version", 0)) if not rows.is_empty() else 0

func _query(statement: String) -> bool:
	return bool(_db.call("query", statement))

func _query_with_bindings(statement: String, bindings: Array) -> bool:
	return bool(_db.call("query_with_bindings", statement, bindings))

func _db_error() -> String:
	return str(_db.get("error_message")) if _db != null else last_error

func shutdown() -> void:
	if _db != null:
		_db.call("close_db")
	_db = null
	available = false
