# TIGER CITY 3D — MODERN PBR WORLD & SEAPORT ROADMAP

Status: PLANNING BASELINE — implementation not yet verified
Engine: Godot 4.4.1 | Platform: Android landscape first
Development branch: autonomous/production-roadmap
Tracker: https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/issues/24

## 1. Product and visual target
Build a believable contemporary 3D city and working seaport with a consistent physically based rendering (PBR) pipeline. This is a production target, not a collection of placeholder cubes, recoloured copies or decorative props.
- Realistic scale, proportions, silhouettes and construction detail.
- PBR materials using base colour/albedo, roughness, metallic and normal maps; use ambient occlusion and height/detail maps where useful.
- Correct material response for glass, painted/bare metal, concrete, asphalt, stone, timber, water and vessel hulls.
- Coherent daylight, sky, exposure, shadows, reflections and night lighting.
- Distinct designs per building/vessel class; colour-only variants do not count as distinct assets.
- Flat buildable city terrain is the current world direction; shoreline and water geometry must meet cleanly without floating structures.
- Android performance is designed into assets and rendering from the beginning.

Ultra-realistic is an acceptance target, not a claim based on a checklist. It requires imported assets, in-game captures, visual review and device profiling.

## 2. PBR foundation — prerequisite before content expansion
### 2.1 Rendering and materials
- [ ] Audit renderer, environment, tonemapping, exposure, shadow settings, reflection strategy and Android compatibility.
- [ ] Define shared PBR material conventions and texture naming for Albedo/BaseColor, Normal and ORM (occlusion/roughness/metallic) maps.
- [ ] Set plausible roughness/metallic ranges for concrete, asphalt, painted metal, bare metal, glass, water, vegetation and vessel paint.
- [ ] Standardize texel density, UV scale, colour-space/import settings, mipmaps and texture compression.
- [ ] Create reusable master materials only where they improve consistency without expensive per-object shader overhead.
- [ ] Tune lighting/exposure; avoid crushed black asphalt, plastic-looking concrete, overbright glass and excessive bloom.
- [ ] Validate shadow acne, z-fighting, texture seams, normal orientation, light leaks and reflection artefacts.
- [ ] Define scalable Android quality profiles for low, medium and high capability devices.

### 2.2 Asset pipeline and licensing
- [ ] Inventory all GLB files, textures, materials, scenes and licence/source records.
- [ ] Reject missing-texture assets, broken references, invalid scale/orientation and assets without clear usage rights.
- [ ] Record source URL, author, licence, attribution and modification notes for every third-party asset.
- [ ] Use original or correctly licensed assets; do not copy proprietary SimCity models or textures.
- [ ] Add import checks for mesh/material counts, texture dimensions, UVs, normals, bounds, scale and LODs.
- [ ] Use separate collision proxies for detailed render meshes.
- [ ] Keep high-quality source assets and Android-optimized variants where licensing permits.

## 3. Modern city architecture and environment
### 3.1 Building quality baseline
- [ ] Specify scale, foundations, rooflines, facade depth, windows, doors, balconies, service entrances, rooftop equipment and night illumination.
- [ ] Make building upgrades visibly change the structure, not merely tint it.
- [ ] Ensure buildings snap to plots and never float, sink or intersect roads, water or neighbouring structures.
- [ ] Provide LODs, culling and mobile-friendly collision proxies.
- [ ] Catalogue thumbnails and placement previews must match the actual in-world model.
- [ ] Locked entries are greyed out and show unlock level, cost, footprint, jobs/capacity and upkeep.

### 3.2 Content categories
- [ ] Residential: detached homes, townhouses, apartments, luxury apartments, high-rises and mixed-income housing.
- [ ] Commercial: shops, supermarkets, restaurants, hotels, office towers, banks, malls and markets.
- [ ] Industrial/logistics: factories, distribution centres, warehouses, cold storage, food processing and workshops.
- [ ] Civic/services: hospitals, clinics, police, fire, schools, universities, administration and emergency facilities.
- [ ] Utilities: water treatment, sewage, substations, solar/wind generation, waste sorting and recycling.
- [ ] Leisure/public realm: parks, sports facilities, waterfront promenades, cultural venues, marinas and public squares.
- [ ] Each category has distinct models, PBR materials, progression data, placement rules and catalogue representation.

## 4. Modern seaport and maritime district
### 4.1 Placeable port buildings
- [ ] Port authority/administration building.
- [ ] Container terminal, container yard and gantry crane.
- [ ] Cargo handling and customs inspection facilities.
- [ ] General cargo and cold-storage logistics warehouses.
- [ ] Passenger ferry terminal and water-taxi stop.
- [ ] Shipyard, repair workshop and dry dock.
- [ ] Coast guard/maritime rescue station.
- [ ] Tugboat and port-service depot.
- [ ] Marina, yacht harbour and passenger waterfront.
- [ ] Each building has unique PBR architecture, footprint, shore/water placement constraints, unlock level, build/upkeep costs, jobs, capacity and operational output.

### 4.2 Modern vessels
- [ ] Container/cargo ship with containers, deck machinery, bridge, railings, navigation lights and proportionate hull.
- [ ] Passenger ferry with passenger decks, windows and boarding interface.
- [ ] Modern yacht with a distinct luxury silhouette and marina berth requirements.
- [ ] Patrol/rescue craft with service equipment and coast-guard role.
- [ ] Tugboat with towing/fender details and harbour-assistance role.
- [ ] Water taxi with passenger capacity and short-route service.
- [ ] Each vessel class uses a distinct model or authored variant, PBR materials, collision setup and LODs; colour-only variants fail acceptance.

### 4.3 Water, shoreline and port geometry
- [ ] Continuous navigable water with correct depth/shore boundaries and stable water level.
- [ ] Quay walls, retaining edges, ramps, pontoons, piers, breakwaters and dock surfaces with grounded geometry.
- [ ] Roads, rail spurs, bridges and port yards connect cleanly without floating or broken seams.
- [ ] Restrained wave normals, reflections, shoreline foam and vessel wakes with mobile scalability.
- [ ] Vessels never navigate through land, quay walls, bridges or occupied/closed berths.

### 4.4 Working maritime simulation
- [ ] Define navigable lanes, berth positions, approach/departure paths, turning radii and safe speeds.
- [ ] Deterministic path planning, collision avoidance, berth reservations and safe recovery from blocked routes.
- [ ] Vessel states: waiting, approaching, docking, berthed, loading/unloading, undocking, departing and emergency.
- [ ] Ferry/water-taxi routes support stops, timetables, capacity, boarding, alighting, demand, fares and upkeep.
- [ ] Cargo ships deliver defined goods; cranes and yards transfer cargo into city logistics/inventory.
- [ ] Cargo throughput affects industrial/commercial supply and city income; no arbitrary money generation.
- [ ] Tugboats assist large vessels; patrol/rescue craft respond to maritime incidents.
- [ ] Persist port buildings, routes, berths, cargo/passenger state and economy with backward-compatible city saves.

## 5. City systems connected to PBR content
- [ ] New buildings use existing selection, preview, placement, rotation, relocation, upgrade, demolition, save/load and progression flows.
- [ ] Integrate port unlocks with city level and Tigress missions.
- [ ] Add port jobs, workers, upkeep, throughput, service coverage and revenue to the City Control Center.
- [ ] Integrate port freight with road/rail logistics and industrial/commercial demand.
- [ ] Show operating areas, route status, berth occupancy, passenger counts and cargo status in management panels.
- [ ] Locked/unavailable port buildings remain visible but disabled in the correct catalogue category.

## 6. Android performance and visual scalability
- [ ] Define budgets for triangles, draw calls, materials, texture memory, shadow casters, lights and active vessels.
- [ ] Use LODs, instancing/MultiMesh for repeated props, occlusion/frustum culling and distance-based detail.
- [ ] Use atlases/shared materials where useful without erasing visual differences.
- [ ] Limit real-time reflection/shadow cost on low-end devices; use probes/baked or simplified alternatives.
- [ ] Scale water effects, particles, wakes, traffic and distant detail by quality profile.
- [ ] Profile startup, frame time, memory, thermal throttling and long-session stability on physical Android devices.
- [ ] Set measurable frame-rate and memory budgets before declaring mobile performance complete.

## 7. Verification and release gates
- [ ] Godot 4.4.1 headless editor import and script parse validation.
- [ ] Deterministic tests for placement, water navigation, route validity, collision/berth occupancy, cargo/passenger exchange, economy and save/load compatibility.
- [ ] Regression tests proving existing road, bus, rail, building catalogue and city-save behavior remains intact.
- [ ] CI visual-audit captures plus close-ups of PBR materials, building facades, port geometry and each vessel class.
- [ ] Visual review for scale, grounding, seams, material response, lighting, waterline and missing textures.
- [ ] Android export and physical-device tests across low/mid/high capability devices.
- [ ] No merge to main until code review, CI, visual evidence and compatibility checks pass.

## 8. Delivery order and dependencies
1. PBR foundation and asset/licence audit.
2. Water, shoreline, quay, dock and port connection geometry.
3. Port building catalogue, placement previews and progression.
4. Vessel asset set and optimized import/LOD pipeline.
5. Water navigation, docking, berth reservation and collision safety.
6. Passenger ferry and water-taxi services.
7. Cargo loading/unloading, freight integration and port economy.
8. Rescue/tugboat roles, UI, save/load and mission integration.
9. Visual audit, Android profiling, regression and release readiness.

Do not skip PBR foundation and asset validation to rush into placeholder buildings or boats.

## 9. Acceptance definition
The feature is accepted only when a player can construct a visually distinct, properly grounded and upgradeable port; operate multiple distinct modern vessels on safe water routes; observe docking, passenger exchange and cargo transfer; see port activity affect city logistics and finances; save/reload without data loss; and run the feature within the agreed Android performance budget. Screenshots and passing tests must support each claim.
