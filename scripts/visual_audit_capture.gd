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
	# Audit framing is deliberately wider and higher than the play camera:
	# it shows both avenues, the rail corridor, starter architecture and the
	# staged heavy-vehicle fleet in one readable production screenshot.
	camera.position = Vector3(0.0, 27.0, 43.0)
	camera.rotation_degrees = Vector3(-34.0, 0.0, 0.0)
	camera.fov = 48.0
	camera.make_current()
	camera.force_update_transform()
	print("VISUAL_AUDIT_CAMERA_CURRENT=", camera.current)
	print("VISUAL_AUDIT_CITY_ITEMS=", game.get_node("CityItems").get_child_count())
	var traffic: Array = game.get("traffic")
	var truck_count := 0
	var vehicle_mesh_count := 0
	for vehicle in traffic:
		if str(vehicle.name).contains("Truck"):
			truck_count += 1
		vehicle_mesh_count += _count_mesh_instances(vehicle)
	print("VISUAL_AUDIT_TRAFFIC total=", traffic.size(), " trucks=", truck_count, " mesh_instances=", vehicle_mesh_count, " heavy_truck_scale=", traffic[0].scale if traffic.size() > 0 else Vector3.ZERO)
	if traffic.size() < 18 or truck_count < 8 or vehicle_mesh_count < 18:
		push_error("Visual audit failed: expected 18 visible traffic models including 8 trucks")
		quit(1)
		return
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


func _count_mesh_instances(node: Node) -> int:
	var total := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		total += _count_mesh_instances(child)
	return total
