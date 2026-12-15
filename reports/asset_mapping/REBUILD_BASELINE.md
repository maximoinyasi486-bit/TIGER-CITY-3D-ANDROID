# Asset Mapping Rebuild — Baseline

## Branch isolation
- Base: `main`
- Work branch: `feature/full-repository-asset-mapping-rebuild`
- Previous attempt: PR #64 closed without merge. Its results are historical input only and are not accepted as proof for this rebuild.

## Work sequence
1. Discover every tracked source 3D model across the repository.
2. Generate a deterministic inventory with SHA-256 identities.
3. Trace existing references from catalogues, scenes, scripts, resources, and gameplay systems.
4. Define the canonical manifest schema and stable asset IDs.
5. Assign each model to its correct semantic role and target.
6. Implement missing catalogue, scene, and gameplay manifestations.
7. Build automated completeness, referential-integrity, uniqueness, preview, and runtime tests.
8. Validate using Godot 4.4.1; capture screenshots and machine-readable artifacts.
9. Run regression tests and Android export validation.
10. Publish PASS/FAIL/NOT_VERIFIED totals and leave all unresolved cases explicit.

## Non-negotiable rules
- Do not trust prior summary counts without regenerating the inventory from repository contents.
- Do not use placeholder models or repeated thumbnails to satisfy completeness.
- Do not infer semantic identity from filenames alone.
- No model is complete until its applicable manifestations are actually verified.
- Do not modify `main`, merge, or mark the PR ready while mandatory gates are failing.
