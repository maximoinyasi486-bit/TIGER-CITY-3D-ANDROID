extends RefCounted
## Shared analytic rail-overpass geometry used by gameplay and regression tests.

static func starter_overpass_lift(point: Vector3, grid_size: float = 4.0) -> float:
	if absf(point.x - 3.0 * grid_size) > 0.1 or absf(point.z) > 90.0:
		return 0.0
	var t := clampf((90.0 - absf(point.z)) / 72.0, 0.0, 1.0)
	return 4.4 * t * t * (3.0 - 2.0 * t)

static func starter_overpass_grade(point: Vector3, grid_size: float = 4.0) -> float:
	if absf(point.x - 3.0 * grid_size) > 0.1 or absf(point.z) <= 18.0 or absf(point.z) >= 90.0:
		return 0.0
	var t := (90.0 - absf(point.z)) / 72.0
	return -4.4 * 6.0 * t * (1.0 - t) * signf(point.z) / 72.0

static func align_rail_to_normal(rail_node: Node3D, slope_x: float, slope_z: float, extra_grade_z: float = 0.0) -> void:
	var normal := Vector3(-slope_x, 1.0, -(slope_z + extra_grade_z)).normalized()
	rail_node.basis = Basis(Quaternion(Vector3.UP, normal))
