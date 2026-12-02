extends Node
class_name MilitaryService
const MilitaryCatalog = preload("res://scripts/military/military_catalog.gd")
## Adapter-driven military simulation. Purchases fail closed until city systems are bound.
signal military_state_changed(state: Dictionary)
signal military_alert(message: String)
var city_level: int = 1
var installations: Array[Dictionary] = []
var vehicles: Array[Dictionary] = []
var trained_personnel: int = 0
var assigned_personnel: int = 0
var readiness: float = 0.0
var last_upkeep: int = 0
var _treasury_getter: Callable
var _treasury_setter: Callable
var _placement_validator: Callable
var _ground_vehicle_registrar: Callable
var _aircraft_registrar: Callable
var _vessel_registrar: Callable

func configure_integrations(treasury_getter: Callable, treasury_setter: Callable, placement_validator: Callable, ground_vehicle_registrar: Callable, aircraft_registrar: Callable, vessel_registrar: Callable) -> void:
	_treasury_getter = treasury_getter
	_treasury_setter = treasury_setter
	_placement_validator = placement_validator
	_ground_vehicle_registrar = ground_vehicle_registrar
	_aircraft_registrar = aircraft_registrar
	_vessel_registrar = vessel_registrar

func integrations_ready() -> bool:
	return _treasury_getter.is_valid() and _treasury_setter.is_valid() and _placement_validator.is_valid()

func _treasury_balance() -> int:
	return maxi(0, int(_treasury_getter.call())) if _treasury_getter.is_valid() else -1

func _debit_treasury(amount: int) -> bool:
	if amount < 0 or not _treasury_getter.is_valid() or not _treasury_setter.is_valid():
		return false
	var balance := _treasury_balance()
	if balance < amount:
		return false
	_treasury_setter.call(balance - amount)
	return true

func get_catalog() -> Array[Dictionary]:
	return MilitaryCatalog.get_catalog(city_level)

func can_build(item_id: String) -> Dictionary:
	var item := MilitaryCatalog.get_item(item_id)
	if item.is_empty():
		return {"ok":false,"reason":"unknown_item"}
	if city_level < int(item.unlock_level):
		return {"ok":false,"reason":"locked","required_level":int(item.unlock_level)}
	var model_path := str(item.get("model", ""))
	if model_path.is_empty() or not FileAccess.file_exists(model_path):
		return {"ok":false,"reason":"missing_model","model":model_path}
	if not integrations_ready():
		return {"ok":false,"reason":"integration_unavailable"}
	if _treasury_balance() < int(item.cost):
		return {"ok":false,"reason":"insufficient_funds"}
	return {"ok":true,"item":item}

func build_installation(item_id: String, grid_position: Vector2i) -> bool:
	var check := can_build(item_id)
	if not bool(check.get("ok",false)):
		return false
	var item: Dictionary = check.item
	if item.kind != "building":
		return false
	var placement: Variant = _placement_validator.call(item,grid_position)
	if placement is Dictionary and not bool(placement.get("ok",false)):
		return false
	if placement is bool and not placement:
		return false
	if not _debit_treasury(int(item.cost)):
		return false
	installations.append({"id":item_id,"grid_position":grid_position,"upgrade_level":1,"active":true})
	_recalculate()
	return true

func purchase_vehicle(item_id: String) -> bool:
	var check := can_build(item_id)
	if not bool(check.get("ok",false)):
		return false
	var item: Dictionary = check.item
	if item.kind != "vehicle" or not _debit_treasury(int(item.cost)):
		return false
	var record := {"id":item_id,"domain":str(item.domain),"active":true}
	vehicles.append(record)
	var registrar: Callable
	match str(item.domain):
		"land": registrar = _ground_vehicle_registrar
		"air": registrar = _aircraft_registrar
		"sea": registrar = _vessel_registrar
	if registrar.is_valid():
		registrar.call(item.duplicate(true),record.duplicate(true))
	_recalculate()
	return true

func upgrade_installation(index: int) -> bool:
	if index < 0 or index >= installations.size():
		return false
	var level := clampi(int(installations[index].get("upgrade_level",1)),1,3)
	if level >= 3:
		return false
	var item := MilitaryCatalog.get_item(str(installations[index].get("id","")))
	if item.is_empty():
		return false
	var cost := int(float(item.cost) * (0.65 * float(level + 1)))
	if not _debit_treasury(cost):
		return false
	installations[index]["upgrade_level"] = level + 1
	_recalculate()
	return true

func set_city_level(level: int) -> void:
	city_level = maxi(1,level)
	military_state_changed.emit(get_state())

func set_personnel_assignment(count: int) -> void:
	assigned_personnel = clampi(count,0,trained_personnel)
	_recalculate()

func recruit_and_train(monthly_training_capacity: int) -> int:
	var capacity := 0
	for installation in installations:
		if bool(installation.get("active",true)):
			var item := MilitaryCatalog.get_item(str(installation.get("id","")))
			capacity += int(item.get("training",0)) * int(installation.get("upgrade_level",1))
	var trained := mini(maxi(0,monthly_training_capacity),capacity)
	trained_personnel += trained
	_recalculate()
	return trained

func simulate_month() -> Dictionary:
	last_upkeep = 0
	for installation in installations:
		if bool(installation.get("active",true)):
			var item := MilitaryCatalog.get_item(str(installation.get("id","")))
			last_upkeep += int(item.get("upkeep",0)) * int(installation.get("upgrade_level",1))
	for vehicle in vehicles:
		if bool(vehicle.get("active",true)):
			last_upkeep += int(MilitaryCatalog.get_item(str(vehicle.get("id",""))).get("upkeep",0))
	var balance := _treasury_balance()
	if balance < 0:
		military_alert.emit("Military treasury integration is not configured.")
	elif balance < last_upkeep:
		military_alert.emit("Military upkeep exceeds city treasury; reduce maintenance.")
	else:
		_treasury_setter.call(balance-last_upkeep)
	_recalculate()
	return get_state()

func get_defense_coverage() -> float:
	var total := 0.0
	for installation in installations:
		if bool(installation.get("active",true)):
			var item := MilitaryCatalog.get_item(str(installation.get("id","")))
			total += float(item.get("defense",0)) * float(installation.get("upgrade_level",1))
	for vehicle in vehicles:
		if bool(vehicle.get("active",true)):
			total += float(MilitaryCatalog.get_item(str(vehicle.get("id",""))).get("defense",0))
	return clampf(total/250.0,0.0,1.0)

func serialize_state() -> Dictionary:
	var saved_installations := installations.duplicate(true)
	for index in saved_installations.size():
		var position: Variant = saved_installations[index].get("grid_position", Vector2i.ZERO)
		if position is Vector2i:
			saved_installations[index]["grid_position"] = [position.x, position.y]
	return {"city_level":city_level,"installations":saved_installations,"vehicles":vehicles.duplicate(true),"trained_personnel":trained_personnel,"assigned_personnel":assigned_personnel,"last_upkeep":last_upkeep}

func restore_state(data: Dictionary) -> void:
	city_level = maxi(1,int(data.get("city_level",1)))
	installations.clear()
	vehicles.clear()
	for entry in data.get("installations",[]):
		if entry is Dictionary and not MilitaryCatalog.get_item(str(entry.get("id",""))).is_empty():
			var copy: Dictionary = entry.duplicate(true)
			var raw_position: Variant = copy.get("grid_position", Vector2i.ZERO)
			if raw_position is Array and raw_position.size() >= 2:
				copy["grid_position"] = Vector2i(int(raw_position[0]), int(raw_position[1]))
			elif raw_position is Dictionary:
				copy["grid_position"] = Vector2i(int(raw_position.get("x",0)), int(raw_position.get("y",0)))
			elif not raw_position is Vector2i:
				copy["grid_position"] = Vector2i.ZERO
			copy["upgrade_level"] = clampi(int(copy.get("upgrade_level",1)),1,3)
			installations.append(copy)
	for entry in data.get("vehicles",[]):
		if entry is Dictionary and not MilitaryCatalog.get_item(str(entry.get("id",""))).is_empty():
			vehicles.append(entry.duplicate(true))
	trained_personnel = maxi(0,int(data.get("trained_personnel",0)))
	assigned_personnel = maxi(0,int(data.get("assigned_personnel",0)))
	last_upkeep = maxi(0,int(data.get("last_upkeep",0)))
	_recalculate()

func get_state() -> Dictionary:
	return {"city_level":city_level,"installations":installations.duplicate(true),"vehicles":vehicles.duplicate(true),"trained_personnel":trained_personnel,"assigned_personnel":assigned_personnel,"readiness":readiness,"defense_coverage":get_defense_coverage(),"monthly_upkeep":last_upkeep,"integrated":integrations_ready()}

func _recalculate() -> void:
	var capacity := 0
	for installation in installations:
		if bool(installation.get("active",true)):
			var item := MilitaryCatalog.get_item(str(installation.get("id","")))
			capacity += int(item.get("staff",0)) * int(installation.get("upgrade_level",1))
	for vehicle in vehicles:
		if bool(vehicle.get("active",true)):
			capacity += int(MilitaryCatalog.get_item(str(vehicle.get("id",""))).get("staff",0))
	assigned_personnel = mini(assigned_personnel,mini(trained_personnel,capacity))
	var staffing := 1.0 if capacity == 0 else float(assigned_personnel)/float(capacity)
	var training := 1.0 if trained_personnel == 0 else minf(1.0,float(trained_personnel)/500.0)
	readiness = clampf(staffing*0.55+training*0.45,0.0,1.0)
	military_state_changed.emit(get_state())
