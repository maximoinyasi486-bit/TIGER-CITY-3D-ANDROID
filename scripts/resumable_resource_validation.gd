extends SceneTree
## Validates imported resources in one Godot process and checkpoints after every asset.
## The editor import itself remains single-owner; this stage never starts a second importer.

const CHECKPOINT_PATH := "res://.godot/ultra-import-checkpoint.json"
const MANIFEST_PATH := "res://.godot/ultra-import-manifest.json"
const VALIDATOR_VERSION := "ultra-import-v1"

var checkpoint: Dictionary = {}
var entries: Dictionary = {}
var validated := 0
var skipped := 0
var failed := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var manifest := _read_json(MANIFEST_PATH)
	checkpoint = _read_json(CHECKPOINT_PATH)
	entries = checkpoint.get("entries", {})
	if manifest.is_empty() or checkpoint.is_empty():
		push_error("ULTRA_IMPORT_CHECKPOINT_MISSING")
		quit(2)
		return

	for asset_variant in manifest.get("assets", []):
		var asset: Dictionary = asset_variant
		var asset_id := str(asset.get("id", ""))
		var fingerprint := str(asset.get("fingerprint", ""))
		var old: Dictionary = entries.get(asset_id, {})
		if old.get("status", "") == "validated" and old.get("fingerprint", "") == fingerprint and old.get("validator_version", "") == VALIDATOR_VERSION:
			skipped += 1
			continue

		old["status"] = "importing"
		old["stage"] = "resource_validation"
		old["fingerprint"] = fingerprint
		old["attempts"] = int(old.get("attempts", 0)) + 1
		old["last_attempt_at"] = Time.get_datetime_string_from_system(true)
		var started_msec := Time.get_ticks_msec()
		entries[asset_id] = old
		_write_checkpoint()

		var result := _validate_asset(asset)
		if bool(result.get("ok", false)):
			old["status"] = "validated"
			old["validator_version"] = VALIDATOR_VERSION
			old["validated_at"] = Time.get_datetime_string_from_system(true)
			old["error"] = ""
			old["error_excerpt"] = ""
			old["exit_code"] = 0
			validated += 1
		else:
			old["status"] = "failed"
			old["error"] = str(result.get("error", "unknown validation error"))
			old["error_excerpt"] = old["error"].substr(0, 500)
			old["failed_at"] = Time.get_datetime_string_from_system(true)
			old["exit_code"] = 1
			failed += 1
		old["duration_ms"] = Time.get_ticks_msec() - started_msec
		entries[asset_id] = old
		_write_checkpoint()
		print("ULTRA_IMPORT_ASSET status=%s id=%s" % [old["status"], asset_id])

	checkpoint["entries"] = entries
	checkpoint["updated_at"] = Time.get_datetime_string_from_system(true)
	checkpoint["summary"] = {
		"total": entries.size(),
		"validated": validated + skipped,
		"skipped_verified": skipped,
		"failed": failed,
		"pending": entries.size() - validated - skipped - failed,
	}
	_write_checkpoint()
	print("ULTRA_IMPORT_VALIDATION total=%d validated=%d skipped=%d failed=%d" % [entries.size(), validated, skipped, failed])
	quit(1 if failed > 0 else 0)

func _validate_asset(asset: Dictionary) -> Dictionary:
	var godot_path := str(asset.get("godot_path", ""))
	var kind := str(asset.get("kind", ""))
	if godot_path.is_empty() or not ResourceLoader.exists(godot_path):
		return {"ok": false, "error": "missing resource: %s" % godot_path}
	var resource = ResourceLoader.load(godot_path)
	if resource == null:
		return {"ok": false, "error": "ResourceLoader returned null: %s" % godot_path}
	if kind in ["glb", "gltf", "tscn"]:
		var packed := resource as PackedScene
		if packed == null:
			return {"ok": false, "error": "not a PackedScene: %s" % godot_path}
		var instance := packed.instantiate()
		if instance == null:
			return {"ok": false, "error": "PackedScene instantiate returned null: %s" % godot_path}
		if not instance is Node3D:
			instance.queue_free()
			return {"ok": false, "error": "root is not Node3D: %s" % godot_path}
		if kind in ["glb", "gltf"] and _count_meshes(instance) == 0:
			instance.queue_free()
			return {"ok": false, "error": "no MeshInstance3D descendants: %s" % godot_path}
		instance.queue_free()
	return {"ok": true}

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed as Dictionary if parsed is Dictionary else {}

func _write_checkpoint() -> void:
	checkpoint["entries"] = entries
	checkpoint["updated_at"] = Time.get_datetime_string_from_system(true)
	var temp_path := CHECKPOINT_PATH + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("ULTRA_IMPORT_CHECKPOINT_WRITE_FAILED: %s" % temp_path)
		return
	file.store_string(JSON.stringify(checkpoint, "\t") + "\n")
	file.close()
	if FileAccess.file_exists(CHECKPOINT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CHECKPOINT_PATH))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path), ProjectSettings.globalize_path(CHECKPOINT_PATH))
