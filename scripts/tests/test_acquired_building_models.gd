extends SceneTree

const MODEL_NAMES := [
	"airport", "city_hall", "coal_plant", "fire_station",
	"hospital", "landfill", "park", "police_station",
	"school", "sewage_plant", "solar_farm", "stadium",
	"train_station", "university", "water_pump", "wind_farm"
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures: Array[String] = []
	for model_name in MODEL_NAMES:
		var path := "res://assets/models/buildings_hd/gridfall/%s.glb" % model_name
		var packed := ResourceLoader.load(path) as PackedScene
		if packed == null:
			failures.append("%s: failed to load PackedScene" % model_name)
			continue
		var instance := packed.instantiate()
		if instance == null:
			failures.append("%s: failed to instantiate" % model_name)
			continue
		var counts := {"meshes": 0, "surfaces": 0, "materials": 0}
		_count_meshes(instance, counts)
		if int(counts.meshes) == 0 or int(counts.surfaces) == 0:
			failures.append("%s: no renderable mesh surfaces (%s)" % [model_name, counts])
		else:
			print("BUILDING_MODEL_OK %s %s" % [model_name, counts])
		instance.free()
	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return
	print("ACQUIRED_BUILDING_MODELS_VALIDATED=16")
	quit(0)

func _count_meshes(node: Node, counts: Dictionary) -> void:
	if node is MeshInstance3D and node.mesh != null:
		counts.meshes += 1
		counts.surfaces += node.mesh.get_surface_count()
		for surface in range(node.mesh.get_surface_count()):
			if node.mesh.surface_get_material(surface) != null:
				counts.materials += 1
	for child in node.get_children():
		_count_meshes(child, counts)
