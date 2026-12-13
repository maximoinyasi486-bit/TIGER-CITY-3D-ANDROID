extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_dashboard")


func _capture_dashboard() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("DASHBOARD_UI_AUDIT_FAIL: main scene could not be loaded")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for frame_index in range(8):
		await process_frame
		await RenderingServer.frame_post_draw
	var panel := game.find_child("ReferenceDashboardTopBar", true, false) as Control
	var catalogue := game.find_child("ReferenceBuildingCatalogue", true, false) as Control
	var navigation := game.find_child("ReferenceDashboardNavigation", true, false) as Control
	var selected_panel := game.find_child("ReferenceSelectedBuildingPanel", true, false) as Control
	if panel == null or not panel.visible or catalogue == null or not catalogue.visible or navigation == null or selected_panel == null:
		push_error("DASHBOARD_UI_AUDIT_FAIL: approved dashboard panels are missing or hidden")
		quit(1)
		return
	var icon_count := _count_icon_buttons(game)
	print("DASHBOARD_UI_ICON_BUTTONS=", icon_count)
	if icon_count < 8:
		push_error("DASHBOARD_UI_AUDIT_FAIL: expected at least 8 dashboard/catalogue buttons with imported SVG icons")
		quit(1)
		return
	var image := root.get_viewport().get_texture().get_image()
	if image.is_empty() or image.get_width() < 320 or image.get_height() < 180:
		push_error("DASHBOARD_UI_AUDIT_FAIL: screenshot viewport is empty or too small")
		quit(1)
		return
	var output_path := "/tmp/tiger-city-visual-audit-dashboard-ui.png"
	if image.save_png(output_path) != OK:
		push_error("DASHBOARD_UI_AUDIT_FAIL: could not save dashboard screenshot")
		quit(1)
		return
	print("DASHBOARD_UI_AUDIT_PASS screenshot=", output_path, " size=", image.get_size(), " icons=", icon_count)
	quit(0)


func _count_icon_buttons(node: Node) -> int:
	var total := 0
	if node is Button and (node as Button).icon != null:
		total += 1
	for child in node.get_children():
		total += _count_icon_buttons(child)
	return total
