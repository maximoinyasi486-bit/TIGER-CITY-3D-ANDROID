# Military RTS Asset & Integration Roadmap

**PR:** #68 — Military asset gap audit and manifest  
**Working branch:** `feature/military-asset-gap-audit`  
**Target:** Godot 4.4.1, Android landscape  
**Policy:** keep `main` protected; do not merge this PR or any implementation PR until its stated acceptance evidence exists.

This roadmap turns the audit into a staged delivery plan. It distinguishes an inventory/mapping deliverable from actual asset acquisition, engine import, visual quality, gameplay integration and Android readiness.

## Product outcome

Deliver a complete military RTS content pipeline inside TIGER CITY 3D: distinct ground, air, naval, infantry, support and production-building models; each model has documented rights, one canonical asset identity/path, a Godot PackedScene, a unique catalogue thumbnail and 3D preview, a gameplay definition, and tested runtime behavior. Do not use unrelated models as visual stand-ins.

## Current baseline (do not overstate)

- 8 existing military GLBs are recorded and must be preserved (1 Military Post + 7 vehicle/weapon assets).
- 34 upstream candidate names have been inventoried and mapped; their binaries are not approved for copying.
- 0/34 candidates are independently license-cleared at the last audit.
- Eight scene wrappers have been written against the existing GLBs; they are not yet proven to load in Godot 4.4.1.
- The live fal free-use check returned `status=unavailable`, `free_use=limited`, `free_models=[]`; no free generation was confirmed. No generation job was submitted and no credits were spent.
- No new candidate GLB, unique rendered thumbnail, turntable preview, Godot validation result or Android test is claimed by this roadmap.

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

- [ ] Review the first source-located queue: `type_055`, `type_ah64e`, `type_j20`, `type_m60a3`.
- [ ] Correct identity mismatches (the Apache credit identifies AH-64D, not AH-64E) before acceptance.
- [ ] Find legal replacements for excluded/blocked candidates; do not copy their binaries.
- [ ] Add an explicit provenance JSON record for every accepted asset.

**Exit:** each accepted binary has complete evidence and hash; blocked assets have a documented lawful replacement plan. No model enters the game merely because its filename appears in an upstream repository.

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
