extends SceneTree

const RailGeometry = preload("res://scripts/rail_geometry.gd")

func _initialize() -> void:
	_test_overpass_curve_is_continuous()
	_test_grade_matches_curve_derivative()
	_test_rail_basis_follows_local_grade()
	print("RAIL_GEOMETRY_TESTS_PASSED")
	quit()

func _test_overpass_curve_is_continuous() -> void:
	assert(is_equal_approx(RailGeometry.starter_overpass_lift(Vector3(12.0, 0.0, 0.0)), 4.4))
	assert(is_equal_approx(RailGeometry.starter_overpass_lift(Vector3(12.0, 0.0, 18.0)), 4.4))
	assert(is_equal_approx(RailGeometry.starter_overpass_lift(Vector3(12.0, 0.0, 90.0)), 0.0))
	assert(is_equal_approx(RailGeometry.starter_overpass_lift(Vector3(12.0, 0.0, -90.0)), 0.0))
	assert(is_equal_approx(RailGeometry.starter_overpass_lift(Vector3(16.0, 0.0, 0.0)), 0.0))
	var previous := -1.0
	for z in range(-90, 91, 1):
		var lift := RailGeometry.starter_overpass_lift(Vector3(12.0, 0.0, float(z)))
		assert(lift >= -0.0001 and lift <= 4.4001)
		if previous >= 0.0:
			assert(absf(lift - previous) <= 0.184, "adjacent one-metre samples must not jump")
		previous = lift

func _test_grade_matches_curve_derivative() -> void:
	const EPSILON := 0.01
	for z in range(-89, 90, 3):
		var point := Vector3(12.0, 0.0, float(z))
		var before := RailGeometry.starter_overpass_lift(point + Vector3(0.0, 0.0, -EPSILON))
		var after := RailGeometry.starter_overpass_lift(point + Vector3(0.0, 0.0, EPSILON))
		var measured_grade := (after - before) / (2.0 * EPSILON)
		var analytic_grade := RailGeometry.starter_overpass_grade(point)
		assert(absf(measured_grade - analytic_grade) < 0.0015, "analytic grade must match the curve derivative")

func _test_rail_basis_follows_local_grade() -> void:
	var rail := Node3D.new()
	var point := Vector3(12.0, 0.0, 42.0)
	var grade := RailGeometry.starter_overpass_grade(point)
	RailGeometry.align_rail_to_normal(rail, 0.0, 0.0, grade)
	var tangent := rail.basis * Vector3.BACK
	assert(tangent.z > 0.0)
	assert(absf((tangent.y / tangent.z) - grade) < 0.002, "rail local +Z must follow the overpass grade")
	rail.free()
