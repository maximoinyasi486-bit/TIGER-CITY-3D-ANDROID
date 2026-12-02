# TIGER CITY 3D — DEVELOPMENT PROGRESS

Last updated: 2026-11-29  
Active branch: `autonomous/production-roadmap`

## Current verified baseline
- Godot version: 4.4.1.
- Project configuration: Godot config v5; main scene `res://scenes/main.tscn`; Compatibility renderer; landscape Android preset.
- Asset inventory: 150 tracked files, 102 GLB models, 13 scenes, 4 GDScript files.
- Static resource scan of the audited main script found 71 distinct resource paths and no missing path.
- Main gameplay domains already present: construction/zoning, terrain, roads/rail, vehicles, buses, trains, ships, services, utilities, economy, population growth, missions, day/night, autosave, save/load and mobile controls.

## Completed in this execution

### 2026-11-29 — Audit and branch setup
- Created `autonomous/production-roadmap` from audited baseline `146fcd61787163aa96cd38197a9edca2bd2daf10`.
- Added `AUTONOMOUS_DEVELOPMENT.md` with repository audit, risk assessment and production roadmap.
- Added `scripts/validate_resource_paths.py`.
- Updated `.github/workflows/game-validation.yml` to run resource validation and include autonomous branches.
- Validation run [46231198237](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46231198237) completed **success**. Godot import, asset validation, gameplay smoke test, screenshot capture and artifact upload all passed.

### 2026-11-29 — Save integrity improvement
- Found a critical save replacement risk: previous implementation deleted the existing save after a rename failure, before proving the new temporary file could be finalized.
- Updated `_save_city()` to preserve the old save as `tiger_city_save.bak`, install the new temporary save, restore the old save if finalization fails, and retain the backup if restoration itself fails.
- Updated `_load_city()` to recover from the backup if the primary save is missing or invalid.
- Commits:
  - `03f98a1` — audit and initial roadmap.
  - `b514273` — resource-path validator.
  - `34f2c76` — CI integration; validation passed.
  - `6311499` — safer save replacement.
  - `2b68cb7` — save recovery fallback.
- **Pending verification:** Godot parser/import/smoke test for commits `6311499` and `2b68cb7`.

## Current work state
| Area | Status | Evidence / next action |
|---|---|---|
| Static repository audit | Complete | `AUTONOMOUS_DEVELOPMENT.md` |
| Dedicated branch | Complete | `autonomous/production-roadmap` |
| Resource-path CI check | Passed | Run 46231198237 |
| Godot import + gameplay smoke test | Passed on commit 34f2c76 | Re-run after save changes |
| Save replacement protection | Implemented, awaiting CI | Validate error paths and parser |
| Backup recovery | Implemented, awaiting CI | Add automated corruption/recovery test |
| Traffic route planning | Not started | Inspect graph and implement/test path selection |
| Bus passenger/route simulation | Not started | Design route data model compatible with saves |
| Rail signaling/station operation | Not started | Implement block occupancy and stopping |
| Android APK export | Not verified | Dispatch Android workflow and inspect artifact |
| Physical Android testing | Blocked pending device | Requires real device access |
| Release signing/AAB | Not started | Requires protected signing credentials |

## Known limitations and blockers
- No physical Android device is connected to this workflow.
- Android build workflow is manual; current evidence does not establish a verified APK.
- Release signing credentials are not available in repository automation.
- Existing gameplay smoke test is short and does not yet exercise save corruption/recovery or all construction/transport edge cases.
- Traffic currently follows deterministic road-neighbor selection, not destination-based pathfinding. Bus service is one bus with dwell behavior, not a passenger transit network. Rail has three moving consists but no signal/block/switch simulation.

## Next independent tasks
1. Verify save changes with Godot CI and fix any parser/runtime errors.
2. Add save serialization/recovery regression coverage.
3. Improve deterministic road routing and dead-end recovery, then add graph-focused validation.
4. Expand bus route and passenger simulation.
5. Keep roadmap/progress updated with each verified commit.


## 2026-11-29 — Save integrity regression implementation (verification pending)
- Added `scripts/city_save_store.gd`, a reusable storage module that validates temporary JSON before rotating the existing save, retains a one-generation known-good backup, and preserves a valid backup when the primary is corrupt.
- Replaced the inline save/load file operations in `scripts/main.gd` with calls to `CitySaveStore.write_atomic()` and `CitySaveStore.read_best()`.
- Added headless regression tests in `scripts/tests/test_city_save_store.gd` for first save, replacement/backup rotation, corrupt-primary recovery, overwrite of a corrupt primary without losing the good backup, missing-primary recovery and rejection of invalid primary/backup files.
- Added the Godot regression test command to `.github/workflows/game-validation.yml`.
- Added permanent development instructions in `AGENTS.md`.
- Implementation commits: `e3261c8e447b7c47670ec1aece77c2e5b52da479`, `8ffaf36f59f22d68b98849bab42403fff07cbcdc`, `1ddf9309df309005cd8ec274feb7926defa3c610`, `b88d9ef90d62af31adab4fb93733aea34815441c`, `72c406b9a63fd62497ebe21602b9bf32eac9c78c`, `bc2e817ec19c1d8cae49265533a537e97674d311`, `59aeb3132350bccb2326dd7b8e3d503269d2079e`.
- Validation run [46233932576](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46233932576) is currently in progress on code SHA `59aeb3132350bccb2326dd7b8e3d503269d2079e`. The Python checkpoint tests and the new Godot city-save regression test step have both completed successfully. Godot editor import, gameplay smoke test, visual screenshot and artifact upload are still pending. Earlier runs for intermediate commits were cancelled by subsequent pushes, not passed or failed.
- The Python checkpoint-state unit tests passed in an earlier CI run, but this does not verify the new GDScript save module.

## Next task checkpoint
1. Inspect run `46233932576` and wait for its terminal result. If it fails, inspect job logs, correct the GDScript parse/runtime/test failure and push a fix.
2. Once save regression tests and the full Godot validation workflow pass, mark M0 save regression coverage complete and record the run ID.
3. Next gameplay milestone: M2 destination-aware road routing. Inspect `_choose_next_road_key()`, `_update_traffic()`, road-network rebuild/update code and vehicle metadata. Implement a deterministic shortest-path planner over connected road cells with stable tie-breaking, no immediate U-turn unless a dead end, and route invalidation when roads are removed. Add headless graph tests for a straight segment, T-junction, four-way junction, loop and disconnected destination before integrating traffic.
4. Keep bus passenger/route simulation, rail blocks/signals, deeper citizen/economy/service simulation, visual fixes and Android QA as later unfinished milestones.


## 2026-11-29 — Deterministic road routing (implementation committed; full verification pending)
- Replaced neighbor wandering with destination-aware shortest-path routing in `scripts/main.gd`, using the extracted `scripts/road_router.gd` graph planner.
- Vehicles now choose deterministic reachable destinations, follow shortest paths, and select a new destination on arrival. Neighbor order is sorted to make equal-length route selection repeatable.
- Route selection avoids the previous road where an alternate path exists; it permits a reverse step only when no route exists without that edge (dead end/topology change).
- Added road-network revision tracking. Road additions/rebuilds invalidate route metadata; invalid current nodes are reanchored to the nearest surviving road, while stale destinations and next nodes are recalculated.
- Added headless tests for straight, T, four-way, loop, disconnected destination, road removal, deterministic tie-breaking and dead-end fallback.
- Commits: `13cf12bdfb98cb0a7c254a9214901ac679080b08` (main integration), `34e962da96e38af079017c49b2cd51fd9e4234d9` (router), `8300b4062591060c4f3e4390e34e395d7c26fa9f` (tests), `65769569a8e7a3d2caf9cce075629a6287aaef86` (CI wiring).
- Run [46235702564](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46235702564): resource paths, checkpoint tests, save tests and road-routing tests all passed. At last check, Godot editor import/GLB validation was still in progress; gameplay smoke test and visual audit were pending. Full milestone verification is therefore pending.
- No Android APK export or physical-device test was performed. No merge to `main` was made.


## 2026-11-29 — Deterministic road routing VERIFIED
- Full Godot 4.4.1 repository validation workflow passed: [run 46235702564](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46235702564), conclusion `success`, implementation SHA `65769569a8e7a3d2caf9cce075629a6287aaef86`.
- Passed dedicated road-routing graph tests, save-recovery tests, resource-path validation, checkpoint tests, Godot editor import and script/GLB validation, gameplay smoke test, visual audit screenshot and artifact upload. Autonomous checkpoint job passed too.
- The seven requested road-routing cases were included (straight, T, four-way, loop, disconnected destinations, road removal, stable deterministic selection), with an additional dead-end U-turn fallback assertion.
- No merge to `main`; no APK/device test was run.
- Next milestone: configurable bus routes and passenger operations (demand, boarding/alighting, capacity, fares and operating costs), followed by rail blocks/signals/switches/stations.


## 2026-11-29 — Player-configurable bus transit VERIFIED
- Implemented `scripts/bus_transit.gd` and integrated configurable bus-stop routes into `scripts/main.gd`.
- Added create/reverse/stop route controls, connected-road validation, passenger demand simulation, boarding/alighting, capacity 40, fare 3 coins, fare revenue, transit operating costs, and save/load persistence for bus routes and revenue.
- Added `scripts/tests/test_bus_transit.gd` for route creation/order/reversal/looping, connected and disconnected stops, boarding/alighting, capacity, fare accounting and operating costs.
- Full Godot 4.4.1 workflow [46237987510](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46237987510) completed **success** on `b7a903aa4909ace7c5384c4b170a2ed9c1021a06`. All test, import, gameplay smoke-test and visual-audit steps passed.
- No Android APK export, physical-device test or merge to `main`.
- Next milestone: rail blocks, signals, switches, station stopping and train scheduling.

### Bus transit scope and remaining refinements
- Verified implementation creates a route from the placed bus stops in deterministic sorted order and supports route reversal and service stop/start.
- Manual stop reordering and player-editable fare/capacity controls remain future refinements; current defaults are capacity 40 and fare 3 coins.
- Passenger demand is currently a lightweight population-based estimate, not household-level origin/destination demand.

## 2026-11-29 — Expanded screenshot diagnostics (CI verification pending)
- Added a normalized 4-by-3 screenshot grid with per-region color diversity, channel variation and mean luminance metrics to help localize unusually flat image regions.
- Added unit tests covering missing, unreadable, blank, too-small and visually varied synthetic screenshots.
- Wired the tests into `game-validation.yml`; screenshot and machine-readable report remain CI artifacts.
- Updated `VISUAL_AUTONOMOUS_AUDIT.md` to explain the capabilities and limitations accurately.
- Branch: `autonomous/visual-audit-diagnostics`. Awaiting the branch workflow result; do not call this verified until CI passes.
- The analyzer is not semantic AI and does not write code fixes. A persistent vision-capable coding-agent runner is still not configured; GitHub repository access itself is already connected.


## M3 rail operations — implementation in progress (2026-11-29)
- Added `scripts/rail_operations.gd` with deterministic undirected track-block IDs, occupancy ownership, red/green signal decisions, switch-route selection with safe fallback, and station dwell timing.
- Integrated block occupancy/signal state and five-second station dwell into `scripts/main.gd`; train routing now delegates to the rail operations module and accepts explicit switch-route selections through `rail_switch_routes`.
- Added `scripts/tests/test_rail_operations.gd` for opposing train block occupancy, signal states, switch selection/fallback and station dwell. Added the test to Godot CI.
- The visual-audit analyzer and regression tests were also added to this development branch to restore the full CI path after PR #7 exposed missing scripts on main.
- Implementation SHA: `665e0be5a7196039f70917f144d5d7c79fbcf9c4`. CI has not yet completed on this SHA; do not mark the rail milestone verified.
- Remaining rail scope: buildable/player-operable switch assets and UI, explicit signal visualization, station platform passenger operations, and multi-train timetable/scheduling. Existing 44 m train-spacing safeguard remains active. No Android APK/device QA performed.

- CI found and fixed a GDScript parse error: renamed reserved identifier `signal` to `signal_aspect` in `scripts/main.gd`. Revalidation is required on the corrected head.


## 2026-12-02 — PBR foundation slice (implementation committed; CI pending)
- Added `scripts/pbr_material_library.gd` with shared physically based response profiles for asphalt, concrete, stone, painted/bare metal, glass, water, timber, vegetation and vessel hull paint.
- Added low/medium/high mobile quality limits and clamped metallic/roughness response to physically valid ranges. Water uses bounded alpha blending; shared surfaces use triplanar UV mapping to reduce obvious stretching on procedural geometry.
- Integrated the shared material factory into `scripts/main.gd` so the existing procedural city material path now uses the common PBR response implementation while preserving existing per-surface metallic/roughness overrides and procedural detail textures.
- Added `scripts/tests/test_pbr_material_library.gd` for surface coverage, physical value bounds, asphalt/metal response, water transparency and low-quality profile limits; wired it into `game-validation.yml`.
- Implementation commits: `c1dc0d8` (material library), `22e0c76` (regression tests), `42313b5` (main integration), workflow wiring follows in the current head.
- Verification is pending: Godot 4.4.1 CI must parse/import the project, pass the PBR regression test and complete the existing gameplay/visual audit before this slice can be called verified.
- Limitations: this is a shared material-response foundation, not a complete texture/ORM import pipeline, not proof that every imported GLB has valid PBR maps, and not an ultra-realistic visual sign-off. No new licensed assets, Android APK or physical-device profiling were produced in this slice. Main remains unchanged.


## 2026-12-02 — PBR ORM, GLB provenance audit and port operations (CI pending)
- Extended `scripts/pbr_material_library.gd` with packed ORM texture support using R=AO, G=roughness, B=metallic; added channel wiring tests.
- Added neutral authored ORM maps for asphalt, grass and dirt. Existing albedo/normal source maps remain the spatial detail maps; neutral ORM maps are baseline material response, not scanned high-frequency texture content.
- Updated terrain shader to sample grass/dirt ORM roughness and AO. Road asphalt now applies its ORM map through the shared material helper.
- Changed world lighting to sky-based ambient contribution and background reflection response, a mobile-compatible baseline rather than screen-space reflections.
- Added `ASSET_PROVENANCE_MANIFEST.json` and `scripts/validate_glb_assets.py`; CI validates GLB v2 containers, mesh presence, referenced images/buffers and licence-record coverage. Assets without exact provenance are flagged `review_required`, not falsely certified.
- Added `scripts/port_operations.gd`: exclusive berth occupancy, cargo unloading/revenue, passenger queues/boarding/fare revenue, vessel dispatch and automatic berth turnaround.
- Added port facilities: authority, container terminal, warehouse, cold storage, ferry terminal, shipyard, coast guard, tugboat depot and marina. Added procedural tug/ferry/patrol/yacht visuals and harbour ferry/tug models.
- Added player controls for ferry passenger queues and vessel dispatch; port state is saved and restored.
- Added port regression tests and a CI step. Full validation is pending; do not mark the slice verified until Godot tests, import, gameplay smoke and visual audit pass.
- Limitations: no navigable waterway graph yet; harbour currently uses fixed berths/service timers. Preview boats are procedural visuals, not provenance-verified high-detail GLBs. Cargo ship provenance remains flagged for review. No APK/device QA or merge to main.


## 2026-12-02 — Deterministic waterway navigation (CI pending)
- Added `scripts/waterway_router.gd` with stable shortest-path routing over connected canal cells, nearest-node lookup and deterministic farthest reachable endpoint selection.
- Integrated canal cells into a rebuildable waterway graph. Harbor cargo/ferry/tug vessels receive a route when a connected canal exists and follow the route with reversible endpoint traversal; removing/rebuilding canals reconstructs the graph.
- Added `scripts/tests/test_waterway_router.gd` for straight channels, bends, disconnected networks, nearest-node selection and deterministic endpoint selection; wired it into Godot CI.
- This is the first connected navigation graph slice. Collision-aware passing, vessel size/under-keel clearance, berth approach curves, tide/current and multiple route scheduling are not yet implemented.
- CI verification is pending on the latest development head. No APK/device QA or merge to main.


## 2026-12-02 — Verified maritime fleet imported
- Added `.github/workflows/import-maritime-assets.yml` to import seven Kenney Watercraft Kit GLBs from the pinned GoWay commit `4092a33b9ee3275d0e4823a4530152dc74310bbc`.
- The import workflow completed successfully: [run 46808909719](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46808909719). Each downloaded GLB was SHA-256 checked before commit.
- Added cargo ship, ocean liner (ferry-class visual), tugboat, fishing boat, sailboat/yacht, motorboat (patrol/water taxi visual) and tall ship assets under `assets/models/maritime/`.
- Added `MARITIME-ASSET-SOURCES.md`; the seven imported vessel models are documented as CC0-1.0. The legacy `cargo_ship.glb` remains explicitly flagged `review_required` and is no longer used by the harbor preview.
- Harbor cargo ship, ferry, tugboat, marina yacht, coast-guard patrol craft and water-taxi previews now use the imported maritime GLBs, with existing procedural fallback visuals.
- Port cargo/ferry visuals are linked to berth state: dispatch sends them along connected canal routes; simple separation checks prevent close overlap with another underway port vessel. This is a first-pass route-following model, not a complete maritime traffic simulator.
- Full validation of the latest branch head is pending; no APK/device QA or main merge.


## 2026-12-02 — CI diagnostics and corrective fix (revalidation pending)
- Godot 4.4.1 CI exposed two actual implementation defects: the ORM texture helper had not been written into the shared PBR library, and three procedural vessel detail meshes passed a Material where the box helper required a Color.
- Added the missing `apply_texture_maps()` implementation and tests for ORM red/green/blue channel wiring; updated the terrain shader to consume ORM maps.
- Corrected the vessel detail meshes to use the material-aware mesh helper.
- Earlier CI runs were not treated as passed: run [46808725936](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46808725936) reached import/smoke but visual audit reported these parse errors. Current fix is being revalidated by run [46809495564](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46809495564).


## 2026-12-02 — PBR texture generation, vessel materials and port visual QA (verification pending)
- Added procedural tiled ORM generation for asphalt, grass, dirt, hull paint and other surface classes. The map channels are R=AO, G=roughness, B=metallic; the generator creates bounded spatial variation instead of using a flat constant map.
- Added procedural tangent-space normal-map generation and tests. Imported maritime GLB surfaces receive generated hull normal/ORM detail while retaining their imported albedo/material colours.
- Added city-economy integration: port cargo and passenger revenue is credited to city coins; completed cargo deliveries increment the existing freight mission counter; each port facility contributes upkeep.
- Added a dedicated port visual audit capture that stages a harbor, connected canals, container terminal, authority office, warehouse, cold storage, ferry terminal, shipyard, coast guard, tugboat depot and marina. CI uploads both the general city screenshot and port screenshot.
- Added waterway clearance regression coverage and connected the clearance check to live vessel movement.
- Full prior Godot 4.4.1 run [46809745047](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46809745047) passed all then-current tests, project import, gameplay smoke test, screenshot capture, screenshot analysis and artifact upload. It predates the latest procedural normal/ORM and dedicated port screenshot additions.
- Current latest validation run [46810275706](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46810275706) is pending. No APK/device QA or merge to main.


## 2026-12-02 — Short canals, vessel beam and berth-entry safety
- Added deterministic checks for vessel beam versus navigable channel width, including side-clearance margins.
- Cargo ship, ferry and tug receive distinct beam metadata; route assignment and live movement reject channels that are too narrow.
- Increased dynamic separation based on vessel beam so wider ships require more passing room.
- Added directional berth-approach validation: a route must end at the berth, contain a sufficiently long final approach leg and align with the permitted approach direction. Route assignment now checks this before vessels can use the route.
- Added regression tests for short straight/bending channels, narrow-channel rejection, vessel width, valid/sideways berth approaches and missing approach legs.
- Validation has not yet run against Godot CI; no claim of passing tests or screenshot evidence yet.


## 2026-12-02 — Player-buildable canal catalogue
- Added four canal construction tools to the build catalogue: standard north-south, standard east-west, wide-channel and narrow-channel segments.
- Each segment creates its own excavated bed, water surface and embankments; the east-west tool rotates the segment so players can extend waterways in either direction.
- Canal pieces are free infrastructure: no coin charge, no player-level gate and no plot ownership purchase required. They still respect occupied-cell placement to prevent overlapping other infrastructure.
- Placed canal cells register with the existing waterway navigation network and are included in city rebuild/save data through the existing placement recording path.
- Fixed the old canal preview mapping that incorrectly displayed a cargo ship model; canal selection now shows a waterway placement label instead.
- Godot CI validation for this catalogue addition is pending.


## 2026-12-02 — Player-built canal navigation and construction geometry
- Added per-cell water-width metadata derived from the selected canal piece (narrow 2.05 m, standard 2.85 m, wide 4.35 m); vessel route assignment checks every cell on the route rather than a single hard-coded channel width.
- Added mouse and Android touch drag-to-build. Fast pointer movement is interpolated cell-by-cell, and straight pieces are oriented along the drag direction; wide/narrow width is retained for east-west pieces.
- Added free catalogue pieces for four L-corner orientations and a T-junction. Connector arms overlap the centre basin and adjacent straight tiles; all pieces are registered in the waterway graph.
- Added zero-cost catalogue entries for all canal piece variants so custom canals and connectors survive save/load and rebuild.
- Replaced the canal demo boat's fixed straight-line movement with route following over the actual waterway graph. It joins the nearest connected player canal, checks the narrowest segment against its 0.9 m beam, and follows the resulting path.
- Expanded the CI visual audit to extend the starter canal with a player-built segment, place the canal boat on that extension, assert the route traverses it, and verify the boat moves.
- Godot CI run [46812908497](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46812908497) passed all tests, import, gameplay smoke test and existing visual audit for the connector/drag implementation before the final canal-boat movement audit was added. Current full-head validation [46813633424](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46813633424) is pending; its visual audit now asserts that the route traverses a player-built straight segment, an L-corner and east-west segments, and that the boat moves. Boat movement proof is not yet marked passed.
- Main remains unchanged.


## 2026-12-02 — Port operations completion pass
- Registered placed port authority, container terminal, warehouse, cold storage, ferry terminal, shipyard, coast guard, tugboat depot and marina in the persistent port state. Container terminals create cargo berths; ferry terminals create passenger berths; marina/service facilities create service berths.
- Added finite cargo storage capacities: container terminal +100, warehouse +200, cold storage +120. Cargo unloading is capped by free storage, overflow is tracked, and revenue is credited only for cargo actually stored.
- Added idempotent facility registration so city rebuild/save-load does not duplicate facility capacity.
- Added a live port operations HUD showing facilities, occupied/total berths, docked/underway vessels, stored cargo/capacity and waiting passengers.
- Expanded port regression tests for facility registration, capacity, overflow, revenue and idempotent re-registration.
- The port test step passed in run [46814991659](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46814991659), along with resource-path, GLB provenance, PBR, save recovery, road, bus, rail and waterway tests. That run was superseded during Godot editor import, so full import/gameplay/screenshot evidence is still pending in latest-head run [46815113053](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46815113053).
- Main remains unchanged; port implementation is on autonomous/production-roadmap.
