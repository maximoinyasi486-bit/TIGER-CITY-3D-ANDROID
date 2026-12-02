extends RefCounted
class_name ShipNavigationService
## Deterministic waterway routing and berth operations for cargo vessels.
## Water cells are authored on the city's GRID (4 m) and connected cardinally.
## A vessel can only travel through registered water cells; shoreline/land cells
## are therefore impassable by construction.

const CELL_SIZE := 4.0
const DEFAULT_SPEED := 3.2
const BERTH_RADIUS := 0.35

enum VesselState { IDLE, OUTBOUND, BERTHED, RETURNING, BLOCKED }

var water_cells: Dictionary = {}       # cell_key -> Vector3 world position
var ocean_cells: Dictionary = {}       # cell_key -> true
var berths: Dictionary = {}            # berth_id -> cell_key
var vessels: Dictionary = {}           # vessel_id -> serializable operation state

func _key(cell: Vector2i) -> String:
	return "%d:%d" % [cell.x, cell.y]

func world_to_cell(position: Vector3) -> Vector2i:
	return Vector2i(roundi(position.x / CELL_SIZE), roundi(position.z / CELL_SIZE))

func register_water_cell(cell: Vector2i, world_position: Vector3 = Vector3.INF) -> void:
	water_cells[_key(cell)] = Vector3(cell.x * CELL_SIZE, 0.0, cell.y * CELL_SIZE) if world_position == Vector3.INF else world_position

func register_ocean_cell(cell: Vector2i) -> void:
	register_water_cell(cell)
	ocean_cells[_key(cell)] = true

func register_berth(berth_id: String, cell: Vector2i) -> bool:
	if berth_id.is_empty() or not water_cells.has(_key(cell)):
		return false
	berths[berth_id] = _key(cell)
	return true

func connect_water_run(from_cell: Vector2i, to_cell: Vector2i) -> void:
	# Adds an axis-aligned, cardinal run. Diagonal shortcuts are never created.
	var cursor := from_cell
	register_water_cell(cursor)
	while cursor.x != to_cell.x:
		cursor.x += 1 if to_cell.x > cursor.x else -1
		register_water_cell(cursor)
	while cursor.y != to_cell.y:
		cursor.y += 1 if to_cell.y > cursor.y else -1
		register_water_cell(cursor)

func _neighbors(key: String) -> Array[String]:
	var parts := key.split(":")
	var x := int(parts[0])
	var z := int(parts[1])
	var result: Array[String] = []
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var candidate := _key(Vector2i(x, z) + offset)
		if water_cells.has(candidate):
			result.append(candidate)
	return result

func find_water_route(start_cell: Vector2i, goal_cell: Vector2i) -> Array[Vector2i]:
	var start := _key(start_cell)
	var goal := _key(goal_cell)
	if not water_cells.has(start) or not water_cells.has(goal):
		return []
	var frontier: Array[String] = [start]
	var came_from: Dictionary = {start: ""}
	var head := 0
	while head < frontier.size():
		var current: String = frontier[head]
		head += 1
		if current == goal:
			break
		for next_key in _neighbors(current):
			if came_from.has(next_key):
				continue
			came_from[next_key] = current
			frontier.append(next_key)
	if not came_from.has(goal):
		return []
	var reversed: Array[Vector2i] = []
	var cursor := goal
	while cursor != "":
		var parts := cursor.split(":")
		reversed.append(Vector2i(int(parts[0]), int(parts[1])))
		cursor = str(came_from[cursor])
	reversed.reverse()
	return reversed

func find_ocean_route_to_berth(berth_id: String) -> Array[Vector2i]:
	if not berths.has(berth_id):
		return []
	var berth_key := str(berths[berth_id])
	var best: Array[Vector2i] = []
	for ocean_key in ocean_cells.keys():
		var parts := str(ocean_key).split(":")
		var route := find_water_route(Vector2i(int(parts[0]), int(parts[1])), _key_to_cell(berth_key))
		if not route.is_empty() and (best.is_empty() or route.size() < best.size()):
			best = route
	return best

func _key_to_cell(key: String) -> Vector2i:
	var parts := key.split(":")
	return Vector2i(int(parts[0]), int(parts[1]))

func register_vessel(vessel_id: String, cargo_capacity: int = 100) -> bool:
	if vessel_id.is_empty() or cargo_capacity <= 0:
		return false
	vessels[vessel_id] = {
		"state": VesselState.IDLE, "route": [], "route_index": 0,
		"progress": 0.0, "cargo": 0, "capacity": cargo_capacity,
		"berth_id": "", "delivered": 0, "collected": 0
	}
	return true

func dispatch_to_berth(vessel_id: String, berth_id: String) -> bool:
	if not vessels.has(vessel_id) or not berths.has(berth_id):
		return false
	var vessel: Dictionary = vessels[vessel_id]
	var route := find_ocean_route_to_berth(berth_id)
	if route.size() < 2:
		vessel.state = VesselState.BLOCKED
		vessels[vessel_id] = vessel
		return false
	vessel.route = _route_to_world_points(route)
	vessel.route_index = 0
	vessel.progress = 0.0
	vessel.berth_id = berth_id
	vessel.state = VesselState.OUTBOUND
	vessels[vessel_id] = vessel
	return true

func _route_to_world_points(route: Array[Vector2i]) -> Array:
	var points: Array = []
	for cell in route:
		points.append([float(cell.x * CELL_SIZE), float(cell.y * CELL_SIZE)])
	return points

func advance_vessel(vessel_id: String, delta: float, speed: float = DEFAULT_SPEED) -> Dictionary:
	if not vessels.has(vessel_id):
		return {"ok": false, "reason": "unknown_vessel"}
	var vessel: Dictionary = vessels[vessel_id]
	var state := int(vessel.state)
	if state != VesselState.OUTBOUND and state != VesselState.RETURNING:
		var parked_position := Vector3.ZERO
		var parked_direction := Vector3.ZERO
		var parked_route: Array = vessel.route
		if not parked_route.is_empty():
			var parked_point: Array = parked_route[mini(int(vessel.route_index), parked_route.size() - 1)]
			parked_position = Vector3(float(parked_point[0]), 0.16, float(parked_point[1]))
		return {"ok": true, "state": state, "position": parked_position, "direction": parked_direction}
	var route: Array = vessel.route
	var index := int(vessel.route_index)
	var remaining := maxf(0.0, speed) * maxf(0.0, delta)
	while remaining > 0.0 and index < route.size() - 1:
		var a: Array = route[index]
		var b: Array = route[index + 1]
		var segment := Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).length()
		var progress := float(vessel.progress)
		var step := minf(remaining, segment - progress)
		progress += step
		remaining -= step
		if progress >= segment - 0.0001:
			index += 1
			progress = 0.0
		vessel.progress = progress
		vessel.route_index = index
	if index >= route.size() - 1:
		if state == VesselState.OUTBOUND:
			vessel.state = VesselState.BERTHED
			var delivered := int(vessel.cargo)
			vessel.delivered = int(vessel.delivered) + delivered
			vessel.cargo = 0
		else:
			vessel.delivered = int(vessel.delivered) + int(vessel.cargo)
			vessel.cargo = 0
			vessel.state = VesselState.IDLE
	vessels[vessel_id] = vessel
	var pos := Vector3.ZERO
	var direction := Vector3.ZERO
	if not route.is_empty():
		var current_index := mini(index, route.size() - 1)
		var current: Array = route[current_index]
		pos = Vector3(float(current[0]), 0.16, float(current[1]))
		if current_index < route.size() - 1:
			var next_point: Array = route[current_index + 1]
			var segment := Vector2(float(next_point[0]) - float(current[0]), float(next_point[1]) - float(current[1])).length()
			var ratio := clampf(float(vessel.progress) / maxf(segment, 0.0001), 0.0, 1.0)
			pos.x = lerpf(float(current[0]), float(next_point[0]), ratio)
			pos.z = lerpf(float(current[1]), float(next_point[1]), ratio)
			direction = Vector3(float(next_point[0]) - float(current[0]), 0.0, float(next_point[1]) - float(current[1])).normalized()
		elif current_index > 0:
			var previous: Array = route[current_index - 1]
			direction = Vector3(float(current[0]) - float(previous[0]), 0.0, float(current[1]) - float(previous[1])).normalized()
	return {"ok": true, "state": int(vessel.state), "position": pos, "direction": direction}

func load_berth_cargo(vessel_id: String, amount: int) -> bool:
	if not vessels.has(vessel_id) or amount < 0:
		return false
	var vessel: Dictionary = vessels[vessel_id]
	if int(vessel.state) != VesselState.BERTHED:
		return false
	var loaded := mini(amount, int(vessel.capacity))
	vessel.cargo = loaded
	vessel.collected = int(vessel.collected) + loaded
	vessels[vessel_id] = vessel
	return true

func dispatch_return(vessel_id: String) -> bool:
	if not vessels.has(vessel_id):
		return false
	var vessel: Dictionary = vessels[vessel_id]
	if int(vessel.state) != VesselState.BERTHED:
		return false
	var berth_id := str(vessel.berth_id)
	var route := find_ocean_route_to_berth(berth_id)
	if route.size() < 2:
		return false
	route.reverse()
	vessel.route = _route_to_world_points(route)
	vessel.route_index = 0
	vessel.progress = 0.0
	vessel.state = VesselState.RETURNING
	vessels[vessel_id] = vessel
	return true

func save_state() -> Dictionary:
	return {"water_cells": water_cells, "ocean_cells": ocean_cells, "berths": berths, "vessels": vessels}

func load_state(data: Dictionary) -> bool:
	if not data.has("water_cells") or not data.has("ocean_cells") or not data.has("berths") or not data.has("vessels"):
		return false
	if typeof(data.water_cells) != TYPE_DICTIONARY or typeof(data.ocean_cells) != TYPE_DICTIONARY or typeof(data.berths) != TYPE_DICTIONARY or typeof(data.vessels) != TYPE_DICTIONARY:
		return false
	water_cells = data.water_cells.duplicate(true)
	ocean_cells = data.ocean_cells.duplicate(true)
	berths = data.berths.duplicate(true)
	vessels = data.vessels.duplicate(true)
	for vessel_id in vessels:
		var vessel: Dictionary = vessels[vessel_id]
		if not vessel.has("state") or not vessel.has("route") or not vessel.has("cargo") or not vessel.has("capacity"):
			return false
	return true
