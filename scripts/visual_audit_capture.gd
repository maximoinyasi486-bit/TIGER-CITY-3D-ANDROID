extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_city")


func _capture_city() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Visual audit failed: main scene could not be loaded")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for frame_index in range(4):
		await process_frame
	var camera := game.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if camera == null:
		push_error("Visual audit failed: gameplay camera is missing")
		quit(1)
		return
	camera.make_current()
	camera.force_update_transform()
	print("VISUAL_AUDIT_CAMERA_CURRENT=", camera.current)
	print("VISUAL_AUDIT_CITY_ITEMS=", game.get_node("CityItems").get_child_count())
	for frame_index in range(12):
		await process_frame
		await RenderingServer.frame_post_draw
	var viewport := root.get_viewport()
	var screenshot := viewport.get_texture().get_image()
	if screenshot.is_empty():
		push_error("Visual audit failed: viewport returned an empty image")
		quit(1)
		return
	# Reject a flat clear-colour capture: it is not visual evidence of the game.
	var first := screenshot.get_pixel(8, 8)
	var varied_pixels := 0
	for y in range(0, screenshot.get_height(), 36):
		for x in range(0, screenshot.get_width(), 36):
			if (absf(screenshot.get_pixel(x, y).r - first.r) + absf(screenshot.get_pixel(x, y).g - first.g) + absf(screenshot.get_pixel(x, y).b - first.b)) > 0.06:
				varied_pixels += 1
	if varied_pixels < 20:
		push_error("Visual audit failed: screenshot appears to contain only the clear colour")
		quit(1)
		return
	var output_path := "/tmp/tiger-city-visual-audit.png"
	var result := screenshot.save_png(output_path)
	if result != OK:
		push_error("Visual audit failed to save PNG: " + str(result))
		quit(1)
		return
	print("VISUAL_AUDIT_IMAGE=", output_path, " SIZE=", screenshot.get_size(), " VARIED_SAMPLES=", varied_pixels)
	quit(0)
