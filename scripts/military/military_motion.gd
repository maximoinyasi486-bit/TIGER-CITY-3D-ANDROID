extends RefCounted
class_name MilitaryMotion
## Deterministic waypoint motion shared by aircraft and naval vessels.

static func advance_route(points: Array, distance: float, speed: float, delta: float, loop_route: bool = true) -> Dictionary:
	if points.size() < 2:
		return {"position": points[0] if not points.is_empty() else Vector3.ZERO, "distance": 0.0, "segment": 0}
	var lengths: Array[float] = []
	var total_length := 0.0
	for index in range(points.size() - 1):
		var segment_start: Vector3 = points[index]
		var segment_end: Vector3 = points[index + 1]
		var segment_length: float = segment_start.distance_to(segment_end)
		lengths.append(segment_length)
		total_length += segment_length
	if loop_route:
		var closing_start: Vector3 = points[points.size() - 1]
		var closing_end: Vector3 = points[0]
		var closing_length: float = closing_start.distance_to(closing_end)
		lengths.append(closing_length)
		total_length += closing_length
	if total_length <= 0.0001:
		return {"position": points[0], "distance": 0.0, "segment": 0}
	var travelled := distance + maxf(0.0, speed) * maxf(0.0, delta)
	travelled = fposmod(travelled, total_length) if loop_route else minf(travelled, total_length)
	var segment := 0
	while segment < lengths.size() - 1 and travelled >= lengths[segment]:
		travelled -= lengths[segment]
		segment += 1
	var from_point: Vector3 = points[segment]
	var to_point: Vector3 = points[(segment + 1) % points.size()] if loop_route or segment + 1 < points.size() else points[segment]
	var segment_length: float = lengths[segment]
	var weight := 0.0 if segment_length <= 0.0001 else travelled / segment_length
	return {"position": from_point.lerp(to_point, weight), "distance": fposmod(distance + maxf(0.0, speed) * maxf(0.0, delta), total_length) if loop_route else travelled + _distance_before(lengths, segment), "segment": segment}

static func _distance_before(lengths: Array[float], segment: int) -> float:
	var total := 0.0
	for index in range(segment):
		total += lengths[index]
	return total
