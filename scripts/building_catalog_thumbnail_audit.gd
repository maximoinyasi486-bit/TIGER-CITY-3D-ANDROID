extends SceneTree

const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const MainScene = preload("res://scripts/main.gd")
const COLUMNS := 8
const BATCH_SIZE := 8
const OUTPUT_PATH := "/tmp/tiger-city-building-catalogue-thumbnails.png"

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

	var cards: Array[Control] = []
	for child in grid.get_children():
		if child is Control and str(child.name).begins_with("BuildingCard_"):
			cards.append(child as Control)
	if cards.size() != 76 or cards.size() != BuildingCatalog.CATALOG.size():
		_fail("Expected exactly 76 catalogue cards, found %d" % cards.size())
		return

	var images: Array[Image] = []
	var signatures := {}
	var duplicate_pairs: Array[String] = []
	for start in range(0, cards.size(), BATCH_SIZE):
		var finish := mini(start + BATCH_SIZE, cards.size())
		for index in range(start, finish):
			var card := cards[index]
			var frame := card.get_node_or_null("BuildingThumbnail") as SubViewportContainer
			var viewport := frame.get_node_or_null("BuildingThumbnailViewport") as SubViewport if is_instance_valid(frame) else null
			if viewport == null:
				_fail("Missing thumbnail viewport for " + str(card.name))
				return
			viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		await process_frame
		# process_frame fires before the renderer finishes this frame. Wait for
		# the post-draw signal before reading SubViewport textures, otherwise
		# a batch can contain stale/blank frames even when the model is valid.
		await RenderingServer.frame_post_draw
		for index in range(start, finish):
			var card := cards[index]
			var viewport := (card.get_node("BuildingThumbnail/BuildingThumbnailViewport") as SubViewport)
			var thumbnail := viewport.get_texture().get_image()
			if thumbnail == null or thumbnail.is_empty():
				_fail("Empty rendered image for " + str(card.name))
				return
			var actual_size := thumbnail.get_size()
			if actual_size.x < 32 or actual_size.y < 32:
				_fail("Invalid thumbnail dimensions %s for %s" % [actual_size, card.name])
				return
			var background := (thumbnail.get_pixel(0, 0) + thumbnail.get_pixel(actual_size.x - 1, 0) + thumbnail.get_pixel(0, actual_size.y - 1) + thumbnail.get_pixel(actual_size.x - 1, actual_size.y - 1)) * 0.25
			var foreground_pixels := 0
			for y in range(4, actual_size.y - 4, 4):
				for x in range(4, actual_size.x - 4, 4):
					var pixel := thumbnail.get_pixel(x, y)
					var delta := absf(pixel.r - background.r) + absf(pixel.g - background.g) + absf(pixel.b - background.b)
					if delta > 0.12:
						foreground_pixels += 1
			if foreground_pixels < 8:
				# Preserve the failing frame and scene diagnostics so a visual audit
				# failure can be traced to construction, bounds, visibility or camera.
				var kind := str(card.name).trim_prefix("BuildingCard_")
				var model := viewport.get_node_or_null("BuildingThumbnailRoot/Preview_" + kind) as Node3D
				var model_bounds := preview_builder._collect_preview_bounds(model) if model != null else AABB()
				var mesh_count := _count_mesh_instances(model) if model != null else 0
				var diagnostic_path := "/tmp/tiger-city-building-catalogue-failure-" + kind + ".png"
				var diagnostic_save := thumbnail.save_png(diagnostic_path)
				print("CATALOGUE_THUMBNAIL_DIAGNOSTIC kind=", kind,
					" meshes=", mesh_count,
					" bounds=", model_bounds,
					" card_visible=", card.is_visible_in_tree(),
					" frame_visible=", frame.is_visible_in_tree(),
					" viewport_inside_tree=", viewport.is_inside_tree(),
					" foreground_pixels=", foreground_pixels,
					" background=", background,
					" image_size=", actual_size,
					" save_result=", diagnostic_save,
					" image=", diagnostic_path)
				_fail("No visible building silhouette in " + str(card.name))
				return
			var signature := thumbnail.get_data().hex_encode()
			if signatures.has(signature):
				duplicate_pairs.append("%s = %s" % [signatures[signature], card.name])
			else:
				signatures[signature] = card.name
			images.append(thumbnail)
			viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED

	if images.size() != 76:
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
			_fail("Inconsistent thumbnail size for " + str(cards[index].name))
			return
		var row := int(index / COLUMNS)
		var column := index % COLUMNS
		montage.blit_rect(images[index], Rect2i(Vector2i.ZERO, tile_size), Vector2i(column * tile_size.x, row * tile_size.y))
	var save_result := montage.save_png(OUTPUT_PATH)
	if save_result != OK:
		_fail("Could not save thumbnail montage, error=%d" % save_result)
		return
	print("BUILDING_CATALOGUE_THUMBNAIL_AUDIT=PASS")
	print("BUILDING_CATALOGUE_THUMBNAILS_RENDERED=76")
	print("BUILDING_CATALOGUE_THUMBNAIL_SIZE=" + str(tile_size))
	print("BUILDING_CATALOGUE_THUMBNAIL_MONTAGE=" + OUTPUT_PATH)
	quit(0)


func _count_mesh_instances(node: Node) -> int:
	if node == null:
		return 0
	var total := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		total += _count_mesh_instances(child)
	return total


func _fail(message: String) -> void:
	push_error("BUILDING_CATALOGUE_THUMBNAIL_AUDIT_FAILED: " + message)
	quit(1)
