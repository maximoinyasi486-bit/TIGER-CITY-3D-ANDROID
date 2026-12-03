extends SceneTree

const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const MainScene = preload("res://scripts/main.gd")
const THUMBNAIL_SIZE := Vector2i(112, 96)
const COLUMNS := 8
const BATCH_SIZE := 8
const OUTPUT_PATH := "/tmp/tiger-city-building-catalogue-thumbnails.png"

func _initialize() -> void:
	call_deferred("_capture_catalogue_thumbnails")


func _capture_catalogue_thumbnails() -> void:
	# Build only the catalogue controls and thumbnail viewports. The full
	# main.tscn is intentionally not instantiated, so traffic, terrain,
	# simulation and city services cannot slow down this visual regression.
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

	var cards: Array[Control] = []
	for child in grid.get_children():
		if child is Control and str(child.name).begins_with("BuildingCard_"):
			cards.append(child as Control)
	if cards.size() != 76 or cards.size() != BuildingCatalog.CATALOG.size():
		_fail("Expected exactly 76 catalogue cards, found %d" % cards.size())
		return

	var rows := int(ceil(float(cards.size()) / float(COLUMNS)))
	var montage := Image.create(COLUMNS * THUMBNAIL_SIZE.x, rows * THUMBNAIL_SIZE.y, false, Image.FORMAT_RGBA8)
	var rendered := 0
	var signatures := {}
	var duplicate_pairs: Array[String] = []
	for card in cards:
		var frame := card.get_node_or_null("BuildingThumbnail") as SubViewportContainer
		var viewport := frame.get_node_or_null("BuildingThumbnailViewport") as SubViewport if is_instance_valid(frame) else null
		if viewport == null:
			_fail("Missing thumbnail viewport for " + str(card.name))
			return
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		rendered += 1
		if rendered % BATCH_SIZE == 0:
			await process_frame
			if not _capture_batch(cards, rendered - BATCH_SIZE, rendered, montage, signatures, duplicate_pairs):
				return
	if rendered % BATCH_SIZE != 0:
		await process_frame
		if not _capture_batch(cards, rendered - (rendered % BATCH_SIZE), rendered, montage, signatures, duplicate_pairs):
			return

	if rendered != 76:
		_fail("Expected 76 rendered thumbnails, got %d" % rendered)
		return
	var save_result := montage.save_png(OUTPUT_PATH)
	if save_result != OK:
		_fail("Could not save thumbnail montage, error=%d" % save_result)
		return
	if not duplicate_pairs.is_empty():
		_fail("Pixel-identical rendered thumbnails: " + "; ".join(duplicate_pairs))
		return
	print("BUILDING_CATALOGUE_THUMBNAIL_AUDIT=PASS")
	print("BUILDING_CATALOGUE_THUMBNAILS_RENDERED=76")
	print("BUILDING_CATALOGUE_THUMBNAIL_MONTAGE=" + OUTPUT_PATH)
	quit(0)


func _capture_batch(cards: Array[Control], start: int, finish: int, montage: Image, signatures: Dictionary, duplicate_pairs: Array[String]) -> bool:
	for index in range(start, finish):
		var card := cards[index]
		var frame := card.get_node("BuildingThumbnail") as SubViewportContainer
		var viewport := frame.get_node("BuildingThumbnailViewport") as SubViewport
		var thumbnail := viewport.get_texture().get_image()
		if thumbnail == null or thumbnail.is_empty():
			return _fail("Empty rendered image for " + str(card.name))
		var actual_size := thumbnail.get_size()
		if actual_size.x < 16 or actual_size.y < 16:
			return _fail("Invalid thumbnail dimensions %s for %s" % [actual_size, card.name])
		if actual_size != THUMBNAIL_SIZE:
			return _fail("Thumbnail dimensions %s do not match required %s for %s" % [actual_size, THUMBNAIL_SIZE, card.name])
		var background := (thumbnail.get_pixel(0, 0) + thumbnail.get_pixel(THUMBNAIL_SIZE.x - 1, 0) + thumbnail.get_pixel(0, THUMBNAIL_SIZE.y - 1) + thumbnail.get_pixel(THUMBNAIL_SIZE.x - 1, THUMBNAIL_SIZE.y - 1)) * 0.25
		var foreground_pixels := 0
		var signature := ""
		for y in range(4, THUMBNAIL_SIZE.y - 4, 4):
			for x in range(4, THUMBNAIL_SIZE.x - 4, 4):
				var pixel := thumbnail.get_pixel(x, y)
				var delta := absf(pixel.r - background.r) + absf(pixel.g - background.g) + absf(pixel.b - background.b)
				if delta > 0.12:
					foreground_pixels += 1
				# Exact normalized pixel bytes avoid false duplicate reports caused by
				# coarse colour quantization of otherwise different buildings.
				
		if foreground_pixels < 12:
			return _fail("No visible building silhouette in " + str(card.name))
		signature = thumbnail.get_data().hex_encode()
		if signatures.has(signature):
			duplicate_pairs.append("%s = %s" % [signatures[signature], card.name])
		else:
			signatures[signature] = card.name
		var row := int(index / COLUMNS)
		var column := index % COLUMNS
		montage.blit_rect(thumbnail, Rect2i(Vector2i.ZERO, THUMBNAIL_SIZE), Vector2i(column * THUMBNAIL_SIZE.x, row * THUMBNAIL_SIZE.y))
		viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	return true


func _fail(message: String) -> bool:
	push_error("BUILDING_CATALOGUE_THUMBNAIL_AUDIT_FAILED: " + message)
	quit(1)
	return false
