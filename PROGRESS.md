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


## M3 rail passenger station service — implementation in progress (2026-11-29)
- Added `scripts/rail_passengers.gd` for deterministic station passenger exchange: waiting queues, train capacity, boarding, alighting and fare revenue.
- Integrated the exchange into train station arrivals in `scripts/main.gd`. Passenger demand scales with city population, each train has a 180-passenger capacity, each boarding fare is 2 coins, and waiting passengers remain at the station when capacity is full.
- Station waiting queues and cumulative rail fare revenue are included in city save/load data; train passenger counts are held as runtime train metadata.
- Added `scripts/tests/test_rail_passengers.gd` and wired it into the Godot gameplay validation workflow.
- Verification is pending on this branch. Do not mark the feature complete or merge it until the full Godot 4.4.1 workflow passes.
- Remaining rail work: player-operated switch controls and visible signals, improved passenger demand tied to local zoning, timetables and safe multi-train dispatch. Android APK export and physical-device QA remain unverified.


### 2026-11-29 — Visible rail signals and player-operated switches
- Started branch `autonomous/rail-visual-signals-switch-controls` from merged Rail Passenger Service baseline.
- Added emissive 3D signal lenses that display red/green aspects from train block occupancy.
- Added a Rail Switch Mode control to the City Control Center. Tapping a junction cycles among connected exits; switch choices are saved and restored with the city.
- Added deterministic switch-cycle regression tests. Gameplay CI verification pending.


## 2026-11-29 — Rail timetable and safe dispatch (implementation pending CI)
- Added `scripts/rail_timetable.gd` with deterministic train headway calculation (18 seconds between service starts), countdown handling and next-block reservation checks.
- Integrated per-train dispatch countdowns in `scripts/main.gd`. A train is held until its scheduled departure and until its next block is unoccupied by another train; existing red-signal and 44 m physical separation checks remain active.
- Added `scripts/tests/test_rail_timetable.gd` for staggered headways, countdown clamping, occupied-block rejection, same-train reservation and free-block dispatch.
- Added the timetable regression test to `.github/workflows/game-validation.yml`.
- Branch: `autonomous/rail-timetable-dispatch`. Full Godot 4.4.1 CI is required before this work is considered verified or merged. Android APK export and physical-device QA remain unverified.


## 2026-11-29 — SimCity-inspired city management first pass (verification pending)
- Created branch `feature/simcity-building-control-center` from `main`.
- Added live City Control Center reporting for treasury, population, jobs, district composition, road/bus/rail network counts, power/water/sewer/transit coverage, happiness and per-minute income/upkeep.
- Added a 5–20% adjustable tax rate (10% default). Tax rate scales revenue and affects happiness, so players face a revenue-versus-resident-satisfaction trade-off.
- Persisted tax rate in the existing save payload; older saves default to 10%. Loaded tax rate is reflected in the slider and label.
- Implementation commits: `31d48f0299112a296b90ac69957fb9722b159e0b`, `2b4e75fdcca556f002c3ab0c4ea0c89c621f5b0a`.
- Godot CI, gameplay smoke test, screenshot audit and Android UI review are pending. This feature is not merged to `main`.


## 2026-11-29 — SimCity building progression and city planning pass (verification pending)
- Extended PR #15 with tap-to-inspect selection for placed buildings, a visible green operation-area ring, level/land-value details, upgrade-to-level-3 and selected-building demolition with a 50% level-adjusted refund.
- Residential, commercial and industrial levels now change generated building height and footprint scale; levels increase capacity/jobs and district tax base. Per-building level is saved in the existing placed-item records and defaults to level 1 for legacy saves.
- City Control Center now reports Residential/Commercial/Industrial demand and average land value. Demand responds to employment, happiness, population and existing district supply; land value responds to nearby roads, parks, city services and nearby industry.
- Added POWER/WATER/HEALTH/TRANSIT plot proximity overlays. These are explicitly indicative distance overlays, not yet a true connected-network coverage simulation.
- Changed files: scripts/main.gd. Latest implementation commits: 9110b1d, 2865e4b, 430ef7c, 3d28040.
- Pending: Godot parser/gameplay CI, screenshot audit, legacy save regression and Android aspect-ratio review. No merge or APK/device verification claimed.
- Remaining planned scope: true utility/service network overlays, move-building mode, mission-gated land unlocking and fresh empty-map career start with progressive tutorial tasks.


## 2026-12-08 — SQLite + Supabase offline-first save integration (implementation in progress; verification pending)

- Created dedicated branch `feature/sqlite-cloud-offline-sync` from `main`; all changes remain isolated from `main`.
- Added `scripts/city_database.gd`: SQLite schema/version setup, transactional city saves, durable sync outbox, idempotent operation IDs, pending-operation retrieval, cloud version acknowledgements, conflict snapshots and explicit conflict resolution.
- Added `scripts/city_cloud_sync.gd`: HTTPS-only Supabase RPC transport, per-user password sign-in, persisted access/refresh session tokens, automatic token refresh, bounded exponential retry and conflict stop/preserve behavior. Service-role keys are rejected.
- Integrated SQLite into `scripts/city_save_store.gd` only for the production save paths. Existing JSON v6 primary and `.bak` remain intact; validated JSON migrates/reconciles into SQLite, every successful JSON save is mirrored to SQLite, and SQLite can recover the production city if both JSON generations are unusable. JSON remains the first-write safety layer during rollout.
- Added `cloud/supabase/migrations/001_city_sync.sql`: per-player RLS, idempotent sync RPC, optimistic version checks and versioned cloud save backup history.
- Added `scripts/install_godot_sqlite.py` to fetch the upstream MIT Godot-SQLite v4.5 demo package built for Godot 4.4.1, validate its Linux x86_64 and Android arm64 libraries, and install it into ignored generated addon files. Added upstream MIT license notice.
- Updated gameplay-validation and Android export workflows to bootstrap the pinned SQLite addon. Added SQLite and Supabase client regression tests.
- Added `DATABASE_INTEGRATION.md` with setup, migration, security, conflict and verification notes. Updated `AGENTS.md` to record the owner's narrow Supabase save-sync authorization.
- First two CI attempts exposed installer path/ABI checks that were incorrect; the package source and exact manifest keys were inspected and corrected. The addon bootstrap step subsequently completed successfully in workflow run `48018865321`. Full Godot save/database tests are still pending; earlier validation jobs stalled at the legacy save test before the lazy-init and test-path isolation corrections.
- Latest gameplay validation run: [48021108422](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/48021108422), pending on code head `22392fd7898fcfa167e709293c19a957eee33bd6`. Android export validation: [48021108389](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/48021108389), pending on the same head. Earlier validation attempts stalled in the legacy save test; lazy initialization and isolated test-path guards are now in place, and the latest run must confirm they resolve it.
- **Not yet verified:** Godot SQLite regression suite, full gameplay validation, Android APK export, physical Android arm64 runtime, live Supabase RPC/authentication, and conflict-resolution UI.
- **External blocker:** no Supabase project URL/anon key or live player account has been supplied/configured. The client and schema are implemented, but cloud sync must not be called live/verified until real credentials and an end-to-end authenticated RPC test exist.
- Opened draft PR #57 for review: https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/pull/57. It remains draft and unmerged; no direct change to `main` has been made.
