extends RefCounted
## Deterministic military roster state. Presentation and 3D scene creation stay in main.gd.

const MilitaryCatalog = preload("res://scripts/military_catalog.gd")

static func create_state() -> Dictionary:
	return {"roster": [], "next_id": 1}

static func recruit(state: Dictionary, unit_id: String, city_level: int, treasury: int) -> Dictionary:
	var entry := MilitaryCatalog.get_unit(unit_id)
	if entry.is_empty():
		return {"ok": false, "reason": "unknown_unit"}
	if not bool(entry.get("available", false)):
		return {"ok": false, "reason": "asset_unavailable"}
	if city_level < int(entry.get("unlock_level", 9999)):
		return {"ok": false, "reason": "locked"}
	var cost := int(entry.get("cost", 0))
	if treasury < cost:
		return {"ok": false, "reason": "insufficient_funds"}
	var next_id := int(state.get("next_id", 1))
	var instance_id := "mil-%06d" % next_id
	var roster: Array = state.get("roster", [])
	roster.append({
		"instance_id": instance_id,
		"unit_id": unit_id,
		"status": "reserve",
		"order": "hold",
		"x": 0.0,
		"z": 0.0,
		"target_x": 0.0,
		"target_z": 0.0
	})
	state["roster"] = roster
	state["next_id"] = next_id + 1
	return {"ok": true, "instance_id": instance_id, "cost": cost, "treasury_after": treasury - cost}

static func deploy(state: Dictionary, instance_id: String, position: Vector3, base_bounds: AABB, occupied_cells: Dictionary, grid_size: float = 4.0) -> Dictionary:
	if grid_size <= 0.0:
		return {"ok": false, "reason": "invalid_grid"}
	if not base_bounds.has_point(Vector3(position.x, base_bounds.position.y, position.z)):
		return {"ok": false, "reason": "outside_base_area"}
	var cell_key := _cell_key(position, grid_size)
	if occupied_cells.has(cell_key):
		return {"ok": false, "reason": "occupied"}
	var roster: Array = state.get("roster", [])
	for index in range(roster.size()):
		var unit: Dictionary = roster[index]
		if str(unit.get("instance_id", "")) != instance_id:
			continue
		if str(unit.get("status", "reserve")) != "reserve":
			return {"ok": false, "reason": "not_in_reserve"}
		unit["status"] = "deployed"
		unit["order"] = "hold"
		unit["x"] = position.x
		unit["z"] = position.z
		roster[index] = unit
		state["roster"] = roster
		return {"ok": true, "cell_key": cell_key}
	return {"ok": false, "reason": "unit_not_found"}

static func issue_order(state: Dictionary, instance_id: String, order: String, target: Vector3 = Vector3.ZERO, world_bounds: AABB = AABB()) -> Dictionary:
	if not ["move", "hold", "return_to_base"].has(order):
		return {"ok": false, "reason": "invalid_order"}
	var roster: Array = state.get("roster", [])
	for index in range(roster.size()):
		var unit: Dictionary = roster[index]
		if str(unit.get("instance_id", "")) != instance_id:
			continue
		if str(unit.get("status", "")) != "deployed":
			return {"ok": false, "reason": "unit_not_deployed"}
		if order == "move" and world_bounds.size != Vector3.ZERO and not world_bounds.has_point(Vector3(target.x, world_bounds.position.y, target.z)):
			return {"ok": false, "reason": "target_out_of_bounds"}
		unit["order"] = order
		if order == "move":
			unit["target_x"] = target.x
			unit["target_z"] = target.z
		roster[index] = unit
		state["roster"] = roster
		return {"ok": true}
	return {"ok": false, "reason": "unit_not_found"}

static func save_payload(state: Dictionary) -> Dictionary:
	var roster: Array = state.get("roster", [])
	return {
		"military_roster": roster.duplicate(true),
		"military_next_id": int(state.get("next_id", 1))
	}

static func restore(payload: Dictionary) -> Dictionary:
	var restored := create_state()
	var source: Variant = payload.get("military_roster", [])
	if source is Array:
		var seen: Dictionary = {}
		for raw_unit in source:
			if not raw_unit is Dictionary:
				continue
			var unit: Dictionary = raw_unit.duplicate(true)
			var instance_id := str(unit.get("instance_id", ""))
			var unit_id := str(unit.get("unit_id", ""))
			if instance_id.is_empty() or seen.has(instance_id) or MilitaryCatalog.get_unit(unit_id).is_empty():
				continue
			if not ["reserve", "deployed"].has(str(unit.get("status", ""))):
				continue
			if not ["hold", "move", "return_to_base"].has(str(unit.get("order", ""))):
				unit["order"] = "hold"
			unit["x"] = float(unit.get("x", 0.0))
			unit["z"] = float(unit.get("z", 0.0))
			unit["target_x"] = float(unit.get("target_x", 0.0))
			unit["target_z"] = float(unit.get("target_z", 0.0))
			seen[instance_id] = true
			(restored["roster"] as Array).append(unit)
	restored["next_id"] = maxi(1, int(payload.get("military_next_id", 1)))
	return restored

static func _cell_key(position: Vector3, grid_size: float) -> String:
	return "%d:%d" % [roundi(position.x / grid_size), roundi(position.z / grid_size)]
