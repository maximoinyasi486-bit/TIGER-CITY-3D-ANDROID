# Free Military 3D Asset Acquisition — 34-Model Gate

## Goal

Replace every military catalogue prototype with a distinct, properly licensed, production-quality model. Target Godot 4.4.1 and GLB/glTF 2.0. No paid model marketplaces, paid generation APIs, or fal credits are required by this plan.

## Non-negotiable acceptance gates

An asset is **not approved** until all of these are recorded:

1. A direct source page and exact downloadable file are identified.
2. The creator, exact license name/version, and license URL are recorded. Commercial use, modification, redistribution inside a game, and attribution obligations are checked. "Free download" alone is not a license.
3. The downloaded file is inspected in Blender: mesh completeness, normals, UVs, scale/orientation, material slots, texture references, and missing/broken geometry.
4. PBR inputs are checked. Required maps are base color, normal, roughness and metallic where physically applicable. Do not fabricate missing maps and describe them as source-provided.
5. Model is converted/exported as GLB/glTF 2.0 with embedded or correctly referenced textures.
6. Godot 4.4.1 imports it without errors; thumbnail and in-catalogue preview are visibly rendered.
7. Visual review rejects toy-like, low-poly, blocky, placeholder, incomplete, or visibly repeated models. A different catalogue name does not make a reused mesh a different asset.
8. Android memory/triangle/texture budgets and LOD0/LOD1/LOD2 are checked. Rigged units additionally need a usable skeleton, skin weights and required animation clips.

## Source discovery leads (not yet approved assets)

These are places to search, not proof that any particular model is free or suitable:

- Sketchfab downloadable military tank search: https://sketchfab.com/search?features=downloadable&type=models&q=military%20tank
- OpenGameArt: https://opengameart.org/
- Poly Haven (CC0 PBR textures/HDRIs, not a source for the 34 military meshes): https://polyhaven.com/
- Blend Swap: https://www.blendswap.com/

A public GitHub project inventory mentions a "Military FREE pack" containing a tank, tent, radio station, container, barrel, Czech hedgehog, tower and mortar. This is only an acquisition lead; the original pack URL and license still need independent verification before any of those files can be used:
https://github.com/NiqueDaSneak/mission-theater/blob/0f19249b6c1ca559d783fc86d87ec03283c96a1d/docs/ASSETS.md

## 34-model intake list

| # | Catalogue ID | Required distinct model | Type |
|---:|---|---|---|
| 1 | army_headquarters | Army headquarters | Building |
| 2 | military_base | Military base | Building |
| 3 | barracks | Barracks | Building |
| 4 | training_academy | Military training academy | Building |
| 5 | armory | Armory and logistics depot | Building |
| 6 | military_hospital | Military medical centre | Building |
| 7 | watchtower | Security watchtower | Building |
| 8 | checkpoint | Military checkpoint | Building |
| 9 | motor_pool | Armoured vehicle motor pool | Building |
| 10 | air_defense | Air-defence station | Building |
| 11 | patrol_jeep | Military patrol vehicle | Ground vehicle |
| 12 | armoured_truck | Armoured transport truck | Ground vehicle |
| 13 | armoured_carrier | Armoured personnel carrier | Ground vehicle |
| 14 | infantry_squad | Infantry squad | Rigged character |
| 15 | special_forces_team | Special forces team | Rigged character |
| 16 | main_battle_tank | Main battle tank | Ground vehicle |
| 17 | self_propelled_artillery | Self-propelled artillery | Ground vehicle |
| 18 | mlrs_launcher | Multiple rocket launcher | Ground vehicle |
| 19 | logistics_supply_truck | Military logistics supply truck | Ground vehicle |
| 20 | air_force_command | Air-force command | Building |
| 21 | military_airfield | Military airfield | Building |
| 22 | aircraft_hangar | Aircraft hangar | Building |
| 23 | radar_station | Military radar station | Building |
| 24 | fighter_jet | Military fighter aircraft | Aircraft |
| 25 | transport_helicopter | Military transport helicopter | Aircraft |
| 26 | rescue_helicopter | Military rescue helicopter | Aircraft |
| 27 | naval_headquarters | Naval headquarters | Building |
| 28 | naval_base | Naval base | Building |
| 29 | naval_dock | Naval dockyard | Building |
| 30 | coastal_radar | Coastal radar station | Building |
| 31 | patrol_boat | Naval patrol boat | Vessel |
| 32 | corvette | Naval corvette | Vessel |
| 33 | submarine | Military submarine | Vessel |
| 34 | support_ship | Naval support ship | Vessel |

## Per-asset evidence register

For each ID, record: source page, direct file URL/name, author, license and version, license URL, attribution text, modification/redistribution permission, original format, Blender inspection result, texture map inventory/resolution, polygon count, dimensions, GLB export path, Godot import result, thumbnail evidence, LOD status, rig/animation status, Android budget result, reviewer and approval date.

Initial status for all 34: **NOT ACQUIRED — NOT LICENSE APPROVED — NOT VISUALLY APPROVED**. Do not switch status based on a search result, screenshot, or catalogue label.

## Processing workflow

1. Discover candidates and preserve source/license evidence before downloading.
2. Download only assets whose license passes the game-use gate.
3. Inspect and clean in Blender; keep original source files and a reproducible conversion log.
4. Export GLB/glTF 2.0 and store the model plus textures under `assets/models/military/production/`.
5. Import into Godot 4.4.1; verify resource import, camera framing, material appearance and catalogue thumbnail.
6. Run headless validation plus an actual rendered screenshot test. Dummy-renderer warnings must not be mistaken for visual proof.
7. Approve only individually passing assets. Leave failed or unavailable entries visibly marked as pending; never substitute the old prototype and call it production.

## Current verified state

- The existing military intake manifest defines 34 entries and GLB/glTF 2.0 as the runtime target.
- The current manifest reports no production military assets acquired or approved; prototype GLBs remain in use pending replacements.
- The source leads above have not yet yielded any individually verified downloadable file/license pair in this task.
- No model downloads, Blender conversions, Godot imports, or production approvals are claimed by this document.


## Research shortlist — candidates, not game approvals (2026-12-03)

A separate public asset inventory reports that its author re-checked Sketchfab licence labels and provenance through the public API on 2026-10-10/11. Its legend says unmarked rows are CC BY 4.0; `✓` means the uploader's own work (or a traceable retexture chain) and the licence label was API-verified at that time. This is stronger evidence than a search result, but it is still secondary research: re-open each model page and re-check the current downloadable flag, exact author, licence and attribution immediately before acquisition. Do not treat the table below as our own Blender/Godot approval.

Research source: https://github.com/barafael/bavovniatko/blob/bf1b5e1b3b8944a4d347009be4137172e36d3adb/db/research/assets/README.md

| Candidate role | Candidate model | Reported faces | Research status | Decision |
|---|---|---:|---|---|
| Main battle tank | T-90M Proryv — https://sketchfab.com/3d-models/2e31a3cf16b04f0180b9387df5198c9a | 206k | CC BY 4.0, provenance ✓ | Download candidate; inspect/decimate |
| Main battle tank | T-72B3 — https://sketchfab.com/3d-models/dfe130dfce724c30958cec51f2bd86b7 | 83k | CC BY 4.0, provenance ✓; AI tag noted | Candidate; inspect texture authenticity |
| Main battle tank | Leopard 2A6 — https://sketchfab.com/3d-models/3440ba1ba8ce48469ae489a99eaca45c | 65k | CC BY 4.0, provenance ✓ | Download candidate |
| Main battle tank | M1A1 Abrams — https://sketchfab.com/3d-models/1529f5d842cb4f578aa8cb672524f044 | 70k | CC BY 4.0, provenance ✓ | Download candidate |
| IFV | BMP-2 — https://sketchfab.com/3d-models/6ffd38bd956241ab9524d9d9da573c1f | 47k | CC BY 4.0, provenance ✓ | Download candidate |
| APC | BTR-80 RKHM — https://sketchfab.com/3d-models/dfd734a9ae4343fc8f572b11fe09ead3 | 51k | CC BY 4.0, provenance ✓ | Candidate; verify recon equipment fits role |
| APC | BTR-4 vehicle — https://sketchfab.com/3d-models/0653ced66d2f49cebdc4edfd0f0db04a | 102k | CC BY 4.0, provenance ✓ | Download candidate; inspect/decimate |
| Artillery | 2S19 Msta-S — https://sketchfab.com/3d-models/c12432ada9a84859bc74c3d5ef7046f8 | 47k | CC BY 4.0, provenance ✓ | Download candidate |
| Artillery | M109 Paladin — https://sketchfab.com/3d-models/3de0572475d54f7b9da18d6ed26b4a10 | 47k | CC BY 4.0, provenance ✓ | Download candidate |
| Artillery | M777 howitzer — https://sketchfab.com/3d-models/2a2c381888ef4e4790ed883cddda0aca | 183k | CC BY 4.0, provenance ✓ | Candidate; decimate and rig traverse/elevation if needed |
| Air defence | Pantsir-S1 — https://sketchfab.com/3d-models/3cb67b0bae10418190e7ce32142231e4 | 88k | CC BY 4.0, provenance ✓ | Download candidate |
| Air defence | MIM-104 Patriot — https://sketchfab.com/3d-models/95e1e402426f4ddcb543af7a0455cf05 | 12k | CC BY 4.0, provenance ✓ | Candidate; confirm full launcher assembly |
| Fighter | Su-25 — https://sketchfab.com/3d-models/956d0cb0bbe54fa8ad72e8c3e224fd2d | 16k | CC BY 4.0, provenance ✓ | Download candidate |
| Fighter | Su-27 — https://sketchfab.com/3d-models/2541c1dbc6c1499cb7b38b5bf1314750 | 29k | CC BY 4.0, provenance ✓ | Download candidate |
| Fighter | F-16C — https://sketchfab.com/3d-models/1d74c97a06384d318b1d09e0e3811055 | 115k | CC BY 4.0, provenance ✓ | Candidate; inspect/decimate |
| Fighter | MiG-29 — https://sketchfab.com/3d-models/34afffebbf494ff281b5c2b00d03ad65 | 179k | CC BY 4.0, provenance ✓ | Candidate; inspect/decimate |
| Transport aircraft | Il-76 — https://sketchfab.com/3d-models/ab71a5f790f940798cc755246a7a8a7f | 56k | CC BY 4.0, provenance ✓ | Candidate; aircraft role |
| Helicopter | Mi-8/Mi-24 | See source inventory aircraft/rotorcraft sections | Not yet individually recorded here | Need exact source rows before selection |
| Drone | Bayraktar TB2 — https://sketchfab.com/3d-models/8e5b6972f7d049f19688096e03949487 | 9k | CC BY 4.0, provenance ✓ | Candidate; check silhouette/detail before accepting |
| Naval vessel | Project 1164 cruiser — https://sketchfab.com/3d-models/b13773d65e7440bca803ec6485e5f1b6 | 151k | CC BY 4.0, provenance ✓ | Candidate; inspect PBR and deck detail |
| Patrol craft | Fast Assault Boat — https://sketchfab.com/3d-models/02235e2c848e43b788d175be435232cf | 8k | CC BY 4.0, provenance ✓ | Low-detail proxy risk; do not approve without visual audit |
| Naval drone | Magura V5 — https://sketchfab.com/3d-models/b6da005a8d1e45e0872615f49110e08b | 38k | CC BY 4.0, provenance ✓ | Candidate; reported 3×4K textures |
| Naval drone | Sea Baby — https://sketchfab.com/3d-models/45596e0d0226454ab3c8df670fb8156e | 38k | CC BY 4.0, provenance ✓ | Candidate; reported Starlink dome |

### Gaps against our 34 catalogue entries

- No acceptable, provenance-verified set of the 17 required base/facility buildings was identified in this research pass. The "Military FREE pack" mention remains an unverified lead; do not download it until its original publisher and licence are located.
- No suitable rigged infantry squad or special-forces character has been approved.
- The inventory does not yet provide a verified submarine or naval support ship for our exact roles.
- Several candidate equipment types are duplicates/alternatives for one catalogue slot; 23 rows above do not equal 23 completed catalogue slots.
- Do not fill these gaps with the existing low-poly/prototype meshes or by reusing one model under multiple names. Search additional permissive libraries or create original Blender assets with a documented provenance.

## Acquisition and runtime blockers

- The research inventory's downloader explicitly requires a free Sketchfab account API token for Sketchfab downloads. No token is present in this task, and it must never be committed to the repository. If acquisition is to run in CI, the repository owner must add it as an Actions secret named `SKETCHFAB_TOKEN`; otherwise download manually from the model pages using a free account.
- The available GitHub repository connector supports UTF-8 text and explicitly does not support binary downloads. It cannot retrieve GLB/ZIP model payloads.
- Blender and Godot 4.4.1 execution are not exposed by the connected GitHub tools in this session. Therefore no honest Blender inspection, GLB conversion, Godot import, thumbnail screenshot, or Android budget result can be reported yet.
- Current status remains: **0/34 acquired and approved by this project**. The candidates above are research leads only; PR #34 and main are not changed by this document.
