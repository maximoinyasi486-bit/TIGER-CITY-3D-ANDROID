extends SceneTree

const ShipNavigation = preload("res://scripts/ship_navigation_service.gd")

func _initialize() -> void:
	call_deferred("_run_ship_voyage_audit")

func _run_ship_voyage_audit() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: main scene missing")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in range(8):
		await process_frame
	game.set_process(false)
	var navigation = game.get("ship_navigation")
	var ship := _find_navigation_ship(game)
	if navigation == null or ship == null:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: navigation service or visible cargo ship missing")
		quit(1)
		return
	var cargo_meshes := _count_mesh_instances(ship)
	if cargo_meshes < 1 or int(ship.get_meta("imported_model_mesh_count", 0)) < 1:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: cargo ship root exists but its imported GLB contains no visible MeshInstance3D geometry")
		quit(1)
		return
	var city_items := game.get_node_or_null("CityItems") as Node3D
	var sailing_ship := city_items.get_node_or_null("OceanSailingShip_01") as Node3D if city_items != null else null
	if sailing_ship == null or _count_mesh_instances(sailing_ship) < 1 or int(sailing_ship.get_meta("imported_model_mesh_count", 0)) < 1:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: Dutch sailing vessel failed to load visible imported geometry")
		quit(1)
		return
	print("SHIP_MODEL_GEOMETRY cargo_meshes=", cargo_meshes, " sailing_meshes=", _count_mesh_instances(sailing_ship))
	var route: Array = navigation.find_ocean_route_to_berth("main_port_berth")
	if route.size() < 7:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: actual canal-to-ocean route is incomplete: " + str(route.size()))
		quit(1)
		return
	print("SHIP_VOYAGE_ROUTE_CELLS=", route.size())

	# Advance the live vessel to mid-channel, save the whole city, then reload it.
	var mid_move: Dictionary = _advance(game, ship, 3.0)
	if not bool(mid_move.get("ok", false)) or int(mid_move.state) != ShipNavigation.VesselState.OUTBOUND:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: vessel did not enter the outbound channel")
		quit(1)
		return
	var outbound_captured: bool = await _capture(game, ship, "outbound")
	if not outbound_captured:
		quit(1)
		return
	var saved_route_index := int(navigation.vessels.cargo_ship_01.route_index)
	var saved_progress := float(navigation.vessels.cargo_ship_01.progress)
	game.call("_save_city", false)
	game.call("_load_city")
	await process_frame
	game.set_process(false)
	navigation = game.get("ship_navigation")
	ship = _find_navigation_ship(game)
	if navigation == null or ship == null or int(navigation.vessels.cargo_ship_01.route_index) != saved_route_index or not is_equal_approx(float(navigation.vessels.cargo_ship_01.progress), saved_progress):
		push_error("SHIP_VOYAGE_AUDIT_FAIL: in-flight vessel position/progress did not survive city save/load")
		quit(1)
		return
	print("SHIP_VOYAGE_SAVE_LOAD=PASS route_index=", saved_route_index, " progress=", saved_progress)

	var reached_berth := false
	for _step in range(20):
		var movement: Dictionary = _advance(game, ship, 1.0)
		if int(movement.get("state", -1)) == ShipNavigation.VesselState.BERTHED:
			reached_berth = true
			break
	if not reached_berth:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: vessel failed to dock at the port berth")
		quit(1)
		return
	var berth_captured: bool = await _capture(game, ship, "berthed")
	if not berth_captured:
		quit(1)
		return
	if not navigation.load_berth_cargo("cargo_ship_01", 60) or not navigation.dispatch_return("cargo_ship_01"):
		push_error("SHIP_VOYAGE_AUDIT_FAIL: berth cargo loading or return dispatch failed")
		quit(1)
		return
	for _step in range(3):
		_advance(game, ship, 1.0)
	var return_captured: bool = await _capture(game, ship, "returning")
	if not return_captured:
		quit(1)
		return
	var returned := false
	for _step in range(20):
		var movement: Dictionary = _advance(game, ship, 1.0)
		if int(movement.get("state", -1)) == ShipNavigation.VesselState.IDLE:
			returned = true
			break
	if not returned:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: vessel did not return to the ocean entrance")
		quit(1)
		return
	if int(navigation.vessels.cargo_ship_01.delivered) != 60 or int(navigation.vessels.cargo_ship_01.cargo) != 0:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: return cargo was not delivered exactly once")
		quit(1)
		return
	var returned_captured: bool = await _capture(game, ship, "returned")
	if not returned_captured:
		quit(1)
		return
	game.call("_save_city", false)
	game.call("_load_city")
	await process_frame
	game.set_process(false)
	navigation = game.get("ship_navigation")
	if int(navigation.vessels.cargo_ship_01.state) != ShipNavigation.VesselState.IDLE or int(navigation.vessels.cargo_ship_01.delivered) != 60:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: completed voyage did not survive final save/load")
		quit(1)
		return
	print("SHIP_VOYAGE_AUDIT=PASS outbound=PASS berth=PASS cargo=60 return=PASS save_load=PASS")
	quit(0)

func _find_navigation_ship(game: Node) -> Node3D:
	var city_items := game.get_node_or_null("CityItems") as Node3D
	if city_items == null:
		return null
	for child in city_items.get_children():
		if child is Node3D and str(child.get_meta("navigation_vessel_id", "")) == "cargo_ship_01":
			return child as Node3D
	return null

func _count_mesh_instances(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_mesh_instances(child)
	return count

func _advance(game: Node, ship: Node3D, seconds: float) -> Dictionary:
	var navigation = game.get("ship_navigation")
	var movement: Dictionary = {}
	var frames := int(ceil(seconds))
	for _frame in range(frames):
		movement = navigation.advance_vessel("cargo_ship_01", 1.0, 3.2)
		ship.position = movement.get("position", ship.position)
		var direction: Vector3 = movement.get("direction", Vector3.ZERO)
		if direction.length_squared() > 0.001:
			ship.rotation.y = atan2(-direction.z, direction.x)
	return movement

func _capture(game: Node, ship: Node3D, stage: String) -> bool:
	var camera := game.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if camera == null:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: camera missing for " + stage)
		return false
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.far = 1800.0
	camera.size = 44.0
	var target := ship.global_position + Vector3(0.0, 1.0, 0.0)
	camera.position = target + Vector3(28.0, 22.0, 30.0)
	camera.look_at(target, Vector3.UP)
	camera.make_current()
	camera.force_update_transform()
	for _frame in range(4):
		await process_frame
		await RenderingServer.frame_post_draw
	var screenshot := root.get_viewport().get_texture().get_image()
	if screenshot.is_empty() or screenshot.get_width() < 320 or screenshot.get_height() < 180:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: invalid screenshot for " + stage)
		return false
	var path := "/tmp/tiger-city-visual-audit-ship-" + stage + ".png"
	if screenshot.save_png(path) != OK:
		push_error("SHIP_VOYAGE_AUDIT_FAIL: screenshot write failed for " + stage)
		return false
	print("SHIP_VOYAGE_SCREENSHOT stage=", stage, " path=", path, " position=", ship.global_position)
	return true
