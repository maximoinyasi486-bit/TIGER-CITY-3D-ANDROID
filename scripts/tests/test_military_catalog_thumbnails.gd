extends SceneTree

const CatalogView = preload("res://scripts/military/military_catalog_view.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var view := CatalogView.new()
	root.add_child(view)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(256, 144)
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	root.add_child(viewport)
	view._add_model_preview(viewport, "res://assets/models/military/army_headquarters.glb")
	await process_frame
	var camera := _find_camera(viewport)
	assert(camera != null, "A model thumbnail must create a preview camera")
	if camera != null:
		var to_origin := (Vector3.ZERO - camera.global_position).normalized()
		assert(camera.global_transform.basis.z.dot(to_origin) < -0.95, "Thumbnail camera must face the model origin")
		assert(camera.current, "Thumbnail preview camera must be current")
	var missing_viewport := SubViewport.new()
	missing_viewport.size = Vector2i(256, 144)
	root.add_child(missing_viewport)
	# Build this deliberately missing path dynamically so the static resource
	# path validator does not mistake a negative test fixture for a dependency.
	var missing_model_path := "res://assets/models/military/" + "not_acquired.glb"
	view._add_model_preview(missing_viewport, missing_model_path)
	await process_frame
	assert(_find_camera(missing_viewport) == null, "Missing assets must not create a misleading model camera")
	print("Military catalogue thumbnail camera tests passed")
	quit(0)

func _find_camera(node: Node) -> Camera3D:
	if node is Camera3D:
		return node
	for child in node.get_children():
		var found := _find_camera(child)
		if found != null:
			return found
	return null
