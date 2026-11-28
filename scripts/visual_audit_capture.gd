extends SceneTree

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
	# Allow _ready(), imported GLB resources, and several rendered frames to settle.
	for frame_index in range(18):
		await process_frame
	var screenshot := root.get_texture().get_image()
	if screenshot.is_empty():
		push_error("Visual audit failed: viewport returned an empty image")
		quit(1)
		return
	var output_path := "/tmp/tiger-city-visual-audit.png"
	var result := screenshot.save_png(output_path)
	if result != OK:
		push_error("Visual audit failed to save PNG: " + str(result))
		quit(1)
		return
	print("VISUAL_AUDIT_IMAGE=" + output_path + " SIZE=" + str(screenshot.get_size()))
	quit(0)
