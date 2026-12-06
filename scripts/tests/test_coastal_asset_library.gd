extends SceneTree

const CoastalAssets = preload("res://scripts/coastal_asset_library.gd")

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		push_error("COASTAL ASSET TEST FAILED: " + message)
		quit(1)

func _run() -> void:
	var required := [
		"ocean_wave_tile", "canal_tile", "beach_strip",
		"container_gantry_crane", "lighthouse", "cargo_ship",
		"wooden_pier", "ocean_buoy", "overhead_crane", "shoreline_rocks"
	]
	for kind in required:
		_expect(CoastalAssets.has_asset(kind), "resource path must exist for " + kind)
		var model := CoastalAssets.instantiate_asset(kind)
		_expect(model != null, "asset must import as a Node3D scene for " + kind)
		if model != null:
			var fitted := CoastalAssets.fit_model(model, 4.0)
			_expect(fitted > 0.0 and is_finite(fitted), "asset must have measurable bounds and fit safely for " + kind)
			_expect(model.scale.x > 0.0 and model.scale.y > 0.0 and model.scale.z > 0.0, "fit must preserve positive model scale for " + kind)
			model.free()
	print("COASTAL ASSET TESTS: PASS (10 source models load as scenes and have usable bounds)")
	quit(0)
