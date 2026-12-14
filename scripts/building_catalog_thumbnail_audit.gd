extends SceneTree

const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const MainScene = preload("res://scripts/main.gd")
const COLUMNS := 8
const BATCH_SIZE := 8
const OUTPUT_PATH := "/tmp/tiger-city-building-catalogue-thumbnails.png"
const PREVIEW_BACKGROUND := Color(0.055, 0.085, 0.12, 1.0)

func _initialize() -> void:
	call_deferred("_capture_catalogue_thumbnails")


func _capture_catalogue_thumbnails() -> void:
	var preview_builder := MainScene.new()
	var ui_root := Control.new()
	ui_root.name = "CatalogueThumbnailAuditRoot"
	ui_root.size = Vector2(1200, 900)
	root.add_child(ui_root)
	var grid := GridContainer.new()
	grid.name = "BuildCatalogueGrid"
	grid.columns = COLUMNS
	grid.size = Vector2(1200, 900)
	ui_root.add_child(grid)

	for entry in BuildingCatalog.CATALOG:
		preview_builder._add_catalog_tool(grid, entry)
	await process_frame
	await RenderingServer.frame_post_draw

	var cards: Array[Control] = []
	for child in grid.get_children():
		if child is Control and str(child.name).begins_with("BuildingCard_"):
			cards.append(child as Control)
	if cards.size() != 77 or cards.size() != BuildingCatalog.CATALOG.size():
		_fail("Expected exactly 77 catalogue cards, found %d" % cards.size())
		return

	var images: Array[Image] = []
	var signatures := {}
	var duplicate_pairs: Array[String] = []
	var card_names: Array[String] = []
	for card in cards:
		card_names.append(str(card.name))

	for start in range(0, cards.size(), BATCH_SIZE):
		var finish := mini(start + BATCH_SIZE, cards.size())
		var batch_viewports: Array[SubViewport] = []
		for index in range(start, finish):
			var card := cards[index]
			var frame := card.get_node_or_null("BuildingThumbnail") as SubViewportContainer
			var viewport := frame.get_node_or_null("BuildingThumbnailViewport") as SubViewport if is_instance_valid(frame) else null
			if viewport == null:
				_fail("Missing thumbnail viewport for " + card_names[index])
				return
			viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
			batch_viewports.append(viewport)
		await process_frame
		await RenderingServer.frame_post_draw

		for offset in range(batch_viewports.size()):
			var index := start + offset
			var viewport := batch_viewports[offset]
			var thumbnail := viewport.get_texture().get_image()
			if thumbnail == null or thumbnail.is_empty():
				_fail("Empty rendered image for " + card_names[index])
				return
			var actual_size := thumbnail.get_size()
			if actual_size.x < 32 or actual_size.y < 32:
				_fail("Invalid thumbnail dimensions %s for %s" % [actual_size, card_names[index]])
				return

			# Compare against the known preview-world background, not an average
			# of the four corners. Tall/wide buildings can occupy a corner and
			# contaminate that average, falsely classifying a valid render as empty.
			var foreground_pixels := 0
			var max_contrast := 0.0
			# Inspect every interior pixel. Sampling every second pixel can
			# miss narrow tower silhouettes after the orthographic camera fit,
			# especially on tall residential towers with a small projected width.
			for y in range(2, actual_size.y - 2):
				for x in range(2, actual_size.x - 2):
					var pixel := thumbnail.get_pixel(x, y)
					var delta := absf(pixel.r - PREVIEW_BACKGROUND.r) + absf(pixel.g - PREVIEW_BACKGROUND.g) + absf(pixel.b - PREVIEW_BACKGROUND.b)
					max_contrast = maxf(max_contrast, delta)
					if delta > 0.075:
						foreground_pixels += 1
			if foreground_pixels < 8:
				_fail("No visible building silhouette in %s (foreground_samples=%d, max_contrast=%.4f)" % [card_names[index], foreground_pixels, max_contrast])
				return

			var signature := thumbnail.get_data().hex_encode()
			if signatures.has(signature):
				duplicate_pairs.append("%s = %s" % [signatures[signature], card_names[index]])
			else:
				signatures[signature] = card_names[index]
			images.append(thumbnail)
			viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
			# Release each GPU render target as soon as its CPU image is copied.
			viewport.queue_free()
		await process_frame
		await RenderingServer.frame_post_draw

	if images.size() != 77:
		_fail("Expected 76 captured images, got %d" % images.size())
		return
	if not duplicate_pairs.is_empty():
		_fail("Pixel-identical rendered thumbnails: " + "; ".join(PackedStringArray(duplicate_pairs)))
		return

	var tile_size := images[0].get_size()
	var rows := int(ceil(float(images.size()) / float(COLUMNS)))
	var montage := Image.create(COLUMNS * tile_size.x, rows * tile_size.y, false, Image.FORMAT_RGBA8)
	for index in range(images.size()):
		if images[index].get_size() != tile_size:
			_fail("Inconsistent thumbnail size for " + card_names[index])
			return
		var row := int(index / COLUMNS)
		var column := index % COLUMNS
		montage.blit_rect(images[index], Rect2i(Vector2i.ZERO, tile_size), Vector2i(column * tile_size.x, row * tile_size.y))
	var save_result := montage.save_png(OUTPUT_PATH)
	if save_result != OK:
		_fail("Could not save thumbnail montage, error=%d" % save_result)
		return
	print("BUILDING_CATALOGUE_THUMBNAIL_AUDIT=PASS")
	print("BUILDING_CATALOGUE_THUMBNAILS_RENDERED=77")
	print("BUILDING_CATALOGUE_THUMBNAIL_SIZE=" + str(tile_size))
	print("BUILDING_CATALOGUE_THUMBNAIL_MONTAGE=" + OUTPUT_PATH)
	quit(0)


func _fail(message: String) -> void:
	push_error("BUILDING_CATALOGUE_THUMBNAIL_AUDIT_FAILED: " + message)
	quit(1)
