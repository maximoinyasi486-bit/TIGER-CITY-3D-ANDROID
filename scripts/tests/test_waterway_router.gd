extends SceneTree

const Waterways = preload("res://scripts/waterway_router.gd")
const CoastalAssets = preload("res://scripts/coastal_asset_library.gd")

func _initialize() -> void:
	call_deferred("_run")

func _expect(value: bool, message: String) -> void:
	if not value:
		push_error("WATERWAY ROUTER TEST FAILED: " + message)
		quit(1)

func _run() -> void:
	var straight := {"0:0": Vector3(0, 0, 0), "1:0": Vector3(4, 0, 0), "2:0": Vector3(8, 0, 0)}
	_expect(Waterways.find_path(straight, "0:0", "2:0") == ["0:0", "1:0", "2:0"], "straight channel should route all cells")
	var bend := {"0:0": Vector3.ZERO, "1:0": Vector3(4, 0, 0), "1:1": Vector3(4, 0, 4), "2:1": Vector3(8, 0, 4)}
	_expect(Waterways.find_path(bend, "0:0", "2:1") == ["0:0", "1:0", "1:1", "2:1"], "turning channel should route around the bend")
	var split := {"0:0": Vector3.ZERO, "1:0": Vector3(4, 0, 0), "8:8": Vector3(32, 0, 32)}
	_expect(Waterways.find_path(split, "0:0", "8:8").is_empty(), "disconnected waterways must not invent a route")
	_expect(Waterways.nearest_key(bend, Vector3(3.8, 0, 0.2)) == "1:0", "nearest channel node should be selected")
	var elevation_variant := {"0:0": Vector3(0, 80, 0), "1:0": Vector3(4, 0, 0)}
	_expect(Waterways.nearest_key(elevation_variant, Vector3(0.1, 0, 0)) == "0:0", "nearest waterway cell must use horizontal distance, not terrain elevation")
	_expect(Waterways.farthest_reachable_key(bend, "0:0") == "2:1", "farthest reachable endpoint should be deterministic")
	_expect(Waterways.find_path(bend, "missing", "2:1").is_empty(), "unknown start should return no path")
	_expect(not Waterways.has_clearance(Vector3(1, 0, 0), [Vector3.ZERO], 2.2), "nearby vessel must block unsafe passing")
	_expect(Waterways.has_clearance(Vector3(4, 0, 0), [Vector3.ZERO], 2.2), "separated vessel must allow safe passing")
	_expect(Waterways.has_width_clearance(2.0, 3.0, 0.4), "channel should fit vessel beam and side margins")
	_expect(not Waterways.has_width_clearance(2.0, 2.6, 0.4), "narrow channel must reject an oversized vessel")
	_expect(not Waterways.has_width_clearance(0.0, 4.0), "invalid vessel beam must be rejected")
	var widths := {"0:0": 2.05, "1:0": 4.35, "2:0": 2.85}
	_expect(Waterways.path_has_width_clearance(["1:0", "2:0"], widths, 2.0, 0.4), "route must fit its narrowest actual canal segment")
	_expect(not Waterways.path_has_width_clearance(["0:0", "1:0"], widths, 2.0, 0.4), "route must reject a narrow segment even when later segments are wide")
	_expect(not Waterways.path_has_width_clearance(["missing"], widths, 1.0), "route must reject missing width metadata")
	var bend_widths := {"0:0": 2.85, "1:0": 2.85, "1:1": 4.35, "2:1": 2.85}
	_expect(Waterways.path_has_width_clearance(["0:0", "1:0", "1:1", "2:1"], bend_widths, 2.0, 0.4), "boat should fit a player-built bend and T-junction width profile")
	_expect(not Waterways.path_has_width_clearance(["0:0", "1:0", "1:1", "2:1"], bend_widths, 3.2, 0.4), "wide vessel must be rejected by the narrowest segment")
	var good_berth_route: Array[Vector3] = [Vector3(0, 0, 0), Vector3(0, 0, 4), Vector3(0, 0, 8)]
	_expect(Waterways.has_berth_approach(good_berth_route, Vector3(0, 0, 8), Vector3(0, 0, 1), 3.0), "straight aligned berth approach should be accepted")
	_expect(not Waterways.has_berth_approach(good_berth_route, Vector3(0, 0, 8), Vector3(1, 0, 0), 3.0), "sideways berth approach should be rejected")
	_expect(not Waterways.has_berth_approach([Vector3.ZERO], Vector3.ZERO, Vector3.FORWARD), "berth approach requires a route leg")
	var coastal_models := ["ocean_wave_tile", "canal_tile", "beach_strip", "container_gantry_crane", "lighthouse", "cargo_ship", "wooden_pier", "ocean_buoy", "overhead_crane", "shoreline_rocks"]
	for model_kind in coastal_models:
		_expect(CoastalAssets.has_asset(model_kind), "coastal model resource path must exist: " + model_kind)
		var coastal_model := CoastalAssets.instantiate_asset(model_kind)
		_expect(coastal_model != null, "coastal model must import as a Node3D scene: " + model_kind)
		if coastal_model != null:
			var fit_factor := CoastalAssets.fit_model(coastal_model, 4.0)
			_expect(fit_factor > 0.0 and is_finite(fit_factor), "coastal model must have valid bounds: " + model_kind)
			coastal_model.free()
	print("WATERWAY + COASTAL ASSET TESTS: PASS (routing, clearance and 10 imported coastal models)")
	quit(0)
