# Coastal assets import

Source release: TIGER CITY 3D Coastal Assets v1
Release tag: coastal-assets-v1
Source archive: TIGER_CITY_3D_Assets_Starter.1.zip
Source URL: https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/releases/tag/coastal-assets-v1

Imported source models and sidecar textures are preserved under
`TIGER_CITY_3D_Assets/`. The Poly Haven `Coastal Area` directory is exposed
to Godot as `Coastal_Area` so literal `res://` paths remain unambiguous to
the project's resource-path validator.

The bundled Boujie Water Shader addon examples were excluded from the runtime
tree because their root-relative example paths do not resolve from the nested
archive location. Its MIT license and pinned upstream provenance remain
documented in `TIGER_CITY_3D_Assets/README.md` and
`TIGER_CITY_3D_Assets/SOURCING_NOTES.md`. The imported ocean-wave model is
static geometry; animated-ocean integration is not claimed.

Gameplay integration and visual validation are tracked in PR #45. Do not treat
source import as proof of correct in-game scale, orientation, waterline or
Android performance.
