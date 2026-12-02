# TIGER CITY 3D — Military System (PR #25)

## Scope boundary
This PR owns the land-based city military simulation and its cinematic GLB/PBR asset pipeline. It deliberately excludes ports, naval bases, ships, boats, docks, maritime logistics and coastal operations; those belong to the separate port PR.

## Gameplay systems
- Level-gated Military category in the city build catalog; locked items remain visible but disabled with their required city level.
- Command: Army Headquarters and Military Base.
- Personnel: Barracks and Military Training Academy; recruit/train personnel and assign staff.
- Logistics/support: Armory & Logistics Depot, Armoured Vehicle Motor Pool and Military Medical Centre.
- City security: Security Watchtowers, Military Checkpoints and Air Defence Station.
- Vehicles: Military Patrol Vehicle, Armoured Transport Truck, Armoured Personnel Carrier and Military Rescue Helicopter.
- Three upgrade levels for buildings; upgrades scale staff capacity, training and defence contribution.
- Monthly upkeep, budget deficit alerts, staff capacity, training, readiness and city defence coverage.
- Placement must use the game's shared placement/occupancy validation and road-access rules; this module must not bypass them.
- Ground vehicles must use the shared traffic and collision-avoidance systems. Aircraft must use the shared aircraft movement layer if present.

## Integration contract
MilitaryCatalog is the data source for catalog entries. MilitaryService exposes catalog, build, vehicle purchase, upgrade, personnel assignment, monthly simulation and state signals. The game integration layer must:
1. Register Military as a catalog category and display locked entries in a disabled/grey state with required city level.
2. Route building placement through the existing placement validator, save/load military state with the city, and restore it on load.
3. Debit the shared city treasury rather than maintaining a second independent wallet. The budget property here is a standalone adapter until connected to the game's economy API.
4. Tick simulate_month() from the existing city economy clock, not every frame.
5. Connect vehicle records to existing traffic/vehicle spawning and pathfinding.
6. Display readiness, defence coverage, trained/assigned personnel and monthly upkeep in the city management UI.

## Cinematic asset requirements
Use licensed GLB 2.0 assets only. Store models under res://assets/models/military/ using paths declared in military_catalog.gd. Each asset needs source URL, creator, license and attribution in assets/model_licenses/. Required PBR maps: albedo, normal, roughness, metallic and AO where appropriate. Supply .2k and .4k variants; Android AUTO selects 2K, desktop AUTO selects 4K. Do not substitute primitive placeholders or claim an asset is present until its GLB exists and passes import and visual review.

## Acceptance / verification
- GDScript parser and headless Godot import pass.
- Unit tests cover locked/unlocked catalog state, insufficient funds, valid/invalid placement, vehicle purchase, upgrade cap, training cap, monthly upkeep, deficit alert, save/load and defence coverage clamping.
- Integration tests prove shared treasury, placement validator, save/load and existing traffic system are used.
- In-game screenshot review shows military catalog, locked states, at least one placed base and land vehicle at cinematic quality.
- Android smoke test checks memory, frame time and 2K texture selection.
- Keep PR unmerged until checks and visual review pass.

## Asset status
Catalog model paths are target paths, not evidence that production GLB assets have been imported. Actual licensed models and PBR maps remain an explicit content-delivery requirement.
