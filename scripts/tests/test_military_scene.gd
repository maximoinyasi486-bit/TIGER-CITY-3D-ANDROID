extends SceneTree

const MilitaryForce = preload("res://scripts/military_force.gd")

func _initialize() -> void:
	call_deferred("_run_scene_test")

func _run_scene_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "Main scene must load")
	var game := packed.instantiate()
	assert(game != null, "Main scene must instantiate")
	root.add_child(game)
	await process_frame
	await process_frame
	assert(game.find_child("MilitaryBase", true, false) != null, "Military base must be created in the live world")
	assert(game.find_child("MilitaryCatalogue", true, false) != null, "Military catalogue must be connected to City Control Center")
	var infantry_branch := game.find_child("MilitaryBranch_infantry", true, false) as Button
	assert(infantry_branch != null and infantry_branch.disabled, "Infantry must stay visibly locked until real models are imported")
	assert(game.find_child("MilitaryRosterSelection", true, false) != null, "Military roster selection must be visible")
	assert(game.find_child("MilitaryRecruit", true, false) != null, "Recruit action must be present")
	assert(game.find_child("MilitaryDeploy", true, false) != null, "Deploy action must be present")
	var military_grid := game.find_child("MilitaryCatalogue", true, false) as GridContainer
	assert(military_grid != null and military_grid.get_child_count() == 7, "Every available military model must have a catalogue card")
	for card in military_grid.get_children():
		var thumbnail_root := card.find_child("MilitaryThumbnailRoot", true, false)
		assert(thumbnail_root != null and _count_meshes(thumbnail_root) > 0, "Each catalogue card must render its own imported GLB thumbnail")
	var catalog_script := load("res://scripts/military_catalog.gd")
	assert(catalog_script.validate_catalog().is_empty(), "All available units must have real model assets")

	# Exercise the live UI callbacks and imported GLB instance, not only the data service.
	game.set("player_level", 7)
	game.call("_select_military_catalog_unit", "m777_howitzer")
	game.call("_recruit_selected_military_unit")
	var state: Dictionary = game.get("military_state")
	var roster: Array = state.get("roster", [])
	assert(roster.size() == 1, "Recruit button callback must add a roster unit")
	var instance_id := str(roster[0].get("instance_id", ""))
	game.call("_deploy_selected_military_unit")
	var models: Dictionary = game.get("military_units")
	assert(models.has(instance_id), "Deploy callback must instantiate the real 3D model")
	var model: Node3D = models[instance_id]
	var start_position := model.position
	var target := start_position + Vector3(12.0, 0.0, 0.0)
	var world_bounds := AABB(Vector3(-200.0, -2.0, -200.0), Vector3(400.0, 8.0, 400.0))
	assert(MilitaryForce.issue_order(state, instance_id, "move", target, world_bounds).ok, "Move order must be accepted")
	await create_timer(1.5).timeout
	assert(model.position.distance_to(start_position) > 1.0, "Deployed GLB model must physically move on the map")
	assert(MilitaryForce.issue_order(state, instance_id, "return_to_base").ok, "Return-to-base order must be accepted")
	await create_timer(3.0).timeout
	assert(str(roster[0].get("status", "")) == "reserve", "Returning unit must be recovered into reserve")
	var restored := MilitaryForce.restore(MilitaryForce.save_payload(state))
	assert((restored.roster as Array).size() == 1, "Military roster must survive save/restore")

	print("MILITARY_SCENE_INTEGRATION_TESTS_PASSED")
	game.queue_free()
	await process_frame
	quit()

func _count_meshes(node: Node) -> int:
	var total := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		total += _count_meshes(child)
	return total
