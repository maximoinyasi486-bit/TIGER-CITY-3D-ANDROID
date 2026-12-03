extends SceneTree

const CatalogView = preload("res://scripts/military/military_catalog_view.gd")
const MODEL_PATH := "res://assets/models/military/army_headquarters.glb"
const SCREENSHOT_PATH := "/tmp/tiger-city-military-thumbnail-regression.png"
const BACKGROUND := Color(0.075, 0.095, 0.12)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# The CI workflow imports the project first; fail clearly if the GLB is still
	# unavailable instead of silently testing an empty preview.
	assert(ResourceLoader.exists(MODEL_PATH), "Military GLB must be imported before thumbnail validation")
	var packed := ResourceLoader.load(MODEL_PATH) as PackedScene
	assert(packed != null, "Military GLB must load as a PackedScene")

	var view := CatalogView.new()
	root.add_child(view)
	var container := SubViewportContainer.new()
	container.size = Vector2(256, 144)
	container.position = Vector2(8, 8)
	container.visible = true
	root.add_child(container)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(256, 144)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	view._add_model_preview(viewport, MODEL_PATH)

	# Give the GLB importer, scene tree and renderer time to finish a real frame.
	for frame in 3:
		await process_frame
	var camera := _find_camera(viewport)
	assert(camera != null, "A model thumbnail must create a preview camera")
	if camera == null:
		quit(1)
		return
	var to_origin := (Vector3.ZERO - camera.global_position).normalized()
	assert(camera.global_transform.basis.z.dot(to_origin) < -0.95, "Thumbnail camera must face the model origin")
	assert(camera.current, "Thumbnail preview camera must be current")

	var rendered := viewport.get_texture().get_image()
	assert(rendered != null and not rendered.is_empty(), "Thumbnail viewport must produce an image")
	var changed_pixels := 0
	if rendered != null and not rendered.is_empty():
		for y in range(rendered.get_height()):
			for x in range(rendered.get_width()):
				var pixel := rendered.get_pixel(x, y)
				if absf(pixel.r - BACKGROUND.r) + absf(pixel.g - BACKGROUND.g) + absf(pixel.b - BACKGROUND.b) > 0.24:
					changed_pixels += 1
	assert(changed_pixels > 20, "Rendered thumbnail must contain model/lighting pixels, not only the blank background")
	if changed_pixels > 20:
		var save_error := rendered.save_png(SCREENSHOT_PATH)
		assert(save_error == OK, "Thumbnail regression screenshot must be saved for CI artifact review")

	var missing_viewport := SubViewport.new()
	missing_viewport.size = Vector2i(256, 144)
	missing_viewport.own_world_3d = true
	container.add_child(missing_viewport)
	var missing_model_path := "res://assets/models/military/" + "not_acquired.glb"
	view._add_model_preview(missing_viewport, missing_model_path)
	await process_frame
	assert(_find_camera(missing_viewport) == null, "Missing assets must not create a misleading model camera")
	print("Military catalogue thumbnail render tests passed; changed pixels: ", changed_pixels)
	quit(0)

func _find_camera(node: Node) -> Camera3D:
	if node is Camera3D:
		return node
	for child in node.get_children():
		var found := _find_camera(child)
		if found != null:
			return found
	return null
