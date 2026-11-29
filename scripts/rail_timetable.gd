extends RefCounted
## Deterministic timetable staggering and safe block-entry dispatch.

static func scheduled_delay(train_index: int, headway_seconds: float = 18.0) -> float:
	return maxf(0.0, float(maxi(0, train_index)) * maxf(0.0, headway_seconds))

static func tick_wait(remaining: float, delta: float) -> float:
	return maxf(0.0, maxf(0.0, remaining) - maxf(0.0, delta))

static func can_depart(remaining: float, from_key: String, to_key: String, train_id: String, occupancy: Dictionary) -> bool:
	if remaining > 0.0 or from_key.is_empty() or to_key.is_empty() or from_key == to_key or train_id.is_empty():
		return false
	var endpoints := [from_key, to_key]
	endpoints.sort()
	var owner := str(occupancy.get(endpoints[0] + "|" + endpoints[1], ""))
	return owner.is_empty() or owner == train_id
