extends SceneTree

const VEHICLES := [
	{"kind":"military_m1a2","name":"M1A2 Abrams"},
	{"kind":"military_m109a6","name":"M109A6 Paladin"},
	{"kind":"military_m777","name":"M777"},
	{"kind":"military_pac3","name":"Patriot PAC-3"},
	{"kind":"military_hq9","name":"HQ-9"},
	{"kind":"military_phl03","name":"PHL-03"},
	{"kind":"military_plz05","name":"PLZ-05"}
]

func _initialize() -> void:
	call_deferred("_run_deployment_audit")

func _run_deployment_audit() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("MILITARY_DEPLOY_AUDIT_FAIL: main scene missing")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for frame in range(12):
		await process_frame
	var viewport := root.get_viewport()
	viewport.size = Vector2i(1440, 1080)
	game.set("creative_mode", true)
	game.set("player_level", 50)
	var city_items := game.get("city_items") as Node3D
	if city_items == null:
		push_error("MILITARY_DEPLOY_AUDIT_FAIL: city_items missing")
		quit(1)
		return
	var deployed_points: Array[Vector3] = []
	for index in range(VEHICLES.size()):
		var entry: Dictionary = VEHICLES[index]
		var kind := str(entry.kind)
		game.call("_on_build_tool_selected", kind)
		if str(game.get("current_mode")) != kind or not bool(game.get("placement_armed")):
			push_error("MILITARY_DEPLOY_AUDIT_FAIL: selection did not arm placement for " + kind)
			quit(1)
			return
		var point := _find_valid_deployment_point(game, deployed_points)
		if point == Vector3.INF:
			push_error("MILITARY_DEPLOY_AUDIT_FAIL: no valid empty flat plot for " + kind)
			quit(1)
			return
		game.call("_place_item", kind, point)
		var deployed: Node3D = null
		for child in city_items.get_children():
			if child is Node3D and bool(child.get_meta("military_vehicle", false)) and str(child.get_meta("military_kind", "")) == kind:
				deployed = child
				break
		if deployed == null:
			push_error("MILITARY_DEPLOY_AUDIT_FAIL: placement flow did not create " + kind + " at " + str(point))
			quit(1)
			return
		var model_meshes := _count_mesh_instances(deployed)
		if model_meshes < 1:
			push_error("MILITARY_DEPLOY_AUDIT_FAIL: deployed model has no meshes for " + kind)
			quit(1)
			return
		deployed_points.append(point)
		print("MILITARY_DEPLOY_MODEL name=", entry.name, " kind=", kind, " mesh_count=", model_meshes, " position=", deployed.position)
		for frame in range(6):
			await process_frame
			await RenderingServer.frame_post_draw
		var screenshot := viewport.get_texture().get_image()
		var output := "/tmp/tiger-city-visual-audit-deploy-" + kind + ".png"
		if screenshot.is_empty() or screenshot.save_png(output) != OK:
			push_error("MILITARY_DEPLOY_AUDIT_FAIL: screenshot save failed for " + kind)
			quit(1)
			return
		print("MILITARY_DEPLOY_SCREENSHOT ", output)
	print("MILITARY_DEPLOY_AUDIT_PASS deployed=7")
	quit(0)

func _find_valid_deployment_point(game: Node, previous: Array[Vector3]) -> Vector3:
	# Search the live map rather than assuming (0, 0) is free: the starting
	# district and its road network already occupy several central grid cells.
	for ring in range(0, 24):
		for x_cell in range(-24, 25):
			for z_cell in range(-24, 25):
				if maxi(absi(x_cell), absi(z_cell)) != ring:
					continue
				var point := Vector3(float(x_cell * 4), 0.0, float(z_cell * 4))
				var key := str(game.call("_cell_key", point))
				if (game.get("occupied") as Dictionary).has(key):
					continue
				if bool(game.call("_has_road_clearance", point)):
					continue
				if float(game.call("_terrain_slope", point)) > 0.02:
					continue
				var too_close := false
				for used in previous:
					if Vector2(point.x, point.z).distance_to(Vector2(used.x, used.z)) < 12.0:
						too_close = true
						break
				if not too_close:
					return point
	return Vector3.INF

func _count_mesh_instances(node: Node) -> int:
	var total := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		total += _count_mesh_instances(child)
	return total
