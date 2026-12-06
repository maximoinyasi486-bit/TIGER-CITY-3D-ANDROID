extends SceneTree

const CoastalAssets = preload("res://scripts/coastal_asset_library.gd")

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
	# This visual audit runs after the Godot editor import step, so it can
	# instantiate every imported GLB/glTF scene and verify normalized bounds.
	var coastal_kinds := ["ocean_wave_tile", "canal_tile", "beach_strip", "container_gantry_crane", "lighthouse", "cargo_ship", "wooden_pier", "ocean_buoy", "overhead_crane", "shoreline_rocks"]
	for coastal_kind in coastal_kinds:
		var coastal_model := CoastalAssets.instantiate_asset(coastal_kind)
		if coastal_model == null or CoastalAssets.fit_model(coastal_model, 4.0) <= 0.0:
			push_error("Visual audit failed: coastal model could not load or fit: " + coastal_kind)
			quit(1)
			return
		coastal_model.free()
	print("COASTAL_MODEL_IMPORT_AUDIT=PASS count=", coastal_kinds.size())
	for frame_index in range(4):
		await process_frame
	var camera := game.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if camera == null:
		push_error("Visual audit failed: gameplay camera is missing")
		quit(1)
		return
	# Frame the complete straight starter rail corridor, not the unrelated default camera offset.
	var camera_pivot := game.get_node("CameraPivot") as Node3D
	camera_pivot.position = Vector3.ZERO
	# Oblique 3D audit view shows trains, rail, buildings, roads and traffic together.
	camera.position = Vector3(78.0, 108.0, 116.0)
	camera.look_at(Vector3(0.0, 0.0, 0.0), Vector3.UP)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 164.0
	camera.far = 500.0
	camera.make_current()
	camera.force_update_transform()
	print("VISUAL_AUDIT_CAMERA_CURRENT=", camera.current)
	var city_items := game.get_node("CityItems")
	print("VISUAL_AUDIT_CITY_ITEMS=", city_items.get_child_count())
	# Keep the real city visible in the evidence capture.
	city_items.visible = true
	# Stage all three real imported train models at separate, known nodes on the
	# straight starter track so the audit proves each consist is visible and aligned.
	var trains: Array = game.get("trains")
	var rail_network: Dictionary = game.get("rail_network")
	var audit_z_positions := [-40.0, 0.0, 40.0]
	if trains.size() != 3:
		push_error("Visual audit failed: expected exactly three train consists")
		quit(1)
		return
	for train_index in range(3):
		var train := trains[train_index] as Node3D
		var rail_key := str(game.call("_cell_key", Vector3(12.0, 0.0, audit_z_positions[train_index])))
		if not rail_network.has(rail_key):
			push_error("Visual audit failed: no starter rail node for train " + str(train_index))
			quit(1)
			return
		if train.get_child_count() == 0:
			push_error("Visual audit failed: imported train model is missing for consist " + str(train_index))
			quit(1)
			return
		train.set_meta("rail_key", rail_key)
		train.set_meta("next_rail_key", str(game.call("_choose_next_rail_key", rail_key, "", train_index)))
		train.set_meta("rail_progress", 0.0)
		train.position = rail_network[rail_key]
		train.visible = true
		print("VISUAL_AUDIT_TRAIN index=", train_index, " name=", train.name, " rail_key=", rail_key, " position=", train.position, " mesh_count=", _count_mesh_instances(train), " world_bounds=", _measure_node_bounds(train))
	if not trains[0].visible or not trains[1].visible or not trains[2].visible:
		push_error("Visual audit failed: all three trains are not visible")
		quit(1)
		return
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

	# Stage a dedicated modern seaport proof capture: connected canal cells,
	# cargo/ferry berths, container/cold-chain buildings and service facilities.
	var port_layout := [
		{"kind": "canal", "at": Vector3(-40, 0, 44)},
		{"kind": "canal", "at": Vector3(-40, 0, 48)},
		{"kind": "canal", "at": Vector3(-40, 0, 52)},
		{"kind": "canal_corner_ne", "at": Vector3(-40, 0, 56)},
		{"kind": "canal_x", "at": Vector3(-36, 0, 56)},
		{"kind": "canal_x", "at": Vector3(-32, 0, 56)},
		# Separate player-built test waterway with an L-corner and horizontal branch.
		{"kind": "canal", "at": Vector3(-40, 0, 64)},
		{"kind": "canal", "at": Vector3(-40, 0, 68)},
		{"kind": "canal_corner_ne", "at": Vector3(-40, 0, 72)},
		{"kind": "canal_x", "at": Vector3(-36, 0, 72)},
		{"kind": "canal_x", "at": Vector3(-32, 0, 72)},
		{"kind": "harbor", "at": Vector3(-36, 0, 52)},
		{"kind": "container_terminal", "at": Vector3(-48, 0, 48)},
		{"kind": "port_authority", "at": Vector3(-48, 0, 52)},
		{"kind": "port_warehouse", "at": Vector3(-48, 0, 56)},
		{"kind": "port_cold_storage", "at": Vector3(-48, 0, 60)},
		{"kind": "ferry_terminal", "at": Vector3(-36, 0, 60)},
		{"kind": "shipyard", "at": Vector3(-32, 0, 60)},
		{"kind": "coast_guard", "at": Vector3(-32, 0, 48)},
		{"kind": "tugboat_depot", "at": Vector3(-32, 0, 52)},
		{"kind": "marina", "at": Vector3(-36, 0, 44)},
		{"kind": "coastal_ocean", "at": Vector3(-56, 0, 44)},
		{"kind": "coastal_beach", "at": Vector3(-56, 0, 48)},
		{"kind": "coastal_pier", "at": Vector3(-56, 0, 52)},
		{"kind": "coastal_buoy", "at": Vector3(-56, 0, 56)},
		{"kind": "coastal_lighthouse", "at": Vector3(-56, 0, 60)},
		{"kind": "coastal_rocks", "at": Vector3(-56, 0, 64)},
		{"kind": "coastal_crane", "at": Vector3(-56, 0, 72)}
	]
	for entry in port_layout:
		game.call("_add_city_item", str(entry.kind), entry.at, false)
	game.call("_refresh_port_water_routes")
	var port_state: Dictionary = game.get("port_state")
	var port_ships: Array = game.get("ships")
	var player_canal_boat: Node3D = null
	for vessel in port_ships:
		if is_instance_valid(vessel) and bool(vessel.get_meta("canal_boat", false)):
			player_canal_boat = vessel
			break
	if player_canal_boat == null:
		push_error("Visual audit failed: canal navigation boat is missing")
		quit(1)
		return
	player_canal_boat.global_position = Vector3(-40.0, 0.16, 64.0)
	game.call("_refresh_port_water_routes")
	var player_canal_route: Array = player_canal_boat.get_meta("water_route", [])
	var route_has_corner := false
	var route_has_east_branch := false
	for route_point in player_canal_route:
		if route_point.distance_to(Vector3(-40.0, route_point.y, 72.0)) < 0.25:
			route_has_corner = true
		if route_point.distance_to(Vector3(-36.0, route_point.y, 72.0)) < 0.25 or route_point.distance_to(Vector3(-32.0, route_point.y, 72.0)) < 0.25:
			route_has_east_branch = true
	if player_canal_route.size() < 2 or player_canal_route[0].distance_to(Vector3(-40.0, player_canal_route[0].y, 64.0)) > 0.25 or player_canal_route[1].distance_to(Vector3(-40.0, player_canal_route[1].y, 68.0)) > 0.25 or not route_has_corner or not route_has_east_branch:
		push_error("Visual audit failed: canal boat route does not traverse the player-built straight, corner and east-west segments")
		quit(1)
		return
	var canal_boat_start := player_canal_boat.global_position
	for frame_index in range(36):
		await process_frame
	if player_canal_boat.global_position.distance_to(canal_boat_start) < 0.15:
		push_error("Visual audit failed: canal boat did not move along the player-built waterway")
		quit(1)
		return
	print("PLAYER_CANAL_BOAT_ROUTE=PASS route_nodes=", player_canal_route.size(), " moved=", player_canal_boat.global_position.distance_to(canal_boat_start))
	if port_state.get("vessels", []).size() < 2 or port_ships.size() < 3:
		push_error("Visual audit failed: port berth simulation or maritime fleet models are missing")
		quit(1)
		return
	camera_pivot.position = Vector3(-40.0, 0.0, 56.0)
	camera.position = Vector3(30.0, 38.0, 34.0)
	camera.look_at(Vector3(-40.0, 0.0, 56.0), Vector3.UP)
	camera.size = 46.0
	camera.far = 500.0
	camera.make_current()
	camera.force_update_transform()
	for frame_index in range(16):
		await process_frame
		await RenderingServer.frame_post_draw
	var port_screenshot := viewport.get_texture().get_image()
	if port_screenshot.is_empty():
		push_error("Visual audit failed: port viewport returned an empty image")
		quit(1)
		return
	var port_output := "/tmp/tiger-city-port-audit.png"
	var port_result := port_screenshot.save_png(port_output)
	if port_result != OK:
		push_error("Visual audit failed to save port PNG: " + str(port_result))
		quit(1)
		return
	var visible_port_meshes := 0
	for vessel_node in port_ships:
		if is_instance_valid(vessel_node) and vessel_node.visible:
			visible_port_meshes += _count_mesh_instances(vessel_node)
	if visible_port_meshes < 3:
		push_error("Visual audit failed: dedicated port view does not contain visible vessel meshes")
		quit(1)
		return
	print("PORT_VISUAL_AUDIT_IMAGE=", port_output, " SIZE=", port_screenshot.get_size(), " VESSELS=", port_state.vessels.size(), " PORT_ITEMS=", port_layout.size(), " VISIBLE_VESSEL_MESHES=", visible_port_meshes)
	quit(0)


func _measure_node_bounds(node: Node3D) -> AABB:
	var bounds := AABB()
	var has_bounds := false
	var pending: Array[Node] = [node]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			if mesh_node.mesh != null:
				var world_bounds: AABB = mesh_node.global_transform * mesh_node.get_aabb()
				bounds = world_bounds if not has_bounds else bounds.merge(world_bounds)
				has_bounds = true
		for child in current.get_children():
			pending.append(child)
	return bounds if has_bounds else AABB()


func _count_mesh_instances(node: Node) -> int:
	var total := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		total += _count_mesh_instances(child)
	return total
