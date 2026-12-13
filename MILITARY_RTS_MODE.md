# Independent Military RTS Mode

## Goal
Build a complete, standalone real-time strategy mode inside TIGER CITY 3D, inspired by the readable tactical pacing and command loops of classic mobile RTS games such as Art of War 2. Use original TIGER CITY art, UI, maps, missions and faction identity; do not copy proprietary assets, names, maps or code.

This mode is independent of City Builder progression and save data. It may share low-level rendering, input, audio and licensed asset infrastructure, but military match state must not mutate the city economy, buildings or citizen simulation.

## Gameplay pillars
- Campaign with staged missions, briefings, objectives, unlocks and persistent campaign progress.
- Skirmish with configurable map, starting resources, teams and AI difficulty.
- Base construction: headquarters, power/resource infrastructure, barracks, vehicle factory, airfield, shipyard, defensive structures and repair facilities.
- Unit production with visible queue, cost, build time, population/supply limits and unit-specific roles.
- Select one or multiple units; move, attack, hold, patrol, defend, retreat and focus-fire commands.
- Land, air and naval domains with domain-aware navigation and combat. Naval units must remain in navigable water; aircraft need takeoff/landing and airspace behavior; ground units use passable terrain and road/terrain routing where appropriate.
- Combat with range, cooldown, damage, armor classes, line of sight, projectile feedback, area effects and destruction states.
- Enemy AI that gathers resources, expands, builds, produces counters, defends and attacks objectives.
- Victory/defeat, mission objectives, fog of war, minimap, tactical camera, pause/speed controls and touch-first command UI.
- Original high-quality military models/materials, readable silhouettes, team colors, damage states, effects and battlefield audio.
- Separate versioned RTS saves; no writes to city save slots.

## Architecture
- `MilitaryRTSSimulation`: deterministic, presentation-independent match state and combat rules.
- `MilitaryRTSMap`: terrain, passability, water navigation, spawn zones, resource nodes and objective markers.
- `MilitaryRTSCommandController`: touch/mouse selection, multi-select and command dispatch.
- `MilitaryRTSUnitView`: visual model, animation, health bar, selection ring and effects; never authoritative for HP or ownership.
- `MilitaryRTSAI`: deterministic strategic state machine with configurable decision cadence.
- `MilitaryRTSBase` / production queues: building placement, costs, prerequisites, build timers and rally points.
- `MilitaryRTSUI`: HUD, build/production panels, unit cards, minimap, objective list, pause and result screens.
- `MilitaryRTSSaveStore`: versioned campaign and skirmish persistence, isolated from city saves.

## Initial implementation in this PR
A standalone deterministic simulation module establishes team resources, six unit classes, production, move/attack/hold orders, cooldown-based combat, destruction and match victory. It has no scene/UI integration yet. This is the first vertical-slice foundation, not a claim that the full RTS is complete.

## Required implementation sequence
1. Complete and test the deterministic unit/combat model; add armor, range/line-of-sight and target selection.
2. Add map navigation for ground/air/naval domains and movement regression maps.
3. Add base building, prerequisites, resource nodes and production queues.
4. Add selection, multi-selection, touch command UI, health/status UI and minimap.
5. Add enemy AI, fog of war, objectives, campaign and skirmish.
6. Add original high-quality art, animations, VFX, audio and visual audit scenes.
7. Add isolated RTS save/load, migration and recovery tests.
8. Run Godot import, headless regressions, full gameplay validation, multi-frame visual audit and Android build/device QA.

## Quality gates
- No merge until Godot 4.4.1 imports cleanly, all new and existing regression suites pass, gameplay smoke tests pass, and screenshots show functioning gameplay (not just catalogue props).
- Verify separate city and RTS save namespaces.
- Verify movement and combat for ground, air and naval units; no cross-domain pathing or out-of-water ships.
- Verify production affordability, command rejection, destruction, victory/defeat and save/load recovery.
- Keep the Compatibility renderer and Android performance budget in mind.
- No paid API keys, paid runtime services or network dependency.
- Report implemented, tested, visually reviewed and Android-device-tested status separately.
