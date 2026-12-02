# TIGER CITY 3D — DEVELOPMENT ROADMAP

Last updated: 2026-11-29  
Active branch: `autonomous/production-roadmap`  
Engine baseline: Godot 4.4.1

## Product objective
Deliver a stable, polished Android-first 3D city builder with deep construction, transport, economy, utilities, citizen simulation, progression, reliable saving and production-grade Android packaging. Existing functionality must be preserved unless a documented defect requires a compatible change.

## Milestones

### M0 — Repository safety and automated quality gates
- [x] Audit Godot version, project settings, assets, scenes, scripts, dependencies and Android workflows.
- [x] Create dedicated development branch.
- [x] Add static literal `res://` path validator to CI.
- [x] Run Godot import, gameplay smoke test and visual-audit capture on autonomous branch.
- [x] Protect the previous city save during replacement; add backup recovery.
- [x] Add automated save/load regression tests for atomic replacement, backup rotation, corrupt-primary recovery and missing-primary recovery (CI verification pending).
- [ ] Validate every scene independently and fail CI on parser/runtime errors.
- [ ] Add testable simulation modules and structured runtime diagnostics.

### M1 — Construction and mobile interaction
- [ ] Test one-shot placement, cancel, selection, demolition, plot ownership and save/load on touch and mouse.
- [ ] Improve clear selected-item/build-mode indication, preview and placement validation.
- [ ] Add undo/redo and robust input capture so UI taps cannot place objects.
- [ ] Verify responsive HUD layouts across common Android aspect ratios.

### M2 — Traffic and road network
- [ ] Replace deterministic vehicle wandering with route planning and destination selection.
- [ ] Add junction turn rules, lane direction, signals, congestion and safe dead-end recovery.
- [ ] Ensure vehicles remain grounded and correctly aligned on slopes, bridges and tunnels.
- [ ] Add regression tests for disconnected roads, loops, T-junctions and four-way junctions.

### M3 — Public transport and rail
- [x] Add player-defined bus routes, ordered stops, passenger demand, boarding/alighting, capacity, fares and operating costs. (implemented and CI-verified 2026-11-29; run 46237987510)
- [ ] Add rail blocks, signals, switches, station stopping, multi-train scheduling and freight handling.
- [ ] Verify train scale, track alignment, consist spacing and tunnel transitions with visual evidence.

### M4 — Citizens, economy and city services
- [ ] Add citizen household/workplace relationships, travel demand and service demand.
- [ ] Model utility production, consumption, network capacity, outages and coverage overlays.
- [ ] Improve tax, upkeep, commercial/industrial productivity, demand and growth balancing.
- [ ] Add actionable citizen feedback, alerts, milestones and service panels.

### M5 — World and content quality
- [ ] Improve visible water, rivers/canals, shorelines, drainage and bridges.
- [ ] Fix terrain intersections, floating structures, broken roads/rails and tunnel portals.
- [ ] Audit asset catalogue against all licensed GLB and reusable scenes; expose correct preview and placement.
- [ ] Expand building variety, public spaces, landmarks, emergencies and disasters.

### M6 — Android production readiness
- [ ] Export and verify debug APK through the Android workflow.
- [ ] Install and test on physical low/mid/high-range Android devices.
- [ ] Profile frame time, memory, thermal behavior, startup and long-session stability.
- [ ] Add protected release signing, release APK/AAB and reproducible versioning.
- [ ] Complete regression checklist and release documentation.

### M0 save-integrity implementation (2026-11-29)
- Extracted validated atomic storage into `scripts/city_save_store.gd` so save operations can be tested independently.
- `scripts/main.gd` now delegates save/load to the storage module; invalid temporary payloads are rejected before touching existing saves.
- Valid previous saves are retained as one-generation backups. A corrupt primary no longer overwrites a valid backup, and loading falls back when the primary is missing or invalid.
- Added `scripts/tests/test_city_save_store.gd` and wired it into `game-validation.yml`.
- Implementation commits: `e3261c8`, `8ffaf36`, `1ddf930`, `b88d9ef`.
- `AGENTS.md` added as permanent repository development instructions in commit `72c406b`.
- Validation of the new GDScript storage tests is pending; do not mark this task complete until Godot CI passes.

## Engineering rules
1. All work stays on `autonomous/production-roadmap` until explicitly integrated.
2. Preserve save compatibility and existing working gameplay.
3. Every change gets a commit, automated validation and an entry in `PROGRESS.md`.
4. A passing headless smoke test is not equivalent to visual QA or physical-device QA.
5. Never claim Android export, device compatibility or release readiness without the corresponding artifact/test evidence.


## M2 deterministic road-routing implementation (2026-11-29 — verification pending)
- Added `scripts/road_router.gd`: deterministic breadth-first shortest-path search over the orthogonal road-cell graph, with sorted-neighbor tie-breaking and optional first-step exclusion to avoid unnecessary U-turns.
- Integrated destination selection and route following into `scripts/main.gd`. Vehicles now receive stable destinations, follow shortest paths, select another reachable destination after arrival, and recalculate when the road-network revision changes.
- On topology changes, invalid current/next nodes are reanchored/replanned safely; an unreachable destination returns an empty route and the vehicle selects a reachable destination or safely holds position if no alternative exists.
- Added `scripts/tests/test_road_router.gd` covering straight roads, T-junction, four-way junction, loop, disconnected destinations, road removal, deterministic tie-breaking and dead-end U-turn fallback.
- Added the test to `.github/workflows/game-validation.yml`.
- Implementation commits: `13cf12b` (traffic integration), `34e962d` (router module), `8300b40` (tests), `6576956` (CI integration).
- Godot CI run [46235702564](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46235702564) has passed resource-path validation, checkpoint tests, save-recovery tests and the new road-routing regression tests. Full editor import/GLB validation is still running; gameplay smoke test and visual audit have not started. Do not mark M2 verified until this run reaches a successful terminal conclusion.


## M2 deterministic road routing — VERIFIED (2026-11-29)
- Full GitHub Actions validation run [46235702564](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46235702564) completed with conclusion `success` on implementation SHA `65769569a8e7a3d2caf9cce075629a6287aaef86`.
- Confirmed passing steps: Godot 4.4.1 installation, resource-path validation, autonomous checkpoint tests, save-recovery regression tests, deterministic road-routing regression tests, full Godot editor import/script/GLB validation, gameplay smoke test, 3D visual audit screenshot, and artifact upload. The autonomous checkpoint/recovery job also succeeded.
- Road routing tests cover straight, T-junction, four-way, loop, disconnected destination, route invalidation after road removal, deterministic tie-breaking and dead-end U-turn fallback.
- No merge to `main`; no Android APK export or physical-device QA was performed.
- **Next unfinished milestone:** player-configurable bus transit routes, passenger demand, boarding/alighting, capacity, fares and operating costs.


## M3 player-configurable bus transit — VERIFIED (2026-11-29)
- Added `scripts/bus_transit.gd` with ordered route creation, duplicate-stop filtering, route reversal, cyclic stop advancement, reachable-road validation, passenger boarding/alighting, capacity enforcement, fare accounting and per-minute operating cost.
- Integrated route creation from placed bus stops, reverse/stop service controls, bus route following and dwell at configured stops into `scripts/main.gd`. Passenger demand is simulated at stops, boarding fares are credited to city funds, operating cost is charged through transit upkeep, and route/revenue state is included in city save data.
- Added `scripts/tests/test_bus_transit.gd` and wired it into Godot CI. Tests cover route validity/order/editing, reachability after road removal, boarding/alighting, capacity, fares and operating costs.
- Full Godot 4.4.1 validation [run 46237987510](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46237987510) completed with conclusion `success` on SHA `b7a903aa4909ace7c5384c4b170a2ed9c1021a06`. Resource validation, checkpoint tests, save recovery, road routing, bus transit tests, editor import/script/GLB validation, gameplay smoke test, 3D visual audit and artifact upload all passed.
- No merge to `main`; no Android APK export or physical-device QA was performed.
- Scope note: the current UI creates a route from the placed bus stops in deterministic sorted order; manual stop reordering and player-editable fare/capacity controls are not implemented yet. The current capacity (40) and fare (3 coins) are defaults, and passenger demand is a lightweight population-based simulation rather than a household-level origin/destination model.
- **Next unfinished milestone:** rail blocks, signals, switches and station operations.

## M5 visual audit diagnostics — implementation pending CI
- Added deterministic 4-by-3 regional screenshot metrics and regression tests for missing, malformed, blank, undersized and varied captures.
- CI now runs the analyzer regression suite and preserves screenshot/JSON evidence.
- This is image-integrity and regional-variation QA, not semantic AI object recognition or autonomous source repair.
- Verify the new workflow on this branch before marking the diagnostics milestone complete.
- Full unattended screenshot-to-code-repair remains blocked on a configured vision-capable coding-agent runner; no paid API has been added.


## M3 rail operations — implementation in progress (2026-11-29)
- Added `scripts/rail_operations.gd` with deterministic undirected track-block IDs, occupancy ownership, red/green signal decisions, switch-route selection with safe fallback, and station dwell timing.
- Integrated block occupancy/signal state and five-second station dwell into `scripts/main.gd`; train routing now delegates to the rail operations module and accepts explicit switch-route selections through `rail_switch_routes`.
- Added `scripts/tests/test_rail_operations.gd` for opposing train block occupancy, signal states, switch selection/fallback and station dwell. Added the test to Godot CI.
- The visual-audit analyzer and regression tests were also added to this development branch to restore the full CI path after PR #7 exposed missing scripts on main.
- Implementation SHA: `665e0be5a7196039f70917f144d5d7c79fbcf9c4`. CI has not yet completed on this SHA; do not mark the rail milestone verified.
- Remaining rail scope: buildable/player-operable switch assets and UI, explicit signal visualization, station platform passenger operations, and multi-train timetable/scheduling. Existing 44 m train-spacing safeguard remains active. No Android APK/device QA performed.


## PBR modernization — foundation slice in progress (2026-12-02)
- Implemented the first shared PBR material-response layer in `scripts/pbr_material_library.gd` with ten surface profiles and low/medium/high quality specular caps.
- Integrated it into the common procedural material creation path in `scripts/main.gd`; existing material callers continue to supply their own metallic and roughness values.
- Added deterministic Godot regression coverage and a CI step for the shared surface library.
- **Still unfinished:** renderer/environment audit, proper ORM texture import and assignment, texture compression/mipmap/texel-density policy, GLB material/UV/normal/scale/licence audit, reflection/shadow tuning, Android profiling and visual comparison captures.
- This slice is implementation-in-progress only until the new full validation run passes. Do not claim the PBR roadmap or seaport milestone complete.


## 2026-12-02 — PBR/asset audit and seaport vertical slice
- [x] Add packed ORM channel contract and apply terrain/road ORM response (neutral authored maps; detailed source ORM maps remain a future asset task).
- [x] Add automated GLB container/reference audit and per-category licence provenance manifest.
- [x] Flag assets with unverified file-level source/licence data rather than treating them as approved redistribution assets.
- [x] Add port building catalogue and deterministic berth/cargo/passenger service loop with save/load.
- [ ] Complete waterway navigation graph, route planning, collision/clearance and docking approach paths.
- [ ] Replace procedural preview boats with provenance-verified high-detail vessel GLBs (cargo, ferry, yacht, patrol, tug and water taxi).
- [ ] Add container loading/unloading, cold-chain inventory, warehouse logistics, jobs/upkeep and Tigress missions.
- [ ] Complete full Godot visual review, Android profiling and physical-device QA.
- Current implementation is pending full CI validation; checked boxes describe code added, not a verified release milestone.


## 2026-12-02 — Waterway navigation graph
- [x] Add deterministic shortest-path routing over connected canal cells.
- [x] Attach harbor vessel movement to canal routes with endpoint reversal and graph rebuild after placement changes.
- [ ] Add vessel clearance, safe passing/collision avoidance, approach curves and berth occupancy integration.
- [ ] Add multi-vessel traffic scheduling, tide/current and passenger/cargo routes.
- Verification pending on current Godot 4.4.1 workflow.


## 2026-12-02 — CC0 maritime fleet import
- [x] Import seven watercraft GLBs from pinned GoWay/Kenney source and verify every SHA-256.
- [x] Add file-level CC0-1.0 provenance record and manifest entry.
- [x] Use licensed cargo, liner/ferry, tug, motorboat/patrol, sailboat/yacht and fishing models in harbor catalogue/previews.
- [ ] Build production-grade water traffic scheduling, berth approach and collision/clearance model.
- [ ] Obtain higher-detail maritime GLBs/PBR variants where the low-poly Kenney fleet is not sufficient for close camera views.
- Legacy `cargo_ship.glb` remains flagged for provenance review and is not used as a verified distribution asset.


## 2026-12-02 — PBR procedural maps and port visual/economy integration
- [x] Generate spatially varied ORM maps (AO/roughness/metallic) for asphalt, terrain and hull materials.
- [x] Generate tiled procedural normal detail for maritime GLB surfaces.
- [x] Credit cargo/passenger revenue to city funds and add port facility upkeep.
- [x] Add safe-passing distance checks for underway vessels.
- [x] Add dedicated CI harbor screenshot showing port buildings, berths and maritime GLB fleet.
- [ ] Full validation of the latest procedural texture + port screenshot changes.
- [ ] Replace low-poly close-up maritime models with higher-detail licensed models where appropriate.
- [ ] Complete waterway berth approach curves, vessel-draft/width clearance and full multi-vessel scheduling.


## 2026-12-02 — Player canal construction
- [x] Add standard, wide and narrow canal segments to the build catalogue, with north-south and east-west placement.
- [x] Make canal construction free and exempt from plot purchase and player-level gates.
- [x] Register placed segments with the waterway network and persistent city placement records.
- [ ] Validate canal geometry, waterway connectivity, save/rebuild and vessel navigation in Godot CI and visual evidence.


## 2026-12-02 — Canal construction and player-waterway navigation
- [x] Record the actual water width for every placed canal cell and reject routes that do not fit the narrowest segment.
- [x] Add drag-to-build on mouse and touch with gap-free grid interpolation and orientation-aware straight pieces.
- [x] Add four L-corner catalogue pieces and a T-junction with continuous central water/bed geometry.
- [x] Persist all free canal, horizontal wide/narrow, corner and junction pieces through save/load.
- [x] Route the canal motorboat over the live waterway network instead of a hard-coded straight line.
- [ ] Pass current-head Godot CI [46813633424](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/46813633424), including the visual audit that asserts a boat traverses a player-built straight, L-corner and east-west channel.
- [ ] Inspect the uploaded screenshot artifact and confirm the canal boat, water surface and connector joins are visually sound.


## 2026-12-02 — Port operations
- [x] Register port facilities and their compatible berth types in persistent state.
- [x] Add finite storage capacity for container terminals, warehouses and cold storage.
- [x] Cap cargo unloading to available capacity and account for overflow without paying revenue for rejected cargo.
- [x] Expose live port status in the control panel.
- [x] Add regression coverage for facility idempotency, capacity, overflow and revenue.
- [ ] Pass latest-head Godot editor import, gameplay smoke test and 3D screenshot audit.
- [ ] Verify vessel movement between berths and player-built waterways in the captured scene.
