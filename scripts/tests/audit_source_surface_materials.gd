extends SceneTree
## Diagnostic (not a gate): reports every imported GLB surface whose mesh has no
## authored material, before _enhance_model_materials() can add a fallback.
## Prints SOURCE_NULL_SURFACE lines so the exact model, node and surface are known.

const MainScene = preload("res://scripts/main.gd")
const ShipCatalog = preload("res://scripts/ship_catalog.gd")

func _initialize() -> void:
	call_deferred("_audit")

func _audit() -> void:
	var paths := {}
	for kind in MainScene.ACQUIRED_CATALOGUE_MODELS.keys():
		paths[str(MainScene.ACQUIRED_CATALOGUE_MODELS[kind])] = "ACQUIRED_CATALOGUE_MODELS:" + str(kind)
	for vessel in ShipCatalog.entries():
		var model := str(vessel.get("model", ""))
		if not model.is_empty():
			paths["res://" + model] = "ShipCatalog:" + str(vessel.get("kind", ""))
	for kind in MainScene.CITY_ASSET_SCENES.keys():
		paths[str(MainScene.CITY_ASSET_SCENES[kind].resource_path)] = "CITY_ASSET_SCENES:" + str(kind)

	var scanned := 0
	var mesh_instances := 0
	var surfaces := 0
	var null_surfaces := 0
	var missing_paths: Array[String] = []
	for path in paths.keys():
		if not ResourceLoader.exists(path):
			missing_paths.append(path)
			continue
		var packed := load(path) as PackedScene
		if packed == null:
			missing_paths.append(path)
			continue
		var instance := packed.instantiate()
		scanned += 1
		var stack: Array[Node] = [instance]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			for child in node.get_children():
				stack.append(child)
			if node is MeshInstance3D:
				var mesh_instance := node as MeshInstance3D
				if mesh_instance.mesh == null:
					continue
				mesh_instances += 1
				for surface_index in range(mesh_instance.mesh.get_surface_count()):
					surfaces += 1
					if mesh_instance.mesh.surface_get_material(surface_index) == null:
						null_surfaces += 1
						print("SOURCE_NULL_SURFACE source=%s path=%s node=%s mesh=%s surface=%d" % [
							paths[path], path, str(mesh_instance.name),
							str(mesh_instance.mesh.resource_path), surface_index])
		instance.free()

	print("SOURCE_MATERIAL_AUDIT_SCENES=%d" % scanned)
	print("SOURCE_MATERIAL_AUDIT_MESH_INSTANCES=%d" % mesh_instances)
	print("SOURCE_MATERIAL_AUDIT_SURFACES=%d" % surfaces)
	print("SOURCE_MATERIAL_AUDIT_NULL_SURFACES=%d" % null_surfaces)
	print("SOURCE_MATERIAL_AUDIT_UNRESOLVED_PATHS=%d" % missing_paths.size())
	for path in missing_paths:
		print("SOURCE_MATERIAL_AUDIT_MISSING=" + path)
	quit(0)
