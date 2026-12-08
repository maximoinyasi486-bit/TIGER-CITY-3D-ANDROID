extends RefCounted
## Deterministic shortest-path routing for the orthogonal city road grid.

static func _neighbors(graph: Dictionary, key: String) -> Array[String]:
	var parts := key.split(":")
	if parts.size() != 2:
		return []
	var x := int(parts[0])
	var z := int(parts[1])
	var candidates: Array[String] = [
		str(x - 1) + ":" + str(z),
		str(x) + ":" + str(z - 1),
		str(x) + ":" + str(z + 1),
		str(x + 1) + ":" + str(z)
	]
	var result: Array[String] = []
	for candidate in candidates:
		if graph.has(candidate):
			result.append(candidate)
	result.sort()
	return result


static func connected_components(graph: Dictionary) -> Array[Array]:
	var components: Array[Array] = []
	var visited: Dictionary = {}
	var keys: Array = graph.keys()
	keys.sort()
	for raw_key in keys:
		var start_key := str(raw_key)
		if visited.has(start_key):
			continue
		var component: Array[String] = []
		var frontier: Array[String] = [start_key]
		visited[start_key] = true
		var head := 0
		while head < frontier.size():
			var current := frontier[head]
			head += 1
			component.append(current)
			for neighbor in _neighbors(graph, current):
				if visited.has(neighbor):
					continue
				visited[neighbor] = true
				frontier.append(neighbor)
		component.sort()
		components.append(component)
	return components


static func is_fully_connected(graph: Dictionary) -> bool:
	return graph.is_empty() or connected_components(graph).size() == 1


static func find_path(graph: Dictionary, start_key: String, destination_key: String, blocked_first_key: String = "") -> Array[String]:
	var empty_path: Array[String] = []
	if not graph.has(start_key) or not graph.has(destination_key):
		return empty_path
	if start_key == destination_key:
		return [start_key]
	var frontier: Array[String] = [start_key]
	var parent: Dictionary = {start_key: ""}
	var head := 0
	while head < frontier.size():
		var current := frontier[head]
		head += 1
		for neighbor in _neighbors(graph, current):
			if current == start_key and neighbor == blocked_first_key:
				continue
			if parent.has(neighbor):
				continue
			parent[neighbor] = current
			if neighbor == destination_key:
				var reversed_path: Array[String] = [destination_key]
				var cursor := destination_key
				while cursor != start_key:
					cursor = str(parent[cursor])
					reversed_path.append(cursor)
				reversed_path.reverse()
				return reversed_path
			frontier.append(neighbor)
	return empty_path
