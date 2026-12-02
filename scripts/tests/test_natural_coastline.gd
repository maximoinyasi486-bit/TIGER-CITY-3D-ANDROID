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
	for x in range(-500, 501, 10):
		var shore := world._coastline_z(float(x))
		min_shore = minf(min_shore, shore)
		max_shore = maxf(max_shore, shore)
		assert(shore > 180.0 and shore < 260.0, "Coastline must remain within the southern coastal band")
	assert(max_shore - min_shore > 24.0, "Coastline must form visible coves and headlands, not a straight line")
	assert(world._coastline_z(-240.0) != world._coastline_z(240.0), "Opposite coast sections must not share one straight shoreline")
	# Exercise the same triangle-clipping path used by the production terrain mesh.
	var clipped_surface := SurfaceTool.new()
	clipped_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left_x := -18.0
	var right_x := 18.0
	var left_shore := world._coastline_z(left_x)
	var right_shore := world._coastline_z(right_x)
	world._append_coastal_terrain_triangle(clipped_surface, Vector3(left_x, -0.16, left_shore - 8.0), Vector3(left_x, -0.16, left_shore + 8.0), Vector3(right_x, -0.16, right_shore - 8.0))
	var clipped_mesh := clipped_surface.commit()
	assert(clipped_mesh != null and clipped_mesh.get_surface_count() == 1, "Coast clipping must retain a valid land polygon")
	var vertices: PackedVector3Array = clipped_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	assert(vertices.size() >= 3, "Coast clipping must emit shoreline vertices")
	for vertex in vertices:
		assert(vertex.z <= world._coastline_z(vertex.x) + 0.05, "Terrain vertices must not extend seaward through the shoreline")
	world.free()
	print("NATURAL COASTLINE TESTS PASSED")
	quit()
