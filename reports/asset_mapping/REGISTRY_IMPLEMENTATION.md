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
4. Each catalogue kind's card preview, selected 3D preview, and placement dispatcher resolve the same assignment key, source type, source path, and builder. For GLB/scene entries, the test also inspects metadata on the actual instantiated child node and requires its `asset_source_path` to equal the registry path in all three paths.
5. Both builder paths produce model geometry or instantiate the assigned scene; the existing 76-item thumbnail renderer validates visible output for scene-backed previews.
6. Live placement does not receive the thumbnail-only identity marker.\n7. The `_add_city_item()` catalogue branches fail closed and cannot silently route a rejected assignment to legacy scene/procedural builders.\n8. The placement dispatch function calls the canonical placement helper and does not bypass it with a direct progression-builder call.
9. Existing maritime geometry assertions remain for port facilities; harbor is checked against its dedicated berth builder, which is now shared by preview and placement.

The Godot 4.4.1 gameplay workflow includes this catalogue test and the 76-item thumbnail rendering audit. The CI scheduling collision was corrected by giving gameplay validation and Android export separate concurrency groups.

Latest code commit under test: `0482e7c7b21fe7ecbb49ba98589d04fe829ffc0c` (current PR head).
- Repository-wide 152-model inventory: **PASS**, push run [49524262031](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49524262031), artifact ID `16870546514`. Verified 152/152 source models, zero missing/new, 145 structural PASS, 7 format-specific NOT_VERIFIED, 7 duplicate SHA-256 groups, and all 152 semantic/manifestation statuses still NOT_VERIFIED.
- General CI: **PASS**, PR run [49524271745](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49524271745).
- Godot gameplay validation: **PENDING**, push run [49524261948](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49524261948).
- Android export: **PENDING**, push run [49524261702](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49524261702). A later earlier-head Android export on `7173a710c078fa0c5d11f0fff1f3972495c8b9ea` also passed every step (Godot import, GDScript validation, Android debug APK export and artifact upload), run [49522815118](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49522815118). It predates the fail-closed correction and latest exact-source tests; its debug artifact ZIP was 1,009,384,716 bytes.
- Water-motion regression: **IN PROGRESS**, push run [49524261636](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49524261636).

During static review of the fail-closed refactor, a stale local-variable reference was found in the R/C/I metadata guard before the latest verification run. It was corrected to use the registry's `source_type` in commit `0482e7c`. No Godot PASS is claimed until this exact head completes validation.



An earlier Godot gameplay run on commit `8bb0f4d0f3f81e97f7c210ff07a9bf0bd687dd82` has completed import, resource validation, the catalogue/progression regression, and the all-catalogue thumbnail render successfully. At the latest check it was still running later dashboard/gameplay/visual-audit steps. This is useful prior evidence, but it predates the latest exact-child-source assertion and thumbnail-marker isolation tests; those remain pending on the current code commit.

Do not infer a Godot gameplay or latest-head Android PASS from the earlier successful run.

## Safety and remaining gates

- No change was made to `main`; PR #69 remains Draft.
- Registry paths are source assignments, not semantic identity proof. The 31 active GLB mappings still require geometry inspection and visual confirmation.
- The eight scene wrappers and 37 non-GLB builder assignments are explicit compatibility decisions, not evidence that they meet the final authored-model quality requirement.
- After Godot 4.4.1 tests pass, capture preview and placed-object screenshots, inspect representative and edge-case models, and run save/reload and gameplay regression checks.
- Do not promote any registry status from `NOT_VERIFIED` until the corresponding evidence is attached.
