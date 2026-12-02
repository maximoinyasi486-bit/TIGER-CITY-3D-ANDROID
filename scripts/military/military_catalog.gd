extends RefCounted
class_name MilitaryCatalog
## Data-driven land military content. Values are game-balance units.

const ITEMS := {
	"army_headquarters": {"name":"Army Headquarters","kind":"building","category":"command","cost":180000,"unlock_level":12,"staff":80,"upkeep":1800,"defense":35,"training":0,"model":"res://assets/models/military/army_headquarters.glb","footprint":Vector2i(8, 8)},
	"military_base": {"name":"Military Base","kind":"building","category":"base","cost":240000,"unlock_level":14,"staff":120,"upkeep":2400,"defense":55,"training":10,"model":"res://assets/models/military/military_base.glb","footprint":Vector2i(10, 10)},
	"barracks": {"name":"Barracks","kind":"building","category":"personnel","cost":65000,"unlock_level":10,"staff":30,"upkeep":650,"defense":8,"training":25,"model":"res://assets/models/military/barracks.glb","footprint":Vector2i(5, 4)},
	"training_academy": {"name":"Military Training Academy","kind":"building","category":"personnel","cost":95000,"unlock_level":11,"staff":45,"upkeep":900,"defense":5,"training":60,"model":"res://assets/models/military/training_academy.glb","footprint":Vector2i(6, 5)},
	"armory": {"name":"Armory & Logistics Depot","kind":"building","category":"logistics","cost":80000,"unlock_level":11,"staff":35,"upkeep":850,"defense":12,"training":0,"model":"res://assets/models/military/armory.glb","footprint":Vector2i(5, 5)},
	"military_hospital": {"name":"Military Medical Centre","kind":"building","category":"support","cost":110000,"unlock_level":13,"staff":55,"upkeep":1300,"defense":3,"training":0,"model":"res://assets/models/military/military_medical_centre.glb","footprint":Vector2i(6, 5)},
	"watchtower": {"name":"Security Watchtower","kind":"building","category":"security","cost":28000,"unlock_level":9,"staff":8,"upkeep":220,"defense":15,"training":0,"model":"res://assets/models/military/watchtower.glb","footprint":Vector2i(2, 2)},
	"checkpoint": {"name":"Military Checkpoint","kind":"building","category":"security","cost":18000,"unlock_level":9,"staff":6,"upkeep":160,"defense":9,"training":0,"model":"res://assets/models/military/checkpoint.glb","footprint":Vector2i(3, 2)},
	"motor_pool": {"name":"Armoured Vehicle Motor Pool","kind":"building","category":"logistics","cost":72000,"unlock_level":12,"staff":25,"upkeep":700,"defense":7,"training":0,"model":"res://assets/models/military/motor_pool.glb","footprint":Vector2i(6, 4)},
	"air_defense": {"name":"Air Defence Station","kind":"building","category":"security","cost":135000,"unlock_level":16,"staff":40,"upkeep":1450,"defense":42,"training":0,"model":"res://assets/models/military/air_defense_station.glb","footprint":Vector2i(6, 6)},
	"patrol_jeep": {"name":"Military Patrol Vehicle","kind":"vehicle","category":"ground_vehicle","cost":22000,"unlock_level":10,"staff":2,"upkeep":180,"defense":3,"training":0,"model":"res://assets/models/military/patrol_jeep.glb"},
	"armoured_truck": {"name":"Armoured Transport Truck","kind":"vehicle","category":"ground_vehicle","cost":48000,"unlock_level":12,"staff":3,"upkeep":360,"defense":6,"training":0,"model":"res://assets/models/military/armoured_truck.glb"},
	"armoured_carrier": {"name":"Armoured Personnel Carrier","kind":"vehicle","category":"ground_vehicle","cost":85000,"unlock_level":15,"staff":3,"upkeep":650,"defense":12,"training":0,"model":"res://assets/models/military/armoured_carrier.glb"},
	"rescue_helicopter": {"name":"Military Rescue Helicopter","kind":"vehicle","category":"air_vehicle","cost":160000,"unlock_level":18,"staff":4,"upkeep":1500,"defense":5,"training":0,"model":"res://assets/models/military/rescue_helicopter.glb"}
}

static func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, {}).duplicate(true)

static func get_catalog(city_level: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item_id in ITEMS:
		var item: Dictionary = ITEMS[item_id].duplicate(true)
		item["id"] = item_id
		item["unlocked"] = city_level >= int(item["unlock_level"])
		result.append(item)
	return result
