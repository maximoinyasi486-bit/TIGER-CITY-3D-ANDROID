extends RefCounted
## Deterministic passenger exchange at a rail station.

static func process_station_visit(waiting: int, onboard: int, capacity: int, new_demand: int, alight_count: int, fare: int) -> Dictionary:
	var safe_capacity := maxi(0, capacity)
	var safe_onboard := clampi(onboard, 0, safe_capacity)
	var safe_waiting := maxi(0, waiting) + maxi(0, new_demand)
	var alighted := mini(safe_onboard, maxi(0, alight_count))
	var remaining_onboard := safe_onboard - alighted
	var available_seats := maxi(0, safe_capacity - remaining_onboard)
	var boarded := mini(safe_waiting, available_seats)
	return {
		"waiting": safe_waiting - boarded,
		"onboard": remaining_onboard + boarded,
		"boarded": boarded,
		"alighted": alighted,
		"fare_revenue": boarded * maxi(0, fare)
	}
