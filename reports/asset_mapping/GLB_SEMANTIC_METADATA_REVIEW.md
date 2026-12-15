# GLB Semantic Metadata Review — Candidate Model Pool

**Source revision inspected:** `388cdb64fc8fb3e56b555531d07d27f2af9685d2`  
**Method:** Read GLB v2 header and JSON chunk; inspect mesh/node names, primitive counts, material names, and POSITION accessor bounds. No filename-only semantic decisions were made.

## Findings

| Candidate asset | Meshes / primitives | Geometry evidence | Interpretation |
|---|---:|---|---|
| `commercial/glass-office-block-vinish.glb` | 1 mesh / 19 primitives | Node `Glass_Office_Block`; materials include curtain blue glass, lobby glass, steel, canopy, roof metal, timber, bark and leaves. Approximate named position bounds span 36 × 15.15 × 20 units. | Strong semantic candidate for a glass office building; not automatically assigned to mall, hotel or a commercial catalogue kind. |
| `industrial/factory-grab3d.glb` | 4 meshes / 5 primitives | Nodes `factory_body`, `factory_facade`, `factory_shell`, `factory_yard_slab`; factory-specific PBR materials; approx bounds 43.6 × 24.37 × 21.3 units. | Strong factory candidate. Size/footprint needs city-grid fit test before placement. |
| `industrial/warehouse-grab3d.glb` | 4 meshes / 5 primitives | Nodes for warehouse body, hall, roller door and yard slab; warehouse PBR materials; approx bounds 41.9 × 9.48 × 38 units. | Strong warehouse candidate; unusually broad footprint requires placement/rotation/road-clearance review. |
| `services/fire-station-innerscene.glb` | 14 meshes / 24 primitives | Nodes include Apparatus doors, Hose tower and Station; materials include red sectional door panels, fire-station brick, slate roof and apparatus glazing; bounds include approx 20 × 4.31 × 23.2 units. | Strong fire-station semantic match; very low height relative to footprint suggests scale/origin inspection before adoption. |
| `services/hospital-building-mint.glb` | 1 mesh / 1 primitive | Only node `Mesh`; no useful mesh/material naming; bounds approx 1.90 × 1.64 × 1.42 units. | **Do not assign yet.** Semantics are not established by metadata and its scale differs drastically from typical city-building models. |
| `transport/city-bus-grab3d.glb` | 10 meshes / 17 primitives | Body, destination display, doors/windows, headlights, taillights and four wheel groups; approx 2.84 × 2.94 × 12.45 units. | Strong city-bus semantic match; vehicle dimensions need coordinate/origin validation. |
| `transport/diesel-locomotive-grab3d.glb` | 4 meshes / 4 primitives | Locomotive body, head/tail lenses and window glass; approx 2.92 × 4.43 × 17 units. | Strong locomotive semantic match; check rail gauge and coupler alignment. |
| `transport/semi-truck-grab3d.glb` | 13 meshes / 35 primitives | Tractor body, trailer, windows and multiple wheel groups; approx 2.92 × 3.70 × 8.23 units. | Strong semi-truck semantic match; check wheel rotation/vehicle forward axis before use. |
| `utilities/pad-transformer-innerscene.glb` | 7 meshes / 7 primitives | Cabinet/tank, concrete pad, front doors, handles, high-voltage plate, nameplate and radiator fins; approx bounds 2.30 × 1.40 × 2.20 units. | Strong pad-mounted transformer semantic match; suitable candidate for the relevant utility asset after footprint and electrical connection review. |
| `utilities/power-plant-innerscene.glb` | 31 meshes / 43 primitives | Administration, boiler, chimney, conveyor, cooling tower, precipitator, transformers and turbine hall nodes. | Strong power-station semantic match, but complex industrial campus footprint requires explicit multi-tile placement plan; do not drop into a single tile. |
| `utilities/water-tower-innerscene.glb` | 10 meshes / 11 primitives | Tank, riser, columns, piers, ladders, balcony and tension rods; geometry reaches roughly 34.6 units high. | Strong water-tower semantic match; verify origin, height, collision and placement bounds. |

## Decision

- No active registry assignment was changed by this inspection.
- These are GLB-structure and naming observations, not visual acceptance, Godot import proof, PBR validation, collision/footprint proof or Android compatibility proof.
- Candidates with clear internal semantic evidence can proceed to a controlled visual review. The hospital mesh remains blocked pending visual identification and scale/origin analysis.
- The power plant is a multi-tile facility candidate, not a normal one-cell building.
- All candidates remain `NOT_VERIFIED` until Godot 4.4.1 import, rendered screenshots, placement bounds and gameplay/save-load checks are attached.

## Reproduction

The GLB JSON chunk was parsed from each binary file. Mesh/node/material labels and POSITION accessor bounds were read directly from the model data; bounds quoted above are approximate local-space metadata and are not treated as final world-space bounds because node transforms may change them.

## Active registry mapping cross-check

The current registry was compared against internal GLB node/mesh/material labels for all 31 active GLB assignments (29 distinct source paths). This remains a structural semantic screen, not a visual approval.

### Strongly consistent naming evidence

The following model internals broadly support their current category:
- Residential: `house_bungalow`, `house_modern`, `house_cottage`, `house_hip_brick`, `townhouse_row`, `modern_midrise`, `walkup_brick`, `tower_slab`, `tower_glass_balcony`, `tower_twin`.
- Commercial: `corner_store`, `shop_row`, `mini_mart`, `office_loft`, `bank`.
- Industrial: `factory_brick`, `warehouse_steel`, `plant_food`, `workshop_sawtooth`, `factory_modern`, `factory_steel`.
- Skyscraper family: `sky_deco`, `sky_grid`, `sky_octagon`.
- University family: `university_body` / `university_foliage`.

### Assignment semantics needing explicit review

| Catalogue kind | Current source model | Internal evidence | Finding |
|---|---|---|---|
| `mall` | `office_ribbon.glb` | Mesh/node names `office_ribbon_body`, `office_ribbon_foliage` | Office-form evidence, not a mall-specific identity. Do not mark as a verified mall. |
| `hotel` | `office_stone.glb` | Mesh/node names `office_stone_body`, `office_stone_foliage` | Stone office evidence, not a hotel-specific identity. |
| `commercial_convention` | `sky_grid.glb` | Mesh/node names `sky_grid_body`, `sky_grid_foliage` | Skyscraper-form evidence; convention-centre function not established. |
| `commercial_tech` | `sky_octagon.glb` | Mesh/node names `sky_octagon_body`, `sky_octagon_foliage` | Skyscraper-form evidence; technology-campus function not established. |
| `industrial_refinery` | `depot_cladded.glb` | Mesh/node names `depot_cladded_body`, `depot_cladded_foliage` | Depot/industrial shed evidence, not refinery process plant evidence. |
| `industrial_research` | `storage_yard.glb` | Mesh/node name `storage_yard_body`; container-yard materials | Storage-yard evidence, not research facility evidence. |

These six assignments remain unchanged for now to avoid an unreviewed visual/gameplay regression. They are explicitly **semantic mismatch risks**, not accepted model matches. The registry still reports all assignments as `NOT_VERIFIED`.

### Shared GLB path

The single repeated active GLB path is `university.glb`, assigned to `education_secondary`, `education_college`, and `university`. This may be acceptable only if the three entries intentionally represent the same university campus model at different progression/education levels. It is not evidence of three distinct assets. Keep the reuse visible until separate models or an approved reuse rationale are supplied.

### Important limitations

- The local POSITION accessor extents in the simple scan are not final object dimensions: glTF node transforms and scene hierarchy have not yet been applied. The reported extents must not be used as tile-footprint values.
- Internal node/material names are evidence but can themselves be misleading. Final approval requires rendered visual inspection and a domain/function check.
- No source assignment, model file, collision shape, grid footprint, progression level, save format or game mechanic was changed by this cross-check.
