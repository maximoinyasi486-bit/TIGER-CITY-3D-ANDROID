extends SceneTree

func _initialize() -> void:
	call_deferred("_run_road_asset_audit")


func _run_road_asset_audit() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Road asset audit: main scene failed to load")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in range(5):
		await process_frame

	# Build a real four-way four-lane junction in an unused test district.
	# All pieces are registered through the same placement method as gameplay.
	var road_points := [
		Vector3(144.0, 0.0, 0.0),
		Vector3(140.0, 0.0, 0.0),
		Vector3(148.0, 0.0, 0.0),
		Vector3(144.0, 0.0, -4.0),
		Vector3(144.0, 0.0, 4.0)
	]
	for point in road_points:
		game.call("_add_city_item", "road_4lane", point, false)
	game.call("_add_city_item", "dirt_road", Vector3(164.0, 0.0, 0.0), false)
	game.call("_add_city_item", "bridge", Vector3(168.0, 0.0, 0.0), false)
	game.call("_rebuild_road_surface_network")
	for _frame in range(4):
		await process_frame

	var city_items := game.get_node("CityItems") as Node3D
	var center_key := str(game.call("_cell_key", Vector3(144.0, 0.0, 0.0)))
	var center_road := (game.get("road_nodes") as Dictionary).get(center_key) as Node3D
	if center_road == null:
		push_error("Road asset audit: four-way center tile was not registered")
		quit(1)
		return
	var junction := center_road.get_node_or_null("RoadAssetModel") as Node3D
	if junction == null or not str(junction.get_meta("road_asset_source", "")).contains("four-way-road-intersection"):
		push_error("Road asset audit: four-way GLB intersection is not used at a four-way junction")
		quit(1)
		return
	var signal_asset := junction.get_node_or_null("TrafficSignalAsset") as Node3D
	if signal_asset == null:
		push_error("Road asset audit: imported traffic signal is missing from the junction")
		quit(1)
		return

	var dirt_key := str(game.call("_cell_key", Vector3(164.0, 0.0, 0.0)))
	var dirt_node := (game.get("road_nodes") as Dictionary).get(dirt_key) as Node3D
	if dirt_node == null or dirt_node.get_node_or_null("DirtRoadAsset") == null:
		push_error("Road asset audit: imported dirt road is not used by live placement")
		quit(1)
		return

	var bridge_key := str(game.call("_cell_key", Vector3(168.0, 0.0, 0.0)))
	var bridge_node := (game.get("road_nodes") as Dictionary).get(bridge_key) as Node3D
	if bridge_node == null or bridge_node.get_node_or_null("HighwayBridgeAsset") == null:
		push_error("Road asset audit: imported highway bridge is not used by live placement")
		quit(1)
		return

	var four_lane_count := 0
	var pending: Array[Node] = [city_items]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			four_lane_count += 1
		for child in current.get_children():
			pending.append(child)
	if four_lane_count < 20:
		push_error("Road asset audit: too few visible mesh instances in the live city fixture: " + str(four_lane_count))
		quit(1)
		return
	print("ROAD_ASSET_AUDIT junction=PASS traffic_signal=PASS dirt_road=PASS highway_bridge=PASS mesh_instances=", four_lane_count)
	print("ROAD_ASSET_AUDIT street_lights=", (game.get("street_lights") as Array).size())

	var pivot := game.get_node("CameraPivot") as Node3D
	var camera := game.get_node("CameraPivot/Camera3D") as Camera3D
	pivot.position = Vector3.ZERO
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 36.0
	camera.far = 1800.0
	camera.position = Vector3(153.0, 46.0, 52.0)
	camera.look_at(Vector3(153.0, 0.0, 0.0), Vector3.UP)
	camera.make_current()
	for _frame in range(5):
		await process_frame
		await RenderingServer.frame_post_draw
	var screenshot := root.get_viewport().get_texture().get_image()
	if screenshot.is_empty() or screenshot.get_width() < 320 or screenshot.get_height() < 180:
		push_error("Road asset audit: live road screenshot is empty or undersized")
		quit(1)
		return
	var output_path := "/tmp/tiger-city-road-assets-live.png"
	if screenshot.save_png(output_path) != OK:
		push_error("Road asset audit: could not save live road screenshot")
		quit(1)
		return
	print("ROAD_ASSET_AUDIT_SCREENSHOT=", output_path, " SIZE=", screenshot.get_size())
	quit(0)
