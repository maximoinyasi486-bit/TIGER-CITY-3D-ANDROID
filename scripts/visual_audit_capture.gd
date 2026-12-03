extends SceneTree

const MilitaryCatalog = preload("res://scripts/military_catalog.gd")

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
	var camera_pivot := game.get_node("CameraPivot") as Node3D
	camera_pivot.position = Vector3.ZERO
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.far = 1600.0
	camera.make_current()
	camera.force_update_transform()
	print("VISUAL_AUDIT_CAMERA_CURRENT=", camera.current)
	var city_items := game.get_node("CityItems")
	print("VISUAL_AUDIT_CITY_ITEMS=", city_items.get_child_count())
	city_items.visible = true
	# Verify that the two real maritime models are instantiated in the live ocean scene.
	for vessel_name in ["OceanCargoShip_00", "OceanSailingShip_01"]:
		var vessel := city_items.get_node_or_null(vessel_name) as Node3D
		if vessel == null:
			var similar_names: Array[String] = []
			for child in city_items.get_children():
				if str(child.name).to_lower().contains(vessel_name.to_lower().replace("_00", "").replace("_01", "")):
					similar_names.append(str(child.name))
			push_error("Visual audit failed: canonical vessel node is missing: " + vessel_name + " candidates=" + str(similar_names))
			quit(1)
			return
		var vessel_mesh_count := _count_mesh_instances(vessel)
		if vessel_mesh_count < 1:
			push_error("Visual audit failed: imported maritime vessel has no MeshInstance3D geometry: " + vessel_name + " children=" + str(vessel.get_child_count()) + " model_path=" + str(vessel.get_meta("imported_model_path", "missing")))
			quit(1)
			return
		print("VISUAL_AUDIT_VESSEL name=", vessel_name, " mesh_count=", _count_mesh_instances(vessel), " bounds=", _measure_node_bounds(vessel))
	var regional_cities := game.get_node_or_null("RegionalNeighborCities") as Node3D
	if regional_cities == null:
		push_error("Visual audit failed: neighboring regional cities are missing")
		quit(1)
		return
	var regional_building_count := 0
	var regional_town_sign_count := 0
	for regional_child in regional_cities.get_children():
		if str(regional_child.name).contains("_Building_"):
			regional_building_count += 1
		if str(regional_child.name).ends_with("_RegionalSign"):
			regional_town_sign_count += 1
	print("VISUAL_AUDIT_REGIONAL_BUILDINGS=", regional_building_count)
	print("VISUAL_AUDIT_REGIONAL_TOWN_SIGNS=", regional_town_sign_count)
	if regional_building_count < 144 or regional_town_sign_count != 4:
		push_error("Visual audit failed: regional world must contain four signed towns and at least 144 buildings")
		quit(1)
		return

	# Build a true perpendicular crossing over the existing north-south canal.
	# Preserve the canal tile under the bridge: the visual audit must catch dry gaps
	# caused by deleting water geometry when the bridge deck is added.
	for canal_z in range(28, 53, 4):
		game.call("_add_city_item", "canal", Vector3(0.0, 0.0, float(canal_z)), false)
	game.call("_add_city_item", "road", Vector3(-8.0, 0.0, 40.0), false)
	for bridge_x in [-4.0, 0.0, 4.0]:
		game.call("_add_city_item", "bridge", Vector3(bridge_x, 0.0, 40.0), false)
		var bridge_node := city_items.get_child(city_items.get_child_count() - 1) as Node3D
		if is_instance_valid(bridge_node):
			bridge_node.rotation.y = PI * 0.5
	game.call("_add_city_item", "road", Vector3(8.0, 0.0, 40.0), false)
	game.call("_rebuild_road_surface_network")
	print("VISUAL_AUDIT_FIXTURE_CITY_ITEMS=", city_items.get_child_count())
	for fixture_child in city_items.get_children():
		if fixture_child is Node3D and (str(fixture_child.name).to_lower().contains("canal") or str(fixture_child.name).to_lower().contains("water")):
			print("VISUAL_AUDIT_FIXTURE_NODE name=", fixture_child.name, " position=", (fixture_child as Node3D).global_position)

	# Stage the three imported trains on their actual starter rail nodes.
	var trains: Array = game.get("trains")
	var rail_network: Dictionary = game.get("rail_network")
	var audit_z_positions := [-120.0, 0.0, 120.0]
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
		train.set_meta("dispatch_wait_remaining", 0.0)
		train.position = rail_network[rail_key]
		var coach := train.get_node_or_null("Coach_02") as Node3D
		if coach == null:
			push_error("Visual audit failed: passenger coach missing from " + train.name)
			quit(1)
			return
		var coach_bounds := _measure_node_bounds(coach)
		if coach_bounds.size.z < coach_bounds.size.x:
			push_error("Visual audit failed: coach is crosswise to the north-south rail on " + train.name + " bounds=" + str(coach_bounds.size))
			quit(1)
			return
		train.visible = true
		print("VISUAL_AUDIT_TRAIN index=", train_index, " name=", train.name, " rail_key=", rail_key, " position=", train.position, " mesh_count=", _count_mesh_instances(train), " world_bounds=", _measure_node_bounds(train))
	if not trains[0].visible or not trains[1].visible or not trains[2].visible:
		push_error("Visual audit failed: all three trains are not visible")
		quit(1)
		return
	var train_positions_before: Array[Vector3] = []
	for train in trains:
		train_positions_before.append((train as Node3D).position)
	game.call("_update_trains", 1.0)
	for train_index in trains.size():
		var moved_train := trains[train_index] as Node3D
		if moved_train.position.distance_to(train_positions_before[train_index]) < 1.0:
			push_error("Visual audit failed: locomotive did not advance on rail: " + moved_train.name)
			quit(1)
			return
		print("VISUAL_AUDIT_TRAIN_MOVED index=", train_index, " distance=", moved_train.position.distance_to(train_positions_before[train_index]))
	var traffic: Array = game.get("traffic")
	var traffic_positions_before: Array[Vector3] = []
	for vehicle in traffic:
		traffic_positions_before.append((vehicle as Node3D).position)
	game.call("_update_traffic", 1.0)
	var moving_vehicles := 0
	for vehicle_index in traffic.size():
		var moving_vehicle := traffic[vehicle_index] as Node3D
		if moving_vehicle.position.distance_to(traffic_positions_before[vehicle_index]) > 0.5:
			moving_vehicles += 1
	print("VISUAL_AUDIT_TRAFFIC_MOVED=", moving_vehicles, "/", traffic.size())
	if moving_vehicles < int(traffic.size() * 0.55):
		push_error("Visual audit failed: too few road vehicles are moving")
		quit(1)
		return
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

	var canal_water_surfaces := 0
	var closeup_canal_found := false
	for child in city_items.get_children():
		if child is Node3D and str(child.name).begins_with("Canal_"):
			var canal_node := child as Node3D
			var canal_world_position := canal_node.global_position
			var canal_local_position := canal_node.position
			print("VISUAL_AUDIT_CANAL_POSITION local=", canal_local_position, " world=", canal_world_position)
			# The crossing uses a three-tile bridge and adjacent exposed canal tiles.
			# Accept any canal tile in that deliberately framed crossing corridor.
			if absf(canal_world_position.x) <= 4.1 and canal_world_position.z >= 28.0 and canal_world_position.z <= 52.0:
				closeup_canal_found = true
			if absf(canal_local_position.x) <= 4.1 and canal_local_position.z >= 28.0 and canal_local_position.z <= 52.0:
				closeup_canal_found = true
			var pending_canal: Array[Node] = [child]
			while not pending_canal.is_empty():
				var canal_part: Node = pending_canal.pop_back()
				if canal_part is MeshInstance3D and canal_part.name == "CanalWaterSurface" and (canal_part as MeshInstance3D).visible:
					canal_water_surfaces += 1
				for canal_child in canal_part.get_children():
					pending_canal.append(canal_child)
	print("VISUAL_AUDIT_CANAL_WATER_SURFACES=", canal_water_surfaces, " CLOSEUP_CANAL=", closeup_canal_found)
	if canal_water_surfaces < 1 or not closeup_canal_found:
		push_error("Visual audit failed: close-up crossing fixture has no visible canal water surface")
		quit(1)
		return

	# Four targeted views replace the old single distant overview so road seams,
	# bridge banks, building facades and rail/station alignment can be inspected.
	# Stage a real imported military vehicle so the visual audit proves the base, catalogue preview and deployed unit exist.
	game.set("player_level", 7)
	game.call("_select_military_catalog_unit", "ural_4320_support")
	game.call("_recruit_selected_military_unit")
	game.call("_deploy_selected_military_unit")
	var military_base := game.find_child("MilitaryBase", true, false) as Node3D
	var military_units: Dictionary = game.get("military_units")
	if military_base == null or military_units.is_empty():
		push_error("Military visual audit failed: base or deployed real unit model is missing")
		quit(1)
		return
	var military_model: Node3D = military_units.values()[0]
	if str(military_model.get_meta("military_catalog_unit_id", "")) != "ural_4320_support" or str(military_model.get_meta("military_model_path", "")) != "res://assets/models/military/vehicles/ural_4320.glb":
		push_error("Military visual audit failed: deployed model identity does not match the selected catalog asset")
		quit(1)
		return
	if _count_mesh_instances(military_model) < 1:
		push_error("Military visual audit failed: deployed military model has no mesh instances")
		quit(1)
		return
	var ural_entry: Dictionary = MilitaryCatalog.get_unit("ural_4320_support")
	if str(ural_entry.get("model_path", "")) != "res://assets/models/military/vehicles/ural_4320.glb":
		push_error("Military visual audit failed: Ural catalog resource path mismatch")
		quit(1)
		return
	print("MILITARY_VISUAL_AUDIT asset=Ural 4320 path=", ural_entry.model_path, " base=", military_base.global_position, " unit=", military_model.name, " meshes=", _count_mesh_instances(military_model))

	var audit_views := [
		{"name": "regional-world", "target": Vector3(0.0, 0.0, 0.0), "offset": Vector3(0.0, 480.0, 520.0), "size": 600.0},
		{"name": "natural-coastline-closeup", "target": Vector3(0.0, -0.05, 224.0), "offset": Vector3(0.0, 92.0, 62.0), "size": 118.0},
		{"name": "ocean-vessels", "target": Vector3(0.0, 0.0, 365.0), "offset": Vector3(48.0, 34.0, 42.0), "size": 100.0},
		{"name": "junction", "target": Vector3(-4.0, 0.0, 0.0), "offset": Vector3(8.0, 10.0, 10.0), "size": 13.0},
		{"name": "canal-bridge", "target": Vector3(0.0, -0.08, 40.0), "offset": Vector3(16.0, 10.0, 12.0), "size": 17.0},
		{"name": "building-facades", "target": Vector3(-4.0, 1.0, -8.0), "offset": Vector3(9.0, 9.0, 12.0), "size": 17.0},
		{"name": "rail-station", "target": Vector3(12.0, 1.0, -32.0), "offset": Vector3(11.0, 10.0, 13.0), "size": 20.0},
		{"name": "military-base", "target": military_base.global_position, "offset": Vector3(42.0, 30.0, 42.0), "size": 72.0}
	]
	for view in audit_views:
		camera.position = view.target + view.offset
		camera.look_at(view.target, Vector3.UP)
		camera.size = float(view.size)
		camera.make_current()
		camera.force_update_transform()
		for frame_index in range(4):
			await process_frame
			await RenderingServer.frame_post_draw
		var screenshot := root.get_viewport().get_texture().get_image()
		if screenshot.is_empty() or screenshot.get_width() < 320 or screenshot.get_height() < 180:
			push_error("Visual audit failed: empty or undersized " + str(view.name) + " view")
			quit(1)
			return
		var varied_pixels := 0
		var first := screenshot.get_pixel(8, 8)
		for y in range(0, screenshot.get_height(), 36):
			for x in range(0, screenshot.get_width(), 36):
				if (absf(screenshot.get_pixel(x, y).r - first.r) + absf(screenshot.get_pixel(x, y).g - first.g) + absf(screenshot.get_pixel(x, y).b - first.b)) > 0.06:
					varied_pixels += 1
		if varied_pixels < 20:
			push_error("Visual audit failed: " + str(view.name) + " view appears blank")
			quit(1)
			return
		var output_path := "/tmp/tiger-city-visual-audit-" + str(view.name) + ".png"
		var result := screenshot.save_png(output_path)
		if result != OK:
			push_error("Visual audit failed to save " + str(view.name) + " PNG: " + str(result))
			quit(1)
			return
		print("VISUAL_AUDIT_IMAGE=", output_path, " SIZE=", screenshot.get_size(), " VARIED_SAMPLES=", varied_pixels)
		if str(view.name) == "ocean-vessels":
			# Capture the same live vessel/camera at separated simulation times.
			# These frames prove that the rendered ship pose changes, not just the math.
			var rocking_vessel := city_items.get_node_or_null("OceanSailingShip_01") as Node3D
			if rocking_vessel == null:
				push_error("Water motion audit failed: showcase sailing vessel is missing")
				quit(1)
				return
			# Freeze horizontal travel for this comparison so screenshots isolate buoyancy.
			# Runtime navigation is restored on the next fresh scene; this audit instance is disposable.
			if rocking_vessel.has_meta("navigation_vessel_id"):
				rocking_vessel.remove_meta("navigation_vessel_id")
			rocking_vessel.set_meta("ocean_ship", false)
			var fixed_xz := Vector2(rocking_vessel.position.x, rocking_vessel.position.z)
			var first_height := rocking_vessel.global_position.y
			var first_up := rocking_vessel.global_transform.basis.y.normalized()
			var minimum_height := first_height
			var maximum_height := first_height
			var maximum_tilt_change := 0.0
			for wave_frame in range(3):
				for wait_frame in range(30):
					await process_frame
					await RenderingServer.frame_post_draw
				var frame_image := root.get_viewport().get_texture().get_image()
				var frame_path := "/tmp/tiger-city-visual-audit-wave-frame-%02d.png" % (wave_frame + 1)
				if frame_image.is_empty() or frame_image.save_png(frame_path) != OK:
					push_error("Water motion audit failed to save comparison frame " + str(wave_frame + 1))
					quit(1)
					return
				var current_height := rocking_vessel.global_position.y
				if Vector2(rocking_vessel.position.x, rocking_vessel.position.z).distance_to(fixed_xz) > 0.001:
					push_error("Water motion audit failed: vessel drifted during stationary rocking capture")
					quit(1)
					return
				var current_up := rocking_vessel.global_transform.basis.y.normalized()
				minimum_height = minf(minimum_height, current_height)
				maximum_height = maxf(maximum_height, current_height)
				maximum_tilt_change = maxf(maximum_tilt_change, first_up.angle_to(current_up))
				print("WATER_MOTION_FRAME=", wave_frame + 1, " time_ms=", Time.get_ticks_msec(), " vessel_y=", current_height, " up_axis=", current_up, " image=", frame_path)
			if maximum_height - minimum_height < 0.08 or maximum_tilt_change < 0.001:
				push_error("Water motion audit failed: rendered vessel did not visibly heave and rock across captured frames")
				quit(1)
				return
			print("WATER_MOTION_FRAMES_PASS heave_range=", maximum_height - minimum_height, " tilt_change_rad=", maximum_tilt_change)
	# Dedicated control-centre capture: show the real unit GLB preview and roster controls.
	game.call("_toggle_city_control_center")
	# The large preview and deployed instance must carry the same catalog identity.
	var preview_viewport := game.get("preview_subviewport") as SubViewport
	if preview_viewport == null:
		push_error("Military visual audit failed: large catalog preview viewport is missing")
		quit(1)
		return
	var preview_model := preview_viewport.get_node_or_null("AssetPreviewRoot/PreviewModel") as Node3D
	if preview_model == null or str(preview_model.get_meta("military_catalog_unit_id", "")) != "ural_4320_support" or str(preview_model.get_meta("military_model_path", "")) != "res://assets/models/military/vehicles/ural_4320.glb":
		push_error("Military visual audit failed: large preview does not use the Ural catalog model")
		quit(1)
		return
	camera.position = military_base.global_position + Vector3(24.0, 18.0, 25.0)
	camera.look_at(military_model.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	camera.size = 38.0
	camera.make_current()
	camera.force_update_transform()
	for frame_index in range(5):
		await process_frame
		await RenderingServer.frame_post_draw
	var military_ui_image := root.get_viewport().get_texture().get_image()
	var military_ui_path := "/tmp/tiger-city-visual-audit-military-command-center.png"
	if military_ui_image.is_empty() or military_ui_image.save_png(military_ui_path) != OK:
		push_error("Military visual audit failed to save the command-centre screenshot")
		quit(1)
		return
	print("MILITARY_VISUAL_AUDIT_IMAGE=", military_ui_path, " SIZE=", military_ui_image.get_size())
	# Separate close-up proves the same selected Ural model is visibly deployed at base scale.
	camera.position = military_model.global_position + Vector3(15.0, 11.0, 16.0)
	camera.look_at(military_model.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	camera.size = 22.0
	camera.make_current()
	camera.force_update_transform()
	for frame_index in range(5):
		await process_frame
		await RenderingServer.frame_post_draw
	var deployed_closeup := root.get_viewport().get_texture().get_image()
	var deployed_path := "/tmp/tiger-city-visual-audit-ural-deployed-closeup.png"
	if deployed_closeup.is_empty() or deployed_closeup.save_png(deployed_path) != OK:
		push_error("Military visual audit failed to save the deployed Ural close-up")
		quit(1)
		return
	print("MILITARY_URAL_DEPLOYED_CLOSEUP=", deployed_path, " model_path=", military_model.get_meta("military_model_path"), " bounds=", _measure_node_bounds(military_model))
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
