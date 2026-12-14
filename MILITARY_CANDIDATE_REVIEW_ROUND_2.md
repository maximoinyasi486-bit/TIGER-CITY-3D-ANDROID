# Military Candidate Review — Round 2

Date: 2026-12-15
Branch: `feature/military-asset-gap-audit`
PR: #68
Pinned upstream inventory: `lizilong1993/shenji_agent@2315ee3d91ed88e74f59c3baf8471f807a1b2ab2`

## 1. Registry conflict fixed

The prior `data/military/military_asset_registry.json` listed `type_m60a3` in both:
- `pending_candidates.source_located_not_license_cleared`, and
- `pending_candidates.blocked_or_hold`.

This was a contradictory, duplicate state. The registry has now been corrected in commit `a2a74341557e0e36605c58c18532df88ab2c7dc3`:
- Source-located, not license-cleared: `type_055`, `type_ah64e`, `type_j20`, `type_m60a3` (4).
- Blocked/hold: the other 30 names (30).
- The two lists are mutually exclusive. M60A3 is **not** approved; it is only in the first review queue.

The eight baseline military GLBs and the two already copied infantry candidate GLBs remain untouched.

## 2. Four source-located candidates — evidence review

The pinned upstream `CREDITS.md`, `licenses.json`, and `manifest.json` were inspected at the commit above. They record the following source and license claims. These are upstream declarations, not independent verification of the live Sketchfab pages or the legal rights of the uploader.

| Candidate | Credited creator | Source page | Upstream license claim | SHA-256 (upstream manifest) | Size | Mesh metadata | Decision |
|---|---|---|---|---|---:|---|---|
| Type 055 destroyer | hrd4588 | https://sketchfab.com/models/f0a96b2475da407eb6ea2b430ba9ea85 | CC Attribution (version not stated) | `80ae593bc5e147ab1d52b7b80ff14d3ff272052feadbb48e8556f0c2e31b777c` | 286,796 B | 33,958 tris; 5 materials; 2 images; 0 animations | Hold for live rights review and visual review; upstream bbox width 26.3 m vs reference 20 m needs inspection |
| Apache helicopter | MirzaArrafiERV_45 | https://sketchfab.com/models/c3b58008c46b45048fdd7dd283a3c8c8 | CC Attribution (version not stated) | `6810da0d6299cb93d02c938b6da4d73f7dcd57ebc1243ced072bb663bbcdd6c2` | 1,257,236 B | 18,029 tris; 6 materials; 9 images; 0 animations | Hold; source is AH-64D, not AH-64E. Correct the asset identity and registry role; metadata class currently says aircraft_fighter despite helicopter identity |
| Chengdu J-20 | miopass | https://sketchfab.com/models/735da22f59d04542b5b33e5b8fd699b1 | CC Attribution (version not stated) | `4052e52cdded580c2c539adb51bfe8817d88fe565779f4eff66305ded6c35544` | 294,400 B | 18,885 tris; 1 material; 0 images; 0 animations | Hold; source claim needs live page verification; no embedded image textures reported, so visual/material inspection is a priority |
| M60A3 Patton | jonathanto99 | https://sketchfab.com/models/3d298af87c2c4a0691e61ab8ee9ad803 | CC Attribution (version not stated) | `b8a77a256b35adf8631bcc3327464c058560ebd74d8df5c25f40d131e73889a2` | 201,744 B | 9,439 tris; 2 materials; 1 image; 0 animations | Hold; live rights review pending. Do not treat it as a CM-11 model without correcting the documented hull/turret mapping |

### Rights gate outcome

- Upstream credits use only the generic label “CC Attribution”; they do not state a CC version in the inspected records.
- The root `Shenji/LICENSE` says the code license is TBD. It does not grant rights to redistribute the GLB assets.
- No live Sketchfab page, uploader identity, current license version, download permission, commercial redistribution terms or attribution requirements were independently retrieved in this run.
- Therefore **0/4 are license-cleared and 0/4 are approved to copy**. No binaries were downloaded in this review.
- The SHA-256 values above are copied from the upstream manifest. They are not checksums of files downloaded and rehashed by TIGER CITY in this run.

## 3. Review of the other 30 candidates

The remaining 30 candidates were checked against upstream `CREDITS.md`, `licenses.json`, model notes and geometry-budget documentation. A source label or model metadata is not proof of rights or visual suitability.

### Naval — 11 candidates

| Candidate | Upstream description | Finding / disposition |
|---|---|---|
| `type_052c` | Type 052C destroyer, DCS World source | Exclude this binary: upstream-game-asset risk. Find a separately authored 052C/modern destroyer. |
| `type_052d` | Project-built custom model | Potential replacement only after generator source, commit, author ownership and permission are evidenced; not cleared. |
| `type_054a` | Type-054A Class Frigate | Creator named but no original source URL in credits; locate creator's original page and exact license. |
| `type_071` | Yuzhao-class landing ship | Creator named but no original source URL; verify original page and identity. |
| `type_perry` | USS Oliver Hazard Perry FFG-7 | Creator named but no original source URL; verify original page and license. |
| `type_056a` | Project-built custom model | Source-code/provenance and ownership evidence required; inspect geometry if recovered. |
| `type_903` | Project-built replenishment ship | Same ownership gate; upstream notes indicate simplified details (straight replenishment gantry/booms). Not production-approved. |
| `type_panshi` | Project-built replenishment ship | Same ownership gate; source notes indicate simplified details. |
| `type_tuochiang` | Project-built patrol craft | Same ownership gate; source notes indicate simplified missile canisters. |
| `type_kidd` | Project-built Kidd-class destroyer | Same ownership gate; source notes indicate simplified radar/sensor details. |
| `type_075` | Project-built amphibious assault ship | Same ownership gate; require source code/author declaration and visual inspection. |

### Air — 10 candidates

| Candidate | Upstream description | Finding / disposition |
|---|---|---|
| `type_j16` | Su-30MKK with Kh-59M, used as J-16 approximation | Identity is an approximation; source URL missing. Do not label as exact J-16. |
| `type_f16c` | F-16C Block 50, used as F-16V approximation | Source URL missing; variant mismatch must be disclosed. |
| `type_idf` | AIDC F-CK-1B Ching-Kuo | Source URL missing; verify creator and exact variant. |
| `type_rafale` | Dassault Rafale | Source URL missing; verify creator and current license. |
| `type_e2d` | E-2D Advanced Hawkeye, used as E-2K approximation | Source URL missing; role/variant approximation must be disclosed. |
| `type_kj2000` | KJ-2000 (DCS World) | Exclude this binary: upstream-game-asset risk. Find independently authored AWACS model. |
| `type_z10` | Changhe Z-10W | Source URL missing; verify exact source and helicopter identity. |
| `type_mq9` | MQ-9 Reaper | Source URL missing; inspect whether texture/material detail is adequate (upstream reports 1 material and 1 image). |
| `type_kj500` | KJ-2000 scaled approximation | Exclude this binary: upstream-game-asset risk; it is also an aircraft type approximation, not a verified KJ-500. |
| `type_p3c` | P-3C Orion; upstream credits say model by mandun/3D Warehouse | Block: provenance chain is explicitly unclear despite an intermediate Sketchfab page. Require rights from original creator/rightsholder. |

### Ground/support — 9 candidates

| Candidate | Upstream description | Finding / disposition |
|---|---|---|
| `type_ztz99a` | Type 99 MBT | Source URL missing; creator named only. Verify exact source and model variant. |
| `type_m48a5` | M48A5 Patton | Source URL missing; creator named only. Also needed as a separate source if a derivative is considered. |
| `type_ztd05` | ZTD-05 amphibious assault vehicle | Exclude under the upstream Free Standard redistribution restriction unless the actual terms explicitly permit redistribution in a packaged game. |
| `type_eq240` | Dongfeng EQ240/EQ2081 truck | Source URL missing; verify identity and creator rights. |
| `type_ztq15` | Type 99 scaled approximation used as Type 15 light tank | Source URL missing and wrong-base approximation; do not accept as an exact Type 15. |
| `type_hq16` | Project-built HQ-16 launcher | Ownership/generator provenance required; not cleared. |
| `type_yj62` | Project-built YJ-62 coastal launcher | Ownership/generator provenance required; not cleared. |
| `type_cm11` | Derivative combining M48A5 and M60A3 assets | Block until rights for both source assets and derivative redistribution are confirmed; upstream documents also contain conflicting hull/turret descriptions. |
| `type_himars` | M142 HIMARS | Exclude pending provenance: uploader reportedly says “Not my model.” Obtain rights-holder source, not merely an intermediate upload. |

### Other-30 decision summary

- 3 exclude due to upstream-game-origin risk: `type_052c`, `type_kj2000`, `type_kj500`.
- 1 exclude under current Free Standard restriction: `type_ztd05`.
- 2 block for provenance/ownership concerns: `type_p3c`, `type_himars`.
- 1 derivative blocked pending both source rights: `type_cm11`.
- 9 project-internal claims held pending generator/source/ownership evidence: `type_052d`, `type_056a`, `type_903`, `type_panshi`, `type_tuochiang`, `type_kidd`, `type_075`, `type_hq16`, `type_yj62`.
- 14 CC Attribution claims held because exact original source URLs/license versions are missing: `type_054a`, `type_071`, `type_perry`, `type_j16`, `type_f16c`, `type_idf`, `type_rafale`, `type_e2d`, `type_z10`, `type_mq9`, `type_ztz99a`, `type_m48a5`, `type_eq240`, `type_ztq15`.

Total: 30 candidates. The four source-located candidates in section 2 are separate; no candidate is counted in both groups.

## 4. Alternative model search — next sourcing order

No new independent external source has been license-cleared in this run. The available connected GitHub search can inspect repository text and metadata but does not retrieve live Sketchfab rights pages or perform general web asset discovery. Do not describe this as a completed internet-wide search.

Prioritize lawful replacement discovery in this order:
1. Original CC0/CC BY 4.0 destroyer/frigate/landing-ship models from their actual creator pages (replace the three game-origin assets and unresolved naval sources).
2. Original fighter/attack-helicopter/AWACS/UAV models with exact variant identification (replace KJ2000/KJ500 and variant approximations).
3. Original tank/APC/IFV/amphibious vehicle/truck models (replace restricted, approximate and derivative ground assets).
4. Original rigged infantry and RTS buildings, each with distinct geometry and source evidence.

Accept only when the actual source page names the creator, license and version; the license permits commercial use and redistribution embedded in a downloadable game; attribution obligations can be fulfilled; and the received file is hashed and inspected. Prefer CC0 or CC BY 4.0 with direct rights-holder evidence. Do not accept a generic “CC Attribution” label alone.

## 5. Quality signals — not visual approval

The upstream documentation reports:
- Type 055: 33,958 triangles, 5 materials, 2 images; bounding width reported as 26.3 m against a 20 m reference, requiring visual review.
- AH-64D candidate: 18,029 triangles, 6 materials, 9 images; it is not an AH-64E.
- J-20: 18,885 triangles, 1 material, 0 images; material/texture quality needs direct review.
- M60A3: 9,439 triangles, 2 materials, 1 image; source docs have inconsistent CM-11 hull/turret notes.
- The upstream target-model document reports successful Cesium/headless-browser loading for several of these models. This is not a Godot 4.4.1 import pass, and it is not independent inspection by TIGER CITY.

Triangle counts, material counts and successful rendering in another engine do not prove realistic appearance or production readiness.

## 6. Next execution gates

- [x] Remove the duplicate M60A3 state from the registry.
- [x] Confirm four source URLs and upstream-reported SHA-256 values from the pinned source commit.
- [x] Separate the remaining 30 candidates into mutually exclusive risk/verification groups.
- [ ] Independently inspect all four live Sketchfab source pages and exact license versions.
- [ ] Obtain original downloadable files through authorized routes.
- [ ] Compute local SHA-256 for each received binary and compare with pinned upstream hashes if source file is the same.
- [ ] Perform 3D visual inspection, Godot 4.4.1 import, PackedScene load, screenshots and Android tests.

Until those unchecked gates pass, keep all 34 upstream candidates out of the accepted production asset set. Do not modify `main`.
