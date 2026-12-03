extends SceneTree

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
	assert(game.find_child("MilitaryRosterSelection", true, false) != null, "Military roster selection must be visible")
	assert(game.find_child("MilitaryRecruit", true, false) != null, "Recruit action must be present")
	assert(game.find_child("MilitaryDeploy", true, false) != null, "Deploy action must be present")
	var catalog_script := load("res://scripts/military_catalog.gd")
	assert(catalog_script.validate_catalog().is_empty(), "All available units must have real model assets")
	print("MILITARY_SCENE_INTEGRATION_TESTS_PASSED")
	game.queue_free()
	await process_frame
	quit()
