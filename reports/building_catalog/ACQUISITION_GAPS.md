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

## Acquisition rules

1. One catalogue kind must resolve to one distinct GLB file path. No shared GLB paths across kinds.
2. A model must represent the actual catalogue role. A crane is not a whole container terminal; a transformer is not a solar plant; an office tower is not a hotel or mall.
3. Record official source page, direct download URL, explicit redistribution/commercial license, attribution text where required, file size and SHA-256.
4. Never accept a model based on its filename alone. Inspect geometry, dimensions, mesh count, materials, textures and rendered preview.
5. Run Godot 4.4.1 headless import and a preview scene for each candidate. Save evidence screenshots and import logs.
6. Keep unresolved kinds marked `MISSING_UNIQUE_MODEL`; do not hide gaps with procedural boxes, color changes, rooftop markers, or shared fallback models.
7. Do not merge into `main` until the complete catalogue audit and visual/import tests pass.

## Current decision

No source code mappings are changed by this audit. The five candidates above are queued for provenance and visual validation. The 35 missing entries remain unresolved until qualifying, distinct models are acquired and verified.
