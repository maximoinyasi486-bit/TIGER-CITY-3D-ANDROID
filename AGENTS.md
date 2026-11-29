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
