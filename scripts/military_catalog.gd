extends RefCounted
## Data-only catalogue for the imported military vehicle assets.
## Infantry branches remain unavailable until real, provenance-checked soldier models are added.

const CATALOG := [
	{"id":"m1a2_abrams","name":"M1A2 Abrams","branch":"Armour","role":"Main battle tank","model_path":"res://assets/models/military/vehicles/type_m1a2.glb","cost":18500,"unlock_level":8,"available":true},
	{"id":"m109a6_paladin","name":"M109A6 Paladin","branch":"Artillery","role":"Self-propelled howitzer","model_path":"res://assets/models/military/vehicles/type_m109a6.glb","cost":14200,"unlock_level":10,"available":true},
	{"id":"m777_howitzer","name":"M777 Howitzer","branch":"Artillery","role":"Towed field artillery","model_path":"res://assets/models/military/vehicles/type_m777.glb","cost":9800,"unlock_level":7,"available":true},
	{"id":"patriot_pac3","name":"MIM-104 Patriot PAC-3","branch":"Air Defence","role":"Long-range air defence launcher","model_path":"res://assets/models/military/vehicles/type_pac3.glb","cost":22500,"unlock_level":18,"available":true},
	{"id":"hq9_air_defence","name":"HQ-9","branch":"Air Defence","role":"Long-range air defence system","model_path":"res://assets/models/military/vehicles/type_hq9.glb","cost":21800,"unlock_level":20,"available":true},
	{"id":"phl03_rocket_artillery","name":"PHL-03","branch":"Artillery","role":"Multiple rocket launcher","model_path":"res://assets/models/military/vehicles/type_phl03.glb","cost":19800,"unlock_level":16,"available":true},
	{"id":"plz05_howitzer","name":"PLZ-05","branch":"Artillery","role":"Tracked self-propelled howitzer","model_path":"res://assets/models/military/vehicles/type_plz05.glb","cost":17600,"unlock_level":14,"available":true},
	{"id":"ural_4320_support","name":"Ural 4320","branch":"Support","role":"Military logistics truck","model_path":"res://assets/models/military/vehicles/ural_4320.glb","cost":7600,"unlock_level":5,"available":true}
]

const BRANCHES := [
	{"id":"armour","name":"Armour","description":"Tracked and protected combat vehicles."},
	{"id":"artillery","name":"Artillery","description":"Towed guns, self-propelled guns and rocket artillery."},
	{"id":"air_defence","name":"Air Defence","description":"Ground-based air defence systems."},
	{"id":"support","name":"Support","description":"Logistics and transport vehicles."},
	{"id":"infantry","name":"Infantry","description":"Rifle squads and dismounted troops; models not yet imported."},
	{"id":"mechanized_infantry","name":"Mechanized Infantry","description":"Infantry carried by armoured vehicles; models not yet imported."},
	{"id":"reconnaissance","name":"Reconnaissance","description":"Scouting and observation teams; models not yet imported."},
	{"id":"engineers","name":"Engineers","description":"Combat engineering teams; models not yet imported."},
	{"id":"medical_support","name":"Medical Support","description":"Field medical and support teams; models not yet imported."},
	{"id":"anti_air_crew","name":"Anti-Air Crew","description":"Dismounted air-defence crews; models not yet imported."}
]

static func entries() -> Array:
	return CATALOG.duplicate(true)

static func branches() -> Array:
	return BRANCHES.duplicate(true)

static func get_unit(unit_id: String) -> Dictionary:
	for entry in CATALOG:
		if str(entry.get("id", "")) == unit_id:
			return entry.duplicate(true)
	return {}

static func entries_for_branch(branch_name: String) -> Array:
	var result: Array = []
	for entry in CATALOG:
		if str(entry.get("branch", "")).to_lower() == branch_name.to_lower():
			result.append(entry.duplicate(true))
	return result

static func is_unlocked(unit_id: String, city_level: int) -> bool:
	var entry := get_unit(unit_id)
	return not entry.is_empty() and bool(entry.get("available", false)) and city_level >= int(entry.get("unlock_level", 9999))

static func validate_catalog() -> Array:
	var errors: Array = []
	var seen: Dictionary = {}
	for entry in CATALOG:
		var unit_id := str(entry.get("id", ""))
		if unit_id.is_empty():
			errors.append("Unit entry has an empty id.")
		elif seen.has(unit_id):
			errors.append("Duplicate unit id: " + unit_id)
		else:
			seen[unit_id] = true
		if str(entry.get("name", "")).is_empty():
			errors.append("Unit " + unit_id + " has no display name.")
		if int(entry.get("cost", 0)) <= 0:
			errors.append("Unit " + unit_id + " has an invalid recruitment cost.")
		if int(entry.get("unlock_level", 0)) < 1:
			errors.append("Unit " + unit_id + " has an invalid unlock level.")
		var model_path := str(entry.get("model_path", ""))
		if model_path.is_empty() or not FileAccess.file_exists(model_path):
			errors.append("Unit " + unit_id + " has no imported model file: " + model_path)
	return errors
