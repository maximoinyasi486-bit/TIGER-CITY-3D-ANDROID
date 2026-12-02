# Military production asset intake

Place final, properly licensed assets in this directory using the exact per-entry paths in `ASSET_INTAKE_MANIFEST.json`.

## Delivery layout

For every catalogue entry:

- `production/<catalog_id>.glb` — Godot 4.4.1 runtime asset (glTF 2.0).
- `source/<catalog_id>.blend` — editable Blender source where supplied.
- `textures/<catalog_id>/` — source PBR maps when not embedded in GLB.
- `licenses/<catalog_id>.txt` — source URL/vendor, creator, license name/version, purchase or download receipt reference, permitted game/commercial redistribution terms, and attribution requirements.

Do not mark an asset acquired or approved until the license is verified and the asset passes `scripts/validate_military_production_assets.py`.

## Art requirements

- Unique model per catalogue entry; no unrelated building or vehicle aliases.
- PBR base colour, tangent-space normal, roughness and metallic maps.
- LOD0/LOD1/LOD2 using glTF `MSFT_lod` or explicit node `extras.lod_level` metadata.
- Humanoid units require a real skin/skeleton and idle, walk, run, move-command and action clips.
- Vehicles require animation clips for relevant moving parts (wheels, tracks, rotors, turret, doors, etc.).
- Static buildings do not need skeletons or animation clips.
- Android-ready mesh and texture budgets must be profiled; do not claim device performance based on desktop preview alone.

## Legal / provenance rule

Use original work or assets whose license explicitly permits use and redistribution inside a commercial game. A free download is not automatically a commercial-use license. Do not extract Art of War 2 or other proprietary game assets. Keep proof of license for each delivered asset.

## Current status

The manifest currently records all 34 catalogue entries as `not_acquired`. Existing low-poly prototype GLBs remain separate and are not production approvals. The intake validator reports missing production assets as pending; it validates technical requirements as soon as each GLB is supplied.
