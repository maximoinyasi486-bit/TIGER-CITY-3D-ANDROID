# AGENTS.md — TIGER CITY 3D permanent development rules

## Mission
Build a polished, stable, Android-first 3D city-building game in Godot 4.4.1. Implement real gameplay improvements; documentation-only work is not a completed development milestone.

## Mandatory start-of-task procedure
1. Read `DEVELOPMENT_ROADMAP.md` and `PROGRESS.md` from the active branch before changing code.
2. Read this file and inspect the relevant implementation, tests, scene/resource dependencies and recent GitHub Actions results.
3. Resume from `AUTONOMOUS_CHECKPOINT.json` and `AUTONOMOUS_LOOP.md` when present. Do not redo verified work.
4. Choose the next unfinished milestone independently. Prefer the smallest end-to-end gameplay feature with meaningful regression coverage.

## Implementation rules
- Use Godot 4.4.1 and GDScript compatible with the project's Compatibility renderer and Android target.
- Implement real gameplay behavior, not just plans, scaffolding, comments or test-only changes.
- Preserve existing working features, scene paths, asset provenance, touch controls and backward compatibility with existing city saves.
- Keep changes focused; avoid broad rewrites of the large `scripts/main.gd` unless necessary. Extract testable modules when doing so reduces coupling.
- Never discard the last known-good city save. Validate temporary data before rotating files; recover from a valid backup if the primary is missing, unreadable or corrupt.
- Do not add network calls, paid API dependencies, secrets, analytics or third-party runtime services.
- Keep all normal development on `autonomous/production-roadmap` or a dedicated feature branch based on it.
- Do not merge unverified code or push directly to `main`.

## Visual audit and repair
- Every visual-audit PNG must be analyzed by `scripts/analyze_visual_audit.py`; upload both screenshot and JSON report.
- Treat the analyzer as capture-integrity/render-sanity checks only. It is not semantic visual AI and cannot identify scene-level defects or prove their root causes.
- Follow `VISUAL_AUTONOMOUS_AUDIT.md` for screenshot inspection, defect triage, source tracing, source-level repair, recapture and regression verification.
- Never weaken screenshot thresholds, alter audit framing or remove scene content merely to make a visual check pass.
- Do not claim unattended AI visual diagnosis or self-healing unless an actual vision-capable coding-agent runner is configured and active.
- Preserve the no-paid-API requirement and the existing human-approval boundaries.

## Required verification
- Add or update automated regression tests for every non-trivial gameplay/storage change.
- Run relevant Godot headless tests, project import and gameplay smoke test.
- Ensure GitHub Actions reaches a terminal result; inspect logs and fix failures before calling the change verified.
- A short headless smoke test is not visual QA, Android device QA, APK verification or release certification.
- Never bypass a failed test or report a pending run as passed.

## Documentation and recovery
- After each meaningful implementation, update both `PROGRESS.md` and `DEVELOPMENT_ROADMAP.md` with exact implementation, commit SHA, test run ID/result and remaining limitations.
- Before finishing a task, update `AUTONOMOUS_CHECKPOINT.json` with the next milestone, pending run IDs, next actions, and any blocker/approval boundary.
- Checkpoints must distinguish implemented, tested, verified, pending and blocked.
- Include enough precise file/function/test details that another coding session can continue without repeating exploration.

## Safety and approvals
- Routine code edits, commits to the development branch and successful tests need no user confirmation.
- Human approval is required before merging to `main`, deleting repository data, changing repository permissions/secrets, signing a production release or publishing.
- Do not claim long-running background execution unless a configured runner actually exists and is active.

## Permanent full-production game vision

TIGER CITY 3D is intended to become a complete, polished, Android-first 3D city-building and city-management simulation, aiming for the breadth and systemic depth associated with SimCity and Cities: Skylines. These games are quality and scope references, not a claim that every feature already exists. Build toward this vision incrementally while respecting this project's actual engine, assets, performance budget and schedule.

### The player experience
The player must be able to start or load a city, inspect and shape its terrain, plan districts, place and manage infrastructure and buildings, watch citizens and vehicles use the city, balance the budget, respond to problems, and grow a small settlement into a thriving city. Core interactions must be understandable and reliable on a touchscreen.

### Production feature pillars
1. **World and visuals:** coherent 3D terrain with meaningful elevation, hills, valleys, rocks, vegetation and visible water; consistent scale, lighting, day/night and weather where supported; roads, bridges, tunnels and rail that visibly connect to the terrain without floating, broken or buried segments.
2. **Construction and planning:** clear build catalogue and selected-tool feedback; placement preview; grid/terrain-aware placement; roads and zoning; select, inspect, upgrade, move where supported, demolish, undo/redo; prevent accidental repeated placement from touch input.
3. **Buildings and districts:** residential, commercial, industrial and special-use buildings with readable levels, capacity, demand and service needs; varied assets and sensible visual progression.
4. **Citizens and simulation:** households and individual or aggregated citizens with homes, jobs, needs, destinations, travel and happiness; population and growth driven by actual city conditions, not disconnected counters.
5. **Economy and jobs:** taxes, income, operating costs, budgets, business activity, employment, demand, land value and financially meaningful consequences; explainable indicators and alerts.
6. **Road traffic:** connected road graph, destination-aware deterministic pathfinding, lanes and junction behavior, traffic density/congestion, vehicle spawning/despawning rules, parking/loading where feasible, and vehicles that remain grounded and follow valid routes.
7. **Public and freight transport:** usable bus stops/routes, passenger boarding, fares and operating costs; railway stations, track connectivity, switches, signals/blocks and multiple trains; freight/logistics where feasible. Transport systems must connect to citizen and economic simulation.
8. **Utilities and public services:** electricity, water, sewage, waste, healthcare, education, police, fire and emergency response, with coverage, capacity, operating costs and visible service consequences.
9. **Environment and events:** pollution, noise, green space, traffic impacts, disasters and recovery systems where feasible; effects must be represented in simulation and management UI.
10. **Management and information:** readable city overview, budgets, demand, service/utility overlays, citizen feedback/complaints, policies, objectives and useful alerts. Every panel must expose meaningful information and usable controls.
11. **Persistence and reliability:** robust versioned save/load, autosave and recovery; preserve existing valid saves and test corruption/recovery paths.
12. **Android production quality:** responsive touch-first UI, scalable layouts, stable frame rate, memory-conscious assets, sensible graphics settings, lifecycle handling, reliable pause/resume and save behavior, and a reproducible Android build. Physical-device testing is required before claiming device readiness.

### Integration and quality gates
- Treat the pillars as one interconnected simulation. A feature is not production-ready merely because a button, panel, visual prop or isolated demo exists.
- For each feature, define player-facing behavior, simulation data, dependencies, UI feedback, failure cases, save compatibility, performance impact and automated tests.
- Prioritize a playable vertical slice and complete core loops before adding superficial feature counts. Keep the project runnable after each milestone.
- Use existing project systems and assets where appropriate; inspect before replacing. Do not introduce placeholder implementations that falsely present unfinished systems as complete.
- For traffic, citizens, economy, services and transport, prefer deterministic, testable simulation logic separated from presentation where practical.
- Test construction and management interactions on touch-sized controls and prevent accidental taps, duplicate placements and confusing selection states.
- Maintain a feature-status distinction: planned, implemented, tested, verified, visually reviewed, Android-device tested and release-ready. Never promote a feature to a stronger status without evidence.
- Do not copy proprietary assets, code or branding from reference games. Create original content and use legally usable assets.
- Keep the no-additional-paid-API requirement: no paid external AI/API services, API keys or network-dependent runtime features.

### Definition of done for a production milestone
A milestone is complete only when its real gameplay behavior is implemented, integrated with dependent systems, covered by relevant automated regression tests, passes the repository validation workflow, and its limitations are documented. Visual quality and Android readiness require separate visual and physical-device evidence; CI success alone does not prove them.

### Independent development priority
When a milestone passes, continue with the next highest-priority unfinished dependency in the roadmap without asking the user to choose routine engineering steps. Stop and report only genuine blockers, required human approvals, unavailable credentials/devices, or execution/usage limits. Never claim continuous background work unless an active runner or agent task proves it.

