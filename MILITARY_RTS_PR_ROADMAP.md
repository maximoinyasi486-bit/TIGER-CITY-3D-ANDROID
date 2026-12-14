# Military RTS Asset & Integration Roadmap

**PR:** #68 — Military asset gap audit and manifest  
**Working branch:** `feature/military-asset-gap-audit`  
**Target:** Godot 4.4.1, Android landscape  
**Policy:** keep `main` protected; do not merge this PR or any implementation PR until its stated acceptance evidence exists.

This roadmap turns the audit into a staged delivery plan. It distinguishes an inventory/mapping deliverable from actual asset acquisition, engine import, visual quality, gameplay integration and Android readiness.

## Product outcome

Deliver a complete military RTS content pipeline inside TIGER CITY 3D: distinct ground, air, naval, infantry, support and production-building models; each model has documented rights, one canonical asset identity/path, a Godot PackedScene, a unique catalogue thumbnail and 3D preview, a gameplay definition, and tested runtime behavior. Do not use unrelated models as visual stand-ins.

## Current baseline (do not overstate)

- 8 baseline military GLBs are preserved (1 Military Post + 7 vehicle/weapon assets).
- 1 additional infantry GLB (BAMEN FREE [Military Soldier] RIGGED) has now been copied into the feature branch with an asset-specific CC BY 4.0 provenance/attribution record; Godot import, rig/animation, visual review and gameplay integration remain pending.
- 34 upstream candidate names have been inventoried and mapped; their binaries are not approved for copying.
- 0/34 candidates are independently license-cleared at the last audit.
- Eight scene wrappers have been written against the existing GLBs; they are not yet proven to load in Godot 4.4.1.
- The live fal free-use check returned `status=unavailable`, `free_use=limited`, `free_models=[]`; no free generation was confirmed. No generation job was submitted and no credits were spent.
- One new infantry GLB is present on the feature branch; no unique rendered thumbnail or turntable preview has yet been generated. Godot 4.4.1 validation has been triggered for the branch but has not yet produced a pass result. No Android test is claimed.

## Delivery phases and exit gates

### P0 — PR audit and repository safety
- [x] Keep work on `feature/military-asset-gap-audit`; do not modify `main`.
- [x] Inventory the existing eight military assets and record their canonical paths.
- [x] Inventory 34 upstream candidate names and document provenance risks.
- [x] Create model-to-gameplay mapping, acquisition ledger and machine-readable registry.
- [x] Create eight scene wrappers for the existing models.
- [ ] Reconcile PR diff against the current `main` baseline and ensure no unrelated files or protected assets are changed.
- [ ] Validate JSON syntax and all registry model/scene paths with automated checks.

**Exit:** reviewable audit, accurate registry, clean scoped diff, no unsupported licensing claims. This phase alone does not establish production-ready military assets.

### P1 — Rights verification and acquisition
For each candidate independently:
1. Locate the original creator/rights-holder page and exact asset identity.
2. Verify the exact license and version, including commercial use, modification, redistribution inside a packaged/downloadable game, and attribution obligations.
3. Reject upstream-game extracts, unclear ownership, incompatible redistribution terms and unauthorized derivatives.
4. Save a provenance record with source URL, creator, license, attribution text, restrictions, retrieval date, file SHA-256 and byte size.
5. Acquire only assets that pass all checks. Prefer CC0 or CC BY 4.0 with clear source evidence, or independently authored assets.

- [x] Acquire one infantry base model from BAMEN's Sketchfab asset under CC BY 4.0; preserve the creator attribution and pinned source revision in `assets/models/military/infantry/BAMEN_LICENSE.md`.
- [ ] Complete independent source-page review and hash/metadata inspection for the BAMEN GLB.
- [ ] Review the first source-located queue: `type_055`, `type_ah64e`, `type_j20`, `type_m60a3`.
- [ ] Correct identity mismatches (the Apache credit identifies AH-64D, not AH-64E) before acceptance.
- [ ] Find legal replacements for excluded/blocked candidates; do not copy their binaries.
- [ ] Add an explicit provenance JSON record for every accepted asset.

**Exit:** each accepted binary has complete evidence and hash; blocked assets have a documented lawful replacement plan. No model enters the game merely because its filename appears in an upstream repository. The BAMEN source is acquired with its CC BY 4.0 record; its engine/visual gates are still open.

### P2 — Complete missing-model coverage
Acquire/create unique models for the gaps in the mapping:
- Ground: infantry roles (rifle, anti-tank, recon/sniper, engineer, medic), scout vehicle, IFV, APC, fuel, repair/recovery and mobile command vehicles.
- Air: fighter, transport helicopter, reconnaissance UAV/drone and AWACS.
- Naval: patrol boat, submarine and landing craft.
- Defence/support: radar vehicle/station, defensive turret and coastal launcher.
- Production buildings: headquarters, barracks, vehicle factory, artillery workshop, airfield/hangar, shipyard/dock, radar station, air-defence site, logistics depot and training facility.

Keep every model distinct. Use original authored assets or license-cleared models. Generator usage is permitted only after an explicit spending budget is approved and the live price is checked; a routing recommendation is not authorization to spend.

**Exit:** every required gameplay role has a unique accepted 3D source model or is explicitly deferred with a reason. No placeholder reuse.

### P3 — Model preparation and scene packaging
For each accepted model:
- Verify GLB container, buffers, texture dependencies and file integrity.
- Inspect mesh count, geometry, normals, materials, texture quality and visible identity.
- Normalize units, forward axis, pivot and bounds without changing proportions.
- Create a stable `PackedScene` with visual root, gameplay collision, selection bounds and LOD policy where needed.
- Render a unique thumbnail and turntable preview from that actual model.
- Register canonical model/scene/thumbnail/preview paths and provenance in the registry.
- Keep original source binaries immutable; use deterministic derived outputs.

**Exit:** every registry entry points to existing files; every scene loads; every thumbnail/preview corresponds to the correct model; no missing texture or dependency.

### P4 — Godot 4.4.1 import and visual validation
- [ ] Run headless import with the pinned Godot 4.4.1 version.
- [ ] Load every military PackedScene and fail on parse/import/resource errors.
- [ ] Run geometry checks for non-empty meshes, finite transforms, sensible bounds, normals and material/texture references.
- [ ] Capture evidence screenshots for each asset class and catalogue preview.
- [ ] Inspect scale, orientation, pivot, clipping, collision and visual fidelity.
- [ ] Resume only failed import batches after recording exact failures; do not re-import successful batches unnecessarily.

**Exit:** clean logs, machine-readable validation report, screenshots, and no unresolved scene/resource errors. A successful static path scan is not a substitute for engine import.

### P5 — RTS gameplay integration
- [ ] Bind each visual scene to its correct gameplay unit/building definition.
- [ ] Implement production queues, resource costs, prerequisites, ownership and team/faction rules.
- [ ] Implement unit selection, movement/pathfinding, combat, health, targeting, attack range, cooldown and destruction.
- [ ] Implement unit-specific behaviors: artillery deployment/range, air defence targeting, naval movement, aircraft movement, infantry navigation and transport capacity.
- [ ] Implement building placement, footprint, construction, production and operational radius.
- [ ] Add save/load compatibility and deterministic simulation tests.
- [ ] Add catalogue thumbnails and 3D previews with correct locked/unlocked states.

**Exit:** tests prove every listed unit/building can be created, selected and used according to its role; no generic fallback silently masks missing content.

### P6 — Android performance and release gate
- [ ] Run Android export workflow for the landscape target.
- [ ] Verify model materials, texture compression, mesh/LOD budgets and memory usage on mobile.
- [ ] Test startup, catalogue browsing, large unit counts, combat scenes, save/load and long-session stability.
- [ ] Capture device/build logs, screenshots and APK artifact metadata.
- [ ] Record physical-device testing separately from emulator/CI results.

**Exit:** reproducible successful APK export, no critical runtime errors, acceptable measured frame-time/memory on target devices, and evidence attached to the implementation PR.

## Required CI jobs

1. Registry JSON/schema validation.
2. Registry path existence and unique `asset_id` checks.
3. Provenance gate: block asset import if license status is not approved.
4. GLB integrity/dependency validation.
5. Godot 4.4.1 import and PackedScene load.
6. Geometry/material/bounds report.
7. Thumbnail/preview existence and uniqueness checks.
8. Gameplay smoke/regression tests.
9. Android export and artifact upload.

Each job must publish logs and machine-readable reports. A skipped, cancelled or pending job is not a pass.

## PR sequencing and merge policy

- **PR #68 (this PR):** audit, mapping, acquisition ledger, registry and roadmap. Keep as draft until its scoped checks and review are complete. It does not deliver the full military RTS.
- **Asset acquisition PR(s):** provenance records and approved binary assets, grouped by domain; never bundle unclear-license assets.
- **Scene/preview PR(s):** PackedScenes, unique previews, registry updates and Godot import evidence.
- **Gameplay PR(s):** unit/building definitions, RTS systems and regression tests.
- **Android readiness PR:** export/performance/device evidence.

Do not merge a downstream PR while its predecessor's acceptance gate is unresolved. Do not merge to `main` merely because a PR is mergeable or a workflow was triggered.

## Status reporting template

For each asset, report separate states:
`inventoried` → `license_cleared` → `acquired` → `integrity_checked` → `godot_imported` → `visually_reviewed` → `scene_ready` → `gameplay_integrated` → `android_verified`.

Use evidence links/logs for every completed state. Never infer a later state from an earlier one.


## 7. Art of War 3 capability-benchmark model gap plan

**Interpretation:** use *Art of War 3* as a gameplay breadth/reference benchmark, not as a request to copy its proprietary meshes, textures, names, UI, faction branding or extracted game files. This repository does not currently contain a verified, authoritative complete AoW3 unit roster/source catalogue. Therefore the names below are TIGER CITY's original generic model deliverables mapped to comparable RTS roles, not a claim that each is an exact official AoW3 unit name. Status update: 1 of the 41 mapped deliverables (Rifle Infantry base visual) is now acquired; 40 still need distinct model assets. Acquisition does not mean engine or gameplay validation.

### 7.1 Existing roles already represented (do not create duplicates)

| TIGER CITY model | Covered role | State |
|---|---|---|
| M1A2 Abrams | Main battle tank | Existing GLB; import/visual/gameplay checks pending |
| M109A6 Paladin, PLZ05 | Self-propelled artillery | Existing GLBs; separate identities retained |
| M777 | Towed artillery | Existing GLB; towing/deployment behavior pending |
| PHL03 | Rocket artillery | Existing GLB; area-fire behavior pending |
| Patriot PAC-3, HQ-9 | Ground-based air defence | Existing GLBs; separate model identities retained |
| Military Post | City military outpost visual | Existing building; does not replace the RTS HQ |

### 7.2 Missing unit models — implementation queue

All entries below are **missing unique model deliverables** in the current registry baseline, not models already acquired. Every row requires its own GLB, PackedScene, thumbnail, turntable, provenance and gameplay binding.

| Priority | New model name / asset_id | Domain | Gameplay role and required visible identity | Production / spawn |
|---|---|---|---|---|
| P1 | Rifle Infantry / `rts_rifle_infantry` | Infantry | BAMEN base GLB acquired; rig/animation inspection, Godot import and gameplay binding pending | Barracks |
| P1 | Anti-Tank Infantry / `rts_anti_tank_infantry` | Infantry | Distinct soldier carrying shoulder-fired anti-armour weapon | Barracks |
| P1 | Recon Sniper / `rts_recon_sniper` | Infantry | Distinct long-range scout/sniper silhouette and optics | Barracks |
| P1 | Combat Engineer / `rts_combat_engineer` | Infantry | Engineer with tool/repair kit; repair and build animations | Barracks |
| P1 | Field Medic / `rts_field_medic` | Infantry | Medic with medical pack; healing support identity | Barracks |
| P1 | Scout Buggy / `rts_scout_buggy` | Ground | Light fast reconnaissance vehicle | Vehicle factory |
| P1 | Infantry Fighting Vehicle / `rts_ifv` | Ground | Tracked IFV with troop compartment and turret | Vehicle factory |
| P1 | Armoured Personnel Carrier / `rts_apc` | Ground | APC transport silhouette, capacity for infantry | Vehicle factory |
| P1 | Light Tank / `rts_light_tank` | Ground | Separate fast/light tank; not a reskin of M1A2 | Vehicle factory |
| P1 | Mobile Rocket Artillery / `rts_mobile_rocket_artillery` | Ground | Distinct rocket-launcher carrier; do not reuse PHL03 mesh | Artillery workshop |
| P2 | Main Battle Tank Variant / `rts_mbt_variant` | Ground | Second original MBT silhouette for opposing faction/team | Vehicle factory |
| P2 | Armoured Fuel Carrier / `rts_fuel_truck` | Logistics | Fuel tanker truck with visible tank body | Logistics depot |
| P2 | Armoured Repair & Recovery Vehicle / `rts_recovery_vehicle` | Logistics | Recovery crane/winch vehicle; repair support | Logistics depot |
| P2 | Mobile Command Vehicle / `rts_mobile_command` | Support | Command van/truck with antenna/radar equipment | Logistics depot |
| P2 | Tactical Radar Vehicle / `rts_radar_vehicle` | Support | Vehicle-mounted rotating radar | Radar station |
| P2 | Self-Propelled Anti-Air Vehicle / `rts_spaa` | Defence | Mobile gun/missile anti-air platform; visually distinct from PAC-3/HQ-9 | Air-defence site |
| P2 | Attack Helicopter / `rts_attack_helicopter` | Air | Armed helicopter with rotor/tail geometry and flight rig | Airfield |
| P2 | Transport Helicopter / `rts_transport_helicopter` | Air | Troop transport helicopter with cargo capacity | Airfield |
| P2 | Multirole Fighter / `rts_multirole_fighter` | Air | Fighter aircraft with landing gear and flight animation | Airfield |
| P2 | Ground-Attack Aircraft / `rts_ground_attack_aircraft` | Air | Dedicated close-air-support aircraft | Airfield |
| P2 | Reconnaissance UAV / `rts_recon_uav` | Air | Uncrewed surveillance aircraft/drone | UAV control station |
| P2 | Bomber / `rts_bomber` | Air | Larger strike aircraft with bomb-bay/ordnance silhouette | Airfield |
| P3 | Coastal Patrol Craft / `rts_patrol_boat` | Naval | Small armed patrol vessel | Shipyard |
| P3 | Missile Corvette / `rts_missile_corvette` | Naval | Fast missile combat ship | Shipyard |
| P3 | Frigate / `rts_frigate` | Naval | Multi-role escort ship | Shipyard |
| P3 | Destroyer / `rts_destroyer` | Naval | Larger fleet combatant | Shipyard |
| P3 | Submarine / `rts_submarine` | Naval | Submerged-capable hull; underwater movement state | Shipyard |
| P3 | Landing Craft / `rts_landing_craft` | Naval | Beach-landing troop/vehicle transport | Shipyard |
| P3 | Fleet Supply Ship / `rts_supply_ship` | Naval | Replenishment vessel with cargo deck | Shipyard |

### 7.3 Missing RTS buildings and static defence models

| Priority | New model / asset_id | Purpose | Required visual components |
|---|---|---|---|
| P1 | RTS Headquarters / `rts_headquarters` | Team command, tech unlocks and defeat condition | Unique command building, antenna/command centre |
| P1 | Barracks / `rts_barracks` | Infantry production | Building, entry/exit, training-yard props |
| P1 | Vehicle Factory / `rts_vehicle_factory` | Ground vehicle production | Large doors, assembly bay, vehicle exit |
| P1 | Artillery Workshop / `rts_artillery_workshop` | Artillery production | Workshop, storage and loading area |
| P2 | Airfield & Hangar / `rts_airfield_hangar` | Aircraft production/rearm | Runway, hangar, taxi apron |
| P2 | Shipyard & Dry Dock / `rts_shipyard` | Naval production | Dry dock directly connected to navigable water |
| P2 | Radar Station / `rts_radar_station` | Detection and fog-of-war | Radar mast/dish and control building |
| P2 | Air-Defence Battery / `rts_air_defence_site` | Static air defence | Separate launcher pads, radar and command unit |
| P2 | Logistics Depot / `rts_logistics_depot` | Fuel, repair and supply | Warehouse, loading bay, storage props |
| P2 | Training Facility / `rts_training_facility` | Infantry upgrades/advanced training | Training building and drill yard |
| P3 | Coastal Defence Battery / `rts_coastal_defence` | Shoreline defence | Launcher emplacement and control/radar shelter |
| P3 | Defensive Turret / `rts_defence_turret` | Local perimeter defence | Rotating turret, base and firing arc |

### 7.4 Execution order: mapping → lawful acquisition/creation → manifestation → integration

1. **Roster freeze and gap mapping:** assign each row a permanent `asset_id`, faction/team variant, dimensions, gameplay stats contract, producer building, animation needs and canonical GLB/scene/preview paths. Mark existing roles as covered; no duplicate tank/artillery/SAM acquisitions.
2. **Source and rights gate:** find the original creator page and exact license; permit commercial use, modification and redistribution in the packaged game. Prefer CC0/CC BY 4.0 with complete attribution or independently authored assets. Reject game extracts and unclear derivatives.
3. **Manifestation / model production:** acquire the approved source or create an original model. Produce each infantry role separately with a rig/animation set; each vehicle/ship/aircraft/building gets its own distinct geometry, materials and silhouette. Do not create fake coverage by renaming one GLB or using a box placeholder. Paid generation remains blocked until the user explicitly approves a budget.
4. **Asset preparation:** validate GLB buffers/textures, hash source, inspect mesh topology/normals/materials, normalize scale/pivot/forward axis, create LOD/collision/selection bounds, and store provenance.
5. **Godot scene mapping:** create one PackedScene per `asset_id`; bind to the matching unit/building definition and producer; add faction/team visual variants only when they are genuinely distinct assets. Render a unique thumbnail and turntable from the actual scene.
6. **Godot 4.4.1 validation:** batch import, load all PackedScenes, run geometry/material/bounds checks and capture screenshots. Resume only failed batches; report exact errors.
7. **Gameplay integration:** implement production prerequisites/queues, selection, movement, pathfinding, combat, health, targeting, cooldowns, transport capacity, aircraft/naval movement, repairs, resupply, building placement and save/load tests.
8. **Android integration:** optimize texture/mesh/LOD budgets, test large battles, export landscape APK and attach logs/screenshots/device performance evidence.

**Completion rule:** a model is not "manifested" because its name exists in a roadmap. Track each asset through `mapped → rights_cleared → acquired_or_created → integrity_checked → scene_created → Godot_imported → visually_verified → gameplay_integrated → Android_verified`. Godot validation begins only after the selected asset batch has actual binaries, scenes and previews ready.



## 8. Live acquisition status report

The detailed dated status matrix is maintained in [`MILITARY_ASSET_ACQUISITION_STATUS_2026-12-15.md`](MILITARY_ASSET_ACQUISITION_STATUS_2026-12-15.md). It separates the eight repository-present GLBs from 34 external unapproved candidates, records one newly located BAMEN CC BY 4.0 infantry source lead (not yet independently cleared or acquired), and enumerates 41 distinct generic RTS model/building deliverables still missing. Do not count a source lead as an acquired model. Current accepted new candidate binaries remain 0; no paid generation has been authorized.


## 9. First concrete acquisition delivered

- Added `assets/models/military/infantry/bamen_military_soldier.glb` (797,616 bytes) from the pinned upstream revision recorded in `assets/models/military/infantry/BAMEN_LICENSE.md`.
- Added the attribution/license record and a dedicated PackedScene wrapper at `scenes/military/infantry/bamen_military_soldier.tscn`.
- Added registry entry `bamen_rifle_infantry` with `license_status=cc_by_4_0_attribution_required`; import and visual review remain pending.
- The copied binary's Git blob SHA-1 matches the pinned source blob SHA-1 (`da4e28cb97b77abaa3a683bd7224106c634ae0b9`), and GitHub read-back confirms the GLB magic bytes (`glTF`).
- This is one base infantry visual, not five unique infantry roles. No thumbnail or gameplay behavior is claimed.


Current gap count after first acquisition: **40 missing unique models/buildings**. The BAMEN Rifle Infantry GLB is present with a CC BY 4.0 attribution record; import, animation, preview, visual review and RTS integration remain open gates.
