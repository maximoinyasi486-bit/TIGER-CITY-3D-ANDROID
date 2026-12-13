extends SceneTree

const CityWorld = preload("res://scripts/main.gd")

func _initialize() -> void:
	var world := CityWorld.new()
	world.terrain_broad_noise = FastNoiseLite.new()
	world.terrain_broad_noise.seed = 731942
	world.terrain_broad_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	world.terrain_broad_noise.frequency = 0.018
	world.terrain_broad_noise.fractal_octaves = 4
	var min_shore := INF
	var max_shore := -INF
	var shore_out_of_bounds := false
	for x in range(-500, 501, 10):
		var shore := world._coastline_z(float(x))
		min_shore = minf(min_shore, shore)
		max_shore = maxf(max_shore, shore)
		if shore <= 180.0 or shore >= 260.0:
			shore_out_of_bounds = true
	print("COASTLINE_RANGE min=%.3f max=%.3f" % [min_shore, max_shore])
	if shore_out_of_bounds:
		_fail("Coastline must remain within the southern coastal band (180, 260)")
		return
	if max_shore - min_shore <= 24.0:
		_fail("Coastline must form visible coves and headlands, not a straight line")
		return
	if is_equal_approx(world._coastline_z(-240.0), world._coastline_z(240.0)):
		_fail("Opposite coast sections must not share one straight shoreline")
		return
	# Exercise the same triangle-clipping path used by the production terrain mesh.
	var clipped_surface := SurfaceTool.new()
	clipped_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left_x := -18.0
	var right_x := 18.0
	var left_shore := world._coastline_z(left_x)
	var right_shore := world._coastline_z(right_x)
	world._append_coastal_terrain_triangle(clipped_surface, Vector3(left_x, -0.16, left_shore - 8.0), Vector3(left_x, -0.16, left_shore + 8.0), Vector3(right_x, -0.16, right_shore - 8.0))
	var clipped_mesh := clipped_surface.commit()
	if clipped_mesh == null or clipped_mesh.get_surface_count() != 1:
		_fail("Coast clipping must retain a valid land polygon")
		return
	var vertices: PackedVector3Array = clipped_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	if vertices.size() < 3:
		_fail("Coast clipping must emit shoreline vertices")
		return
	for vertex in vertices:
		if vertex.z > world._coastline_z(vertex.x) + 0.05:
			_fail("Terrain vertices must not extend seaward through the shoreline")
			return
	world.free()
	print("NATURAL COASTLINE TESTS PASSED")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
