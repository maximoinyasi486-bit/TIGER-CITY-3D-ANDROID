# Full Repository 3D Asset Mapping Rebuild

## Status
Fresh rebuild branch created from `main`. This specification is the acceptance contract; it is not evidence that mapping or manifestation is complete.

## Objective
Inventory every 3D model asset in the repository and prove its intended assignment and runtime manifestations. Do not limit discovery to the 77-building catalogue.

## Scope
Discover, classify, and account for every supported model source, including at minimum:
- `.glb`, `.gltf`
- model files referenced by Godot scenes/resources
- imported or generated model assets where the source is tracked in the repository

Exclude only files proven not to be 3D assets, with the exclusion reason recorded. Avoid counting Godot import-cache artifacts as independent source models.

## Required per-model record
Every discovered source model must receive a stable unique asset ID and a manifest record containing:
- repository-relative source path and SHA-256
- format, file size, and parse/import status
- semantic identity and intended role/category
- assignment target(s): catalogue entry, scene/node, gameplay system, or explicitly non-placeable role
- expected manifestations: catalogue thumbnail, 3D preview, in-world scene/runtime appearance, placement/interaction where applicable
- evidence references for each required manifestation
- status: PASS, FAIL, or NOT_VERIFIED, plus actionable failure reason

A filename or JSON row alone is not proof of semantic identity or manifestation.

## Manifestation acceptance
1. **Catalogue:** correct model identity, distinct thumbnail generated from that model, and working 3D preview.
2. **Scene:** referenced by the intended scene/resource and successfully instantiated.
3. **Gameplay:** visible and functional in the correct game system; placeable assets must support their expected footprint/placement behavior.
4. **Non-placeable assets:** explicitly state why placement is not applicable and prove the correct runtime use.
5. **Uniqueness:** detect unintended duplicate assignments and duplicate file hashes; allow documented intentional reuse only where semantically valid.
6. **Completeness:** every discovered source model appears exactly once in the inventory; no unaccounted files.

## Validation gates
- Deterministic repository-wide inventory with totals and exclusions.
- GLB/GLTF structural validation and Godot 4.4.1 import validation.
- Referential integrity: all manifest paths and targets resolve.
- Per-model semantic review and assignment audit.
- Thumbnail and preview rendering checks.
- Scene/runtime manifestation checks with screenshots or machine-readable evidence.
- Gameplay interaction checks where applicable.
- Regression suite proving existing passing systems remain passing.
- Android export/build validation on the project's required toolchain.
- Re-run inventory after changes and prove no source model was added or removed unnoticed.

## Failure policy
- Never convert missing evidence into PASS.
- Keep unresolved assets as FAIL or NOT_VERIFIED.
- Fix root causes, not just the visible symptom.
- Re-run the exact failing test and the full relevant regression suite.
- Preserve existing saves, gameplay systems, and unrelated passing tests.
- Do not merge to `main` until all mandatory gates pass and evidence is attached.

## Required deliverables
- Machine-readable complete asset manifest.
- Inventory and exclusions report.
- Assignment and duplicate report.
- Per-model manifestation evidence index.
- Failure/root-cause report.
- Godot 4.4.1 and Android validation reports.
- Screenshots/artifacts proving rendered outputs.
