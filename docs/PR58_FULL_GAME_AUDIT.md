# PR #58 — Full-game repository audit

**Audited branch:** `audit/asset-scene-catalog-placement`  
**Audited HEAD:** `3bb82e5e50452a1e77e0e1fc35ce521bb9c02b4d`  
**Engine target:** Godot 4.4.1  
**Audit type:** source/tree/workflow review plus observed GitHub Actions metadata. This is not a claim of a completed live Godot import or visual/device QA.

## Executive result

The repository contains substantial city-builder systems and an existing catalogue, asset library, placement code, import/visual audit scripts and CI checks. However, PR #58's evidence gate is not yet satisfied. The key distinction is that **catalogue entries and renderable procedural geometry are not proof that each entry is connected to its semantically correct dedicated production model**.

At this HEAD, PR #58 changes only `README.md` and `docs/ASSET_SCENE_CATALOGUE_PLACEMENT_AUDIT.md`. The five requested planning/register documents did not exist when checked. The latest PR validation run was still in progress at the last observation.

## Repository coverage and evidence

| Area | Evidence inspected | Finding / status |
|---|---|---|
| Project / engine | `project.godot`, `AGENTS.md` | Godot 4.4.1 is the documented target; Android/Compatibility constraints are explicit. Implemented, runtime evidence required. |
| Development rules | `AGENTS.md`, `DEVELOPMENT_ROADMAP.md`, `PROGRESS.md`, `AUTONOMOUS_CHECKPOINT.json` | Strong save-safety and verification rules exist. Checkpoint currently identifies a different feature branch, so it is not a trustworthy PR #58 checkpoint. |
| Building catalogue | `scripts/building_catalog.gd`, `scripts/tests/test_building_catalog.gd` | 76 entries across 9 categories are declared. Existing test checks unique kinds, levels/cost/floors/category, category minimums, preview geometry metadata and flat terrain. |
| Building models | `assets/models/README.md`, repository tree, `docs/ASSET_SCENE_CATALOGUE_PLACEMENT_AUDIT.md` | 140 GLB files were counted in the prior static inventory. README says two HD building GLBs (stadium, wind farm) are preview-only and not connected to city placement/economy. |
| Reusable scenes | prior static audit | 13 TSCN files (12 reusable asset scenes plus main scene); all 13 `CITY_ASSET_SCENES` paths exist. Actual PackedScene load/instantiate remains a runtime check. |
| Explicit model mapping | prior static audit | `_asset_scene_path()` contains 32 explicit GLB mappings; all 32 paths existed. This does not prove the other GLBs are missing or that all catalogue entries have correct model mappings. |
| Preview generation | `scripts/main.gd`, `scripts/building_catalog_thumbnail_audit.gd`, catalogue test | Preview/thumbnail generation and test scaffolding exist. Test calls `_build_progression_building` and checks each entry yields meshes and identity metadata; it does not by itself prove each catalogue building uses its correct dedicated GLB. |
| Placement | `scripts/main.gd`, `scripts/military_deployment_visual_audit.gd`, `scripts/military_post_placement_audit.gd` | Existing placement flow and targeted placement audits exist. Full 76-entry footprint, collision, road clearance, rotation, move/bulldoze and save/reload coverage is not established by the inspected evidence. |
| Asset provenance | `assets/models/README.md`, asset manifests/credits in tree | Some asset provenance/licence records exist. A complete per-catalogue-entry provenance matrix was not verified. |
| CI / Godot validation | `.github/workflows/game-validation.yml` | CI includes Godot import/script/GLB validation, catalogue tests, rendering/screenshots, gameplay smoke tests and artifacts. A passing run must reach terminal success; in-progress steps are not evidence of success. |
| Autonomous Codex workflow | `.github/workflows/codex-autonomous-task-agent.yml` | Workflow exists on main but checks out `autonomous/production-roadmap`; its Codex step requires `secrets.OPENAI_API_KEY`. It is triggered by manual dispatch or an issue labelled `ai-task`, not automatically by PR #58. It is not a no-API autonomous route. |
| PR #58 scope | PR metadata and changed-file listing | PR is a draft, open and unmerged; current changed files are README and the static audit report only. |

## Existing implementation vs evidence gaps

### Present in source / tests
- 76 catalogue records and category progression metadata.
- A test suite for catalogue integrity, progression, preview mesh presence, maritime facility geometry and flat terrain.
- A procedural preview/building generation path.
- Model/scene loading paths and reusable TSCN preloads.
- Placement and selected-asset deployment test scripts for specific systems.
- Godot 4.4.1 CI workflow with import, gameplay and visual audit steps.

### Not yet verified for PR #58
- A semantically correct, dedicated model assignment for every catalogue entry that requires one.
- Correct one-to-one mapping from catalogue ID to model, scene, thumbnail and placed instance.
- All 76 entries rendered as actual catalogue thumbnails, including locked state and no duplicate/wrong thumbnails.
- Every referenced GLB/TSCN imported, loaded, instantiated and checked for a valid Node3D hierarchy.
- Representative gameplay placement for every distinct model family, including collision, footprint, ground contact, scale, orientation, road clearance, rotation, move and bulldoze.
- Placed building save/reload persistence.
- Genuine screenshot contact sheet and raw logs attached to PR #58.

## Workflow observation and automation blocker

The active PR validation run observed for HEAD `3bb82e5` was run `48043274491`. CI had completed successfully at the time observed. Godot gameplay validation was still running in the step **Import project and validate scripts and GLB assets**; catalogue tests, thumbnail rendering, dashboard capture, gameplay smoke test and screenshot audits were still pending. Therefore no final result can be stated from that observation.

The existing Codex workflow is not a PR #58 worker:
1. Its triggers are `workflow_dispatch` and issue label `ai-task`.
2. Its checkout is hard-coded to `autonomous/production-roadmap`.
3. It needs `OPENAI_API_KEY`.
4. The repository's `AGENTS.md` explicitly prohibits paid API dependencies/keys and says the Codex Cloud runtime is not exposed in the current session checkpoint.
5. The connected GitHub tools available in this session can read/write repository files but do not expose a workflow-dispatch action.

Consequently, changing the PR-branch workflow file alone would not start a run from the base branch. A workflow definition in an unmerged PR is not available to the base-branch PR event runner. Do not claim the Codex agent has started. The audit and planning work in these documents was prepared directly from repository evidence instead.

## PR #58 scope boundary

Keep PR #58 limited to model/scene/catalogue/thumbnail/placement integration and its acceptance evidence. Record unrelated economy, rail, traffic, dashboard and cloud-save issues in the wider audit, but route implementation to their relevant PRs.

## Required completion gates

1. Machine-readable catalogue/model/scene/thumbnail manifest for all 76 entries.
2. Correct model mapping or explicitly blocked status for each entry; no silent procedural fallback presented as a dedicated model.
3. Godot 4.4.1 import and ResourceLoader/PackedScene instantiation pass.
4. All 76 thumbnails rendered and semantically reviewed; locked/unlocked UI state included.
5. Placement/geometry checks and save/reload tests pass.
6. Genuine screenshots, logs and workflow artifacts linked from the PR.
7. No merge to main until all relevant acceptance gates pass and the user approves merge.
