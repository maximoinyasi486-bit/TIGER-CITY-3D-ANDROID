extends RefCounted
## Deterministic shortest-path planner for orthogonal navigable waterway cells.

static func _key_cell(key: String) -> Vector2i:
	var parts := key.split(":")
	if parts.size() != 2:
		return Vector2i.ZERO
	return Vector2i(int(parts[0]), int(parts[1]))

static func _cell_key(cell: Vector2i) -> String:
	return str(cell.x) + ":" + str(cell.y)

static func _neighbors(network: Dictionary, key: String) -> Array[String]:
	var cell := _key_cell(key)
	var result: Array[String] = []
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var next_key := _cell_key(cell + offset)
		if network.has(next_key):
			result.append(next_key)
	result.sort()
	return result

static func find_path(network: Dictionary, start_key: String, destination_key: String) -> Array[String]:
	var empty: Array[String] = []
	if not network.has(start_key) or not network.has(destination_key):
		return empty
	if start_key == destination_key:
		return [start_key]
	var frontier: Array[String] = [start_key]
	var head := 0
	var parent: Dictionary = {start_key: ""}
	while head < frontier.size():
		var current := frontier[head]
		head += 1
		for next_key in _neighbors(network, current):
			if parent.has(next_key):
				continue
			parent[next_key] = current
			if next_key == destination_key:
				var path: Array[String] = [destination_key]
				var cursor := destination_key
				while cursor != start_key:
					cursor = str(parent[cursor])
					path.push_front(cursor)
				return path
			frontier.append(next_key)
	return empty

static func nearest_key(network: Dictionary, point: Vector3) -> String:
	var best_key := ""
	var best_distance := INF
	var keys: Array = network.keys()
	keys.sort()
	for key_value in keys:
		var key := str(key_value)
		var candidate: Vector3 = network[key]
		# Channel matching is a map-plane query; terrain/water elevation must not
		# make a horizontally adjacent canal cell appear farther away.
		var dx := point.x - candidate.x
		var dz := point.z - candidate.z
		var distance := dx * dx + dz * dz
		if distance < best_distance:
			best_distance = distance
			best_key = key
	return best_key

static func farthest_reachable_key(network: Dictionary, start_key: String) -> String:
	if not network.has(start_key):
		return ""
	var frontier: Array[String] = [start_key]
	var distances: Dictionary = {start_key: 0}
	var head := 0
	var farthest := start_key
	while head < frontier.size():
		var current := frontier[head]
		head += 1
		for next_key in _neighbors(network, current):
			if distances.has(next_key):
				continue
			distances[next_key] = int(distances[current]) + 1
			frontier.append(next_key)
			if int(distances[next_key]) > int(distances[farthest]) or (int(distances[next_key]) == int(distances[farthest]) and next_key < farthest):
				farthest = next_key
	return farthest

static func has_clearance(candidate: Vector3, occupied_positions: Array[Vector3], minimum_separation: float) -> bool:
	var required := maxf(0.0, minimum_separation)
	for occupied_position in occupied_positions:
		if candidate.distance_squared_to(occupied_position) < required * required:
			return false
	return true

## Require room for the vessel beam plus a safety margin on both sides.
static func has_width_clearance(vessel_beam: float, channel_width: float, safety_margin: float = 0.35) -> bool:
	if vessel_beam <= 0.0 or channel_width <= 0.0:
		return false
	return channel_width >= vessel_beam + maxf(0.0, safety_margin) * 2.0

## A berth is enterable only when the final route leg is long enough and
## approaches the berth from the permitted channel-facing direction.
static func path_has_width_clearance(route_keys: Array, widths: Dictionary, vessel_beam: float, safety_margin: float = 0.35) -> bool:
	if route_keys.is_empty():
		return false
	for key_value in route_keys:
		var key := str(key_value)
		if not widths.has(key) or not has_width_clearance(vessel_beam, float(widths[key]), safety_margin):
			return false
	return true

static func has_berth_approach(route: Array[Vector3], berth: Vector3, approach_direction: Vector3, minimum_leg: float = 3.0, max_angle_degrees: float = 35.0) -> bool:
	if route.size() < 2 or approach_direction.length_squared() < 0.0001:
		return false
	var final_point: Vector3 = route[route.size() - 1]
	var previous_point: Vector3 = route[route.size() - 2]
	if final_point.distance_to(berth) > 0.75:
		return false
	var leg := final_point - previous_point
	leg.y = 0.0
	var approach := approach_direction.normalized()
	approach.y = 0.0
	if leg.length() < maxf(0.1, minimum_leg):
		return false
	if approach.length_squared() < 0.0001:
		return false
	return leg.normalized().dot(approach) >= cos(deg_to_rad(clampf(max_angle_degrees, 0.0, 89.0)))
