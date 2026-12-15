# PR #64 — Root-cause investigation and validation report

Branch: `feature/unique-model-per-building-76`
Baseline commit for this investigation: `912a8399401c5ee814c5d74683d49816ad241f60`
Engine used for the local runs recorded below: **Godot 4.7.2.stable** (sandbox is ARM64; the project's 4.4.1 Linux binary is x86_64 and cannot execute here)
Renderer used for local rendering runs: **GL Compatibility / OpenGL3 under Xvfb, `LIBGL_ALWAYS_SOFTWARE=1`**

> Status vocabulary used below: **verified** (fresh execution evidence), **implemented** (code written, not yet verified on the target engine), **pending** (requires the Godot 4.4.1 GitHub Actions run), **not reproduced**.

## 1. Port enhancer — `Cannot convert argument 1 from Object to Object`

### Root cause

`scripts/port_visual_enhancer.gd` is an autoload that connects to `SceneTree.node_added`:

```gdscript
func _on_node_added(node: Node) -> void:
	if node is Node3D:
		call_deferred("_try_enhance_port", node)
```

`node_added` delivers a `Node`, and `call_deferred()` transports arguments as `Variant`. When the receiving method declares a concrete typed parameter (`candidate: Node3D`), Godot must convert the deferred `Variant` argument into that typed parameter at call time. The conversion happens on the argument's **declared** type (`Node`/`Object`) rather than its runtime class, which is what produced the `Cannot convert argument 1 from Object to Object` runtime error inside `_try_enhance_port`.

The fix present at `912a839` keeps the deferred boundary untyped (`candidate: Variant`) and validates before casting:

```gdscript
if not is_instance_valid(candidate) or not candidate is Node3D:
	return
var port_root := candidate as Node3D
```

That is the correct shape: the callback's boundary type must match what `call_deferred` actually transports, and the cast must be guarded.

### Additional defect found in this pass

Two lifecycle gaps remained after that fix:

1. A deferred callback can run after the node left the tree or was queued for deletion. Processing it then generates geometry into a detached/freed node.
2. Idempotence was tracked in a `_enhanced_nodes` dictionary keyed by `get_instance_id()`. Instance IDs are recycled after a node is freed, so a stale entry can suppress enhancement of a later, unrelated facility.

Both are now handled in `scripts/port_visual_enhancer.gd`: `_try_enhance_port()` rejects nodes that are not `is_inside_tree()` or are `is_queued_for_deletion()`, and `build_port_facility()` keys idempotence on node-owned metadata (`port_visual_upgrade`) that is destroyed with its node.

**Status:** root cause verified by code and by the regression tests below; error string absent from all fresh local logs.

## 2. Catalogue renderer — `ERROR: Parameter "material" is null.`

### What the source audit proves

`scripts/tests/audit_source_surface_materials.gd` (added in this pass) instantiates every model referenced by `ACQUIRED_CATALOGUE_MODELS`, `ShipCatalog` and `CITY_ASSET_SCENES`, walks every `MeshInstance3D` and inspects `mesh.surface_get_material()` **before** any enhancement runs.

Fresh local result (Godot 4.7.2, headless):

```
SOURCE_MATERIAL_AUDIT_SCENES=62
SOURCE_MATERIAL_AUDIT_MESH_INSTANCES=2139
SOURCE_MATERIAL_AUDIT_SURFACES=2676
SOURCE_MATERIAL_AUDIT_NULL_SURFACES=0
SOURCE_MATERIAL_AUDIT_UNRESOLVED_PATHS=7
```

**No imported surface in the current asset set lacks an authored material.** The premise recorded in commit `b51464a` ("Some imported GLB surfaces legitimately omit a material") is therefore *not supported* by the current assets, and that comment has been corrected in `scripts/main.gd`.

### The structural gap that was closed

`_show_asset_preview()` — the path used when the player selects a catalogue entry — instantiates the GLB and adds it straight into the `SubViewport`:

```gdscript
var packed := load(asset_path) as PackedScene
if packed:
	asset = packed.instantiate() as Node3D
...
asset.name = "PreviewModel"
preview_root.add_child(asset)
```

Every other catalogue path (`_build_progression_building` → `_build_catalogue_building`) calls `_enhance_model_materials()` first. The direct preview path did not, so any surface without a material entered the render tree unguarded — the only path where a null surface could reach the GLES3 material dependency callbacks.

Fixed in `scripts/main.gd`: `_enhance_model_materials(asset)` is now applied to directly loaded previews before they enter the SubViewport.

`_enhance_model_materials()` itself was verified to be surface-local and non-destructive:

- A null surface gets a neutral `StandardMaterial3D` via `set_surface_override_material()`, so the shared imported mesh is untouched and a second instance sharing that mesh stays unaffected (asserted in `test_building_catalog.gd`).
- Authored `StandardMaterial3D` resources are duplicated before tuning; albedo textures and in-range metallic/roughness values are preserved (asserted).

**Status:** the guard and the per-instance behaviour are verified locally. The exact original null-material error was **not reproduced** in this environment, so this section does not claim a proven single originating surface.

## 3. Files changed

| File | Change |
| --- | --- |
| `scripts/port_visual_enhancer.gd` | Reject detached/queued nodes before processing; node-owned idempotence metadata replacing the instance-ID registry. |
| `scripts/tests/test_port_visual_enhancer.gd` | Deferred-callback regression covering non-port `Node` candidates, detached nodes, queued-for-deletion nodes, the real `node_added` path, repeat delivery and stale-ID reuse; facility geometry assertions preserved and extended with a direct idempotence check. |
| `scripts/main.gd` | Directly loaded selected previews run `_enhance_model_materials()` before entering the SubViewport; corrected fallback comment. |
| `scripts/tests/test_building_catalog.gd` | New surface-material tests (fallback locality, authored PBR/texture preservation), a direct selected-GLB preview test that renders a real SubViewport frame, and richer null-material diagnostics. |
| `scripts/tests/audit_source_surface_materials.gd` | New diagnostic: every referenced GLB surface checked for an authored material before enhancement. |
| `.github/workflows/game-validation.yml` | Port test now fails on the original conversion error; catalogue and thumbnail steps fail on `Parameter "material" is null`; new source-surface material gate. |

No changes to `main`, no asset replacement, no weakened assertions, no disabled renderer checks.

## 4. Test results

### Verified locally (Godot 4.7.2, indicative only)

| Check | Command | Result |
| --- | --- | --- |
| Port enhancer regression | `godot --headless --path . --script res://scripts/tests/test_port_visual_enhancer.gd` | `PORT VISUAL ENHANCER TESTS PASSED`, exit 0 |
| Catalogue + material tests | `xvfb-run godot --rendering-method gl_compatibility --rendering-driver opengl3 --path . --script res://scripts/tests/test_building_catalog.gd` | `NULL_SURFACE_MATERIAL_AUDIT=PASS surfaces=5673 instance_fallbacks=0`, `BUILDING CATALOG AND FLAT TERRAIN TESTS PASSED`, exit 0 |
| 77 catalogue previews (real SubViewport render) | `xvfb-run … --script res://scripts/building_catalog_thumbnail_audit.gd` | `BUILDING_CATALOGUE_THUMBNAILS_RENDERED=77`, montage written (404 KB), exit 0 |
| Seaport facility render | `xvfb-run … --script res://scripts/port_visual_audit_capture.gd` | `VISUAL_AUDIT_PORT_IMAGE=/tmp/tiger-city-visual-audit-port-facilities.png HARBOR_MESHES=202`, 0 null-material errors |
| Source surface audit | `godot --headless --path . --script res://scripts/tests/audit_source_surface_materials.gd` | 2 676 surfaces, 0 without a material |

### Pending — Godot 4.4.1 GitHub Actions

Required on the target engine and still outstanding at the time of writing: full `Godot gameplay validation` workflow (import, all regressions, 77-thumbnail render, dashboard/military/port/ship visual audits) and `Godot 4.4 Android build`.

## 5. Known unresolved issues

1. **Seven referenced maritime GLBs do not exist** on this branch, so the audit reports them as unresolved paths:
   `oil_tanker.glb`, `cruise_ship.glb`, `passenger_ferry.glb`, `bulk_carrier.glb`, `fishing_trawler.glb`, `tugboat.glb`, `luxury_yacht.glb` (all under `assets/models/maritime/`). Their `ShipCatalog` entries therefore cannot render. Pre-existing; not introduced here.
2. **The original `Parameter "material" is null` error was not reproduced** in this environment, so its single originating surface is unproven; only the unguarded direct-preview path is closed and the invariant is now gated in CI.
3. **Godot 4.4.1 validation is pending.** No PASS claim is made for the target engine, Android export, or CI until the workflow above runs on this commit.
4. A relocated `git worktree` copy of this project cannot load imported GLBs (`ResourceLoader.exists()` false), so it is not a valid baseline for before/after comparisons; the earlier baseline comparison attempt was discarded for that reason.
