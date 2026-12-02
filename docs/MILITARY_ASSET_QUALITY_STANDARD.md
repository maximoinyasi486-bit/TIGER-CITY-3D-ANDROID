# Military Asset Quality & Godot 4.4.1 Pipeline

This standard applies to every selectable building, soldier, vehicle, aircraft and vessel in Military RTS Mode. Catalogue entries must never silently reuse an unrelated model. Every entry must have its own approved preview image/render and a traceable asset source.

## Visual target
- Modern, grounded military simulation art: realistic proportions, believable construction, disciplined silhouettes and physically based materials.
- No toy-like proportions, primitive placeholder meshes, flat untextured colours or generic boxes in release-quality catalogue entries.
- Use original or properly licensed assets. Do not extract or reproduce proprietary Art of War 2 models, textures, names, UI or maps.
- Substance 3D Painter is the preferred authoring tool for camouflage, painted metal, worn steel, rubber, glass, dust, mud, fabric and equipment finishes. Blender is the final integration/optimization tool.

## Required force roster
1. Infantry: distinct soldier models, modern uniform, helmet, boots, webbing, backpack and appropriate carried equipment.
2. Special Forces: visibly distinct operator kit, tactical vest, communications gear and specialist equipment.
3. Armoured: main battle tank and APC, with separate silhouettes and detailed tracks, wheels, optics and armour panels.
4. Air Force: fighter aircraft and transport/utility helicopter, with correct proportions, landing gear, rotor/propeller and cockpit details.
5. Navy: warship classes and submarine, with deck structures, bridge, radar/masts, hull detailing and underwater-ready submarine geometry.
6. Artillery: towed/self-propelled artillery and multiple rocket launcher vehicles.
7. Logistics: cargo/fuel/repair/supply trucks and support vehicles.

## Required building roster
Each building in the military catalogue must have a dedicated, visually identifiable model and its own catalogue preview: Army HQ, military base, barracks, training academy, armory/logistics depot, medical centre, watchtower, checkpoint, motor pool, air-defence station, Air Force command, airfield, aircraft hangar, radar station, Naval HQ, naval base, dockyard and coastal radar. Variants may share a modular kit, but must not point to the same complete GLB as unrelated buildings.

## Authoring pipeline and responsibilities
- Rodin / Meshy: generate initial meshes and concept variants; outputs are drafts until topology, scale, UVs and materials are reviewed.
- Character Creator: author human characters and clothing variants; verify export skeleton, skin weights, retargeting and animation compatibility.
- Substance 3D Painter: author/export PBR texture sets (base colour, normal, roughness, metallic; AO where useful), including camouflage and controlled wear/dust.
- Blender: clean topology, apply transforms, set real-world scale/origin, create UVs, rig/weight-paint, author or retarget animations, create LODs, reduce draw calls and export validated GLB/FBX.
- Godot 4.4.1: import GLB/glTF as the preferred runtime format; FBX is an interchange format and must be converted/import-validated before shipping. Verify materials, skeleton, animation tracks, collision, visibility and Android rendering.

## Technical acceptance gates
- Source/master: retain editable Blender project and source textures for every commissioned asset.
- Runtime: GLB/glTF 2.0, with embedded or correctly referenced PBR textures. FBX may be retained as source/interchange but is not accepted as the only tested runtime deliverable.
- PBR: base colour, tangent-space normal, roughness and metallic maps where physically appropriate; use ORM packing only when the Godot import/material setup explicitly supports it. Avoid relying on unsupported shader features.
- Characters: humanoid skeleton with consistent bone naming/rest pose, validated skin weights, and at minimum idle, walk/run, turn, move/command and combat/action animation clips as appropriate to the game. No animation requirement is imposed on static buildings.
- Vehicles: animated wheels/tracks/rotors/turrets/doors where gameplay needs them; aircraft landing gear and ship/submarine moving parts where appropriate.
- LOD: provide at least LOD0, LOD1 and LOD2 for major units/buildings, with measured screen-size transitions; use simpler collision meshes and impostors/billboards only where visually acceptable. Small props may use fewer LODs.
- Android: texture resolutions and mesh complexity must be tiered. Prefer 1K–2K textures for hero assets and 512–1K for background assets, with mipmaps and compression tested on target Android hardware. Avoid excessive material slots, transparency and draw calls. Use mesh/texture budgets measured by profiler rather than arbitrary claims.
- Every asset needs a stable unique catalogue ID, dedicated model path, preview capture, source/license record, scale note, LOD list and validation status.

## Catalogue requirements
- Every building and unit appears as an image-first card with its own 3D preview or approved render, name, class/domain, cost, unlock level and locked state.
- Locked items remain visible but disabled. Selecting an unlocked card returns its unique catalogue ID.
- A catalogue card is not accepted if its model path is missing, its preview is blank, it aliases an unrelated complete model, or its import/animation validation fails.
- The catalogue must expose all seven force categories and all listed base buildings, with filters/tabs suitable for mobile landscape.

## Verification checklist (must be evidenced, not assumed)
- [ ] Unique model and approved preview for every catalogue entry.
- [ ] Asset provenance/license recorded.
- [ ] GLB import tested in Godot 4.4.1.
- [ ] PBR maps/material response checked under daylight and night lighting.
- [ ] Skeleton, skinning and required animation clips tested for characters.
- [ ] Vehicle moving parts tested.
- [ ] LOD transitions and Android memory/frame-time checked on device or representative Android CI.
- [ ] Catalogue locked/unlocked selection tested.
- [ ] Gameplay screenshots show the actual imported assets, not concept art or placeholder thumbnails.

## Current known gap
The existing military asset provenance note describes 16 original procedural first-pass low-poly GLBs with basic glTF metallic-roughness material factors. It explicitly does not claim photorealistic scans or separate high-resolution PBR texture maps. The current catalogue also reuses some complete GLBs for unrelated entries. Those assets are a prototype foundation only and must not be marked art-approved until the gates above are met.
