# Military Asset Acquisition Status — 2026-12-15

Branch: `feature/military-asset-gap-audit`
PR: #68 (open draft; main unchanged)
Purpose: evidence-based separation of models present, source leads, and missing model deliverables.

## Executive status

| Measure | Verified status |
|---|---:|
| Existing military GLBs present before this acquisition | 8 |
| New licensed military GLBs copied into TIGER CITY | 1 |
| Existing assets with fully rechecked provenance/licence in this audit | 0 confirmed (Military Post README contains a CC0 claim; independent recheck pending) |
| External named candidate files inventoried | 34 |
| Upstream 34 candidates cleared for redistribution into TIGER CITY | 0/34 |
| New independently sourced candidate with documented CC BY 4.0 evidence copied into branch | 1 (BAMEN infantry) |
| Upstream 34 candidate binaries acquired into TIGER CITY | 0/34 (all remain quarantined) |
| New original GLBs generated in this phase | 0 |
| Additional generic AoW3-benchmark deliverables originally mapped | 41 (29 units + 12 buildings/static defence) |
| Those deliverables now acquired as a real binary | 1 (Rifle Infantry base visual) |
| Still-missing unique model deliverables | 40 (28 units + 12 buildings/static defence) |
| BAMEN infantry source with asset-specific CC BY 4.0 evidence copied | 1; binary copied and source Git blob SHA matched |

## A. Present in TIGER CITY — preserve, do not duplicate

These are confirmed repository inventory entries, not a statement that licensing, Godot 4.4.1 import, visual review or gameplay integration is complete.

| # | Model | Repository path | Current evidence state |
|---:|---|---|---|
| 1 | Military Post | `assets/buildings/military_post/runtime/Military_Post.glb` | Present; README claims CC0 1.0; independent source/license recheck pending |
| 2 | M1A2 Abrams | `assets/models/military/vehicles/type_m1a2.glb` | Present; preserve; source/license and Godot checks pending |
| 3 | M109A6 Paladin | `assets/models/military/vehicles/type_m109a6.glb` | Present; preserve; source/license and Godot checks pending |
| 4 | M777 | `assets/models/military/vehicles/type_m777.glb` | Present; preserve; source/license and Godot checks pending |
| 5 | Patriot PAC-3 | `assets/models/military/vehicles/type_pac3.glb` | Present; preserve; source/license and Godot checks pending |
| 6 | HQ-9 | `assets/models/military/vehicles/type_hq9.glb` | Present; preserve; source/license and Godot checks pending |
| 7 | PHL03 | `assets/models/military/vehicles/type_phl03.glb` | Present; preserve; source/license and Godot checks pending |
| 8 | PLZ05 | `assets/models/military/vehicles/type_plz05.glb` | Present; preserve; source/license and Godot checks pending |

Eight text scene wrappers exist on the branch, but have not yet been proven to load in Godot 4.4.1. No real thumbnails or turntable previews have been rendered for the eight baseline assets; the new BAMEN asset also has no rendered preview yet.

## B. Acquired model with asset-specific license evidence

### Rifle Infantry base visual — acquired
- Model: **FREE [Military Soldier] RIGGED**
- Creator: **BAMEN**
- Source page: https://sketchfab.com/3d-models/free-military-soldier-rigged-e9c56308a67d4a3db62e914fafa4d198
- License claim recorded by an independent project: **CC BY 4.0**
- Evidence note: https://github.com/AetherRadar/operation-steel-tide/blob/d6a33b932e00fb9016dea407eca3f909aeaf2dcb/assets/models/bamen_military_soldier/LICENSE.md
- Attribution recorded there: “FREE [Military Soldier] RIGGED by BAMEN, licensed under CC BY 4.0.”
- Proposed mapping: baseline Rifle Infantry visual only.
- State: `acquired_with_asset_specific_CC_BY_4_0_record; Godot_import_and_visual_review_pending`.
- Target GLB: `assets/models/military/infantry/bamen_military_soldier.glb` (797,616 bytes).
- Target Git blob SHA-1: `da4e28cb97b77abaa3a683bd7224106c634ae0b9`; this exactly matches the source Git blob SHA-1 at the pinned revision.
- Dedicated scene: `scenes/military/infantry/bamen_military_soldier.tscn`.
- Attribution record: `assets/models/military/infantry/BAMEN_LICENSE.md`.
- Remaining: compute and record SHA-256 in the build environment; inspect the original source page independently; import in Godot 4.4.1; inspect rig/mesh/materials; generate a real thumbnail and turntable; integrate infantry animation/gameplay.
- It does not satisfy separate Anti-Tank Infantry, Recon Sniper, Combat Engineer or Field Medic deliverables.

### Four additional source-located candidates (from prior inventory)
| Candidate | Intended role | State |
|---|---|---|
| `type_055.glb` | Destroyer | Source URL located; exact license/version and redistribution not verified |
| `type_ah64e.glb` | Attack helicopter | Source URL located; source credits AH-64D, so identity mismatch must be resolved; license not verified |
| `type_j20.glb` | Fighter | Source URL located; exact license/version and redistribution not verified |
| `type_m60a3.glb` | Main battle tank | Source URL located; exact license/version and redistribution not verified |

These four remain leads only. No binary is approved for copying.

## C. External candidates not acquired — 34 names

All were inventoried in the pinned upstream repository, not in TIGER CITY's accepted asset inventory. No candidate is currently cleared for redistribution.

**Naval (12):** `type_052c`, `type_052d`, `type_054a`, `type_071`, `type_perry`, `type_056a`, `type_903`, `type_panshi`, `type_tuochiang`, `type_kidd`, `type_075`, `type_055`.

**Air (12):** `type_j16`, `type_f16c`, `type_idf`, `type_rafale`, `type_e2d`, `type_kj2000`, `type_z10`, `type_mq9`, `type_kj500`, `type_p3c`, `type_ah64e`, `type_j20`.

**Ground/support (10):** `type_ztz99a`, `type_m48a5`, `type_ztd05`, `type_eq240`, `type_ztq15`, `type_hq16`, `type_yj62`, `type_m60a3`, `type_cm11`, `type_himars`.

Risk decisions retained in the acquisition ledger: upstream-game risk for `type_052c`, `type_kj2000`, `type_kj500`; Free Standard redistribution restriction for `type_ztd05`; unclear provenance for `type_p3c`; uploader disclaims ownership for `type_himars`; derivative-rights issue for `type_cm11`; and multiple candidates with missing source URLs or unsupported project-internal ownership claims.

## D. Model deliverables — Art of War 3 capability benchmark

Originally 41 unique deliverables were mapped. One Rifle Infantry base model is now acquired; **40 unique model deliverables remain missing**. The benchmark names below are TIGER CITY generic roles, not an official/exhaustive Art of War 3 roster claim.

These are TIGER CITY generic RTS roles, not official/exhaustive Art of War 3 roster claims and not permission to copy Art of War 3 assets.

### Infantry (5 roles total)
- **Rifle Infantry:** acquired as a base visual from BAMEN; Godot import/visual/animation/gameplay gates remain pending.
- Still missing: Anti-Tank Infantry, Recon Sniper, Combat Engineer, Field Medic.

### Ground and support vehicles (11)
1. Scout Buggy
2. Infantry Fighting Vehicle (IFV)
3. Armoured Personnel Carrier (APC)
4. Light Tank
5. Main Battle Tank Variant (distinct team silhouette)
6. Mobile Rocket Artillery (distinct from existing PHL03)
7. Armoured Fuel Carrier
8. Armoured Repair & Recovery Vehicle
9. Mobile Command Vehicle
10. Tactical Radar Vehicle
11. Self-Propelled Anti-Air Vehicle (SPAA)

### Air (6)
1. Attack Helicopter
2. Transport Helicopter
3. Multirole Fighter
4. Ground-Attack Aircraft
5. Reconnaissance UAV
6. Bomber

### Naval (7)
1. Coastal Patrol Craft
2. Missile Corvette
3. Frigate
4. Destroyer
5. Submarine
6. Landing Craft
7. Fleet Supply Ship

### RTS buildings and static defence (12)
1. RTS Headquarters
2. Barracks
3. Vehicle Factory
4. Artillery Workshop
5. Airfield & Hangar
6. Shipyard & Dry Dock
7. Radar Station
8. Air-Defence Battery
9. Logistics Depot
10. Training Facility
11. Coastal Defence Battery
12. Defensive Turret

**Total: 40 distinct missing deliverables remain** (28 units + 12 buildings/static defence). Rifle Infantry is acquired but not yet validated/integrated. Existing Military Post is not the RTS Headquarters. Existing M1A2/artillery/air-defence assets are not duplicated in this gap count.

## E. Execution sequence and acceptance gates

1. **Mapping freeze:** stable asset ID, exact unique model identity, role, team/faction, producer, canonical GLB path, PackedScene path, thumbnail path, preview path, animation/rig requirements.
2. **Rights review:** original creator page, exact license/version, commercial use, modification and redistribution in packaged game; attribution and restrictions. No upstream-game extracts or unclear derivatives.
3. **Acquisition/manifestation:** download only approved sources or create original models. Keep acquisition logs and SHA-256. Paid generation requires explicit budget approval; none has been authorized.
4. **Preparation:** inspect GLB container, buffers, textures, geometry, normals, materials, scale, pivot, forward axis, bounds, collision and LOD.
5. **Scene and previews:** one unique PackedScene and actual rendered thumbnail/turntable per asset; update registry and provenance.
6. **Godot 4.4.1:** batch import, load scenes, run geometry/material checks and capture screenshots. Retry failed batches only.
7. **Gameplay:** producer queues, prerequisites, ownership, selection, movement, combat, abilities, transport, repair, resupply, building placement and save/load tests.
8. **Android:** optimize and validate landscape export, memory, frame time and large battles on target devices.

## F. Current action decision

Start with the BAMEN infantry lead as a rights-review candidate, not as an acquired asset. In parallel continue lawful sourcing for IFV/APC/scout and missing RTS buildings. Keep the 34 upstream candidates quarantined until each individual license gate passes. Do not begin Godot 4.4.1 asset validation for missing models before actual binaries and their scene/preview preparation exist.

One BAMEN infantry GLB was copied from the pinned source revision with its CC BY 4.0 attribution record. No other candidate binary was acquired. No paid generation job was submitted.


## Additional infantry candidate acquired — Quaternius Female Field Operator

- Creator: Quaternius (@Quaternius).
- Pack: Ultimate Modular Women; source page: https://quaternius.com/packs/ultimatemodularwomen.html
- License: CC0 1.0 Universal, as documented in the pinned upstream asset-specific record.
- License evidence: https://github.com/AetherRadar/operation-steel-tide/blob/d6a33b932e00fb9016dea407eca3f909aeaf2dcb/assets/models/quaternius_female_operator/LICENSE.md
- Pinned upstream revision: AetherRadar/operation-steel-tide@d6a33b932e00fb9016dea407eca3f909aeaf2dcb.
- Upstream file: assets/models/quaternius_female_operator/quaternius_female_operator.glb.
- Target file: assets/models/military/candidates/quaternius_female_operator.glb.
- Source and target Git blob SHA-1: aa15077523efb88115b5390ce9d415b26355ed9a (byte-identical Git object).
- GLB signature prefix: Z2xURgIAAAC8, decoding to glTF binary magic; this is a header check, not a full parser/import test.
- Upstream record describes 25 locomotion/combat/incapacitation/revive actions.
- Assessment: useful as a second infantry visual candidate with animation potential; stylized Quaternius aesthetics may not meet TIGER CITY realism target. Kept under candidates/, not promoted to a production scene.
- Pending: visual inspection, Godot 4.4.1 import, animation inventory, scale/rig checks and final style decision. No specialist role is credited.
