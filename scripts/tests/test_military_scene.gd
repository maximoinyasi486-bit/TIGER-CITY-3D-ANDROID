extends SceneTree

const MilitaryForce = preload("res://scripts/military_force.gd")
const MilitaryCatalog = preload("res://scripts/military_catalog.gd")

func _initialize() -> void:
	call_deferred("_run_scene_test")

func _run_scene_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if not _check(packed != null, "Main scene must load"):
		return
	var game := packed.instantiate()
	if not _check(game != null, "Main scene must instantiate"):
		return
	root.add_child(game)
	await process_frame
	await process_frame
	if not _check(game.find_child("MilitaryBase", true, false) != null, "Military base must be created in the live world"):
		return
	if not _check(game.find_child("MilitaryCatalogue", true, false) != null, "Military catalogue must be connected to City Control Center"):
		return
	var infantry_branch := game.find_child("MilitaryBranch_infantry", true, false) as Button
	if not _check(infantry_branch != null and infantry_branch.disabled, "Infantry must stay visibly locked until real models are imported"):
		return
	if not _check(game.find_child("MilitaryRosterSelection", true, false) != null, "Military roster selection must be visible"):
		return
	if not _check(game.find_child("MilitaryRecruit", true, false) != null, "Recruit action must be present"):
		return
	if not _check(game.find_child("MilitaryDeploy", true, false) != null, "Deploy action must be present"):
		return
	var military_grid := game.find_child("MilitaryCatalogue", true, false) as GridContainer
	if not _check(military_grid != null and military_grid.get_child_count() == 8, "All seven available military models must have catalogue cards"):
		return
	for card in military_grid.get_children():
		var thumbnail_root := card.find_child("MilitaryThumbnailRoot", true, false)
		if not _check(thumbnail_root != null and _count_meshes(thumbnail_root) > 0, "Every catalogue card must render its own imported GLB thumbnail: " + card.name):
			return
	var ural_entry: Dictionary = MilitaryCatalog.get_unit("ural_4320_support")
	if not _check(ural_entry.get("model_path", "") == "res://assets/models/military/vehicles/ural_4320.glb", "Ural catalog preview and deployed model must resolve the same GLB path"):
		return
	var catalog_script := load("res://scripts/military_catalog.gd")
	if not _check(catalog_script.validate_catalog().is_empty(), "Every available military entry must have a real source model"):
		return

	# Exercise live recruitment, deployment, physical movement, return and persistence.
	game.set("player_level", 7)
	game.call("_select_military_catalog_unit", "m777_howitzer")
	game.call("_recruit_selected_military_unit")
	var state: Dictionary = game.get("military_state")
	var roster: Array = state.get("roster", [])
	if not _check(roster.size() == 1, "Recruit action must add a roster unit"):
		return
	var instance_id := str(roster[0].get("instance_id", ""))
	game.call("_deploy_selected_military_unit")
	var models: Dictionary = game.get("military_units")
	if not _check(models.has(instance_id), "Deploy action must instantiate the real 3D GLB model"):
		return
	var model: Node3D = models[instance_id]
	var start_position := model.global_position
	var target := start_position + Vector3(12.0, 0.0, 0.0)
	var world_bounds := AABB(Vector3(-200.0, -2.0, -200.0), Vector3(400.0, 8.0, 400.0))
	if not _check(MilitaryForce.issue_order(state, instance_id, "move", target, world_bounds).ok, "Move order must be accepted"):
		return
	await create_timer(1.5).timeout
	if not _check(model.global_position.distance_to(start_position) > 1.0, "Deployed GLB model must physically move on the map"):
		return
	if not _check(MilitaryForce.issue_order(state, instance_id, "return_to_base").ok, "Return-to-base order must be accepted"):
		return
	var return_deadline := Time.get_ticks_msec() + 8000
	while str(roster[0].get("status", "")) != "reserve" and Time.get_ticks_msec() < return_deadline:
		await create_timer(0.1).timeout
	if not _check(str(roster[0].get("status", "")) == "reserve", "Returning unit must be recovered into reserve"):
		return
	var restored := MilitaryForce.restore(MilitaryForce.save_payload(state))
	if not _check((restored.roster as Array).size() == 1, "Military roster must survive save/restore"):
		return

	print("MILITARY_SCENE_INTEGRATION_TESTS_PASSED")
	game.queue_free()
	await process_frame
	quit(0)


func _check(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("MILITARY_SCENE_TEST_FAILED: " + message)
	quit(1)
	return false


func _count_meshes(node: Node) -> int:
	var total := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		total += _count_meshes(child)
	return total
