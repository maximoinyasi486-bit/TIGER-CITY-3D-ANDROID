extends SceneTree
## End-to-end audit for Military Post placement and its parked M1A2.

func _initialize() -> void:
	call_deferred("_run_military_post_audit")

func _run_military_post_audit() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fail("main scene missing")
		return
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in range(18):
		await process_frame
	var viewport := root.get_viewport()
	viewport.size = Vector2i(1440, 1080)
	game.set("creative_mode", true)
	game.set("player_level", 50)
	var city_items := game.get("city_items") as Node3D
	if city_items == null:
		_fail("city_items missing")
		return
	var point := _find_valid_plot(game)
	if point == Vector3.INF:
		_fail("no free, flat, road-clear plot found")
		return
	game.call("_on_build_tool_selected", "military_post")
	if str(game.get("current_mode")) != "military_post" or not bool(game.get("placement_armed")):
		_fail("Military Post did not arm through the normal build selection flow")
		return
	game.call("_place_item", "military_post", point)
	var post: Node3D
	for child in city_items.get_children():
		if child is Node3D and bool(child.get_meta("military_post", false)):
			post = child
			break
	if post == null:
		_fail("normal placement flow did not create a Military Post")
		return
	if post.global_position.distance_to(Vector3(point.x, game.call("_terrain_height", point.x, point.z), point.z)) > 0.02:
		_fail("base root is not aligned to the flat terrain surface")
	if float(game.call("_terrain_slope", point)) > 0.0001:
		_fail("terrain under the base is not flat")
	var parked := _find_parked_m1a2(post)
	if parked == null:
		_fail("Military Post did not instantiate its parked M1A2")
		return
	var vehicle_bounds := _bounds_relative_to(post, parked)
	if vehicle_bounds.size.length() < 0.01:
		_fail("parked M1A2 has no measurable mesh bounds")
	var center := vehicle_bounds.get_center()
	var half := vehicle_bounds.size * 0.5
	# Keep the tank well inside the 22 m base footprint, away from the perimeter.
	if absf(center.x) + half.x > 7.0 or absf(center.z) + half.z > 7.0:
		_fail("M1A2 footprint is outside the safe interior-yard envelope: " + str(vehicle_bounds))
		return
	if vehicle_bounds.size.x > 6.0 or vehicle_bounds.size.z > 6.0:
		_fail("M1A2 footprint exceeds the yard parking envelope: " + str(vehicle_bounds))
		return
	if not bool(parked.get_meta("parked_in_military_post", false)):
		_fail("M1A2 is not marked as parked inside the Military Post")
		return
	print("MILITARY_POST_PLACEMENT_PASS position=", post.global_position, " terrain_y=", game.call("_terrain_height", point.x, point.z), " tank_bounds=", vehicle_bounds)
	var pivot := game.get("camera_pivot") as Node3D
	var camera := game.get("camera") as Camera3D
	if pivot == null or camera == null:
		_fail("game camera nodes unavailable for evidence capture")
		return
	pivot.global_position = Vector3(point.x, 0.0, point.z)
	camera.position = Vector3(0.0, 19.0, 28.0)
	camera.look_at(Vector3(point.x, -0.1, point.z), Vector3.UP)
	for _frame in range(14):
		await process_frame
		await RenderingServer.frame_post_draw
	var whole := viewport.get_texture().get_image()
	if whole.is_empty() or whole.save_png("/tmp/tiger-city-visual-audit-military-post.png") != OK:
		_fail("could not save full-base screenshot")
		return
	camera.position = Vector3(0.0, 9.0, 13.0)
	camera.look_at(Vector3(point.x, -0.1, point.z), Vector3.UP)
	for _frame in range(14):
		await process_frame
		await RenderingServer.frame_post_draw
	var closeup := viewport.get_texture().get_image()
	if closeup.is_empty() or closeup.save_png("/tmp/tiger-city-visual-audit-military-post-m1a2.png") != OK:
		_fail("could not save parked-M1A2 screenshot")
		return
	print("MILITARY_POST_SCREENSHOTS_PASS base=/tmp/tiger-city-visual-audit-military-post.png vehicle=/tmp/tiger-city-visual-audit-military-post-m1a2.png")
	print("MILITARY_POST_AUDIT_PASS")
	quit(0)

func _find_valid_plot(game: Node) -> Vector3:
	for ring in range(12, 32):
		for x_cell in range(-40, 41):
			for z_cell in range(-40, 41):
				if maxi(absi(x_cell), absi(z_cell)) != ring:
					continue
				var point := Vector3(float(x_cell * 4), 0.0, float(z_cell * 4))
				var key := str(game.call("_cell_key", point))
				if (game.get("occupied") as Dictionary).has(key):
					continue
				if bool(game.call("_has_road_clearance", point)):
					continue
				if float(game.call("_terrain_slope", point)) > 0.0001:
					continue
				return point
	return Vector3.INF

func _find_parked_m1a2(post: Node) -> Node3D:
	var pending: Array[Node] = [post]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is Node3D and bool(current.get_meta("parked_in_military_post", false)) and str(current.get_meta("military_kind", "")) == "military_m1a2":
			return current as Node3D
		for child in current.get_children():
			pending.append(child)
	return null

func _bounds_relative_to(reference: Node3D, target: Node3D) -> AABB:
	var bounds := AABB()
	var has_bounds := false
	var pending: Array[Node] = [target]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			if mesh_node.mesh != null:
				var relative := reference.global_transform.affine_inverse() * mesh_node.global_transform
				var transformed: AABB = relative * mesh_node.mesh.get_aabb()
				bounds = transformed if not has_bounds else bounds.merge(transformed)
				has_bounds = true
		for child in current.get_children():
			pending.append(child)
	return bounds if has_bounds else AABB()

func _fail(message: String) -> void:
	push_error("MILITARY_POST_AUDIT_FAIL: " + message)
	quit(1)
