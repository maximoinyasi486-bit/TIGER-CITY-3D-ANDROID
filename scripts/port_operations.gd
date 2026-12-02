extends RefCounted
## Deterministic port berth, cargo and passenger service state. All values are save-safe dictionaries.

static func create_state() -> Dictionary:
	return {
		"berths": [],
		"vessels": [],
		"cargo_stock": 0,
		"passengers_waiting": 0,
		"cargo_revenue": 0,
		"passenger_revenue": 0,
		"cargo_deliveries": 0,
		"passenger_trips": 0
	}

static func sanitize_state(source: Variant) -> Dictionary:
	var state := create_state()
	if typeof(source) != TYPE_DICTIONARY:
		return state
	for key in ["berths", "vessels"]:
		if typeof(source.get(key, [])) == TYPE_ARRAY:
			state[key] = source[key].duplicate(true)
	for key in ["cargo_stock", "passengers_waiting", "cargo_revenue", "passenger_revenue", "cargo_deliveries", "passenger_trips"]:
		state[key] = maxi(0, int(source.get(key, 0)))
	return state

static func add_berth(source: Dictionary, berth_id: String, berth_type: String) -> Dictionary:
	var state := sanitize_state(source)
	if berth_id.strip_edges().is_empty() or berth_type not in ["cargo", "passenger", "service"]:
		return state
	for berth in state.berths:
		if str(berth.get("id", "")) == berth_id:
			return state
	state.berths.append({"id": berth_id, "type": berth_type, "occupied_by": ""})
	return state

static func dock_vessel(source: Dictionary, vessel_id: String, vessel_type: String, berth_id: String, capacity: int = 40) -> Dictionary:
	var state := sanitize_state(source)
	if vessel_id.strip_edges().is_empty() or capacity <= 0:
		return state
	for vessel in state.vessels:
		if str(vessel.get("id", "")) == vessel_id:
			return state
	for berth_index in state.berths.size():
		var berth: Dictionary = state.berths[berth_index]
		if str(berth.get("id", "")) != berth_id or str(berth.get("occupied_by", "")) != "":
			continue
		var required := "cargo" if vessel_type == "cargo" else ("passenger" if vessel_type == "ferry" else "service")
		if str(berth.get("type", "")) not in [required, "service"]:
			return state
		berth["occupied_by"] = vessel_id
		state.berths[berth_index] = berth
		state.vessels.append({
			"id": vessel_id, "type": vessel_type, "berth_id": berth_id,
			"capacity": capacity, "service_remaining": 8.0,
			"status": "docked", "last_service_count": 0
		})
		return state
	return state

static func queue_passengers(source: Dictionary, count: int) -> Dictionary:
	var state := sanitize_state(source)
	state.passengers_waiting += maxi(0, count)
	return state

static func advance(source: Dictionary, delta: float) -> Dictionary:
	var state := sanitize_state(source)
	var elapsed := maxf(0.0, delta)
	for vessel_index in state.vessels.size():
		var vessel: Dictionary = state.vessels[vessel_index]
		var status := str(vessel.get("status", ""))
		if status == "underway":
			var voyage_left := maxf(0.0, float(vessel.get("voyage_remaining", 0.0)) - elapsed)
			vessel["voyage_remaining"] = voyage_left
			if voyage_left <= 0.0:
				for berth_index in state.berths.size():
					var berth: Dictionary = state.berths[berth_index]
					if str(berth.get("id", "")) != str(vessel.get("berth_id", "")):
						continue
					if str(berth.get("occupied_by", "")) == "":
						berth["occupied_by"] = str(vessel.get("id", ""))
						state.berths[berth_index] = berth
						vessel["status"] = "docked"
						vessel["service_remaining"] = 8.0
					else:
						vessel["voyage_remaining"] = 2.0
					break
		elif status == "docked":
			var remaining := maxf(0.0, float(vessel.get("service_remaining", 0.0)) - elapsed)
			vessel["service_remaining"] = remaining
			if remaining <= 0.0:
				if str(vessel.get("type", "")) == "cargo":
					var delivered := int(vessel.get("capacity", 0))
					state.cargo_stock += delivered
					state.cargo_revenue += delivered * 5
					state.cargo_deliveries += 1
					vessel["last_service_count"] = delivered
				elif str(vessel.get("type", "")) == "ferry":
					var boarded := mini(state.passengers_waiting, int(vessel.get("capacity", 0)))
					state.passengers_waiting -= boarded
					state.passenger_revenue += boarded * 3
					state.passenger_trips += 1
					vessel["last_service_count"] = boarded
				vessel["status"] = "ready_to_depart"
		state.vessels[vessel_index] = vessel
	return state

static func depart(source: Dictionary, vessel_id: String) -> Dictionary:
	var state := sanitize_state(source)
	for vessel_index in state.vessels.size():
		var vessel: Dictionary = state.vessels[vessel_index]
		if str(vessel.get("id", "")) != vessel_id or str(vessel.get("status", "")) != "ready_to_depart":
			continue
		for berth_index in state.berths.size():
			var berth: Dictionary = state.berths[berth_index]
			if str(berth.get("id", "")) == str(vessel.get("berth_id", "")) and str(berth.get("occupied_by", "")) == vessel_id:
				berth["occupied_by"] = ""
				state.berths[berth_index] = berth
		vessel["status"] = "underway"
		vessel["voyage_remaining"] = 10.0
		state.vessels[vessel_index] = vessel
		return state
	return state
