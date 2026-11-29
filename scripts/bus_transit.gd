extends RefCounted
## Deterministic, save-friendly bus route and passenger accounting helpers.

const DEFAULT_CAPACITY := 40
const DEFAULT_FARE := 3
const RoadRouter = preload("res://scripts/road_router.gd")

static func create_route(route_id: int, stop_keys: Array[String], road_keys: Array[String], capacity: int = DEFAULT_CAPACITY, fare: int = DEFAULT_FARE) -> Dictionary:
	if stop_keys.size() < 2 or stop_keys.size() != road_keys.size():
		return {}
	var unique_stops: Array[String] = []
	var unique_roads: Array[String] = []
	for index in stop_keys.size():
		if stop_keys[index].is_empty() or road_keys[index].is_empty():
			return {}
		if unique_stops.has(stop_keys[index]):
			continue
		unique_stops.append(stop_keys[index])
		unique_roads.append(road_keys[index])
	if unique_stops.size() < 2:
		return {}
	return {
		"id": maxi(1, route_id),
		"name": "Bus Route %02d" % maxi(1, route_id),
		"stop_keys": unique_stops,
		"road_keys": unique_roads,
		"current_stop": 0,
		"passengers": 0,
		"capacity": maxi(1, capacity),
		"fare": maxi(0, fare),
		"revenue": 0,
		"active": true
	}

static func reverse_route(route: Dictionary) -> Dictionary:
	var result := route.duplicate(true)
	var stops: Array = result.get("stop_keys", []).duplicate()
	var roads: Array = result.get("road_keys", []).duplicate()
	stops.reverse()
	roads.reverse()
	result["stop_keys"] = stops
	result["road_keys"] = roads
	result["current_stop"] = 0
	return result

static func advance_stop(route: Dictionary) -> Dictionary:
	var result := route.duplicate(true)
	var count := (result.get("road_keys", []) as Array).size()
	if count > 0:
		result["current_stop"] = (int(result.get("current_stop", 0)) + 1) % count
	return result

static func serve_stop(route: Dictionary, waiting: int, requested_alighting: int) -> Dictionary:
	var result := route.duplicate(true)
	var onboard := clampi(int(result.get("passengers", 0)), 0, maxi(1, int(result.get("capacity", DEFAULT_CAPACITY))))
	var alighted := clampi(requested_alighting, 0, onboard)
	onboard -= alighted
	var boarded := mini(maxi(0, waiting), maxi(0, int(result.get("capacity", DEFAULT_CAPACITY)) - onboard))
	onboard += boarded
	var revenue := boarded * maxi(0, int(result.get("fare", DEFAULT_FARE)))
	result["passengers"] = onboard
	result["revenue"] = int(result.get("revenue", 0)) + revenue
	return {"route": result, "boarded": boarded, "alighted": alighted, "revenue": revenue, "passengers": onboard}

static func operating_cost(route: Dictionary, minutes: int = 1) -> int:
	if not bool(route.get("active", false)):
		return 0
	return maxi(0, minutes) * 18

static func is_route_reachable(route: Dictionary, road_graph: Dictionary) -> bool:
	var roads: Array = route.get("road_keys", [])
	if roads.size() < 2:
		return false
	for index in roads.size():
		var start := str(roads[index])
		var finish := str(roads[(index + 1) % roads.size()])
		if not road_graph.has(start) or not road_graph.has(finish):
			return false
		if start != finish and RoadRouter.find_path(road_graph, start, finish).is_empty():
			return false
	return true
