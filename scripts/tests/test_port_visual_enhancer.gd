extends SceneTree
const PortVisualEnhancer = preload("res://scripts/port_visual_enhancer.gd")

func _initialize() -> void:
	var enhancer := PortVisualEnhancer.new()
	var harbor := Node3D.new()
	enhancer.build_port_facility(harbor, "harbor")
	assert(harbor.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2")
	assert(int(harbor.get_meta("port_crane_count", 0)) == 1)
	assert(_count_meshes(harbor) >= 80, "Harbor must contain a quay, crane, fenders, lights and cargo stacks")
	harbor.free()
	var terminal := Node3D.new()
	enhancer.build_port_facility(terminal, "port_container_terminal")
	assert(terminal.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2")
	assert(_count_meshes(terminal) >= 100, "Container terminal must include a gantry crane and corrugated container stacks")
	terminal.free()
	var passenger := Node3D.new()
	enhancer.build_port_facility(passenger, "port_passenger_terminal")
	assert(_count_meshes(passenger) >= 35, "Passenger terminal needs a canopy, gates and passenger apron")
	passenger.free()
	# Exercise the actual SceneTree node_added/deferred path. Passing a Node3D
	# object through call_deferred previously failed at runtime in Godot 4.4.
	var live_enhancer := PortVisualEnhancer.new()
	root.add_child(live_enhancer)
	var live_harbor := Node3D.new()
	live_harbor.name = "LiveHarbor"
	live_harbor.set_meta("port_kind", "harbor")
	root.add_child(live_harbor)
	await process_frame
	assert(live_harbor.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2", "Deferred SceneTree enhancement must complete")
	assert(_count_meshes(live_harbor) >= 80, "Live harbor must receive meshes through node_added")
	live_harbor.free()
	live_enhancer.free()
	enhancer.free()
	print("PORT VISUAL ENHANCER TESTS PASSED")
	quit()

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count
