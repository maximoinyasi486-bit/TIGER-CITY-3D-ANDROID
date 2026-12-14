# Military Model-to-Gameplay Mapping (Pre-validation)

**Branch:** `feature/military-asset-gap-audit`  
**Purpose:** map every military GLB already in TIGER CITY and every identified upstream candidate to a unique gameplay role, scene binding, production source and validation gate.  
**Status:** planning/mapping only. This file does not claim that unacquired candidates are present, licensed, imported, visually inspected or validated.

## 1. Mapping rules

1. Never replace or redownload the eight existing military GLBs.
2. Every accepted model gets one stable `asset_id`, one canonical model path, one gameplay role, one scene binding and one unique catalogue preview.
3. A model may have alternate gameplay roles only when explicitly listed; do not silently reuse a model as a different vehicle.
4. Upstream candidates remain `candidate_unlicensed` until the original author, exact source page, license version and redistribution terms are independently verified.
5. Model names and source-manifest triangle/material counts do not prove 3D quality. Godot 4.4.1 import, PackedScene load, mesh/bounds/pivot review and screenshots are still required.
6. Keep the city-builder Military Post asset separate from RTS production buildings and RTS match state.

## 2. Existing TIGER CITY models — preserve and map

| Asset ID | Existing file | Unique role | RTS domain/class | Proposed gameplay binding | Production / placement source | Repository status |
|---|---|---|---|---|---|---|
| `military_post` | `assets/buildings/military_post/runtime/Military_Post.glb` (also ZIP source) | Military base/post visual | Building / base | `MilitaryRTSBase` visual only; not a combat unit | Existing city Military Post; RTS HQ needs a separate scene/definition | present; import pending |
| `m1a2_abrams` | `assets/models/military/vehicles/type_m1a2.glb` | Main battle tank | Ground / `tank` | `MilitaryRTSUnitView` → tank | Vehicle factory | present; do not redownload |
| `m109a6_paladin` | `assets/models/military/vehicles/type_m109a6.glb` | Self-propelled howitzer | Ground / `artillery` | UnitView → artillery | Artillery workshop | present; do not redownload |
| `m777` | `assets/models/military/vehicles/type_m777.glb` | Towed howitzer | Ground / `artillery` (towed subtype) | UnitView → artillery; requires towing/deployment state before mobility is implemented | Artillery workshop; tow vehicle dependency | present; do not redownload |
| `patriot_pac3` | `assets/models/military/vehicles/type_pac3.glb` | Long-range air-defence launcher | Ground / air-defence support | Dedicated defensive UnitView; not a generic tank | Air-defence site | present; do not redownload |
| `hq9` | `assets/models/military/vehicles/type_hq9.glb` | Air-defence launcher | Ground / air-defence support | Dedicated defensive UnitView | Air-defence site | present; do not redownload |
| `phl03` | `assets/models/military/vehicles/type_phl03.glb` | Multiple-launch rocket system | Ground / `artillery` (rocket subtype) | UnitView → artillery; area-attack subtype | Artillery workshop | present; do not redownload |
| `plz05` | `assets/models/military/vehicles/type_plz05.glb` | Self-propelled howitzer | Ground / `artillery` | UnitView → artillery | Artillery workshop | present; do not redownload |

**Existing count:** 8 distinct military GLBs (1 base + 7 vehicle/weapon assets). The seven vehicle files are protected from replacement.

## 3. Upstream candidates — 34 unique model-to-role mappings

All 34 names below were found in the pinned upstream GLB inventory, not in TIGER CITY's current GLB inventory at the audit baseline. They are not yet approved for copying into this repository.

### 3.1 Naval domain

| Candidate file | Intended identity / role | RTS domain/class | Gameplay binding | Production / use | Acquisition state |
|---|---|---|---|---|---|
| `type_052c.glb` | Type 052C destroyer | Naval / destroyer | Naval UnitView → destroyer | Shipyard | candidate_unlicensed; upstream-game risk |
| `type_052d.glb` | Type 052D destroyer (custom approximation) | Naval / destroyer | Naval UnitView → destroyer | Shipyard | candidate_unlicensed; custom-source ownership needs proof |
| `type_054a.glb` | Type 054A frigate | Naval / frigate | Naval UnitView → frigate | Shipyard | candidate_unlicensed; source-page/license check |
| `type_071.glb` | Type 071 landing ship | Naval / amphibious_transport | Naval UnitView → landing_ship | Shipyard; troop transport | candidate_unlicensed; source-page/license check |
| `type_perry.glb` | Oliver Hazard Perry frigate | Naval / frigate | Naval UnitView → frigate | Shipyard | candidate_unlicensed; source-page/license check |
| `type_056a.glb` | Type 056A corvette | Naval / corvette | Naval UnitView → corvette | Shipyard | candidate_unlicensed; custom-source ownership needs proof |
| `type_903.glb` | Type 903 replenishment ship | Naval / logistics_ship | Naval UnitView → supply_ship | Shipyard; fleet resupply | candidate_unlicensed; custom-source ownership needs proof |
| `type_panshi.glb` | Panshi-class replenishment ship | Naval / logistics_ship | Naval UnitView → supply_ship | Shipyard; fleet resupply | candidate_unlicensed; custom-source ownership needs proof |
| `type_tuochiang.glb` | Tuo Chiang patrol craft | Naval / patrol_boat | Naval UnitView → patrol_boat | Shipyard | candidate_unlicensed; custom-source ownership needs proof |
| `type_kidd.glb` | Kidd-class destroyer | Naval / destroyer | Naval UnitView → destroyer | Shipyard | candidate_unlicensed; custom-source ownership needs proof |
| `type_075.glb` | Type 075 amphibious assault ship | Naval / amphibious_assault_ship | Naval UnitView → amphibious_carrier | Shipyard; helicopter/landing craft carrier | candidate_unlicensed; custom-source ownership needs proof |
| `type_055.glb` | Type 055 destroyer | Naval / destroyer | Naval UnitView → destroyer | Shipyard | candidate_unlicensed; source-page/license check |

### 3.2 Air domain

| Candidate file | Intended identity / role | RTS domain/class | Gameplay binding | Production / use | Acquisition state |
|---|---|---|---|---|---|
| `type_j16.glb` | J-16 (Su-30MKK-family approximation per credits) | Air / multirole_fighter | Air UnitView → fighter | Airfield/hangar | candidate_unlicensed; verify approximation and source license |
| `type_f16c.glb` | F-16C / F-16V-family approximation | Air / multirole_fighter | Air UnitView → fighter | Airfield/hangar | candidate_unlicensed; verify approximation and source license |
| `type_idf.glb` | AIDC F-CK-1 IDF | Air / fighter | Air UnitView → fighter | Airfield/hangar | candidate_unlicensed; source-page/license check |
| `type_rafale.glb` | Dassault Rafale | Air / multirole_fighter | Air UnitView → fighter | Airfield/hangar | candidate_unlicensed; source-page/license check |
| `type_e2d.glb` | E-2D airborne early-warning aircraft | Air / awacs | Air UnitView → awacs_support | Airfield/hangar; radar/recon support | candidate_unlicensed; source-page/license check |
| `type_kj2000.glb` | KJ-2000 early-warning aircraft | Air / awacs | Air UnitView → awacs_support | Airfield/hangar; radar/recon support | candidate_unlicensed; upstream-game risk |
| `type_z10.glb` | Z-10 attack helicopter | Air / attack_helicopter | Air UnitView → attack_helicopter | Airfield/hangar | candidate_unlicensed; source-page/license check |
| `type_mq9.glb` | MQ-9 UAV | Air / reconnaissance_uav | Air UnitView → uav | Airfield/control station | candidate_unlicensed; source-page/license check |
| `type_kj500.glb` | KJ-500 early-warning aircraft (KJ-2000 approximation per credits) | Air / awacs | Air UnitView → awacs_support | Airfield/hangar; radar/recon support | candidate_unlicensed; upstream-game risk |
| `type_p3c.glb` | P-3C Orion maritime patrol aircraft | Air / maritime_patrol | Air UnitView → maritime_patrol | Airfield/hangar; naval reconnaissance | candidate_unlicensed; provenance unclear |
| `type_ah64e.glb` | AH-64 Apache (source credited as AH-64D) | Air / attack_helicopter | Air UnitView → attack_helicopter | Airfield/hangar | candidate_unlicensed; verify D/E variant difference and source license |
| `type_j20.glb` | J-20 fighter | Air / stealth_fighter | Air UnitView → fighter_stealth | Airfield/hangar | candidate_unlicensed; source-page/license check |

### 3.3 Ground and support domain

| Candidate file | Intended identity / role | RTS domain/class | Gameplay binding | Production / use | Acquisition state |
|---|---|---|---|---|---|
| `type_ztz99a.glb` | Type 99A main battle tank | Ground / tank | Ground UnitView → tank | Vehicle factory | candidate_unlicensed; source-page/license check |
| `type_m48a5.glb` | M48A5 Patton tank | Ground / tank | Ground UnitView → tank | Vehicle factory | candidate_unlicensed; source-page/license check |
| `type_ztd05.glb` | ZTD-05 amphibious assault vehicle | Ground+water / amphibious_ifv | Amphibious UnitView → amphibious_vehicle | Vehicle factory; beach/water transition | candidate_unlicensed; Free Standard redistribution restriction |
| `type_eq240.glb` | Dongfeng EQ240 transport truck | Ground / logistics_truck | Ground UnitView → supply_truck | Logistics depot | candidate_unlicensed; source-page/license check |
| `type_ztq15.glb` | Type 15 light tank (Type 99-family approximation per credits) | Ground / light_tank | Ground UnitView → light_tank | Vehicle factory | candidate_unlicensed; verify approximation and source license |
| `type_hq16.glb` | HQ-16 air-defence launcher | Ground / air_defence | Defensive UnitView → air_defence_launcher | Air-defence site | candidate_unlicensed; custom-source ownership needs proof |
| `type_yj62.glb` | YJ-62 coastal anti-ship launcher | Ground / coastal_defence | Defensive UnitView → coastal_launcher | Coastal-defence site | candidate_unlicensed; custom-source ownership needs proof |
| `type_m60a3.glb` | M60A3 Patton tank | Ground / tank | Ground UnitView → tank | Vehicle factory | candidate_unlicensed; source-page/license check |
| `type_cm11.glb` | CM-11 hybrid tank (M60A3 hull + M48-family turret per credits) | Ground / tank | Ground UnitView → tank_cm11 | Vehicle factory | candidate_unlicensed; derivative needs both source rights |
| `type_himars.glb` | M142 HIMARS launcher | Ground / rocket_artillery | Ground UnitView → rocket_artillery | Artillery workshop | candidate_unlicensed; uploader disclaims ownership |

## 4. Required visual roles not covered by the 42-model named roster

These are separate model/animation needs. Do not mark them satisfied merely because a simulation enum exists.

| Required role | Required model/visual package | Domain | Proposed binding | Dependency |
|---|---|---|---|---|
| Rifle infantry | Rigged soldier + idle/run/aim/fire/death animations | Ground | `infantry_rifle` | Barracks |
| Anti-tank infantry | Distinct rigged soldier + launcher animations | Ground | `infantry_at` | Barracks |
| Sniper/recon | Distinct rigged soldier + scoped/spotting animations | Ground | `infantry_sniper` | Barracks |
| Engineer | Distinct rigged soldier + repair/build animations | Ground | `infantry_engineer` | Barracks |
| Medic | Distinct rigged soldier + heal animations | Ground | `infantry_medic` | Barracks |
| Scout vehicle | Dedicated light reconnaissance vehicle | Ground | `scout_vehicle` | Vehicle factory |
| Recon drone | Small flying UAV distinct from MQ-9 | Air | `recon_drone` | Airfield/control station |
| IFV | Dedicated infantry fighting vehicle | Ground | `ifv` | Vehicle factory |
| APC | Dedicated armored personnel carrier | Ground | `apc` | Vehicle factory |
| Fuel truck | Dedicated tanker truck | Ground | `fuel_truck` | Logistics depot |
| Repair/recovery vehicle | Dedicated recovery crane/tow vehicle | Ground | `repair_vehicle` | Logistics depot |
| Mobile command vehicle | Dedicated command van/truck | Ground | `mobile_command` | HQ/logistics depot |
| Transport helicopter | Dedicated troop transport helicopter | Air | `transport_helicopter` | Airfield/hangar |
| Patrol boat | Dedicated boat model; Tuo Chiang can only fill this role after approval/import | Naval | `patrol_boat` | Shipyard |
| Submarine | Dedicated submerged vessel model | Naval | `submarine` | Shipyard |
| Landing craft | Dedicated landing craft distinct from large landing ship | Naval | `landing_craft` | Shipyard |
| Radar station/vehicle | Distinct radar installation or mobile radar | Ground/building | `radar_station` | Radar/intelligence station |
| Defensive turret | Distinct stationary turret model | Building | `defence_turret` | Air-defence site |
| Coastal launcher | Dedicated coastal anti-ship launcher; YJ-62 candidate only after approval/import | Ground/building | `coastal_launcher` | Coastal-defence site |

## 5. RTS building-to-model/scene mapping

The existing Military Post is not a substitute for these production buildings. Every row requires a separate scene and unique preview.

| Building ID | Required scene/model | Produces / enables | Placement constraint |
|---|---|---|---|
| `rts_headquarters` | New HQ/command-centre GLB + PackedScene | Team command, unlock tiers, match defeat condition | Main base zone |
| `rts_barracks` | New barracks GLB + PackedScene | Infantry classes | Ground, connected to base |
| `rts_vehicle_factory` | New vehicle-factory GLB + PackedScene | Tanks, IFV, APC, scout and support vehicles | Ground, vehicle exit clearance |
| `rts_artillery_workshop` | New artillery depot/workshop GLB + PackedScene | Towed/self-propelled/rocket artillery | Ground, safe firing/exit area |
| `rts_airfield` | New runway + hangar GLBs/scenes | Fighters, helicopters, UAV and AWACS | Flat runway area, clear approach |
| `rts_shipyard` | New shipyard/dock GLB + PackedScene | Naval fleet and landing craft | Direct navigable-water access |
| `rts_radar_station` | New radar mast/building GLB + PackedScene | Detection, minimap and fog-of-war reveal | Ground, visibility radius |
| `rts_air_defence_site` | New launcher pad/turret GLB + PackedScene | Static air-defence coverage | Ground, defined coverage radius |
| `rts_logistics_depot` | New depot GLB + PackedScene | Repair, fuel, ammunition and supply | Ground, access road |
| `rts_training_facility` | New training building GLB + PackedScene | Experience, upgrades and infantry training | Ground, connected to base |

## 6. Runtime binding contract

The existing simulation currently has six logical types: `infantry`, `scout_vehicle`, `tank`, `artillery`, `fighter`, `patrol_boat`. These are gameplay definitions, not proof of 3D model integration.

Implement/maintain the following explicit lookup contract in the visual layer:

| Simulation class / role | Model resolution rule |
|---|---|
| `infantry` | No accepted infantry model currently mapped; use a rigged infantry asset only |
| `scout_vehicle` | No accepted dedicated scout model currently mapped |
| `tank` | Select a tank subtype by explicit `asset_id` (M1A2 existing; other tank candidates only after license/import) |
| `artillery` | Explicit subtype selects M109A6, M777, PHL-03 or PLZ-05; do not randomly swap |
| `fighter` | No accepted fighter model currently mapped; air candidates are pending license/import |
| `patrol_boat` | No accepted naval model currently mapped; Tuochiang candidate pending license/import |

A future model registry should expose at least: `asset_id`, `domain`, `role`, `model_path`, `packed_scene_path`, `thumbnail_path`, `preview_scene_path`, `source_url`, `author`, `license_id`, `attribution_file`, `acquisition_status`, `import_status`, `visual_review_status`, `gameplay_binding`.

## 7. Validation order (after model acquisition and mapping freeze)

1. Reconcile the live branch tree against this mapping; prove exact file count and paths.
2. Verify source/license for each candidate before any binary download.
3. Download approved assets in resumable batches; verify SHA-256, GLB magic/header, JSON chunk, embedded/external buffers and images.
4. Import with Godot 4.4.1; require successful PackedScene load for every approved GLB.
5. Inspect mesh count, dimensions, pivot, forward axis, normals, materials, textures and LOD suitability.
6. Generate one unique thumbnail and one 3D preview per accepted asset.
7. Bind each asset to the correct production building, domain navigation and UnitView; no generic placeholder substitution.
8. Run spawn/despawn, selection, move, attack, collision, domain-navigation and save/load tests as applicable.
9. Capture screenshots/logs and Android memory/performance evidence.
10. Report each asset separately as present, licensed, imported, visually reviewed, gameplay-integrated and Android-tested. Never collapse these into one “done” status.

## 8. Current totals and blockers

- Existing TIGER CITY military GLBs: **8** (1 base + 7 vehicles/weapons).
- Named upstream candidates missing from TIGER CITY: **34** (12 naval + 12 air + 10 ground/support).
- Candidate files located in pinned upstream source tree: **34/34**.
- Candidate files cleared for redistribution in the existing audit: **0/34**.
- Additional distinct gameplay visual roles listed in section 4: **19**.
- Separate RTS production/support buildings listed in section 5: **10**.
- Godot import, mesh inspection, unique previews and Android gameplay validation: **not yet evidenced**.

**Critical limitation:** a “complete mapping” is not a complete asset set. This mapping deliberately keeps unavailable/unlicensed candidates and missing infantry/building models visible as gaps instead of silently assigning unrelated existing models.


## 6. Art of War 3 capability-benchmark gap map (TIGER CITY original assets)

This is a capability-breadth benchmark, not a claim of an authoritative complete Art of War 3 roster and not permission to copy its proprietary game assets. The following generic TIGER CITY model names represent distinct RTS roles to implement. They are not yet present/acquired unless explicitly listed in the existing-assets table above.

### Missing unit models

| Asset ID | Model name | Role | Scene target | Producer |
|---|---|---|---|---|
| rts_rifle_infantry | Rifle Infantry | Basic infantry | scenes/military/units/rifle_infantry.tscn | Barracks |
| rts_anti_tank_infantry | Anti-Tank Infantry | Anti-armour infantry | scenes/military/units/anti_tank_infantry.tscn | Barracks |
| rts_recon_sniper | Recon Sniper | Long-range reconnaissance | scenes/military/units/recon_sniper.tscn | Barracks |
| rts_combat_engineer | Combat Engineer | Repair/build support | scenes/military/units/combat_engineer.tscn | Barracks |
| rts_field_medic | Field Medic | Infantry healing support | scenes/military/units/field_medic.tscn | Barracks |
| rts_scout_buggy | Scout Buggy | Fast ground recon | scenes/military/units/scout_buggy.tscn | Vehicle factory |
| rts_ifv | Infantry Fighting Vehicle | Armoured infantry support | scenes/military/units/ifv.tscn | Vehicle factory |
| rts_apc | Armoured Personnel Carrier | Infantry transport | scenes/military/units/apc.tscn | Vehicle factory |
| rts_light_tank | Light Tank | Fast/light armour | scenes/military/units/light_tank.tscn | Vehicle factory |
| rts_mbt_variant | Main Battle Tank Variant | Distinct opposing-team MBT | scenes/military/units/mbt_variant.tscn | Vehicle factory |
| rts_mobile_rocket_artillery | Mobile Rocket Artillery | Rocket artillery variant | scenes/military/units/mobile_rocket_artillery.tscn | Artillery workshop |
| rts_fuel_truck | Armoured Fuel Carrier | Fuel logistics | scenes/military/units/fuel_truck.tscn | Logistics depot |
| rts_recovery_vehicle | Armoured Repair & Recovery Vehicle | Repair/recovery | scenes/military/units/recovery_vehicle.tscn | Logistics depot |
| rts_mobile_command | Mobile Command Vehicle | Command/support | scenes/military/units/mobile_command.tscn | Logistics depot |
| rts_radar_vehicle | Tactical Radar Vehicle | Mobile detection | scenes/military/units/radar_vehicle.tscn | Radar station |
| rts_spaa | Self-Propelled Anti-Air Vehicle | Mobile air defence | scenes/military/units/spaa.tscn | Air-defence site |
| rts_attack_helicopter | Attack Helicopter | Rotary-wing attack | scenes/military/units/attack_helicopter.tscn | Airfield |
| rts_transport_helicopter | Transport Helicopter | Troop transport | scenes/military/units/transport_helicopter.tscn | Airfield |
| rts_multirole_fighter | Multirole Fighter | Air superiority/multirole | scenes/military/units/multirole_fighter.tscn | Airfield |
| rts_ground_attack_aircraft | Ground-Attack Aircraft | Close air support | scenes/military/units/ground_attack_aircraft.tscn | Airfield |
| rts_recon_uav | Reconnaissance UAV | Aerial surveillance | scenes/military/units/recon_uav.tscn | UAV control station |
| rts_bomber | Bomber | Strike aircraft | scenes/military/units/bomber.tscn | Airfield |
| rts_patrol_boat | Coastal Patrol Craft | Naval patrol | scenes/military/units/patrol_boat.tscn | Shipyard |
| rts_missile_corvette | Missile Corvette | Fast missile ship | scenes/military/units/missile_corvette.tscn | Shipyard |
| rts_frigate | Frigate | Fleet escort | scenes/military/units/frigate.tscn | Shipyard |
| rts_destroyer | Destroyer | Fleet combatant | scenes/military/units/destroyer.tscn | Shipyard |
| rts_submarine | Submarine | Underwater naval unit | scenes/military/units/submarine.tscn | Shipyard |
| rts_landing_craft | Landing Craft | Amphibious transport | scenes/military/units/landing_craft.tscn | Shipyard |
| rts_supply_ship | Fleet Supply Ship | Naval resupply | scenes/military/units/supply_ship.tscn | Shipyard |

### Missing production/defence building models

| Asset ID | Model | Scene target |
|---|---|---|
| rts_headquarters | RTS Headquarters | scenes/military/buildings/rts_headquarters.tscn |
| rts_barracks | Barracks | scenes/military/buildings/rts_barracks.tscn |
| rts_vehicle_factory | Vehicle Factory | scenes/military/buildings/rts_vehicle_factory.tscn |
| rts_artillery_workshop | Artillery Workshop | scenes/military/buildings/rts_artillery_workshop.tscn |
| rts_airfield_hangar | Airfield & Hangar | scenes/military/buildings/rts_airfield_hangar.tscn |
| rts_shipyard | Shipyard & Dry Dock | scenes/military/buildings/rts_shipyard.tscn |
| rts_radar_station | Radar Station | scenes/military/buildings/rts_radar_station.tscn |
| rts_air_defence_site | Air-Defence Battery | scenes/military/buildings/rts_air_defence_site.tscn |
| rts_logistics_depot | Logistics Depot | scenes/military/buildings/rts_logistics_depot.tscn |
| rts_training_facility | Training Facility | scenes/military/buildings/rts_training_facility.tscn |
| rts_coastal_defence | Coastal Defence Battery | scenes/military/buildings/rts_coastal_defence.tscn |
| rts_defence_turret | Defensive Turret | scenes/military/buildings/defence_turret.tscn |

### Mapping and delivery sequence

- **Mapping:** freeze asset IDs, team/faction variants, role, scale, rig/animation requirements, gameplay definition, producer, canonical model path, scene path and preview path.
- **Manifestation:** obtain independently rights-cleared assets or create original models. Every row gets a unique mesh/model identity; infantry roles require rigged character models and animations. Do not extract or rename Art of War 3 game assets.
- **Preparation:** verify GLB integrity, textures, geometry, normals, scale, pivot, forward axis, LOD, collision and selection bounds; record SHA-256 and provenance.
- **Scene packaging:** create one PackedScene per asset ID and bind it to its actual gameplay role; render a unique thumbnail and turntable preview from the imported scene.
- **Godot validation:** import and load in Godot 4.4.1; run automated resource/geometry/material checks and capture screenshots before claiming ready.
- **Gameplay integration:** add producer queues, prerequisites, team ownership, selection, navigation, combat, special abilities, transport, repair/resupply, building placement and save/load tests.
- **Android verification:** optimize and test large battles on Android landscape; attach APK, logs and screenshots.

Status at insertion: all rows above are roadmap/mapping targets, not claims that model files exist. Existing 8 GLBs remain protected. No paid generation is authorized.
