# Military Asset Acquisition & Replacement Execution Ledger

Branch: feature/military-asset-gap-audit
Main branch: protected; no changes made.
Phase: acquisition and preparation before Godot validation.
Pinned upstream inventory: lizilong1993/shenji_agent@2315ee3d91ed88e74f59c3baf8471f807a1b2ab2.

## 1. Mandatory acquisition gate

A model may enter assets/models/military only when its evidence bundle contains: original creator/source page and exact asset identity; creator/rights-holder attribution; exact license name and version; explicit permission for commercial game use, modification, redistribution inside a packaged game and downloadable source file; required attribution and restrictions; original file SHA-256, byte size and source URL; and no upstream-game extraction, unclear ownership, unauthorized derivative or uploader disclaimer.

If any condition is unknown, state is blocked_license_review; do not download/copy. A repository code license, credits table, filename or GLB metadata does not grant rights to assets.

## 2. Existing assets — preserve and prepare

| Asset ID | Canonical model | Action | Target scene |
|---|---|---|---|
| military_post | assets/buildings/military_post/runtime/Military_Post.glb | Preserve | scenes/military/buildings/military_post.tscn |
| m1a2_abrams | assets/models/military/vehicles/type_m1a2.glb | Preserve | scenes/military/units/m1a2_abrams.tscn |
| m109a6_paladin | assets/models/military/vehicles/type_m109a6.glb | Preserve | scenes/military/units/m109a6_paladin.tscn |
| m777 | assets/models/military/vehicles/type_m777.glb | Preserve | scenes/military/units/m777.tscn |
| patriot_pac3 | assets/models/military/vehicles/type_pac3.glb | Preserve | scenes/military/units/patriot_pac3.tscn |
| hq9 | assets/models/military/vehicles/type_hq9.glb | Preserve | scenes/military/units/hq9.tscn |
| phl03 | assets/models/military/vehicles/type_phl03.glb | Preserve | scenes/military/units/phl03.tscn |
| plz05 | assets/models/military/vehicles/type_plz05.glb | Preserve | scenes/military/units/plz05.tscn |

The scene paths are targets, not claims that those scenes already exist.

## 3. Candidate disposition and legal replacement strategy

| Group | Candidates | Decision | Replacement route |
|---|---|---|---|
| Naval game-origin risk | type_052c, type_kj2000, type_kj500 | Exclude source binaries | Original naval/AEW models with explicit CC0/CC BY 4.0 or original commissioned/generated assets |
| Naval unverified CC claims | type_054a, type_071, type_perry | Hold; source URL/license version missing | Verify original creator pages or replace with independently licensed frigate/landing-ship models |
| Naval internal claims | type_052d, type_056a, type_903, type_panshi, type_tuochiang, type_kidd, type_075 | Hold; project-internal claim is not proof | Require source project, generator commit, ownership declaration and asset-specific permission; otherwise rebuild original |
| Naval direct source | type_055 | First review candidate; not cleared | Verify Sketchfab creator, exact license/version and download/redistribution terms |
| Air unverified CC claims | type_j16, type_f16c, type_idf, type_rafale, type_e2d, type_z10, type_mq9 | Hold | Recover original source pages and verify exact licenses; replace unverifiable assets |
| Air game-origin risk | type_kj2000, type_kj500 | Exclude source binaries | Original airborne early-warning model, not extracted game content |
| Air direct source | type_ah64e, type_j20 | First review candidates; not cleared | Verify page and variant identity; source credits say AH-64D for the Apache candidate, so correct identity before acceptance |
| Air unclear provenance | type_p3c | Block | Require full provenance chain or replace |
| Ground unverified CC claims | type_ztz99a, type_m48a5, type_eq240, type_ztq15 | Hold | Verify source page/license and exact identity; check approximation errors |
| Ground restricted redistribution | type_ztd05 | Exclude under current Free Standard terms | Find another model with explicit redistribution rights or create original amphibious vehicle |
| Ground internal claims | type_hq16, type_yj62 | Hold | Require generator/source provenance and ownership proof; otherwise original replacement |
| Ground direct source | type_m60a3 | First review candidate; not cleared | Verify creator, exact license/version and redistribution terms |
| Ground derivative | type_cm11 | Block pending rights to both source models | Verify both hull/turret rights and derivative permission, or create an original model |
| Ground uploader disclaims ownership | type_himars | Exclude | Find independently licensed launcher or create original model |

First review queue: type_055, type_ah64e, type_j20, type_m60a3. These are source-located only; this does not authorize copying.

## 4. Additional missing models

Distinct visual deliverables still required: rifle infantry, anti-tank infantry, sniper/recon, engineer, medic (rigged and animated); scout vehicle, IFV, APC, fuel truck, repair/recovery vehicle, mobile command vehicle; reconnaissance drone and transport helicopter; patrol boat, submarine, landing craft; radar vehicle/station, defensive turret, coastal launcher; and ten separate RTS production/support buildings: HQ, barracks, vehicle factory, artillery workshop, airfield/hangar, shipyard/dock, radar station, air-defence site, logistics depot and training facility.

Every deliverable needs its own source model, stable asset ID, PackedScene, thumbnail and preview. Do not satisfy missing roles by reusing unrelated vehicle meshes.

## 5. Canonical target layout

assets/models/military/ground/{tanks,artillery,air_defence,infantry,logistics}
assets/models/military/air/{fighters,helicopters,uav,awacs}
assets/models/military/naval/{destroyers,frigates,patrol,amphibious}
assets/models/military/buildings/{headquarters,barracks,factories,airfield,shipyard,radar,logistics}
assets/models/military/previews/{thumbnails,turntables}
scenes/military/{units,buildings,previews}
data/military/military_asset_registry.json
data/military/provenance/<asset_id>.json

Keep current canonical paths unchanged until a deliberate migration is implemented. Never duplicate or overwrite the eight existing GLBs.

## 6. Preparation checklist per accepted model

1. Save source/license evidence under data/military/provenance/<asset_id>.json.
2. Verify SHA-256, GLB container, buffers and image dependencies.
3. Confirm model identity and uniqueness.
4. Inspect geometry, mesh count, normals, materials and texture references in a 3D-capable viewer.
5. Normalize metres, pivot, forward axis and bounding dimensions without distorting proportions.
6. Create a PackedScene with stable root, visual mesh, gameplay collision and selection bounds.
7. Generate a unique thumbnail and turntable preview from the actual model.
8. Register exact path, role, domain, source, license, hashes and preview paths.
9. Bind the scene to the correct RTS definition; no generic model fallback.
10. Keep Godot/Android validation pending until the accepted asset batch is prepared.

## 7. Honest execution status

The connected GitHub capability can read/write text and repository metadata, but it does not provide a binary GLB download/upload path in this execution. The upstream inventory also does not provide independent license evidence. Therefore this phase can establish the acquisition ledger and mapping, but cannot truthfully claim candidate binaries have been acquired, replacements built, or PackedScenes/previews generated.

- Existing models preserved: 8/8.
- Upstream candidate names inventoried: 34/34.
- Candidate models independently license-cleared: 0/34.
- Candidate binaries copied from this upstream source into TIGER CITY: 0/34.
- New original replacement binaries created in this phase: 0.
- New PackedScenes/previews generated in this phase: 0.
- Godot/Android validation: intentionally not started.

Do not begin Godot validation until the binary acquisition/preparation checklist is complete for the accepted batch. Do not mark this ledger as proof that the models are ready.

## 8. Follow-up work recorded after the initial ledger

- Created eight reusable Godot text scene wrappers on this feature branch: seven vehicle scenes and one Military Post scene. They reference the existing GLB paths and do not duplicate or modify the source binaries.
- Added `data/military/military_asset_registry.json` to record model paths, scene paths, roles and explicit pending states.
- These are scene wrappers only. They have not yet been opened/imported in Godot 4.4.1; no successful PackedScene load is claimed.
- No rendered thumbnails or turntable previews have been generated. Registry thumbnail paths remain null intentionally.
- Candidate models independently license-cleared remain 0/34; no candidate binary has been copied or generated.
- A text-to-3D generation route was identified (`fal-ai/hyper3d/rodin/v2.5/text-to-3d`) for original replacement assets. No generation job was submitted and no credits were spent because the generation service may incur charges and no spending budget/approval was supplied.


## 9. Live generator free-use check (2026-12-15)

A read-only check was made against the connected fal account's free-generation availability before choosing whether to generate replacements.

- Availability response: `status: unavailable`, `free_use: limited`, `free_models: []`.
- This means no free model was positively listed for this account at the time of the check. It does not prove that no free offer can ever become available.
- The live text-to-3D routing check found mesh-output-capable candidates, but free-use eligibility was unknown; it did not authorize a paid submission.
- No generation request was submitted, no credits were spent, and no generated GLB exists from this check.
- Paid generation remains gated on explicit user approval and a confirmed per-model/batch estimate. Prefer independent CC0/CC BY 4.0 sources or original free assets while the gate is closed.

Current acquisition decision: continue free/license-clear sourcing and provenance verification; do not run a paid generator yet.


## 10. Additional infantry source located (2026-12-15)

A GitHub code search located a separate project that documents a military soldier mesh and its upstream license evidence:

- Candidate: BAMEN "FREE [Military Soldier] RIGGED", creator handle `bamenwo05`.
- Original source page: https://sketchfab.com/3d-models/free-military-soldier-rigged-e9c56308a67d4a3db62e914fafa4d198
- Claimed license: Creative Commons Attribution 4.0 International (CC BY 4.0).
- License evidence document found: https://github.com/AetherRadar/operation-steel-tide/blob/d6a33b932e00fb9016dea407eca3f909aeaf2dcb/assets/models/bamen_military_soldier/LICENSE.md
- That document records an original FBX SHA-256 and a source archive SHA-256, plus the required attribution text. It also states that the original FBX is retained by that project and that its animated derivative combines Quaternius CC0 animation clips.
- Candidate gameplay role: baseline rigged infantry visual only; it does not satisfy the distinct anti-tank, sniper/recon, engineer or medic models.

Disposition: `source_located_license_evidence_pending_independent_review`. This is a promising lead, not yet accepted into TIGER CITY. Before copying any binary, independently verify the Sketchfab source page and license, confirm the precise model variant and rig/animation quality, obtain the original source file through a permitted route, hash the received file, and inspect it in a 3D viewer. The third-party project's license note is evidence to investigate, not a substitute for TIGER CITY's own source and binary verification.

No binary was downloaded or copied, and no generator job was submitted.
