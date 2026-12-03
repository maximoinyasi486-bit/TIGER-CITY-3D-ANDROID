extends SceneTree

const PortVisualEnhancer = preload("res://scripts/port_visual_enhancer.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var enhancer := PortVisualEnhancer.new()
	var harbor := Node3D.new()
	enhancer.build_port_facility(harbor, "harbor")
	if not _require(harbor.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2", "Direct harbor enhancement metadata missing"):
		quit(1)
		return
	if not _require(int(harbor.get_meta("port_crane_count", 0)) == 1, "Harbor gantry crane metadata missing"):
		quit(1)
		return
	if not _require(_count_meshes(harbor) >= 80, "Harbor must contain a quay, crane, fenders, lights and cargo stacks"):
		quit(1)
		return
	harbor.free()

	var terminal := Node3D.new()
	enhancer.build_port_facility(terminal, "port_container_terminal")
	if not _require(terminal.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2", "Container terminal enhancement metadata missing") or not _require(_count_meshes(terminal) >= 100, "Container terminal must include a gantry crane and corrugated container stacks"):
		quit(1)
		return
	terminal.free()

	var passenger := Node3D.new()
	enhancer.build_port_facility(passenger, "port_passenger_terminal")
	if not _require(_count_meshes(passenger) >= 35, "Passenger terminal needs a canopy, gates and passenger apron"):
		quit(1)
		return
	passenger.free()
	enhancer.free()

	# Exercise the exact live SceneTree signal path used by the game. Wait for
	# the enhancer to enter the tree and connect before adding the harbor.
	var live_enhancer := PortVisualEnhancer.new()
	root.add_child(live_enhancer)
	await process_frame
	var live_harbor := Node3D.new()
	live_harbor.name = "LiveHarbor"
	live_harbor.set_meta("port_kind", "harbor")
	root.add_child(live_harbor)
	await process_frame
	if not _require(live_harbor.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2", "Live SceneTree harbor was not enhanced from node_added"):
		quit(1)
		return
	if not _require(_count_meshes(live_harbor) >= 80, "Live harbor did not receive detailed meshes through node_added"):
		quit(1)
		return

	# Match _add_city_item(): the root enters the tree before building_kind is
	# assigned. String.capitalize() turns underscores into spaces in its name.
	var live_terminal := Node3D.new()
	live_terminal.name = "Port Container Terminal"
	root.add_child(live_terminal)
	live_terminal.set_meta("building_kind", "port_container_terminal")
	await process_frame
	if not _require(live_terminal.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2", "Deferred maritime building metadata was not detected after node_added"):
		quit(1)
		return
	if not _require(_count_meshes(live_terminal) >= 100, "Live container terminal did not receive its crane and container meshes"):
		quit(1)
		return
	live_terminal.free()
	live_harbor.free()
	live_enhancer.free()
	print("PORT VISUAL ENHANCER TESTS PASSED")
	quit(0)

func _require(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		return false
	return true

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count
