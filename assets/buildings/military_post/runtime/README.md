# Military Post — Godot-ready asset for TIGER CITY 3D

## Chanzo

- **Creator:** Oxygen
- **Source page:** https://oxygen3d.itch.io/game-ready-military-base-asset-pack
- **Asset license:** Creative Commons Zero v1.0 Universal (CC0), as published on the source page: https://itch.io/game-assets/assets-cc0
- **Original download:** `Military_Post.zip` (7.2 MB)
- **Download verification:** the archive was downloaded from the source page and opened successfully.

CC0 permits copying, modification, commercial use, and redistribution subject to the CC0 terms. Keep this README and the source link with your project for provenance. The source page is the authority for the asset's published license; this package does not make a separate legal guarantee.

## Kilichomo kwenye model

The asset is a modular-looking military post/base scene rather than a single building. The source listing identifies these parts:

- Gate
- Perimeter fence/walls
- Military outpost buildings
- Internal roadway and parking/open paved area
- Roadway lights
- Watchtowers
- Tank / military vehicle element
- Toolbox, transformer, metal barrel, and ground

It is a stylized low-poly/game-ready military outpost. It does **not** visibly provide a separate large headquarters building, a set of residential barracks, or a training ground with multiple independently selectable buildings. If TIGER CITY 3D needs those exact roles, this asset should be treated as a base/outpost foundation and extended with additional licensed assets.

## Files

- `Military_Post.glb` — preferred Godot/glTF 2.0 import
- `Military_Post.fbx` — alternate source format
- `Military_Post_Basecolor.png` — 1024×1024 RGBA
- `Military_Post_Metallic.png` — 1024×1024 RGBA
- `Military_Post_Normal_Map.png` — 1024×1024 RGBA
- `military_base_preview.png` — screenshot rendered from the imported GLB in Godot

The GLB was imported successfully in Godot 4.7.2 using the Compatibility renderer. The scene bounds were read as approximately `53.09 × 8.29 × 37.03` Godot units. The GLB contains 55 meshes, 61 primitives, approximately 83,794 vertices, 58,371 triangles, and 2 materials. This is a validation measurement of the supplied GLB, not a vendor-provided specification.

## Kuingiza kwenye Godot 4.4.1

1. Copy `Military_Post.glb` and this folder's texture files into a project folder such as `res://assets/buildings/military_post/`.
2. In Godot, let the filesystem importer finish, then drag `Military_Post.glb` into a test scene.
3. Keep the imported scene as a reusable `PackedScene` or instantiate it from the building catalog.
4. Check the model's pivot and scale against the TIGER CITY 3D plot dimensions. The source scene is already oriented as a ground asset, but exact city scale should be set in the game.
5. If Android performance is tight, use the GLB as the visual asset, disable unnecessary shadow casting on small props, and consider splitting or simplifying the scene only after checking the target device.
6. Verify the imported materials and textures in Godot 4.4.1. The included external textures are provided as a fallback/provenance copy; the GLB is the preferred import.

## Validation performed

- Archive opened and all 5 expected files were present.
- GLB parsed as glTF 2.0.
- GLB imported into Godot without an import error.
- Godot rendered the attached preview screenshot at 1280×720.
- No missing external resource was reported during the test import.

## Important limitation

This is a real downloadable 3D asset and is suitable as a military outpost/base prop, but it is not a complete high-realism modern military campus with every requested role separated into buildings. The screenshot in this package is from the actual imported model, not a web preview image.
