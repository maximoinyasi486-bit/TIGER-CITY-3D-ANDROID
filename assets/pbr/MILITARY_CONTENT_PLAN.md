# TIGER CITY 3D — Military System (PR #25)

## Scope
This PR covers the city military simulation across **land, sea and air**. Naval assets are included because the project owner expanded the requested scope to all three domains.

## Domains
- Land: Army HQ, bases, barracks, academy, armory, medical centre, watchtowers, checkpoints, motor pool, air defence, patrol jeep, armoured truck and APC.
- Air: Air Force Command, military airfield, hangars, radar, fighter aircraft, transport helicopter and rescue helicopter.
- Sea: Naval HQ, naval base, dockyard, coastal radar, patrol boat, corvette, submarine and support ship.
- Locked entries remain visible and disabled with their unlock level; buildings have three upgrade levels.
- Monthly upkeep, staffing, training, readiness and defence coverage are simulated.

## Integration contract
MilitaryService now exposes explicit adapters and fails closed until the game root binds:
1. Shared city treasury getter/setter (no independent military wallet).
2. Shared placement/occupancy validator for installations.
3. Ground-unit registration with road traffic/pathfinding/collision avoidance.
4. Aircraft registration with the aircraft movement layer.
5. Naval-vessel registration with the ship/water movement layer.
6. State serialization/restoration for city save/load.
7. Monthly upkeep from the existing economy clock, not per frame.
8. UI reporting for readiness, coverage, personnel and upkeep.

**Important:** the adapter API has been added, but scripts/main.gd has not yet been wired to it. The city already owns money, placed_items, occupied, traffic and ships; actual integration and in-game validation remain acceptance gates.

## GLB/PBR asset requirements
Every catalog model path is a required delivery path, not evidence that a file exists. Each delivered asset must be a valid GLB 2.0 binary with source URL, creator, license and attribution under assets/model_licenses/. Supply albedo, normal, roughness, metallic and AO maps where appropriate, with Android 2K and desktop 4K variants. Do not substitute primitives or describe an asset as licensed until provenance and import are verified.

**Current asset status:** 16 original procedural GLBs are present under CC0 1.0. They are first-pass low-poly assets with metallic-roughness material factors; separate high-resolution albedo, normal, roughness and metallic texture maps are not yet supplied. Some catalogue entries intentionally reuse shared models. This is not yet the final photorealistic asset set.

## Acceptance gates
- All military GLBs and PBR maps exist, import in Godot 4.4.1 and pass visual review.
- Tests cover all domains, unlocks, shared treasury debit, placement rejection, unit registration, upgrades, training, upkeep, serialization and restore.
- Integration tests prove actual city treasury, placement, save/load, road traffic, aircraft and ship systems are used.
- Screenshots show the military catalog, locked entries, land base/unit, aircraft/airfield and naval base/vessel.
- Android smoke test checks 2K selection, memory and frame time.
- Keep PR #25 open and unmerged until all gates pass.
