extends RefCounted
class_name MilitaryRTSSimulation
## Deterministic, presentation-independent RTS combat simulation.
## Scene nodes and touch UI issue commands to this model; visuals never own combat state.

signal unit_created(unit_id: int)
signal unit_destroyed(unit_id: int)
signal match_finished(winning_team: int)

const UNIT_DEFINITIONS := {
	"infantry": {"cost": 100, "hp": 100.0, "speed": 3.2, "range": 7.0, "damage": 12.0, "cooldown": 1.0},
	"scout_vehicle": {"cost": 250, "hp": 260.0, "speed": 5.2, "range": 10.0, "damage": 20.0, "cooldown": 1.2},
	"tank": {"cost": 500, "hp": 620.0, "speed": 2.6, "range": 13.0, "damage": 55.0, "cooldown": 2.0},
	"artillery": {"cost": 650, "hp": 300.0, "speed": 1.8, "range": 25.0, "damage": 75.0, "cooldown": 3.0},
	"fighter": {"cost": 800, "hp": 420.0, "speed": 8.0, "range": 18.0, "damage": 48.0, "cooldown": 1.5},
	"patrol_boat": {"cost": 700, "hp": 520.0, "speed": 4.0, "range": 16.0, "damage": 42.0, "cooldown": 1.8}
}

var teams: Dictionary = {}
var units: Dictionary = {}
var next_unit_id: int = 1
var winner: int = -1


func configure_team(team_id: int, starting_resources: int = 1500) -> void:
	teams[team_id] = {"resources": maxi(0, starting_resources)}


func get_unit_catalogue() -> Dictionary:
	return UNIT_DEFINITIONS.duplicate(true)


func produce_unit(team_id: int, unit_type: String, spawn_position: Vector2) -> int:
	if winner != -1 or not teams.has(team_id) or not UNIT_DEFINITIONS.has(unit_type):
		return -1
	var definition: Dictionary = UNIT_DEFINITIONS[unit_type]
	var team: Dictionary = teams[team_id]
	var cost := int(definition["cost"])
	if int(team["resources"]) < cost:
		return -1
	team["resources"] = int(team["resources"]) - cost
	teams[team_id] = team
	var unit_id := next_unit_id
	next_unit_id += 1
	units[unit_id] = {
		"id": unit_id, "team": team_id, "type": unit_type,
		"position": spawn_position, "hp": float(definition["hp"]),
		"max_hp": float(definition["hp"]), "speed": float(definition["speed"]),
		"range": float(definition["range"]), "damage": float(definition["damage"]),
		"cooldown": float(definition["cooldown"]), "attack_timer": 0.0,
		"command": "hold", "destination": spawn_position, "target_id": -1
	}
	unit_created.emit(unit_id)
	return unit_id


func issue_move(unit_id: int, destination: Vector2) -> bool:
	if not units.has(unit_id):
		return false
	var unit: Dictionary = units[unit_id]
	unit["command"] = "move"
	unit["destination"] = destination
	unit["target_id"] = -1
	units[unit_id] = unit
	return true


func issue_attack(unit_id: int, target_id: int) -> bool:
	if unit_id == target_id or not units.has(unit_id) or not units.has(target_id):
		return false
	var attacker: Dictionary = units[unit_id]
	var target: Dictionary = units[target_id]
	if int(attacker["team"]) == int(target["team"]):
		return false
	attacker["command"] = "attack"
	attacker["target_id"] = target_id
	units[unit_id] = attacker
	return true


func set_hold(unit_id: int) -> bool:
	if not units.has(unit_id):
		return false
	var unit: Dictionary = units[unit_id]
	unit["command"] = "hold"
	unit["target_id"] = -1
	unit["destination"] = unit["position"]
	units[unit_id] = unit
	return true


func tick(delta: float) -> void:
	if delta <= 0.0 or winner != -1:
		return
	var ids: Array = units.keys()
	ids.sort()
	for unit_id in ids:
		if not units.has(unit_id):
			continue
		var unit: Dictionary = units[unit_id]
		unit["attack_timer"] = maxf(0.0, float(unit["attack_timer"]) - delta)
		if unit["command"] == "attack":
			var target_id := int(unit["target_id"])
			if not units.has(target_id):
				unit["command"] = "hold"
				unit["target_id"] = -1
			else:
				var target: Dictionary = units[target_id]
				var distance := Vector2(unit["position"]).distance_to(Vector2(target["position"]))
				if distance <= float(unit["range"]):
					if float(unit["attack_timer"]) <= 0.0:
						target["hp"] = float(target["hp"]) - float(unit["damage"])
						unit["attack_timer"] = float(unit["cooldown"])
						if float(target["hp"]) <= 0.0:
							units.erase(target_id)
							unit_destroyed.emit(target_id)
						else:
							units[target_id] = target
				else:
					unit["position"] = _move_toward(Vector2(unit["position"]), Vector2(target["position"]), float(unit["speed"]) * delta)
		elif unit["command"] == "move":
			var destination := Vector2(unit["destination"])
			var position := Vector2(unit["position"])
			unit["position"] = _move_toward(position, destination, float(unit["speed"]) * delta)
			if Vector2(unit["position"]).distance_to(destination) <= 0.05:
				unit["position"] = destination
				unit["command"] = "hold"
		units[unit_id] = unit
	_evaluate_victory()


func get_unit(unit_id: int) -> Dictionary:
	if not units.has(unit_id):
		return {}
	return (units[unit_id] as Dictionary).duplicate(true)


func get_team_resources(team_id: int) -> int:
	if not teams.has(team_id):
		return 0
	return int((teams[team_id] as Dictionary)["resources"])


func _move_toward(from: Vector2, to: Vector2, distance: float) -> Vector2:
	var remaining := from.distance_to(to)
	if remaining <= distance or remaining == 0.0:
		return to
	return from + (to - from) / remaining * distance


func _evaluate_victory() -> void:
	var alive_teams: Dictionary = {}
	for unit in units.values():
		alive_teams[int(unit["team"])] = true
	if alive_teams.size() == 1 and teams.size() > 1:
		winner = int(alive_teams.keys()[0])
		match_finished.emit(winner)
