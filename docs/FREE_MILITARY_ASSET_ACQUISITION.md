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
