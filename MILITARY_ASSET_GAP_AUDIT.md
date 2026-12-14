# Military Asset Gap Audit

**Repository:** `maximoinyasi486-bit/TIGER-CITY-3D-ANDROID`  
**Baseline:** `main` at `388cdb64fc8fb3e56b555531d07d27f2af9685d2`  
**Audit branch:** `feature/military-asset-gap-audit`  
**Scope:** Recursive repository tree, GLB inventory, military catalogue, RTS simulation, military mode notes, upstream credits, and existing visual/deployment audit scripts.

## Executive result

- Repository tree inventory: **140 GLB files**.
- Military GLBs identified by the repository paths and military catalogue: **8** (one base plus seven vehicle models).
- Upstream credit table: **41 named vehicle GLBs**; seven are present and **34 are absent** from the current GLB filename inventory.
- No additional military-named GLB, FBX, glTF, OBJ, Blender, or archive asset was identified in the inspected repository tree.
- This is a **repository inventory**, not a Godot runtime pass. A filename existing does not prove successful import, correct geometry, visual quality, or gameplay integration.

## 1. Existing military assets — do not download duplicates

| Asset | Repository role | Current classification |
|---|---|---|
| `Military_Post.glb` | Military base/post | Present; catalogue entry |
| `type_m1a2.glb` | Main battle tank | Present; catalogue/deployment mapping |
| `type_m109a6.glb` | Self-propelled artillery | Present; catalogue/deployment mapping |
| `type_m777.glb` | Towed artillery | Present; catalogue/deployment mapping |
| `type_pac3.glb` | Air-defence system | Present; catalogue/deployment mapping |
| `type_hq9.glb` | Air-defence system | Present; catalogue/deployment mapping |
| `type_phl03.glb` | Rocket artillery | Present; catalogue/deployment mapping |
| `type_plz05.glb` | Self-propelled artillery | Present; catalogue/deployment mapping |

The catalogue visual audit expects eight distinct previews. Deployment audit covers seven vehicles, and the post-placement audit checks the base with its parked M1A2. These scripts are available in the repository; this audit did not execute them.

## 2. Upstream vehicle models absent from the current GLB inventory

These 34 filenames are present in `assets/models/military/vehicles/UPSTREAM-CREDITS.md` but were not found in the current recursive GLB inventory. Treat them as **candidate acquisition/recovery targets**, not guaranteed downloadable assets or approved licenses.

### Naval candidates (12)

- `type_052c.glb`
- `type_052d.glb`
- `type_054a.glb`
- `type_071.glb`
- `type_perry.glb`
- `type_056a.glb`
- `type_903.glb`
- `type_panshi.glb`
- `type_tuochiang.glb`
- `type_kidd.glb`
- `type_075.glb`
- `type_055.glb`

### Air candidates (12)

- `type_j16.glb`
- `type_f16c.glb`
- `type_idf.glb`
- `type_rafale.glb`
- `type_e2d.glb`
- `type_kj2000.glb`
- `type_z10.glb`
- `type_mq9.glb`
- `type_kj500.glb`
- `type_p3c.glb`
- `type_ah64e.glb`
- `type_j20.glb`

### Ground/support candidates (10)

- `type_ztz99a.glb`
- `type_m48a5.glb`
- `type_ztd05.glb`
- `type_eq240.glb`
- `type_ztq15.glb`
- `type_hq16.glb`
- `type_yj62.glb`
- `type_m60a3.glb`
- `type_cm11.glb`
- `type_himars.glb`

**Important reconciliation:** the upstream credit document is historical provenance information, not proof that all listed files are currently present or licensed for redistribution. Before acquiring any candidate, verify source URL, author, license, attribution obligations, file integrity, and suitability for commercial/game distribution. Prefer assets already in the repository and never overwrite the seven existing vehicle models.

## 3. Additional unit gaps not represented by the upstream filename list

The following are gameplay requirements inferred from the target RTS feature set. The repository inventory did not identify dedicated mapped 3D assets for these roles. They require a dedicated asset search and visual review before acquisition.

| Group | Required distinct visual roles |
|---|---|
| Infantry | Rifle infantry, anti-tank infantry, sniper/recon, engineer, medic |
| Ground reconnaissance | Scout vehicle, reconnaissance drone |
| Mechanized | IFV, APC |
| Logistics/support | Cargo/supply truck, fuel truck, repair/recovery vehicle, mobile command vehicle |
| Air | Transport helicopter, fighter, attack helicopter, reconnaissance UAV |
| Naval | Patrol boat, submarine, landing craft/ship |
| Defence | Radar vehicle/station, defensive turret, coastal-defence launcher |

Do not count a generic vehicle or an RTS simulation enum as a finished visual asset. Infantry need rigged/skinned models and animation sets; vehicles need correct scale, pivots, collision proxies and LOD strategy.

## 4. Missing military buildings / facilities

The existing Military Post does not replace a complete RTS production and command chain. Create separate building assets/scenes for:

1. Headquarters / command centre — unlocks command tiers and match progression.
2. Barracks — infantry production and training.
3. Vehicle factory — tanks, IFVs, APCs and support vehicles.
4. Artillery workshop — artillery and rocket systems.
5. Airfield and hangar — aircraft and helicopter production/parking.
6. Shipyard / naval dock — naval production, requiring valid coastal access.
7. Radar / intelligence station — reconnaissance and map visibility.
8. Air-defence site / turret — defensive coverage.
9. Repair and logistics depot — repair, rearm and supply.
10. Training facility — unit experience and upgrades.

Each building needs its own GLB/scene, unique thumbnail, preview, footprint, placement constraints, construction cost/time, prerequisites, upgrade path and runtime test. Some defensive systems may be deployable units rather than buildings; the game design must explicitly choose one representation to avoid duplicates.

## 5. RTS code and integration gap

The current `scripts/military_rts_simulation.gd` defines six simulation unit classes: `infantry`, `scout_vehicle`, `tank`, `artillery`, `fighter`, and `patrol_boat`. The regression test exercises production, movement, attack, damage/death and victory in the simulation.

The existing `MILITARY_RTS_MODE.md` describes the simulation as a standalone foundation without full scene/UI integration. Therefore the following remain separate work items:

- 3D UnitView scene and model binding for every unit class.
- Selection, multi-selection, command feedback and contextual command UI.
- Grid/navmesh pathfinding, obstacle avoidance and formation movement.
- Combat presentation, target acquisition, range, cooldown, health and destruction states.
- Production queues, prerequisites, resource costs, rally points and population/supply limits.
- Team ownership, enemy AI, skirmish rules, victory/defeat and mission objectives.
- Radar, minimap, fog of war and reconnaissance.
- Save/load, deterministic simulation and offline Android performance.
- Camera controls and touch-first RTS interaction in landscape mode.

## 6. Recommended implementation order

### Phase A — Asset pipeline and verified roster
- Keep the eight existing GLBs unchanged.
- Produce a machine-readable manifest with unique asset IDs, role, source, license, import path, scene path, thumbnail, preview and verification state.
- Acquire only high-priority missing models with explicit license evidence.
- Import in resumable batches; retry failed assets only.
- Run model integrity checks, unique-preview checks, mesh/bounds checks and runtime load checks.

### Phase B — Minimum playable ground RTS
- Infantry (one rigged model plus animation set), scout vehicle, IFV/APC, logistics truck.
- Headquarters, barracks, vehicle factory, repair/logistics depot and radar.
- Connect production to 3D units, selection, movement, attack, health and enemy AI.

### Phase C — Air and naval warfare
- Fighter, attack/transport helicopter, reconnaissance drone.
- Patrol boat, frigate/destroyer and landing craft/ship.
- Airfield, hangar and shipyard; verify coastal spawning and water navigation.

### Phase D — Complete RTS systems
- Production/economy, upgrades, formations, pathfinding, fog of war, minimap, missions, save/load, enemy AI and Android touch UI.

## 7. Acceptance criteria — no false completion

An asset is **not done** until all applicable checks pass:

- Source and license recorded and reviewed.
- File exists, is non-empty, imports in the pinned Godot version and loads as a PackedScene.
- Mesh count and bounds are valid; scale, pivot and orientation are reviewed.
- Correct role and unique asset ID; no accidental reuse of another unit's model.
- Unique catalogue thumbnail and 3D preview captured.
- Scene can spawn and despawn through normal gameplay flow.
- Collision/selection/placement and movement tests pass where relevant.
- Android performance and memory impact measured for representative scenes.
- Evidence (logs and screenshots) attached to the PR.

## Audit limitations

This pass inspected the GitHub repository tree and selected military catalogue, RTS, credit, documentation and audit files. It did not download every GLB for visual inspection, run Godot 4.4.1, verify external upstream URLs/licenses, or execute CI. The 34 missing filenames are derived from the upstream credits table and the current tree comparison; they should not be treated as a guarantee that those exact files can be recovered.
