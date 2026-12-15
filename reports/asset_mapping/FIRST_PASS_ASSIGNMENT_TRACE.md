# First-pass 3D Asset Assignment Trace

- PR branch head inspected: `9b2f45935d7b540996132e4c69b2e2534140a331`
- Baseline: `388cdb64fc8fb3e56b555531d07d27f2af9685d2` (152 tracked source model files).
- Catalogue entries in `scripts/building_catalog.gd`: **76**.
- Catalogue kinds with explicit GLB path in `_build_catalogue_building()`: **38/76**.
- Distinct GLB paths used by that mapping: **35** (three model paths are reused by multiple kinds).
- Model files with literal path matches in reviewed source files: **94/152**.
- Model files resolved through the catalogue's dynamic directory prefix + mapping dictionary: **35**.
- Source files without a literal or dynamic mapping in this first-pass scope: **49**.


## Repository-wide text-reference scan — CI evidence

The updated CI inventory job scanned all tracked text-source files supported by the audit script (82 files in this checkout) and emitted the full per-asset reference-candidate ledger in its artifact:

- [CI run 49518694312](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49518694312)
- Artifact: `repository-3d-asset-inventory` (artifact ID `16868331641`)
- 152/152 source models found; structural status remains 145 PASS / 7 NOT_VERIFIED.
- 118/152 model files had at least one literal full-path or basename text match; 34/152 had no such text match.
- Candidate reference sources were concentrated in `scripts/main.gd` (95 matches), `GO-WAY-MODEL-MANIFEST.json` (26), `coastal_asset_library.gd` (11), the coastal asset manifest (10), and `military_catalog.gd` (8), with smaller counts in other files.
- The 11 files under `assets/catalogue_verified/models/` are among the 34 with no literal path/basename text match in the full scan. They remain unassigned candidates pending explicit loader wiring and visual inspection.

The CI scan intentionally treats text matches as candidates only. It does not resolve every constructed path or prove a resource is loaded; in particular, the catalogue's `assets/models/real_city/` prefix + relative dictionary values need explicit resolver-aware tracing. It also does not inspect model geometry or execute Godot. Therefore, the 118 figure is not a count of correctly assigned assets.

## Later inventory scan — supersedes the first-pass reference totals

A later successful audit after adding the canonical 76-kind registry supersedes the initial 118/152 text-reference count above:

- Latest inspected inventory run: [49524262031](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49524262031), artifact ID `16870546514`.
- 152/152 tracked source models; zero missing and zero new.
- 127/152 have at least one literal path/basename reference candidate; 25/152 have no such match.
- 145 structural PASS; 7 format-specific NOT_VERIFIED.
- 7 duplicate SHA-256 groups.
- All 152 semantic identities and runtime manifestations remain NOT_VERIFIED.

The later scan still treats literal hits as candidates, not proof of resource loading or correct model identity. See `REGISTRY_IMPLEMENTATION.md` for the 76-kind registry and the 25 no-text-reference candidates.

## Critical catalogue finding

`_add_catalog_tool()` creates each catalogue card viewport and calls `_build_progression_building(preview_model, kind)`. Ordinary catalogue previews then use `_build_catalogue_building()`. Its model dictionary has only 38 entries for 76 catalogue kinds. For unmapped kinds, the code falls back to procedural geometry via `_build_building()` and `_add_catalogue_identity_geometry()`; it does not load a dedicated source GLB for that kind. The unique rooftop identity marker and extra geometry can make rendered thumbnails different without proving each item has its own authored 3D model.

### Catalogue kinds with no explicit source GLB mapping

- `park`
- `park_playground`
- `park_botanical`
- `park_fountain`
- `stadium`
- `museum`
- `leisure_cinema`
- `leisure_aquarium`
- `leisure_mountain_resort`
- `education_library`
- `education_research`
- `station`
- `transport_bus_depot`
- `transport_metro`
- `transport_airport`
- `airport`
- `harbor`
- `transport_tram_depot`
- `transport_logistics`
- `public_ambulance`
- `public_disaster`
- `public_courthouse`
- `public_cityhall`
- `power`
- `solar_plant`
- `wind_turbine`
- `water_tower`
- `waste`
- `utilities_recycling`
- `utilities_landfill`
- `utilities_incinerator`
- `port_container_terminal`
- `port_passenger_terminal`
- `port_shipyard`
- `port_customs`
- `port_lighthouse`
- `port_fish_market`
- `port_coast_guard`

### Reused source GLB mappings

- `education_college` -> `assets/models/real_city/civic/university.glb`
- `university` -> `assets/models/real_city/civic/university.glb`
- `clinic` -> `assets/models/real_city/civic/hospital.glb`

These are not automatically wrong, but require visual/semantic review and an explicit reuse decision; extra geometry or markers do not prove unique source models.

## Per-file trace ledger

| # | Source model | Format | Bytes | Trace state | Source references / catalogue kinds |
|---:|---|---:|---:|---|---|
| 1 | `assets/buildings/military_post/runtime/Military_Post.fbx` | fbx | 1873388 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 2 | `assets/buildings/military_post/runtime/Military_Post.glb` | glb | 5598120 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/military_catalog.gd` |
| 3 | `assets/catalogue_verified/models/commercial/glass-office-block-vinish.glb` | glb | 1709740 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 4 | `assets/catalogue_verified/models/industrial/factory-grab3d.glb` | glb | 4276080 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 5 | `assets/catalogue_verified/models/industrial/warehouse-grab3d.glb` | glb | 2765668 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 6 | `assets/catalogue_verified/models/services/fire-station-innerscene.glb` | glb | 23699260 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 7 | `assets/catalogue_verified/models/services/hospital-building-mint.glb` | glb | 2323812 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 8 | `assets/catalogue_verified/models/transport/city-bus-grab3d.glb` | glb | 1301920 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 9 | `assets/catalogue_verified/models/transport/diesel-locomotive-grab3d.glb` | glb | 2130196 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 10 | `assets/catalogue_verified/models/transport/semi-truck-grab3d.glb` | glb | 3171648 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 11 | `assets/catalogue_verified/models/utilities/pad-transformer-innerscene.glb` | glb | 5461412 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 12 | `assets/catalogue_verified/models/utilities/power-plant-innerscene.glb` | glb | 17691756 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 13 | `assets/catalogue_verified/models/utilities/water-tower-innerscene.glb` | glb | 3106984 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 14 | `assets/models/buildings_hd/stadium.glb` | glb | 935484 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 15 | `assets/models/buildings_hd/wind_farm.glb` | glb | 1001652 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 16 | `assets/models/buildings/commercial.glb` | glb | 11720 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 17 | `assets/models/buildings/factory.glb` | glb | 10644 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 18 | `assets/models/buildings/residential.glb` | glb | 31216 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 19 | `assets/models/buildings/skyscraper.glb` | glb | 76648 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 20 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Coastal_Area/Harbor/modular_wooden_pier/modular_wooden_pier_1k.gltf` | gltf | 21127 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 21 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Coastal_Area/Harbor/ocean_buoy/ocean_buoy_1k.gltf` | gltf | 3228 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 22 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Coastal_Area/Port/overhead_crane/overhead_crane_1k.gltf` | gltf | 9310 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 23 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Coastal_Area/Shoreline/sand_rocks_small_01/sand_rocks_small_01_1k.gltf` | gltf | 2887 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 24 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Canal_Bridge/canal bridge.blend` | blend | 2759520 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 25 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Canal_Bridge/canal bridge.fbx` | fbx | 125948 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 26 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Canal_Bridge/canal bridge.obj` | obj | 265956 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 27 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Canal/venice_canal_tile.glb` | glb | 470996 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 28 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Coast/beach-with-waves-strip.glb` | glb | 13100804 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 29 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Ocean/ocean-wave-tile.glb` | glb | 388404 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 30 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Port/container-gantry-crane.glb` | glb | 6777512 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 31 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Vegetation/Coconut_Palms/StrangeCoconutTreeCurved.fbx` | fbx | 87596 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 32 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Vegetation/Coconut_Palms/StrangeCoconutTreeDefalt.fbx` | fbx | 87484 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 33 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Vegetation/Coconut_Palms/StrangeCoconutTreeYoung.fbx` | fbx | 84652 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 34 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Waterfront/Lighthouse/lighthouse.glb` | glb | 8916820 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 35 | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Waterfront/Ships/cargo_ship.glb` | glb | 2417300 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/coastal_asset_library.gd` |
| 36 | `assets/models/maritime/cargo_ship.glb` | glb | 8536 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`scripts/ship_catalog.gd`<br>`assets/model_licenses/ASSET_PROVENANCE_MANIFEST.json` |
| 37 | `assets/models/maritime/dutch_ship_medium/dutch_ship_medium.gltf` | gltf | 7495 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`scripts/ship_catalog.gd` |
| 38 | `assets/models/maritime/vessel.cargo.glb` | glb | 23028 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 39 | `assets/models/maritime/vessel.fishing.glb` | glb | 10960 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 40 | `assets/models/maritime/vessel.liner.glb` | glb | 33372 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 41 | `assets/models/maritime/vessel.motorboat.glb` | glb | 9776 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 42 | `assets/models/maritime/vessel.sailboat.glb` | glb | 13188 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 43 | `assets/models/maritime/vessel.tallship.glb` | glb | 32368 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 44 | `assets/models/maritime/vessel.tug.glb` | glb | 14044 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 45 | `assets/models/military/vehicles/type_hq9.glb` | glb | 915060 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`scripts/military_catalog.gd` |
| 46 | `assets/models/military/vehicles/type_m109a6.glb` | glb | 708492 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`scripts/military_catalog.gd` |
| 47 | `assets/models/military/vehicles/type_m1a2.glb` | glb | 2155960 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`scripts/military_catalog.gd` |
| 48 | `assets/models/military/vehicles/type_m777.glb` | glb | 497800 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`scripts/military_catalog.gd` |
| 49 | `assets/models/military/vehicles/type_pac3.glb` | glb | 536768 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`scripts/military_catalog.gd` |
| 50 | `assets/models/military/vehicles/type_phl03.glb` | glb | 846964 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`scripts/military_catalog.gd` |
| 51 | `assets/models/military/vehicles/type_plz05.glb` | glb | 1767644 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`scripts/military_catalog.gd` |
| 52 | `assets/models/real_city/apartments/euro_apartment.glb` | glb | 1935884 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 53 | `assets/models/real_city/apartments/modern_midrise.glb` | glb | 1962512 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential_midrise` |
| 54 | `assets/models/real_city/apartments/townhouse_row.glb` | glb | 2885948 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential_townhouse` |
| 55 | `assets/models/real_city/apartments/walkup_brick.glb` | glb | 2216208 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential_walkup` |
| 56 | `assets/models/real_city/apartments/walkup_yellow.glb` | glb | 2303152 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 57 | `assets/models/real_city/civic/fire_station.glb` | glb | 1417988 | DYNAMIC_CATALOGUE_PATH_MAPPING | `catalogue:fire_station` |
| 58 | `assets/models/real_city/civic/hospital.glb` | glb | 2139904 | DYNAMIC_CATALOGUE_PATH_MAPPING | `catalogue:hospital`<br>`catalogue:clinic` |
| 59 | `assets/models/real_city/civic/police_station.glb` | glb | 1842292 | DYNAMIC_CATALOGUE_PATH_MAPPING | `catalogue:police` |
| 60 | `assets/models/real_city/civic/school.glb` | glb | 2135224 | DYNAMIC_CATALOGUE_PATH_MAPPING | `catalogue:school` |
| 61 | `assets/models/real_city/civic/sewage_plant.glb` | glb | 1368452 | DYNAMIC_CATALOGUE_PATH_MAPPING | `catalogue:sewage_plant` |
| 62 | `assets/models/real_city/civic/university.glb` | glb | 2263068 | DYNAMIC_CATALOGUE_PATH_MAPPING | `catalogue:education_secondary`<br>`catalogue:education_college`<br>`catalogue:university` |
| 63 | `assets/models/real_city/civic/water_pump.glb` | glb | 1766892 | DYNAMIC_CATALOGUE_PATH_MAPPING | `catalogue:water` |
| 64 | `assets/models/real_city/commercial/bank.glb` | glb | 1173912 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:commercial_finance` |
| 65 | `assets/models/real_city/commercial/cafe.glb` | glb | 1154636 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 66 | `assets/models/real_city/commercial/corner_store.glb` | glb | 1487412 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:commercial` |
| 67 | `assets/models/real_city/commercial/mini_mart.glb` | glb | 1192708 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:commercial_retail` |
| 68 | `assets/models/real_city/commercial/office_glass.glb` | glb | 1658820 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 69 | `assets/models/real_city/commercial/office_loft.glb` | glb | 2080360 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:commercial_office` |
| 70 | `assets/models/real_city/commercial/office_ribbon.glb` | glb | 1573720 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:mall` |
| 71 | `assets/models/real_city/commercial/office_stone.glb` | glb | 1589360 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:hotel` |
| 72 | `assets/models/real_city/commercial/shop_row.glb` | glb | 1778524 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:commercial_market` |
| 73 | `assets/models/real_city/houses/house_bungalow.glb` | glb | 2165536 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential` |
| 74 | `assets/models/real_city/houses/house_cottage.glb` | glb | 2539868 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential_cottage` |
| 75 | `assets/models/real_city/houses/house_gable_white.glb` | glb | 2346000 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 76 | `assets/models/real_city/houses/house_gable_yellow.glb` | glb | 2349572 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 77 | `assets/models/real_city/houses/house_hip_brick.glb` | glb | 2040920 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential_villa` |
| 78 | `assets/models/real_city/houses/house_modern.glb` | glb | 2045352 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential_bungalow` |
| 79 | `assets/models/real_city/industrial/depot_cladded.glb` | glb | 1274660 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:industrial_refinery` |
| 80 | `assets/models/real_city/industrial/factory_brick.glb` | glb | 2432104 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:industrial` |
| 81 | `assets/models/real_city/industrial/factory_modern.glb` | glb | 1674692 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:industrial_advanced` |
| 82 | `assets/models/real_city/industrial/factory_steel.glb` | glb | 1410956 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:industrial_auto` |
| 83 | `assets/models/real_city/industrial/plant_food.glb` | glb | 1299424 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:industrial_food` |
| 84 | `assets/models/real_city/industrial/storage_yard.glb` | glb | 889096 | DYNAMIC_CATALOGUE_PATH_MAPPING | `catalogue:industrial_research` |
| 85 | `assets/models/real_city/industrial/warehouse_steel.glb` | glb | 1954528 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:industrial_warehouse` |
| 86 | `assets/models/real_city/industrial/workshop_sawtooth.glb` | glb | 1752952 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:industrial_textile` |
| 87 | `assets/models/real_city/skyscrapers/sky_deco.glb` | glb | 2216728 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:skyscraper` |
| 88 | `assets/models/real_city/skyscrapers/sky_glass.glb` | glb | 1544612 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 89 | `assets/models/real_city/skyscrapers/sky_grid.glb` | glb | 1282340 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:commercial_convention` |
| 90 | `assets/models/real_city/skyscrapers/sky_octagon.glb` | glb | 1738096 | DYNAMIC_CATALOGUE_PATH_MAPPING | `catalogue:commercial_tech` |
| 91 | `assets/models/real_city/towers/tower_brick_point.glb` | glb | 3324196 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 92 | `assets/models/real_city/towers/tower_glass_balcony.glb` | glb | 2365736 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential_luxury_tower` |
| 93 | `assets/models/real_city/towers/tower_slab.glb` | glb | 1965264 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential_highrise` |
| 94 | `assets/models/real_city/towers/tower_twin.glb` | glb | 2679804 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`catalogue:residential_sky_garden` |
| 95 | `assets/models/real_city/vehicles/ambulance.glb` | glb | 250040 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 96 | `assets/models/real_city/vehicles/backhoe_yellow.glb` | glb | 192808 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 97 | `assets/models/real_city/vehicles/bicycle.glb` | glb | 100264 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 98 | `assets/models/real_city/vehicles/bus.glb` | glb | 329760 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 99 | `assets/models/real_city/vehicles/coupe_navy.glb` | glb | 333576 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 100 | `assets/models/real_city/vehicles/coupe_yellow.glb` | glb | 333560 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 101 | `assets/models/real_city/vehicles/firetruck.glb` | glb | 337280 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 102 | `assets/models/real_city/vehicles/garbage_truck.glb` | glb | 249796 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 103 | `assets/models/real_city/vehicles/hatchback_green.glb` | glb | 330472 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 104 | `assets/models/real_city/vehicles/hatchback_red.glb` | glb | 336932 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 105 | `assets/models/real_city/vehicles/hatchback_white.glb` | glb | 333120 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 106 | `assets/models/real_city/vehicles/pickup_grey.glb` | glb | 301880 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 107 | `assets/models/real_city/vehicles/pickup_red.glb` | glb | 292716 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 108 | `assets/models/real_city/vehicles/police.glb` | glb | 334704 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 109 | `assets/models/real_city/vehicles/scooter.glb` | glb | 65588 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 110 | `assets/models/real_city/vehicles/sedan_blue.glb` | glb | 343304 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 111 | `assets/models/real_city/vehicles/sedan_red.glb` | glb | 343320 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 112 | `assets/models/real_city/vehicles/sedan_silver.glb` | glb | 343324 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 113 | `assets/models/real_city/vehicles/sedan_white.glb` | glb | 345980 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 114 | `assets/models/real_city/vehicles/suv_beige.glb` | glb | 341228 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 115 | `assets/models/real_city/vehicles/suv_black.glb` | glb | 341236 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 116 | `assets/models/real_city/vehicles/suv_grey.glb` | glb | 343928 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 117 | `assets/models/real_city/vehicles/taxi.glb` | glb | 343264 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 118 | `assets/models/real_city/vehicles/truck.glb` | glb | 258284 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 119 | `assets/models/real_city/vehicles/van_minibus.glb` | glb | 319712 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 120 | `assets/models/real_city/vehicles/van_white.glb` | glb | 288884 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 121 | `assets/models/roads/dirt/dirt-road.glb` | glb | 2331096 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 122 | `assets/models/roads/four_lane/beam-highway-bridge.glb` | glb | 13905076 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 123 | `assets/models/roads/four_lane/cast-iron-street-lamp.glb` | glb | 6900232 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 124 | `assets/models/roads/four_lane/four-lane-divided-road.glb` | glb | 5435028 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 125 | `assets/models/roads/four_lane/four-way-road-intersection.glb` | glb | 7233768 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 126 | `assets/models/roads/four_lane/horizontal-traffic-light.glb` | glb | 3127984 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 127 | `assets/models/transit_real/metro.car.glb` | glb | 20288 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 128 | `assets/models/transit_real/subway_train.glb` | glb | 1893404 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 129 | `assets/models/transit_real/train_coach.glb` | glb | 1618764 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 130 | `assets/models/transit_real/train_locomotive_hd.glb` | glb | 972864 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 131 | `assets/models/transit_real/train_locomotive.glb` | glb | 972864 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 132 | `assets/models/transit_real/train.commuter.glb` | glb | 14452 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 133 | `assets/models/transit_real/train.double.glb` | glb | 20384 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 134 | `assets/models/transit_real/tram.glb` | glb | 1614300 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 135 | `assets/models/transit/station.glb` | glb | 10068 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 136 | `assets/models/transit/train.glb` | glb | 31328 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 137 | `assets/models/vehicles_hd/vehicle.bus.glb` | glb | 329760 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 138 | `assets/models/vehicles_hd/vehicle.pickup.glb` | glb | 292716 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 139 | `assets/models/vehicles_hd/vehicle.sedan.glb` | glb | 343320 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 140 | `assets/models/vehicles_hd/vehicle.suv.glb` | glb | 343928 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 141 | `assets/models/vehicles_hd/vehicle.taxi.glb` | glb | 343264 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd` |
| 142 | `assets/models/vehicles_hd/vehicle.truck.glb` | glb | 258284 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 143 | `assets/models/vehicles_hd/vehicle.truck.high_detail.glb` | glb | 331708 | SOURCE_PATH_LITERAL_CANDIDATE | `scripts/main.gd`<br>`assets/model_licenses/ASSET_PROVENANCE_MANIFEST.json` |
| 144 | `assets/models/vehicles_real/vehicle.bus.glb` | glb | 12140 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 145 | `assets/models/vehicles_real/vehicle.pickup.glb` | glb | 292716 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 146 | `assets/models/vehicles_real/vehicle.sedan.glb` | glb | 17832 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 147 | `assets/models/vehicles_real/vehicle.suv.glb` | glb | 19388 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 148 | `assets/models/vehicles_real/vehicle.taxi.glb` | glb | 18404 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 149 | `assets/models/vehicles_real/vehicle.truck.glb` | glb | 18720 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 150 | `assets/models/vehicles/bus.glb` | glb | 30700 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 151 | `assets/models/vehicles/car.glb` | glb | 26104 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |
| 152 | `assets/models/vehicles/truck.glb` | glb | 22876 | NO_REFERENCE_FOUND_IN_REVIEWED_SOURCES | — |

## Trace method and limits

The literal-reference pass checked: `scripts/main.gd`, `scripts/building_catalog.gd`, `scripts/military_catalog.gd`, `scripts/ship_catalog.gd`, `assets/scripts/city_asset.gd`, `scripts/coastal_asset_factory.gd`, `scripts/coastal_asset_library.gd`, `assets/model_licenses/ASSET_PROVENANCE_MANIFEST.json`, `assets/model_licenses/GO-WAY-MODEL-MANIFEST.json`, `assets/models/coastal_assets/TIGER_CITY_3D_Assets/ASSET_MANIFEST.json`, `assets/scenes/container_crane.tscn`, `assets/scenes/excavator.tscn`, `assets/scenes/bus_stop.tscn`, `assets/scenes/power_transformer.tscn`. It also resolved the explicit model dictionary in `scripts/main.gd` that constructs paths using a shared directory prefix. This is a first-pass source trace, not a repository-wide semantic proof.

- A source path match is only a candidate reference. It does not prove the code path executes, the resource imports, or the intended model appears in the running game.
- A path assembled from a prefix and dictionary value is recorded separately as a dynamic mapping.
- A missing match in this reviewed subset is NOT_VERIFIED, not proof that an asset is unused; remaining scripts, scenes, manifests, import metadata, and runtime paths must be searched.
- No row is marked semantic PASS from filename, path, hash, catalogue label, or static string match alone.
- Catalogue thumbnail, preview, scene runtime, and gameplay manifestation remain NOT_VERIFIED until Godot 4.4.1 evidence is captured.
- Seven SHA-256 duplicate groups remain pending semantic comparison; identical bytes at different paths do not establish correct assignment.

## Next required verification

1. Expand source scanning to all tracked scripts, scenes, resources, manifests, and dynamic path constructors.
2. Resolve every catalogue kind to a dedicated model or document a justified non-model exception with runtime evidence.
3. Inspect each model's actual geometry, materials, dimensions, orientation, and semantic identity.
4. Run Godot 4.4.1 import and automated scene/preview tests; capture per-model screenshots and runtime logs.
5. Verify placement/gameplay manifestation and regressions before changing any status from NOT_VERIFIED.


## Superseded by canonical registry

This first-pass ledger records the code mapping before the shared registry was implemented. Its 38-entry explicit GLB dictionary is a historical source-trace snapshot, not the current active assignment count. The canonical registry now contains 76/76 kinds with 31 GLB, 8 scene, 14 procedural, and 23 legacy-builder assignments. Five civic GLBs remain candidate paths while the existing scene wrappers are retained to protect placed footprints and visuals. See [REGISTRY_IMPLEMENTATION.md](REGISTRY_IMPLEMENTATION.md). All registry statuses remain NOT_VERIFIED pending Godot runtime and semantic evidence.
