extends RefCounted
## Data-driven city construction catalogue. Mountain-ready structures are explicitly tagged.
const CATALOG := [
	{"kind":"residential","name":"Starter homes","category":"Residential","level":1,"cost":1200,"floors":2,"style":"home","color":Color(0.77,0.67,0.48),"capacity":8,"mountain":true},
	{"kind":"residential_bungalow","name":"Detached bungalow","category":"Residential","level":1,"cost":1450,"floors":1,"style":"home","color":Color(0.78,0.69,0.53),"capacity":6,"mountain":true},
	{"kind":"residential_cottage","name":"Hillside cottage","category":"Residential","level":2,"cost":1750,"floors":2,"style":"home","color":Color(0.67,0.48,0.34),"capacity":7,"mountain":true},
	{"kind":"residential_villa","name":"Luxury villa","category":"Residential","level":6,"cost":4200,"floors":2,"style":"home","color":Color(0.83,0.76,0.62),"capacity":10,"mountain":true},
	{"kind":"residential_townhouse","name":"Townhouse row","category":"Residential","level":4,"cost":2600,"floors":3,"style":"home","color":Color(0.72,0.57,0.46),"capacity":18,"mountain":false},
	{"kind":"residential_midrise","name":"Apartment blocks","category":"Residential","level":5,"cost":2800,"floors":5,"style":"home","color":Color(0.72,0.62,0.49),"capacity":28,"mountain":false},
	{"kind":"residential_walkup","name":"Walk-up apartments","category":"Residential","level":7,"cost":3900,"floors":4,"style":"home","color":Color(0.72,0.64,0.55),"capacity":32,"mountain":false},
	{"kind":"residential_highrise","name":"Residential towers","category":"Residential","level":12,"cost":7200,"floors":10,"style":"home","color":Color(0.52,0.65,0.72),"capacity":72,"mountain":false},
	{"kind":"residential_luxury_tower","name":"Luxury apartment tower","category":"Residential","level":18,"cost":10800,"floors":16,"style":"tower","color":Color(0.37,0.58,0.70),"capacity":130,"mountain":false},
	{"kind":"residential_sky_garden","name":"Sky-garden residences","category":"Residential","level":25,"cost":15800,"floors":22,"style":"tower","color":Color(0.34,0.62,0.55),"capacity":190,"mountain":false},
	{"kind":"commercial","name":"Local shops","category":"Commercial","level":1,"cost":1800,"floors":2,"style":"shop","color":Color(0.36,0.61,0.76),"capacity":12},
	{"kind":"commercial_market","name":"Covered market","category":"Commercial","level":2,"cost":2400,"floors":2,"style":"shop","color":Color(0.67,0.48,0.30),"capacity":24},
	{"kind":"commercial_retail","name":"Retail centre","category":"Commercial","level":4,"cost":3900,"floors":3,"style":"shop","color":Color(0.40,0.61,0.72),"capacity":40},
	{"kind":"commercial_office","name":"Office buildings","category":"Commercial","level":7,"cost":5200,"floors":7,"style":"shop","color":Color(0.30,0.52,0.68),"capacity":65},
	{"kind":"mall","name":"Shopping mall","category":"Commercial","level":15,"cost":9800,"floors":4,"style":"shop","color":Color(0.54,0.63,0.68),"capacity":120},
	{"kind":"commercial_finance","name":"Financial centre","category":"Commercial","level":17,"cost":11200,"floors":12,"style":"tower","color":Color(0.24,0.42,0.57),"capacity":140},
	{"kind":"hotel","name":"City hotel","category":"Commercial","level":18,"cost":10500,"floors":12,"style":"tower","color":Color(0.57,0.42,0.34),"capacity":90,"mountain":true},
	{"kind":"skyscraper","name":"Signature skyscraper","category":"Commercial","level":20,"cost":12000,"floors":18,"style":"tower","color":Color(0.24,0.38,0.52),"capacity":180},
	{"kind":"commercial_convention","name":"Convention centre","category":"Commercial","level":23,"cost":14800,"floors":6,"style":"civic","color":Color(0.48,0.56,0.62),"capacity":160},
	{"kind":"commercial_tech","name":"Technology campus","category":"Commercial","level":27,"cost":17800,"floors":9,"style":"civic","color":Color(0.30,0.52,0.62),"capacity":210},
	{"kind":"industrial","name":"Small factories","category":"Industrial","level":1,"cost":2200,"floors":2,"style":"factory","color":Color(0.59,0.61,0.62),"capacity":18},
	{"kind":"industrial_warehouse","name":"Logistics warehouse","category":"Industrial","level":3,"cost":3100,"floors":1,"style":"factory","color":Color(0.56,0.53,0.45),"capacity":28},
	{"kind":"industrial_food","name":"Food processing plant","category":"Industrial","level":5,"cost":4200,"floors":2,"style":"factory","color":Color(0.61,0.66,0.52),"capacity":38},
	{"kind":"industrial_textile","name":"Textile mill","category":"Industrial","level":7,"cost":4900,"floors":3,"style":"factory","color":Color(0.55,0.49,0.62),"capacity":46},
	{"kind":"industrial_advanced","name":"Advanced industry","category":"Industrial","level":12,"cost":6800,"floors":4,"style":"factory","color":Color(0.48,0.56,0.59),"capacity":75},
	{"kind":"industrial_auto","name":"Automotive plant","category":"Industrial","level":16,"cost":9200,"floors":3,"style":"factory","color":Color(0.43,0.49,0.54),"capacity":100},
	{"kind":"industrial_refinery","name":"Industrial refinery","category":"Industrial","level":20,"cost":12800,"floors":5,"style":"factory","color":Color(0.48,0.50,0.45),"capacity":120},
	{"kind":"industrial_research","name":"Clean-tech factory","category":"Industrial","level":25,"cost":15600,"floors":5,"style":"civic","color":Color(0.36,0.58,0.55),"capacity":145},
        {"kind":"industrial_grab3d","name":"Advanced Grab3D Factory","category":"Industrial","level":22,"cost":14200,"floors":4,"style":"factory","color":Color(0.48,0.55,0.59),"capacity":130},
	{"kind":"park","name":"City park","category":"Leisure","level":1,"cost":650,"floors":1,"style":"civic","color":Color(0.30,0.52,0.30),"capacity":0,"mountain":true},
	{"kind":"park_playground","name":"Playground","category":"Leisure","level":2,"cost":950,"floors":1,"style":"civic","color":Color(0.48,0.62,0.32),"capacity":0,"mountain":true},
	{"kind":"park_botanical","name":"Botanical garden","category":"Leisure","level":6,"cost":2800,"floors":1,"style":"civic","color":Color(0.28,0.54,0.36),"capacity":0,"mountain":true},
	{"kind":"park_fountain","name":"Fountain plaza","category":"Leisure","level":8,"cost":3200,"floors":1,"style":"civic","color":Color(0.38,0.60,0.68),"capacity":0},
	{"kind":"stadium","name":"Sports stadium","category":"Leisure","level":22,"cost":14500,"floors":3,"style":"civic","color":Color(0.30,0.48,0.34),"capacity":250},
	{"kind":"museum","name":"City museum","category":"Leisure","level":25,"cost":13800,"floors":4,"style":"civic","color":Color(0.66,0.59,0.48),"capacity":80},
	{"kind":"leisure_cinema","name":"Cinema complex","category":"Leisure","level":10,"cost":5200,"floors":4,"style":"shop","color":Color(0.40,0.35,0.50),"capacity":90},
	{"kind":"leisure_aquarium","name":"Aquarium","category":"Leisure","level":19,"cost":11600,"floors":3,"style":"civic","color":Color(0.12,0.43,0.62),"capacity":110},
	{"kind":"leisure_mountain_resort","name":"Mountain resort","category":"Leisure","level":14,"cost":8800,"floors":4,"style":"civic","color":Color(0.60,0.48,0.34),"capacity":95,"mountain":true},
	{"kind":"school","name":"Primary school","category":"Education","level":1,"cost":3400,"floors":2,"style":"civic","color":Color(0.72,0.60,0.40),"capacity":120},
	{"kind":"education_secondary","name":"Secondary school","category":"Education","level":5,"cost":5200,"floors":3,"style":"civic","color":Color(0.55,0.62,0.72),"capacity":220},
	{"kind":"education_college","name":"Technical college","category":"Education","level":9,"cost":7800,"floors":4,"style":"civic","color":Color(0.62,0.52,0.40),"capacity":260},
	{"kind":"university","name":"University campus","category":"Education","level":16,"cost":11200,"floors":5,"style":"civic","color":Color(0.72,0.62,0.42),"capacity":180},
	{"kind":"education_library","name":"Public library","category":"Education","level":7,"cost":4800,"floors":3,"style":"civic","color":Color(0.55,0.48,0.38),"capacity":80},
	{"kind":"education_research","name":"Research institute","category":"Education","level":24,"cost":15400,"floors":7,"style":"civic","color":Color(0.34,0.52,0.62),"capacity":190},
	{"kind":"station","name":"Passenger station","category":"Transport","level":4,"cost":4200,"floors":2,"style":"civic","color":Color(0.55,0.62,0.68)},
	{"kind":"transport_bus_depot","name":"Bus depot","category":"Transport","level":6,"cost":5100,"floors":2,"style":"civic","color":Color(0.38,0.52,0.60)},
	{"kind":"transport_metro","name":"Metro station","category":"Transport","level":12,"cost":8600,"floors":2,"style":"civic","color":Color(0.32,0.45,0.58)},
	{"kind":"transport_airport","name":"Regional airport","category":"Transport","level":30,"cost":22000,"floors":3,"style":"civic","color":Color(0.55,0.62,0.68)},
	{"kind":"airport","name":"International airport","category":"Transport","level":36,"cost":32000,"floors":4,"style":"civic","color":Color(0.48,0.58,0.68)},
	{"kind":"harbor","name":"Cargo harbor","category":"Transport","level":15,"cost":6500,"floors":1,"style":"civic","color":Color(0.40,0.50,0.58)},
	{"kind":"transport_tram_depot","name":"Tram depot","category":"Transport","level":17,"cost":9800,"floors":2,"style":"civic","color":Color(0.42,0.56,0.62)},
	{"kind":"transport_logistics","name":"Intermodal logistics hub","category":"Transport","level":22,"cost":14200,"floors":3,"style":"civic","color":Color(0.48,0.52,0.56)},
	{"kind":"hospital","name":"General hospital","category":"Public Services","level":10,"cost":6200,"floors":5,"style":"civic","color":Color(0.78,0.82,0.82)},
	{"kind":"clinic","name":"Community clinic","category":"Public Services","level":1,"cost":3800,"floors":2,"style":"civic","color":Color(0.76,0.78,0.72)},
	{"kind":"police","name":"Police station","category":"Public Services","level":5,"cost":3600,"floors":3,"style":"civic","color":Color(0.28,0.40,0.62)},
	{"kind":"fire_station","name":"Fire station","category":"Public Services","level":6,"cost":4800,"floors":2,"style":"civic","color":Color(0.72,0.24,0.16)},
	{"kind":"public_ambulance","name":"Ambulance centre","category":"Public Services","level":12,"cost":7200,"floors":2,"style":"civic","color":Color(0.78,0.78,0.72)},
	{"kind":"public_disaster","name":"Disaster response centre","category":"Public Services","level":18,"cost":10800,"floors":3,"style":"civic","color":Color(0.52,0.56,0.58)},
	{"kind":"public_courthouse","name":"Civic courthouse","category":"Public Services","level":20,"cost":12800,"floors":5,"style":"civic","color":Color(0.66,0.60,0.50)},
	{"kind":"public_cityhall","name":"City hall","category":"Public Services","level":8,"cost":6500,"floors":4,"style":"civic","color":Color(0.60,0.62,0.58)},
	{"kind":"power","name":"Power station","category":"Utilities","level":1,"cost":4200,"floors":2,"style":"civic","color":Color(0.52,0.56,0.58)},
	{"kind":"solar_plant","name":"Solar power plant","category":"Utilities","level":14,"cost":8200,"floors":1,"style":"civic","color":Color(0.26,0.39,0.48)},
	{"kind":"wind_turbine","name":"Wind farm","category":"Utilities","level":12,"cost":5200,"floors":1,"style":"civic","color":Color(0.72,0.76,0.78)},
	{"kind":"water","name":"Water pumping station","category":"Utilities","level":1,"cost":3200,"floors":2,"style":"civic","color":Color(0.20,0.48,0.68)},
	{"kind":"water_tower","name":"Water tower","category":"Utilities","level":5,"cost":3600,"floors":3,"style":"civic","color":Color(0.34,0.54,0.68)},
	{"kind":"sewage_plant","name":"Wastewater treatment plant","category":"Utilities","level":10,"cost":5600,"floors":2,"style":"civic","color":Color(0.44,0.50,0.46)},
	{"kind":"waste","name":"Waste collection depot","category":"Utilities","level":1,"cost":2800,"floors":2,"style":"civic","color":Color(0.48,0.56,0.42)},
	{"kind":"utilities_recycling","name":"Recycling centre","category":"Utilities","level":8,"cost":4600,"floors":2,"style":"civic","color":Color(0.30,0.56,0.40)},
	{"kind":"utilities_landfill","name":"Sanitary landfill","category":"Utilities","level":13,"cost":6800,"floors":1,"style":"civic","color":Color(0.46,0.43,0.34)},
	{"kind":"utilities_incinerator","name":"Waste-to-energy plant","category":"Utilities","level":21,"cost":13600,"floors":4,"style":"factory","color":Color(0.48,0.52,0.50)},
	{"kind":"port_container_terminal","name":"Container terminal","category":"Maritime","level":8,"cost":18000,"floors":2,"style":"civic","color":Color(0.38,0.48,0.54),"capacity":90},
	{"kind":"port_passenger_terminal","name":"Passenger ferry terminal","category":"Maritime","level":5,"cost":12500,"floors":2,"style":"civic","color":Color(0.48,0.62,0.68),"capacity":160},
	{"kind":"port_shipyard","name":"Shipyard and dry dock","category":"Maritime","level":18,"cost":28000,"floors":3,"style":"factory","color":Color(0.42,0.48,0.52),"capacity":120},
	{"kind":"port_customs","name":"Port customs house","category":"Maritime","level":10,"cost":9800,"floors":3,"style":"civic","color":Color(0.62,0.58,0.48),"capacity":70},
	{"kind":"port_lighthouse","name":"Coastal lighthouse","category":"Maritime","level":6,"cost":7200,"floors":5,"style":"civic","color":Color(0.82,0.82,0.72),"capacity":0},
	{"kind":"port_fish_market","name":"Fish market and cold store","category":"Maritime","level":4,"cost":8500,"floors":2,"style":"factory","color":Color(0.48,0.58,0.62),"capacity":55},
	{"kind":"port_coast_guard","name":"Coast guard station","category":"Maritime","level":12,"cost":14500,"floors":3,"style":"civic","color":Color(0.32,0.48,0.58),"capacity":45}
]

static func get_entry(kind: String) -> Dictionary:
	for entry in CATALOG:
		if str(entry.kind) == kind:
			return entry.duplicate(true)
	return {}

static func is_building(kind: String) -> bool:
	return not get_entry(kind).is_empty()

static func required_level(kind: String) -> int:
	var entry := get_entry(kind)
	return int(entry.get("level", 1))

static func profile(kind: String) -> Dictionary:
	return get_entry(kind)

static func entries_for_category(category: String) -> Array:
	var matches: Array = []
	for entry in CATALOG:
		if str(entry.get("category", "")) == category:
			matches.append(entry.duplicate(true))
	return matches

static func categories() -> Array[String]:
	var result: Array[String] = []
	for entry in CATALOG:
		var category := str(entry.get("category", ""))
		if not result.has(category):
			result.append(category)
	return result

static func is_mountain_building(kind: String) -> bool:
	return bool(get_entry(kind).get("mountain", false))
