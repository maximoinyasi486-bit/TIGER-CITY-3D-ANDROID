extends RefCounted
## Maritime vehicle catalogue. A ship is selectable only when its licensed model is present.
const ENTRIES := [
	{"kind":"ship_container","name":"Container cargo ship","description":"Ocean-going container carrier","level":1,"cost":18000,"model":"assets/models/maritime/cargo_ship.glb","class":"cargo"},
	{"kind":"ship_tanker","name":"Oil tanker","description":"Liquid bulk carrier","level":8,"cost":26000,"model":"assets/models/maritime/oil_tanker.glb","class":"tanker"},
	{"kind":"ship_cruise","name":"Passenger cruise ship","description":"Large passenger vessel","level":12,"cost":42000,"model":"assets/models/maritime/cruise_ship.glb","class":"passenger"},
	{"kind":"ship_ferry","name":"Passenger ferry","description":"Coastal passenger transport","level":5,"cost":22000,"model":"assets/models/maritime/passenger_ferry.glb","class":"ferry"},
	{"kind":"ship_bulk","name":"Bulk carrier","description":"Ore and grain carrier","level":10,"cost":30000,"model":"assets/models/maritime/bulk_carrier.glb","class":"bulk"},
	{"kind":"ship_fishing","name":"Fishing trawler","description":"Commercial fishing vessel","level":3,"cost":12000,"model":"assets/models/maritime/fishing_trawler.glb","class":"fishing"},
	{"kind":"ship_tug","name":"Harbor tugboat","description":"Port manoeuvring vessel","level":2,"cost":9000,"model":"assets/models/maritime/tugboat.glb","class":"tug"},
	{"kind":"ship_yacht","name":"Luxury yacht","description":"Private leisure vessel","level":15,"cost":35000,"model":"assets/models/maritime/luxury_yacht.glb","class":"yacht"},
	{"kind":"ship_sailing","name":"Dutch sailing vessel","description":"Detailed heritage sailing ship with hull, rigging and sail PBR maps","level":6,"cost":24000,"model":"assets/models/maritime/dutch_ship_medium/dutch_ship_medium.gltf","class":"sailing"}
]

static func entries() -> Array:
	return ENTRIES.duplicate(true)

static func get_entry(kind: String) -> Dictionary:
	for entry in ENTRIES:
		if str(entry.kind) == kind:
			return entry.duplicate(true)
	return {}
