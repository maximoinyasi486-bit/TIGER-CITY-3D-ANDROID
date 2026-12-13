# Coastal asset phase 1 — text-authored procedural models

This phase adds four coastal prop families directly as GDScript-generated meshes:
- Lighthouse: tapered tower, red bands, lantern room, balcony and roof.
- Beach waves: a continuous shoreline foam ribbon (not a set of blue tiles).
- Shoreline rocks: individually varied low-poly boulders.
- Coconut palms: three distinct procedural palms with trunks and radial fronds.

## Integration
`scripts/main.gd` preloads `scripts/coastal_asset_factory.gd` and adds the generated set during world setup. The generated root is named `CoastalAssetSet_Phase1`.

## Important asset provenance
These are text-authored procedural replacements so the models can enter the repository as source text now. They are **not** the original Lighthouse GLB, Beach Waves GLB, Shoreline GLTF, or Coconut Palm FBX files from `TIGER_CITY_3D_Assets_Starter.zip`. The original binary assets remain a separate integration task and must not be represented as imported by this change.

## Validation still required
Run Godot 4.4 headless import/gameplay smoke and a 3D visual audit. Confirm the lighthouse, three palms, shoreline rocks and continuous foam ribbon are visible in the actual running scene before marking this phase complete.
