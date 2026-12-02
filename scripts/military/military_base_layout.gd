extends RefCounted
class_name MilitaryBaseLayout
## Grid-footprint geometry shared by placement validation and regression tests.

static func footprint_cells(center: Vector2i, footprint: Vector2i) -> Array[Vector2i]:
	var width := maxi(1, footprint.x)
	var height := maxi(1, footprint.y)
	var start := center - Vector2i(floori(float(width - 1) / 2.0), floori(float(height - 1) / 2.0))
	var cells: Array[Vector2i] = []
	for x in width:
		for y in height:
			cells.append(start + Vector2i(x, y))
	return cells

static func footprints_overlap(first: Array[Vector2i], second: Array[Vector2i]) -> bool:
	var occupied := {}
	for cell in first:
		occupied[cell] = true
	for cell in second:
		if occupied.has(cell):
			return true
	return false
