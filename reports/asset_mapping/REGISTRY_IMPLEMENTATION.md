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

## Fail-closed visual construction

All three catalogue routes now require a successfully constructed visual:
- `_build_progression_building()` returns a boolean and only sets assignment metadata after the selected builder has produced renderable geometry.
- GLB and scene assignments must instantiate the exact registered source path; the source node must contain renderable mesh geometry.
- Procedural, service, park, station, harbor and maritime assignments must also produce renderable mesh geometry.
- A failed build clears partial child nodes. The selected 3D preview returns null; the catalogue card displays `MODEL UNAVAILABLE`, disables its build button, and explains the failure in its tooltip.
- `_build_catalogue_placement_building()` returns false on any failed visual build. All 12 catalogue placement calls in `_add_city_item()` check that result and queue-free the failed root before occupancy or save-list updates. A final metadata guard provides a second fail-closed check.
- Tests reject unknown registry entries, require successful geometry for all 76 catalogue entries, compare registered source and builder metadata across card/selected preview/placement, exercise the actual `_add_city_item()` dispatch for every catalogue kind, and verify every placement call aborts on failure.

## Placement paths unified

The following kinds now resolve through the same registry-backed progression builder in catalogue preview and placement:

- Legacy zone kinds: `residential`, `commercial`, `industrial`, and `skyscraper`.
- Scene-backed civic/service kinds: `hospital`, `school`, `police`, `fire_station`, `sewage_plant`, `water_tower`, `wind_turbine`, and `park_fountain`. Five corresponding GLBs remain candidates for later semantic and footprint review.
- Service, park, station, harbor, maritime, industrial variants, and all remaining progression catalogue kinds.

The legacy residential/commercial/industrial upgrade height arrays are retained and passed into the shared builder. The synthetic catalogue identity marker remains a thumbnail-only aid and is never added to live city placements; scene-backed previews also omit it, preserving the existing scene silhouette. Scene placement retains the existing 0.34 scale and node names. Non-catalogue items such as `school_campus`, `container_crane`, `excavator`, `bus_stop`, and `power_transformer` keep their existing dedicated scene route.

Per-kind assignments for all 76 catalogue entries are listed in [CATALOGUE_ASSIGNMENT_MATRIX.md](CATALOGUE_ASSIGNMENT_MATRIX.md). The matrix is checked against `BuildingCatalog.CATALOG` and cross-links active/candidate model paths to stable path-based asset IDs in the 152-model baseline; every row remains `NOT_VERIFIED` for semantic/runtime acceptance.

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

## Binary GLB candidate inspection (metadata only)

The following unreferenced licensed candidates were decoded from their actual GLB v2 JSON chunks (not inferred from filenames). This is a structural/semantic pre-screen only; it is not a Godot import, rendered inspection, footprint approval, or runtime PASS. Bounds below are the union of POSITION accessor min/max values and do not include all node transforms.

| Candidate | GLB nodes / meshes | Primitives | Materials / textures | POSITION bounds (X × Y × Z) | Preliminary finding |
|---|---:|---:|---:|---:|---|
| Hospital Mint | 1 / 1 | 1 | 1 / 3 | 1.90 × 1.64 × 1.42 | Node is named `Mesh`; very simple geometry. Scale and visual quality need inspection before replacing the current hospital scene. |
| Fire station Innerscene | 15 / 14 | 22 | 13 / 20 | 20.00 × 19.60 × 27.85 | Named fire-station parts include apparatus doors, hose tower, louvres, roof and glazing; strong semantic candidate. |
| Glass office Vinish | 1 / 1 | 19 | 19 / 6 | 52.00 × 22.30 × 38.00 | Detailed material/primitive separation; candidate for commercial office, but CC BY attribution must be retained. |
| Factory Grab3D | 5 / 4 | 5 | 5 / 9 | 49.00 × 24.37 × 27.50 | Named factory body, facade, shell and yard slab; plausible factory candidate. |
| Warehouse Grab3D | 5 / 4 | 5 | 5 / 6 | 44.00 × 14.28 × 39.30 | Named warehouse hall/body/roller door/yard slab; plausible warehouse candidate. |
| Water tower Innerscene | 11 / 10 | 11 | 3 / 4 | 19.01 × 43.80 × 21.64 | Named tank, riser, columns, balcony, ladders and roof vent; strong water-tower candidate. |
| Power plant Innerscene | 32 / 31 | 50 | 23 / 35 | 235.55 × 200.39 × 206.57 | Detailed power-plant components including cooling towers, turbine hall, boiler, chimney and transformers; far larger than a normal city tile and requires footprint/scale planning. |
| Pad transformer Innerscene | 8 / 7 | 7 | 5 / 4 | 2.30 × 1.40 × 2.20 | Named pad-mounted transformer with cabinet, tank, radiator fins and concrete pad; candidate for the non-catalogue transformer placement. |

All eight GLBs have valid GLB v2 headers and parseable JSON chunks in this inspection. Godot 4.4.1 import, actual visual inspection, collision/footprint, origin, PBR texture correctness and Android compatibility remain NOT_VERIFIED. No active assignment was changed by this metadata inspection.

## Remaining repository-wide no-text-reference candidates

The latest successful repository-wide inventory audit still found 25/152 source models with no literal full-path or basename reference in the scanned text files. These are not declared unused: Godot scene references, dynamic paths and generated/runtime loaders must still be checked.

| Group | Source models | Count | Current interpretation |
|---|---|---:|---|
| Licensed catalogue candidate pool | 11 GLBs under `assets/catalogue_verified/models/` | 11 | Separately licensed candidates; some have been structurally inspected above, none activated by this registry. |
| Canal bridge source package | `canal bridge.blend`, `canal bridge.fbx`, `canal bridge.obj` | 3 | Same named source package in three formats; check import settings and whether a derived runtime scene exists. |
| Residential candidate | `assets/models/real_city/houses/house_gable_white.glb` | 1 | No literal reference found; requires semantic and scene review. |
| Vehicle variants | `scooter.glb`, `sedan_red.glb`, `sedan_silver.glb`, `sedan_white.glb`, `suv_beige.glb`, `suv_grey.glb`, `van_white.glb` | 7 | The current traffic builder uses other explicit paths; these variants may be legacy/unwired, but require dynamic loader and scene-reference review. |
| Transit models | `assets/models/transit/train.glb`, `transit_real/subway_train.glb`, `transit_real/tram.glb` | 3 | Current inspected runtime paths point to other train assets; confirm scenes, dynamic loaders and legacy use before classifying. |
| **Total** | | **25** | **All remain NOT_VERIFIED.** |

## Runtime source path existence sweep

A separate literal-path existence sweep compared runtime script references against the tracked Git tree:

| Runtime source | Unique model paths | Missing paths |
|---|---:|---:|
| `scripts/main.gd` | 83 | 0 |
| `scripts/coastal_asset_library.gd` | 10 | 0 |
| `scripts/military_catalog.gd` | 8 | 0 |
| `scripts/ship_catalog.gd` | 9 | 7 |

The only missing paths found in these four runtime sources are the seven ship catalogue entries listed below. This check proves tracked-path existence only; it does not prove that every literal reference is actually loaded or that the model is semantically correct.

## Additional runtime assignment blocker found: ship catalogue

A direct repository-tree check compared every `ShipCatalog.ENTRIES[].model` path with the tracked files. Only 2/9 entries resolve:

| Ship kind | Current model path | File exists |
|---|---|---|
| `ship_container` | `assets/models/maritime/cargo_ship.glb` | YES |
| `ship_tanker` | `assets/models/maritime/oil_tanker.glb` | NO |
| `ship_cruise` | `assets/models/maritime/cruise_ship.glb` | NO |
| `ship_ferry` | `assets/models/maritime/passenger_ferry.glb` | NO |
| `ship_bulk` | `assets/models/maritime/bulk_carrier.glb` | NO |
| `ship_fishing` | `assets/models/maritime/fishing_trawler.glb` | NO |
| `ship_tug` | `assets/models/maritime/tugboat.glb` | NO |
| `ship_yacht` | `assets/models/maritime/luxury_yacht.glb` | NO |
| `ship_sailing` | `assets/models/maritime/dutch_ship_medium/dutch_ship_medium.gltf` | YES |

The failure is observable in runtime code: `_build_ship_vessel()` queues the placement node for deletion when the assigned model path is missing, and the purchase handler refuses unavailable vessels. The existing maritime test only checks that model strings are non-empty and that the container ship exists, so it does not catch the other seven missing references.

Seven generic `vessel.*.glb` files exist nearby, but binary inspection shows they are very small proxy-style models (two near/far nodes, four primitives, two untextured materials each). They are not accepted as production substitutes for tanker, ferry, bulk carrier or yacht without visual/semantic review. No ship model paths were changed in this registry task. This is a separate **FAIL / BLOCKED** item for the full 152-model mapping.

## Static dispatch coverage check

An independent static parse of the current `_add_city_item()` match dispatch found all 76 catalogue kinds accounted for: 32 kinds have explicit match branches and every one calls `_build_catalogue_placement_building()`; the other 44 reach the `elif BuildingCatalog.is_building(kind)` canonical fallback. No explicit catalogue branch bypasses the registry, and no catalogue branch contains a legacy fallback condition.

## Regression coverage added

`scripts/tests/test_building_catalog.gd` now checks:

1. The registry has exactly the same 76 keys as the catalogue, with no missing or orphan entries.
2. Every registry source type is paired with an allowed builder strategy; active GLB/scene paths and all seven retained candidate-model paths exist in project resources.
3. No assignment is marked semantically or runtime verified without evidence.
4. Each catalogue kind's card preview, selected 3D preview, and placement dispatcher resolve the same assignment key, source type, source path, and builder.
5. The actual `_add_city_item()` world-placement match is executed for all 76 catalogue kinds; each resulting city node must carry the same registry key/type/path/builder and instantiate the exact GLB/scene source or render geometry for a documented procedural assignment.
6. The 76-item thumbnail renderer validates visible catalogue output; failed preview construction disables that catalogue button and exposes an unavailable-model message.
7. Live placement does not receive the thumbnail-only identity marker.
8. Failed placement returns before occupancy or save-state mutation; no legacy scene/procedural fallback may silently override a failed canonical assignment. A failure-injection regression temporarily points `residential_midrise` at a nonexistent GLB and verifies the cell remains unoccupied and `placed_items` is unchanged.
9. Static dispatch assertions ensure every explicit catalogue branch calls the canonical placement helper and selected 3D preview cannot bypass the registry.
10. Existing maritime geometry assertions remain for port facilities; harbor is checked against its dedicated berth builder, shared by preview and placement.

The Godot 4.4.1 gameplay workflow includes this catalogue test and the 76-item thumbnail rendering audit. The CI scheduling collision was corrected by giving gameplay validation and Android export separate concurrency groups.

Latest catalogue application/test code commit: `f38e9e0359cc96a32c0f54a40bb3a5274dd9361a`. Current PR head: `8f051f74d016acfa3c9e30de7d9ebe0b64dced8b`; subsequent changes are workflow concurrency and generated extraction-manifest updates, not catalogue application logic.
- Repository-wide 152-model inventory: **PENDING**, push run [49532024331](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49532024331).
- Godot gameplay validation, including all 76 actual world-dispatch cases, scene-wrapper off-tree rebuild, fail-closed model construction, missing-model failure injection, payment refund checks and post-draw thumbnail synchronization: **QUEUED**, push run [49532024333](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49532024333).
- Android export: **QUEUED**, push run [49532031155](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49532031155).
- Water-motion regression: **QUEUED**, PR run [49532031345](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49532031345).
- PR-triggered workflows on the bot-generated manifest commit returned `action_required` with no jobs created; these are not test failures or passes. The push-triggered runs above are the verification route for the catalogue code.

Earlier Android export and water-motion PASS results on commit `0482e7c7b21fe7ecbb49ba98589d04fe829ffc0c` predate the fail-closed and full-dispatch tests; they do not verify the current code.


Earlier Android export and water-motion PASS results on commit `0482e7c7b21fe7ecbb49ba98589d04fe829ffc0c` predate the fail-closed and full-dispatch tests; they do not verify the current code.




The later run [49528145161](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49528145161) on `b212ffb3c11f22951446a753228eb327e750893d` passed Godot import/resource validation and the catalogue/progression registry test, but **failed** the rendered thumbnail audit at `BuildingCard_police` (`No visible building silhouette`). A failure-image and mesh/bounds/viewport diagnostic was added to the audit; its rerun is queued on `ef40d256202e96a9114043ab40aeb73d4dd13886` as [49530636587](https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49530636587). Do not mark thumbnail visuals PASS until this is resolved.

An earlier Godot gameplay run on commit `8bb0f4d0f3f81e97f7c210ff07a9bf0bd687dd82` passed import, resource validation, catalogue/progression tests and the 76-item thumbnail render, then was cancelled during later dashboard/visual-audit steps. It predates the latest three-route, duplicate-path, supported-builder and explicit-branch assertions; no final gameplay/screenshot PASS is claimed from that run.

Do not infer a Godot gameplay or latest-head Android PASS from the earlier successful run.

## Safety and remaining gates

- No change was made to `main`; PR #69 remains Draft.
- Registry paths are source assignments, not semantic identity proof. The 31 active GLB mappings still require geometry inspection and visual confirmation.
- The eight scene wrappers and 37 non-GLB builder assignments are explicit compatibility decisions, not evidence that they meet the final authored-model quality requirement.
- After Godot 4.4.1 tests pass, capture preview and placed-object screenshots, inspect representative and edge-case models, and run save/reload and gameplay regression checks.
- Do not promote any registry status from `NOT_VERIFIED` until the corresponding evidence is attached.


## Actual world-dispatch test added

The catalogue regression now calls `_add_city_item()` for every one of the 76 catalogue kinds at distinct grid positions. It inspects the resulting child node, requiring registry metadata to match the canonical assignment and, for GLB/scene entries, requiring the actual instantiated child `asset_source_path` to equal the registry path. Procedural entries must produce renderable geometry. This closes the gap left by testing `_build_catalogue_placement_building()` directly without exercising the real `match kind` dispatch. The new test has not yet completed under Godot 4.4.1; status remains pending until CI returns.
