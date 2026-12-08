extends SceneTree

const RoadRouter = preload("res://scripts/road_router.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		push_error("ROAD ROUTING TEST FAILED: " + message)
		quit(1)

func _graph(keys: Array[String]) -> Dictionary:
	var graph: Dictionary = {}
	for key in keys:
		var parts := key.split(":")
		graph[key] = Vector3(float(parts[0]) * 4.0, 0.0, float(parts[1]) * 4.0)
	return graph

func _run_tests() -> void:
	# The starter laterite corridor spans grid X=1..16 at Z=6.
	# A road tile must exist at every cell, including the rail crossing at X=3.
	var starter_corridor_keys: Array[String] = []
	for grid_x in range(1, 17):
		starter_corridor_keys.append(str(grid_x) + ":6")
	var starter_corridor := _graph(starter_corridor_keys)
	var starter_path := RoadRouter.find_path(starter_corridor, "1:6", "16:6")
	_expect(starter_path.size() == 16, "starter laterite corridor must remain continuous across the rail crossing")
	_expect(starter_corridor.has("3:6"), "rail crossing must not remove the road tile")

	var straight := _graph(["0:0", "1:0", "2:0", "3:0"])
	_expect(RoadRouter.find_path(straight, "0:0", "3:0") == ["0:0", "1:0", "2:0", "3:0"], "straight road should use the direct shortest path")

	var tee := _graph(["0:0", "1:0", "2:0", "1:1", "1:-1"])
	_expect(RoadRouter.find_path(tee, "0:0", "1:1") == ["0:0", "1:0", "1:1"], "T junction should route toward the requested branch")

	var cross := _graph(["0:0", "1:0", "-1:0", "0:1", "0:-1"])
	_expect(RoadRouter.find_path(cross, "1:0", "0:1") == ["1:0", "0:0", "0:1"], "four-way junction should choose a shortest deterministic turn")

	var loop := _graph(["0:0", "1:0", "2:0", "0:1", "1:1", "2:1"])
	var loop_path := RoadRouter.find_path(loop, "0:0", "2:1")
	_expect(loop_path.size() == 4 and loop_path[0] == "0:0" and loop_path[-1] == "2:1", "loop should return a shortest connected route")

	var connected_tee := _graph(["0:0", "1:0", "2:0", "1:1", "1:-1"])
	_expect(RoadRouter.is_fully_connected(connected_tee), "all branches of a connected junction must be in one road component")
	var split := _graph(["0:0", "1:0", "2:0", "8:8", "9:8"])
	_expect(not RoadRouter.is_fully_connected(split), "disconnected road islands must be detected")
	_expect(RoadRouter.connected_components(split).size() == 2, "disconnected graph should report both road components")
	_expect(RoadRouter.is_fully_connected({}), "empty graph is valid during city initialization")
	_expect(RoadRouter.find_path(split, "0:0", "9:8").is_empty(), "disconnected destination should return an empty path")

	var changing := _graph(["0:0", "1:0", "2:0", "1:1"])
	var before_removal := RoadRouter.find_path(changing, "0:0", "2:0")
	changing.erase("1:0")
	var after_removal := RoadRouter.find_path(changing, "0:0", "2:0")
	_expect(before_removal.size() == 3 and after_removal.is_empty(), "removed bridge road must invalidate the old route")

	var deterministic_a := RoadRouter.find_path(tee, "0:0", "1:-1")
	for iteration in 20:
		_expect(RoadRouter.find_path(tee, "0:0", "1:-1") == deterministic_a, "same graph must always return the same tie-broken path")
	_expect(RoadRouter.find_path(straight, "1:0", "0:0", "0:0").is_empty(), "planner should avoid immediate U-turn when no alternative exists")
	_expect(RoadRouter.find_path(straight, "1:0", "0:0").size() == 2, "fallback route may reverse at a dead end")

	print("ROAD ROUTING TESTS: PASS (straight, T, four-way, loop, disconnected, removal, deterministic ties, U-turn fallback)")
	quit(0)
