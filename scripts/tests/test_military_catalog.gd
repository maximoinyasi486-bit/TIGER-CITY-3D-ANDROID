extends SceneTree
const MilitaryCatalog = preload("res://scripts/military/military_catalog.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var entries := MilitaryCatalog.get_catalog(50)
	assert(not entries.is_empty(), "Military catalogue must not be empty")
	var ids: Dictionary = {}
	for entry in entries:
		var item_id := str(entry.get("id", ""))
		assert(not item_id.is_empty(), "Every military catalogue entry needs a stable ID")
		assert(not ids.has(item_id), "Duplicate military catalogue ID: " + item_id)
		ids[item_id] = true
		if str(entry.get("model", "")).is_empty():
			assert(not bool(entry.get("asset_approved", true)), "Unacquired assets must never be approved: " + item_id)
		assert(str(entry.get("asset_quality", "")) == "prototype_low_poly", "Existing GLBs must not be falsely approved as photorealistic")
		assert(not bool(entry.get("asset_approved", true)), "Prototype assets must remain unapproved")
	var report := MilitaryCatalog.get_asset_quality_report()
	assert(int(report.get("catalogue_entries", 0)) == entries.size(), "Quality report entry count mismatch")
	assert(int(report.get("unique_model_paths", 0)) > 0, "Existing prototype models should be inventoried")
	assert((report.get("shared_model_entries", []) as Array).size() > 0, "Existing reused prototype models should be detected")
	assert(report.get("status") == "prototype_assets_require_replacement", "Quality report must expose prototype status")
	print("Military catalogue asset metadata tests passed: %d entries, %d unique model paths, %d shared entries." % [
		entries.size(),
		int(report.get("unique_model_paths", 0)),
		(report.get("shared_model_entries", []) as Array).size()
	])
	quit(0)
