extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_port")

func _capture_port() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Port visual audit failed: main scene missing")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in range(5):
		await process_frame
	var camera := game.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	var city_items := game.get_node_or_null("CityItems") as Node3D
	if camera == null or city_items == null:
		push_error("Port visual audit failed: gameplay camera or CityItems missing")
		quit(1)
		return
	game.call("_add_city_item", "harbor", Vector3(0.0, 0.0, 236.0), false)
	game.call("_add_city_item", "port_container_terminal", Vector3(-16.0, 0.0, 220.0), false)
	game.call("_add_city_item", "port_passenger_terminal", Vector3(16.0, 0.0, 220.0), false)
	game.call("_add_city_item", "port_shipyard", Vector3(0.0, 0.0, 204.0), false)
	for _frame in range(6):
		await process_frame
		await RenderingServer.frame_post_draw
	var harbor := city_items.get_node_or_null("Harbor") as Node3D
	if harbor == null or not harbor.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2":
		push_error("Port visual audit failed: detailed harbor enhancement was not attached")
		quit(1)
		return
	var harbor_ship := harbor.get_node_or_null("HarborShip") as Node3D
	if harbor_ship != null:
		harbor_ship.position = Vector3(0.0, 0.24, 13.0)
		harbor_ship.scale = Vector3.ONE * 0.85
	var port_kinds := ["port_container_terminal", "port_passenger_terminal", "port_shipyard"]
	for kind in port_kinds:
		var found := false
		for child in city_items.get_children():
			if child is Node3D and str(child.get_meta("port_kind", "")) == kind:
				found = str(child.get_meta("port_visual_upgrade", "")) == "waterfront_detail_v2"
				if not found:
					push_error("Port visual audit failed: missing enhancement for " + kind)
					quit(1)
					return
		if not found:
			push_error("Port visual audit failed: facility not instantiated: " + kind)
			quit(1)
			return
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.far = 1800.0
	var target := Vector3(0.0, 3.0, 226.0)
	camera.position = target + Vector3(39.0, 32.0, 44.0)
	camera.look_at(target, Vector3.UP)
	camera.size = 66.0
	camera.make_current()
	camera.force_update_transform()
	for _frame in range(5):
		await process_frame
		await RenderingServer.frame_post_draw
	var screenshot := root.get_viewport().get_texture().get_image()
	if screenshot.is_empty() or screenshot.get_width() < 320 or screenshot.get_height() < 180:
		push_error("Port visual audit failed: empty screenshot")
		quit(1)
		return
	var mesh_count := _count_meshes(harbor)
	if mesh_count < 80:
		push_error("Port visual audit failed: insufficient harbour detail meshes: " + str(mesh_count))
		quit(1)
		return
	var output := "/tmp/tiger-city-visual-audit-port-facilities.png"
	var result := screenshot.save_png(output)
	if result != OK:
		push_error("Port visual audit failed to save screenshot: " + str(result))
		quit(1)
		return
	print("VISUAL_AUDIT_PORT_IMAGE=", output, " SIZE=", screenshot.get_size(), " HARBOR_MESHES=", mesh_count)
	quit(0)

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count
