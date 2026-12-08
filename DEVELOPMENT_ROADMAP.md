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


## M3 rail passenger station service (2026-11-29 — CI verification pending)
- Added deterministic passenger exchange at station arrivals: passenger queues, capacity-limited boarding, alighting and fare accounting.
- Current baseline: 180 passengers per train, population-scaled station demand (3–12 per arrival), 25% alighting per stop and 2 coins per boarded passenger.
- Waiting queues and rail fare revenue are persisted in the city save. Train onboard passenger counts remain runtime state.
- Regression coverage includes normal boarding/fare accounting, capacity overflow with waiting queue retention, and invalid/negative input clamping.
- CI workflow now runs `scripts/tests/test_rail_passengers.gd`.
- This is a first-pass station service simulation, not yet a full origin/destination model. Player-operated switches, visible signals and timetable dispatch remain unfinished.


### M3 — Rail visual controls (2026-11-29)
- [x] Add visible 3D two-aspect red/green signal lenses to player-built rail tiles.
- [x] Add player-facing rail switch mode; tap a rail junction to cycle deterministic outgoing routes.
- [x] Persist player switch selections in city saves and restore them on load.
- [x] Add deterministic switch-cycle regression coverage; CI verification pending.


### M3 — Timetable and safe multi-train dispatch
- [x] Add deterministic 18-second headway staggering for the three train services.
- [x] Hold a train until its timetable countdown expires and its next track block is available to it.
- [x] Keep block occupancy ownership as the authority for opposing/same-block dispatch safety.
- [x] Add headless regression coverage for headway calculation, countdown behavior, occupied-block rejection, owner re-entry and free-block dispatch.
- [ ] Verify the integrated milestone with the full Godot 4.4.1 CI workflow before merging.


## M4 — SimCity-inspired city planning and control center (2026-11-29 — CI pending)
- Added a live City Control Center overview with treasury, population, housing, employment/joblessness, residential/commercial/industrial district counts, road/bus/rail network counts, utility coverage, transit coverage, happiness, income/upkeep and a city growth status.
- Added a player-adjustable city tax policy (5–20%, default 10%) to the management panel. Tax rate now scales tax income; rates above 10% reduce resident happiness while lower rates provide a small satisfaction bonus, creating a visible revenue-versus-growth trade-off.
- Tax policy is persisted in the existing city save payload and restored for existing/new saves with a safe 10% default. Existing save format remains backward compatible.
- The existing construction catalogue and placement modes remain intact; this is the first management layer, not a claim that all SimCity systems are complete.
- Implementation commits: `31d48f0` (dashboard/tax UI), `2b4e75f` (tax happiness and save-state UI restoration).
- CI verification and visual/mobile layout review are pending. Do not merge or mark verified until the Godot validation workflow passes.
- Next: add dedicated zoning demand/land-value feedback and service/transport overlays, then validate build placement, zoning and control-center usability on Android aspect ratios.


## M4/M5 — SimCity building progression and planning (2026-11-29 — verification pending)
- Added building inspection by tapping a placed structure, a visible operation-area ring, level details, upgrade action through three levels and demolition/refund action.
- Residential/commercial/industrial level 1–3 changes visual height and footprint scale, population/jobs capacity and business tax base. Older saves default missing building levels to 1.
- Added demand indicators for residential/commercial/industrial and average land-value calculation affected by road access, parks, utility/service scores and nearby industrial buildings.
- Added plot map modes for power, water, health and transit proximity. The current overlay is a distance-based planning aid and is not a claim of fully simulated service-network reach.
- Pending validation. Next: real network-connected service coverage, safe building relocation, and career progression that starts with a small empty/locked land parcel and unlocks new plots/building families through Tigress tasks.


## M7 — SQLite and Supabase offline-first persistence (2026-12-08 — implementation pending CI and live cloud verification)

- [x] Pin a Godot-SQLite release compatible with Godot 4.4.1 and Android arm64; bootstrap the addon in CI rather than committing opaque native binaries.
- [x] Add versioned SQLite schema, transactions, WAL/FULL durability, local city save table and durable sync outbox.
- [x] Keep JSON v6 primary/backup as the migration and rollback path; migrate/reconcile validated production saves without deleting either JSON generation.
- [x] Add idempotent sync operation IDs, per-player Supabase RLS, optimistic version conflict detection, preserved local/remote conflict snapshots and explicit resolution API.
- [x] Add authenticated Supabase RPC client with HTTPS validation, service-role rejection, password sign-in and refresh-token rotation.
- [x] Add cloud backup history by archiving each previous city version in the same cloud sync transaction.
- [x] Add local SQLite and Supabase client regression scripts and CI steps.
- [ ] Pass full Godot 4.4.1 validation on the latest branch head; inspect and fix any parser/runtime/test failures.
- [ ] Pass Android debug APK export with the native SQLite extension included; install and test on a physical Android arm64 device.
- [ ] Add a player-facing Cloud Save/Sign-in/Conflict Resolution UI and visible local/cloud/pending/backup status.
- [ ] Configure a real Supabase project and perform authenticated end-to-end sync, retry, cloud-backup and conflict tests.
- [ ] Review the finished PR and merge only after all required validation gates pass.

**Safety boundary:** this feature is isolated on `feature/sqlite-cloud-offline-sync`. No existing JSON save or backup is deleted. No secrets are committed. Cloud integration is not considered live until a real Supabase project and authenticated end-to-end test succeed.
