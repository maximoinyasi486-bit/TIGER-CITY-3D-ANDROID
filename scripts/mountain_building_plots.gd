extends RefCounted
## Fixed building pads placed on the high outer mountain ridges.

static func candidate_points(grid_size: float = 4.0) -> Array[Vector3]:
	var points: Array[Vector3] = []
	# Keep plots on the major outer mountain belt, well beyond the city basin.
	# Multiple rings provide alternatives where a ridge is too steep for building.
	for angle_degrees in range(0, 360, 10):
		var angle := deg_to_rad(float(angle_degrees))
		for radius in [140.0, 152.0, 164.0, 176.0, 188.0, 196.0]:
			var raw := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
			var point := Vector3(snappedf(raw.x, grid_size), 0.0, snappedf(raw.z, grid_size))
			if not points.has(point):
				points.append(point)
	return points

static func cell_key(point: Vector3, grid_size: float = 4.0) -> String:
	return str(roundi(point.x / grid_size)) + ":" + str(roundi(point.z / grid_size))
