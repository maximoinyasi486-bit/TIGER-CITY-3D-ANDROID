extends RefCounted
## Data-driven SimCity-style construction catalogue and level progression.
## Each entry is a buildable structure with category, unlock level, price and visual profile.

const CATALOG := [
	{"kind":"residential","name":"Starter homes","category":"Residential","level":1,"cost":1200,"floors":2,"style":"home","color":Color(0.77,0.67,0.48),"capacity":8},
	{"kind":"residential_midrise","name":"Apartment blocks","category":"Residential","level":5,"cost":2800,"floors":5,"style":"home","color":Color(0.72,0.62,0.49),"capacity":28},
	{"kind":"residential_highrise","name":"Residential towers","category":"Residential","level":12,"cost":7200,"floors":10,"style":"home","color":Color(0.52,0.65,0.72),"capacity":72},
	{"kind":"commercial","name":"Local shops","category":"Commercial","level":1,"cost":1800,"floors":2,"style":"shop","color":Color(0.36,0.61,0.76),"capacity":12},
	{"kind":"commercial_office","name":"Office buildings","category":"Commercial","level":7,"cost":5200,"floors":7,"style":"shop","color":Color(0.30,0.52,0.68),"capacity":65},
	{"kind":"mall","name":"Shopping mall","category":"Commercial","level":15,"cost":9800,"floors":4,"style":"shop","color":Color(0.54,0.63,0.68),"capacity":120},
	{"kind":"industrial","name":"Small factories","category":"Industrial","level":1,"cost":2200,"floors":2,"style":"factory","color":Color(0.59,0.61,0.62),"capacity":18},
	{"kind":"industrial_advanced","name":"Advanced industry","category":"Industrial","level":12,"cost":6800,"floors":4,"style":"factory","color":Color(0.48,0.56,0.59),"capacity":75},
	{"kind":"skyscraper","name":"Signature skyscraper","category":"Commercial","level":20,"cost":12000,"floors":18,"style":"tower","color":Color(0.24,0.38,0.52),"capacity":180},
	{"kind":"hotel","name":"City hotel","category":"Commercial","level":18,"cost":10500,"floors":12,"style":"tower","color":Color(0.57,0.42,0.34),"capacity":90},
	{"kind":"stadium","name":"Sports stadium","category":"Leisure","level":22,"cost":14500,"floors":3,"style":"civic","color":Color(0.30,0.48,0.34),"capacity":250},
	{"kind":"university","name":"University campus","category":"Education","level":16,"cost":11200,"floors":5,"style":"civic","color":Color(0.72,0.62,0.42),"capacity":180},
	{"kind":"museum","name":"City museum","category":"Leisure","level":25,"cost":13800,"floors":4,"style":"civic","color":Color(0.66,0.59,0.48),"capacity":80},
	{"kind":"airport","name":"Regional airport","category":"Transport","level":30,"cost":22000,"floors":3,"style":"civic","color":Color(0.55,0.62,0.68),"capacity":300},
	{"kind":"solar_plant","name":"Solar power plant","category":"Utilities","level":14,"cost":8200,"floors":1,"style":"civic","color":Color(0.26,0.39,0.48),"capacity":0}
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
	var entry := get_entry(kind)
	if entry.is_empty():
		return {}
	return entry
