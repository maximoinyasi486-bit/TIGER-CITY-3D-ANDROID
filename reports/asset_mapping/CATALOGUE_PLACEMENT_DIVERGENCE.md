# Catalogue Preview vs Placement Trace

Inspected PR head: `0276ef8091d68c22bc64de0ab0e945c3784218c8`.

## Confirmed static code paths

1. Catalogue cards are created by `_add_catalog_tool()`.
2. Each card's preview calls `_build_progression_building(preview_model, kind)`.
3. Ordinary catalogue previews then call `_build_catalogue_building()`, which resolves a model from its explicit `assets` dictionary when a mapping exists.
4. Actual map placement is performed by `_add_city_item()`, whose `match kind` dispatches some catalogue kinds to `_build_city_asset()` instead of `_build_progression_building()`.
5. `_build_city_asset()` instantiates one of `CITY_ASSET_SCENES`. Those TSCN wrappers use `assets/scripts/city_asset.gd`; its `_rebuild()` dispatches to hand-built methods such as `_build_hospital()`, `_build_school()`, and `_build_police()`. These methods create primitive meshes (BoxMesh/CylinderMesh/SphereMesh) rather than loading the corresponding imported GLB.

## Catalogue kinds with preview/placement path divergence

The following catalogue kinds appear in the special `_build_city_asset()` placement branch:

| Catalogue kind | Preview builder mapping | Actual placement builder | Static finding |
|---|---|---|---|
| `hospital` | `assets/models/real_city/civic/hospital.glb` | `assets/scenes/hospital.tscn` -> procedural `city_asset.gd` | Preview and placed asset do not share the same model source |
| `school` | `assets/models/real_city/civic/school.glb` | `assets/scenes/school.tscn` -> procedural `city_asset.gd` | Preview and placed asset do not share the same model source |
| `police` | `assets/models/real_city/civic/police_station.glb` | `assets/scenes/police.tscn` -> procedural `city_asset.gd` | Preview and placed asset do not share the same model source |
| `fire_station` | `assets/models/real_city/civic/fire_station.glb` | `assets/scenes/fire_station.tscn` -> procedural `city_asset.gd` | Preview and placed asset do not share the same model source |
| `water_tower` | no explicit entry in the 38-kind model dictionary | `assets/scenes/water_tower.tscn` -> procedural `city_asset.gd` | No dedicated GLB assignment in catalogue builder |
| `sewage_plant` | `assets/models/real_city/civic/sewage_plant.glb` | `assets/scenes/sewage_plant.tscn` -> procedural `city_asset.gd` | Preview and placed asset do not share the same model source |
| `wind_turbine` | no explicit entry in the 38-kind model dictionary | `assets/scenes/wind_turbine.tscn` -> procedural `city_asset.gd` | No dedicated GLB assignment in catalogue builder |
| `park_fountain` | no explicit entry in the 38-kind model dictionary | `assets/scenes/park_fountain.tscn` -> procedural `city_asset.gd` | No dedicated GLB assignment in catalogue builder |

This is a static source-path finding. It does not assert what the live game currently renders; Godot 4.4.1 runtime inspection is still required. It does establish that the preview and placement code paths are not consistently driven by the same imported model resource.

## Additional procedural placement fallbacks

The `_add_city_item()` branch routes `clinic`, `power`, `water`, and `waste` to `_build_service()`; `park` to `_build_park()`; and legacy `residential`, `commercial`, `industrial`, and `skyscraper` kinds to primitive/procedural builders. These are distinct from the 76-entry progression catalogue, but are still buildable kinds and must be included in the full asset-to-gameplay trace.

## Imported catalogue pack not found in reviewed runtime loaders

The following source GLBs are present under `assets/catalogue_verified/models/` but were not found as literal paths in the reviewed loader/catalogue scripts:

- `assets/catalogue_verified/models/commercial/glass-office-block-vinish.glb`
- `assets/catalogue_verified/models/industrial/factory-grab3d.glb`
- `assets/catalogue_verified/models/industrial/warehouse-grab3d.glb`
- `assets/catalogue_verified/models/services/fire-station-innerscene.glb`
- `assets/catalogue_verified/models/services/hospital-building-mint.glb`
- `assets/catalogue_verified/models/transport/city-bus-grab3d.glb`
- `assets/catalogue_verified/models/transport/diesel-locomotive-grab3d.glb`
- `assets/catalogue_verified/models/transport/semi-truck-grab3d.glb`
- `assets/catalogue_verified/models/utilities/pad-transformer-innerscene.glb`
- `assets/catalogue_verified/models/utilities/power-plant-innerscene.glb`
- `assets/catalogue_verified/models/utilities/water-tower-innerscene.glb`

These are candidates for explicit assignment review, not automatically unused assets. Their names or folder placement are not sufficient to assign them to a catalogue kind.

## Required corrective architecture

- Define one canonical, typed asset assignment registry keyed by stable catalogue kind / asset ID.
- Use that registry for catalogue card preview, selected 3D preview, map placement, save/load reconstruction, and runtime audits.
- Reject silent procedural fallback for any catalogue item that requires an authored GLB; report a clear missing-model failure instead.
- Keep procedural geometry only where explicitly declared as an intentional exception, with its own tests and documented reason.
- Add a Godot 4.4.1 test that instantiates the preview and placement paths for each catalogue kind and asserts they resolve to the same source asset ID and expected model resource.
- Capture per-kind screenshots and placement evidence before marking any manifestation PASS.

## Third divergence found and corrected — selected 3D preview

A later trace of `_show_asset_preview()` found a third independent route: it previously called `_asset_scene_path(kind)` first and only used `_build_progression_building()` if no explicit scene path was found. This meant catalogue kinds such as `residential`, `commercial`, `industrial`, and `station` could show a different selected 3D preview from both the card and placed object even after the first two paths were unified.

Correction:
- `_show_asset_preview()` now delegates model creation to `_create_asset_preview_model()`.
- `_create_asset_preview_model()` checks `BuildingCatalog.is_building(kind)` first and calls the registry-backed `_build_progression_building()` before considering legacy scene paths.
- Non-catalogue vehicle and scene previews keep their existing routes.
- The catalogue regression now instantiates all 76 kinds through card-preview, selected-3D-preview and placement builders, compares the registry key/type/path/builder, and checks actual instantiated GLB/scene child `asset_source_path` values across all three paths.
- Static assertions guard the selected preview dispatch and ensure it cannot call the legacy path directly for catalogue kinds.

This correction is implemented in the PR code, but the new three-route Godot test has not yet completed on the current head. Status remains NOT_VERIFIED pending Godot 4.4.1 execution and screenshot evidence.

## Status

All findings in this document are static trace findings. Model semantic identity, import success, preview rendering, placement visuals, and gameplay behaviour remain `NOT_VERIFIED` pending Godot 4.4.1 tests and screenshots.


## Static divergence correction — registry now shared

The eight preview/placement mismatches documented above have been addressed at the code-path level by the canonical registry. Both catalogue preview and world placement now call the same registry-backed progression builder. For hospital, school, police, fire_station, sewage_plant, water_tower, wind_turbine, and park_fountain, the active assignment deliberately uses the existing placement scene wrapper in both paths. The five civic GLB models remain candidates only; they were not substituted because their footprint/scale effects have not yet been verified. The scene-backed placement keeps its previous 0.34 scale and node name and does not receive the preview-only identity marker.

This is a static implementation correction, not a runtime PASS. Godot 4.4.1 import, scene instantiation, thumbnail rendering, actual placement screenshots, save/reload, and Android export remain to be verified. See [REGISTRY_IMPLEMENTATION.md](REGISTRY_IMPLEMENTATION.md).
