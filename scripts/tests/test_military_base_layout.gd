extends SceneTree

const Layout = preload("res://scripts/military/military_base_layout.gd")
var failed := false

func _initialize() -> void:
	var small := Layout.footprint_cells(Vector2i(10, 10), Vector2i(3, 3))
	_check(small.size() == 9, "3x3 installation must reserve nine grid cells")
	_check(small.has(Vector2i(9, 9)) and small.has(Vector2i(11, 11)), "Odd footprints must be centered")
	var large := Layout.footprint_cells(Vector2i(10, 10), Vector2i(8, 6))
	_check(large.size() == 48, "8x6 headquarters must reserve 48 grid cells")
	_check(Layout.footprints_overlap(small, large), "Overlapping military footprints must be rejected")
	var separated := Layout.footprint_cells(Vector2i(20, 20), Vector2i(4, 4))
	_check(not Layout.footprints_overlap(small, separated), "Separated bases must remain placeable")
	if failed:
		push_error("MILITARY BASE LAYOUT TESTS FAILED")
		quit(1)
	else:
		print("MILITARY BASE LAYOUT TESTS PASSED")
		quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
