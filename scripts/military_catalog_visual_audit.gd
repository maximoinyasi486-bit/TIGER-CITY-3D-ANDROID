extends SceneTree

const EXPECTED := [
	"Military Post Base",
	"M1A2 Abrams",
	"M109A6 Paladin",
	"M777",
	"Patriot PAC-3",
	"HQ-9",
	"PHL-03",
	"PLZ-05"
]

func _initialize() -> void:
	call_deferred("_capture_military_catalogue")

func _capture_military_catalogue() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("MILITARY_AUDIT_FAIL: main scene missing")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for frame in range(8):
		await process_frame
	var viewport := root.get_viewport()
	viewport.size = Vector2i(1440, 2200)
	game.set("creative_mode", true)
	game.set("player_level", 50)
	var control_panel := game.get("city_control_panel") as Control
	if control_panel == null:
		push_error("MILITARY_AUDIT_FAIL: city control panel missing")
		quit(1)
		return
	control_panel.visible = true
	control_panel.offset_left = -920.0
	control_panel.offset_right = -12.0
	control_panel.offset_top = 48.0
	control_panel.offset_bottom = -24.0
	game.call("_show_military_catalogue")
	for frame in range(12):
		await process_frame
		await RenderingServer.frame_post_draw
	var scroll := game.get("build_scroll") as ScrollContainer
	if scroll == null:
		push_error("MILITARY_AUDIT_FAIL: catalogue scroll missing")
		quit(1)
		return
	scroll.custom_minimum_size = Vector2(860.0, 1940.0)
	scroll.size = Vector2(860.0, 1940.0)
	scroll.scroll_vertical = 0
	var catalogue := scroll.get_node_or_null("MilitaryCatalogue") as VBoxContainer
	if catalogue == null:
		push_error("MILITARY_AUDIT_FAIL: MilitaryCatalogue UI missing")
		quit(1)
		return
	var found: Array[String] = []
	var preview_signatures: Dictionary = {}
	for card in catalogue.get_children():
		if card is PanelContainer:
			card.custom_minimum_size = Vector2(0, 108)
			var row := card.get_child(0) as HBoxContainer
			if row != null and row.get_child_count() >= 2:
				var thumb := row.get_child(0) as SubViewportContainer
				if thumb != null:
					thumb.custom_minimum_size = Vector2(84, 92)
					var preview := thumb.get_child(0) as SubViewport
					if preview != null:
						preview.size = Vector2i(168, 184)
		await process_frame
		if not card is PanelContainer:
			continue
		var card_row := card.get_child(0) as HBoxContainer
		if card_row == null or card_row.get_child_count() < 2:
			continue
		var preview_container := card_row.get_child(0) as SubViewportContainer
		if preview_container == null or preview_container.get_child_count() == 0:
			continue
		var preview_view := preview_container.get_child(0) as SubViewport
		if preview_view == null or preview_view.get_child_count() == 0:
			continue
		var preview_root := preview_view.get_child(0)
		var model_node: Node = null
		for child in preview_root.get_children():
			if child is Node3D and not child is Camera3D and not child is DirectionalLight3D and not child is OmniLight3D:
				model_node = child
				break
		if model_node == null:
			continue
		var mesh_count := _count_mesh_instances(model_node)
		await RenderingServer.frame_post_draw
		var preview_image := preview_view.get_texture().get_image()
		if preview_image.is_empty():
			push_error("MILITARY_AUDIT_FAIL: rendered preview image is empty for " + str(card.name))
			quit(1)
			return
		var preview_signature := str(hash(preview_image.get_data()))
		if preview_signatures.has(preview_signature):
			push_error("MILITARY_AUDIT_FAIL: visually identical preview for " + str(card.name) + " and " + str(preview_signatures[preview_signature]))
			quit(1)
			return
		preview_signatures[preview_signature] = str(card.name)
		var details := card_row.get_child(1) as VBoxContainer
		var model_name := str(details.get_child(0).text) if details != null and details.get_child_count() > 0 else ""
		if mesh_count < 1:
			push_error("MILITARY_AUDIT_FAIL: preview has no mesh for " + model_name)
			quit(1)
			return
		found.append(model_name)
		print("MILITARY_AUDIT_MODEL name=", model_name, " mesh_count=", mesh_count, " preview_signature=", preview_signature)
	if found.size() != EXPECTED.size():
		push_error("MILITARY_AUDIT_FAIL: expected 8 model previews (base + seven vehicles), found " + str(found.size()) + " names=" + str(found))
		quit(1)
		return
	for expected_name in EXPECTED:
		if not found.has(expected_name):
			push_error("MILITARY_AUDIT_FAIL: missing catalogue model " + expected_name)
			quit(1)
			return
	for frame in range(16):
		await process_frame
		await RenderingServer.frame_post_draw
	var screenshot := viewport.get_texture().get_image()
	if screenshot.is_empty() or screenshot.get_width() < 1000 or screenshot.get_height() < 1800:
		push_error("MILITARY_AUDIT_FAIL: screenshot dimensions invalid " + str(screenshot.get_size()))
		quit(1)
		return
	var output := "/tmp/tiger-city-visual-audit-military-catalogue.png"
	var result := screenshot.save_png(output)
	if result != OK:
		push_error("MILITARY_AUDIT_FAIL: could not save screenshot " + str(result))
		quit(1)
		return
	print("MILITARY_AUDIT_PASS models=", found.size(), " distinct_previews=", preview_signatures.size(), " screenshot=", output, " size=", screenshot.get_size())
	quit(0)

func _count_mesh_instances(node: Node) -> int:
	var total := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		total += _count_mesh_instances(child)
	return total
