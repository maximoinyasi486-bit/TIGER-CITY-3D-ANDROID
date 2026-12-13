# TIGER CITY 3D — Asset / Scene / Catalogue / Placement Audit

**Audit base:** `main` at `edb000594af1640d1c0094f77a840b9e721c8da5`  
**Scope:** repository tree and static Godot source inspection. This report does not claim a live Godot import, rendered screenshot, or in-game placement test.

## Inventory verified from the repository tree

- Tracked files inspected: 547
- GLB model files: 140
- TSCN scene files: 13 (12 reusable asset scenes plus `scenes/main.tscn`)
- Building catalogue entries: 76
- Catalogue categories: Residential 10; Commercial 10; Industrial 8; Leisure 9; Education 6; Transport 8; Public Services 8; Utilities 10; Maritime 7.
- `CITY_ASSET_SCENES`: 13 entries; all 13 referenced TSCN paths exist.
- `_asset_scene_path()`: 32 explicit GLB mappings; all 32 referenced GLB paths exist.

## Four-stage audit status

| Stage | Static result | Runtime status |
|---|---|---|
| Asset imported / present | 140 GLB files and 13 TSCN files are tracked; 32 explicit GLB mappings resolve to existing files | Godot import completion not verified in this audit |
| Opens as a Scene | 13 reusable TSCN entries are preloaded; 32 mapped GLBs are loaded and cast to PackedScene in code paths | Actual ResourceLoader/PackedScene load not executed here |
| Appears in catalogue | Source declares 76 catalogue entries and creates the catalogue UI / preview SubViewport | Visual rendering of all 76 entries not verified |
| Can be placed on map | Main script contains asset placement and PackedScene instantiation paths | Live placement, collision/footprint, ground alignment and save/reload not verified |

## Findings requiring follow-up

1. The catalogue contains 76 entries, but the existence of an entry does not prove that it uses a dedicated imported model. Many catalogue entries fall back to procedural building generation in the preview path.
2. Only 32 GLB paths are explicitly returned by `_asset_scene_path()`. This is not the same as all 140 GLB files being wired into the catalogue.
3. All 13 entries in `CITY_ASSET_SCENES` point to existing TSCN files.
4. Two resource strings found by static scanning are not literal file paths: `assets/ui/tabler/%s.svg` is a formatted/dynamic path, and `assets/models/real_city/` is a directory prefix. They should not be reported as confirmed missing files.
5. No runtime evidence is available in this static audit for successful imports, preview screenshots, actual map placement, collisions, orientation, terrain contact, or save/load persistence.

## Required runtime validation before merge

- Run a clean Godot 4.4 headless import and fail on import/resource errors.
- Add a headless audit that loads every catalogue model path and every reusable TSCN as a PackedScene, instantiates it, and checks for a valid Node3D root.
- Render catalogue thumbnails and verify all 76 entries are represented, including locked entries.
- Exercise map placement for each distinct asset family; check footprint/collision, rotation, ground alignment and removal/move behaviour.
- Run save/reload checks for placed assets.
- Attach actual screenshots and test logs to the PR before considering the audit complete.

## Conclusion

This is a **static repository audit only**. It confirms the asset inventory, catalogue count, scene preload paths and explicit model-path existence. It does **not** certify all assets as imported, visually rendered, or placeable in live gameplay. Keep this audit branch separate from `main` until runtime checks and screenshot evidence pass.
