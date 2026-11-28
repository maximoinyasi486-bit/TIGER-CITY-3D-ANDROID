# TIGER CITY 3D model assets

## Higher-detail imported GLB vehicles

Six detailed PBR vehicle models are stored separately under `assets/models/vehicles_hd/` so the existing asset-import workflow cannot replace them with the older lightweight models:

- Heavy truck, city bus, taxi, sedan, SUV and pickup.
- Embedded PBR textures and separate wheel nodes.
- Approximately 6,194–8,256 triangles per vehicle.
- Traffic uses 20 vehicles: 8 trucks, 4 sedans, 2 pickups, 2 buses, 2 SUVs and 2 taxis.
- The City Control Center includes previews for SUV, taxi and pickup.

The earlier lightweight files under `assets/models/vehicles_real/` are retained as fallback/reference assets; live traffic and vehicle previews use `vehicles_hd`.

## Higher-detail building previews

Two additional GLBs are stored under `assets/models/buildings_hd/`:
- Stadium.
- Wind farm.

They are available in the City Control Center preview catalogue, but are not yet connected to city placement, construction or economy systems.

## Provenance and licences

Vehicle and building geometry was procedurally authored in Blender for the GridFall project by Kunal Siyag. Source repository: https://github.com/KunalSiyag/gridfall, pinned source commit `97a546079c6368b6bc4623ac7fd2c331dbd39ec3`.

The source repository's own geometry and code are under the MIT License. Embedded Poly Haven texture content is CC0 1.0. The full MIT notice and texture-source declaration are preserved in `assets/model_licenses/GRIDFALL-ASSET-LICENSE.md`.

## Existing TIGER CITY models

The original TIGER CITY residential, commercial, industrial, skyscraper, rail and maritime models remain in place. They are separate project-authored assets and have not been replaced by the two building previews.
