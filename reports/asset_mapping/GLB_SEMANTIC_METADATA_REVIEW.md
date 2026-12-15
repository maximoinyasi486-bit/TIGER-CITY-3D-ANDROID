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
