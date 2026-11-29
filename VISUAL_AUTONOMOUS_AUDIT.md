# TIGER CITY 3D — Visual audit diagnostics and repair workflow

## Automated checks implemented

On every applicable push and pull-request validation, GitHub Actions:

1. Starts the Godot project and captures a gameplay screenshot.
2. Runs `scripts/analyze_visual_audit.py` against the PNG.
3. Checks capture existence/readability, minimum resolution, color diversity, channel variation, dominant-color ratio and image entropy.
4. Divides the screenshot into a 4-by-3 grid and records each region's normalized bounds, unique-color count, channel variation and mean luminance. This gives a reviewer a reproducible clue about *where* the image is unusually flat; it does not label objects or prove a defect.
5. Runs `scripts/test_visual_audit.py`, which verifies missing, malformed, blank, undersized and varied synthetic captures.
6. Uploads the screenshot and JSON diagnostic report as the `tiger-city-3d-visual-audit` artifact (14-day retention).

Critical capture failures fail validation. The regional metrics are diagnostic evidence only and do not independently fail the build, because sky, water, terrain and UI panels can legitimately have low-variation regions.

## Visual defect review and source repair

A vision-capable coding agent must inspect the actual PNG and project files before claiming semantic defects. Its required procedure is:

1. Open the full-resolution screenshot, not just the JSON.
2. Identify visible issues such as floating/sunken roads or buildings, terrain intersections, missing/duplicated meshes, wrong scale, clipping, z-fighting, camera framing, UI overlap, lighting/material errors and vehicle/rail alignment.
3. Record region, severity, reproduction conditions, affected scene/node/resource/script and confidence. Distinguish confirmed causes from hypotheses.
4. Trace the suspected defect into the scene, GDScript, transforms, materials, imported GLB, camera, UI layout or simulation data.
5. Make the smallest durable source fix. Never hide defects by changing the audit camera, deleting content, weakening checks or adding screenshot-only hacks.
6. Add a regression test where practical; recapture and compare the before/after screenshots.
7. Run the relevant tests, Godot import, gameplay smoke test and complete CI. Inspect the new screenshot again.
8. Update `PROGRESS.md` with evidence, commit SHA, workflow run and remaining limitations.

## Capability boundary

The Python code is deterministic image QA, not a semantic vision model. It cannot reliably recognize buildings, roads, vehicles or UI elements, and cannot infer a confirmed code root cause from pixels. GitHub Actions can capture, measure, test, fail and preserve evidence; this workflow does not independently author or commit a source-code repair.

GitHub repository access is already connected and is sufficient for repository inspection, code changes, branches, commits and pull requests. The remaining missing capability is a continuously running, vision-capable coding-agent runner that can consume each screenshot artifact, edit the repository and repeat verification. No such runner or approved vision endpoint is configured in this repository's workflow. This implementation adds no paid API or external paid service and does not pretend that a local heuristic is AI.

Until a real runner is available, a user-started Codex/vision-capable coding task can use the workflow artifact and this protocol to perform the semantic review and repair. Do not claim unattended AI self-healing until that agent runner has actually executed a full screenshot-to-fix-to-retest cycle.

## Safety and release boundaries

- Work on `autonomous/visual-audit-diagnostics` or another dedicated development branch.
- Never auto-merge to `main`, delete project assets/saves, alter secrets/permissions, or publish a release.
- Preserve known-good saves and source assets.
- A passing image sanity report is not semantic visual approval, physical Android QA or release certification.
- If evidence is ambiguous, state uncertainty rather than inventing a root cause.
