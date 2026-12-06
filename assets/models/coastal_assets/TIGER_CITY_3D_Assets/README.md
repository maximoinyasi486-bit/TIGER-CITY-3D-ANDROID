# TIGER CITY 3D — Sourced Asset Pack for Godot 4.4.1

This pack contains downloaded models from public asset sources; no locally generated model prototypes are included. The listed model assets are CC0. The optional water-animation addon is an existing MIT-licensed Godot project. The pack has not been integrated into the TIGER CITY 3D project or tested in Godot because the project was not provided.

## Models

- **Ocean Wave Tile** — `Sourced_Models/Ocean/ocean-wave-tile.glb`. Grab3D, CC0 1.0. Seamless 4 × 4 m tile, 6,254 triangles, 2K textures. [Asset page and interactive model preview](https://grab3d.com/models/nature/ocean-wave-tile/); [direct GLB](https://grab3d.com/dl/ocean-wave-tile/ocean-wave-tile.glb). The downloaded GLB itself is static geometry, not a baked animation.
- **Canal section** — `Sourced_Models/Canal/venice_canal_tile.glb`. Innerscene, CC0. Venice-style stone quays with a canal water surface, mooring poles and steps. [Asset page](https://www.innerscene.com/tools/library/3d-parts/venice-canal-tile-with-mooring-poles-generic-61e34b05); [direct GLB](https://www.innerscene.com/api/library/venice-canal-tile-with-mooring-poles-generic-61e34b05/download). This is one canal tile, not a complete modular canal kit.
- **Canal bridge** — `Sourced_Models/Canal_Bridge/`. OpenGameArt, CC0. Includes the original `.fbx`, `.obj`, `.blend` model files and PBR textures. The five 4K maps have been downscaled to 2K for lower mobile memory use. [Asset page and source previews](https://opengameart.org/content/canal-bridge); [source archive](https://opengameart.org/sites/default/files/canal%20bridge.zip).
- **Beach/coastal strip** — `Sourced_Models/Coast/beach-with-waves-strip.glb`. Innerscene, CC0. Approximately 24 × 48 m, with sandy backshore, beach slope, water, wave/foam elements, wet sand and beach debris. [Asset page](https://www.innerscene.com/tools/library/3d-parts/beach-with-waves-strip-72e25af8); [direct GLB](https://www.innerscene.com/api/library/beach-with-waves-strip-72e25af8/download). This is a finite coastal strip, not a whole continuous coastline.
- **Container quay crane** — `Sourced_Models/Port/container-gantry-crane.glb`. Innerscene, CC0. A large ship-to-shore container gantry model; verify its real-world scale before placement. [Asset page](https://www.innerscene.com/tools/library/3d-parts/container-gantry-crane-c8a04a92); [direct GLB](https://www.innerscene.com/api/library/container-gantry-crane-c8a04a92/download).
- **Coconut palms** — `Sourced_Models/Vegetation/Coconut_Palms/`. OpenGameArt, CC0. Three FBX variants (curved, default and young) with the shared texture atlas. Preserve the source filenames. [Asset page and previews](https://opengameart.org/content/low-poly-strange-coconut-trees); [source ZIP](https://opengameart.org/sites/default/files/strangecoconuttree.zip).
- **Lighthouse** — `Waterfront/Lighthouse/lighthouse.glb`. Innerscene, CC0. [Asset page](https://www.innerscene.com/tools/library/3d-parts/lighthouse-af1ed63d).
- **Cargo ship** — `Waterfront/Ships/cargo_ship.glb`. Grab3D, CC0; listing reports 37,716 triangles. [Asset page](https://grab3d.com/models/vehicles/cargo-ship/).
- **Other CC0 coastal/port props** — Poly Haven models are stored under `Coastal Area/`: modular wooden pier, ocean buoy, overhead crane and shoreline rock cluster. The overhead crane is an industrial dressing prop, not the container quay gantry crane; the rock cluster is not complete beach terrain. Their links and provenance are in `ASSET_MANIFEST.json`.

## Animated water support

`Godot_Addons/Boujie_Water_Shader/` contains the existing **Boujie Water Shader** addon, version 1.0.1 from the Godot Asset Library, licensed MIT. It supports Gerstner-wave vertex animation and an ocean mesh with LODs. Upstream states Godot 4.1+ and documents testing on 4.1.1. [Godot Asset Library entry](https://godotengine.org/asset-library/asset/2070); [pinned source revision](https://github.com/Chrisknyfe/boujie_water_shader/tree/8b933c4428d6984029cba52cebc224449ac74549). The source README and MIT license are included.

To try it, copy `Godot_Addons/Boujie_Water_Shader/addons/boujie_water_shader/` into the project at `res://addons/boujie_water_shader/`, then follow the included upstream README and example scenes. The addon is separate from the sourced ocean/canal GLBs; no shader or animation has been assigned to those models in this ZIP. Godot 4.4.1 compatibility and canal-material setup remain to be checked in the actual project. On Android, begin with reduced wave/foam/refraction features and profile on target hardware; no mobile-performance result is claimed.

## Import and review

Godot 4 imports GLB directly; FBX is supported by Godot 4.3+. Check orientation, scale, materials, collisions, draw calls and texture import settings. Previews under `Previews/` are source-model renders, not screenshots from TIGER CITY 3D. Full source, license and retrieval notes are in `SOURCING_NOTES.md` and `ASSET_MANIFEST.json`.
