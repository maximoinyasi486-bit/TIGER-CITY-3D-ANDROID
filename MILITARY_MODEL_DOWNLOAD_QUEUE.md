# Military 3D Model Download Queue

Repository: `maximoinyasi486-bit/TIGER-CITY-3D-ANDROID`  
Branch: `feature/military-asset-gap-audit`  
Source inventory: `lizilong1993/shenji_agent` at `2315ee3d91ed88e74f59c3baf8471f807a1b2ab2`.

## Current verified facts

- TIGER CITY already has eight military GLBs. Never download duplicates or overwrite them.
- The source repository contains 55 GLB files; all 34 filenames missing from TIGER CITY exist there as actual GLB files.
- The source repository's `Shenji/LICENSE` says the code license is TBD. This is not an asset redistribution grant.
- Source credits claim 9 project-internal, 24 CC Attribution, and 1 Free Standard models. These claims are not independently verified licenses.
- **0/34 are currently cleared for redistribution.** No binary has been copied into TIGER CITY.

## First batch to verify

These four have direct Sketchfab source URLs and no special provenance warning in the source manifest. They are the first candidates to check, not yet download-approved.

| File | Source page | Why first | Download status |
|---|---|---|---|
| `type_055.glb` | [Sketchfab model](https://sketchfab.com/models/f0a96b2475da407eb6ea2b430ba9ea85) | Credited author: `hrd4588`; source GLB exists (286,796 bytes; SHA `769d5ddef1e537293bee37cb7f6186bb34a0a23a`) | License version/terms not independently verified |
| `type_ah64e.glb` | [Sketchfab model](https://sketchfab.com/models/c3b58008c46b45048fdd7dd283a3c8c8) | Credited author: `MirzaArrafiERV_45`; source GLB exists (1,257,236 bytes; SHA `ec45ca3ae078c8bd886c54fd0d19e1fbb2ba67ff`) | License version/terms not independently verified |
| `type_j20.glb` | [Sketchfab model](https://sketchfab.com/models/735da22f59d04542b5b33e5b8fd699b1) | Credited author: `miopass`; source GLB exists (294,400 bytes; SHA `f4c39578d62d51d9e392055778076fa5b723983d`) | License version/terms not independently verified |
| `type_m60a3.glb` | [Sketchfab model](https://sketchfab.com/models/3d298af87c2c4a0691e61ab8ee9ad803) | Credited author: `jonathanto99`; source GLB exists (201,744 bytes; SHA `1c860d7fac08b10469bb881353199322706ffa76`) | License version/terms not independently verified |

Upstream CREDITS.md and licenses.json both claim CC Attribution for these four; CREDITS.md identifies the authors above and supplies the four Sketchfab page URLs. The upstream repository does not state a CC license version in these entries, and its root code license is TBD. The Sketchfab pages and their current license/Download settings have not yet been independently retrieved in this environment. Therefore the four are **source-located, not license-cleared**. Before downloading each: verify exact model identity, current license/version, downloadable-file permission, game redistribution permission, attribution text and restrictions. Save source-page evidence in the PR. Do not treat the upstream claim as final clearance.

## Hold — do not download or redistribute yet

- `type_052c.glb`, `type_kj2000.glb`, `type_kj500.glb`: source manifest flags upstream-game-asset risk.
- `type_ztd05.glb`: Free Standard; redistribution restriction explicitly flagged.
- `type_p3c.glb`: unclear provenance chain.
- `type_himars.glb`: uploader says the model is not theirs.
- `type_cm11.glb`: derivative of two models; both source rights and attributions must be confirmed.
- `type_052d.glb`, `type_056a.glb`, `type_903.glb`, `type_panshi.glb`, `type_tuochiang.glb`, `type_kidd.glb`, `type_075.glb`, `type_hq16.glb`, `type_yj62.glb`: described as project-internal, but ownership/permission and generator provenance need evidence.
- `type_054a.glb`, `type_071.glb`, `type_perry.glb`, `type_j16.glb`, `type_f16c.glb`, `type_idf.glb`, `type_rafale.glb`, `type_e2d.glb`, `type_z10.glb`, `type_mq9.glb`, `type_ztz99a.glb`, `type_m48a5.glb`, `type_eq240.glb`, `type_ztq15.glb`: CC Attribution is claimed, but the source credits do not provide exact original model URLs for independent verification.

## Mandatory 3D acceptance — every downloaded model

1. Validate GLB container and embedded buffers/images; reject empty or corrupt files.
2. Import with Godot 4.4.1 and load as a PackedScene without errors.
3. Inspect the actual mesh in 3D: correct identity, complete geometry, normals, materials and textures. A filename, thumbnail or triangle count alone is insufficient.
4. Measure bounds, scale, pivot and forward axis; compare with the real-world vehicle dimensions.
5. Generate a unique thumbnail and 3D preview from that imported model.
6. Test spawn, selection, movement/placement and collisions as appropriate.
7. Capture Godot logs and screenshots; measure Android memory/performance.
8. Add exact author, source URL, license and attribution to project credits.

## Execution blocker

The available GitHub connector can inspect GitHub repository metadata and text but cannot download binary GLB blobs; no general external-page browser is available in this execution path to independently verify Sketchfab license pages. Consequently no file has been copied and no Sketchfab license is marked verified. Do not work around this by assuming CC-BY from the upstream credits. Resume once the original page/license evidence and a binary-capable download runner are available; keep the four exact source SHAs above pinned to avoid source drift.

## Batch policy

- Acquire only assets with documented redistribution permission.
- Download in small resumable batches; retry failed files only.
- Keep source file checksums and do not replace existing assets.
- If a model fails visual or import checks, mark it rejected and source a different genuine 3D model for that role.
- No completion claim until the above evidence is attached.
