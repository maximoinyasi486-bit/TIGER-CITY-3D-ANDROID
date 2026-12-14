# Military 3D Model Source Verification — Phase 2

## Result

- Source repository: [lizilong1993/shenji_agent](https://github.com/lizilong1993/shenji_agent), branch `main`, tree commit `2315ee3d91ed88e74f59c3baf8471f807a1b2ab2`.
- Recursive source tree contains **55 actual `.glb` files** (tree response was not truncated).
- All **34/34** missing-candidate filenames from the TIGER CITY gap audit were found as actual `.glb` files in `situation3d/web/assets/models/`.
- Claimed upstream license labels: 9 project-built, 24 CC Attribution, 1 Free Standard.
- No model binary has been copied into TIGER CITY in this phase. This is deliberate: file existence is not proof of redistribution permission or visual quality.

## License/provenance blockers

- The source repository has no selected repository license: `Shenji/LICENSE` explicitly says the code license is TBD. This is not a license grant for the GLB assets.
- Many CC Attribution entries have no direct `source_url` in the upstream `licenses.json`; these require exact source-page/license verification before redistribution.
- `type_052c.glb`, `type_kj2000.glb`, and `type_kj500.glb` carry an `upstream-game-asset` risk flag.
- `type_ztd05.glb` is labelled `Free Standard`, with an explicit redistribution risk flag. Do not copy until terms explicitly permit this game's redistribution.
- `type_p3c.glb` and `type_himars.glb` have unclear provenance risk flags. Do not copy until original-author rights are confirmed.
- `type_cm11.glb` is derived from two source models and requires both original authors' attribution.

## Actual GLB inventory and technical metadata

Triangle/material/image counts below are copied from the source repository's own model manifest; they are not independently measured in Godot and do not prove visual fidelity. All candidate models report zero embedded animations in that manifest.

| File | Size | Triangles | Materials | Images | Upstream license claim | Review status |
|---|---:|---:|---:|---:|---|---|
| `type_052c.glb` | 1015 KB | 29413 | 8 | 7 | CC Attribution | upstream-game-asset |
| `type_052d.glb` | 356 KB | 11552 | 3 | 4 | 项目内部 | source/license recheck required |
| `type_054a.glb` | 965 KB | 29907 | 6 | 6 | CC Attribution | source URL missing |
| `type_071.glb` | 929 KB | 29451 | 13 | 12 | CC Attribution | source URL missing |
| `type_perry.glb` | 1275 KB | 29395 | 9 | 8 | CC Attribution | source URL missing |
| `type_056a.glb` | 166 KB | 1660 | 3 | 4 | 项目内部 | source/license recheck required |
| `type_903.glb` | 171 KB | 1976 | 3 | 4 | 项目内部 | source/license recheck required |
| `type_panshi.glb` | 171 KB | 1936 | 3 | 4 | 项目内部 | source/license recheck required |
| `type_tuochiang.glb` | 180 KB | 2336 | 3 | 4 | 项目内部 | source/license recheck required |
| `type_kidd.glb` | 182 KB | 2716 | 3 | 4 | 项目内部 | source/license recheck required |
| `type_075.glb` | 175 KB | 2216 | 6 | 2 | 项目内部 | source/license recheck required |
| `type_055.glb` | 280 KB | 33958 | 5 | 2 | CC Attribution | source/license recheck required |
| `type_j16.glb` | 1539 KB | 19262 | 16 | 34 | CC Attribution | source URL missing |
| `type_f16c.glb` | 1198 KB | 19263 | 10 | 24 | CC Attribution | source URL missing |
| `type_idf.glb` | 630 KB | 20120 | 7 | 6 | CC Attribution | source URL missing |
| `type_rafale.glb` | 680 KB | 18891 | 5 | 15 | CC Attribution | source URL missing |
| `type_e2d.glb` | 942 KB | 23079 | 4 | 13 | CC Attribution | source URL missing |
| `type_kj2000.glb` | 758 KB | 23299 | 8 | 7 | CC Attribution | upstream-game-asset |
| `type_z10.glb` | 882 KB | 22012 | 4 | 1 | CC Attribution | source URL missing |
| `type_mq9.glb` | 424 KB | 18868 | 1 | 1 | CC Attribution | source URL missing |
| `type_kj500.glb` | 759 KB | 23293 | 8 | 7 | CC Attribution | upstream-game-asset |
| `type_p3c.glb` | 240 KB | 23096 | 2 | 1 | CC Attribution | provenance-unclear |
| `type_ah64e.glb` | 1228 KB | 18029 | 6 | 9 | CC Attribution | source/license recheck required |
| `type_j20.glb` | 288 KB | 18885 | 1 | 0 | CC Attribution | source/license recheck required |
| `type_ztz99a.glb` | 333 KB | 12513 | 2 | 2 | CC Attribution | source URL missing |
| `type_m48a5.glb` | 179 KB | 9448 | 2 | 3 | CC Attribution | source URL missing |
| `type_ztd05.glb` | 121 KB | 8868 | 2 | 1 | Free Standard | sketchfab-free-standard-redistribution |
| `type_eq240.glb` | 438 KB | 8601 | 6 | 11 | CC Attribution | source URL missing |
| `type_ztq15.glb` | 333 KB | 12513 | 2 | 2 | CC Attribution | source URL missing |
| `type_hq16.glb` | 106 KB | 1172 | 5 | 1 | 项目内部 | source/license recheck required |
| `type_yj62.glb` | 97 KB | 1052 | 4 | 1 | 项目内部 | source/license recheck required |
| `type_m60a3.glb` | 197 KB | 9439 | 2 | 1 | CC Attribution | source/license recheck required |
| `type_cm11.glb` | 407 KB | 7093 | 2 | 3 | CC Attribution | 拼接件：两个 CC-BY 资产衍生，再分发时须同时署名两者 |
| `type_himars.glb` | 381 KB | 7472 | 6 | 4 | CC Attribution | provenance-unclear |

## Model quality gates before acceptance

Each GLB must pass all of these checks before it is considered a TIGER CITY asset:

1. Open/import in Godot 4.4.1; no parse/import errors and PackedScene load succeeds.
2. Inspect actual 3D geometry in a viewer/Godot: correct model identity, complete mesh, no missing parts, no flat billboard/image substitute, no broken normals/materials.
3. Verify dimensions, forward axis, pivot/origin, scale in metres, and bounding box against the real platform.
4. Verify textures are embedded/referenced correctly and are not missing; review PBR materials under game lighting.
5. Confirm model is unique and not a duplicate of one of the eight existing military GLBs.
6. Create a unique catalogue thumbnail and 3D preview from the imported model itself.
7. Run gameplay spawn/selection/movement or placement test, plus Android memory/performance review.
8. Preserve source URL, author, exact license, required attribution and proof in the project credits.

## Decision

**Recoverability:** 34/34 candidate GLB files exist in the source tree.

**Approved to redistribute now:** 0/34. The source repository's code license is TBD; its credits table is a claim, not independent proof of each asset's redistribution rights. No binary is copied until original source-page license and provenance are verified.

**First verification queue (not yet approved for download):** `type_055.glb`, `type_ah64e.glb`, `type_j20.glb`, and `type_m60a3.glb`. Each has a direct Sketchfab source URL in the source credits and no special provenance warning in the source manifest. The exact model page, author identity, license version, downloadable file terms, and redistribution permission still need independent confirmation.

**Hold / exclude:** `type_052c.glb`, `type_kj2000.glb`, `type_kj500.glb` (game-origin risk); `type_ztd05.glb` (Free Standard redistribution restriction); `type_p3c.glb` (provenance chain unclear); `type_himars.glb` (credited uploader says it is not their model); `type_cm11.glb` (derivative requires both source rights and attribution). Nine project-internal models remain on hold until the generator/source ownership and permission are documented. Remaining CC Attribution claims without direct source URLs need exact source-page recovery first.

**First queue now pinned:** `type_055.glb` (hrd4588), `type_ah64e.glb` (MirzaArrafiERV_45), `type_j20.glb` (miopass), and `type_m60a3.glb` (jonathanto99). Exact Sketchfab URLs, source GLB SHA-1 values and byte sizes are recorded in `MILITARY_MODEL_DOWNLOAD_QUEUE.md` and the manifest. Upstream credits claim CC Attribution, but do not state a license version. The current Sketchfab pages/download terms could not be independently retrieved in this environment; these four remain **not license-cleared**.

**Execution blocker:** the available GitHub connector does not download binary GLB blobs, and no general external-page browser is available in this execution path. No model was copied. Resume only after page/license evidence and a binary-capable download runner are available; do not infer redistribution rights from the upstream credits.

## Scope limitations

This phase inspected GitHub metadata, source tree and source credits/manifests. It did not download or visually inspect the binary GLBs, run Blender, run Godot, create screenshots, or execute Android builds. The source inventory count is 55 GLBs; do not use the obsolete 0-GLB statement from earlier draft revisions. Triangle and material figures are source-manifest claims only.