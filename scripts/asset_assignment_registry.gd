extends RefCounted
## Single source of truth for catalogue preview and placed-building visual assignment.
## Every assignment remains NOT_VERIFIED until semantic/runtime evidence is recorded.
const ASSIGNMENTS := {
  "residential": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/houses/house_bungalow.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_bungalow": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/houses/house_modern.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_cottage": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/houses/house_cottage.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_villa": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/houses/house_hip_brick.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_townhouse": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/apartments/townhouse_row.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_midrise": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/apartments/modern_midrise.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_walkup": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/apartments/walkup_brick.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_highrise": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/towers/tower_slab.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_luxury_tower": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/towers/tower_glass_balcony.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_sky_garden": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/towers/tower_twin.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/corner_store.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial_market": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/shop_row.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial_retail": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/mini_mart.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial_office": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/office_loft.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "mall": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/office_ribbon.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing GLB has internal office_ribbon_body/foliage naming; not evidence of a mall-specific function. Retained provisionally pending visual/semantic replacement review."
  },
  "commercial_finance": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/bank.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "hotel": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/office_stone.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing GLB has internal office_stone_body/foliage naming; not evidence of a hotel-specific function. Retained provisionally pending visual/semantic replacement review."
  },
  "skyscraper": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/skyscrapers/sky_deco.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial_convention": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/skyscrapers/sky_grid.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing GLB has internal sky_grid_body/foliage naming; skyscraper form does not establish a convention-centre function. Retained provisionally pending visual/semantic replacement review."
  },
  "commercial_tech": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/skyscrapers/sky_octagon.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing GLB has internal sky_octagon_body/foliage naming; skyscraper form does not establish a technology-campus function. Retained provisionally pending visual/semantic replacement review."
  },
  "industrial": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/factory_brick.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_warehouse": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/warehouse_steel.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_food": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/plant_food.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_textile": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/workshop_sawtooth.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_advanced": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/factory_modern.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_auto": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/factory_steel.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_refinery": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/depot_cladded.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing GLB has internal depot_cladded_body/foliage naming; depot/shed structure does not establish refinery process-plant function. Retained provisionally pending visual/semantic replacement review."
  },
  "industrial_research": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/storage_yard.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing GLB has internal storage_yard_body naming and container-yard materials; this does not establish a research facility. Retained provisionally pending visual/semantic replacement review."
  },
  "park": {
    "source_type": "procedural",
    "builder": "park",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve existing park builder until an authored park asset is semantically verified."
  },
  "park_playground": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "park_botanical": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "park_fountain": {
    "source_type": "scene",
    "builder": "scene",
    "source_path": "res://assets/scenes/park_fountain.tscn",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing placement scene wrapper; procedural geometry until semantic GLB assignment is verified."
  },
  "stadium": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "museum": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "leisure_cinema": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "leisure_aquarium": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "leisure_mountain_resort": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "school": {
    "source_type": "scene",
    "builder": "scene",
    "source_path": "res://assets/scenes/school.tscn",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve the current placed scene visual until the candidate GLB is semantically inspected and approved.",
    "candidate_model_path": "res://assets/models/real_city/civic/school.glb"
  },
  "education_secondary": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/civic/university.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "education_college": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/civic/university.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "university": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/civic/university.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "education_library": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "education_research": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "station": {
    "source_type": "procedural",
    "builder": "station",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve existing station builder until an authored station asset is semantically verified."
  },
  "transport_bus_depot": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "transport_metro": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "transport_airport": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "airport": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "harbor": {
    "source_type": "procedural",
    "builder": "harbor",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve existing harbor builder until an authored harbor asset is semantically verified."
  },
  "transport_tram_depot": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "transport_logistics": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "hospital": {
    "source_type": "scene",
    "builder": "scene",
    "source_path": "res://assets/scenes/hospital.tscn",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve the current placed scene visual until the candidate GLB is semantically inspected and approved.",
    "candidate_model_path": "res://assets/models/real_city/civic/hospital.glb"
  },
  "clinic": {
    "source_type": "procedural",
    "builder": "service",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve existing service gameplay builder; candidate GLB is not yet approved for placement.",
    "candidate_model_path": "res://assets/models/real_city/civic/hospital.glb"
  },
  "police": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/civic/police_station.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Connected as the canonical police-station model: upstream civic source and MIT provenance are documented in assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md. Runtime catalogue/placement appearance remains pending visual verification."
  },
  "fire_station": {
    "source_type": "scene",
    "builder": "scene",
    "source_path": "res://assets/scenes/fire_station.tscn",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve the current placed scene visual until the candidate GLB is semantically inspected and approved.",
    "candidate_model_path": "res://assets/models/real_city/civic/fire_station.glb"
  },
  "public_ambulance": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "public_disaster": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "public_courthouse": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "public_cityhall": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "power": {
    "source_type": "procedural",
    "builder": "service",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve existing service gameplay builder; candidate GLB is not yet approved for placement."
  },
  "solar_plant": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "wind_turbine": {
    "source_type": "scene",
    "builder": "scene",
    "source_path": "res://assets/scenes/wind_turbine.tscn",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing placement scene wrapper; procedural geometry until semantic GLB assignment is verified."
  },
  "water": {
    "source_type": "procedural",
    "builder": "service",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve existing service gameplay builder; candidate GLB is not yet approved for placement.",
    "candidate_model_path": "res://assets/models/real_city/civic/water_pump.glb"
  },
  "water_tower": {
    "source_type": "scene",
    "builder": "scene",
    "source_path": "res://assets/scenes/water_tower.tscn",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing placement scene wrapper; procedural geometry until semantic GLB assignment is verified."
  },
  "sewage_plant": {
    "source_type": "scene",
    "builder": "scene",
    "source_path": "res://assets/scenes/sewage_plant.tscn",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve the current placed scene visual until the candidate GLB is semantically inspected and approved.",
    "candidate_model_path": "res://assets/models/real_city/civic/sewage_plant.glb"
  },
  "waste": {
    "source_type": "procedural",
    "builder": "service",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Preserve existing service gameplay builder; candidate GLB is not yet approved for placement."
  },
  "utilities_recycling": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "utilities_landfill": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "utilities_incinerator": {
    "source_type": "legacy_builder",
    "builder": "procedural_fallback",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing."
  },
  "port_container_terminal": {
    "source_type": "procedural",
    "builder": "maritime",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated maritime builder; source model assignment remains unverified."
  },
  "port_passenger_terminal": {
    "source_type": "procedural",
    "builder": "maritime",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated maritime builder; source model assignment remains unverified."
  },
  "port_shipyard": {
    "source_type": "procedural",
    "builder": "maritime",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated maritime builder; source model assignment remains unverified."
  },
  "port_customs": {
    "source_type": "procedural",
    "builder": "maritime",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated maritime builder; source model assignment remains unverified."
  },
  "port_lighthouse": {
    "source_type": "procedural",
    "builder": "maritime",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated maritime builder; source model assignment remains unverified."
  },
  "port_fish_market": {
    "source_type": "procedural",
    "builder": "maritime",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated maritime builder; source model assignment remains unverified."
  },
  "port_coast_guard": {
    "source_type": "procedural",
    "builder": "maritime",
    "source_path": "",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated maritime builder; source model assignment remains unverified."
  }
}

static func get_assignment(kind: String) -> Dictionary:
	if not ASSIGNMENTS.has(kind):
		return {}
	return ASSIGNMENTS[kind].duplicate(true)

static func has_assignment(kind: String) -> bool:
	return ASSIGNMENTS.has(kind)

static func catalogue_kinds() -> Array:
	return ASSIGNMENTS.keys()
