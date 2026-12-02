extends SceneTree
## Captures focused evidence for the actual military catalogue and three domains.
var game: Node3D
var camera: Camera3D
var pivot: Node3D

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Military visual audit: main scene missing")
		quit(1)
		return
	game = packed.instantiate() as Node3D
	root.add_child(game)
	for frame_index in 8:
		await process_frame
	camera = game.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	pivot = game.get_node_or_null("CameraPivot") as Node3D
	if camera == null or pivot == null:
		push_error("Military visual audit: gameplay camera missing")
		quit(1)
		return
	var service: Node = game.get("military_service")
	service.set_city_level(50)
	# Capture the live catalogue UI, including all three domains and unlock states.
	game.call("_show_military_catalog")
	for frame_index in 3:
		await process_frame
	if not _save_capture("catalog"):
		quit(1)
		return
	var popup := game.find_child("MilitaryCatalogPopup", true, false)
	if is_instance_valid(popup):
		popup.queue_free()
	# Stage the actual imported GLB-backed base and military units using the same
	# runtime constructors used by gameplay; no substitute meshes are created here.
	game.call("_spawn_military_installation", "military_base", Vector2i(3, 3))
	var base_root := game.get_node_or_null("CityItems/Military_military_base")
	if base_root == null or _count_meshes(base_root) == 0:
		push_error("Military visual audit: military base GLB has no visible mesh")
		quit(1)
		return
	_frame_node(base_root, 22.0)
	if not await _settle_and_save("base"):
		quit(1)
		return
	game.call("_spawn_military_vehicle", {"id":"fighter_jet","domain":"air"}, {"id":"fighter_jet"})
	var aircraft := _find_military_unit("fighter_jet")
	if aircraft == null or _count_meshes(aircraft) == 0:
		push_error("Military visual audit: fighter aircraft GLB has no visible mesh")
		quit(1)
		return
	var before_air := aircraft.global_position
	for frame_index in 45:
		await process_frame
	if aircraft.global_position.distance_to(before_air) < 0.5:
		push_error("Military visual audit: aircraft did not move along its air route")
		quit(1)
		return
	_frame_node(aircraft, 28.0)
	if not await _settle_and_save("aircraft"):
		quit(1)
		return
	game.call("_spawn_military_vehicle", {"id":"patrol_boat","domain":"sea"}, {"id":"patrol_boat"})
	var vessel := _find_military_unit("patrol_boat")
	if vessel == null or _count_meshes(vessel) == 0:
		push_error("Military visual audit: naval vessel GLB has no visible mesh")
		quit(1)
		return
	var before_sea := vessel.global_position
	for frame_index in 45:
		await process_frame
	if vessel.global_position.distance_to(before_sea) < 0.5:
		push_error("Military visual audit: naval vessel did not move along the canal route")
		quit(1)
		return
	_frame_node(vessel, 24.0)
	if not await _settle_and_save("naval"):
		quit(1)
		return
	print("MILITARY_VISUAL_AUDIT_PASSED catalog=1 base=1 aircraft=1 naval=1 movement=air+sea")
	quit(0)

func _find_military_unit(item_id: String) -> Node3D:
	for unit in game.get("military_units"):
		if is_instance_valid(unit) and str(unit.get_meta("military_item_id", "")) == item_id:
			return unit
	return null

func _frame_node(target: Node3D, distance: float) -> void:
	var center := target.global_position
	pivot.global_position = center
	camera.global_position = center + Vector3(distance * 0.72, distance * 0.62, distance * 0.72)
	camera.look_at(center, Vector3.UP)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = distance
	camera.far = 500.0
	camera.make_current()
	camera.force_update_transform()

func _settle_and_save(name: String) -> bool:
	for frame_index in 5:
		await process_frame
	return _save_capture(name)

func _save_capture(name: String) -> bool:
	var image := root.get_viewport().get_texture().get_image()
	if image.is_empty():
		push_error("Military visual audit: empty viewport image for " + name)
		return false
	var path := "/tmp/tiger-city-military-" + name + ".png"
	var result := image.save_png(path)
	if result != OK:
		push_error("Military visual audit: failed to save " + name + " screenshot")
		return false
	print("MILITARY_SCREENSHOT=", path, " SIZE=", image.get_size())
	return true

func _count_meshes(node: Node) -> int:
	var total := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		total += _count_meshes(child)
	return total
