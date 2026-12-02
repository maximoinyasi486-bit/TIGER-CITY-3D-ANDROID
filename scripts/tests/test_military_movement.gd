extends SceneTree
const Motion = preload("res://scripts/military/military_motion.gd")
var failed := false
func _initialize() -> void:
	var route := [Vector3(0, 20, 0), Vector3(20, 20, 0), Vector3(20, 20, 20), Vector3(0, 20, 20)]
	var first: Dictionary = Motion.advance_route(route, 0.0, 10.0, 1.0)
	_check((first.position as Vector3).distance_to(Vector3(10, 20, 0)) < 0.001, "Aircraft route should advance along first leg")
	var second: Dictionary = Motion.advance_route(route, 0.0, 10.0, 3.0)
	_check((second.position as Vector3).distance_to(Vector3(20, 20, 10)) < 0.001, "Aircraft route should turn onto second leg")
	var wrapped: Dictionary = Motion.advance_route(route, 0.0, 10.0, 10.0)
	_check(float(wrapped.distance) < 0.001, "Looping naval route should wrap deterministically")
	var stopped: Dictionary = Motion.advance_route(route, 0.0, 0.0, 5.0)
	_check((stopped.position as Vector3) == route[0], "Zero speed must hold position")
	if failed:
		push_error("MILITARY MOVEMENT TESTS FAILED")
		quit(1)
	else:
		print("MILITARY MOVEMENT TESTS PASSED")
		quit(0)
func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
