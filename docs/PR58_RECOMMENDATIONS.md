# PR #58 — Prioritized recommendations

These recommendations are based on the inspected source and existing static audit. A recommendation marked unverified is a task to gather evidence, not a claim that the defect has already reproduced.

## P0 — Build a canonical 76-entry asset mapping

**Why:** The catalogue has 76 records, while the prior audit found 32 explicit GLB mappings. Procedural preview mesh presence does not establish correct dedicated model identity.

**Target:** `scripts/building_catalog.gd`, `scripts/main.gd` model resolver / preview / placement paths, and a new machine-readable manifest such as `assets/catalogue/building_asset_manifest.json` (new path).

**Implement:**
- One record per catalogue `kind`: display name/category, intended model path, optional reusable scene path, thumbnail key/path, footprint/anchor/orientation, licence/provenance, and status.
- Allowed statuses: `dedicated_model`, `intentional_procedural` (only where approved), `missing_blocked`, `needs_integration`.
- Resolve model paths from the manifest rather than parallel hard-coded maps.
- Verify semantic identity; do not substitute an unrelated model or silently mark procedural geometry as a dedicated asset.
- Validate every path and detect duplicate model assignments unless explicitly allowlisted as a documented variant.

**Acceptance:** A script enumerates exactly the 76 catalogue kinds, rejects missing/duplicate IDs, validates every declared path, and produces a per-entry status report. Every entry has an explicit, reviewed assignment or an explicit blocker.

## P0 — Separate resource validity from semantic suitability

**Why:** A GLB may exist and load but still depict the wrong building, have wrong scale/orientation, or be unsuitable for Android.

**Target:** new audit helper under `scripts/tests/`; existing `scripts/building_catalog_thumbnail_audit.gd`; CI `.github/workflows/game-validation.yml`.

**Implement:**
- Load every manifest GLB and TSCN through Godot 4.4.1 ResourceLoader; instantiate PackedScenes; verify Node3D root, descendant mesh count, non-empty bounds, finite transforms, material/texture dependencies.
- Record load errors and per-model bounding boxes, mesh counts and resource paths.
- Classify 2D-only previews, procedural placeholders, corrupt/unsupported assets and true 3D assets separately.
- Keep the import cache; use existing CI import once, then run batched resource validation against the imported project.

**Acceptance:** CI emits machine-readable JSON and fails only on confirmed invalid required assets; all successful resources have explicit evidence.

## P0 — Make thumbnail identity testable

**Why:** Existing preview tests prove a mesh exists and metadata retains the building kind; they do not prove the correct model appears in the thumbnail.

**Target:** `scripts/building_catalog_thumbnail_audit.gd`, catalogue thumbnail renderer and its test.

**Implement:**
- Render one thumbnail from each canonical manifest assignment, keyed by catalogue ID plus model fingerprint.
- Include category, display name, locked/unlocked overlay and expected model identity in metadata.
- Detect missing files, blank/undersized images, duplicate fingerprints and accidental same-image outputs for different models. Allow only documented shared-base variants.
- Produce a 76-entry contact sheet and JSON audit. Review the contact sheet for semantic correctness; pixel variation alone is insufficient.

**Acceptance:** Exactly 76 entries are accounted for; every thumbnail resolves to the intended model/approved procedural definition; locked entries remain visible but visibly locked.

## P0 — Validate actual map placement and persistence

**Why:** Source placement functions and a few focused audits are not proof that every distinct catalogue family places correctly.

**Target:** `scripts/main.gd` placement/selection/move/demolition/save functions; new test under `scripts/tests/`.

**Implement:**
- Use a representative matrix covering each unique model/scene/footprint family, then expand to all entries where behavior differs.
- Test normal selection flow, placement preview, occupied cells, road clearance, map bounds, terrain contact, orientation/rotation, collision bounds, move and bulldoze.
- Save and reload a city with the placed objects; assert kind, model identity, transform, level and ownership are preserved.
- Preserve legacy save compatibility and existing primary/backup saves.

**Acceptance:** Headless tests pass for each distinct family; actual gameplay screenshot shows representative placed buildings; no building floats, intersects roads or overlaps invalid footprints.

## P1 — Add resumable, incremental import evidence

**Why:** Asset-heavy Godot imports can be slow and interrupted; PR acceptance needs repeatable logs without discarding successful cache work.

**Target:** CI workflow and a new audit script/checkpoint file under `docs/` or `scripts/`.

**Implement:** fingerprint source files and dependencies; checkpoint each successful import/resource validation; retry only failed or invalidated entries; serialize access to the same Godot cache; report cold/warm duration, per-stage time, cache hit count and failures. Do not clear `.godot/imported` by default.

**Acceptance:** A forced interruption after a partial batch resumes without reprocessing unchanged validated items; a second warm run is measurably faster. Do not claim speed-up before measurement.

## P1 — Provenance and Android budget

**Why:** The asset README documents provenance for some assets, not a complete per-building provenance and performance map.

**Target:** manifest and `assets/model_licenses/` / source manifests.

**Implement:** record author, source URL, exact licence, attribution, retrieval date, modifications, triangle/texture sizes and Android suitability. Do not infer licence from download availability.

**Acceptance:** Every imported external model has verifiable provenance and licence; unresolved licence blocks release use.

## P2 — Workflow activation and no-API constraint

**Observed issue:** Existing Codex workflow checks out `autonomous/production-roadmap`, is not PR-triggered, and requires `OPENAI_API_KEY`. This conflicts with the repository's no-paid-API/no-key policy and cannot be fixed by editing only an unmerged PR workflow file.

**Recommendation:** Do not add a hidden API-key dependency or claim an agent run. Use the current direct repository audit plus deterministic GitHub Actions scripts for inventory/import/test evidence. If the owner later explicitly authorizes a Codex API secret and its cost, activate a separate agent workflow from the default branch with a required `target_ref` input, PR number, branch guard and least-privilege permissions. That is an external policy decision, not part of PR #58 asset implementation.

## Work explicitly outside PR #58

- Economy/tax/land value/citizen simulation: route to the relevant city-simulation PR.
- Rail signals/switches/timetables: route to rail PR.
- Dashboard redesign: route to dashboard PR.
- Cloud sync/SQLite/Supabase: route to save-system PR.
- General traffic and bus routing: route to traffic/transit PR unless a direct asset placement regression is found.

## Recommended implementation order

1. Freeze catalogue IDs and generate the 76-entry manifest.
2. Audit model coverage and provenance; resolve missing/incorrect model assignments.
3. Add batched resource import/load/instantiate validation.
4. Wire canonical manifest to preview and placement.
5. Generate and inspect all thumbnails.
6. Run placement, geometry and save/reload tests.
7. Attach genuine evidence and close remaining blockers.
