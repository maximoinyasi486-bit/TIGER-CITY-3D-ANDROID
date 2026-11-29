# TIGER CITY 3D — Continuous Autonomous Verification Loop

## What runs automatically

The `game-validation.yml` workflow now has two jobs:

1. `validate` imports the Godot project, validates literal resource paths, runs the headless gameplay smoke test, captures a visual-audit screenshot and uploads it as an artifact.
2. `autonomous-orchestrator` runs after validation reaches a terminal result. It updates `AUTONOMOUS_CHECKPOINT.json` and, after a failed first attempt, asks GitHub Actions to rerun failed jobs only. The retry limit is two attempts. A second failure leaves the checkpoint in `verification_blocked`; it is never marked successful.

The orchestrator has `actions: write` and `contents: write` only on this workflow. The checkpoint and orchestration-only files are excluded from validation path triggers to prevent an infinite self-trigger loop. Gameplay and asset changes still trigger validation on `autonomous/**`.

## Durable recovery

- `AUTONOMOUS_CHECKPOINT.json` stores the active branch, last verified SHA, last run ID/conclusion, retry policy, next milestone, next tasks and actions requiring human approval.
- `scripts/autonomous_loop_state.py` implements the local state transition rules.
- `scripts/test_autonomous_loop_state.py` tests success, failure, rejection of non-terminal results and schema validation.
- On a failed second attempt, inspect the workflow job logs, fix the source and push a new commit. The new push starts a fresh verification run.
- On session restart, read this file and `AUTONOMOUS_CHECKPOINT.json` first, then inspect the last recorded run in GitHub Actions before editing code.

## Important execution boundary

This loop automates verification, terminal-result handling, one safe retry and durable checkpointing. It does **not** autonomously invent or implement new gameplay features by itself. GitHub Actions is a CI runner, not a coding agent. A genuine continuous code-authoring loop additionally needs a trusted coding-agent runner/action, its model/provider integration, narrowly scoped credentials, budget/rate limits and an explicit policy for generated changes. No agent secret or external runner has been configured or assumed here. Until one exists, a successful checkpoint means **ready for the next development task**, not that the next milestone has already been implemented.

## Human approval boundary

Routine successful validation does not require approval. Keep human approval for merging into `main`, destructive data operations, repository permission/secret changes, release signing and publishing. Physical Android device testing also requires access to a real device.

## Current next milestone

`save-integrity-regression-tests`: add runtime regression coverage for primary-save corruption/missing-file recovery and backup rotation, then continue with destination-aware road routing, bus/passenger simulation, rail signaling, simulation depth, visual/mobile polish and Android release validation.
