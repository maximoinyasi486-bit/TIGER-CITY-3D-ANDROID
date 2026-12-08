extends RefCounted
## Imported military vehicle assets. Paths are intentionally explicit and verified against the repository tree.
const ENTRIES := [
	{"kind":"military_post","name":"Military Post Base","role":"Military base • gate, perimeter, towers and internal yard","model":"assets/buildings/military_post/runtime/Military_Post.glb","level":8,"cost":85000},
	{"kind":"military_m1a2","name":"M1A2 Abrams","role":"Main battle tank","model":"assets/models/military/vehicles/type_m1a2.glb","level":5,"cost":18000},
	{"kind":"military_m109a6","name":"M109A6 Paladin","role":"Self-propelled artillery","model":"assets/models/military/vehicles/type_m109a6.glb","level":7,"cost":14500},
	{"kind":"military_m777","name":"M777","role":"Towed howitzer","model":"assets/models/military/vehicles/type_m777.glb","level":6,"cost":9500},
	{"kind":"military_pac3","name":"Patriot PAC-3","role":"Air-defence launcher","model":"assets/models/military/vehicles/type_pac3.glb","level":12,"cost":22000},
	{"kind":"military_hq9","name":"HQ-9","role":"Long-range air-defence system","model":"assets/models/military/vehicles/type_hq9.glb","level":14,"cost":24000},
	{"kind":"military_phl03","name":"PHL-03","role":"Multiple-launch rocket system","model":"assets/models/military/vehicles/type_phl03.glb","level":10,"cost":19000},
	{"kind":"military_plz05","name":"PLZ-05","role":"Tracked self-propelled howitzer","model":"assets/models/military/vehicles/type_plz05.glb","level":9,"cost":17500}
]

static func entries() -> Array:
	return ENTRIES.duplicate(true)

static func get_entry(kind: String) -> Dictionary:
	for entry in ENTRIES:
		if str(entry.kind) == kind:
			return entry.duplicate(true)
	return {}
