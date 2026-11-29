# TIGER CITY 3D — Autonomous visual-audit and repair protocol

## What is automated now

Every Godot gameplay validation run on `main`, `feature/**` and `autonomous/**` captures a real 3D gameplay screenshot. The workflow then runs `scripts/analyze_visual_audit.py` and uploads the PNG plus a machine-readable JSON report as the `tiger-city-3d-visual-audit` artifact.

The analyzer detects capture/render failures that can be measured without an AI service:
- missing or unreadable PNG;
- unexpectedly small screenshot;
- near-blank/flat-color capture;
- very low color diversity, channel variation or image entropy.

Each finding includes a severity, stable diagnostic code, likely source area and next debugging action. A critical/error finding fails the validation job. The artifact is retained for 14 days.

## Required AI visual-review and self-repair procedure

A vision-capable coding agent (for example, a user-started Codex Cloud task) must, for each new artifact:

1. Open the actual PNG, not just the JSON summary.
2. Review the city at full resolution and identify visible defects: floating/sunken roads or buildings, broken terrain intersections, missing/duplicated meshes, wrong scale, clipping, z-fighting, poor camera framing, unreadable/overlapping mobile UI, lighting/material errors, vehicle/rail alignment and visual inconsistency.
3. For every defect, record screenshot region, severity, reproduction conditions, affected scene/node/resource/script, likely root cause and confidence. Separate confirmed causes from hypotheses.
4. Trace the affected scene/resource to the responsible GDScript, transform, material, imported GLB, camera, layout or simulation data. Do not change unrelated systems based only on visual correlation.
5. Implement the smallest durable source fix. Do not hide a defect by changing the audit camera, deleting content, weakening thresholds or adding screenshot-specific hacks.
6. Add a regression check where practical. Capture a new screenshot after the fix and compare before/after evidence.
7. Run Godot import, relevant tests, gameplay smoke test, screenshot analyzer and full CI. Inspect the new PNG again. Repeat until the issue is fixed or a genuine blocker is documented.
8. Update `PROGRESS.md` and the checkpoint with evidence, commit SHA, run ID, defect status and any remaining limitation.

## Capability boundary — do not misrepresent

The Python analyzer is deterministic image-integrity/render-sanity QA. It is **not** a vision model and cannot reliably understand scene semantics or infer a true code root cause from pixels. It must not claim that buildings are floating, roads are disconnected or UI is unreadable unless a human/vision-capable agent has inspected the screenshot and corroborated the finding in project data.

GitHub Actions can capture screenshots, run checks, fail a build and store evidence. It does not author fixes. This repository currently has no configured vision-model endpoint, Codex Cloud runner/action, agent credentials or autonomous code-authoring worker. Therefore full AI screenshot interpretation and automatic source-code repair cannot run unattended from this workflow yet. Do not add a paid API key or external paid service to solve this. To complete that final layer, configure an approved Codex Cloud/vision-capable agent runner with narrowly scoped repository access and budget/rate limits; until then, start a Codex Cloud task manually and provide it the artifact plus this protocol.

## Safety rules

- Keep generated changes on `autonomous/visual-self-healing` or a dedicated development branch.
- Never auto-merge to `main`, delete project assets/saves, alter secrets/permissions, or publish a release.
- Preserve source assets and known-good saves.
- A passing image sanity report is not a semantic visual pass, physical Android QA or release certification.
- If evidence is ambiguous, report uncertainty rather than inventing a root cause.
