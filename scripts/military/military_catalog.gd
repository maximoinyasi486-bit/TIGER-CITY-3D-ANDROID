extends RefCounted
class_name MilitaryCatalog
## Licensed GLB-backed military content catalogue. Values are game-balance units.
const ITEMS := {
"army_headquarters":{"name":"Army Headquarters","kind":"building","domain":"land","category":"command","cost":180000,"unlock_level":12,"staff":80,"upkeep":1800,"defense":35,"training":0,"model":"res://assets/models/military/army_headquarters.glb","footprint":Vector2i(8,8)},
"military_base":{"name":"Military Base","kind":"building","domain":"land","category":"base","cost":240000,"unlock_level":14,"staff":120,"upkeep":2400,"defense":55,"training":10,"model":"res://assets/models/military/military_base.glb","footprint":Vector2i(10,10)},
"barracks":{"name":"Barracks","kind":"building","domain":"land","category":"personnel","cost":65000,"unlock_level":10,"staff":30,"upkeep":650,"defense":8,"training":25,"model":"res://assets/models/military/barracks.glb","footprint":Vector2i(5,4)},
"training_academy":{"name":"Military Training Academy","kind":"building","domain":"land","category":"personnel","cost":95000,"unlock_level":11,"staff":45,"upkeep":900,"defense":5,"training":60,"model":"res://assets/models/military/training_academy.glb","footprint":Vector2i(6,5)},
"armory":{"name":"Armory & Logistics Depot","kind":"building","domain":"land","category":"logistics","cost":80000,"unlock_level":11,"staff":35,"upkeep":850,"defense":12,"training":0,"model":"res://assets/models/military/armory.glb","footprint":Vector2i(5,5)},
"military_hospital":{"name":"Military Medical Centre","kind":"building","domain":"land","category":"support","cost":110000,"unlock_level":13,"staff":55,"upkeep":1300,"defense":3,"training":0,"model":"res://assets/models/military/military_medical_centre.glb","footprint":Vector2i(6,5)},
"watchtower":{"name":"Security Watchtower","kind":"building","domain":"land","category":"security","cost":28000,"unlock_level":9,"staff":8,"upkeep":220,"defense":15,"training":0,"model":"res://assets/models/military/watchtower.glb","footprint":Vector2i(2,2)},
"checkpoint":{"name":"Military Checkpoint","kind":"building","domain":"land","category":"security","cost":18000,"unlock_level":9,"staff":6,"upkeep":160,"defense":9,"training":0,"model":"res://assets/models/military/checkpoint.glb","footprint":Vector2i(3,2)},
"motor_pool":{"name":"Armoured Vehicle Motor Pool","kind":"building","domain":"land","category":"logistics","cost":72000,"unlock_level":12,"staff":25,"upkeep":700,"defense":7,"training":0,"model":"res://assets/models/military/motor_pool.glb","footprint":Vector2i(6,4)},
"air_defense":{"name":"Air Defence Station","kind":"building","domain":"land","category":"security","cost":135000,"unlock_level":16,"staff":40,"upkeep":1450,"defense":42,"training":0,"model":"res://assets/models/military/watchtower.glb","footprint":Vector2i(6,6)},
"patrol_jeep":{"name":"Military Patrol Vehicle","kind":"vehicle","domain":"land","category":"ground_vehicle","cost":22000,"unlock_level":10,"staff":2,"upkeep":180,"defense":3,"training":0,"model":"res://assets/models/military/patrol_jeep.glb"},
"armoured_truck":{"name":"Armoured Transport Truck","kind":"vehicle","domain":"land","category":"ground_vehicle","cost":48000,"unlock_level":12,"staff":3,"upkeep":360,"defense":6,"training":0,"model":"res://assets/models/military/armoured_truck.glb"},
"armoured_carrier":{"name":"Armoured Personnel Carrier","kind":"vehicle","domain":"land","category":"ground_vehicle","cost":85000,"unlock_level":15,"staff":3,"upkeep":650,"defense":12,"training":0,"model":"res://assets/models/military/armoured_carrier.glb"},
"infantry_squad":{"name":"Infantry Squad","kind":"vehicle","domain":"land","category":"infantry","cost":18000,"unlock_level":10,"staff":8,"upkeep":220,"defense":8,"training":0,"model":"res://assets/models/military/production/infantry_squad.glb"},
"special_forces_team":{"name":"Special Forces Team","kind":"vehicle","domain":"land","category":"special_forces","cost":62000,"unlock_level":18,"staff":6,"upkeep":680,"defense":22,"training":0,"model":"res://assets/models/military/production/special_forces_team.glb"},
"main_battle_tank":{"name":"Main Battle Tank","kind":"vehicle","domain":"land","category":"armour","cost":285000,"unlock_level":21,"staff":4,"upkeep":2800,"defense":52,"training":0,"model":"res://assets/models/military/production/main_battle_tank.glb"},
"self_propelled_artillery":{"name":"Self-Propelled Artillery","kind":"vehicle","domain":"land","category":"artillery","cost":195000,"unlock_level":20,"staff":5,"upkeep":1800,"defense":28,"training":0,"model":"res://assets/models/military/production/self_propelled_artillery.glb"},
"mlrs_launcher":{"name":"Multiple Rocket Launcher","kind":"vehicle","domain":"land","category":"artillery","cost":245000,"unlock_level":23,"staff":5,"upkeep":2300,"defense":30,"training":0,"model":"res://assets/models/military/production/mlrs_launcher.glb"},
"logistics_supply_truck":{"name":"Military Logistics Supply Truck","kind":"vehicle","domain":"land","category":"logistics","cost":52000,"unlock_level":13,"staff":3,"upkeep":390,"defense":4,"training":0,"model":"res://assets/models/military/production/logistics_supply_truck.glb"},
"air_force_command":{"name":"Air Force Command","kind":"building","domain":"air","category":"command","cost":210000,"unlock_level":17,"staff":70,"upkeep":2100,"defense":24,"training":0,"model":"res://assets/models/military/army_headquarters.glb","footprint":Vector2i(8,7)},
"military_airfield":{"name":"Military Airfield","kind":"building","domain":"air","category":"airbase","cost":380000,"unlock_level":20,"staff":95,"upkeep":4200,"defense":30,"training":12,"model":"res://assets/models/military/military_base.glb","footprint":Vector2i(14,10)},
"aircraft_hangar":{"name":"Aircraft Hangar","kind":"building","domain":"air","category":"logistics","cost":125000,"unlock_level":18,"staff":28,"upkeep":1100,"defense":8,"training":0,"model":"res://assets/models/military/motor_pool.glb","footprint":Vector2i(8,6)},
"radar_station":{"name":"Military Radar Station","kind":"building","domain":"air","category":"surveillance","cost":155000,"unlock_level":19,"staff":32,"upkeep":1600,"defense":32,"training":0,"model":"res://assets/models/military/watchtower.glb","footprint":Vector2i(6,6)},
"fighter_jet":{"name":"Military Fighter Aircraft","kind":"vehicle","domain":"air","category":"air_vehicle","cost":320000,"unlock_level":24,"staff":2,"upkeep":3800,"defense":35,"training":0,"model":"res://assets/models/military/fighter_jet.glb"},
"transport_helicopter":{"name":"Military Transport Helicopter","kind":"vehicle","domain":"air","category":"air_vehicle","cost":185000,"unlock_level":20,"staff":4,"upkeep":1900,"defense":8,"training":0,"model":"res://assets/models/military/transport_helicopter.glb"},
"rescue_helicopter":{"name":"Military Rescue Helicopter","kind":"vehicle","domain":"air","category":"air_vehicle","cost":160000,"unlock_level":18,"staff":4,"upkeep":1500,"defense":5,"training":0,"model":"res://assets/models/military/transport_helicopter.glb"},
"naval_headquarters":{"name":"Naval Headquarters","kind":"building","domain":"sea","category":"command","cost":230000,"unlock_level":19,"staff":75,"upkeep":2300,"defense":30,"training":0,"model":"res://assets/models/military/army_headquarters.glb","footprint":Vector2i(8,7)},
"naval_base":{"name":"Naval Base","kind":"building","domain":"sea","category":"naval_base","cost":420000,"unlock_level":22,"staff":110,"upkeep":4600,"defense":48,"training":12,"model":"res://assets/models/military/military_base.glb","footprint":Vector2i(12,10)},
"naval_dock":{"name":"Naval Dockyard","kind":"building","domain":"sea","category":"logistics","cost":190000,"unlock_level":20,"staff":45,"upkeep":1900,"defense":12,"training":0,"model":"res://assets/models/military/motor_pool.glb","footprint":Vector2i(9,5)},
"coastal_radar":{"name":"Coastal Radar Station","kind":"building","domain":"sea","category":"surveillance","cost":145000,"unlock_level":18,"staff":28,"upkeep":1450,"defense":25,"training":0,"model":"res://assets/models/military/watchtower.glb","footprint":Vector2i(5,5)},
"patrol_boat":{"name":"Naval Patrol Boat","kind":"vehicle","domain":"sea","category":"naval_vessel","cost":95000,"unlock_level":17,"staff":6,"upkeep":850,"defense":10,"training":0,"model":"res://assets/models/military/patrol_boat.glb"},
"corvette":{"name":"Naval Corvette","kind":"vehicle","domain":"sea","category":"naval_vessel","cost":420000,"unlock_level":24,"staff":28,"upkeep":4200,"defense":38,"training":0,"model":"res://assets/models/military/patrol_boat.glb"},
"submarine":{"name":"Military Submarine","kind":"vehicle","domain":"sea","category":"naval_vessel","cost":680000,"unlock_level":28,"staff":42,"upkeep":6200,"defense":48,"training":0,"model":"res://assets/models/military/submarine.glb"},
"support_ship":{"name":"Naval Support Ship","kind":"vehicle","domain":"sea","category":"naval_vessel","cost":350000,"unlock_level":23,"staff":32,"upkeep":3400,"defense":16,"training":0,"model":"res://assets/models/military/patrol_boat.glb"}
}
static func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, {}).duplicate(true)
static func get_catalog(city_level: int) -> Array[Dictionary]:
	var model_usage: Dictionary = {}
	for catalog_id in ITEMS:
		var path := str(ITEMS[catalog_id].get("model", ""))
		model_usage[path] = int(model_usage.get(path, 0)) + 1
	var result: Array[Dictionary] = []
	for item_id in ITEMS:
		var item: Dictionary = ITEMS[item_id].duplicate(true)
		var model_path := str(item.get("model", ""))
		item["id"] = item_id
		item["unlocked"] = city_level >= int(item["unlock_level"])
		item["model_shared"] = int(model_usage.get(model_path, 0)) > 1
		# Existing procedural GLBs are a first-pass low-poly foundation, not approved photorealistic art.
		item["asset_quality"] = "prototype_low_poly"
		item["asset_approved"] = false
		result.append(item)
	return result

static func get_asset_quality_report() -> Dictionary:
	var model_usage: Dictionary = {}
	var shared_entries: Array[String] = []
	for item_id in ITEMS:
		var model_path := str(ITEMS[item_id].get("model", ""))
		model_usage[model_path] = int(model_usage.get(model_path, 0)) + 1
	for item_id in ITEMS:
		var model_path := str(ITEMS[item_id].get("model", ""))
		if int(model_usage.get(model_path, 0)) > 1:
			shared_entries.append(item_id)
	return {
		"catalogue_entries": ITEMS.size(),
		"unique_model_paths": model_usage.size(),
		"shared_model_entries": shared_entries,
		"photorealistic_approved_entries": 0,
		"status": "prototype_assets_require_replacement"
	}
