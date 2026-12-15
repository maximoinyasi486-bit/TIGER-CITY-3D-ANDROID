# Canonical Catalogue Assignment Registry

## Implementation

The catalogue now has one assignment source in `scripts/asset_assignment_registry.gd`. It contains exactly one entry for each of the 76 `BuildingCatalog.CATALOG` kinds.

The preview path is:

`_add_catalog_tool()` → `_build_progression_building()` → `AssetAssignmentRegistry.get_assignment()`.

The world-placement path is:

`_add_city_item()` → `_build_catalogue_placement_building()` → `_build_progression_building()` → the same registry entry.

The registry records a stable catalogue kind, source type, source path where applicable, builder strategy, reason/candidate metadata, and `verification_status`. All entries deliberately remain `NOT_VERIFIED` until semantic identity and runtime evidence exist.

## Assignment distribution

| Registry source type | Count | Meaning |
|---|---:|---|
| `glb` | 31 | Existing explicit GLB candidate paths used by both preview and placement |
| `scene` | 8 | Existing placement scene wrappers for civic services, water tower, wind turbine, and park fountain, used by both paths |
| `procedural` | 14 | Explicit gameplay builders (service, park, station, harbor, and maritime facilities) |
| `legacy_builder` | 23 | Existing generic builder fallback retained without inventing an authored model assignment |
| **Total** | **76** | One registry record per catalogue kind |

Seven GLB candidates are deliberately not active assignments: `clinic` and `water` retain candidate metadata because placement uses the service builder; `hospital`, `school`, `police`, `fire_station`, and `sewage_plant` retain candidate metadata because their existing placed scene wrappers are preserved until those GLBs pass semantic/footprint inspection. The preview now uses the same scene wrapper as placement. These candidate models are not silently substituted.

## Placement paths unified

The following kinds now resolve through the same registry-backed progression builder in catalogue preview and placement:

- Legacy zone kinds: `residential`, `commercial`, `industrial`, and `skyscraper`.
- Scene-backed civic/service kinds: `hospital`, `school`, `police`, `fire_station`, `sewage_plant`, `water_tower`, `wind_turbine`, and `park_fountain`. Five corresponding GLBs remain candidates for later semantic and footprint review.
- Service, park, station, harbor, maritime, industrial variants, and all remaining progression catalogue kinds.

The legacy residential/commercial/industrial upgrade height arrays are retained and passed into the shared builder. The synthetic catalogue identity marker remains a thumbnail-only aid and is never added to live city placements; scene-backed previews also omit it, preserving the existing scene silhouette. Scene placement retains the existing 0.34 scale and node names. Non-catalogue items such as `school_campus`, `container_crane`, `excavator`, `bus_stop`, and `power_transformer` keep their existing dedicated scene route.

## Root-cause impact review

The base-branch source was compared before changing dispatch. It contained multiple independent preview/placement routes:

- Residential/commercial/industrial placement built procedural buildings while the catalogue preview loaded authored GLBs.
- Civic preview used GLBs for several services while placement instantiated existing `assets/scenes/*.tscn` wrappers.
- `clinic` and `water` previews selected candidate GLBs while actual placement used the established service builder.
- `station` and `harbor` used dedicated placement builders, while their catalogue previews followed the generic catalogue/maritime builders.
- Park and utility entries also had separate preview and placement construction paths.

The registry now records the active runtime source and builder strategy that both routes use. Existing scene wrappers and gameplay-specific builders are retained rather than replacing them with uninspected candidate GLBs. For the R/C/I zones, the previous level-dependent floor arrays and placed-object level metadata are retained; the existing placement scale adjustments remain in `_add_city_item()`.

This is a routing-consistency correction, not a semantic sign-off for all 152 source models. It does not certify the candidate GLBs or the procedural/legacy geometry as production-quality final assets.

## Duplicate and unresolved semantic assignments

The registry currently has one active duplicate GLB assignment group: `education_secondary`, `education_college`, and `university` all resolve to `assets/models/real_city/civic/university.glb`. The kind-specific architectural additions make their thumbnails visually distinct, but they do not prove three different authored source models. This group remains semantically NOT_VERIFIED and is a priority for later candidate-model inspection.

Seven candidate GLBs are retained as non-active metadata for civic/service kinds; they are not loaded by the current shared placement route. The remaining 23 `legacy_builder` entries still use the generic fallback, and 14 gameplay-specific procedural entries still lack an approved authored source model. The shared registry prevents preview/placement routing divergence; it does not yet satisfy the separate requirement that every buildable item have its own semantically correct authored model.

## Existing licensed candidate pool (not yet activated)

The repository's `assets/catalogue_verified/ASSET_CREDITS.md` records these separately sourced candidates with hashes and licenses. They are candidates for later semantic/geometry review, not current runtime assignments:

| Potential role | Candidate model | Recorded license |
|---|---|---|
| Hospital | `hospital-building-mint.glb` | CC0 |
| Fire station | `fire-station-innerscene.glb` | CC0 |
| Commercial office | `glass-office-block-vinish.glb` | CC BY 4.0; attribution required |
| Factory | `factory-grab3d.glb` | CC0 |
| Warehouse | `warehouse-grab3d.glb` | CC0 |
| Water tower | `water-tower-innerscene.glb` | CC0 |
| Power plant | `power-plant-innerscene.glb` | CC0 |
| Transformer (non-catalogue placement) | `pad-transformer-innerscene.glb` | CC0 |
| City bus / semi truck / diesel locomotive | Corresponding transport GLBs | CC0 |

These models must be visually inspected for correct identity, scale, origin, footprint, materials, dependencies and runtime behavior before replacing any active scene/builder. The existing credits file explicitly reports coverage gaps for residential, police, school/university, sewage/wastewater and supermarket/mall shells. No candidate is assigned to those gaps based on its filename alone.

## Regression coverage added

`scripts/tests/test_building_catalog.gd` now checks:

1. The registry has exactly the same 76 keys as the catalogue, with no missing or orphan entries.
2. GLB and scene paths are present in the project resources.
3. No assignment is marked semantically or runtime verified without evidence.
4. Each catalogue kind's preview and placement dispatcher resolve the same assignment key, source type, source path, and builder. For GLB/scene entries, the test also inspects metadata on the actual instantiated child node and requires its `asset_source_path` to equal the registry path in both preview and placement.
5. Both builder paths produce model geometry or instantiate the assigned scene; the existing 76-item thumbnail renderer validates visible output for scene-backed previews.
6. Live placement does not receive the thumbnail-only identity marker.\n7. The `_add_city_item()` catalogue branches fail closed and cannot silently route a rejected assignment to legacy scene/procedural builders.\n8. The placement dispatch function calls the canonical placement helper and does not bypass it with a direct progression-builder call.
9. Existing maritime geometry assertions remain for port facilities; harbor is checked against its dedicated berth builder, which is now shared by preview and placement.

The Godot 4.4.1 gameplay workflow includes this catalogue test and the 76-item thumbnail rendering audit. The CI scheduling collision was corrected by giving gameplay validation and Android export separate concurrency groups.

Latest code commit under test: `29131a4a1ae10ee5851391b67a2b66f952d309a5` (PR head additionally has a documentation-only follow-up).
- Repository CI: **PASS**, run [49523238693](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49523238693).
- Repository-wide 152-model inventory: **PASS**, run [49523235616](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49523235616). It reports 145 structural PASS, 7 NOT_VERIFIED due format-specific parsing, zero missing/new inventory entries, and all 152 semantic/manifestation states still NOT_VERIFIED.
- Godot gameplay validation: **PENDING** on the code commit, run [49523235586](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49523235586). Earlier PR-triggered attempts were cancelled while waiting behind older runs; no Godot gameplay PASS is claimed.
- Android export: **PENDING** on the code commit, run [49523235733](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49523235733). An earlier Android export on commit `7bb3ec0b68ff62fb6ad67a47bc92e9532c560dce` passed all export steps, but it predates the latest registry tests and is not treated as latest-head proof. Its uploaded debug artifact ZIP was 1,009,384,408 bytes; APK-size optimization remains a separate concern.
- Water-motion regression: **IN PROGRESS**, run [49523238760](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49523238760).


An earlier Godot gameplay run on commit `8bb0f4d0f3f81e97f7c210ff07a9bf0bd687dd82` has completed import, resource validation, the catalogue/progression regression, and the all-catalogue thumbnail render successfully. At the latest check it was still running later dashboard/gameplay/visual-audit steps. This is useful prior evidence, but it predates the latest exact-child-source assertion and thumbnail-marker isolation tests; those remain pending on the current code commit.

Do not infer a Godot gameplay or latest-head Android PASS from the earlier successful run.

## Safety and remaining gates

- No change was made to `main`; PR #69 remains Draft.
- Registry paths are source assignments, not semantic identity proof. The 31 active GLB mappings still require geometry inspection and visual confirmation.
- The eight scene wrappers and 37 non-GLB builder assignments are explicit compatibility decisions, not evidence that they meet the final authored-model quality requirement.
- After Godot 4.4.1 tests pass, capture preview and placed-object screenshots, inspect representative and edge-case models, and run save/reload and gameplay regression checks.
- Do not promote any registry status from `NOT_VERIFIED` until the corresponding evidence is attached.
