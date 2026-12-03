extends SceneTree

const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const EXPECTED_THUMBNAIL_SIZE := Vector2i(112, 96)
const COLUMNS := 8

func _initialize() -> void:
	call_deferred("_capture_catalogue_thumbnails")


func _capture_catalogue_thumbnails() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Building catalogue audit failed: main scene could not be loaded")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	# One frame is enough for layout; render thumbnails serially below.
	await process_frame
	await process_frame

	var grid := game.get("build_grid") as GridContainer
	if grid == null:
		push_error("Building catalogue audit failed: BuildCatalogueGrid is missing")
		quit(1)
		return
	var catalogue := game.get("city_control_panel") as Control
	if is_instance_valid(catalogue):
		catalogue.visible = true
	grid.visible = true

	var cards: Array[Control] = []
	for child in grid.get_children():
		if child is Control and str(child.name).begins_with("BuildingCard_"):
			cards.append(child as Control)
	if cards.size() != _building_catalog_count():
		push_error("Building catalogue audit failed: expected %d cards, found %d" % [_building_catalog_count(), cards.size()])
		quit(1)
		return

	var rows := int(ceil(float(cards.size()) / float(COLUMNS)))
	var montage := Image.create(COLUMNS * EXPECTED_THUMBNAIL_SIZE.x, rows * EXPECTED_THUMBNAIL_SIZE.y, false, Image.FORMAT_RGBA8)
	var rendered := 0
	for card in cards:
		var frame := card.get_node_or_null("BuildingThumbnail") as SubViewportContainer
		var preview := frame.get_node_or_null("BuildingThumbnailViewport") as SubViewport if is_instance_valid(frame) else null
		if preview == null:
			push_error("Building catalogue audit failed: missing thumbnail viewport for " + str(card.name))
			quit(1)
			return
		# Bound renderer load by updating only the current thumbnail.
		preview.render_target_update_mode = SubViewport.UPDATE_ONCE
		await process_frame
		await process_frame
		var thumbnail := preview.get_texture().get_image()
		if thumbnail == null or thumbnail.is_empty():
			push_error("Building catalogue audit failed: empty thumbnail for " + str(card.name))
			quit(1)
			return
		var reference := thumbnail.get_pixel(0, 0)
		var varied := 0
		for y in range(0, thumbnail.get_height(), 6):
			for x in range(0, thumbnail.get_width(), 6):
				var pixel := thumbnail.get_pixel(x, y)
				var difference := absf(pixel.r - reference.r) + absf(pixel.g - reference.g) + absf(pixel.b - reference.b)
				if difference > 0.08:
					varied += 1
		if varied < 8:
			push_error("Building catalogue audit failed: thumbnail appears blank or unrendered for " + str(card.name))
			quit(1)
			return
		var row := int(rendered / COLUMNS)
		var column := rendered % COLUMNS
		montage.blit_rect(thumbnail, Rect2i(Vector2i.ZERO, EXPECTED_THUMBNAIL_SIZE), Vector2i(column * EXPECTED_THUMBNAIL_SIZE.x, row * EXPECTED_THUMBNAIL_SIZE.y))
		preview.render_target_update_mode = SubViewport.UPDATE_DISABLED
		rendered += 1

	var output_path := "/tmp/tiger-city-building-catalogue-thumbnails.png"
	var save_result := montage.save_png(output_path)
	if save_result != OK:
		push_error("Building catalogue audit failed to save montage: " + str(save_result))
		quit(1)
		return
	print("BUILDING_CATALOGUE_THUMBNAIL_AUDIT=PASS")
	print("BUILDING_CATALOGUE_THUMBNAILS_RENDERED=", rendered)
	print("BUILDING_CATALOGUE_THUMBNAIL_MONTAGE=", output_path)
	quit(0)


func _building_catalog_count() -> int:
	return BuildingCatalog.CATALOG.size()
