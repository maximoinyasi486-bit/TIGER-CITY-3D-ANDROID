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
	world.free()
	print("NATURAL COASTLINE TESTS PASSED")
	quit()
