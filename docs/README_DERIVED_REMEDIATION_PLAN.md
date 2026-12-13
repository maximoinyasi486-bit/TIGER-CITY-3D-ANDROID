# README-derived remediation plan — PR #58

**Branch:** `audit/asset-scene-catalog-placement`  
**Baseline HEAD:** `3bb82e5e50452a1e77e0e1fc35ce521bb9c02b4d`  
**Current status:** audit documents prepared; implementation and runtime evidence still pending.

## Resume procedure

1. Read the complete `README.md`, `AGENTS.md`, `DEVELOPMENT_ROADMAP.md`, `PROGRESS.md` and `AUTONOMOUS_CHECKPOINT.json`.
2. Verify the active branch and PR #58 HEAD. Do not trust the checkpoint blindly: the inspected checkpoint names `feature/simcity-building-control-center`, not the PR #58 branch.
3. Fetch the latest GitHub Actions run for the current PR HEAD. A running or queued job is not a pass. Inspect failed steps and artifacts after terminal completion.
4. Rebuild the 76-entry catalogue-to-model map from source; do not infer missing models from the difference between 140 GLBs and 32 explicit mappings.
5. Complete PR #58 tasks in dependency order below. Keep unrelated gameplay systems out of this PR.

## Dependency-ordered work

| Order | Task | Required output | Exit condition |
|---|---|---|---|
| 1 | Canonical catalogue manifest | 76 IDs mapped to intended model/scene/thumbnail/footprint/provenance | Exactly 76 unique, reviewed records |
| 2 | Asset/resource audit | Import/load/instantiate JSON report | Every required asset has a valid runtime result or explicit blocker |
| 3 | Correct model integration | Preview and placement resolve through canonical mapping | Semantic identity confirmed; no accidental fallback |
| 4 | Thumbnail rendering | 76 thumbnails and contact sheet | Correct model identity, names, categories and locked states |
| 5 | Placement QA | Automated placement matrix and save/reload results | Footprint, collision, ground, road clearance, orientation, move/remove and persistence pass |
| 6 | Import efficiency/recovery | Checkpoint and benchmark evidence if needed | Interrupted run resumes safely; warm-run speed measured |
| 7 | Provenance/Android budget | Licence and resource-budget manifest | No unlicensed external asset and budgets recorded |
| 8 | PR evidence | Workflow logs, JSON, contact sheet, gameplay screenshots | All P0 acceptance gates pass and evidence attached |

## Known facts to preserve

- Static inventory previously recorded 140 GLBs, 13 TSCNs and 76 catalogue entries.
- The 32 explicit GLB mappings are not a complete catalogue coverage measure.
- All 13 reusable scene paths in `CITY_ASSET_SCENES` existed in the static audit.
- Existing `test_building_catalog.gd` validates catalogue integrity, progression, preview mesh presence, maritime geometry and flat terrain; it does not prove semantic one-to-one model mapping.
- `assets/models/README.md` explicitly says the HD stadium and wind-farm GLBs are preview-only and not connected to placement/economy.
- Existing CI includes import, catalogue, screenshot and gameplay validation steps. Inspect actual artifacts before marking them verified.

## Workflow / agent constraint

The existing `codex-autonomous-task-agent.yml` is on the default branch, but it checks out `autonomous/production-roadmap`, is not triggered by PR #58, and calls `openai/codex-action@v1` with `secrets.OPENAI_API_KEY`. `AGENTS.md` says no paid API/key dependencies. The current GitHub tool connection has no workflow-dispatch action. Therefore do not silently add an API dependency, edit main, or claim Codex started. The five reports were prepared directly from inspected repository evidence in this run. If policy is explicitly changed later, activate a PR-targeted agent workflow from the default branch with branch/ref validation and least privilege.

## Evidence status discipline

Use only these states: `implemented_and_verified`, `implemented_unverified`, `partially_implemented`, `missing`, `broken`, `blocked`, `not_applicable`. Keep issue-register states separate from acceptance verification. Every promotion to verified must name the exact commit, command/test, terminal workflow run and artifact/log.

## Data and merge safety

- Never delete or replace existing city saves or valid import caches as a shortcut.
- Do not rewrite model assets until their source, licence and dependants are checked.
- Do not push directly to `main`, force-push, or merge PR #58.
- Route unrelated economy, rail, traffic, dashboard and cloud-save work to their proper PRs.
- Keep PR #58 open and unmerged until its P0 gates pass and the user approves merge.
