extends SceneTree
const PortVisualEnhancer = preload("res://scripts/port_visual_enhancer.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	_test_deferred_node_lifecycle()
	_test_facility_geometry()
	print("PORT VISUAL ENHANCER TESTS PASSED")
	quit(0)

func _test_deferred_node_lifecycle() -> void:
	var enhancer := PortVisualEnhancer.new()
	root.add_child(enhancer)
	await process_frame

	# The node_added signal supplies a Node (Object); the deferred callback's
	# Variant boundary must accept it and ignore non-Node3D/non-port candidates.
	var plain_node := Node.new()
	root.add_child(plain_node)
	enhancer.call_deferred("_try_enhance_port", plain_node)
	await process_frame
	assert(plain_node.get_child_count() == 0, "Non-port Node candidates must not generate geometry")
	assert(not plain_node.has_meta("port_visual_upgrade"), "Non-port nodes must remain untouched")

	# A queued callback whose Node3D was detached before dispatch must be ignored.
	var detached_port := Node3D.new()
	detached_port.set_meta("port_kind", "port_customs")
	root.add_child(detached_port)
	root.remove_child(detached_port)
	await process_frame
	assert(not detached_port.has_meta("port_visual_upgrade"), "Detached candidates must not be enhanced")
	detached_port.free()

	# The real node_added -> call_deferred path must enhance a tagged maritime
	# preview/placed-building root after it has entered the tree.
	var port_root := Node3D.new()
	port_root.set_meta("building_kind", "port_passenger_terminal")
	root.add_child(port_root)
	await process_frame
	assert(port_root.has_meta("port_visual_upgrade"), "Deferred maritime candidate was not enhanced")
	assert(port_root.get_meta("port_visual_upgrade") == "waterfront_detail_v2")
	var enhanced_mesh_count := _count_meshes(port_root)
	assert(enhanced_mesh_count >= 35, "Deferred passenger terminal should receive detailed geometry")

	# Re-delivery must not add a second copy of the facility meshes.
	enhancer._on_node_added(port_root)
	await process_frame
	assert(_count_meshes(port_root) == enhanced_mesh_count,
		"Repeated node-added delivery must not generate duplicate meshes")

	# A node queued for deletion before the deferred callback runs must not be
	# inspected or enhanced, and a later port must not be suppressed by a stale ID.
	var doomed_port := Node3D.new()
	doomed_port.set_meta("port_kind", "port_customs")
	root.add_child(doomed_port)
	doomed_port.queue_free()
	await process_frame
	assert(not is_instance_valid(doomed_port), "Queued port fixture should be freed")

	var later_port := Node3D.new()
	later_port.set_meta("port_kind", "port_customs")
	root.add_child(later_port)
	await process_frame
	assert(later_port.has_meta("port_visual_upgrade"),
		"A later facility must not be blocked by a freed node's instance ID")

	plain_node.queue_free()
	port_root.queue_free()
	later_port.queue_free()
	enhancer.queue_free()
	await process_frame

func _test_facility_geometry() -> void:
	var enhancer := PortVisualEnhancer.new()
	var harbor := Node3D.new()
	enhancer.build_port_facility(harbor, "harbor")
	assert(harbor.get_meta("port_visual_upgrade", "") == "waterfront_detail_v2")
	assert(int(harbor.get_meta("port_crane_count", 0)) == 1)
	assert(_count_meshes(harbor) >= 80, "Harbor must contain a quay, crane, fenders, lights and cargo stacks")
	var harbor_count := _count_meshes(harbor)
	enhancer.build_port_facility(harbor, "harbor")
	assert(_count_meshes(harbor) == harbor_count, "Direct facility enhancement must be idempotent")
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
	enhancer.free()

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count
