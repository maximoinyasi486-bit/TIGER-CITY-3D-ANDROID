# TIGER CITY 3D — Cinematic GLB + PBR Pipeline

Target: Godot 4.4.1, Android landscape, cinematic visual target with adaptive 2K/4K textures.

## Runtime entry points

- `scripts/pbr_quality_profile.gd`: resolves AUTO to 2K on Android/mobile and 4K on desktop; explicit K2/K4 selections override AUTO.
- `scripts/pbr_material_library.gd`: creates `StandardMaterial3D` materials from albedo, normal, roughness, metallic and ambient-occlusion maps.
- `scripts/validate_pbr_assets.py`: validates every tracked GLB binary header (glTF 2.0, declared byte length) before import/build.

## Texture naming

For a material prefix such as `res://assets/textures/urban/concrete`, provide any of:

- `concrete_albedo.png`
- `concrete_normal.png`
- `concrete_roughness.png`
- `concrete_metallic.png`
- `concrete_ao.png`

Optional resolution variants use `.2k` or `.4k` before the extension, for example `concrete_albedo.2k.png` and `concrete_albedo.4k.png`. AUTO selects 2K on Android and 4K elsewhere. If the selected variant is absent, runtime tries the alternate resolution, then the base path. Missing optional maps leave the corresponding material channel at its safe default.

## GLB production requirements

- Export glTF 2.0 binary (.glb), apply transforms, use real-world scale and consistent forward/up axes.
- Use PBR metallic-roughness workflow; pack ORM only when the importer/material setup explicitly unpacks it.
- Include tangents for normal-mapped meshes; use non-overlapping UVs for baked lightmaps.
- Keep collision meshes separate and low-poly; do not use render meshes as complex physics colliders.
- Use LODs for large city assets and impostors/billboards for distant skyline assets.
- Preserve each asset's source URL, author, license and attribution in `assets/model_licenses/`.
- Do not commit assets with unclear redistribution rights.

## Android quality policy

The project currently uses Godot's Compatibility renderer for broad Android support. Keep this renderer as the baseline until the target-device matrix proves Mobile/Forward+ support and performance. Cinematic quality is achieved through authored PBR materials, environment lighting, controlled reflections, baked/LOD detail and scalable shadows—not by forcing desktop-only effects on phones.

AUTO chooses 2K on Android and 4K on desktop. This is a texture-resolution policy, not a guarantee of GPU memory or frame rate; profile on low-, mid- and high-tier Android devices before release.

## Validation

Run:

```sh
python3 scripts/validate_pbr_assets.py
```

Godot import, parser, scene and visual screenshot checks remain required in CI before merge. A valid GLB header does not prove model quality, UV correctness, material completeness or visual correctness; those require Godot import and visual review.
