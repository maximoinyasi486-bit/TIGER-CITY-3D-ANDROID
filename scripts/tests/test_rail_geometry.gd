extends SceneTree

const CityScript = preload("res://scripts/main.gd")

func _initialize() -> void:
	_test_overpass_curve_is_continuous()
	_test_grade_matches_curve_derivative()
	_test_rail_basis_follows_local_grade()
	print("RAIL_GEOMETRY_TESTS_PASSED")
	quit()

func _new_city() -> Node3D:
	return CityScript.new() as Node3D

func _test_overpass_curve_is_continuous() -> void:
	var city := _new_city()
	assert(is_equal_approx(city.call("_starter_rail_overpass_lift", Vector3(12.0, 0.0, 0.0)), 4.4))
	assert(is_equal_approx(city.call("_starter_rail_overpass_lift", Vector3(12.0, 0.0, 18.0)), 4.4))
	assert(is_equal_approx(city.call("_starter_rail_overpass_lift", Vector3(12.0, 0.0, 90.0)), 0.0))
	assert(is_equal_approx(city.call("_starter_rail_overpass_lift", Vector3(12.0, 0.0, -90.0)), 0.0))
	assert(is_equal_approx(city.call("_starter_rail_overpass_lift", Vector3(16.0, 0.0, 0.0)), 0.0))
	var previous := -1.0
	for z in range(-90, 91, 1):
		var lift := float(city.call("_starter_rail_overpass_lift", Vector3(12.0, 0.0, float(z))))
		assert(lift >= -0.0001 and lift <= 4.4001)
		if previous >= 0.0:
			assert(absf(lift - previous) <= 0.184, "adjacent one-metre samples must not jump")
		previous = lift
	city.free()

func _test_grade_matches_curve_derivative() -> void:
	var city := _new_city()
	const EPSILON := 0.01
	for z in range(-89, 90, 3):
		var point := Vector3(12.0, 0.0, float(z))
		var before := float(city.call("_starter_rail_overpass_lift", point + Vector3(0.0, 0.0, -EPSILON)))
		var after := float(city.call("_starter_rail_overpass_lift", point + Vector3(0.0, 0.0, EPSILON)))
		var measured_grade := (after - before) / (2.0 * EPSILON)
		var analytic_grade := float(city.call("_starter_rail_overpass_grade", point))
		assert(absf(measured_grade - analytic_grade) < 0.0015, "analytic grade must match the curve derivative")
	city.free()

func _test_rail_basis_follows_local_grade() -> void:
	var city := _new_city()
	var rail := Node3D.new()
	var point := Vector3(12.0, 0.0, 42.0)
	var grade := float(city.call("_starter_rail_overpass_grade", point))
	city.call("_align_rail_to_terrain", rail, point, grade)
	var tangent := rail.basis * Vector3.FORWARD
	assert(tangent.z > 0.0)
	assert(absf((tangent.y / tangent.z) - grade) < 0.002, "rail local +Z must follow the overpass grade")
	rail.free()
	city.free()
