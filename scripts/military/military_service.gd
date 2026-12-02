extends Node
class_name MilitaryService
## City-management simulation: staffing, training, readiness, upkeep and protection.

signal military_state_changed(state: Dictionary)
signal military_alert(message: String)

@export var starting_budget: int = 0
var budget: int = 0
var city_level: int = 1
var installations: Array[Dictionary] = []
var vehicles: Array[Dictionary] = []
var trained_personnel: int = 0
var assigned_personnel: int = 0
var readiness: float = 0.0
var last_upkeep: int = 0

func _ready() -> void:
	budget = maxi(0, starting_budget)
	_recalculate()

func get_catalog() -> Array[Dictionary]:
	return MilitaryCatalog.get_catalog(city_level)

func can_build(item_id: String) -> Dictionary:
	var item := MilitaryCatalog.get_item(item_id)
	if item.is_empty():
		return {"ok": false, "reason": "unknown_item"}
	if city_level < int(item.unlock_level):
		return {"ok": false, "reason": "locked", "required_level": item.unlock_level}
	if budget < int(item.cost):
		return {"ok": false, "reason": "insufficient_funds"}
	return {"ok": true, "item": item}

func build_installation(item_id: String, grid_position: Vector2i) -> bool:
	var check := can_build(item_id)
	if not check.ok:
		return false
	var item: Dictionary = check.item
	if item.kind != "building":
		return false
	for placed in installations:
		if String(placed.id) == item_id and Vector2i(placed.grid_position) == grid_position:
			return false
	budget -= int(item.cost)
	installations.append({"id": item_id, "grid_position": grid_position, "upgrade_level": 1, "active": true})
	_recalculate()
	return true

func purchase_vehicle(item_id: String) -> bool:
	var check := can_build(item_id)
	if not check.ok:
		return false
	var item: Dictionary = check.item
	if item.kind != "vehicle":
		return false
	budget -= int(item.cost)
	vehicles.append({"id": item_id, "active": true})
	_recalculate()
	return true

func upgrade_installation(index: int) -> bool:
	if index < 0 or index >= installations.size():
		return false
	var level := int(installations[index].upgrade_level)
	if level >= 3:
		return false
	var base: Dictionary = MilitaryCatalog.get_item(String(installations[index].id))
	var cost := int(base.cost * (0.65 * float(level + 1)))
	if budget < cost:
		return false
	budget -= cost
	installations[index].upgrade_level = level + 1
	_recalculate()
	return true

func set_city_level(level: int) -> void:
	city_level = maxi(1, level)
	military_state_changed.emit(get_state())

func set_personnel_assignment(count: int) -> void:
	assigned_personnel = clampi(count, 0, trained_personnel)
	_recalculate()

func recruit_and_train(monthly_training_capacity: int) -> int:
	var academy_capacity := 0
	for installation in installations:
		if not installation.active:
			continue
		var item := MilitaryCatalog.get_item(String(installation.id))
		academy_capacity += int(item.training) * int(installation.upgrade_level)
	var trained := mini(maxi(0, monthly_training_capacity), academy_capacity)
	trained_personnel += trained
	_recalculate()
	return trained

func simulate_month() -> Dictionary:
	last_upkeep = 0
	for installation in installations:
		if installation.active:
			var item := MilitaryCatalog.get_item(String(installation.id))
			last_upkeep += int(item.upkeep) * int(installation.upgrade_level)
	for vehicle in vehicles:
		if vehicle.active:
			last_upkeep += int(MilitaryCatalog.get_item(String(vehicle.id)).upkeep)
	budget -= last_upkeep
	if budget < 0:
		military_alert.emit("Military budget deficit: reduce upkeep or increase city funding.")
	_recalculate()
	return get_state()

func get_defense_coverage() -> float:
	var total := 0.0
	for installation in installations:
		if installation.active:
			var item := MilitaryCatalog.get_item(String(installation.id))
			total += float(item.defense) * float(installation.upgrade_level)
	for vehicle in vehicles:
		if vehicle.active:
			total += float(MilitaryCatalog.get_item(String(vehicle.id)).defense)
	return clampf(total / 250.0, 0.0, 1.0)

func get_state() -> Dictionary:
	return {"budget": budget, "city_level": city_level, "installations": installations.duplicate(true), "vehicles": vehicles.duplicate(true), "trained_personnel": trained_personnel, "assigned_personnel": assigned_personnel, "readiness": readiness, "defense_coverage": get_defense_coverage(), "monthly_upkeep": last_upkeep}

func _recalculate() -> void:
	var capacity := 0
	for installation in installations:
		if installation.active:
			var item := MilitaryCatalog.get_item(String(installation.id))
			capacity += int(item.staff) * int(installation.upgrade_level)
	for vehicle in vehicles:
		if vehicle.active:
			capacity += int(MilitaryCatalog.get_item(String(vehicle.id)).staff)
	assigned_personnel = mini(assigned_personnel, mini(trained_personnel, capacity))
	var staffing := 1.0 if capacity == 0 else float(assigned_personnel) / float(capacity)
	var training := 1.0 if trained_personnel == 0 else minf(1.0, float(trained_personnel) / 500.0)
	readiness = clampf((staffing * 0.55) + (training * 0.45), 0.0, 1.0)
	military_state_changed.emit(get_state())
