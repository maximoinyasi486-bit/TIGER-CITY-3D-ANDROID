# Building Model Acquisition Audit

Date: 2026-12-14
Base: `main` at `388cdb64fc8fb3e56b555531d07d27f2af9685d2`

## Verified inventory baseline

The Termux audit on `audit/building-unique-3d-catalog` reported 76 catalogue kinds, 41 assigned unique GLB paths, 35 missing assignments, and zero repeated paths among those assignments.

Important limitation: zero repeated paths does not establish semantic suitability, visual quality, license compliance, or successful Godot import. Several assignments are only approximate and must not be treated as production-approved:
- `mall` -> office ribbon
- `hotel` -> office stone
- `commercial_convention` -> skyscraper grid
- `industrial_research` -> storage yard
- `solar_plant` -> pad transformer
- `public_disaster` -> fire station
- `education_secondary` -> university
- `transport_logistics` -> warehouse (a possible fit, but not yet visually approved)

## Existing candidate files found in the repository

These are candidates, not approved assignments. Their source/license provenance must be added to `ASSET_CREDITS.md` before redistribution, and Godot 4.4.1 import + visual evidence is required.

| Catalogue need | Candidate already in repository | Assessment |
|---|---|---|
| Sports stadium | `assets/models/buildings_hd/stadium.glb` | Strong semantic match; verify license, import and scale |
| Wind farm | `assets/models/buildings_hd/wind_farm.glb` | Strong semantic match; verify license, import and scale |
| Passenger station | `assets/models/transit/station.glb` | Candidate station model; verify whether it is a complete building and license |
| Container terminal | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Port/container-gantry-crane.glb` | Crane asset only; not a complete terminal. Use only as a terminal component after its provenance is verified |
| Coastal lighthouse | `assets/models/coastal_assets/TIGER_CITY_3D_Assets/Waterfront/Lighthouse/lighthouse.glb` | Strong semantic match; verify license and import |

Other unused `real_city` building models found by the inventory scan:
- `apartments/euro_apartment.glb`
- `apartments/walkup_yellow.glb`
- `commercial/cafe.glb`
- `commercial/office_glass.glb`
- `houses/house_gable_white.glb`
- `houses/house_gable_yellow.glb`
- `skyscrapers/sky_glass.glb`
- `towers/tower_brick_point.glb`

These are genuine additional architecture variants, but they do not directly solve the outstanding park, education, civic, utility, leisure, airport, or port-facility gaps. Do not force them into unrelated catalogue roles.

## External acquisition leads found during source research

These links are research leads only. The repository evidence confirms the cited source/license claims as reported by the cataloguing repositories; it does not prove that each original download is still available, that every file is included in a free tier, or that the model meets TIGER CITY's visual target. Download and inspect the exact source archive and license before use.

| Catalogue need | Source lead | Reported license / format | Fit and decision |
|---|---|---|---|
| Airport facilities | [Poly Pizza airport model collection](https://poly.pizza/) with per-model sources listed in [an example inventory](https://github.com/samuelkristen40-star/open-claw/blob/466f888f2c238d45197e4ca7b47137a7f1f06e08/models/airport/CREDITS.md) | Mixed CC0 1.0 and CC-BY 3.0; GLB | Includes cargo depots, hangar, radio tower and a shipping-port model. Individual credits are mandatory for CC-BY files. The collection is not a complete airport terminal; verify the individual Poly Pizza page/license and visual style. |
| Port cargo buildings | [Poly Pizza cargo depot / shipping port leads](https://github.com/samuelkristen40-star/open-claw/blob/466f888f2c238d45197e4ca7b47137a7f1f06e08/models/airport/CREDITS.md) | Listed as CC0 1.0; GLB | Possible cargo-depot and port-facility candidates; not proof of a complete container terminal, passenger terminal, shipyard, customs or coast-guard complex. |
| School and campus street | [3DAssets.dev Japanese School and City Street](https://3dassets.dev/packs/japanese-school-and-city-street) | A third-party catalog reports 46 GLB and CC0 | Promising school/campus source lead, but the same catalog reports AI-assisted geometry and missing colliders/navmesh. Verify the official page, exact license, files and quality; no assignment approved. |
| Apartment facade modules | [Poly Haven Modular Urban Apartments Facade](https://polyhaven.com/a/modular_urban_apartments_facade) | CC0 per Poly Haven; glTF among listed formats | Realistic facade components, not a complete standalone apartment building. Useful only if a proper assembled building scene can be made and validated. |
| Houses and shops | [Kenney City Kit Suburban](https://kenney.nl/assets/city-kit-suburban) and [Kenney City Kit Commercial](https://kenney.nl/assets/city-kit-commercial) | CC0 1.0; a third-party inventory lists 8 house GLBs and 6 shop GLBs | Clear license lead, but stylized/low-poly visual language is not approved for TIGER CITY's realistic SimCity target. Do not use merely to inflate the count. |
| General buildings | [Quaternius Simple Buildings](https://quaternius.com/packs/simplebuildings.html), [Buildings Pack](https://quaternius.com/packs/buildings.html), [Ultimate Buildings Pack](https://quaternius.com/packs/ultimatetexturedbuildings.html) | Catalogued as free CC0; FBX/OBJ/Blend, conversion to GLB needed | Possible silhouette coverage, but visual style may not meet the realistic target. Confirm the official pack's current terms and inspect each model; no assignment approved. |

A source index that records the leads above is [the third-party building asset catalog](https://github.com/longurara/Gun_game/blob/667359e942fde3019bdfc0d42fa97462cba1ff6c/docs/BUILDING_ASSET_CATALOG.md). It was written for another game, so its asset recommendations and license statements are not a substitute for checking the original publisher's page and downloaded license file.

## Missing catalogue kinds from the reported audit

```text
park
park_playground
park_botanical
park_fountain
stadium
museum
leisure_cinema
leisure_aquarium
leisure_mountain_resort
education_college
university
education_library
education_research
station
transport_bus_depot
transport_metro
transport_airport
airport
harbor
transport_tram_depot
public_ambulance
public_courthouse
public_cityhall
wind_turbine
waste
utilities_recycling
utilities_landfill
utilities_incinerator
port_container_terminal
port_passenger_terminal
port_shipyard
port_customs
port_lighthouse
port_fish_market
port_coast_guard
```


## Follow-up: 16-model acquisition and first catalogue integration

The acquisition workflow completed successfully on 2026-12-14 (Godot 4.4.1):
- All 16 pinned GLB downloads passed the upstream Git blob SHA and byte-size checks.
- The focused Godot test loaded and instantiated all 16 scenes and found renderable mesh surfaces and materials in every model.
- The workflow committed the GLBs, their imported sidecars, referenced texture files, source/license notices and SHA-256 manifest to `assets/models/buildings_hd/gridfall/`.
- Focused validation reported `ACQUIRED_BUILDING_MODELS_VALIDATED=16`. Per-model mesh/surface/material counts are preserved in the Actions log.

Nine previously missing catalogue kinds now have one-to-one acquired GLB assignments in `scripts/main.gd`:
| Catalogue kind | Acquired model |
|---|---|
| `park` | `park.glb` |
| `stadium` | `stadium.glb` |
| `university` | `university.glb` |
| `station` | `train_station.glb` |
| `airport` | `airport.glb` |
| `public_cityhall` | `city_hall.glb` |
| `utilities_landfill` | `landfill.glb` |
| `solar_plant` | `solar_farm.glb` |
| `wind_turbine` | `wind_farm.glb` |

These nine assigned kinds now instantiate the acquired GLB directly for placed buildings and catalogue previews. The synthetic catalogue identity marker and the old procedural identity geometry are bypassed for these nine models. The other seven acquired GLBs remain in the repository but are not forced into unrelated catalogue roles.

Important scope note: the acquisition workflow's full-project import log also contains errors for pre-existing compressed transit, vehicle and vessel GLBs requiring `EXT_meshopt_compression` and `KHR_mesh_quantization`. Those unrelated files did not prevent the focused 16-model validation from passing. They remain a separate import-compatibility issue; do not interpret the acquisition job's success as proof that every pre-existing project asset imports cleanly.

The original baseline was 41 unique assigned GLB paths and 35 missing kinds. If the nine new assignments pass the complete catalogue uniqueness audit, the expected inventory becomes 50 assigned unique paths and 26 unresolved kinds. This is a calculated expectation, not yet a new full-audit result. The complete Godot catalogue tests, 76-thumbnail render audit, visual inspection, scale/footprint review and Android build are still required before calling this integration production-ready.

## Acquisition rules

1. One catalogue kind must resolve to one distinct GLB file path. No shared GLB paths across kinds.
2. A model must represent the actual catalogue role. A crane is not a whole container terminal; a transformer is not a solar plant; an office tower is not a hotel or mall.
3. Record official source page, direct download URL, explicit redistribution/commercial license, attribution text where required, file size and SHA-256.
4. Never accept a model based on its filename alone. Inspect geometry, dimensions, mesh count, materials, textures and rendered preview.
5. Run Godot 4.4.1 headless import and a preview scene for each candidate. Save evidence screenshots and import logs.
6. Keep unresolved kinds marked `MISSING_UNIQUE_MODEL`; do not hide gaps with procedural boxes, color changes, rooftop markers, or shared fallback models.
7. Do not merge into `main` until the complete catalogue audit and visual/import tests pass.

## Current decision

The first acquisition and focused Godot import gate passed for all 16 models. Nine missing catalogue kinds now use distinct acquired GLBs on the feature branch. The remaining seven acquired files are intentionally unassigned until a semantically correct catalogue need is identified. The complete 76-entry uniqueness and rendered-thumbnail audits, visual review, full-project import compatibility and Android build remain pending. Do not merge into `main` until all required gates pass.
