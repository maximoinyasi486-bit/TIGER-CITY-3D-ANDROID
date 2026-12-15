# Catalogue Assignment Matrix

Generated from `scripts/asset_assignment_registry.gd` and checked against all `BuildingCatalog.CATALOG` kinds.

- Catalogue kinds: **76**
- Registry entries: **76/76**
- Semantic/runtime status: **NOT_VERIFIED for every entry**
- This matrix records active routing decisions, not approval of model identity or quality.
- `source_path` is the currently shared source for card preview, selected 3D preview and placement. Empty source paths indicate a procedural/legacy builder.
- Candidate paths are not loaded by the active assignment unless they also appear as the active source.

| # | Catalogue kind | Source type | Builder | Active source path | Candidate model path | Status | Assignment reason |
|---:|---|---|---|---|---|---|---|
| 1 | `residential` | `glb` | `glb` | `res://assets/models/real_city/houses/house_bungalow.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 2 | `residential_bungalow` | `glb` | `glb` | `res://assets/models/real_city/houses/house_modern.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 3 | `residential_cottage` | `glb` | `glb` | `res://assets/models/real_city/houses/house_cottage.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 4 | `residential_villa` | `glb` | `glb` | `res://assets/models/real_city/houses/house_hip_brick.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 5 | `residential_townhouse` | `glb` | `glb` | `res://assets/models/real_city/apartments/townhouse_row.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 6 | `residential_midrise` | `glb` | `glb` | `res://assets/models/real_city/apartments/modern_midrise.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 7 | `residential_walkup` | `glb` | `glb` | `res://assets/models/real_city/apartments/walkup_brick.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 8 | `residential_highrise` | `glb` | `glb` | `res://assets/models/real_city/towers/tower_slab.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 9 | `residential_luxury_tower` | `glb` | `glb` | `res://assets/models/real_city/towers/tower_glass_balcony.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 10 | `residential_sky_garden` | `glb` | `glb` | `res://assets/models/real_city/towers/tower_twin.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 11 | `commercial` | `glb` | `glb` | `res://assets/models/real_city/commercial/corner_store.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 12 | `commercial_market` | `glb` | `glb` | `res://assets/models/real_city/commercial/shop_row.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 13 | `commercial_retail` | `glb` | `glb` | `res://assets/models/real_city/commercial/mini_mart.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 14 | `commercial_office` | `glb` | `glb` | `res://assets/models/real_city/commercial/office_loft.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 15 | `mall` | `glb` | `glb` | `res://assets/models/real_city/commercial/office_ribbon.glb` | — | `NOT_VERIFIED` | Existing GLB has internal office_ribbon_body/foliage naming; not evidence of a mall-specific function. Retained provisionally pending visual/semantic replacement review. |
| 16 | `commercial_finance` | `glb` | `glb` | `res://assets/models/real_city/commercial/bank.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 17 | `hotel` | `glb` | `glb` | `res://assets/models/real_city/commercial/office_stone.glb` | — | `NOT_VERIFIED` | Existing GLB has internal office_stone_body/foliage naming; not evidence of a hotel-specific function. Retained provisionally pending visual/semantic replacement review. |
| 18 | `skyscraper` | `glb` | `glb` | `res://assets/models/real_city/skyscrapers/sky_deco.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 19 | `commercial_convention` | `glb` | `glb` | `res://assets/models/real_city/skyscrapers/sky_grid.glb` | — | `NOT_VERIFIED` | Existing GLB has internal sky_grid_body/foliage naming; skyscraper form does not establish a convention-centre function. Retained provisionally pending visual/semantic replacement review. |
| 20 | `commercial_tech` | `glb` | `glb` | `res://assets/models/real_city/skyscrapers/sky_octagon.glb` | — | `NOT_VERIFIED` | Existing GLB has internal sky_octagon_body/foliage naming; skyscraper form does not establish a technology-campus function. Retained provisionally pending visual/semantic replacement review. |
| 21 | `industrial` | `glb` | `glb` | `res://assets/models/real_city/industrial/factory_brick.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 22 | `industrial_warehouse` | `glb` | `glb` | `res://assets/models/real_city/industrial/warehouse_steel.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 23 | `industrial_food` | `glb` | `glb` | `res://assets/models/real_city/industrial/plant_food.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 24 | `industrial_textile` | `glb` | `glb` | `res://assets/models/real_city/industrial/workshop_sawtooth.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 25 | `industrial_advanced` | `glb` | `glb` | `res://assets/models/real_city/industrial/factory_modern.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 26 | `industrial_auto` | `glb` | `glb` | `res://assets/models/real_city/industrial/factory_steel.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 27 | `industrial_refinery` | `glb` | `glb` | `res://assets/models/real_city/industrial/depot_cladded.glb` | — | `NOT_VERIFIED` | Existing GLB has internal depot_cladded_body/foliage naming; depot/shed structure does not establish refinery process-plant function. Retained provisionally pending visual/semantic replacement review. |
| 28 | `industrial_research` | `glb` | `glb` | `res://assets/models/real_city/industrial/storage_yard.glb` | — | `NOT_VERIFIED` | Existing GLB has internal storage_yard_body naming and container-yard materials; this does not establish a research facility. Retained provisionally pending visual/semantic replacement review. |
| 29 | `park` | `procedural` | `park` | — | — | `NOT_VERIFIED` | Preserve existing park builder until an authored park asset is semantically verified. |
| 30 | `park_playground` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 31 | `park_botanical` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 32 | `park_fountain` | `scene` | `scene` | `res://assets/scenes/park_fountain.tscn` | — | `NOT_VERIFIED` | Existing placement scene wrapper; procedural geometry until semantic GLB assignment is verified. |
| 33 | `stadium` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 34 | `museum` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 35 | `leisure_cinema` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 36 | `leisure_aquarium` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 37 | `leisure_mountain_resort` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 38 | `school` | `scene` | `scene` | `res://assets/scenes/school.tscn` | `res://assets/models/real_city/civic/school.glb` | `NOT_VERIFIED` | Preserve the current placed scene visual until the candidate GLB is semantically inspected and approved. |
| 39 | `education_secondary` | `glb` | `glb` | `res://assets/models/real_city/civic/university.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 40 | `education_college` | `glb` | `glb` | `res://assets/models/real_city/civic/university.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 41 | `university` | `glb` | `glb` | `res://assets/models/real_city/civic/university.glb` | — | `NOT_VERIFIED` | Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation. |
| 42 | `education_library` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 43 | `education_research` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 44 | `station` | `procedural` | `station` | — | — | `NOT_VERIFIED` | Preserve existing station builder until an authored station asset is semantically verified. |
| 45 | `transport_bus_depot` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 46 | `transport_metro` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 47 | `transport_airport` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 48 | `airport` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 49 | `harbor` | `procedural` | `harbor` | — | — | `NOT_VERIFIED` | Preserve existing harbor builder until an authored harbor asset is semantically verified. |
| 50 | `transport_tram_depot` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 51 | `transport_logistics` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 52 | `hospital` | `scene` | `scene` | `res://assets/scenes/hospital.tscn` | `res://assets/models/real_city/civic/hospital.glb` | `NOT_VERIFIED` | Preserve the current placed scene visual until the candidate GLB is semantically inspected and approved. |
| 53 | `clinic` | `procedural` | `service` | — | `res://assets/models/real_city/civic/hospital.glb` | `NOT_VERIFIED` | Preserve existing service gameplay builder; candidate GLB is not yet approved for placement. |
| 54 | `police` | `scene` | `scene` | `res://assets/scenes/police.tscn` | `res://assets/models/real_city/civic/police_station.glb` | `NOT_VERIFIED` | Preserve the current placed scene visual until the candidate GLB is semantically inspected and approved. |
| 55 | `fire_station` | `scene` | `scene` | `res://assets/scenes/fire_station.tscn` | `res://assets/models/real_city/civic/fire_station.glb` | `NOT_VERIFIED` | Preserve the current placed scene visual until the candidate GLB is semantically inspected and approved. |
| 56 | `public_ambulance` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 57 | `public_disaster` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 58 | `public_courthouse` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 59 | `public_cityhall` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 60 | `power` | `procedural` | `service` | — | — | `NOT_VERIFIED` | Preserve existing service gameplay builder; candidate GLB is not yet approved for placement. |
| 61 | `solar_plant` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 62 | `wind_turbine` | `scene` | `scene` | `res://assets/scenes/wind_turbine.tscn` | — | `NOT_VERIFIED` | Existing placement scene wrapper; procedural geometry until semantic GLB assignment is verified. |
| 63 | `water` | `procedural` | `service` | — | `res://assets/models/real_city/civic/water_pump.glb` | `NOT_VERIFIED` | Preserve existing service gameplay builder; candidate GLB is not yet approved for placement. |
| 64 | `water_tower` | `scene` | `scene` | `res://assets/scenes/water_tower.tscn` | — | `NOT_VERIFIED` | Existing placement scene wrapper; procedural geometry until semantic GLB assignment is verified. |
| 65 | `sewage_plant` | `scene` | `scene` | `res://assets/scenes/sewage_plant.tscn` | `res://assets/models/real_city/civic/sewage_plant.glb` | `NOT_VERIFIED` | Preserve the current placed scene visual until the candidate GLB is semantically inspected and approved. |
| 66 | `waste` | `procedural` | `service` | — | — | `NOT_VERIFIED` | Preserve existing service gameplay builder; candidate GLB is not yet approved for placement. |
| 67 | `utilities_recycling` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 68 | `utilities_landfill` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 69 | `utilities_incinerator` | `legacy_builder` | `procedural_fallback` | — | — | `NOT_VERIFIED` | No approved source-model assignment yet; explicit procedural fallback retained to avoid guessing. |
| 70 | `port_container_terminal` | `procedural` | `maritime` | — | — | `NOT_VERIFIED` | Dedicated maritime builder; source model assignment remains unverified. |
| 71 | `port_passenger_terminal` | `procedural` | `maritime` | — | — | `NOT_VERIFIED` | Dedicated maritime builder; source model assignment remains unverified. |
| 72 | `port_shipyard` | `procedural` | `maritime` | — | — | `NOT_VERIFIED` | Dedicated maritime builder; source model assignment remains unverified. |
| 73 | `port_customs` | `procedural` | `maritime` | — | — | `NOT_VERIFIED` | Dedicated maritime builder; source model assignment remains unverified. |
| 74 | `port_lighthouse` | `procedural` | `maritime` | — | — | `NOT_VERIFIED` | Dedicated maritime builder; source model assignment remains unverified. |
| 75 | `port_fish_market` | `procedural` | `maritime` | — | — | `NOT_VERIFIED` | Dedicated maritime builder; source model assignment remains unverified. |
| 76 | `port_coast_guard` | `procedural` | `maritime` | — | — | `NOT_VERIFIED` | Dedicated maritime builder; source model assignment remains unverified. |

## Duplicate active GLB assignment

`assets/models/real_city/civic/university.glb` is shared by `education_secondary`, `education_college` and `university`. This is the only active GLB duplicate group currently permitted by the regression test; it remains semantically NOT_VERIFIED.
