extends RefCounted
## Deterministic rail block, signal, switch and station-operation rules.

static func block_id(from_key: String, to_key: String) -> String:
	var endpoints := [from_key, to_key]
	endpoints.sort()
	return endpoints[0] + "|" + endpoints[1]

static func build_block_occupancy(train_states: Array) -> Dictionary:
	# A block can be reported by more than one consist. Never overwrite an
	# earlier owner: doing so can incorrectly turn an occupied block green.
	var occupancy: Dictionary = {}
	for state in train_states:
		if not (state is Dictionary):
			continue
		var train_id := str(state.get("id", ""))
		var from_key := str(state.get("rail_key", ""))
		var to_key := str(state.get("next_rail_key", ""))
		if train_id.is_empty() or from_key.is_empty() or to_key.is_empty() or from_key == to_key:
			continue
		var key := block_id(from_key, to_key)
		var owners: Array = occupancy.get(key, [])
		if not owners.has(train_id):
			owners.append(train_id)
		occupancy[key] = owners
	return occupancy

static func can_enter_block(from_key: String, to_key: String, train_id: String, occupancy: Dictionary) -> bool:
	if from_key.is_empty() or to_key.is_empty() or from_key == to_key:
		return false
	var owners: Array = occupancy.get(block_id(from_key, to_key), [])
	for owner in owners:
		if str(owner) != train_id:
			return false
	return true

static func signal_state(from_key: String, to_key: String, train_id: String, occupancy: Dictionary) -> String:
	return "green" if can_enter_block(from_key, to_key, train_id, occupancy) else "red"

static func choose_next_key(rail_network: Dictionary, current_key: String, previous_key: String, train_index: int, switch_routes: Dictionary = {}) -> String:
	if not rail_network.has(current_key):
		return ""
	var selected := str(switch_routes.get(current_key, ""))
	if not selected.is_empty() and selected != previous_key and rail_network.has(selected):
		var selected_point: Vector3 = rail_network[selected]
		var current_point: Vector3 = rail_network[current_key]
		if current_point.distance_to(selected_point) <= 10.0:
			return selected
	var point: Vector3 = rail_network[current_key]
	var candidates: Array[String] = []
	for offset in [Vector3(4.0, 0, 0), Vector3(-4.0, 0, 0), Vector3(0, 0, 4.0), Vector3(0, 0, -4.0)]:
		var candidate := str(roundi((point.x + offset.x) / 4.0)) + ":" + str(roundi((point.z + offset.z) / 4.0))
		if rail_network.has(candidate) and candidate != previous_key:
			candidates.append(candidate)
	if candidates.is_empty() and not previous_key.is_empty() and rail_network.has(previous_key):
		return previous_key
	if candidates.is_empty():
		return current_key
	candidates.sort()
	return candidates[posmod(train_index, candidates.size())]

static func switch_candidates(rail_network: Dictionary, current_key: String) -> Array[String]:
	var candidates: Array[String] = []
	if not rail_network.has(current_key):
		return candidates
	var point: Vector3 = rail_network[current_key]
	for offset in [Vector3(4.0, 0, 0), Vector3(-4.0, 0, 0), Vector3(0, 0, 4.0), Vector3(0, 0, -4.0)]:
		var candidate := str(roundi((point.x + offset.x) / 4.0)) + ":" + str(roundi((point.z + offset.z) / 4.0))
		if rail_network.has(candidate):
			candidates.append(candidate)
	candidates.sort()
	return candidates


static func cycle_switch_route(rail_network: Dictionary, current_key: String, selected_key: String = "") -> String:
	var candidates := switch_candidates(rail_network, current_key)
	if candidates.size() < 2:
		return ""
	var current_index := candidates.find(selected_key)
	return candidates[0] if current_index < 0 else candidates[(current_index + 1) % candidates.size()]


static func station_dwell_remaining(current_remaining: float, delta: float, dwell_seconds: float = 5.0) -> float:
	if current_remaining <= 0.0:
		return 0.0
	return maxf(0.0, current_remaining - maxf(0.0, delta))

static func start_station_dwell(dwell_seconds: float = 5.0) -> float:
	return maxf(0.0, dwell_seconds)
