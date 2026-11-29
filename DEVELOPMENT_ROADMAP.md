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
- [ ] Add player-defined bus routes, ordered stops, passenger demand, boarding/alighting, capacity, fares and operating costs.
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
