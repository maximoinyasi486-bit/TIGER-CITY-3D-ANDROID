extends SceneTree

const MODELS := {
	"school": "res://assets/models/real_city/civic/unique_five/school.glb",
	"education_secondary": "res://assets/models/real_city/civic/unique_five/education_secondary.glb",
	"education_college": "res://assets/models/real_city/civic/unique_five/education_college.glb",
	"university": "res://assets/models/real_city/civic/unique_five/university.glb",
	"utilities_incinerator": "res://assets/models/real_city/civic/unique_five/utilities_incinerator.glb"
}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures: Array[String] = []
	for model_id in MODELS:
		var path: String = MODELS[model_id]
		var packed: PackedScene = ResourceLoader.load(path) as PackedScene
		if packed == null:
			failures.append("%s: GLB did not load as PackedScene (%s)" % [model_id, path])
			continue
		var instance: Node = packed.instantiate()
		if instance == null:
			failures.append("%s: failed to instantiate" % model_id)
			continue
		var stats: Dictionary = {"meshes": 0, "surfaces": 0, "vertices": 0}
		_count_geometry(instance, stats)
		if int(stats["meshes"]) == 0 or int(stats["surfaces"]) == 0 or int(stats["vertices"]) < 100:
			failures.append("%s: insufficient renderable geometry %s" % [model_id, stats])
		else:
			print("UNIQUE_BUILDING_MODEL_OK %s %s" % [model_id, stats])
		instance.free()
	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return
	print("FIVE_UNIQUE_BUILDING_MODELS_VALIDATED=5")
	quit(0)

func _count_geometry(node: Node, stats: Dictionary) -> void:
	if node is MeshInstance3D:
		var mesh_instance: MeshInstance3D = node as MeshInstance3D
		if mesh_instance.mesh != null:
			stats["meshes"] = int(stats["meshes"]) + 1
			for surface_index in range(mesh_instance.mesh.get_surface_count()):
				stats["surfaces"] = int(stats["surfaces"]) + 1
				var surface_arrays: Array = mesh_instance.mesh.surface_get_arrays(surface_index)
				if surface_arrays.size() > Mesh.ARRAY_VERTEX:
					var vertex_data: Variant = surface_arrays[Mesh.ARRAY_VERTEX]
					if vertex_data is PackedVector3Array:
						stats["vertices"] = int(stats["vertices"]) + (vertex_data as PackedVector3Array).size()
	for child in node.get_children():
		_count_geometry(child, stats)
